from fastapi import APIRouter, Depends

from ... import crud, schemas
from ..exceptions import PlaceNotFoundError
from ..responses import PlaceNotFoundResponse
from . import DbDep
from .security import get_current_user

get_place_response: dict = {"404": PlaceNotFoundResponse().get_response()}

router = APIRouter()


@router.get(
    path="/{place_id}",
    response_model=schemas.PlaceFull,
    dependencies=[Depends(get_current_user)],
    responses=get_place_response,
)
async def get_place(place_id: int, db: DbDep):
    place = crud.get_place_full(db, place_id)
    if not place:
        raise PlaceNotFoundError()
    return place
