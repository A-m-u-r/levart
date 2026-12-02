"""Baseline algorithm (suitable for any type of user) logic implemetation."""
import random
from collections import Counter, defaultdict, deque
from copy import deepcopy
from itertools import chain
from math import ceil
from operator import itemgetter
from typing import Literal

import numpy as np
from numpy.typing import NDArray
from pydantic import BaseModel
from scipy.spatial.distance import cosine


class MetaCity(BaseModel):
    """The metadata representing city division by clusters.

    Args:
        clusters_power: The locations number per each cluster.
        clusters_themed_power: The locations number per each theme within each cluster.
        clusters_vecs: The normalized clusters_themed_power to the clusters power.
        clusters_themed_idxs: The locations indexes per each theme within each cluster.
        loc_to_cluster: The mapper location index -> cluster index.

    """

    clusters_power: list[int]
    clusters_themed_power: list[dict[str, int]]
    clusters_vecs: list[dict[str, float]]
    clusters_themed_idxs: list[dict[str, set[int]]]
    loc_to_cluster: dict[int, int]


def update_meta_filtration(
    meta_city: MetaCity, idxs_to_remove: set[int], *, preserve_empty: bool = False
) -> MetaCity:
    """Remove inappropriate locations from the city meta data for the specific user.

    Args:
        meta_city: The MetaCity instance for one city.
        idxs_to_remove: The indexes to be removed from the meta.

    Returns:
        user_meta_city: The updated MetaCity instance.

    """
    user_meta_city = MetaCity(
        clusters_power=[],
        clusters_themed_power=[],
        clusters_vecs=[],
        clusters_themed_idxs=[],
        loc_to_cluster=meta_city.loc_to_cluster,  # Leave mapper the same
    )
    for cs_idx, _ in enumerate(meta_city.clusters_power):
        # Deal with themed idxs
        cs_themed_idxs = deepcopy(meta_city.clusters_themed_idxs[cs_idx])
        cs_themed_power = deepcopy(meta_city.clusters_themed_power[cs_idx])
        cs_power = deepcopy(meta_city.clusters_power[cs_idx])
        for theme in meta_city.clusters_themed_idxs[cs_idx]:
            themed_idxs_to_remove = set()
            for idx in meta_city.clusters_themed_idxs[cs_idx][theme]:
                if idx in idxs_to_remove:
                    themed_idxs_to_remove.add(idx)
                    cs_themed_power[theme] -= 1
                    cs_power -= 1
            cs_themed_idxs[theme] -= themed_idxs_to_remove
        if not cs_power:
            # Editing refers to original cluster indexes, so retain empty slots.
            if preserve_empty:
                user_meta_city.clusters_power.append(0)
                user_meta_city.clusters_themed_power.append(cs_themed_power)
                user_meta_city.clusters_vecs.append({k: 0.0 for k in cs_themed_power})
                user_meta_city.clusters_themed_idxs.append(cs_themed_idxs)
            continue
        # Recalculate cluster vec
        cs_vec = {k: v / cs_power for k, v in cs_themed_power.items()}

        user_meta_city.clusters_power.append(cs_power)
        user_meta_city.clusters_themed_power.append(cs_themed_power)
        user_meta_city.clusters_vecs.append(cs_vec)
        user_meta_city.clusters_themed_idxs.append(cs_themed_idxs)
    return user_meta_city


def create_user_vector(
    user_interest: dict[str, float], tshd: float = 0.1
) -> NDArray[np.float64]:
    """Create user vector from user's levels of interest per theme.

    Convert the latter to array with elements from 0 to 1 and remove
    from it the interests with power below the specific treshold value.

    Args:
        user_interest: The dict containing pairs of theme and the corresponding
            level of interest (float in range (0, 1)) for the specific user.
        tshd: A float in range (0, 1) that represents the value
            below which the level of interest is considered to be low,
            i.e. equals to zero.

    Returns:
        user_vec_corr: The corrected user vector.

    """
    if not 0 < tshd < 1:
        raise ValueError(
            f"The threshold value {tshd} should be a float in (0, 1) range."
        )
    user_vec = np.array(list(user_interest.values()))
    mask = user_vec >= tshd
    user_vec[mask] = np.exp(user_vec[mask]) / sum(np.exp(user_vec[mask]))
    user_vec_corr: NDArray[np.float64] = np.where(mask, user_vec, 0)
    return user_vec_corr


