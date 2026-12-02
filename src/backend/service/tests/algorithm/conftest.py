import os
import pickle
from itertools import chain

import pytest

from ...algorithm.baseline import MetaCity, update_meta_filtration
from ...algorithm.load_meta import get_project_root

root = get_project_root()
TEST_META_PATH = os.path.join(
    root, "src/backend/service/tests/algorithm/baseline/test_meta.pickle"
)

with open(TEST_META_PATH, "rb") as f:
    test_meta = pickle.load(f)


@pytest.fixture(name="meta_city")
def fixture_meta_city() -> MetaCity:
    test_meta_city = MetaCity.model_validate(test_meta)
    return test_meta_city


@pytest.fixture(name="route_to_edit")
def fixture_route_to_edit() -> dict[int, list[int]]:
    return {
        1: [6, 12, 9],  # 2st cs
        2: [29, 30],  # 3st cs
        3: [28, 20, 16],  # 3st cs
        4: [25],  # 3st cs
        5: [2, 5],  # 1st cs
    }


@pytest.fixture(name="user_meta_city")
def fixture_user_meta_city(meta_city, route_to_edit) -> MetaCity:
    user_meta_city = update_meta_filtration(  # Exclude route locations
        meta_city, set(chain.from_iterable(route_to_edit.values()))
    )
    return user_meta_city
