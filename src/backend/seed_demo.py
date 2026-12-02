"""Insert the local demo catalogue into an empty catalogue, preserving users."""
import json

from sqlalchemy import text

from service.algorithm.demo_data import CITIES
from service.db.session import SessionLocal


def main():
    db = SessionLocal()
    try:
        # Never overwrite existing user content or silently replace a catalogue.
        for table in ('cities', 'places', 'quizzes', 'questions', 'answers', 'question_types_dict'):
            if db.execute(text(f'SELECT count(*) FROM dbo.{table}')).scalar_one():
                raise RuntimeError(f'{table} is not empty; refusing to overwrite the catalogue')

        db.execute(text("INSERT INTO dbo.quizzes (id, name) VALUES (1, :name)"), {'name': 'План путешествия'})
        db.execute(text("INSERT INTO dbo.question_types_dict (id, type) VALUES (1, 'single_to_choose'), (2, 'single_to_input')"))
        db.execute(text("INSERT INTO dbo.questions (id, question, quiz_id, question_type_id) VALUES (1, :pace, 1, 1), (2, :days, 1, 2)"),
                   {'pace': 'Какой темп прогулки вам подходит?', 'days': 'На сколько дней вы планируете путешествие?'})
        for answer_id, label in enumerate(('Спокойный', 'Умеренный', 'Активный', 'Очень активный'), 1):
            db.execute(text('INSERT INTO dbo.answers (id, answer, question_id) VALUES (:id, :answer, 1)'),
                       {'id': answer_id, 'answer': label})
        for city_id, city in CITIES.items():
            db.execute(text('INSERT INTO dbo.cities (id, name, background, description) VALUES (:id, :name, :background, :description)'),
                       {'id': city_id, **{k: city[k] for k in ('name', 'background', 'description')}})
            db.execute(text('INSERT INTO dbo.city_quizzes (city_id, quiz_id) VALUES (:id, 1)'), {'id': city_id})
            for place_id, name, lat, lon, description, _ in city['places']:
                images = None
                if place_id in (4, 11):
                    images = json.dumps(['http://10.0.2.2:8080/' + city['background']])
                db.execute(text('INSERT INTO dbo.places (id, place_name) VALUES (:id, :name)'), {'id': place_id, 'name': name})
                db.execute(text('''INSERT INTO dbo.place_full
                    (place_id, place_name, latitude, longitude, rating, description, images, province, locality, street, house, comments)
                    VALUES (:id, :name, :lat, :lon, NULL, :description, CAST(:images AS json), :city, :city, NULL, NULL, NULL)'''),
                    {'id': place_id, 'name': name, 'lat': lat, 'lon': lon, 'description': description,
                     'images': images, 'city': city['name']})
        for table, column in (('cities', 'id'), ('places', 'id'), ('quizzes', 'id'),
                              ('questions', 'id'), ('answers', 'id'), ('question_types_dict', 'id')):
            db.execute(text(f"SELECT setval(pg_get_serial_sequence('dbo.{table}', '{column}'), (SELECT max({column}) FROM dbo.{table}), true)"))
        db.commit()
        print(f'Added {len(CITIES)} cities and {sum(len(c["places"]) for c in CITIES.values())} places.')
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()


if __name__ == '__main__':
    main()
