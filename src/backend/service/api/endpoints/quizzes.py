from fastapi import APIRouter, Depends, HTTPException, Request
from fastapi.responses import JSONResponse

from ... import crud, schemas
from ...algorithm import (
    build_hierarchy,
    complete_recs,
    create_user_vector,
    get_recos,
    get_city_meta,
    update_meta_filtration,
)
from . import CurrUserDep, DbDep
from .security import get_current_user
from ...algorithm.demo_data import THEMES

router = APIRouter()


@router.get(
    path="/{city_id}",
    response_model=list[schemas.Quiz],
    dependencies=[Depends(get_current_user)],
)
async def get_city_quizzes(city_id: int, db: DbDep):
    meta = get_city_meta(db, city_id)
    available = {theme for cluster in meta.clusters_themed_idxs for theme, places in cluster.items() if places} if meta else set()
    quizzes = []
    for quiz in crud.get_city_quizzes(db, city_id=city_id):
        value = schemas.Quiz.model_validate(quiz).model_dump()
        value['interests'] = [interest for interest in value['interests'] if interest['name'] in available]
        quizzes.append(value)
    return JSONResponse(content=quizzes)


@router.post(path="/answers", response_model=schemas.Route)
async def receive_quiz_result(
    request: Request,
    quiz_result: schemas.QuizResult,
    db: DbDep,
    current_user: CurrUserDep,
):
    pace_mapper: dict[int, int] = request.app.state.pace_mapper
    complete_recs_flag: bool = request.app.state.complete_recs

    city_id = quiz_result.city_id
    meta_city = get_city_meta(db, city_id)
    if meta_city is None:
        raise HTTPException(status_code=404, detail='В этом городе пока нет мест для маршрута')

    num_days = quiz_result.num_days
    # Keep vector dimensions and order stable even when a city's quiz shows
    # only interests for which that city has matching places.
    user_interest = {theme: quiz_result.interests.get(theme, 0) for theme in THEMES}
    questions = quiz_result.questions
    for question in questions:
        if question.question_id == 1:
            pace_ans_id = question.answer_id
        else:
            travel_with = question.answer  # noqa: F841, pylint: disable=unused-variable
    # TODO: Add filtration by answers (when finally deal with filtration data)
    user_meta_city = update_meta_filtration(meta_city, set())
    locs_per_day = pace_mapper[pace_ans_id]

    user_interest_norm = {
        theme: interest / 100 for theme, interest in user_interest.items()
    }
    if not any(value > 0 for value in user_interest_norm.values()):
        raise HTTPException(status_code=422, detail='Выберите хотя бы один интерес')
    user_vec = create_user_vector(user_interest_norm, tshd=0.001)  # Create user vector

    sorted_clusters = build_hierarchy(  # Get clusters hierarchy
        user_vec, user_meta_city.clusters_vecs
    )
    recs = get_recos(  # Get recommendations
        sorted_clusters,
        tuple(user_interest.keys()),
        user_meta_city,
        tuple(user_vec),
        num_days,
        locs_per_day,
    )
    if complete_recs_flag:
        recs = complete_recs(recs, num_days)
    return crud.create_user_route(
        db, dict(zip(range(1, len(recs) + 1), recs)), current_user.id, city_id
    )
