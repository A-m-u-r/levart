from http import HTTPStatus

from starlette.testclient import TestClient

GET_CITY_PATH = "/cities/{city_id}"


def test_get_all_cities(
    client: TestClient,
) -> None:
    with client:
        response = client.get("/cities")
    assert response.status_code == HTTPStatus.OK
    response_json = response.json()
    assert response_json[0]["id"] == 1
    assert response_json[0]["name"] == "Тюмень"
    assert response_json[1]["id"] == 2
    assert response_json[1]["name"] == "Санкт-Петербург"
    assert len(response_json[0]) == 4 and len(response_json[1]) == 4


def test_get_correct_city(
    client: TestClient,
) -> None:
    city_id = 1
    path = GET_CITY_PATH.format(city_id=city_id)
    with client:
        response = client.get(path)
    assert response.status_code == HTTPStatus.OK
    response_json = response.json()
    assert response_json["id"] == 1
    assert response_json["name"] == "Тюмень"
    assert len(response_json) == 4


def test_get_unknown_city(
    client: TestClient,
) -> None:
    city_id = 0
    path = GET_CITY_PATH.format(city_id=city_id)
    with client:
        response = client.get(path)
    assert response.status_code == HTTPStatus.NOT_FOUND
    # assert response.json()["errors"][0]["error_key"] == "city_not_found"
    # assert response.json()["errors"][0]["error_message"] == "Unknown City"


# TODO: add tests to all existing endpoints