def build_hierarchy(
    user_vec: NDArray[np.float64], clusters_vecs: list[dict[str, float]]
) -> list[tuple[float, int]]:
    """Sort clusters by order.

    The order is defined by the similarity of user vector and cluster vector.

    Args:
        user_vec: The corrected user vector.
        clusters_vecs: The locations number per each theme within each cluster,
            normalized to the clusters power.

    Returns:
        The list of tuples where tuple contains the Cosine distance and
            index of cluster, sorted in ascending order by the former.

    """
    sorted_by_similarity: list[tuple[float, int]] = [
        (cosine(user_vec, list(cluster_vec.values())), i)
        for i, cluster_vec in enumerate(clusters_vecs)
    ]
    sorted_by_similarity.sort(key=lambda x: x[0])
    return sorted_by_similarity


def process_theme_location(
    theme: str,
    cs_themed_idxs: dict[str, set[int]],
    recs_per_day: list[int],
    k: int,
    cs_dried_themes: set[str],
    themes_container: list[str] | deque[str],
) -> int:
    """Try to generate one recommendation for the specific day from theme locations.

    Args:
        theme: The theme that location must belong to.
        cs_themed_idxs: The locations indexes per each theme within a cluster.
        recs_per_day: The forming list containing recommendations for that day.
        k: The current number of locations on that day.
        cs_dried_themes: The list containing dried out themes with no locations for
            current cluster.
        themes_container: The structure to save theme if no location is found.

    Returns:
        The updated (+1 or the same) number of locations on that day.

    """
    loc_idxs = tuple(cs_themed_idxs[theme])
    if loc_idxs:
        loc_idx = random.choice(loc_idxs)  # Pick random location
        recs_per_day.append(loc_idx)
        k += 1
        cs_themed_idxs[theme].remove(loc_idx)  # Update meta
        if len(loc_idxs) == 1:
            cs_dried_themes.add(theme)
    else:
        themes_container.append(theme)
        cs_dried_themes.add(theme)
    return k


def get_recos(
    sorted_clusters: list[tuple[float, int]],
    themes: tuple[str, ...],
    city_data: MetaCity,
    user_vec: tuple[float, ...],
    num_days: int,
    locs_per_day: int,
) -> list[list[int]]:
    """Baseline algorithm body to generate recos for user.

    Args:
        sorted_clusters: The index of location.
        themes: The list of locations' themes.
        city_data: The MetaCity instance.
        user_vec: The corrected user interest vector. Interest values match themes order
            from "themes" arg.
        num_days: The number of days user want to travel.
        locs_per_day: The limit number of locations that must be shown per day.

    Returns:
        The list containing lists of recommedations per each day.

    """
    cs_num = len(sorted_clusters)
    best_cs_idx: int = 0
    cur_cs_idx = sorted_clusters[best_cs_idx][1]

    deffered_themes: deque[str] = deque([])
    actual_themes_num = len(user_vec) - user_vec.count(0.0)
    cs_dried_themes: set[str] = set()
    cs_switched: bool = False

    # Cluster data
    cs_themed_idxs = city_data.clusters_themed_idxs[cur_cs_idx]

    recs: list[list[int]] = []
    for _ in range(num_days):  # Recommend for each day
        recs_per_day: list[int] = []
        k = 0
        while k < locs_per_day:
            if cs_switched:
                deffered_themes_to_return: list[str] = []
                while deffered_themes and k < locs_per_day:
                    queue_theme = deffered_themes.popleft()
                    k = process_theme_location(
                        queue_theme,
                        cs_themed_idxs,
                        recs_per_day,
                        k,
                        cs_dried_themes,
                        deffered_themes_to_return,
                    )
                deffered_themes.extendleft(deffered_themes_to_return[::-1])
                cs_switched = not cs_switched
                if k == locs_per_day:
                    break
            # Pick theme from user probability distribution
            picked_theme = random.choices(population=themes, weights=user_vec)[0]
            k = process_theme_location(
                picked_theme,
                cs_themed_idxs,
                recs_per_day,
                k,
                cs_dried_themes,
                deffered_themes,
            )
            if len(cs_dried_themes) == actual_themes_num and best_cs_idx < cs_num - 1:
                # Cluster is empty, switch to the next similar one
                best_cs_idx += 1
                cur_cs_idx = sorted_clusters[best_cs_idx][1]
                cs_themed_idxs = city_data.clusters_themed_idxs[cur_cs_idx]
                cs_dried_themes = set()
                cs_switched = not cs_switched
                break
            if len(cs_dried_themes) == actual_themes_num and best_cs_idx == cs_num - 1:
                # The last matching locations can fill only part of a day. Keep
                # them instead of returning an empty or truncated route.
                if recs_per_day:
                    recs.append(recs_per_day)
                return recs
        recs.append(recs_per_day)
    return recs


