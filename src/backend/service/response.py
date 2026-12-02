import json
from http import HTTPStatus
from typing import Any

from fastapi.responses import JSONResponse
from pydantic import BaseModel

from .schemas import Error


class EnchancedJSONEncoder(json.JSONEncoder):
    def default(self, o: Any) -> Any:
        if isinstance(o, BaseModel):
            return o.model_dump()
        try:
            json.dumps(o)
        except TypeError:
            return str(o)
        return super().default(o)


class DataclassJSONResponse(JSONResponse):
    media_type = "application/json"

    def render(self, content: Any) -> bytes:
        return json.dumps(
            content,
            ensure_ascii=False,
            allow_nan=False,
            indent=None,
            separators=(",", ":"),
            cls=EnchancedJSONEncoder,
        ).encode("utf-8")


def create_response(
    status_code: int,
    message: str | None = None,
    data: Any | None = None,
    errors: list[Error] | None = None,
) -> JSONResponse:
    content: dict[str, Any] = {}
    if message:
        content["message"] = message
    if data:
        content["data"] = data
    if errors:
        content["errors"] = errors

    return DataclassJSONResponse(content, status_code=status_code)


def server_error(errors: list[Error]) -> JSONResponse:
    return create_response(HTTPStatus.INTERNAL_SERVER_ERROR, errors=errors)
