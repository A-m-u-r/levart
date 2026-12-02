from collections import defaultdict
from collections.abc import Iterable
from itertools import groupby
from random import seed

import pytest

from ....algorithm.baseline import (
    complete_sugs,
    edit_route,
    generate_helper_structures,
    generate_remaining_sugs,
    generate_thematic_sugs,
    group_clusters_locs,
    sug_per_loc_helper,
    update_mapper,
)


def all_equal(iterable: Iterable[int]):
    g = groupby(iterable)
    return next(g, True) and not next(g, False)


def test_root_fixture_valid(route_to_edit, meta_city):
    assert all(
        all_equal(meta_city.loc_to_cluster.get(loc) for loc in locs)
        for locs in route_to_edit.values()
    )


def group_clusters_locs_test_cases():
    return [
        (
            {
                1: [],
                2: [29],
                3: [28],
                4: [],
                5: [2],
            },  # locs_to_replace
            {1: [2], 3: [29, 28]},  # grouped_locs_to_replace
        ),
        (
            {
                1: [12, 9],
                2: [],
                3: [16, 20],
                4: [25],
                5: [30],
            },  # locs_to_replace
            {2: [12, 9], 3: [16, 20, 25, 30]},  # grouped_locs_to_replace
        ),
        (
            {1: [], 2: [], 3: [], 4: [], 5: []},  # locs_to_replace
            defaultdict(list),  # grouped_locs_to_replace
        ),
    ]


@pytest.mark.parametrize(
    "locs_to_replace, expected_result",
    group_clusters_locs_test_cases(),
)
def test_group_clusters_locs(meta_city, locs_to_replace, expected_result):
    assert group_clusters_locs(meta_city, locs_to_replace) == expected_result


def generate_helper_structures_test_cases():
    return [
        (
            [2],  # cs_locs_to_replace
            0,  # cs_id
            (  # expected result
                {"History": {2}},  # cs_themed_idxs_to_replace
                {
                    "History": {1, 3},
                    "Art": {4},
                    "Joy": set(),
                },  # cs_themed_idxs_to_suggest
                {"History": [0]},  # cs_themed_idxs_to_return
            ),
        ),
        (
            [12, 9],  # cs_locs_to_replace
            1,  # cs_id
            (
                {"Art": {9, 12}},  # cs_themed_idxs_to_replace
                {
                    "History": set(),
                    "Art": {7, 8, 10, 11},
                    "Joy": {13, 14, 15},
                },  # cs_themed_idxs_to_suggest
                {"Art": [0, 1]},  # cs_themed_idxs_to_return
            ),
        ),
        (
            [16, 20, 25],  # cs_locs_to_replace
            2,  # cs_id
            (
                {"History": {16, 20}, "Art": {25}},  # cs_themed_idxs_to_replace
                {
                    "History": {17, 18, 19},
                    "Art": {21, 22, 23, 24},
                    "Joy": {26, 27},
                },  # cs_themed_idxs_to_suggest
                {"History": [0, 1], "Art": [2]},  # cs_themed_idxs_to_return
            ),
        ),
    ]


@pytest.mark.parametrize(
    "cs_locs_to_replace, cs_id, expected_result",
    generate_helper_structures_test_cases(),
)
def test_generate_helper_structures(
    meta_city, user_meta_city, cs_locs_to_replace, cs_id, expected_result
):
    (
        cs_themed_idxs_to_replace,
        cs_themed_idxs_to_suggest,
        cs_themed_idxs_to_return,
    ) = generate_helper_structures(cs_locs_to_replace, cs_id, meta_city, user_meta_city)
    assert (
        dict(cs_themed_idxs_to_replace),
        cs_themed_idxs_to_suggest,
        dict(cs_themed_idxs_to_return),
    ) == expected_result


