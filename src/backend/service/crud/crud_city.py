from sqlalchemy.orm import Session

from .. import models


def get_all_cities(db: Session) -> list[models.City]:
    cities = db.query(models.City).all()
    return cities


def get_city(db: Session, city_id: int) -> models.City:
    city = db.query(models.City).filter(models.City.id == city_id).first()
    return city
