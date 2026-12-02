import os

from dotenv import load_dotenv
from pydantic_settings import BaseSettings

load_dotenv()


class LogConfig(BaseSettings):
    level: str = "INFO"
    datetime_format: str = "%Y-%m-%d %H:%M:%S"


class BaselineAlgoConfig(BaseSettings):
    # Recommendations generation
    pace_mapper: dict[int, int] = {1: 3, 2: 5, 3: 7, 4: 10}
    complete_recs: bool = True

    # Route editing
    leave_orig_loc: bool = True
    max_num_sugs: int = 3


class PicturesConfig(BaseSettings):
    supported_extensions: list[str] = [".png", ".jpeg", ".jpg"]
    max_size: int = 5242880


class ServiceConfig(BaseSettings, case_sensitive=False):
    service_name: str = "levart-backend-api"
    host: str = "0.0.0.0"
    port: int = 8080

    pg_url: str
    log_config: LogConfig
    baseline_algo_config: BaselineAlgoConfig
    pictures_config: PicturesConfig


def get_config() -> ServiceConfig:
    pg_user = os.getenv("PG_USER")
    pg_password = os.getenv("PG_PASSWORD")
    pg_host = os.getenv("PG_HOST")
    pg_database = os.getenv("PG_DATABASE")

    pg_url = f"postgresql+psycopg2://{pg_user}:{pg_password}@{pg_host}/{pg_database}"

    return ServiceConfig(
        log_config=LogConfig(),
        pg_url=pg_url,
        baseline_algo_config=BaselineAlgoConfig(),
        pictures_config=PicturesConfig(),
    )
