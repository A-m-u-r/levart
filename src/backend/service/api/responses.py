from abc import ABC, abstractmethod
from typing import Any, TypeAlias

from ..schemas import Error, ErrorResponse, MessageResponse

ResponseModels: TypeAlias = type[ErrorResponse] | type[MessageResponse]


class Response(ABC):
    model: ResponseModels
    description: str
    content: dict[str, Any]

    @abstractmethod
    def get_response(self) -> dict[str, Any]:
        pass


class GeneralErrorResponse(Response):
    def __init__(self) -> None:
        self.model: type[ErrorResponse] = ErrorResponse
        self.description: str = "Error"
        self.content: dict[str, Any] = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="string",
                            error_message="string",
                            error_loc=None,
                        )
                    ]
                )
            }
        }

    def get_response(self) -> dict[str, Any]:
        """Return Response in correct format"""
        return {
            "model": self.model,
            "description": self.description,
            "content": self.content,
        }


class GeneralMessageResponse(Response):
    def __init__(self) -> None:
        self.model: type[MessageResponse] = MessageResponse
        self.description: str = "Successful Response"
        self.content: dict[str, Any] = {
            "application/json": {"example": MessageResponse(message="string")}
        }

    def get_response(self) -> dict[str, Any]:
        """Return Response in correct format"""
        return {
            "model": self.model,
            "description": self.description,
            "content": self.content,
        }


#################################################################################
# Error Responses                                                               #
#################################################################################


class AuthorizationResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Unauthorized"
        self.content = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="http_error",
                            error_message="Not authenticated",
                            error_loc=None,
                        )
                    ]
                )
            }
        }


class LoginResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Unauthorized"
        self.content = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="http_error",
                            error_message="Incorrect email or password",
                            error_loc=None,
                        )
                    ]
                )
            }
        }


class CityNotFoundResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Not Found"
        self.content = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="city_not_found",
                            error_message="Unknown City",
                            error_loc=None,
                        )
                    ]
                )
            }
        }


class PlaceNotFoundResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Not Found"
        self.content = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="place_not_found",
                            error_message="Unknown Place",
                            error_loc=None,
                        )
                    ]
                )
            }
        }


class RouteNotFoundResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Not Found"
        self.content = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="route_not_found",
                            error_message="This user doesn't have this route",
                            error_loc=None,
                        )
                    ]
                )
            }
        }


class EmailAlreadyRegisteredResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Conflict"
        self.content = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="email_already_registered",
                            error_message="The entered email already registered",
                            error_loc=None,
                        )
                    ]
                )
            }
        }


class PasswordNotValidResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Unauthorized"
        self.content = {
            "application/json": {
                "examples": {
                    "example_1": {
                        "summary": "Unauthorized",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="Not auetinficated",
                                    error_loc=None,
                                )
                            ]
                        ),
                    },
                    "example_2": {
                        "summary": "Incorrect password",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="password_not_valid",
                                    error_message="The entered password is incorrect",
                                    error_loc=None,
                                )
                            ]
                        ),
                    },
                }
            },
        }


class UnsupportedMediaTypeResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Unsupported Media Type"
        self.content = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="unsuported_media_type",
                            error_message="File with this extension couldn't be uploaded",
                            error_loc=None,
                        )
                    ]
                )
            }
        }


class FileTooLargeResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Request Entity Too Large"
        self.content = {
            "application/json": {
                "example": ErrorResponse(
                    errors=[
                        Error(
                            error_key="file_too_large",
                            error_message="Uploaded file is too large",
                            error_loc=None,
                        )
                    ]
                )
            }
        }


#################################################################################
# Validation Error Responses                                                    #
#################################################################################


class EmailValidationResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Unprocessable Entity"
        self.content: dict[str, object] = {
            "application/json": {
                "examples": {
                    "example_1": {
                        "summary": "It must have exactly one @-sign",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="value is not a valid email address: "
                                    "The email address is not valid. It must have "
                                    "exactly one @-sign.",
                                    error_loc=["body", "email"],
                                )
                            ]
                        ),
                    },
                    "example_2": {
                        "summary": "There must be something before the @-sign",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="value is not a valid email address: "
                                    "There must be something before the @-sign.",
                                    error_loc=["body", "email"],
                                )
                            ]
                        ),
                    },
                    "example_3": {
                        "summary": "It cannot have a period immediately after the @-sign",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="value is not a valid email address: "
                                    "An email address cannot have a period immediately "
                                    "after the @-sign.",
                                    error_loc=["body", "email"],
                                )
                            ]
                        ),
                    },
                    "example_4": {
                        "summary": "It should have a period",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="value is not a valid email address: "
                                    "The part after the @-sign is not valid. "
                                    "It should have a period.",
                                    error_loc=["body", "email"],
                                )
                            ]
                        ),
                    },
                    "example_5": {
                        "summary": "It cannot end with a period",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="value is not a valid email address: "
                                    "An email address cannot end with a period.",
                                    error_loc=["body", "email"],
                                )
                            ]
                        ),
                    },
                }
            },
        }


class PasswordValidationResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Unprocessable Entity"
        self.content: dict[str, object] = {
            "application/json": {
                "examples": {
                    "example_1": {
                        "summary": "Passwords are the same",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="New password must be different",
                                    error_loc=["body", "new_password"],
                                )
                            ]
                        ),
                    },
                    "example_2": {
                        "summary": "Passwords are different",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="Passwords don't match",
                                    error_loc=["body", "new_password_again"],
                                )
                            ]
                        ),
                    },
                }
            },
        }


class PhoneNumberValidationResponse(GeneralErrorResponse):
    def __init__(self) -> None:
        super().__init__()
        self.description: str = "Error: Unprocessable Entity"
        self.content: dict[str, object] = {
            "application/json": {
                "examples": {
                    "example_1": {
                        "summary": "Phone number is not valid",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="value_error",
                                    error_message="value is not a valid phone number",
                                    error_loc=["body", "phone_number"],
                                )
                            ]
                        ),
                    },
                    "example_2": {
                        "summary": "String is too short",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="string_too_short",
                                    error_message="String should have at least "
                                    "7 characters",
                                    error_loc=["body", "phone_number"],
                                )
                            ]
                        ),
                    },
                    "example_3": {
                        "summary": "String is too long",
                        "value": ErrorResponse(
                            errors=[
                                Error(
                                    error_key="string_too_long",
                                    error_message="String should have at most "
                                    "64 characters",
                                    error_loc=["body", "phone_number"],
                                )
                            ]
                        ),
                    },
                }
            },
        }


#################################################################################
# Message Responses                                                             #
#################################################################################


class ChangePasswordResponse(GeneralMessageResponse):
    def __init__(self) -> None:
        super().__init__()
        self.content = {
            "application/json": {
                "example": MessageResponse(message="The password changed successfully")
            }
        }


class UpdateUserProfileResponse(GeneralMessageResponse):
    def __init__(self) -> None:
        super().__init__()
        self.content = {
            "application/json": {
                "example": MessageResponse(
                    message="Personal information updated successfully"
                )
            }
        }


class UpdateUserPictureResponse(GeneralMessageResponse):
    def __init__(self) -> None:
        super().__init__()
        self.content = {
            "application/json": {
                "example": MessageResponse(
                    message="Profile picture uploaded successfully"
                )
            }
        }


class DeleteUserResponse(GeneralMessageResponse):
    def __init__(self) -> None:
        super().__init__()
        self.content = {
            "application/json": {
                "example": MessageResponse(message="Account deleted successfully")
            }
        }


class DeleteRouteResponse(GeneralMessageResponse):
    def __init__(self) -> None:
        super().__init__()
        self.content = {
            "application/json": {
                "example": MessageResponse(message="Route deleted successfully")
            }
        }
