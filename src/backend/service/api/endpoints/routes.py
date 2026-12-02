from fastapi import APIRouter, Depends, HTTPException, Request

from ... import crud, models, schemas
from ...algorithm import edit_route, get_city_meta
from ..exceptions import RouteNotFoundError
from ..responses import DeleteRouteResponse, RouteNotFoundResponse
from . import CurrUserDep, DbDep
from .security import get_current_user

read_specific_route_response: dict = {"404": RouteNotFoundResponse().get_response()}
delete_route_response: dict = {"200": DeleteRouteResponse().get_response()}

router = APIRouter()


@router.get(path="", response_model=list[schemas.RouteBrief])
async def read_own_routes(db: DbDep, current_user: CurrUserDep):
    return [
        schemas.RouteBrief.from_tuple(item)
        for item in crud.get_routes_brief(db, current_user.id)
    ]


@router.get(
    path="/{route_id}",
    response_model=schemas.Route,
    responses=read_specific_route_response,
)
async def read_specific_route(route_id: int, db: DbDep, current_user: CurrUserDep):
    db_route = crud.get_route(db, route_id, current_user.id)
    if not db_route:
        raise RouteNotFoundError()
    return db_route


@router.delete(
    path="/{route_id}",
    response_model=schemas.MessageResponse,
    responses=delete_route_response,
)
async def delete_specific_route(route_id: int, db: DbDep, current_user: CurrUserDep):
    crud.delete_route(db, route_id, current_user.id)
    return {"message": "Route deleted successfully"}


@router.post(
    path="/edit",
    response_model=schemas.RouteWithSugs,
    dependencies=[Depends(get_current_user)],
)
async def get_route_with_sugs(
    request: Request, route_editing_result: schemas.RouteEditingInterim, db: DbDep
):
    route = route_editing_result.route
    locs_to_replace = route_editing_result.places_to_replace
    meta_city = get_city_meta(db, route_editing_result.route.city_id)
    if meta_city is None:
        raise HTTPException(status_code=404, detail='В этом городе пока нет мест для маршрута')

    leave_orig_loc: bool = request.app.state.leave_orig_loc
    max_num_sugs: int = request.app.state.max_num_sugs

    day2places: dict[int, list[int]] = {
        one_day_routes.day: [place.place_id for place in one_day_routes.places]
        for one_day_routes in route.one_day_routes
    }

    day2places_and_sugs = edit_route(
        meta_city,
        day2places,
        locs_to_replace,
        leave_orig_loc,
        max_num_sugs,
    )
    edited_days = []
    for day in route.one_day_routes:
        locs_and_sugs = day2places_and_sugs[day.day]
        day_db_sugs_objs: list[list[models.PlaceBrief]] = []
        for loc in locs_and_sugs:
            if isinstance(loc, list):  # Consider only suggestions
                db_sugs_objs = crud.get_places_brief(db, loc)
                day_db_sugs_objs.append(db_sugs_objs)
        remaining = [
            place for idx, place in enumerate(day.places)
            if not isinstance(locs_and_sugs[idx], list)
        ]
        edited_days.append(schemas.OneDayRouteWithSugs(
            id=day.id, day=day.day, places=remaining, sugs=day_db_sugs_objs
        ))
    return schemas.RouteWithSugs(
        id=route.id, user_id=route.user_id, city_id=route.city_id,
        city_name=route.city_name, one_day_routes=edited_days,
    )


@router.patch(
    path="/update",
    response_model=schemas.Route,
    dependencies=[Depends(get_current_user)],
)
async def update_edited_route(
    route_editing_result: schemas.RouteEditingFinal, db: DbDep
):
    db_route = crud.update_user_route(db, route_editing_result)
    return db_route
