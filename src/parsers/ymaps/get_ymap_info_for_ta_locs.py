import argparse
import json
import os
from pathlib import Path

from src.parsers.ymaps.ymaps_parse_location_info import ymaps_get_objects_main_info

FILE = Path(__file__).resolve()
ROOT_ABS = FILE.parents[0]
ROOT = Path(os.path.relpath(ROOT_ABS, Path.cwd()))


def main(args: argparse.Namespace) -> None:
    """Grabs main info about TA places from YANDEX MAPS."""
    with open(args.input, "r", encoding="utf-8") as file:
        ta_loc_to_yandex_org_id: dict[str, dict] = json.load(file)

    for city_id, object_types in ta_loc_to_yandex_org_id.items():
        for object_type, ta_object_to_yandex_id in object_types.items():
            yandex_obj_ids: list[int] = list(
                filter(lambda org_id: org_id != -1, ta_object_to_yandex_id.values())
            )
            ymaps_get_objects_main_info(
                city_id=city_id,
                object_type=object_type,
                object_ids=yandex_obj_ids,
                save_folder=f"{args.save_folder}/{city_id}/{object_type}",
            )


def parse_args() -> argparse.Namespace:
    """CLI arguments parser.

    Returns:
        The instance of argparse.Namespace.

    """
    parser = argparse.ArgumentParser(
        description="Grabs main info about TA places from YANDEX MAPS"
    )
    parser.add_argument(
        "--input",
        type=str,
        default=f"{ROOT}\\data\\external\\ymaps\\yandex_IDs_of_TA_locations.json",
        help="Yandex IDs of TA locations (json)",
    )
    parser.add_argument(
        "--save-folder",
        type=str,
        default=f"{ROOT}\\data\\external\\ymaps\\TA_locs",
        help="The output folder",
    )
    return parser.parse_args()


if __name__ == "__main__":
    main(parse_args())