def get_order_for_recs_completion(recs: list[list[int]], num_days: int) -> list[int]:
    """Implementation of the "one_is_enough" scheme.

    Args:
        recs: The list containing lists of recommendations per each day.
        num_days: The number of days a user wants to travel.

    Returns:
        The list containing indexes (i.e. days numbers) from where locations should
            be moved to empty days.

    """
    # Sort recs and create link between new and old indexes to return back eventually
    sorted_recs: list[list[int]] = []
    sort_index: list[int] = []
    for idx, recs_per_day in sorted(
        enumerate(recs), key=lambda x: len(x[1]), reverse=True
    ):
        sort_index.append(idx)
        sorted_recs.append(recs_per_day)
    idxs_mapper = dict(zip(range(len(recs)), sort_index))
    recs_to_modify = deepcopy(sorted_recs)

    i: int = 0
    order: list[int] = []
    while len(order) < num_days - len(recs) and len(recs_to_modify[i]) > len(
        recs_to_modify[i + 1]
    ):
        del recs_to_modify[i][-1]
        order.append(i)
    if len(order) == num_days - len(recs):
        return list(idxs_mapper[idx] for idx in order)

    same_len: list[int] = [0]
    while True:
        while i < len(recs) - 1 and len(recs_to_modify[i + 1]) == len(
            recs_to_modify[i]
        ):
            i += 1
            same_len.append(i)
        for item in same_len:
            del recs_to_modify[item][-1]
            order.append(item)
            if len(order) == num_days - len(recs):
                return list(idxs_mapper[idx] for idx in order)


def complete_recs(
    recs: list[list[int]],
    num_days: int,
    clusters: tuple[int] | None = None,
    scheme: Literal["one_is_enough", "balance"] = "one_is_enough",
) -> list[list[int]]:
    """Complete recs, if necessary, by locations relocating utilizing different schemas.

    There are scenarios for recs completion:
        Case 0: Recommendations are complete, nothing to be done.
        Case 1: Very few locations + many days = leave 1 location per day.
        Case 2: Reconfigure recommendations according to one of the schemes.

    There are 2 schemas provided:
        1. With "one_is_enough" it just fills an each empty day with one recommendation
            starting from the most populated with recs day to the least.
        2. With "balance" it fills an each empty day in such way that the difference in
            recs number per day is minimized.

    Args:
        recs: The list containing lists of recommendations per each day.
        num_days: The number of days a user wants to travel.
        clusters: The tuple where value matches the cluster index and the value
            position at the structure - the day number.
        scheme: The scheme that will be utilized if possible.

    Returns:
        The reconfigurated and completed recs or the original ones.

    """
    if num_days == len(recs):  # Case 0
        return recs
    num_locs = sum(len(recs_per_day) for recs_per_day in recs)
    if num_days - num_locs >= 0:  # Case 1
        return [[one_loc_rec] for one_loc_rec in chain.from_iterable(recs)]
    if scheme == "one_is_enough":  # Case 2
        recs.extend(
            [[recs[idx].pop()] for idx in get_order_for_recs_completion(recs, num_days)]
        )
        return recs
    if scheme == "balance" and clusters:  # Case 2
        # Case
        # TODO(): Implement "balance" scheme
        pass
    return recs


