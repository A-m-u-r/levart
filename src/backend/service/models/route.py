from typing import TYPE_CHECKING

from sqlalchemy import Column, ForeignKey, Integer, Table, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..db import Base
from .place import PlaceBrief

if TYPE_CHECKING:
    from .city import City
    from .user import UserWithRoutes  # noqa: F401


class Route(Base):
    __tablename__ = "routes"

    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    city_id: Mapped[int] = mapped_column(ForeignKey("cities.id"))

    user: Mapped["UserWithRoutes"] = relationship(back_populates="routes")
    city: Mapped["City"] = relationship(back_populates="routes")
    one_day_routes: Mapped[list["OneDayRoute"]] = relationship(
        back_populates="route", order_by="OneDayRoute.day"
    )

    @property
    def city_name(self) -> str:
        return self.city.name


one_day_route_to_place_table = Table(
    "route_one_day_places",
    Base.metadata,
    Column(
        "one_day_route_id",
        ForeignKey("routes_one_day.id", ondelete="CASCADE"),
        primary_key=True,
    ),
    Column("place_id", ForeignKey("places.id"), primary_key=True),
    Column("position", Integer, nullable=False),
)


class OneDayRoute(Base):
    __tablename__ = "routes_one_day"
    __table_args__ = (UniqueConstraint("day", "route_id"),)

    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    day: Mapped[int]
    route_id: Mapped[int] = mapped_column(ForeignKey("routes.id", ondelete="CASCADE"))

    route: Mapped["Route"] = relationship(back_populates="one_day_routes")
    places: Mapped[list["PlaceBrief"]] = relationship(
        secondary=one_day_route_to_place_table,
        secondaryjoin=one_day_route_to_place_table.c.place_id == PlaceBrief.place_id,
        lazy="joined",
        order_by=one_day_route_to_place_table.c.position,
        viewonly=True,
    )
