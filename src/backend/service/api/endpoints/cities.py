from fastapi import APIRouter, Depends

from ... import crud, schemas
from ..exceptions import CityNotFoundError
from ..responses import CityNotFoundResponse
from . import DbDep
from .security import get_current_user

get_city_response: dict = {"404": CityNotFoundResponse().get_response()}

router = APIRouter()


@router.get(
    path="/",
    response_model=list[schemas.City],
    dependencies=[Depends(get_current_user)],
)
async def get_all_cities(db: DbDep):
    return crud.get_all_cities(db)


@router.get(
    path="/{city_id}",
    response_model=schemas.City,
    dependencies=[Depends(get_current_user)],
    responses=get_city_response,
)
async def get_city(city_id: int, db: DbDep):
    city = crud.get_city(db, city_id=city_id)
    if not city:
        raise CityNotFoundError()
    return city
