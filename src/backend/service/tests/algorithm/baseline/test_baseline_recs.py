from random import seed

import numpy as np
import pytest

from ....algorithm.baseline import (
    MetaCity,
    build_hierarchy,
    complete_recs,
    create_user_vector,
    get_order_for_recs_completion,
    get_recos,
    process_theme_location,
    update_meta_filtration,
)


def update_meta_filtration_test_cases():
    loc_to_cluster = {
        1: 1,
        2: 1,
        3: 1,
        4: 1,
        5: 1,
        6: 2,
        7: 2,
        8: 2,
        9: 2,
        10: 2,
        11: 2,
        12: 2,
        13: 2,
        14: 2,
        15: 2,
        16: 3,
        17: 3,
        18: 3,
        19: 3,
        20: 3,
        21: 3,
        22: 3,
        23: 3,
        24: 3,
        25: 3,
        26: 3,
        27: 3,
        28: 3,
        29: 3,
        30: 3,
    }
    return [
        (
            {2, 5, 6, 9, 12, 16, 20, 25, 28, 29, 30},  # idxs_to_remove
            MetaCity(
                clusters_power=[3, 7, 9],
                clusters_themed_power=[
                    {"History": 2, "Art": 1, "Joy": 0},
                    {"History": 0, "Art": 4, "Joy": 3},
                    {"History": 3, "Art": 4, "Joy": 2},
                ],
                clusters_themed_idxs=[
                    {"History": {1, 3}, "Art": {4}, "Joy": set()},
                    {"History": set(), "Art": {7, 8, 10, 11}, "Joy": {13, 14, 15}},
                    {
                        "History": {
                            17,
                            18,
                            19,
                        },
                        "Art": {
                            21,
                            22,
                            23,
                            24,
                        },
                        "Joy": {
                            26,
                            27,
                        },
                    },
                ],
                clusters_vecs=[
                    {k: v / [3, 7, 9][i] for k, v in item.items()}
                    for i, item in enumerate(
                        [
                            {"History": 2, "Art": 1, "Joy": 0},
                            {"History": 0, "Art": 4, "Joy": 3},
                            {"History": 3, "Art": 4, "Joy": 2},
                        ]
                    )
                ],
                loc_to_cluster=loc_to_cluster,
            ),  # expected_result
        ),
        (
            {1, 2, 3, 4, 5, 6, 9, 12, 16, 20, 25, 28, 29, 30},  # idxs_to_remove
            MetaCity(
                clusters_power=[7, 9],
                clusters_themed_power=[
                    {"History": 0, "Art": 4, "Joy": 3},
                    {"History": 3, "Art": 4, "Joy": 2},
                ],
                clusters_themed_idxs=[
                    {"History": set(), "Art": {7, 8, 10, 11}, "Joy": {13, 14, 15}},
                    {
                        "History": {
                            17,
                            18,
                            19,
                        },
                        "Art": {
                            21,
                            22,
                            23,
                            24,
                        },
                        "Joy": {
                            26,
                            27,
                        },
                    },
                ],
                clusters_vecs=[
                    {k: v / [7, 9][i] for k, v in item.items()}
                    for i, item in enumerate(
                        [
                            {"History": 0, "Art": 4, "Joy": 3},
                            {"History": 3, "Art": 4, "Joy": 2},
                        ]
                    )
                ],
                loc_to_cluster=loc_to_cluster,
            ),  # expected_result
        ),
    ]


@pytest.mark.parametrize(
    "idxs_to_remove, expected_result",
    update_meta_filtration_test_cases(),
)
def test_update_meta_filtration(meta_city, idxs_to_remove, expected_result):
    user_meta_city = update_meta_filtration(meta_city, idxs_to_remove)
    assert user_meta_city == expected_result


