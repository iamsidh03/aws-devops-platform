from collections.abc import Generator
from functools import lru_cache

from sqlalchemy import Engine, create_engine, text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import DeclarativeBase, Session

from app.config import get_settings


@lru_cache
def get_engine() -> Engine:
    """Create the database engine (and its connection pool) once."""
    url = get_settings().database_url

    if url.startswith("sqlite"):
        # Used only by tests
        return create_engine(url, connect_args={"check_same_thread": False})

    return create_engine(
        url,
        pool_pre_ping=True,  # test connections before use (survives DB restarts)
        pool_size=5,  # connections kept open
        max_overflow=10,  # extra connections allowed under load
        pool_recycle=1800,  # replace connections older than 30 minutes
    )


class Base(DeclarativeBase):
    """Parent class for all database tables."""


def get_session() -> Generator[Session, None, None]:
    """Give each request its own session and always close it."""
    with Session(get_engine()) as session:
        yield session


def check_database() -> bool:
    """Used by /readyz: can we reach the database right now?"""
    try:
        with get_engine().connect() as conn:
            conn.execute(text("SELECT 1"))
        return True
    except SQLAlchemyError:
        return False
