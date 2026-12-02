from itertools import chain

from sqlalchemy import Row, case, insert
from sqlalchemy.orm import Session

from .. import models, schemas
from ..db import Base


def create_user_route(
    db: Session,
    day2places: dict[int, list[int]],
    user_id: int,
    city_id: int,
) -> models.Route:
    one_day_routes = [
        models.OneDayRoute(day=day)
        for day in day2places
    ]

    db_route = models.Route(
        user_id=user_id, city_id=city_id, one_day_routes=one_day_routes
    )
    db.add(db_route)
    db.flush()

    route_one_day_places = Base.metadata.tables["dbo.route_one_day_places"]
    one_day_routes_by_day = {
        one_day_route.day: one_day_route for one_day_route in db_route.one_day_routes
    }
    for day, place_ids in day2places.items():
        if place_ids:
            db.execute(
                insert(route_one_day_places),
                [
                    {
                        "one_day_route_id": one_day_routes_by_day[day].id,
                        "place_id": place_id,
                        "position": position,
                    }
                    for position, place_id in enumerate(place_ids)
                ],
            )
    db.commit()
    db.expire_all()
    return get_route(db, db_route.id, user_id)


def get_route(db: Session, route_id: int, user_id: int) -> models.Route | None:
    db_route = (
        db.query(models.Route)
        .filter(models.Route.id == route_id, models.Route.user_id == user_id)
        .first()
    )
    return db_route


def get_routes_brief(db: Session, user_id: int) -> list[Row[tuple[int, str, str]]]:
    db_routes = (
        db.query(models.Route.id, models.City.name, models.City.background)
        .select_from(models.Route)
        .join(models.Route.city)
        .filter(models.Route.user_id == user_id)
        .all()
    )
    return db_routes


def update_user_route(
    db: Session,
    route_editing_result: schemas.RouteEditingFinal,
) -> models.Route:
    places_to_replace = route_editing_result.places_to_replace
    new_places = route_editing_result.new_places
    route = route_editing_result.route

    mapping: dict[int, int] = dict(  # Create mapping beetween old and new places
        zip(
            chain.from_iterable(places_to_replace.values()),
            chain.from_iterable(new_places.values()),
        )
    )

    route_one_day_places = Base.metadata.tables["dbo.route_one_day_places"]
    for day_num, one_day_route in enumerate(route.one_day_routes, 1):
        if places_to_replace[day_num]:
            db.query(route_one_day_places).filter(
                (route_one_day_places.c.one_day_route_id == one_day_route.id)
                & (route_one_day_places.c.place_id.in_(places_to_replace[day_num]))
            ).update(
                {"place_id": case(mapping, value=route_one_day_places.c.place_id)},
                synchronize_session=False,
            )
            db.commit()
    db_route = get_route(
        db, route_editing_result.route.id, route_editing_result.route.user_id
    )
    return db_route


def delete_route(db: Session, route_id: int, user_id: int) -> None:
    db.query(models.Route).filter(
        models.Route.id == route_id, models.Route.user_id == user_id
    ).delete()
    db.commit()
