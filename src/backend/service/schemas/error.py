from typing import Any

from pydantic import BaseModel


class Error(BaseModel):
    error_key: str
    error_message: str
    error_loc: Any | None = None


class ErrorResponse(BaseModel):
    errors: list[Error]
