from pydantic import BaseModel, ConfigDict, EmailStr, ValidationInfo, field_validator
from pydantic_extra_types.phone_numbers import PhoneNumber

PhoneNumber.phone_format = "E164"  # 'INTERNATIONAL', 'NATIONAL'


class Token(BaseModel):
    access_token: str
    token_type: str


class UserCreate(BaseModel):
    email: EmailStr
    password: str


class User(BaseModel):
    id: int
    email: EmailStr
    name: str | None = None
    surname: str | None = None
    city: str | None = None
    phone_number: PhoneNumber | None = None
    avatar_path: str | None = None
    role: str
    model_config = ConfigDict(from_attributes=True)


class UserUpdate(BaseModel):
    name: str | None = None
    surname: str | None = None
    city: str | None = None
    phone_number: PhoneNumber | None = None


class UserPictureUpdate(BaseModel):
    avatar_path: str


class UserChangePassword(BaseModel):
    old_password: str
    new_password: str
    new_password_again: str

    @field_validator("new_password")
    @classmethod
    def passwords_differ(cls, v: str, info: ValidationInfo):
        if "old_password" in info.data and v == info.data["old_password"]:
            raise ValueError("New password must be different")
        return v

    @field_validator("new_password_again")
    @classmethod
    def passwords_match(cls, v: str, info: ValidationInfo):
        if "new_password" in info.data and v != info.data["new_password"]:
            raise ValueError("Passwords don't match")
        return v