def create_user_vector_test_cases():
    return [
        (
            {"Art": 0.1, "Joy": 0.9, "History": 0.05},  # user_interest
            0.1,  # tshd
            np.array(
                [
                    np.exp(0.1) / (np.exp(0.1) + np.exp(0.9)),
                    np.exp(0.9) / (np.exp(0.1) + np.exp(0.9)),
                    0.0,
                ]
            ),  # expected_result
        ),
        (
            {"Art": 0.05, "Joy": 0.9, "History": 0.05},  # user_interest
            0.1,  # tshd
            np.array([0.0, 1.0, 0.0]),  # expected_result
        ),
        (
            {"Art": 0.05, "Joy": 0.05, "History": 0.05},  # user_interest
            0.1,  # tshd
            np.array([0.0, 0.0, 0.0]),  # expected_result
        ),
        (
            {"Art": 0.05, "Joy": 0.5, "History": 0.5},  # user_interest
            0.1,  # tshd
            np.array([0.0, 0.5, 0.5]),  # expected_result
        ),
        (
            {"Art": 0.05, "Joy": 0.1, "History": 0.1},  # user_interest
            0.1,  # tshd
            np.array([0.0, 0.5, 0.5]),  # expected_result
        ),
        (
            {"Art": 1.0, "Joy": 1.0, "History": 1.0},  # user_interest
            0.1,  # tshd
            np.array([1 / 3, 1 / 3, 1 / 3]),  # expected_result
        ),
    ]


@pytest.mark.parametrize(
    "user_interest, threshold, expected_result",
    create_user_vector_test_cases(),
)
def test_create_user_vector(user_interest, threshold, expected_result):
    user_vec_corr = create_user_vector(user_interest, threshold)
    assert np.all(np.equal(user_vec_corr, expected_result))


def build_hierarchy_test_cases():
    return [
        (
            np.array([0.0, 1.0, 0.0]),  # user_vec
            [1, 2, 0],  # expected_result
        ),
        (
            np.array([0.0, 0.5, 0.5]),  # user_vec
            [1, 2, 0],  # expected_result
        ),
        (
            np.array([1 / 3, 1 / 3, 1 / 3]),  # user_vec
            [2, 0, 1],  # expected_result
        ),
        (
            np.array([0.75, 1.0, 0.3]),  # user_vec
            [2, 1, 0],  # expected_result
        ),
        (
            np.array([1.0, 1.0, 1.0]),  # user_vec
            [2, 0, 1],  # expected_result
        ),
    ]


@pytest.mark.parametrize(
    "user_vec, expected_result",
    build_hierarchy_test_cases(),
)
def test_build_hierarchy(meta_city, user_vec, expected_result):
    sorted_clusters = build_hierarchy(user_vec, meta_city.clusters_vecs)
    assert [cs_idx for _, cs_idx in sorted_clusters] == expected_result


def process_theme_location_test_cases():
    return [
        (
            "History",  # theme
            {"History": {1, 3}, "Art": {4}, "Joy": set()},  # cs_themed_idxs
            [],  # recs_per_day
            0,  # k
            {"Joy"},  # cs_dried_themes
            [],  # themes_container,
            (
                {"History": {3}, "Art": {4}, "Joy": set()},  # cs_themed_idxs
                [1],  # recs_per_day
                {"Joy"},  # cs_dried_themes
                [],  # themes_container
                1,  # k
            ),
        ),
        (
            "Joy",  # theme
            {"History": {1, 3}, "Art": {4}, "Joy": set()},  # cs_themed_idxs
            [20, 21],  # recs_per_day
            2,  # k
            {"Joy"},  # cs_dried_themes
            [],  # themes_container,
            (
                {"History": {1, 3}, "Art": {4}, "Joy": set()},  # cs_themed_idxs
                [20, 21],  # recs_per_day
                {"Joy"},  # cs_dried_themes
                ["Joy"],  # themes_container
                2,  # k
            ),
        ),
        (
            "Art",  # theme
            {"History": {1, 3}, "Art": {4}, "Joy": set()},  # cs_themed_idxs
            [20, 21],  # recs_per_day
            2,  # k
            {"Joy"},  # cs_dried_themes
            ["Joy"],  # themes_container,
            (
                {"History": {1, 3}, "Art": set(), "Joy": set()},  # cs_themed_idxs
                [20, 21, 4],  # recs_per_day
                {"Joy", "Art"},  # cs_dried_themes
                ["Joy"],  # themes_container
                3,  # k
            ),
        ),
    ]


