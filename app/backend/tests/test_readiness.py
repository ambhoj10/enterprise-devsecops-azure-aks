import importlib
from unittest.mock import MagicMock, patch

from fastapi.testclient import TestClient


def test_readiness_success(monkeypatch):
    monkeypatch.setenv("POSTGRES_PASSWORD", "test-only-placeholder")

    app_module = importlib.import_module("app.main")

    mock_connection = MagicMock()
    mock_context = MagicMock()
    mock_context.__enter__.return_value = mock_connection

    with (
        patch.object(app_module.engine, "connect", return_value=mock_context),
        TestClient(app_module.app) as client,
    ):
        response = client.get("/ready")

    assert response.status_code == 200
    assert response.json() == {
        "status": "ready",
        "database": "connected",
    }

    mock_connection.execute.assert_called_once()
from sqlalchemy.exc import OperationalError


def test_readiness_database_unavailable(monkeypatch):
    monkeypatch.setenv("POSTGRES_PASSWORD", "test-only-placeholder")

    app_module = importlib.import_module("app.main")

    database_error = OperationalError(
        "SELECT 1",
        {},
        Exception("Database connection failed"),
    )

    with (
        patch.object(
            app_module.engine,
            "connect",
            side_effect=database_error,
        ),
        TestClient(app_module.app) as client,
    ):
        response = client.get("/ready")

    assert response.status_code == 503
    assert response.json() == {"detail": "Database unavailable"}