def generate_thematic_sugs_test_cases():
    return [
        (
            {"History": {2}},  # cs_themed_idxs_to_replace
            {
                "History": {1, 3},
                "Art": {4},
                "Joy": set(),
            },  # cs_themed_idxs_to_suggest
            3,  # max_num_sugs
            (
                {4},  # cs_idxs_to_suggest,
                {"History": [[3, 1]]},  # themed_sugs,
                {},  # themed_incomplete_sugs
                2,  # max_num_sugs
            ),
        ),
        (
            {"Art": {9, 12}},  # cs_themed_idxs_to_replace
            {
                "History": set(),
                "Art": {7, 8, 10, 11},
                "Joy": {13, 14, 15},
            },  # cs_themed_idxs_to_suggest
            3,  # max_num_sugs
            (
                {13, 14, 15},  # cs_idxs_to_suggest,
                {"Art": [[11, 10], [7, 8]]},  # themed_sugs
                {},  # themed_incomplete_sugs
                2,  # max_num_sugs
            ),
        ),
        (
            {"History": {16}, "Art": {25}},  # cs_themed_idxs_to_replace
            {
                "History": {17, 18, 19},
                "Art": {21, 22, 23, 24},
                "Joy": set(),
            },  # cs_themed_idxs_to_suggest
            3,  # max_num_sugs
            (
                {22},  # cs_idxs_to_suggest,
                {"History": [[19, 18, 17]], "Art": [[24, 21, 23]]},  # themed_sugs
                {},  # themed_incomplete_sugs
                3,  # max_num_sugs
            ),
        ),
        (
            {"History": {16, 20}, "Art": {25}},  # cs_themed_idxs_to_replace
            {
                "History": {17, 18, 19},
                "Art": {21, 22, 23, 24},
                "Joy": {26, 27},
            },  # cs_themed_idxs_to_suggest
            3,  # max_num_sugs
            (
                {22, 24, 26, 27},  # cs_idxs_to_suggest,
                {"History": [[19, 17], [18]], "Art": [[21, 23]]},  # themed_sugs
                {},  # themed_incomplete_sugs
                2,  # max_num_sugs
            ),
        ),
        (
            {"Joy": {29, 30}},  # cs_themed_idxs_to_replace
            {
                "History": {17, 18},
                "Art": {21, 22},
                "Joy": set(),
            },  # cs_themed_idxs_to_suggest
            3,  # max_num_sugs
            (
                {22, 21, 17, 18},  # cs_idxs_to_suggest,
                {},  # themed_sugs
                {"Joy": []},  # themed_incomplete_sugs
                3,  # max_num_sugs
            ),
        ),
        (
            {"Joy": {30}},  # cs_themed_idxs_to_replace
            {
                "History": {17, 18},
                "Art": {21, 22},
                "Joy": {27},
            },  # cs_themed_idxs_to_suggest
            3,  # max_num_sugs
            (
                {22, 21, 17, 18},  # cs_idxs_to_suggest,
                {"Joy": [[27]]},  # themed_sugs
                {},  # themed_incomplete_sugs
                1,  # max_num_sugs
            ),
        ),
        (
            {"Joy": {29, 30}},  # cs_themed_idxs_to_replace
            {
                "History": {17, 18},
                "Art": {21, 22},
                "Joy": {27},
            },  # cs_themed_idxs_to_suggest
            3,  # max_num_sugs
            (
                {22, 21, 17, 18},  # cs_idxs_to_suggest,
                {},  # themed_sugs
                {"Joy": [[27]]},  # themed_incomplete_sugs
                3,  # max_num_sugs
            ),
        ),
        (
            {"History": {16}, "Art": {25}},  # cs_themed_idxs_to_replace
            {
                "History": set(),
                "Art": set(),
                "Joy": {26, 27},
            },  # cs_themed_idxs_to_suggest
            4,  # max_num_sugs
            (
                {26, 27},  # cs_idxs_to_suggest,
                {},  # themed_sugs
                {
                    "History": [],
                    "Art": [],
                },  # themed_incomplete_sugs
                4,  # max_num_sugs
            ),
        ),
    ]


@pytest.mark.parametrize(
    "cs_themed_idxs_to_replace, cs_themed_idxs_to_suggest, max_num_sugs, expected_result",
    generate_thematic_sugs_test_cases(),
)
def test_generate_thematic_sugs(
    cs_themed_idxs_to_replace, cs_themed_idxs_to_suggest, max_num_sugs, expected_result
):
    seed(123)
    assert (
        generate_thematic_sugs(
            cs_themed_idxs_to_replace, cs_themed_idxs_to_suggest, max_num_sugs
        )
        == expected_result
    )