#################################################################################
# EDITING A ROUTE                                                               #
#################################################################################


def group_clusters_locs(
    meta_city: MetaCity, locs_to_replace: dict[int, list[int]]
) -> defaultdict[int, list[int]]:
    """Group all locations to replace by clusters.

    Args:
        meta_city: The MetaCity instance for one city.
        locs_to_replace: The list of route locations ids to replace per each day.

    Returns:
        grouped_locs_to_replace: The locations grouped by clusters.

    """
    grouped_locs_to_replace: defaultdict[int, list[int]] = defaultdict(list)
    for day_locs in locs_to_replace.values():
        for loc in day_locs:
            grouped_locs_to_replace[meta_city.loc_to_cluster[loc]].append(loc)
    return grouped_locs_to_replace


def _cluster_index_offset(meta_city: MetaCity) -> int:
    """Detect original 1-based and current 0-based location mappings."""
    for location, cluster_id in meta_city.loc_to_cluster.items():
        zero_based = (
            0 <= cluster_id < len(meta_city.clusters_themed_idxs)
            and any(location in ids for ids in meta_city.clusters_themed_idxs[cluster_id].values())
        )
        one_based = (
            1 <= cluster_id <= len(meta_city.clusters_themed_idxs)
            and any(location in ids for ids in meta_city.clusters_themed_idxs[cluster_id - 1].values())
        )
        if zero_based != one_based:
            return 0 if zero_based else 1
    raise ValueError("Cannot determine cluster index convention from location metadata")


def generate_helper_structures(
    cs_locs_to_replace: list[int],
    cs_id: int,
    meta_city: MetaCity,
    user_meta_city: MetaCity,
) -> tuple[
    defaultdict[str, set[int]],
    dict[str, set[int]],
    defaultdict[str, list[int]],
]:
    """Create structures to help proccesing locations and build suggestions.

    The main idea is to group locations to replace by themes and deal with them inside
    each cluster separately. After suggestions are generated, it is necessary to return
    to the initial structure.

    Args:
        cs_locs_to_replace: The cluster locations (their ids) user want to replace.
        cs_id: The cluster id, 0-indexed.
        meta_city: The MetaCity instance for one city.
        user_meta_city: The meta_city without locations that form user route and were
            filtered if filtration was applied at the building route stage.

    Returns:
        A tuple containing

        - cs_themed_idxs_to_replace: The themed cluster locations to replace.
        - cs_themed_idxs_to_suggest: The all remaining themed cluster locations to
            choose locations from.
        - cs_themed_idxs_to_return: The themed cluster locations to replace but instead
            of the location id there are indexes representing its position in cs_locs.

    """
    # Create themes sequence according to the location theme
    themes: list[str] = []
    for loc in cs_locs_to_replace:
        for theme, locs in meta_city.clusters_themed_idxs[cs_id].items():
            if loc in locs:
                themes.append(theme)
                break

    cs_themed_idxs_to_replace: defaultdict[str, set[int]] = defaultdict(set)
    cs_themed_idxs_to_return: defaultdict[str, list[int]] = defaultdict(list)
    for idx, (theme, loc) in enumerate(zip(themes, cs_locs_to_replace)):
        cs_themed_idxs_to_replace[theme].add(loc)
        cs_themed_idxs_to_return[theme].append(idx)

    cs_themed_idxs_to_suggest = user_meta_city.clusters_themed_idxs[cs_id]
    return (
        cs_themed_idxs_to_replace,
        cs_themed_idxs_to_suggest,
        cs_themed_idxs_to_return,
    )


