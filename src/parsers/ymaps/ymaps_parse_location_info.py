import json
import random
import time

from bs4 import BeautifulSoup
from playwright.sync_api import Browser, Page, sync_playwright
from utils import save_to_json

object_type_to_url_template: dict[str, str] = {
    "org": "https://yandex.ru/maps/org/-/{object_id}",
    "geo": "https://yandex.ru/maps/geo/-/{object_id}",
    "stops": "https://yandex.ru/maps/{city_id}/-/stops/{object_id}",
}


def _ymaps_parse_object_info(
    city_id: str, object_type: str, object_id: int, page: Page
) -> dict:
    """Parses object main info by its ID and TYPE from YANDEX maps.

    Args:
        city_id (str): yandex map's city id.
        object_type (str): object type like 'org'/'geo'/...
        object_id (int): unique object ID.
        page (Page): Playwright's page.

    Returns:
        (dict) Organization info in dictionary.

    """
    url = object_type_to_url_template[object_type].format(
        city_id=city_id, object_id=object_id
    )
    page.goto(url)

    html_string: str = page.content()
    meta_string = (
        BeautifulSoup(html_string, "html.parser")
        .find("script", class_="state-view")
        .text
    )
    meta = json.loads(meta_string)

    obj_main_info = {}
    if object_type == "org":
        obj_main_info = meta["stack"][0]["results"]["items"][0]
    if object_type == "geo":
        obj_main_info = meta["stack"][0]["response"]["items"][0]
    if object_type == "stops":
        obj_main_info = meta["stack"][0]["stops"]["data"]
    return obj_main_info


def ymaps_get_objects_main_info(
    city_id: str, object_type: str, object_ids: list[int], save_folder: str
) -> None:
    """Gets a list of YANDEX object IDs of a certain type and extracts main info.

    Main info is extracted for each object using playwright.sync_api.Browser.
    All results are saved in JSON files in save_folder.

    Args:
        city_id (str): yandex map's city id.
        object_type (str): object type like 'org'/'geo'/...
        object_ids (list[int]): yandex ids of this object_type.
        save_folder (str): saving folder path.

    """
    with sync_playwright() as pw:
        browser: Browser = pw.chromium.launch(headless=False)
        page: Page = browser.new_page()

        for object_id in object_ids:
            object_main_info_dict = _ymaps_parse_object_info(
                city_id=city_id, object_type=object_type, object_id=object_id, page=page
            )
            save_to_json(
                file_name=f"{object_id}.json",
                folder_path=save_folder,
                value=object_main_info_dict,
            )
            print("Parsed ", object_type, object_id)
            time.sleep(2 * random.random())
        page.close()
        browser.close()
