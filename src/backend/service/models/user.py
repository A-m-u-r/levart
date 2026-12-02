from typing import TYPE_CHECKING

from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..db import Base

if TYPE_CHECKING:
    from .route import Route


class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(primary_key=True)
    email: Mapped[str] = mapped_column(unique=True)
    hashed_password: Mapped[str]
    name: Mapped[str | None]
    surname: Mapped[str | None]
    city: Mapped[str | None]
    phone_number: Mapped[str | None]
    avatar_path: Mapped[str | None]
    role: Mapped[str] = mapped_column(default="user")


class UserWithRoutes(User):
    routes: Mapped[list["Route"]] = relationship(
        back_populates="user", cascade="all, delete", passive_deletes=True
    )

    @property
    def as_dict(self):
        return {c.name: getattr(self, c.name) for c in self.__table__.columns}
