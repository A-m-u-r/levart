"""Append attributed, validated tourism data without overwriting user content."""
import json
import math
import re
import sys
import unicodedata
from pathlib import Path

THEMES = {'Здоровье', 'Искусство', 'История', 'Культура', 'Набережная',
          'Природа', 'Развлечения', 'Религия', 'Спорт'}


def normalized_name(value):
    return re.sub(r'[^\w]+', '', unicodedata.normalize('NFKC', value).casefold())


def name_variants(value):
    variants = {normalized_name(value), normalized_name(re.sub(r'\([^)]*\)', '', value))}
    variants.update(normalized_name(part) for part in re.findall(r'\(([^)]{2,6})\)', value)
                    if part.isalpha() and part.isupper())
    return variants - {''}


def is_duplicate(name, latitude, longitude, existing):
    keys = name_variants(name)
    for other_name, other_lat, other_lon in existing:
        distance = 111000 * math.hypot(latitude - other_lat,
                                      (longitude - other_lon) * math.cos(math.radians(latitude)))
        if distance < 180 and keys.intersection(name_variants(other_name)):
            return True
    return False


def import_file(path):
    from sqlalchemy import text
    from service.db.session import engine

    data = json.loads(Path(path).read_text(encoding='utf-8'))
    report = {'cities_added': 0, 'places_added': 0, 'duplicates_skipped': 0, 'invalid_skipped': 0}
    with engine.begin() as conn:
        if not conn.execute(text('SELECT 1 FROM dbo.quizzes WHERE id=1')).first():
            raise RuntimeError('Base questionnaire is missing')
        for city in data['cities']:
            name = city.get('name', '').strip()
            places = city.get('places', [])
            if not name or not isinstance(places, list) or len(places) < 5:
                continue
            city_id = conn.execute(text('SELECT id FROM dbo.cities WHERE name = :name'), {'name': name}).scalar()
            if city_id is None:
                city_id = conn.execute(text('''INSERT INTO dbo.cities(name, background, description)
                    VALUES (:name, 'static/demo/city-placeholder.png', :description) RETURNING id'''),
                    {'name': name, 'description': f'Места для прогулок и путешествий: {name}.'}).scalar_one()
                report['cities_added'] += 1
            conn.execute(text('''INSERT INTO dbo.city_quizzes(city_id,quiz_id) VALUES (:city,1)
                ON CONFLICT DO NOTHING'''), {'city': city_id})
            existing = list(conn.execute(text('''SELECT p.place_name,p.latitude,p.longitude
                FROM dbo.place_full p JOIN dbo.levart_catalog c ON c.place_id=p.place_id
                WHERE c.city_id=:city'''), {'city': city_id}).all())
            for place in places:
                place_name = (place.get('name') or '').strip()
                lat, lon, theme = place.get('latitude'), place.get('longitude'), place.get('category')
                src = place.get('source') or {}
                provider, src_type, src_id = src.get('provider'), src.get('type'), src.get('id')
                osm = provider == 'OpenStreetMap' and src_type in ('node', 'way', 'relation') and isinstance(src_id, int)
                wikipedia = provider == 'Wikipedia' and src_type == 'page' and isinstance(src_id, int)
                if (not place_name or not isinstance(lat, (int, float)) or not isinstance(lon, (int, float))
                        or not 40 <= lat <= 80 or not 19 <= lon <= 180 or theme not in THEMES
                        or not (osm or wikipedia)):
                    report['invalid_skipped'] += 1
                    continue
                source_id = f"{'osm' if osm else 'wikipedia:ru'}:{src_type}:{src_id}"
                already = conn.execute(text('SELECT 1 FROM dbo.levart_catalog WHERE source_id=:id'), {'id': source_id}).first()
                if already or is_duplicate(place_name, lat, lon, existing):
                    report['duplicates_skipped'] += 1
                    continue
                source_url = (f'https://www.openstreetmap.org/{src_type}/{src_id}' if osm
                              else f'https://ru.wikipedia.org/?curid={src_id}')
                description = (place.get('description') or '').strip()
                attribution = ('© OpenStreetMap contributors, ODbL' if osm
                               else 'Википедия, CC BY-SA 4.0')
                description = (description[:1500] + '\n\n' if description else '') + f'Источник: {attribution}. {source_url}'
                tags = place.get('tags') or {}
                place_id = conn.execute(text('INSERT INTO dbo.places(place_name) VALUES (:name) RETURNING id'),
                                        {'name': place_name}).scalar_one()
                conn.execute(text('''INSERT INTO dbo.place_full(place_id, place_name, latitude, longitude,
                    rating, description, images, province, locality, street, house, comments)
                    VALUES (:id,:name,:lat,:lon,NULL,:description,NULL,:city,:city,:street,:house,NULL)'''),
                    {'id': place_id, 'name': place_name, 'lat': lat, 'lon': lon, 'description': description,
                     'city': name, 'street': tags.get('addr:street'), 'house': tags.get('addr:housenumber')})
                conn.execute(text('''INSERT INTO dbo.levart_catalog(place_id,city_id,theme,source,source_id,source_url)
                    VALUES (:id,:city,:theme,:source,:source_id,:url)'''),
                    {'id': place_id, 'city': city_id, 'theme': theme, 'source': provider, 'source_id': source_id, 'url': source_url})
                existing.append((place_name, lat, lon))
                report['places_added'] += 1
    return report


if __name__ == '__main__':
    if len(sys.argv) != 2:
        raise SystemExit('Usage: python import_catalog.py catalogue.json')
    print(json.dumps(import_file(sys.argv[1]), ensure_ascii=False))
