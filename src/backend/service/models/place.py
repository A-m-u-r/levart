from typing import Any

from sqlalchemy import ForeignKey
from sqlalchemy.orm import Mapped, mapped_column

from ..db import Base


class PlaceNames(Base):
    __tablename__ = "places"

    id: Mapped[int] = mapped_column(primary_key=True)
    place_name: Mapped[str]


class PlaceBrief(Base):
    __tablename__ = "place_full"

    place_id: Mapped[int] = mapped_column(ForeignKey("places.id"), primary_key=True)
    place_name: Mapped[str]
    latitude: Mapped[float]
    longitude: Mapped[float]
    rating: Mapped[float | None]
    description: Mapped[str]
    images: Mapped[list[str] | None]


class PlaceFull(PlaceBrief):
    province: Mapped[str]
    locality: Mapped[str]
    street: Mapped[str | None]
    house: Mapped[str | None]
    comments: Mapped[list[dict[str, Any]] | None]