@pytest.mark.parametrize(
    "theme, cs_themed_idxs, recs_per_day, k, cs_dried_themes, themes_container,"
    "expected_result",
    process_theme_location_test_cases(),
)
def test_process_theme_location(
    theme,
    cs_themed_idxs,
    recs_per_day,
    k,
    cs_dried_themes,
    themes_container,
    expected_result,
):
    seed(123)

    k = process_theme_location(
        theme,
        cs_themed_idxs,
        recs_per_day,
        k,
        cs_dried_themes,
        themes_container,
    )
    assert (
        cs_themed_idxs,
        recs_per_day,
        cs_dried_themes,
        themes_container,
        k,
    ) == expected_result


def get_recos_test_cases():
    themes = ("History", "Art", "Joy")
    return [
        (
            ((0.0, 1), (0.5, 2), (0.8, 0)),  # sorted_clusters
            themes,
            np.array([0.0, 1.0, 0.0]),  # user_vec
            10,  # num_days
            5,  # locs_per_day
        ),
        (
            ((0.0, 1), (0.5, 2), (0.8, 0)),  # sorted_clusters
            themes,
            np.array([0.0, 1.0, 0.0]),  # user_vec
            5,  # num_days
            3,  # locs_per_day
        ),
        (
            ((0.0, 1), (0.5, 2), (0.8, 0)),  # sorted_clusters
            themes,
            np.array([0.0, 0.5, 0.5]),  # user_vec
            10,  # num_days
            5,  # locs_per_day
        ),
        (
            ((0.0, 1), (0.5, 2), (0.8, 0)),  # sorted_clusters
            themes,
            np.array([0.0, 0.5, 0.5]),  # user_vec
            10,  # num_days
            10,  # locs_per_day
        ),
        (
            ((0.0, 2), (0.5, 0), (0.8, 1)),  # sorted_clusters
            themes,
            np.array([1 / 3, 1 / 3, 1 / 3]),  # user_vec
            10,  # num_days
            5,  # locs_per_day
        ),
        (
            ((0.0, 2), (0.5, 1), (0.8, 0)),  # sorted_clusters
            themes,
            np.array([0.75, 1.0, 0.3]),  # user_vec
            10,  # num_days
            5,  # locs_per_day
        ),
        (
            ((0.0, 2), (0.5, 1), (0.8, 0)),  # sorted_clusters
            themes,
            np.array([0.75, 1.0, 0.3]),  # user_vec
            20,  # num_days
            3,  # locs_per_day
        ),
        (
            ((0.0, 2), (0.5, 0), (0.8, 1)),  # sorted_clusters
            themes,
            np.array([1.0, 1.0, 1.0]),  # user_vec
            10,  # num_days
            5,  # locs_per_day
        ),
    ]


@pytest.mark.parametrize("seed_num", [66, 123, 777, 1234])
@pytest.mark.parametrize(
    "sorted_clusters, themes, user_vec, num_days, locs_per_day",
    get_recos_test_cases(),
)
def test_get_recos(
    seed_num, meta_city, sorted_clusters, themes, user_vec, num_days, locs_per_day
):
    seed(seed_num)
    assert all(
        0 < len(recs_per_day) <= locs_per_day
        for recs_per_day in get_recos(
            sorted_clusters,
            themes,
            meta_city,
            tuple(user_vec),
            num_days,
            locs_per_day,
        )
    )


