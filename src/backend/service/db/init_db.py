from sqlalchemy.orm import Session

from . import base  # noqa: F401, pylint: disable=unused-import
from .base_class import Base
from .session import engine


def init_db(db: Session) -> None:
    Base.metadata.create_all(bind=engine)
