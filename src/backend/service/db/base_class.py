from typing import Any

from sqlalchemy import MetaData
from sqlalchemy.orm import DeclarativeBase
from sqlalchemy.types import JSON


class Base(DeclarativeBase):
    type_annotation_map = {list[str]: JSON, list[dict[str, Any]]: JSON}


Base.metadata = MetaData(schema="dbo")
