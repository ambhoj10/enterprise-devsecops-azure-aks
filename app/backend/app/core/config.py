import os

from sqlalchemy.engine import URL


def get_database_url() -> URL:
    """Build the PostgreSQL connection URL from environment variables."""
    password = os.environ["POSTGRES_PASSWORD"]

    return URL.create(
        drivername="postgresql+psycopg",
        username=os.getenv("POSTGRES_USER", "releaseguard"),
        password=password,
        host=os.getenv("POSTGRES_HOST", "127.0.0.1"),
        port=int(os.getenv("POSTGRES_PORT", "15432")),
        database=os.getenv("POSTGRES_DB", "releaseguard"),
    )