def generate_thematic_sugs(
    cs_themed_idxs_to_replace: defaultdict[str, set[int]],
    cs_themed_idxs_to_suggest: dict[str, set[int]],
    max_num_sugs: int,
) -> tuple[set[int], dict[str, list[list[int]]], dict[str, list[list[int]]], int]:
    """Generate suggestions for the thematic locations.

    For the thematic locations the same theme is primarily considered as the suggestions
    pool. "Balance" scheme is utilized: it reduces the difference between the number of
    suggestions per loc among the themes so the situation when one thematic has many
    suggestions and another one no suggestions at all is not possible. If it is impossible
    to provide at least one suggestion for all themed locations to replace then
    suggestions for this locations are classified as incomplete.

    Args:
        cs_themed_idxs_to_replace: The themed cluster locations to replace.
        cs_themed_idxs_to_suggest: The all remaining themed cluster locations to choose
            thematic locations from.
        max_num_sugs: The maximum number of suggestions per location.

    Returns:
        A tuple containing

        - cs_idxs_to_suggest: The flattened themed cluster locations to choose thematic
            locations from.
        - themed_sugs: The complete suggestions, i.e. at least one suggestion per loc
            provided within each theme.
        - themed_incomplete_sugs: The incomplete suggestions, i.e. contaning at least one
            location with no suggestions at all.
        - max_num_sugs: The number of suggestions limit per location.

    """
    themed_incomplete_sugs: dict[str, list[list[int]]] = {}
    themed_sugs: dict[str, list[list[int]]] = {}
    # Get the maximum number of suggestions per "complete" theme
    max_nums_sugs_per_theme = {
        theme: ceil(len(locs_set) / len(cs_themed_idxs_to_replace[theme]))
        for theme, locs_set in cs_themed_idxs_to_suggest.items()
        if theme in cs_themed_idxs_to_replace
        and len(locs_set) >= len(cs_themed_idxs_to_replace[theme])
    }
    if max_nums_sugs_per_theme:  # Calculate the number of suggestions limit per loc
        max_num_sugs = min(max_num_sugs, *max_nums_sugs_per_theme.values())

    for theme, locs_set in cs_themed_idxs_to_replace.items():
        if not theme:
            continue
        if theme in max_nums_sugs_per_theme:
            random_sugs = random.sample(
                tuple(cs_themed_idxs_to_suggest[theme]),
                min(
                    len(cs_themed_idxs_to_suggest[theme]), len(locs_set) * max_num_sugs
                ),
            )
            cs_themed_idxs_to_suggest[theme] -= set(random_sugs)

            sugs_for_theme: list[list[int]] = [
                [] for _ in range(len(cs_themed_idxs_to_replace[theme]))
            ]
            for _ in range(max_num_sugs):  # Fill the suggestions
                for loc_sugs in sugs_for_theme:
                    try:
                        loc_sugs.append(random_sugs.pop())
                    except IndexError:
                        break
            themed_sugs[theme] = sugs_for_theme
        else:
            themed_incomplete_sugs[theme] = [
                [loc]
                for loc in random.sample(
                    tuple(cs_themed_idxs_to_suggest[theme]),
                    len(cs_themed_idxs_to_suggest[theme]),
                )
            ]
            cs_themed_idxs_to_suggest[theme] = set()
    # Flatten themed locations into single generative pool of locations
    cs_idxs_to_suggest = set(chain.from_iterable(cs_themed_idxs_to_suggest.values()))
    return cs_idxs_to_suggest, themed_sugs, themed_incomplete_sugs, max_num_sugs


def sug_per_loc_helper(
    themed_incomplete_sugs: dict[str, list[list[int]]],
    themed_locs_num_no_sugs: dict[str, int],
    cs_idxs_to_suggest: set[int],
) -> None:
    """Provide if possible at least one suggestion for locations of incomplete themes.

    By incomplete themes the themes without at least one alternative location for all
    are meant. This function complete suggestions to one for as much locations as
    possible. It modifies structures containing suggestions, i.e. themed_incomplete_sugs,
    and generative pool, i.e. cs_idxs_to_suggest.

    Args:
        themed_incomplete_sugs: The incomplete suggestions, i.e. contaning at least one
            location with no suggestions at all.
        themed_locs_num_no_sugs: The number of locations with no suggestions per theme.
        cs_idxs_to_suggest: The flattened themed cluster locations to choose thematic
            locations from.

    """
    num_sugs = min(sum(themed_locs_num_no_sugs.values()), len(cs_idxs_to_suggest))
    random_sugs = random.sample(tuple(cs_idxs_to_suggest), num_sugs)
    cs_idxs_to_suggest -= set(random_sugs)
    for theme, locs_num_no_sugs in themed_locs_num_no_sugs.items():
        themed_incomplete_sugs[theme].extend(
            [
                [random_sugs.pop()] if random_sugs else []
                for _ in range(locs_num_no_sugs)
            ]
        )


