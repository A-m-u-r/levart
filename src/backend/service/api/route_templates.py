"""Browse and save compact route templates built from the live OSM catalog."""

from math import cos, radians

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import text

from .. import crud, schemas
from .endpoints import CurrUserDep, DbDep
from .endpoints.security import get_current_user

router = APIRouter()

ORDERING_NOTE = (
    "Порядок мест рассчитан по прямой близости между координатами; "
    "он не описывает точные пешеходные дороги."
)

CATALOG_QUERY = """
    SELECT c.id AS city_id, c.name AS city_name,
           p.place_id, p.place_name, p.latitude, p.longitude,
           p.rating, p.description, p.images
    FROM dbo.levart_catalog AS lc
    JOIN dbo.cities AS c ON c.id = lc.city_id
    JOIN dbo.place_full AS p ON p.place_id = lc.place_id
"""


def _distance_sq(a: dict, b: dict, reference_latitude: float) -> float:
    latitude_scale = 111.32
    longitude_scale = latitude_scale * cos(radians(reference_latitude))
    return (
        ((a["latitude"] - b["latitude"]) * latitude_scale) ** 2
        + ((a["longitude"] - b["longitude"]) * longitude_scale) ** 2
    )


def _nearby_order(places: list[dict]) -> list[dict]:
    """Return a deterministic nearest-neighbor order using straight-line distance."""
    usable = [
        place for place in places
        if place.get("latitude") is not None and place.get("longitude") is not None
    ]
    if not usable:
        return []

    center = {
        "latitude": sum(place["latitude"] for place in usable) / len(usable),
        "longitude": sum(place["longitude"] for place in usable) / len(usable),
    }
    reference_latitude = center["latitude"]
    remaining = sorted(
        usable,
        key=lambda place: (
            round(_distance_sq(place, center, reference_latitude), 9),
            place["place_id"],
        ),
    )
    # Only the closest five places become templates; order that small set locally.
    remaining = remaining[:5]
    ordered = [remaining.pop(0)]
    while remaining:
        current = ordered[-1]
        next_place = min(
            remaining,
            key=lambda place: (
                round(_distance_sq(place, current, reference_latitude), 9),
                place["place_id"],
            ),
        )
        ordered.append(next_place)
        remaining.remove(next_place)
    return ordered


def build_city_templates(rows) -> list[dict]:
    """Build up to two nearby-place templates for each catalog city."""
    cities: dict[int, dict] = {}
    for row in rows:
        item = dict(row)
        city_id = item["city_id"]
        city = cities.setdefault(
            city_id,
            {"city_id": city_id, "city_name": item["city_name"], "places": []},
        )
        city["places"].append({
            key: item.get(key)
            for key in (
                "place_id", "place_name", "latitude", "longitude",
                "rating", "description", "images",
            )
        })

    result = []
    for city_id in sorted(cities):
        city = cities[city_id]
        ordered = _nearby_order(city["places"])
        if not ordered:
            continue
        templates = [{
            "template_id": 1,
            "name": "Короткая подборка",
            "ordering_note": ORDERING_NOTE,
            "places": ordered[:3],
        }]
        if len(ordered) >= 4:
            templates.append({
                "template_id": 2,
                "name": "Расширенная подборка",
                "ordering_note": ORDERING_NOTE,
                "places": ordered[:5],
            })
        result.append({
            "city_id": city["city_id"],
            "city_name": city["city_name"],
            "templates": templates,
        })
    return result


def _read_catalog_rows(db, city_id: int | None = None):
    query = CATALOG_QUERY
    params = None
    if city_id is not None:
        query += " WHERE c.id = :city_id"
        params = {"city_id": city_id}
    query += " ORDER BY c.id, p.place_id"
    return db.execute(text(query), params or {}).mappings().all()


@router.get(
    "",
    response_model=list[schemas.CityRouteTemplates],
    dependencies=[Depends(get_current_user)],
)
async def list_route_templates(db: DbDep):
    return build_city_templates(_read_catalog_rows(db))


@router.post(
    "/{city_id}/{template_id}",
    response_model=schemas.Route,
)
async def create_route_from_template(
    city_id: int,
    template_id: int,
    db: DbDep,
    current_user: CurrUserDep,
):
    if template_id not in (1, 2):
        raise HTTPException(status_code=404, detail="Подборка не найдена")
    city_templates = build_city_templates(_read_catalog_rows(db, city_id))
    if not city_templates:
        raise HTTPException(status_code=404, detail="Для города нет мест в каталоге")
    templates = city_templates[0]["templates"]
    selected = next(
        (template for template in templates if template["template_id"] == template_id),
        None,
    )
    if selected is None:
        raise HTTPException(status_code=404, detail="Подборка не найдена")
    place_ids = [place["place_id"] for place in selected["places"]]
    return crud.create_user_route(db, {1: place_ids}, current_user.id, city_id)