def sug_per_loc_helper_test_cases():
    return [
        (
            {"Joy": [[27]]},  # themed_incomplete_sugs
            {"Joy": 2},  # themed_locs_num_no_sugs
            {22, 21, 17, 18},  # cs_idxs_to_suggest
            (
                {"Joy": [[27], [18], [17]]},  # themed_incomplete_sugs
                {21, 22},  # cs_idxs_to_suggest
            ),
        ),
        (
            {"Joy": []},  # themed_incomplete_sugs
            {"Joy": 5},  # themed_locs_num_no_sugs
            {22, 21, 17, 18},  # cs_idxs_to_suggest
            (
                {"Joy": [[21], [22], [18], [17], []]},  # themed_incomplete_sugs
                set(),  # cs_idxs_to_suggest
            ),
        ),
        (
            {"Joy": []},  # themed_incomplete_sugs
            {"Joy": 3},  # themed_locs_num_no_sugs
            {22, 21, 17, 18},  # cs_idxs_to_suggest
            (
                {"Joy": [[22], [18], [17]]},  # themed_incomplete_sugs
                {21},  # cs_idxs_to_suggest
            ),
        ),
        (
            {"Joy": []},  # themed_incomplete_sugs
            {"Joy": 3},  # themed_locs_num_no_sugs
            {22},  # cs_idxs_to_suggest
            (
                {"Joy": [[22], [], []]},  # themed_incomplete_sugs
                set(),  # cs_idxs_to_suggest
            ),
        ),
        (
            {"Joy": []},  # themed_incomplete_sugs
            {"Joy": 3},  # themed_locs_num_no_sugs
            set(),  # cs_idxs_to_suggest
            (
                {"Joy": [[], [], []]},  # themed_incomplete_sugs
                set(),  # cs_idxs_to_suggest
            ),
        ),
    ]


@pytest.mark.parametrize(
    "themed_incomplete_sugs, themed_locs_num_no_sugs, cs_idxs_to_suggest,"
    "expected_result",
    sug_per_loc_helper_test_cases(),
)
def test_sug_per_loc_helper(
    themed_incomplete_sugs, themed_locs_num_no_sugs, cs_idxs_to_suggest, expected_result
):
    seed(123)
    sug_per_loc_helper(
        themed_incomplete_sugs, themed_locs_num_no_sugs, cs_idxs_to_suggest
    )
    assert (themed_incomplete_sugs, cs_idxs_to_suggest) == expected_result


def generate_remaining_sugs_test_cases():
    return [
        (
            {"Joy": {30}},  # cs_themed_idxs_to_replace
            {22, 21},  # cs_idxs_to_suggest
            {"Joy": [[27]]},  # themed_incomplete_sugs
            3,  # max_num_sugs
            (
                set(),  # cs_idxs_to_suggest,
                {"Joy": [[27, 22, 21]]},  # themed_incomplete_sugs
            ),
        ),
        (
            {"Joy": {30, 26, 27}, "Art": {22, 25}},  # cs_themed_idxs_to_replace
            {22, 21, 18},  # cs_idxs_to_suggest
            {"Joy": [[28], [29]]},  # themed_incomplete_sugs
            3,  # max_num_sugs
            (
                set(),  # cs_idxs_to_suggest,
                {"Joy": [[28, 21], [29, 22], [18]]},  # themed_incomplete_sugs
            ),
        ),
        (
            {"Joy": {30, 26, 27}, "Art": {22, 25}},  # cs_themed_idxs_to_replace
            set(),  # cs_idxs_to_suggest
            {"Joy": [[28], [29]]},  # themed_incomplete_sugs
            3,  # max_num_sugs
            (
                set(),  # cs_idxs_to_suggest,
                {"Joy": [[28], [29], []]},  # themed_incomplete_sugs
            ),
        ),
        (
            {
                "Joy": {30, 26},
                "Art": {22, 25},
            },  # cs_themed_idxs_to_replace
            set(),  # cs_idxs_to_suggest
            {"Joy": [[28]]},  # themed_incomplete_sugs
            3,  # max_num_sugs
            (
                set(),  # cs_idxs_to_suggest,
                {"Joy": [[28], []]},  # themed_incomplete_sugs
            ),
        ),
        (
            {
                "Joy": {30, 26},
                "Art": {22, 25},
            },  # cs_themed_idxs_to_replace
            {22, 21, 18},  # cs_idxs_to_suggest
            {},  # themed_incomplete_sugs
            3,  # max_num_sugs
            (
                {22, 21, 18},  # cs_idxs_to_suggest,
                {},  # themed_incomplete_sugs
            ),
        ),
    ]


