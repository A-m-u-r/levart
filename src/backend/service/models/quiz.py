from sqlalchemy import ForeignKey
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..db import Base


class Quiz(Base):
    __tablename__ = "quizzes"

    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str]

    questions: Mapped[list["Question"]] = relationship(back_populates="quiz")


class Question(Base):
    __tablename__ = "questions"

    id: Mapped[int] = mapped_column(primary_key=True)
    question: Mapped[str]
    quiz_id: Mapped[int] = mapped_column(ForeignKey("quizzes.id"))
    question_type_id: Mapped[int] = mapped_column(ForeignKey("question_types_dict.id"))

    quiz: Mapped["Quiz"] = relationship(back_populates="questions")
    question_type: Mapped["QuestionType"] = relationship(back_populates="questions")
    answers: Mapped[list["Answer"]] = relationship(back_populates="question")


class QuestionType(Base):
    __tablename__ = "question_types_dict"

    id: Mapped[int] = mapped_column(primary_key=True)
    type: Mapped[str]

    questions: Mapped[list["Question"]] = relationship(back_populates="question_type")


class Emoji(Base):
    __tablename__ = "answers_emoji"

    id: Mapped[int] = mapped_column(primary_key=True)
    emoji_icon: Mapped[str]
    description: Mapped[str]

    answer: Mapped["Answer"] = relationship(back_populates="emoji")


class Answer(Base):
    __tablename__ = "answers"

    id: Mapped[int] = mapped_column(primary_key=True)
    answer: Mapped[str]
    question_id: Mapped[int] = mapped_column(ForeignKey("questions.id"))
    emoji_id: Mapped[str | None] = mapped_column(ForeignKey("answers_emoji.id"))

    question: Mapped[Question] = relationship(back_populates="answers")
    emoji: Mapped[Emoji | None] = relationship(back_populates="answer")
