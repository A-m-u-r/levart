import os
import secrets

import aiofiles
from fastapi import APIRouter, Request, UploadFile

from ... import crud, schemas
from ..exceptions import (
    EmailAlreadyRegistered,
    FileTooLarge,
    PasswordNotValid,
    UnsupportedMediaType,
)
from ..responses import (
    AuthorizationResponse,
    ChangePasswordResponse,
    DeleteUserResponse,
    EmailAlreadyRegisteredResponse,
    EmailValidationResponse,
    FileTooLargeResponse,
    PasswordNotValidResponse,
    PasswordValidationResponse,
    PhoneNumberValidationResponse,
    RouteNotFoundResponse,
    UnsupportedMediaTypeResponse,
    UpdateUserPictureResponse,
    UpdateUserProfileResponse,
)
from . import CurrUserDep, DbDep
from .security import get_password_hash, verify_password

USER_AVATAR_PATH = "../../static/avatars"
REL_PATH = "../.."

authorization_response: dict = {"401": AuthorizationResponse().get_response()}
read_specific_route_response: dict = {
    **authorization_response,
    "404": RouteNotFoundResponse().get_response(),
}
create_user_response: dict = {
    "409": EmailAlreadyRegisteredResponse().get_response(),
    "422": EmailValidationResponse().get_response(),
}
change_password_response: dict = {
    **authorization_response,
    "200": ChangePasswordResponse().get_response(),
    "401": PasswordNotValidResponse().get_response(),
    "422": PasswordValidationResponse().get_response(),
}
update_own_profile_response: dict = {
    **authorization_response,
    "200": UpdateUserProfileResponse().get_response(),
    "422": PhoneNumberValidationResponse().get_response(),
}
update_own_profile_picture_response: dict = {
    **authorization_response,
    "200": UpdateUserPictureResponse().get_response(),
    "413": FileTooLargeResponse().get_response(),
    "415": UnsupportedMediaTypeResponse().get_response(),
}
delete_user_response: dict = {
    **authorization_response,
    "200": DeleteUserResponse().get_response(),
}

router = APIRouter()


@router.get(path="/me", response_model=schemas.User, responses=authorization_response)
async def read_user(current_user: CurrUserDep):
    return current_user


@router.post(
    path="/register", response_model=schemas.User, responses=create_user_response
)
async def create_user(user: schemas.UserCreate, db: DbDep):
    db_user = crud.get_user_by_email(db, user.email)
    if db_user:
        raise EmailAlreadyRegistered()
    hashed_password = get_password_hash(user.password)
    return crud.create_user(db, email=user.email, hashed_password=hashed_password)


@router.post(
    path="/me/change-password",
    response_model=schemas.MessageResponse,
    responses=change_password_response,
)
async def change_password(
    db: DbDep, current_user: CurrUserDep, passwords_data: schemas.UserChangePassword
):
    db_user = crud.get_user_by_id(db, current_user.id)
    if verify_password(
        passwords_data.old_password,
        db_user.hashed_password,
    ):
        db_user.hashed_password = get_password_hash(passwords_data.new_password)
        db.commit()
        return {"message": "The password changed successfully"}
    raise PasswordNotValid()


@router.patch(
    path="/me/update",
    response_model=schemas.MessageResponse,
    responses=update_own_profile_response,
)
async def update_own_profile(
    db: DbDep, current_user: CurrUserDep, data_to_update: schemas.UserUpdate
):
    crud.update_user(db, current_user.id, data_to_update)
    return {"message": "Personal information updated successfully"}


@router.patch(
    path="/me/upload-avatar",
    response_model=schemas.MessageResponse,
    responses=update_own_profile_picture_response,
)
async def update_own_profile_picture(
    request: Request, db: DbDep, current_user: CurrUserDep, file: UploadFile
):
    supported_extensions: list[str] = request.app.state.pic_supported_extensions
    max_size: int = request.app.state.pic_max_size

    extension = os.path.splitext(file.filename)[1]
    if extension not in supported_extensions:
        raise UnsupportedMediaType(
            error_message="File with this extension could not be uploaded. "
            "Supported extensions are "
            + ", ".join(exs.lstrip(".").upper() for exs in supported_extensions)
        )

    contents = await file.read()
    if len(contents) >= max_size:
        raise FileTooLarge(
            error_message="Uploaded file is too large. "
            f"Maximum file size is {max_size / (1 << 20):.0f} MB"
        )

    token_name = f"{secrets.token_hex(10)}{extension}"
    path_to_file = os.path.join(USER_AVATAR_PATH, token_name)

    async with aiofiles.open(path_to_file, "wb") as out_file:
        await out_file.write(contents)

    # Remove previous profile picture if exists
    avatar_path = crud.get_user_by_id(db, current_user.id).avatar_path
    if avatar_path and os.path.exists(os.path.join(REL_PATH, avatar_path)):
        os.remove(os.path.join(REL_PATH, avatar_path))

    crud.update_user(
        db,
        current_user.id,
        schemas.UserPictureUpdate(avatar_path=os.path.relpath(path_to_file, REL_PATH)),
    )
    return {"message": "Profile picture uploaded successfully"}


@router.delete(
    path="/me/delete",
    response_model=schemas.MessageResponse,
    responses=delete_user_response,
)
async def delete_user(db: DbDep, current_user: CurrUserDep):
    crud.delete_user(db, current_user.id)
    return {"message": "Account deleted successfully"}
