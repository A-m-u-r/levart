import unittest

from migrate_route_positions import migrate_route_positions


class RoutePositionMigrationTests(unittest.TestCase):
    def test_migration_adds_and_backfills_positions_without_deleting_routes(self):
        connection = FakeConnection()

        migrate_route_positions(connection)
        migrate_route_positions(connection)

        sql = "\n".join(connection.statements).lower()
        self.assertIn("add column if not exists position integer", sql)
        self.assertIn("row_number() over", sql)
        self.assertIn("order by position nulls last, place_id", sql)
        self.assertIn("alter column position set not null", sql)
        self.assertIn("create unique index if not exists", sql)
        self.assertNotIn("delete from", sql)
        self.assertNotIn("drop table", sql)


class FakeConnection:
    def __init__(self):
        self.statements = []

    def execute(self, statement):
        self.statements.append(str(statement))
