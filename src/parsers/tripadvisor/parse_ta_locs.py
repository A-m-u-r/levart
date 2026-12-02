import argparse
import json
import os
import time
from pathlib import Path

from joblib import Parallel, delayed
from selenium import webdriver
from selenium.common.exceptions import (
    NoSuchElementException,
    StaleElementReferenceException,
    TimeoutException,
)
from selenium.webdriver.common.by import By
from selenium.webdriver.common.desired_capabilities import DesiredCapabilities
from selenium.webdriver.support import expected_conditions
from selenium.webdriver.support.wait import WebDriverWait

FILE = Path(__file__).resolve()
ROOT_ABS = FILE.parents[0]
ROOT = Path(os.path.relpath(ROOT_ABS, Path.cwd()))

# HTML things
show_more_xp = '//*[@id="tab-data-qa-reviews-0"]/div/div[5]/button'

name_class = "iSVKr"
address_block_class = "IjjLa"
address_inner_tag_variant_1 = "span"
address_inner_class_variant_2 = "MJ"
rating_block_class = "yFKLG"
rating_inner_class = "biGQs"
tag_class = "fIrGe"

reviews_qty_class = "yyzcQ"
reviews_section_class = "LbPSX"

review_block_class = "_c"
review_texts_tag = "yCeTE"
review_date_block_class = "TreSq"
review_date_tag = "div"  # Опубликовано 29 апреля 2018 г.
review_likes_class = "kLqdM"
review_rating_class = "UctUV"  # доступ к аттрибуту aria-label
review_tag_class = "RpeCd"  # 'Март 2021 г. • Бизнес'

next_button_block_class = "xkSty"
next_button_inner_tag = "a"


def get_reviews_from_this_page(driver: webdriver.Chrome) -> list[dict]:
    """Extracts reviews on this page.

    Args:
        driver (webdriver.Chrome): The browser instance.

    Returns:
        The list with reviews.

    """
    try:
        review_section = WebDriverWait(driver, 2).until(
            lambda d: d.find_element(By.CSS_SELECTOR, f"div.{reviews_section_class}")
        )
        review_blocks = review_section.find_elements(
            By.CSS_SELECTOR, f"div.{review_block_class}"
        )
    except NoSuchElementException:
        review_blocks = []
    except TimeoutException:
        review_blocks = []
        print("ERROR: TimeoutException review_section")

    reviews = []
    try:  # pylint: disable=too-many-try-statements
        for block in review_blocks:
            review_title, review_body = [
                it.text for it in block.find_elements(By.CLASS_NAME, review_texts_tag)
            ]
            try:
                possible_review_tag = block.find_element(
                    By.CLASS_NAME, review_tag_class
                ).text
                if "•" in possible_review_tag:
                    review_tag = possible_review_tag.split(" • ")[1:]
                else:
                    review_tag = []
            except NoSuchElementException:
                review_tag = []

            review_date_block = block.find_element(
                By.CLASS_NAME, review_date_block_class
            )
            review_date_texts = review_date_block.find_elements(
                By.TAG_NAME, review_date_tag
            )
            if len(review_date_texts) == 3:
                review_date = review_date_texts[1]
                review_tag.append("PROMPT TRANSLATED")
            else:
                review_date = review_date_texts[0]
                review_tag.append("RU")

            review_date = review_date.text.replace("Опубликовано ", "")

            review_likes = int(
                block.find_element(By.CLASS_NAME, review_likes_class).text
            )
            try:
                review_rating = float(  # noqa: ECE001
                    block.find_element(By.CLASS_NAME, review_rating_class)
                    .get_attribute("aria-label")
                    .split(" ")[0]
                    .replace(",", ".")
                )
            except NoSuchElementException:
                review_rating = None

            review = {
                "review_title": review_title,
                "review_body": review_body,
                "review_date": review_date,
                "review_rating": review_rating,
                "review_likes": review_likes,
                "review_tag": review_tag,
            }
            reviews.append(review)
    except StaleElementReferenceException:
        return reviews
    return reviews


def get_attraction_reviews(driver: webdriver.Chrome) -> list[dict]:
    """Extracts all attraction reviews.

    Args:
        driver (webdriver.Chrome): browser instance.

    Returns:
        list with reviews.

    """
    try:
        next_button = WebDriverWait(driver, 2).until(
            expected_conditions.element_to_be_clickable(
                (By.CSS_SELECTOR, "div.xkSty > div > a")
            )
        )
    except TimeoutException:
        next_button = None
    review_page_count = 1
    reviews = get_reviews_from_this_page(driver)
    print(f"Страница отзывов {review_page_count}, обзоров {len(reviews)}")
    while next_button:
        next_button.click()
        time.sleep(3)
        current_reviews = get_reviews_from_this_page(driver)
        reviews.extend(current_reviews)
        review_page_count += 1
        print(f"Страница отзывов {review_page_count}, обзоров {len(reviews)}")
        try:
            next_button = WebDriverWait(driver, 2).until(
                expected_conditions.element_to_be_clickable(
                    (By.CSS_SELECTOR, "div.xkSty > div > a")
                )
            )
        except TimeoutException:
            next_button = None
    return reviews


