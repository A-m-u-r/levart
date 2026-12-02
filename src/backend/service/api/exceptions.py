from collections.abc import Sequence
from http import HTTPStatus


class AppError(Exception):
    def __init__(
        self,
        status_code: int,
        error_key: str,
        error_message: str = "",
        error_loc: Sequence[str] | None = None,
    ) -> None:
        self.error_key = error_key
        self.error_message = error_message
        self.error_loc = error_loc
        self.status_code = status_code
        super().__init__()


class CityNotFoundError(AppError):
    def __init__(
        self,
        status_code: int = HTTPStatus.NOT_FOUND,
        error_key: str = "city_not_found",
        error_message: str = "Unknown city",
        error_loc: Sequence[str] | None = None,
    ):
        super().__init__(status_code, error_key, error_message, error_loc)


class PlaceNotFoundError(AppError):
    def __init__(
        self,
        status_code: int = HTTPStatus.NOT_FOUND,
        error_key: str = "place_not_found",
        error_message: str = "Unknown place",
        error_loc: Sequence[str] | None = None,
    ):
        super().__init__(status_code, error_key, error_message, error_loc)


class RouteNotFoundError(AppError):
    def __init__(
        self,
        status_code: int = HTTPStatus.NOT_FOUND,
        error_key: str = "route_not_found",
        error_message: str = "Route doesn't exist",
        error_loc: Sequence[str] | None = None,
    ):
        super().__init__(status_code, error_key, error_message, error_loc)


class PasswordNotValid(AppError):
    def __init__(
        self,
        status_code: int = HTTPStatus.UNAUTHORIZED,
        error_key: str = "password_not_valid",
        error_message: str = "The entered password is incorrect",
        error_loc: Sequence[str] | None = None,
    ):
        super().__init__(status_code, error_key, error_message, error_loc)


class EmailAlreadyRegistered(AppError):
    def __init__(
        self,
        status_code: int = HTTPStatus.CONFLICT,
        error_key: str = "email_already_registered",
        error_message: str = "The entered email already registered",
        error_loc: Sequence[str] | None = None,
    ):
        super().__init__(status_code, error_key, error_message, error_loc)


class UnsupportedMediaType(AppError):
    def __init__(
        self,
        status_code: int = HTTPStatus.UNSUPPORTED_MEDIA_TYPE,
        error_key: str = "unsuported_media_type",
        error_message: str = "File with this extension couldn't be uploaded",
        error_loc: Sequence[str] | None = None,
    ):
        super().__init__(status_code, error_key, error_message, error_loc)


class FileTooLarge(AppError):
    def __init__(
        self,
        status_code: int = HTTPStatus.REQUEST_ENTITY_TOO_LARGE,
        error_key: str = "file_too_large",
        error_message: str = "Uploaded file is too large",
        error_loc: Sequence[str] | None = None,
    ):
        super().__init__(status_code, error_key, error_message, error_loc)