def generate_remaining_sugs(
    cs_themed_idxs_to_replace: defaultdict[str, set[int]],
    cs_idxs_to_suggest: set[int],
    themed_incomplete_sugs: dict[str, list[list[int]]],
    max_num_sugs: int,
) -> None:
    """Generate suggestions for the locations of incomplete themes.

    First, it tries to provide at least one suggestion for each location and then, if the
    pool is not empty, evenly fill all suggestions up to the specified limit. It modifies
    structures containing suggestions, i.e. themed_incomplete_sugs, and generative pool,
    i.e. cs_idxs_to_suggest.

    Args:
        cs_themed_idxs_to_replace: The themed cluster locations to replace.
        cs_idxs_to_suggest: The flattened themed cluster locations to choose thematic
            locations from.
        themed_incomplete_sugs: The incomplete suggestions, i.e. contaning at least
            one location with no suggestions at all.
        max_num_sugs: The maximum number of alternative locations per one location.

    """
    if not themed_incomplete_sugs:
        return

    themed_locs_num_no_sugs = {  # Define the number of locations with no suggestions
        theme: len(cs_themed_idxs_to_replace[theme]) - len(sugs)
        for theme, sugs in themed_incomplete_sugs.items()
    }
    sug_per_loc_helper(
        themed_incomplete_sugs, themed_locs_num_no_sugs, cs_idxs_to_suggest
    )
    if cs_idxs_to_suggest:
        num_locs_to_replace = sum(map(len, themed_incomplete_sugs.values()))
        max_num_sugs = min(  # Calculate the number of suggestions limit per loc
            max_num_sugs,
            ceil(len(cs_idxs_to_suggest) / num_locs_to_replace) + 1,
        )
        random_sugs = random.sample(
            tuple(cs_idxs_to_suggest),
            min(len(cs_idxs_to_suggest), num_locs_to_replace * (max_num_sugs - 1)),
        )
        cs_idxs_to_suggest -= set(random_sugs)
        for _ in range(max_num_sugs - 1):
            for sugs in themed_incomplete_sugs.values():
                for loc_sugs in sugs:
                    try:
                        loc_sugs.append(random_sugs.pop())
                    except IndexError:
                        return
    return


def complete_sugs(
    all_sugs: dict[str, list[list[int]]],
    cs_idxs_to_suggest: set[int],
    max_num_sugs: int,
) -> None:
    """Complete suggestions if possible for all locations to replace.

    It sticks to the "balance" scheme so it means that suggestions are filled up
    from the least complete to the most. It modifies structure containing
    suggestions, i.e. all_sugs.

    Args:
        all_sugs: The all current suggestions for all locations to replace.
        cs_idxs_to_suggest: The flattened themed cluster locations to choose thematic
            locations from.
        max_num_sugs: The maximum number of alternative locations per one location.

    """
    if not all_sugs:
        return
    required_num_sugs = min(
        len(cs_idxs_to_suggest),
        sum(  # Calculate the number of suggestions that locations lack in total
            sum(max_num_sugs - len(loc_sugs) for loc_sugs in sugs)
            for sugs in all_sugs.values()
        ),
    )
    random_sugs = random.sample(tuple(cs_idxs_to_suggest), required_num_sugs)
    num_sugs_per_loc_nested = (tuple(map(len, sugs)) for sugs in all_sugs.values())
    num_sugs_per_loc = tuple(chain.from_iterable(num_sugs_per_loc_nested))
    min_num_sugs = min(num_sugs_per_loc)
    counter = Counter(num_sugs_per_loc)
    while True:
        for sugs in all_sugs.values():
            for loc_sugs in sugs:
                if len(loc_sugs) == min_num_sugs:
                    try:
                        loc_sugs.append(random_sugs.pop())
                    except IndexError:
                        return
                    counter[min_num_sugs] -= 1
                    counter[min_num_sugs + 1] += 1
                if not counter[min_num_sugs]:
                    min_num_sugs += 1


