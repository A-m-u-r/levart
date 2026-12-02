from pydantic import BaseModel, ConfigDict
from typing_extensions import Self

from .place import PlaceBrief


class OneDayRoute(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    day: int
    places: list[PlaceBrief]


class OneDayRouteWithSugs(OneDayRoute):
    id: int
    day: int
    places: list[PlaceBrief]
    sugs: list[list[PlaceBrief]]


class RouteWithSugs(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    user_id: int
    city_id: int
    city_name: str
    one_day_routes: list[OneDayRouteWithSugs]


class Route(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    user_id: int
    city_id: int
    city_name: str
    one_day_routes: list[OneDayRoute]


class CustomBaseModel(BaseModel):
    @classmethod
    def from_tuple(cls, tpl) -> Self:
        return cls(**dict(zip(cls.model_fields.keys(), tpl)))


class RouteBrief(CustomBaseModel):
    id: int
    city_name: str
    background: str


class RouteEditingInterim(BaseModel):
    route: Route
    places_to_replace: dict[int, list[int]]


class RouteEditingFinal(RouteEditingInterim):
    new_places: dict[int, list[int]]
