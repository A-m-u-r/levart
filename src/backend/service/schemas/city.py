from pydantic import BaseModel, ConfigDict, computed_field


class CityTag(BaseModel):
    id: int  # можно убрать
    tag: str
    model_config = ConfigDict(from_attributes=True)


class CityPhoto(BaseModel):
    id: int  # можно убрать
    url: str
    city_id: str  # можно убрать
    model_config = ConfigDict(from_attributes=True)


class City(BaseModel):
    id: int
    name: str
    background: str
    description: str
    model_config = ConfigDict(from_attributes=True)

    @computed_field
    @property
    def background_path(self) -> str:
        return self.background
