"""Remove only rejected records from this import when no user data references them."""
import json
import sys
from pathlib import Path

from sqlalchemy import text
from service.db.session import engine


def ids(path):
    data = json.loads(Path(path).read_text(encoding='utf-8'))
    return {f"wikipedia:ru:page:{place['source']['id']}"
            for city in data['cities'] for place in city['places']
            if place['source'].get('provider') == 'Wikipedia'}


def main(initial, approved):
    rejected = ids(initial) - ids(approved)
    removed, preserved = 0, 0
    with engine.begin() as conn:
        for source_id in rejected:
            row = conn.execute(text('''SELECT c.place_id, p.comments, p.rating
                FROM dbo.levart_catalog c JOIN dbo.place_full p ON p.place_id = c.place_id
                WHERE c.source = 'Wikipedia' AND c.source_id = :source_id
                FOR UPDATE OF p'''), {'source_id': source_id}).first()
            if row is None:
                continue
            place_id, comments, rating = row
            linked = conn.execute(text('SELECT 1 FROM dbo.route_one_day_places WHERE place_id=:id LIMIT 1'),
                                  {'id': place_id}).first()
            if linked or comments is not None or rating is not None:
                preserved += 1
                continue
            conn.execute(text('DELETE FROM dbo.levart_catalog WHERE place_id=:id'), {'id': place_id})
            conn.execute(text('DELETE FROM dbo.place_full WHERE place_id=:id'), {'id': place_id})
            conn.execute(text('DELETE FROM dbo.places WHERE id=:id'), {'id': place_id})
            removed += 1
    print(json.dumps({'rejected_records_removed': removed, 'referenced_or_modified_preserved': preserved}))


if __name__ == '__main__':
    if len(sys.argv) != 3:
        raise SystemExit('Usage: reconcile_import.py initial.json approved.json')
    main(sys.argv[1], sys.argv[2])
