"""Add durable ordering to route place links without replacing user routes."""

from sqlalchemy import text

from service.db.session import engine


def migrate_route_positions(connection) -> None:
    """Idempotently add, backfill, and constrain route place positions."""
    connection.execute(text("LOCK TABLE dbo.route_one_day_places IN ACCESS EXCLUSIVE MODE"))
    connection.execute(text("""
        ALTER TABLE dbo.route_one_day_places
        ADD COLUMN IF NOT EXISTS position INTEGER
    """))
    connection.execute(text("""
        WITH ordered_links AS (
            SELECT one_day_route_id, place_id,
                   ROW_NUMBER() OVER (
                       PARTITION BY one_day_route_id
                       ORDER BY position NULLS LAST, place_id
                   ) - 1 AS new_position
            FROM dbo.route_one_day_places
        )
        UPDATE dbo.route_one_day_places AS links
        SET position = ordered_links.new_position
        FROM ordered_links
        WHERE links.one_day_route_id = ordered_links.one_day_route_id
          AND links.place_id = ordered_links.place_id
    """))
    connection.execute(text("""
        ALTER TABLE dbo.route_one_day_places
        ALTER COLUMN position SET NOT NULL
    """))
    connection.execute(text("""
        CREATE UNIQUE INDEX IF NOT EXISTS
            ix_route_one_day_places_route_position
        ON dbo.route_one_day_places(one_day_route_id, position)
    """))


def main() -> None:
    with engine.begin() as connection:
        migrate_route_positions(connection)
    print("Route place ordering migration complete; existing routes preserved.")


if __name__ == "__main__":
    main()