@pytest.mark.parametrize(
    "cs_themed_idxs_to_replace, cs_idxs_to_suggest, themed_incomplete_sugs,"
    "max_num_sugs, expected_result",
    generate_remaining_sugs_test_cases(),
)
def test_generate_remaining_sugs(
    cs_themed_idxs_to_replace,
    cs_idxs_to_suggest,
    themed_incomplete_sugs,
    max_num_sugs,
    expected_result,
):
    seed(123)
    generate_remaining_sugs(
        cs_themed_idxs_to_replace,
        cs_idxs_to_suggest,
        themed_incomplete_sugs,
        max_num_sugs,
    )
    assert (
        cs_idxs_to_suggest,
        themed_incomplete_sugs,
    ) == expected_result


def complete_sugs_test_cases():
    return [
        (
            {"Joy": [[27, 22, 21]]},  # all_sugs
            {19, 23},  # cs_idxs_to_suggest
            5,  # max_num_sugs
            {"Joy": [[27, 22, 21, 23, 19]]},  # all_sugs
        ),
        (
            {"Joy": [[27, 22, 21]]},  # all_sugs
            {19, 23, 24, 26, 30},  # cs_idxs_to_suggest
            6,  # max_num_sugs
            {"Joy": [[27, 22, 21, 30, 24, 19]]},  # all_sugs
        ),
        (
            {"Joy": [[27, 22, 21]]},  # all_sugs
            {19, 23, 24, 26, 30},  # cs_idxs_to_suggest
            3,  # max_num_sugs
            {"Joy": [[27, 22, 21]]},  # all_sugs
        ),
        (
            {"Joy": [[27, 22, 21]]},  # all_sugs
            set(),  # cs_idxs_to_suggest
            5,  # max_num_sugs
            {"Joy": [[27, 22, 21]]},  # all_sugs
        ),
        (
            {"Joy": [[27], [22, 21]]},  # all_sugs
            {19, 23},  # cs_idxs_to_suggest
            3,  # max_num_sugs
            {"Joy": [[27, 23], [22, 21, 19]]},  # all_sugs
        ),
        (
            {"Joy": [[27], [22, 21]]},  # all_sugs
            {23},  # cs_idxs_to_suggest
            2,  # max_num_sugs
            {"Joy": [[27, 23], [22, 21]]},  # all_sugs
        ),
        (
            {"Joy": [[27], [22, 21]]},  # all_sugs
            {23},  # cs_idxs_to_suggest
            5,  # max_num_sugs
            {"Joy": [[27, 23], [22, 21]]},  # all_sugs
        ),
        (
            {"Joy": [[27], [22, 21]]},  # all_sugs
            {19, 23, 24, 26},  # cs_idxs_to_suggest
            3,  # max_num_sugs
            {"Joy": [[27, 23, 24], [22, 21, 26]]},  # all_sugs
        ),
        (
            {"Joy": [[27], [22, 21]], "History": [[20], [17]]},  # all_sugs
            {19, 23, 24, 30},  # cs_idxs_to_suggest
            3,  # max_num_sugs
            {
                "Joy": [[27, 30, 24], [22, 21]],
                "History": [[20, 23], [17, 19]],
            },  # all_sugs
        ),
        (
            {"Joy": [[27], [22, 21]], "History": [[20], [17]]},  # all_sugs
            {19, 23, 24, 30},  # cs_idxs_to_suggest
            2,  # max_num_sugs
            {
                "Joy": [[27, 23], [22, 21]],
                "History": [[20, 19], [17, 24]],
            },  # all_sugs
        ),
    ]


@pytest.mark.parametrize(
    "all_sugs, cs_idxs_to_suggest, max_num_sugs, expected_result",
    complete_sugs_test_cases(),
)
def test_complete_sugs(all_sugs, cs_idxs_to_suggest, max_num_sugs, expected_result):
    seed(123)
    complete_sugs(all_sugs, cs_idxs_to_suggest, max_num_sugs)
    assert all_sugs == expected_result


def update_mapper_test_cases():
    return [
        (
            {},  # loc_id_to_sugs
            [16, 20, 25],  # cs_locs_to_replace
            {"History": [0, 1], "Art": [2]},  # cs_themed_idxs_to_return
            {
                "History": [[27, 22, 21], [18, 21]],
                "Art": [[17, 18, 22]],
            },  # all_sugs
            {16: [27, 22, 21], 20: [18, 21], 25: [17, 18, 22]},  # loc_id_to_sugs
        ),
        (
            {1: [4, 5]},  # loc_id_to_sugs
            [16, 23, 29, 20, 25],  # cs_locs_to_replace
            {"History": [0, 3], "Art": [1, 4], "Joy": [2]},  # cs_themed_idxs_to_return
            {"History": [[17], []], "Art": [[24], [22]], "Joy": [[]]},  # all_sugs
            {
                1: [4, 5],
                16: [17],
                20: [],
                23: [24],
                25: [22],
                29: [],
            },  # loc_id_to_sugs
        ),
    ]


