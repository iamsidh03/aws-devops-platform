import os

# Must be set BEFORE importing the app: settings and the engine are created at import time
os.environ["DATABASE_URL_OVERRIDE"] = "sqlite:///./test.db"
os.environ.setdefault("DB_PASSWORD", "test-only")

import pytest  # noqa: E402
from fastapi.testclient import TestClient  # noqa: E402

from app.db import Base, get_engine  # noqa: E402
from app.main import app  # noqa: E402


@pytest.fixture()
def client():
    """A test client with fresh, empty tables for every test."""
    Base.metadata.drop_all(get_engine())
    Base.metadata.create_all(get_engine())
    with TestClient(app) as test_client:
        yield test_client
