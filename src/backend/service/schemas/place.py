from typing import Any

from pydantic import BaseModel, ConfigDict


class PlaceBrief(BaseModel):
    """Place scheme for Route scheme (brief information)."""

    model_config = ConfigDict(from_attributes=True)

    place_id: int
    place_name: str
    latitude: float
    longitude: float
    rating: float | None
    description: str
    images: list[str] | None


class PlaceFull(PlaceBrief):
    """Place scheme to get everything about the location."""

    province: str
    locality: str
    street: str | None
    house: str | None
    comments: list[dict[str, Any] | None] | None