def get_main_attraction_info(driver: webdriver.Chrome) -> tuple[str, list, int, float]:
    """Extracts name, tags, address, rating from attraction page.

    Args:
        driver (webdriver.Chrome): browser instance.

    Returns:
        The tuple with main attraction info: name (str), tags (list[str]),
            address (str), rating (float).

    """
    try:
        show_more_button = driver.find_element(By.XPATH, show_more_xp)
        show_more_button.click()
    except NoSuchElementException:
        pass

    place_name = (
        WebDriverWait(driver, 50)
        .until(lambda d: d.find_element(By.CLASS_NAME, name_class))
        .text
    )
    try:
        place_tags = WebDriverWait(driver, 3).until(
            lambda d: d.find_element(By.CLASS_NAME, tag_class).text.split(" • ")
        )
    except TimeoutException:
        place_tags = []
    try:
        address_block = WebDriverWait(driver, 3).until(
            lambda d: d.find_element(By.CLASS_NAME, address_block_class)
        )
        try:
            place_address = address_block.find_element(
                By.TAG_NAME, address_inner_tag_variant_1
            ).text
        except NoSuchElementException:
            place_address = address_block.find_element(
                By.CLASS_NAME, address_inner_class_variant_2
            ).text
    except TimeoutException:
        place_address = None
    try:
        rating_block = WebDriverWait(driver, 0.5).until(
            lambda d: d.find_element(By.CLASS_NAME, rating_block_class)
        )
        place_rating = float(
            rating_block.find_element(By.CLASS_NAME, rating_inner_class).text
        )
    except NoSuchElementException:
        place_rating = None
    except TimeoutException:
        place_rating = None

    return place_name, place_tags, place_address, place_rating


def write_place_to_json(file_path: str, place: dict) -> None:
    """Writes attraction info and reviews to json.

    Args:
        file_path (str): the json file path.
        place (dict): the dictionary with attraction info and reviews.

    """
    with open(file_path, "w", encoding="utf-8") as file:
        json.dump(place, file, indent=4, ensure_ascii=False)


def parse_attraction(attraction_url: str, save_folder: str) -> None:
    """Gets main info and reviews about this attraction. Saves it in file.

    Args:
        attraction_url (str): link to attraction reviews page.
        save_folder (str): folder with output data.

    """
    options = webdriver.ChromeOptions()
    options.page_load_strategy = "normal"  # type: ignore
    options.add_argument("--headless")
    options.add_argument("--incognito")
    options.add_argument("--window-size=1920,1200")
    dc = DesiredCapabilities.CHROME
    dc["loggingPrefs"] = {
        "browser": "ERROR",
        "client": "ERROR",
        "driver": "ERROR",
        "performance": "ERROR",
        "server": "ERROR",
    }
    driver = webdriver.Chrome(  # pylint: disable=unexpected-keyword-arg
        options=options, desired_capabilities=dc
    )

    driver.get(attraction_url)
    place_name, place_tags, place_address, place_rating = get_main_attraction_info(
        driver
    )
    reviews = get_attraction_reviews(driver)

    driver.quit()

    print("ОБЗОРОВ: ", len(reviews), attraction_url)
    place = {
        "place_name": place_name,
        "place_tags": place_tags,
        "place_address": place_address,
        "place_rating": place_rating,
        "reviews_qty": len(reviews),
        "reviews": reviews,
        "place_url": attraction_url,
    }

    attraction_name = attraction_url.split("-")[-2]
    save_path = f"{save_folder}\\{attraction_name}.json"
    write_place_to_json(save_path, place)


def main(args: argparse.Namespace) -> None:
    """Grabs main info and reviews about attractions from Trip Advisor.

    Args:
        args (argparse.Namespace): СLI arguments.

    """
    with open(args.input, "r") as file:
        attraction_links_per_city: dict[str, list[str]] = json.load(file)

    for city_name, attraction_urls in attraction_links_per_city.items():
        save_folder = f"{args.output_folder}\\{city_name}"
        os.makedirs(save_folder, exist_ok=True)

        Parallel(n_jobs=args.workers, prefer="threads")(
            delayed(parse_attraction)(attraction_url=url, save_folder=save_folder)
            for url in attraction_urls
        )


def parse_args() -> argparse.Namespace:
    """CLI arguments parser.

    Returns:
        argparse.Namespace.
    """
    parser = argparse.ArgumentParser(
        description="Grabs main info and reviews about attractions from Trip Advisor"
    )
    parser.add_argument(
        "--input",
        type=str,
        default=f"{ROOT}\\data\\external\\ta\\attraction_links_per_city.json",
        help="The json file with links to attraction pages on Trip Advisor",
    )
    parser.add_argument(
        "--workers",
        type=int,
        default=4,
        help="Number of parallel jobs with headless browsers",
    )
    parser.add_argument(
        "--output_folder",
        type=str,
        default=f"{ROOT}\\data\\external\\ta",
        help="The output folder where all attractions will be saved",
    )
    return parser.parse_args()


if __name__ == "__main__":
    main(parse_args())
