from fastapi import APIRouter

from . import route_templates
from .endpoints import cities, places, quizzes, routes, security, users
from .responses import AuthorizationResponse, LoginResponse

authorization_response: dict = {"401": AuthorizationResponse().get_response()}
login_response: dict = {"401": LoginResponse().get_response()}

api_router = APIRouter()

api_router.include_router(
    cities.router, prefix="/cities", tags=["cities"], responses=authorization_response
)
api_router.include_router(
    quizzes.router,
    prefix="/quizzes",
    tags=["quizzes"],
    responses=authorization_response,
)
api_router.include_router(
    places.router, prefix="/places", tags=["places"], responses=authorization_response
)
api_router.include_router(
    routes.router, prefix="/routes", tags=["routes"], responses=authorization_response
)
api_router.include_router(
    route_templates.router,
    prefix="/route-templates",
    tags=["route templates"],
    responses=authorization_response,
)
api_router.include_router(users.router, prefix="/users", tags=["users"])
api_router.include_router(
    security.router, tags=["access token"], responses=login_response
)
