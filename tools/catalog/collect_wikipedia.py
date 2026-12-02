"""Collect verifiable, attributed candidate places from Russian Wikipedia.

Output is incremental and separate from the application database. The source
article description is kept verbatim; nothing is invented. Source ids are
MediaWiki pageids, not OSM ids. The rejected list is retained for audit.
"""
import json
import math
import re
import sys
import time
import unicodedata
from datetime import datetime, timezone
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

from collect_osm import CITIES

ROOT = Path(__file__).resolve().parent
RAW = ROOT / 'wikipedia_raw'
ENDPOINT = 'https://ru.wikipedia.org/w/api.php'
OUTPUT = ROOT / 'wikipedia_catalog.json'
REJECTED = ROOT / 'wikipedia_rejected.json'
USER_AGENT = 'LevartLocalCatalog/1.0 (small prototype; catalog source attribution provided)'
LICENSE = 'CC BY-SA 4.0'

RULES = [
    ('Культура', r'(?:музей|музея|планетарий|зоопарк|океанариум|выставочный зал)\b'),
    ('Искусство', r'(?:театр|театра|театров|галерея|галереи|филармония|филармонии|концертный зал|цирк)\b'),
    ('Религия', r'(?:собор|собора|церковь|церкви|храм|храма|монастырь|монастыря|мечеть|мечети|синагога|часовня)\b'),
    ('История', r'(?:крепость|крепости|кремль|дворец|дворца|усадьба|усадьбы|замок|памятник|мемориал|монумент)\b'),
    ('Природа', r'(?:парк|парка|сад|сада|заповедник|водопад|озеро|пещера)\b'),
    ('Спорт', r'(?:стадион|спортивный комплекс)\b'),
]
# A few opening qualifiers are normal (e.g. "национальный исторический музей");
# searching the whole text matched nearby streets and institutions by accident.
PREFIX = r'^\s*(?:(?:[а-яё]+(?:[-–][а-яё]+)?|\d+)[,\s]+){0,5}'
PATTERNS = [(label, re.compile(PREFIX + pattern, re.I)) for label, pattern in RULES]
REJECT = re.compile(r'\b(снесён\w*|снесен\w*|разрушен\w*|утрачен\w*|исчезнувш\w*|несуществующ\w*|невозвед[её]н\w*|не сохранил\w*|библиотечн\w*|учебн\w*|училищ\w*|трупп\w*|организаци\w*|недействующ\w*)', re.I)
# These articles describe former locations; their short descriptions do not
# reliably say that a visitor would see ruins or a site that has closed.
EXCLUDE_PAGE_IDS = {
    3001: 'состояние разрушенного замка требует уточнения',
    3038: 'исторический, а не действующий музей',
    8422680: 'бывший парк',
    2366837: 'бывший мемориал',
    2063822: 'собор уничтожен в 1930 году',
    916836: 'утраченный объект, проверка источников',
    6734655: 'утраченный объект, проверка источников',
    2640735: 'утраченный объект, проверка источников',
    4600559: 'утраченный объект, проверка источников',
    1637703: 'закрытое учреждение, проверка работы приложения',
    3827281: 'закрытое учреждение, проверка работы приложения',
    6617549: 'закрытое учреждение, проверка работы приложения',
    173369: 'дубликат ранее загруженного места',
    236304: 'дубликат ранее загруженного места',
    421015: 'дубликат ранее загруженного места',
    29871: 'дубликат ранее загруженного места',
    62834: 'дубликат ранее загруженного места',
}


def get_raw(name, lat, lon, index):
    RAW.mkdir(exist_ok=True, parents=True)
    path = RAW / f'{index:02}.json'
    if path.exists(): return json.loads(path.read_text(encoding='utf-8'))
    p = {'action': 'query', 'format': 'json', 'generator': 'geosearch',
         'ggscoord': f'{lat}|{lon}', 'ggsradius': 10000, 'ggslimit': 500,
         'prop': 'coordinates|description', 'colimit': 500}
    req = Request(ENDPOINT + '?' + urlencode(p), headers={'User-Agent': USER_AGENT, 'Accept': 'application/json'})
    for attempt in range(3):
        try:
            with urlopen(req, timeout=50) as response: data = json.load(response)
            if data.get('error'): raise ValueError(str(data['error']))
            if not isinstance(data.get('query', {}).get('pages'), dict): raise ValueError('No Wikipedia pages in response')
            tmp = path.with_suffix('.tmp')
            tmp.write_text(json.dumps(data, ensure_ascii=False), encoding='utf-8')
            tmp.replace(path)
            return data
        except (HTTPError, URLError, TimeoutError, ValueError, OSError) as exc:
            print(f'{name}: attempt {attempt+1}: {exc}', file=sys.stderr, flush=True)
            if attempt == 2: raise
            time.sleep(5 * (attempt+1))


