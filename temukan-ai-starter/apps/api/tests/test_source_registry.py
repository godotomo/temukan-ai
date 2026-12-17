import json
from pathlib import Path

from fastapi.testclient import TestClient

from app.main import app

REGISTRY_PATH = Path(__file__).resolve().parents[1] / "app" / "data" / "official_sources.json"
CATEGORIES = {
    "usaha", "pendidikan", "pekerjaan", "hukum", "bisnis", "pertanian", "rumah", "pengelolaan-keuangan"
}


def test_seed_registry_is_broad_but_not_preapproved():
    registry = json.loads(REGISTRY_PATH.read_text(encoding="utf-8"))
    sources = registry["sources"]
    assert len(sources) == registry["catalog_count"] == 182
    assert len({source["base_url"].rstrip("/") for source in sources}) == len(sources)
    assert set().union(*(set(source["categories"]) for source in sources)) == CATEGORIES
    assert all(source["verification_status"] == "pending" for source in sources)
    assert all(source["access_permission_status"] == "pending" for source in sources)
    assert all(source["access_method"] == "manual" for source in sources)
    assert all(source["requires_human_review"] for source in sources)


def test_demo_source_api_exposes_candidate_and_permission_status():
    with TestClient(app) as client:
        response = client.get("/api/v1/sources?limit=250")
    assert response.status_code == 200
    sources = response.json()
    assert len(sources) == 182
    assert {source["verification_status"] for source in sources} == {"pending"}
    assert {source["access_permission_status"] for source in sources} == {"pending"}
    assert all(source["requires_human_review"] for source in sources)
    assert all(source["access_method"] == "manual" for source in sources)
    assert all(source["suggested_access_method"] for source in sources)
    assert any("BPJPH" in (source["source_code"] or "") for source in sources)
    assert any("TNI_REKRUTMEN" in (source["source_code"] or "") for source in sources)
    assert any("CIANJUR" in (source["source_code"] or "") for source in sources)
    assert any("JABAR_GALURA" in (source["source_code"] or "") for source in sources)
    assert any(source["source_level"] == "province" for source in sources)
    assert any(source["source_level"] == "regency_city" for source in sources)
