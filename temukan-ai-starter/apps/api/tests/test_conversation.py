from fastapi.testclient import TestClient
from sqlalchemy import text

from app.core.database import engine
from app.main import app


def test_conversation_requires_explicit_external_ai_consent_and_never_saves_draft():
    with TestClient(app) as client:
        response = client.post("/api/v1/conversation/turn", json={
            "messages": [{"role": "user", "content": "Saya ingin mencari bantuan pelatihan kerja."}],
            "external_ai_consent": False,
        })
        assert response.status_code == 422
        with engine.connect() as connection:
            count_before = connection.execute(text("SELECT COUNT(*) FROM user_problems")).scalar_one()
        response = client.post("/api/v1/conversation/turn", json={
            "messages": [{"role": "user", "content": "Saya ingin mencari bantuan pelatihan kerja."}],
            "age_band": "25_34",
            "location_city": "Kota Banjar",
            "category_slug": "pekerjaan",
            "external_ai_consent": True,
        })
        assert response.status_code == 503
        old_draft = client.post("/api/v1/problems", json={
            "problem_text": "Saya ingin mencari bantuan pelatihan kerja.",
            "privacy_acknowledged": True,
        })
        assert old_draft.status_code == 410
        with engine.connect() as connection:
            count_after = connection.execute(text("SELECT COUNT(*) FROM user_problems")).scalar_one()
    assert count_after == count_before


def test_conversation_runs_three_roles_without_persisting(monkeypatch):
    from app.api.v1 import routes

    def fake_credentials(_db, slug):
        return {"provider": "mock", "model": "mock", "api_key": "not-used", "agent_slug": slug}

    def fake_call(credentials, *, system_prompt, user_payload):
        slug = credentials["agent_slug"]
        if slug == "problem_classifier":
            return '{"category_slug":"pekerjaan","summary":"Pengguna mencari pelatihan kerja.","confidence":0.8,"questions":["Pelatihan bidang apa yang diinginkan?"],"search_terms":["pelatihan kerja"]}'
        return '{"reply":"Kita bisa mulai dengan mencocokkan pelatihan dengan tujuanmu. Bidang kerja apa yang paling diminati?","follow_up_questions":["Bidang kerja apa yang paling diminati?"],"ready_for_next_step":false}'

    def fake_live_research(_credentials, *, query):
        assert "pelatihan kerja" in query.lower()
        return {"summary": "Program pelatihan ditemukan melalui pencarian web live.", "sources": [{"title": "Portal resmi pelatihan", "url": "https://example.go.id/program"}], "queries": [query]}

    monkeypatch.setattr(routes, "load_enabled_agent_credentials", fake_credentials)
    monkeypatch.setattr(routes, "call_agent", fake_call)
    monkeypatch.setattr(routes, "live_research", fake_live_research)
    with TestClient(app) as client:
        with engine.connect() as connection:
            count_before = connection.execute(text("SELECT COUNT(*) FROM user_problems")).scalar_one()
        response = client.post("/api/v1/conversation/turn", json={
            "messages": [{"role": "user", "content": "Saya ingin mencari pelatihan kerja."}],
            "age_band": "25_34",
            "location_city": "Banjar",
            "category_slug": "pekerjaan",
            "external_ai_consent": True,
        })
        with engine.connect() as connection:
            count_after = connection.execute(text("SELECT COUNT(*) FROM user_problems")).scalar_one()
    assert response.status_code == 200, response.text
    result = response.json()
    assert result["persisted"] is False
    assert result["category_slug"] == "pekerjaan"
    assert len(result["agents"]) == 3
    assert result["sources"]
    assert all(source["verification_status"] == "not_verified_by_temukan" for source in result["sources"])
    assert result["sources"][0]["source_kind"] == "live_web"
    assert result["checked_at"] and result["search_queries"]
    assert result["follow_up_questions"]
    assert count_after == count_before


def test_sensitive_data_is_rejected_before_live_search_or_agents(monkeypatch):
    from app.api.v1 import routes

    def fail_if_called(*_args, **_kwargs):
        raise AssertionError("provider must not be called")

    monkeypatch.setattr(routes, "load_enabled_agent_credentials", fail_if_called)
    with TestClient(app) as client:
        pii = client.post("/api/v1/conversation/turn", json={
            "messages": [{"role": "user", "content": "NIK saya 1234567890123456 dan ingin bantuan."}],
            "external_ai_consent": True,
        })
    assert pii.status_code == 422