def classify(title, description):
    # Descriptions must establish an actual object, not simply match a proper name.
    # A title keyword can classify a place only when the description identifies
    # it as a building, site, institution or location.
    title = title.strip()
    description = (description or '').strip()
    if not description: return None, 'нет краткого описания источника'
    if REJECT.search(description): return None, 'объект утрачен или разрушен'
    if re.match(r'^бывш\w*\s+(?:театр|цирк|зоопарк|парк|сад|музей|мемориал|памятник|монумент)\b', description, re.I):
        return None, 'бывшее учреждение'
    if re.match(r'^памятник\s+(?:архитектуры|градостроительства|истории\s+и\s+архитектуры|культурного\s+наследия|конструктивизма)\b', description, re.I):
        return None, 'статус памятника не подтверждает доступность для посещения'
    for label, pattern in PATTERNS:
        if pattern.search(description): return label, None
    return None, 'описание не подтверждает категорию места'


def normalize(value):
    return re.sub(r'[^\w]+', '', unicodedata.normalize('NFKC', value).casefold())


def distance_m(a, b):
    return 111_000 * math.hypot(a['latitude'] - b['latitude'],
          (a['longitude'] - b['longitude']) * math.cos(math.radians(a['latitude'])))


def process(city, lat, lon, data, limit=120):
    accepted, rejected, seen_ids, names = [], [], set(), {}
    pages = data.get('query', {}).get('pages', {})
    for page in pages.values():
        page_id, title = page.get('pageid'), (page.get('title') or '').strip()
        coords = page.get('coordinates') or []
        desc = (page.get('description') or '').strip()
        record = {'title': title, 'id': page_id}
        if not isinstance(page_id, int) or not title or not coords:
            rejected.append({**record, 'reason':'нет названия или координат'}); continue
        if page_id in EXCLUDE_PAGE_IDS:
            rejected.append({**record, 'reason':EXCLUDE_PAGE_IDS[page_id]}); continue
        coord = next((p for p in coords if p.get('globe') == 'earth' and 'primary' in p), coords[0])
        latitude, longitude = coord.get('lat'), coord.get('lon')
        if not isinstance(latitude, (int, float)) or not isinstance(longitude, (int, float)):
            rejected.append({**record, 'reason':'неверные координаты'}); continue
        if not (abs(latitude-lat) < .20 and abs(longitude-lon) < .40):
            rejected.append({**record, 'reason':'за пределами города'}); continue
        label, why = classify(title, desc)
        if not label:
            rejected.append({**record, 'reason':why, 'description':desc}); continue
        item = {'name':title,'latitude':latitude,'longitude':longitude,'category':label,'description':desc,
                'source':{'provider':'Wikipedia','type':'page','id':page_id,
                          'url':f'https://ru.wikipedia.org/?curid={page_id}','license':LICENSE,
                          'attribution':'Авторы соответствующей статьи Википедии'},
                'tags':{'description_source':page.get('descriptionsource','unknown'),
                        'wikipedia_title':title}}
        key = normalize(title)
        if page_id in seen_ids or any(distance_m(item, old) < 150 for old in names.get(key, [])):
            rejected.append({**record, 'reason':'дубликат'}); continue
        seen_ids.add(page_id); names.setdefault(key, []).append(item); accepted.append(item)
    groups = {}
    for item in accepted: groups.setdefault(item['category'], []).append(item)
    picked = []
    while len(picked) < limit and any(groups.values()):
        for label in ('История','Культура','Искусство','Природа','Религия','Спорт'):
            if groups.get(label) and len(picked) < limit: picked.append(groups[label].pop(0))
    for category in groups.values():
        rejected.extend({'title':item['name'], 'id':item['source']['id'], 'reason':'лимит на город'} for item in category)
    return {'name':city, 'center':{'latitude':lat,'longitude':lon}, 'places':picked,
            'raw_count':len(pages), 'qualified_count':len(accepted)}, rejected


def save(path, data):
    tmp = path.with_suffix('.tmp')
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding='utf-8')
    tmp.replace(path)


def main():
    catalogue = {'schema_version':1,'collected_at_utc':datetime.now(timezone.utc).isoformat(),
                 'endpoint':ENDPOINT,'attribution':'Авторы статей Википедии',
                 'license':LICENSE,'license_url':'https://creativecommons.org/licenses/by-sa/4.0/',
                 'cities':[], 'errors':[]}
    audit = {'cities':[]}
    for index, (name,lat,lon,_) in enumerate(CITIES,1):
        if index > 1: time.sleep(3)
        try:
            raw=get_raw(name,lat,lon,index)
            city, rejected=process(name,lat,lon,raw)
            catalogue['cities'].append(city)
            audit['cities'].append({'name':name,'rejected':rejected})
            print(f'{name}: {len(city["places"])} accepted / {city["raw_count"]} source articles',flush=True)
        except Exception as exc:
            catalogue['errors'].append({'city':name,'error':str(exc)})
            print(f'{name}: failed: {exc}',file=sys.stderr,flush=True)
        save(OUTPUT,catalogue); save(REJECTED,audit)
    print(f'Saved {sum(len(c["places"]) for c in catalogue["cities"])} across {len(catalogue["cities"])} cities: {OUTPUT}',flush=True)


if __name__ == '__main__': main()
