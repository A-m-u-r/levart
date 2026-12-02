from sqlalchemy.orm import Session

from .. import models


def get_city_quizzes(db: Session, city_id: int) -> list[models.Quiz]:
    city_quizzes = (  # noqa: ECE001
        db.query(models.Quiz)
        .select_from(models.City)
        .filter(models.City.id == city_id)
        .join(models.City.quizzes)
        .all()
    )
    return city_quizzes
