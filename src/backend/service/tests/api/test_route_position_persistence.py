import unittest
from types import SimpleNamespace

from service import models
from service.crud.crud_route import create_user_route, update_user_route
from service.db import Base


TABLE = Base.metadata.tables["dbo.route_one_day_places"]


class RoutePositionPersistenceTests(unittest.TestCase):
    def test_place_relationship_reads_in_saved_position_order(self):
        self.assertIn("position", TABLE.c)
        relationship = models.OneDayRoute.__mapper__.relationships.places
        self.assertTrue(relationship.viewonly)
        self.assertEqual(str(relationship.order_by[0]), "route_one_day_places.position")

    def test_create_route_writes_positions_in_input_order(self):
        db = FakeSession()
        create_user_route(db, {1: [50, 20, 40]}, user_id=8, city_id=6)

        self.assertEqual(
            db.insert_values,
            [{"one_day_route_id": 100, "place_id": 50, "position": 0},
             {"one_day_route_id": 100, "place_id": 20, "position": 1},
             {"one_day_route_id": 100, "place_id": 40, "position": 2}],
        )

    def test_replacing_a_place_leaves_its_saved_position_unchanged(self):
        route = SimpleNamespace(
            id=3,
            user_id=8,
            one_day_routes=[SimpleNamespace(id=100)],
        )
        result = SimpleNamespace(
            places_to_replace={1: [20]},
            new_places={1: [25]},
            route=route,
        )
        db = FakeSession(route)

        update_user_route(db, result)

        self.assertIn("place_id", db.updated_values)
        self.assertNotIn("position", db.updated_values)


class FakeSession:
    def __init__(self, route=None):
        self.route = route
        self.insert_values = []
        self.updated_values = None
        self.next_route_id = 1

    def add(self, route):
        self.added_route = route
        self.route = route

    def flush(self):
        self.added_route.id = self.next_route_id
        for day in self.added_route.one_day_routes:
            day.id = 100

    def execute(self, statement, values):
        self.insert_values.extend(values)

    def commit(self):
        pass

    def refresh(self, route):
        pass

    def expire_all(self):
        pass

    def query(self, model):
        return FakeQuery(self, model)


class FakeQuery:
    def __init__(self, db, model):
        self.db = db
        self.model = model

    def filter(self, *args):
        return self

    def update(self, values, synchronize_session=False):
        self.db.updated_values = values
        return 1

    def first(self):
        return self.db.route
