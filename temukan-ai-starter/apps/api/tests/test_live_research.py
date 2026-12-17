import pytest

from app.core import agent_runtime
from app.core.agent_runtime import AgentProviderError


def test_openai_live_search_requires_native_tool_and_returns_citations(monkeypatch):
    captured = {}

    def fake_post(url, *, headers, payload):
        captured["url"] = url
        captured["payload"] = payload
        return {
            "output": [
                {"type": "web_search_call", "action": {"type": "search", "queries": ["pelatihan kerja terbaru"], "sources": [{"url": "https://kemnaker.go.id/pelatihan", "title": "Kemnaker"}]}},
                {"type": "message", "content": [{"type": "output_text", "text": "Temuan terbaru." , "annotations": [{"type": "url_citation", "url": "https://kemnaker.go.id/pelatihan", "title": "Kemnaker"}]}]},
            ]
        }

    monkeypatch.setattr(agent_runtime, "_post", fake_post)
    result = agent_runtime.live_research({"provider": "openai", "model": "search-model", "api_key": "test-key"}, query="pelatihan kerja terbaru")
    assert captured["url"] == "https://api.openai.com/v1/responses"
    assert captured["payload"]["tool_choice"] == "required"
    assert captured["payload"]["tools"] == [{"type": "web_search"}]
    assert result["summary"] == "Temuan terbaru."
    assert result["sources"] == [{"url": "https://kemnaker.go.id/pelatihan", "title": "Kemnaker"}]
    assert result["queries"] == ["pelatihan kerja terbaru"]


def test_anthropic_live_search_extracts_tool_results_and_citations(monkeypatch):
    monkeypatch.setattr(agent_runtime, "_post", lambda *_args, **_kwargs: {
        "content": [
            {"type": "web_search_tool_result", "content": [{"url": "https://kemnaker.go.id/pelatihan", "title": "Pelatihan Kemnaker"}]},
            {"type": "text", "text": "Kemnaker memuat info pelatihan terbaru.", "citations": [{"type": "web_search_result_location", "url": "https://kemnaker.go.id/pelatihan", "title": "Pelatihan Kemnaker"}]},
        ],
    })
    result = agent_runtime.live_research({"provider": "anthropic", "model": "search-model", "api_key": "test-key"}, query="pelatihan kerja terbaru")
    assert result["summary"] == "Kemnaker memuat info pelatihan terbaru."
    assert result["sources"][0]["url"] == "https://kemnaker.go.id/pelatihan"


def test_google_live_search_extracts_grounding_metadata(monkeypatch):
    monkeypatch.setattr(agent_runtime, "_post", lambda *_args, **_kwargs: {
        "candidates": [{
            "content": {"parts": [{"text": "Informasi terbaru ditemukan."}]},
            "groundingMetadata": {
                "webSearchQueries": ["program beasiswa terbaru"],
                "groundingChunks": [{"web": {"uri": "https://kemdikti.go.id/beasiswa", "title": "Beasiswa resmi"}}],
            },
        }],
    })
    result = agent_runtime.live_research({"provider": "google", "model": "gemini-search", "api_key": "test-key"}, query="program beasiswa terbaru")
    assert result["summary"] == "Informasi terbaru ditemukan."
    assert result["sources"][0]["url"] == "https://kemdikti.go.id/beasiswa"
    assert result["queries"] == ["program beasiswa terbaru"]


def test_live_search_without_citations_fails_closed(monkeypatch):
    monkeypatch.setattr(agent_runtime, "_post", lambda *_args, **_kwargs: {"output": [{"type": "message", "content": [{"type": "output_text", "text": "Jawaban tanpa sitasi."}]}]})
    with pytest.raises(AgentProviderError, match="belum menghasilkan temuan dengan sitasi"):
        agent_runtime.live_research({"provider": "openai", "model": "search-model", "api_key": "test-key"}, query="informasi terbaru")


def test_unsupported_provider_does_not_fall_back_to_catalog():
    with pytest.raises(AgentProviderError, match="memerlukan agen riset OpenAI, Anthropic, atau Google"):
        agent_runtime.live_research({"provider": "openrouter", "model": "model", "api_key": "test-key"}, query="informasi terbaru")
