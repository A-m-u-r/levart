"""Seed a new database once. Never reset or overwrite an existing catalogue."""
from sqlalchemy import text

from service.db.session import engine

with engine.connect() as conn:
    tables = ('cities', 'places', 'quizzes', 'questions', 'answers', 'question_types_dict')
    counts = {table: conn.execute(text(f'SELECT count(*) FROM dbo.{table}')).scalar_one()
              for table in tables}

if all(count == 0 for count in counts.values()):
    import seed_demo
    seed_demo.main()
elif all(count > 0 for count in counts.values()):
    print('Existing database found; original data preserved.')
else:
    raise SystemExit('Existing database is partially initialized. Refusing to modify it automatically.')
