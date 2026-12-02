from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from ..settings import get_config

config = get_config()

engine = create_engine(config.pg_url, pool_pre_ping=True)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
