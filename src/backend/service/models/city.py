from typing import TYPE_CHECKING

from sqlalchemy import Column, ForeignKey, Table
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..db import Base

if TYPE_CHECKING:
    from .quiz import Quiz  # noqa: F401
    from .route import Route


city_to_tag_table = Table(
    "city_tags",
    Base.metadata,
    Column("city_id", ForeignKey("cities.id"), primary_key=True),
    Column("tag_id", ForeignKey("city_tags_dict.id"), primary_key=True),
)

city_to_quiz_table = Table(
    "city_quizzes",
    Base.metadata,
    Column("city_id", ForeignKey("cities.id"), primary_key=True),
    Column("quiz_id", ForeignKey("quizzes.id"), primary_key=True),
)


class City(Base):
    __tablename__ = "cities"

    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str]
    background: Mapped[str]
    description: Mapped[str]

    tags: Mapped[list["CityTag"]] = relationship(secondary=city_to_tag_table)
    quizzes: Mapped[list["Quiz"]] = relationship(secondary=city_to_quiz_table)
    photos: Mapped[list["CityPhoto"]] = relationship(back_populates="city")

    routes: Mapped[list["Route"]] = relationship(back_populates="city")


class CityTag(Base):
    __tablename__ = "city_tags_dict"

    id: Mapped[int] = mapped_column(primary_key=True)
    tag: Mapped[str]


class CityPhoto(Base):
    __tablename__ = "city_photos"

    id: Mapped[int] = mapped_column(primary_key=True)
    url: Mapped[str]
    city_id: Mapped[int] = mapped_column(ForeignKey("cities.id"))

    city: Mapped["City"] = relationship(back_populates="photos")
