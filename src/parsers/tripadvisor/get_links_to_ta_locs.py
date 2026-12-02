import argparse
import json
import os
import time
from pathlib import Path

from joblib import Parallel, delayed
from selenium import webdriver
from selenium.common.exceptions import NoSuchElementException
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.wait import WebDriverWait

FILE = Path(__file__).resolve()
ROOT_ABS = FILE.parents[0]
ROOT = Path(os.path.relpath(ROOT_ABS, Path.cwd()))


def get_right_arrow_url(driver: webdriver.Chrome) -> str | None:
    """Finds the URL of the arrow to go to the next page.

    Args:
        driver (webdriver.Chrome): The browser instance.

    Returns:
        The link to the next page button or None if the button does not exist.

    """
    right_arrow = WebDriverWait(driver, timeout=30).until(
        lambda d: d.find_element(By.CLASS_NAME, "xkSty")
    )
    try:
        right_arrow_url = right_arrow.find_element(By.TAG_NAME, "a").get_property(
            "href"
        )
        return right_arrow_url
    except NoSuchElementException:
        print("This is the last page")
        return None


def get_links_on_page(driver: webdriver.Chrome) -> list[str]:
    """Extracts all attraction URLs on current page.

    Note:
        Page example:
            https://www.tripadvisor.ru/Attractions-g662362-Activities-a_allAttractions.true-Tyumen_Tyumen_Oblast_Urals_District.html

    Args:
        driver (webdriver.Chrome): The browser instance.

    Returns:
        The list of URLs.

    """
    sections = WebDriverWait(driver, timeout=30).until(
        lambda d: d.find_elements(By.CLASS_NAME, "hZuqH")
    )
    time.sleep(0.2)
    links = []
    for section in sections:
        attraction_link = section.find_element(By.TAG_NAME, "a").get_attribute("href")
        links.append(attraction_link)
    return links


def get_attraction_links(city_url: str) -> list[str]:
    """Extracts all attraction URLs in this city.

    Args:
        city_url: The URL to page of all attractions of the city.

    Returns:
        The list with URLs to city attractions.

    """
    options = Options()
    options.page_load_strategy = "normal"  # type: ignore
    options.add_argument("--headless")
    options.add_argument("--window-size=1920,1200")
    driver = webdriver.Chrome(options=options)

    driver.get(city_url)
    right_arrow_url = get_right_arrow_url(driver)

    links = []
    while right_arrow_url:
        current_links = get_links_on_page(driver)
        links.extend(current_links)

        right_arrow_url = get_right_arrow_url(driver)
        if right_arrow_url:
            driver.get(right_arrow_url)
            print(f"Saved {len(links)}")
    driver.quit()
    return links


def main(args: argparse.Namespace) -> None:
    """Saves links to attraction reviews for each city from Trip Advisor.

    Args:
        args (argparse.Namespace): The СLI arguments.

    """
    with open(args.input_cities, "r") as file:
        cities_urls: list[str] = json.load(file)

    attraction_links_per_city = Parallel(n_jobs=args.workers, prefer="threads")(
        delayed(get_attraction_links)(city_url) for city_url in cities_urls
    )
    cities = [
        city_url.split("-a_allAttractions.true-")[1].split("_")[0]
        for city_url in cities_urls
    ]

    result = {cities[i]: attraction_links_per_city[i] for i in range(len(cities))}

    if "\\" in args.output:
        folder_path = "\\".join(args.output.split("\\")[:-1])
        os.makedirs(folder_path, exist_ok=True)

    with open(args.output, "w") as file:
        json.dump(result, file, indent=4, ensure_ascii=False)


def parse_args() -> argparse.Namespace:
    """CLI arguments parser.

    Returns:
        The instance of argparse.Namespace.

    """
    parser = argparse.ArgumentParser(
        description="Saves links to attraction reviews for each city from Trip Advisor"
    )
    parser.add_argument(
        "--input_cities",
        type=str,
        default=f"{ROOT}\\data\\external\\ta\\ta_cities.json",
        help="File (json) containing links to city pages on Trip Advisor",
    )
    parser.add_argument(
        "--workers",
        type=int,
        default=4,
        help="Number of parallel jobs with headless browsers",
    )
    parser.add_argument(
        "--output",
        type=str,
        default=f"{ROOT}\\data\\external\\ta\\attraction_links_per_city.json",
        help="The output file (json)",
    )
    return parser.parse_args()


if __name__ == "__main__":
    main(parse_args())