@pytest.mark.parametrize(
    "loc_id_to_sugs, cs_locs_to_replace, cs_themed_idxs_to_return, all_sugs,"
    "expected_result",
    update_mapper_test_cases(),
)
def test_update_mapper(
    loc_id_to_sugs,
    cs_locs_to_replace,
    cs_themed_idxs_to_return,
    all_sugs,
    expected_result,
):
    seed(123)
    update_mapper(
        loc_id_to_sugs, cs_themed_idxs_to_return, cs_locs_to_replace, all_sugs
    )
    assert loc_id_to_sugs == expected_result


def edit_route_test_cases():
    return [
        (
            {
                1: [],
                2: [],
                3: [],
                4: [],
                5: [],
            },  # locs_to_replace
            True,  # leave_orig_loc
            3,  # max_num_sugs
            {
                1: [6, 12, 9],
                2: [29, 30],
                3: [28, 20, 16],
                4: [25],
                5: [2, 5],
            },  # edited_route
        ),
        (
            {
                1: [],
                2: [29],
                3: [28],
                4: [],
                5: [2],
            },  # locs_to_replace
            True,  # leave_orig_loc
            3,  # max_num_sugs
            {
                1: [6, 12, 9],
                2: [[27, 24, 21, 29], 30],
                3: [[26, 19, 17, 28], 20, 16],
                4: [25],
                5: [[3, 1, 4, 2], 5],
            },  # edited_route
        ),
        (
            {
                1: [],
                2: [29],
                3: [28],
                4: [],
                5: [2],
            },  # locs_to_replace
            False,  # leave_orig_loc
            3,  # max_num_sugs
            {
                1: [6, 12, 9],
                2: [[27, 24, 21], 30],
                3: [[26, 19, 17], 20, 16],
                4: [25],
                5: [[3, 1, 4], 5],
            },  # edited_route
        ),
        (
            {
                1: [],
                2: [],
                3: [],
                4: [],
                5: [2],
            },  # locs_to_replace
            True,  # leave_orig_loc
            1,  # max_num_sugs
            {
                1: [6, 12, 9],
                2: [29, 30],
                3: [28, 20, 16],
                4: [25],
                5: [[1, 2], 5],
            },  # edited_route
        ),
        (
            {
                1: [],
                2: [],
                3: [],
                4: [],
                5: [2],
            },  # locs_to_replace
            True,  # leave_orig_loc
            3,  # max_num_sugs
            {
                1: [6, 12, 9],
                2: [29, 30],
                3: [28, 20, 16],
                4: [25],
                5: [[3, 1, 4, 2], 5],
            },  # edited_route
        ),
        (
            {
                1: [],
                2: [],
                3: [],
                4: [],
                5: [2, 5],
            },  # locs_to_replace
            True,  # leave_orig_loc
            1,  # max_num_sugs
            {
                1: [6, 12, 9],
                2: [29, 30],
                3: [28, 20, 16],
                4: [25],
                5: [[1, 2], [4, 5]],
            },  # edited_route
        ),
        (
            {
                1: [],
                2: [],
                3: [],
                4: [],
                5: [2, 5],
            },  # locs_to_replace
            True,  # leave_orig_loc
            2,  # max_num_sugs
            {
                1: [6, 12, 9],
                2: [29, 30],
                3: [28, 20, 16],
                4: [25],
                5: [[3, 1, 2], [4, 5]],
            },  # edited_route
        ),
    ]


@pytest.mark.parametrize(
    "locs_to_replace, leave_orig_loc, max_num_sugs, expected_result",
    edit_route_test_cases(),
)
def test_edit_route(
    meta_city,
    route_to_edit,
    locs_to_replace,
    leave_orig_loc,
    max_num_sugs,
    expected_result,
):
    seed(123)
    edited_route_to_edit = edit_route(
        meta_city,
        route_to_edit,
        locs_to_replace,
        leave_orig_loc,
        max_num_sugs,
    )
    assert edited_route_to_edit == expected_result
