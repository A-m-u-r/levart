import pytest
from fastapi import FastAPI
from service.api.app import create_app
from service.api.endpoints.security import get_current_user
from service.settings import ServiceConfig, get_config
from starlette.testclient import TestClient


def override_get_current_user():
    return {}


def skip_auth():
    pass


@pytest.fixture(name="service_config")
def fixture_service_config() -> ServiceConfig:
    return get_config()


@pytest.fixture(name="app")
def fixture_app(service_config: ServiceConfig) -> FastAPI:
    app = create_app(service_config)
    return app


@pytest.fixture(name="client")
def fixture_client(app: FastAPI) -> TestClient:
    app.dependency_overrides[get_current_user] = override_get_current_user
    return TestClient(app=app)
