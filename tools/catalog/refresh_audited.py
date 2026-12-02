"""Rebuild reviewed candidate lists from cached source responses, without network."""
import json
from datetime import datetime, timezone
import collect_wikipedia as source

cities, rejected = [], []
for index, (name, lat, lon, _) in enumerate(source.CITIES, 1):
    path = source.RAW / f'{index:02}.json'
    if not path.exists():
        continue
    city, rejects = source.process(name, lat, lon, json.loads(path.read_text(encoding='utf-8')))
    cities.append(city)
    rejected.append({'name': name, 'rejected': rejects})
result = {'schema_version': 1, 'collected_at_utc': datetime.now(timezone.utc).isoformat(),
          'endpoint': source.ENDPOINT, 'attribution': 'Авторы статей Википедии',
          'license': source.LICENSE, 'license_url': 'https://creativecommons.org/licenses/by-sa/4.0/',
          'cities': cities, 'errors': []}
source.save(source.ROOT / 'wikipedia_audited.json', result)
source.save(source.ROOT / 'wikipedia_audited_rejected.json', {'cities': rejected})
previous_path = source.ROOT / 'wikipedia_catalog.json'
if previous_path.exists():
    previous = json.loads(previous_path.read_text(encoding='utf-8'))
    approved_ids = {p['source']['id'] for city in cities for p in city['places']}
    excluded = [{'city': city['name'], 'pageid': p['source']['id'], 'name': p['name'],
                 'description': p['description'], 'url': p['source']['url']}
                for city in previous['cities'] for p in city['places'] if p['source']['id'] not in approved_ids]
    source.save(source.ROOT / 'wikipedia_audit_exclusions.json',
                {'description': 'Previously accepted source pages now excluded. Check batch and foreign keys before changes.',
                 'excluded': excluded})
for city in cities:
    print(city['name'], len(city['places']))
print('TOTAL', sum(len(city['places']) for city in cities))
