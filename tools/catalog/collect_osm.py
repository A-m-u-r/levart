"""Collect a small, attributed OSM tourism catalogue; never writes to the app DB.

Public Overpass endpoint: one city at a time, cache on disk, retry with backoff.
Run with: python collect_osm.py
The JSON is raw public OSM source data, with no generated descriptions.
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

ROOT = Path(__file__).resolve().parent
RAW = ROOT / 'raw'
ENDPOINT = 'https://maps.mail.ru/osm/tools/overpass/api/interpreter'
USER_AGENT = 'LevartLocalCatalog/1.0 (small non-commercial prototype; OSM data collection)'
LICENSE = 'Open Database License (ODbL) 1.0'
CITIES = [
    ('Москва', 55.7558, 37.6173, 9000),
    ('Санкт-Петербург', 59.9343, 30.3351, 9000),
    ('Казань', 55.7961, 49.1064, 8000),
    ('Екатеринбург', 56.8389, 60.6057, 8000),
    ('Нижний Новгород', 56.2965, 43.9361, 8000),
    ('Сочи', 43.5855, 39.7231, 8000),
    ('Калининград', 54.7104, 20.4522, 8000),
    ('Ярославль', 57.6261, 39.8845, 8000),
    ('Тюмень', 57.1530, 65.5343, 8000),
    ('Великий Новгород', 58.5214, 31.2755, 8000),
]
STOP_WORDS = re.compile(r'^(туалет|остановка|парковка|фонтанчик|смотровая труба)\b', re.I)


def build_query(lat, lon, radius):
    area = f'(around:{radius},{lat},{lon})'
    return f'''[out:json][timeout:60];(
      nwr["tourism"~"^(museum|attraction|gallery|viewpoint)$"]["name"]{area};
      nwr["historic"~"^(castle|monument|memorial|archaeological_site|fort|manor)$"]["name"]{area};
      nwr["leisure"~"^(park|garden)$"]["name"]{area};
      nwr["building"~"^(cathedral|church)$"]["name"]["wikidata"]{area};
      nwr["leisure"="stadium"]["name"]["wikidata"]{area};
    );out center tags;'''


def request(city, lat, lon, radius, index):
    RAW.mkdir(parents=True, exist_ok=True)
    path = RAW / f'{index:02}.json'
    if path.exists():
        with path.open(encoding='utf-8') as fp:
            data = json.load(fp)
        print(f'{city}: cached {len(data.get("elements", []))} raw objects', flush=True)
        return data
    body = urlencode({'data': build_query(lat, lon, radius)}).encode('utf-8')
    req = Request(ENDPOINT, data=body, headers={'User-Agent': USER_AGENT, 'Accept': 'application/json'})
    last_error = None
    for attempt in range(3):
        try:
            with urlopen(req, timeout=100) as response:
                data = json.load(response)
            if not isinstance(data.get('elements'), list):
                raise ValueError('Overpass response has no elements array')
            tmp = path.with_suffix('.tmp')
            tmp.write_text(json.dumps(data, ensure_ascii=False), encoding='utf-8')
            tmp.replace(path)
            print(f'{city}: retrieved {len(data["elements"])} raw objects', flush=True)
            return data
        except (HTTPError, URLError, TimeoutError, ValueError, OSError) as exc:
            last_error = exc
            print(f'{city}: attempt {attempt + 1} failed: {exc}', file=sys.stderr, flush=True)
            if attempt < 2:
                time.sleep(8 * (attempt + 1))
    raise RuntimeError(f'{city}: unable to retrieve data after three attempts') from last_error


def category(tags):
    if tags.get('leisure') == 'stadium': return 'Спорт'
    if tags.get('building') in ('cathedral', 'church'): return 'Религия'
    if tags.get('historic'): return 'История'
    if tags.get('leisure') in ('park', 'garden'): return 'Природа'
    if tags.get('tourism') == 'museum': return 'Культура'
    if tags.get('tourism') == 'gallery': return 'Искусство'
    if tags.get('tourism') == 'viewpoint': return 'Природа'
    return 'Развлечения'


def normalized_name(name):
    return re.sub(r'[^\w]+', '', unicodedata.normalize('NFKC', name).casefold())


def distance_m(a, b):
    return 111_000 * math.hypot(a['latitude'] - b['latitude'],
                                 (a['longitude'] - b['longitude']) * math.cos(math.radians(a['latitude'])))


def process(city, lat, lon, data, limit=120):
    candidates = []
    for item in data['elements']:
        tags = item.get('tags') or {}
        name = (tags.get('name:ru') or tags.get('name') or '').strip()
        pos = item if item.get('type') == 'node' else item.get('center', {})
        latitude, longitude = pos.get('lat'), pos.get('lon')
        if (not name or len(name) < 3 or not re.search(r'[А-Яа-яЁё]', name)
                or STOP_WORDS.search(name) or not isinstance(latitude, (int, float))
                or not isinstance(longitude, (int, float))
                or tags.get('access') in ('private', 'no')
                or tags.get('disused') == 'yes' or tags.get('abandoned') == 'yes'):
            continue
        if not (abs(latitude-lat) < .20 and abs(longitude-lon) < .40):
            continue
        osm_type, osm_id = item.get('type'), item.get('id')
        if osm_type not in ('node', 'way', 'relation') or not isinstance(osm_id, int):
            continue
        source_tags = {k: v for k, v in tags.items() if isinstance(v, str)}
        category_name = category(tags)
        # A linked knowledge-base item is a useful quality signal, never proof of access.
        score = 10 * bool(tags.get('wikipedia')) + 8 * bool(tags.get('wikidata'))
        score += 3 * bool(tags.get('website') or tags.get('contact:website'))
        score += 2 * bool(tags.get('description:ru') or tags.get('description'))
        candidates.append({
            'name': name, 'latitude': latitude, 'longitude': longitude,
            'category': category_name, 'description': tags.get('description:ru') or tags.get('description') or None,
            'source': {'provider': 'OpenStreetMap', 'type': osm_type, 'id': osm_id,
                       'url': f'https://www.openstreetmap.org/{osm_type}/{osm_id}',
                       'license': LICENSE, 'attribution': '© OpenStreetMap contributors'},
            'tags': source_tags, '_score': score,
        })
    candidates.sort(key=lambda x: (-x['_score'], x['name'].casefold(), x['source']['id']))
    seen_ids, seen_wikidata = set(), set()
    by_name = {}
    unique = []
    for item in candidates:
        key = (item['source']['type'], item['source']['id'])
        wiki = item['tags'].get('wikidata')
        normalized = normalized_name(item['name'])
        if key in seen_ids or (wiki and wiki in seen_wikidata):
            continue
        # Same name alone can refer to distinct venues; deduplicate only nearby copies.
        if any(distance_m(item, old) < 180 for old in by_name.get(normalized, [])):
            continue
        seen_ids.add(key)
        if wiki: seen_wikidata.add(wiki)
        by_name.setdefault(normalized, []).append(item)
        unique.append(item)
    # Round-robin categories prevents one type (e.g. monuments) dominating a city.
    categories = {}
    for item in unique:
        categories.setdefault(item['category'], []).append(item)
    selected = []
    while len(selected) < limit and any(categories.values()):
        for label in ('История', 'Культура', 'Искусство', 'Природа', 'Развлечения', 'Религия', 'Спорт'):
            if categories.get(label) and len(selected) < limit:
                item = categories[label].pop(0)
                item.pop('_score', None)
                selected.append(item)
    return {'name': city, 'center': {'latitude': lat, 'longitude': lon}, 'places': selected,
            'raw_count': len(data['elements']), 'qualified_count': len(unique)}


def main():
    cities, errors = [], []
    for index, (name, lat, lon, radius) in enumerate(CITIES, 1):
        if index > 1:
            time.sleep(3)  # Deliberately keep public endpoint load low.
        try:
            raw = request(name, lat, lon, radius, index)
            city = process(name, lat, lon, raw)
            cities.append(city)
            print(f'{name}: kept {len(city["places"])} unique named objects', flush=True)
        except Exception as exc:
            errors.append({'city': name, 'error': str(exc)})
            print(f'{name}: failed: {exc}', file=sys.stderr, flush=True)
    result = {'schema_version': 1, 'collected_at_utc': datetime.now(timezone.utc).isoformat(),
              'endpoint': ENDPOINT, 'attribution': '© OpenStreetMap contributors',
              'license': LICENSE, 'license_url': 'https://www.openstreetmap.org/copyright',
              'cities': cities, 'errors': errors}
    output = ROOT / 'osm_catalog.json'
    tmp = output.with_suffix('.tmp')
    tmp.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    tmp.replace(output)
    print(f'Saved {sum(len(c["places"]) for c in cities)} objects across {len(cities)} cities to {output}', flush=True)
    if errors: raise SystemExit(1)


if __name__ == '__main__': main()
