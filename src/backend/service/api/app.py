import asyncio
import os
from concurrent.futures.thread import ThreadPoolExecutor
from pathlib import Path
from typing import Any

import fastapi.openapi.utils as fu
from fastapi import FastAPI
from fastapi.openapi.constants import REF_PREFIX
from fastapi.staticfiles import StaticFiles

from ..log import app_logger, setup_logging
from ..schemas import Error
from ..settings import ServiceConfig
from .api import api_router
from .exception_handlers import add_exception_handlers
from .middlewares import add_middlewares

__all__ = ("create_app",)


def get_project_root() -> Path:
    """Return the absolute path of the root project folder"""
    return Path(__file__).parent.parent.parent.parent.parent


STATIC_PATH = os.path.join(get_project_root(), "static")


def overwrite_422_schema() -> dict[str, Any]:
    """
    Change the ValidationError schema to make it consistent with the rest of our API.
    """
    return {
        "title": "ValidationError",
        "type": "object",
        "required": ["errors"],
        "properties": {
            "errors": {
                "title": "Errors",
                "type": "array",
                "items": {"$ref": REF_PREFIX + Error.__name__},
            }
        },
    }


fu.validation_error_response_definition = overwrite_422_schema()


def setup_asyncio(thread_name_prefix: str) -> None:
    loop = asyncio.new_event_loop()
    asyncio.set_event_loop(loop)

    executor = ThreadPoolExecutor(thread_name_prefix=thread_name_prefix)
    loop.set_default_executor(executor)

    def handler(_, context: dict[str, Any]) -> None:
        message = "Caught asyncio exception: {message}".format_map(context)
        app_logger.warning(message)

    loop.set_exception_handler(handler)


def create_app(config: ServiceConfig) -> FastAPI:
    setup_logging(config)
    setup_asyncio(thread_name_prefix=config.service_name)

    app = FastAPI()
    app.state.pic_supported_extensions = config.pictures_config.supported_extensions
    app.state.pic_max_size = config.pictures_config.max_size
    app.state.pace_mapper = config.baseline_algo_config.pace_mapper
    app.state.complete_recs = config.baseline_algo_config.complete_recs
    app.state.leave_orig_loc = config.baseline_algo_config.leave_orig_loc
    app.state.max_num_sugs = config.baseline_algo_config.max_num_sugs

    app.mount("/static", StaticFiles(directory=STATIC_PATH), name="static")
    app.include_router(api_router)
    add_middlewares(app)
    add_exception_handlers(app)

    return app