def update_mapper(
    loc_id_to_sugs: dict[int, list[int]],
    cs_themed_idxs_to_return: defaultdict[str, list[int]],
    cs_locs_to_replace: list[int],
    all_sugs: dict[str, list[list[int]]],
) -> None:
    """Update mapper for all locs to replace to corresponding suggestions.

    It modifies mapper loc_id_to_sugs for each grouped by cluster locations to replace.

    Args:
        loc_id_to_sugs: The mapper location id -> suggestions for it.
        cs_themed_idxs_to_return: The themed cluster locations but instead of the
            location id there are indexes representing its position in cs_locs.
        cs_locs_to_replace: The cluster locations (their ids) user want to replace.
        all_sugs: The completed suggestions for all locations to replace.

    """
    idxs_to_return_to_sugs = [
        (cs_themed_idxs_to_return[theme], theme_sugs)
        for theme, theme_sugs in all_sugs.items()
    ]

    for idxs, theme_sugs in idxs_to_return_to_sugs:
        if len(theme_sugs) == 1:
            loc_id_to_sugs[cs_locs_to_replace[idxs[0]]] = theme_sugs[0]
        else:
            for loc_id, loc_sugs in zip(
                itemgetter(*idxs)(cs_locs_to_replace), theme_sugs
            ):
                loc_id_to_sugs[loc_id] = loc_sugs


def edit_route(
    meta_city: MetaCity,
    route_to_edit: dict[int, list[int]],
    locs_to_replace: dict[int, list[int]],
    leave_orig_loc: bool = True,
    max_num_sugs: int = 3,
) -> dict[int, list[int | list[int]]]:
    """Edit route by adding suggestions - alternative locations.

    The idea is to process improper locations picked by user at once and generate
    alternative locations as suggestions. Alternative locations are from the same cluster
    for all locations and probably some of the same theme for thematic locations.

    Args:
        meta_city: The MetaCity instance.
        route_to_edit: The user's route to edit.
        locs_to_replace: The list of locations ids from route to replace per each day.
        leave_orig_loc: The flag whether include original location in suggestions or not.
        max_num_sugs: The maximum number of alternative locations per one location.

    Returns:
        Edited route where locations to replace are changed to suggestions.

    """
    # TODO: Take into account also filtration to exclude improper locations
    user_meta_city = update_meta_filtration(
        meta_city, set(chain.from_iterable(route_to_edit.values())), preserve_empty=True
    )

    grouped_locs = group_clusters_locs(meta_city, locs_to_replace)
    cluster_offset = _cluster_index_offset(meta_city) if grouped_locs else 0

    loc_id_to_sugs: dict[int, list[int]] = {}
    for cs_id, cs_locs in grouped_locs.items():
        (
            cs_themed_idxs_to_replace,
            cs_themed_idxs_to_suggest,
            cs_themed_idxs_to_return,
        ) = generate_helper_structures(
            cs_locs, cs_id - cluster_offset, meta_city, user_meta_city
        )

        (
            cs_idxs_to_suggest,
            themed_sugs,
            themed_incomplete_sugs,
            thematic_max_num_sugs,
        ) = generate_thematic_sugs(
            cs_themed_idxs_to_replace, cs_themed_idxs_to_suggest, max_num_sugs
        )
        generate_remaining_sugs(
            cs_themed_idxs_to_replace,
            cs_idxs_to_suggest,
            themed_incomplete_sugs,
            thematic_max_num_sugs,
        )
        sugs = themed_sugs | themed_incomplete_sugs
        complete_sugs(sugs, cs_idxs_to_suggest, max_num_sugs)
        update_mapper(loc_id_to_sugs, cs_themed_idxs_to_return, cs_locs, sugs)

    if leave_orig_loc:
        # Include original location to sugs
        for loc_id, loc_sugs in loc_id_to_sugs.items():
            loc_sugs.append(loc_id)

    edited_route = {
        day_num: [loc_id_to_sugs.get(loc, loc) for loc in day_locs]
        for day_num, day_locs in route_to_edit.items()
    }
    return edited_route
