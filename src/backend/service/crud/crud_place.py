from sqlalchemy.orm import Session

from .. import models


def get_place_full(db: Session, place_id: int) -> models.PlaceFull | None:
    place = (
        db.query(models.PlaceFull).filter(models.PlaceFull.place_id == place_id).first()
    )
    return place


def get_places_brief(db: Session, place_ids: list[int]) -> list[models.PlaceBrief]:
    places = (
        db.query(models.PlaceBrief)
        .filter(models.PlaceBrief.place_id.in_(place_ids))
        .all()
    )
    return places
