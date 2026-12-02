import unittest
from types import SimpleNamespace
from unittest.mock import patch

from service.api.route_templates import (
    build_city_templates,
    create_route_from_template,
    list_route_templates,
)


def place(place_id, latitude, longitude):
    return {
        "place_id": place_id,
        "place_name": f"Место {place_id}",
        "latitude": latitude,
        "longitude": longitude,
        "rating": None,
        "description": "Описание из каталога",
        "images": None,
    }


class RouteTemplateBuilderTests(unittest.TestCase):
    def test_builds_two_compact_templates_in_nearby_order(self):
        rows = [
            {"city_id": 7, "city_name": "Город", **place(1, 55.0, 37.0)},
            {"city_id": 7, "city_name": "Город", **place(2, 55.001, 37.0)},
            {"city_id": 7, "city_name": "Город", **place(3, 55.002, 37.0)},
            {"city_id": 7, "city_name": "Город", **place(4, 55.003, 37.0)},
            {"city_id": 7, "city_name": "Город", **place(5, 55.004, 37.0)},
        ]

        result = build_city_templates(rows)

        self.assertEqual(len(result), 1)
        self.assertEqual(result[0]["city_id"], 7)
        self.assertEqual([len(item["places"]) for item in result[0]["templates"]], [3, 5])
        self.assertEqual([p["place_id"] for p in result[0]["templates"][0]["places"]], [3, 2, 1])
        self.assertEqual(
            [p["place_id"] for p in result[0]["templates"][1]["places"]],
            [3, 2, 1, 4, 5],
        )
        self.assertIn("прям", result[0]["templates"][0]["ordering_note"].lower())
        self.assertIsNone(result[0]["templates"][0]["places"][0]["rating"])

    def test_builds_one_template_for_city_with_fewer_than_five_places(self):
        rows = [
            {"city_id": 8, "city_name": "Малый город", **place(21, 56.0, 44.0)},
            {"city_id": 8, "city_name": "Малый город", **place(22, 56.001, 44.0)},
        ]

        result = build_city_templates(rows)

        self.assertEqual(len(result), 1)
        self.assertEqual(len(result[0]["templates"]), 1)
        self.assertEqual(set(p["place_id"] for p in result[0]["templates"][0]["places"]), {21, 22})


class RouteTemplateEndpointTests(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        self.rows = [
            {"city_id": 7, "city_name": "Город", **place(i, 55.0 + i / 1000, 37.0)}
            for i in range(1, 6)
        ]

    async def test_list_reads_catalog_and_returns_city_templates(self):
        db = FakeDb(self.rows)

        result = await list_route_templates(db)

        self.assertEqual(result[0]["city_id"], 7)
        self.assertEqual(len(result[0]["templates"]), 2)
        self.assertEqual(db.calls, 1)

    async def test_create_copies_selected_catalog_places_to_users_route(self):
        db = FakeDb(self.rows)
        saved = object()
        with patch("service.api.route_templates.crud.create_user_route", return_value=saved) as create:
            result = await create_route_from_template(
                city_id=7,
                template_id=2,
                db=db,
                current_user=SimpleNamespace(id=42),
            )

        self.assertIs(result, saved)
        self.assertEqual(create.call_args.args[1], {1: [3, 2, 1, 4, 5]})
        self.assertEqual(create.call_args.args[2:], (42, 7))


class FakeResult:
    def __init__(self, rows):
        self.rows = rows

    def mappings(self):
        return self

    def all(self):
        return self.rows


class FakeDb:
    def __init__(self, rows):
        self.rows = rows
        self.calls = 0

    def execute(self, query, params=None):
        self.calls += 1
        if params:
            rows = [row for row in self.rows if row["city_id"] == params["city_id"]]
        else:
            rows = self.rows
        return FakeResult(rows)
