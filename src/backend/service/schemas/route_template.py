from pydantic import BaseModel

from .place import PlaceBrief


class RouteTemplate(BaseModel):
    template_id: int
    name: str
    ordering_note: str
    places: list[PlaceBrief]


class CityRouteTemplates(BaseModel):
    city_id: int
    city_name: str
    templates: list[RouteTemplate]
