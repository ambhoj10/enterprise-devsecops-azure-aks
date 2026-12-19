import importlib

from fastapi.testclient import TestClient


def test_health_endpoint(monkeypatch):
    monkeypatch.setenv("POSTGRES_PASSWORD", "test-only-placeholder")

    app_module = importlib.import_module("app.main")

    with TestClient(app_module.app) as client:
        response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "healthy"}