def get_order_for_recs_completion_test_cases():
    return [
        (
            [[1, 2, 3, 4, 5], [6, 7, 8], [9]],  # recs
            5,  # num_days
            [0, 0],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5], [6, 7, 8], [9]],  # recs
            4,  # num_days
            [0],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5], [6, 7, 8], [9]],  # recs
            8,  # num_days
            [0, 0, 0, 1, 0],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5], [6, 7, 8], [9]],  # recs
            9,  # num_days
            [0, 0, 0, 1, 0, 1],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5], [6, 7, 8, 9, 10], [11]],  # recs
            9,  # num_days
            [0, 1, 0, 1, 0, 1],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5], [6, 7, 8, 9, 10], [11]],  # recs
            4,  # num_days
            [0],  # expected_result
        ),
        (
            [[1], [3, 4, 5, 6, 7], [8, 9, 10, 11, 12]],  # recs
            9,  # num_days
            [1, 2, 1, 2, 1, 2],  # expected_result
        ),
        (
            [[3, 4, 5], [1], [2, 6, 7, 8, 9]],  # recs
            5,  # num_days
            [2, 2],  # expected_result
        ),
        (
            [[3, 4, 5], [1], [2, 6, 7, 8, 9]],  # recs
            8,  # num_days
            [2, 2, 2, 0, 2],  # expected_result
        ),
        (
            [[3, 4, 5], [1], [2, 6, 7, 8, 9]],  # recs
            9,  # num_days
            [2, 2, 2, 0, 2, 0],  # expected_result
        ),
    ]


@pytest.mark.parametrize(
    "recs, num_days, expected_result",
    get_order_for_recs_completion_test_cases(),
)
def test_get_order_for_recs_completion(recs, num_days, expected_result):
    assert get_order_for_recs_completion(recs, num_days) == expected_result


def complete_recs_test_cases():
    test_case_0 = [
        (
            [[1, 2, 3, 4, 5], [6, 7, 8], [9]],  # recs
            3,  # num_days
            [[1, 2, 3, 4, 5], [6, 7, 8], [9]],  # expected_result
        ),
        (
            [[1], [3, 4, 5, 6, 7], [8, 9, 10, 11, 12]],  # recs
            3,  # num_days
            [[1], [3, 4, 5, 6, 7], [8, 9, 10, 11, 12]],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5]],  # recs
            1,  # num_days
            [[1, 2, 3, 4, 5]],  # expected_result
        ),
    ]

    test_case_1 = [
        (
            [[1, 2], [6, 7], [9]],  # recs
            5,  # num_days
            [[1], [2], [6], [7], [9]],  # expected_result
        ),
        (
            [[1, 2], [6, 7], [9]],  # recs
            10,  # num_days
            [[1], [2], [6], [7], [9]],  # expected_result
        ),
    ]

    test_case_2_scheme_one_is_enough = [
        (
            [[1, 2, 3, 4, 5], [6, 7, 8], [9]],  # recs
            5,  # num_days
            [[1, 2, 3], [6, 7, 8], [9], [5], [4]],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5], [6, 7, 8], [9]],  # recs
            8,  # num_days
            [[1], [6, 7], [9], [5], [4], [3], [8], [2]],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5], [6, 7, 8, 9, 10], [11]],  # recs
            9,  # num_days
            [[1, 2], [6, 7], [11], [5], [10], [4], [9], [3], [8]],  # expected_result
        ),
        (
            [[1, 2, 3, 4, 5], [6, 7, 8, 9, 10], [11]],  # recs
            4,  # num_days
            [[1, 2, 3, 4], [6, 7, 8, 9, 10], [11], [5]],  # expected_result
        ),
        (
            [[1], [3, 4, 5, 6, 7], [8, 9, 10, 11, 12]],  # recs
            9,  # num_days
            [[1], [3, 4], [8, 9], [7], [12], [6], [11], [5], [10]],  # expected_result
        ),
        (
            [[3, 4, 5], [1], [2, 6, 7, 8, 9]],  # recs
            5,  # num_days
            [[3, 4, 5], [1], [2, 6, 7], [9], [8]],  # expected_result
        ),
    ]
    return [*test_case_0, *test_case_1, *test_case_2_scheme_one_is_enough]


@pytest.mark.parametrize(
    "recs, num_days, expected_result",
    complete_recs_test_cases(),
)
def test_complete_recs(recs, num_days, expected_result):
    assert complete_recs(recs, num_days) == expected_result
