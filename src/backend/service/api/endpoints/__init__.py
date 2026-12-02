from typing import Annotated

from fastapi import Depends
from sqlalchemy.orm import Session

from ... import schemas
from ..deps import get_db
from .security import get_current_user

DbDep = Annotated[Session, Depends(get_db)]
CurrUserDep = Annotated[schemas.User, Depends(get_current_user)]
