from sqlalchemy.orm import Session

from .. import models, schemas


def create_user(db: Session, email: str, hashed_password: str) -> models.User:
    db_user = models.User(email=email, hashed_password=hashed_password)
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user


def get_user_by_email(db: Session, email: str) -> models.User | None:
    db_user = db.query(models.User).where(models.User.email == email).first()
    return db_user


def get_user_by_id(db: Session, user_id: int) -> models.User | None:
    db_user = db.query(models.User).where(models.User.id == user_id).first()
    return db_user


def update_user(
    db: Session,
    user_id: int,
    data_to_update: schemas.UserUpdate | schemas.UserPictureUpdate,
) -> None:
    db.query(models.User).filter(models.User.id == user_id).update(
        data_to_update.model_dump(), synchronize_session=False  # type:ignore[arg-type]
    )
    db.commit()


def delete_user(db: Session, user_id: int) -> None:
    db.query(models.User).filter(models.User.id == user_id).delete()
    db.commit()
