from pydantic import BaseModel, ConfigDict, computed_field


# The recommendation model uses this fixed order for its interest vectors.
INTERESTS = (
    ("Здоровье", "💆"),
    ("Искусство", "🎨"),
    ("История", "🏛️"),
    ("Культура", "🎭"),
    ("Набережная", "🌊"),
    ("Природа", "🌿"),
    ("Развлечения", "🎡"),
    ("Религия", "⛪"),
    ("Спорт", "⚽"),
)


class QuestionType(BaseModel):
    id: int
    type: str
    model_config = ConfigDict(from_attributes=True)


class Emoji(BaseModel):
    emoji_icon: str
    model_config = ConfigDict(from_attributes=True)


class Answer(BaseModel):
    id: int
    answer: str
    emoji: Emoji | None
    model_config = ConfigDict(from_attributes=True)

    @computed_field
    @property
    def text(self) -> str:
        return self.answer


class Question(BaseModel):
    id: int
    question: str
    question_type: QuestionType
    answers: list[Answer]
    model_config = ConfigDict(from_attributes=True)

    @computed_field
    @property
    def type(self) -> str:
        return self.question_type.type

    @computed_field
    @property
    def answer(self) -> list[Answer]:
        return self.answers


class Quiz(BaseModel):
    id: int
    name: str
    questions: list[Question]
    model_config = ConfigDict(from_attributes=True)

    @computed_field
    @property
    def interests(self) -> list[dict[str, int | str]]:
        return [
            {"id": index, "name": name, "emoji": emoji}
            for index, (name, emoji) in enumerate(INTERESTS, start=1)
        ]


# POST: Результаты опросника
class QuestionResult(BaseModel):
    question_id: int
    answer_id: int
    answer: str | None = None


class QuizResult(BaseModel):
    id: int
    city_id: int
    num_days: int
    questions: list[QuestionResult]

    interests: dict[str, int]
