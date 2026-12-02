import os
import pickle
from pathlib import Path

from sqlalchemy import text

from .baseline import MetaCity
from .demo_data import CITIES, THEMES


def get_project_root() -> Path:
    """Return the absolute path of the root project folder"""
    return Path(__file__).parent.parent.parent.parent.parent


root = get_project_root()
META_PATH = os.path.join(root, "src/backend/service/algorithm")
TUMEN_META_PATH = os.path.join(META_PATH, "tumen.pickle")

with open(TUMEN_META_PATH, "rb") as f:
    tumen = pickle.load(f)
tumen_obj = MetaCity.model_validate(tumen)

def demo_meta(city):
    themed = {theme: set() for theme in THEMES}
    for place_id, _, _, _, _, theme in city['places']:
        themed[theme].add(place_id)
    counts = {theme: len(ids) for theme, ids in themed.items()}
    total = sum(counts.values())
    return MetaCity(
        clusters_power=[total],
        clusters_themed_power=[counts],
        clusters_vecs=[{theme: count / total for theme, count in counts.items()}],
        clusters_themed_idxs=[themed],
        loc_to_cluster={place[0]: 0 for place in city['places']},
    )


# The bundled Tyumen metadata has no matching place data in this local install.
# Demo IDs and the database are generated from the same curated catalogue.
metas = {city_id: demo_meta(city) for city_id, city in CITIES.items()}


def get_city_meta(db, city_id: int) -> MetaCity | None:
    """Build current route metadata from the catalog, with legacy fallback."""
    rows = db.execute(
        text('SELECT place_id, theme FROM dbo.levart_catalog WHERE city_id = :city_id ORDER BY place_id'),
        {'city_id': city_id},
    ).all()
    if not rows:
        return metas.get(city_id)
    themed = {theme: set() for theme in THEMES}
    for place_id, theme in rows:
        if theme in themed:
            themed[theme].add(place_id)
    counts = {theme: len(ids) for theme, ids in themed.items()}
    total = sum(counts.values())
    if not total:
        return None
    return MetaCity(
        clusters_power=[total], clusters_themed_power=[counts],
        clusters_vecs=[{theme: count / total for theme, count in counts.items()}],
        clusters_themed_idxs=[themed],
        loc_to_cluster={place_id: 0 for ids in themed.values() for place_id in ids},
    )
