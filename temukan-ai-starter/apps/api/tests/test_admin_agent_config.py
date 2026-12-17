from fastapi.testclient import TestClient
from sqlalchemy import text

from app.core.agent_secrets import decrypt_agent_key, load_enabled_agent_credentials
from app.core.database import engine
from app.main import app


def test_admin_login_and_agent_key_encryption(admin_password: str):
    api_key = "sk-test-key-not-a-real-provider-secret-123456"
    with TestClient(app) as client:
        assert client.get("/api/v1/admin/agents").status_code == 401
        assert client.post("/api/v1/admin/login", json={"password": "incorrect"}).status_code == 401
        assert client.post("/api/v1/admin/login", json={"password": admin_password}).status_code == 200

        profiles = client.get("/api/v1/admin/agents").json()
        assert len(profiles) == 3
        assert sum(profile["configured"] for profile in profiles) == 0

        saved = client.post(
            "/api/v1/admin/agents",
            json={
                "agent_slug": "problem_classifier",
                "provider": "openai",
                "model": "test-model",
                "api_key": api_key,
            },
        )
        assert saved.status_code == 200
        assert saved.json()["key_hint"] == api_key[-4:]

        profiles = client.get("/api/v1/admin/agents").json()
        profile = next(item for item in profiles if item["agent_slug"] == "problem_classifier")
        assert profile["configured"] is True
        assert profile["key_hint"] == api_key[-4:]
        assert "api_key" not in profile

        with engine.begin() as connection:
            ciphertext = connection.execute(
                text("SELECT api_key_ciphertext FROM ai_agent_configs WHERE agent_slug='problem_classifier'")
            ).scalar_one()
        assert ciphertext != api_key
        assert decrypt_agent_key(ciphertext) == api_key
        with engine.begin() as connection:
            assert connection.execute(
                text("SELECT is_enabled FROM ai_agent_configs WHERE agent_slug='problem_classifier'")
            ).scalar_one() in (False, 0)
        from sqlalchemy.orm import Session

        with Session(engine) as session:
            assert load_enabled_agent_credentials(session, "problem_classifier") is None

        enabled = client.patch("/api/v1/admin/agents/problem_classifier/runtime", json={"enabled": True})
        assert enabled.status_code == 200
        with Session(engine) as session:
            assert load_enabled_agent_credentials(session, "problem_classifier")["api_key"] == api_key
        disabled = client.patch("/api/v1/admin/agents/problem_classifier/runtime", json={"enabled": False})
        assert disabled.status_code == 200
        with Session(engine) as session:
            assert load_enabled_agent_credentials(session, "problem_classifier") is None

        removed = client.delete("/api/v1/admin/agents/problem_classifier")
        assert removed.status_code == 200
        assert next(
            item for item in client.get("/api/v1/admin/agents").json()
            if item["agent_slug"] == "problem_classifier"
        )["configured"] is False
        assert client.post("/api/v1/admin/logout").status_code == 200


def test_validation_errors_never_echo_request_secrets():
    api_key = "sk-test-key-that-must-not-be-echoed"
    with TestClient(app) as client:
        client.post("/api/v1/admin/login", json={"password": "test-admin-password-not-for-production"})
        response = client.post(
            "/api/v1/admin/agents",
            json={
                "agent_slug": "not-a-real-agent",
                "provider": "openai",
                "model": "test-model",
                "api_key": api_key,
            },
        )
    assert response.status_code == 422
    assert api_key not in response.text
