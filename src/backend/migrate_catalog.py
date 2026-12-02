"""Add catalog metadata without replacing existing places or user routes."""
from sqlalchemy import text

from service.algorithm.demo_data import CITIES
from service.db.session import engine


def main():
    with engine.begin() as conn:
        conn.execute(text('''
            CREATE TABLE IF NOT EXISTS dbo.levart_catalog (
                place_id INTEGER PRIMARY KEY REFERENCES dbo.places(id),
                city_id INTEGER NOT NULL REFERENCES dbo.cities(id),
                theme TEXT NOT NULL,
                source TEXT NOT NULL,
                source_id TEXT UNIQUE,
                source_url TEXT
            )
        '''))
        for city_id, city in CITIES.items():
            for place_id, name, *_rest, theme in city['places']:
                # Only attach metadata when the existing record really is the
                # same demo place. Never overwrite an existing catalog entry.
                conn.execute(text('''
                    INSERT INTO dbo.levart_catalog(place_id, city_id, theme, source)
                    SELECT p.id, :city_id, :theme, 'Levart demo catalogue'
                    FROM dbo.places p JOIN dbo.cities c ON c.id = :city_id
                    WHERE p.id = :place_id AND p.place_name = :name AND c.name = :city_name
                    ON CONFLICT (place_id) DO NOTHING
                '''), {'city_id': city_id, 'place_id': place_id, 'name': name,
                        'city_name': city['name'], 'theme': theme})
    print('Catalog metadata created; existing records preserved.')


if __name__ == '__main__':
    main()
