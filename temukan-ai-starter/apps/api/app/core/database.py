import json
from pathlib import Path
from uuid import uuid4

from sqlalchemy import create_engine, event, text
from sqlalchemy.orm import sessionmaker

from app.core.config import settings

_is_sqlite = settings.database_url.startswith("sqlite")
_engine_options = {"pool_pre_ping": True}
if _is_sqlite:
    _engine_options["connect_args"] = {"check_same_thread": False}
else:
    _engine_options.update({"pool_size": 5, "max_overflow": 10})

engine = create_engine(settings.database_url, **_engine_options)
if _is_sqlite:
    @event.listens_for(engine, "connect")
    def _enable_sqlite_foreign_keys(dbapi_connection, _connection_record):
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()

SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)


def initialize_demo_store() -> None:
    """Create a small, local SQLite store for sandbox/demo runs only."""
    if engine.dialect.name != "sqlite":
        return

    schema = [
        """CREATE TABLE IF NOT EXISTS categories (
            id TEXT PRIMARY KEY, slug TEXT NOT NULL UNIQUE, name TEXT NOT NULL,
            description TEXT, is_active BOOLEAN NOT NULL DEFAULT 1, sort_order INTEGER NOT NULL DEFAULT 0
        )""",
        """CREATE TABLE IF NOT EXISTS organizations (
            id TEXT PRIMARY KEY, name TEXT NOT NULL, organization_type TEXT NOT NULL DEFAULT 'government',
            official_domain TEXT UNIQUE, verification_status TEXT NOT NULL DEFAULT 'pending'
        )""",
        """CREATE TABLE IF NOT EXISTS sources (
            id TEXT PRIMARY KEY, organization_id TEXT REFERENCES organizations(id), name TEXT NOT NULL,
            base_url TEXT NOT NULL UNIQUE, source_type TEXT NOT NULL, trust_level TEXT NOT NULL DEFAULT 'B',
            access_permission_status TEXT NOT NULL DEFAULT 'pending', authority_type TEXT,
            source_level TEXT, access_method TEXT, allowed_domains TEXT NOT NULL DEFAULT '',
            jurisdiction_notes TEXT, freshness_days INTEGER, next_review_at TEXT, contact_url TEXT,
            verification_status TEXT NOT NULL DEFAULT 'pending', update_frequency TEXT NOT NULL DEFAULT 'on_demand',
            content_types TEXT NOT NULL DEFAULT '[]', requires_human_review BOOLEAN NOT NULL DEFAULT 1,
            reviewed_at TEXT, review_note TEXT, source_code TEXT, registry_version TEXT NOT NULL DEFAULT 'TEMUKAN_curated_v1',
            suggested_access_method TEXT NOT NULL DEFAULT 'manual', source_notes TEXT,
            is_active BOOLEAN NOT NULL DEFAULT 1, last_checked_at TEXT
        )""",
        """CREATE TABLE IF NOT EXISTS source_categories (
            source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
            category_id TEXT NOT NULL REFERENCES categories(id), relation_type TEXT NOT NULL DEFAULT 'supports',
            PRIMARY KEY(source_id, category_id, relation_type)
        )""",
        """CREATE TABLE IF NOT EXISTS source_endpoints (
            id TEXT PRIMARY KEY, source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
            label TEXT NOT NULL, endpoint_type TEXT NOT NULL, url TEXT NOT NULL,
            access_method TEXT NOT NULL DEFAULT 'manual', verification_status TEXT NOT NULL DEFAULT 'pending',
            access_permission_status TEXT NOT NULL DEFAULT 'pending', last_checked_at TEXT, notes TEXT,
            UNIQUE(source_id, url)
        )""",
        """CREATE TABLE IF NOT EXISTS source_regions (
            id TEXT PRIMARY KEY, source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
            scope_type TEXT NOT NULL, province_code TEXT, regency_code TEXT, district_code TEXT,
            village_code TEXT, notes TEXT
        )""",
        """CREATE TABLE IF NOT EXISTS source_sync_logs (
            id TEXT PRIMARY KEY, source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
            endpoint_id TEXT REFERENCES source_endpoints(id) ON DELETE SET NULL, status TEXT NOT NULL,
            access_method TEXT NOT NULL, started_at TEXT NOT NULL, finished_at TEXT,
            http_status INTEGER, items_seen INTEGER NOT NULL DEFAULT 0, error_code TEXT, notes TEXT
        )""",
        """CREATE TABLE IF NOT EXISTS source_change_logs (
            id TEXT PRIMARY KEY, source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
            endpoint_id TEXT REFERENCES source_endpoints(id) ON DELETE SET NULL, change_type TEXT NOT NULL,
            observed_at TEXT NOT NULL, previous_hash TEXT, current_hash TEXT, summary TEXT,
            reviewer_id TEXT, reviewed_at TEXT, review_decision TEXT
        )""",
        """CREATE TABLE IF NOT EXISTS opportunities (
            id TEXT PRIMARY KEY, organization_id TEXT NOT NULL REFERENCES organizations(id), slug TEXT NOT NULL UNIQUE,
            title TEXT NOT NULL, summary TEXT NOT NULL, description TEXT, opportunity_type TEXT NOT NULL DEFAULT 'program',
            publication_status TEXT NOT NULL DEFAULT 'draft', verification_status TEXT NOT NULL DEFAULT 'unverified',
            opening_at TEXT, closing_at TEXT, application_url TEXT, last_verified_at TEXT, next_review_at TEXT,
            created_at TEXT NOT NULL, updated_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS opportunity_categories (
            opportunity_id TEXT NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
            category_id TEXT NOT NULL REFERENCES categories(id), PRIMARY KEY(opportunity_id, category_id)
        )""",
        """CREATE TABLE IF NOT EXISTS opportunity_regions (
            id TEXT PRIMARY KEY, opportunity_id TEXT NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
            province_code TEXT, regency_code TEXT, district_code TEXT, village_code TEXT,
            scope_type TEXT NOT NULL, notes TEXT
        )""",
        """CREATE TABLE IF NOT EXISTS source_evidence (
            id TEXT PRIMARY KEY, source_id TEXT NOT NULL REFERENCES sources(id), opportunity_id TEXT,
            source_url TEXT NOT NULL, document_title TEXT, captured_at TEXT NOT NULL, content_hash TEXT NOT NULL,
            storage_key TEXT, excerpt TEXT, evidence_type TEXT NOT NULL DEFAULT 'web_reference',
            review_status TEXT NOT NULL DEFAULT 'pending', published_at TEXT, modified_at TEXT, mime_type TEXT,
            capture_method TEXT, claim_key TEXT, reviewed_by TEXT, reviewed_at TEXT
        )""",
        """CREATE TABLE IF NOT EXISTS source_evidence_snapshots (
            id TEXT PRIMARY KEY, evidence_id TEXT NOT NULL REFERENCES source_evidence(id),
            version_number INTEGER NOT NULL, source_url TEXT NOT NULL, document_title TEXT,
            content_hash TEXT NOT NULL, storage_key TEXT, excerpt TEXT, mime_type TEXT,
            published_at TEXT, modified_at TEXT, capture_method TEXT NOT NULL, claim_key TEXT,
            review_status TEXT NOT NULL, reviewed_by TEXT, reviewed_at TEXT, captured_at TEXT NOT NULL,
            UNIQUE(evidence_id, version_number)
        )""",
        """CREATE TABLE IF NOT EXISTS opportunity_versions (
            id TEXT PRIMARY KEY, opportunity_id TEXT NOT NULL REFERENCES opportunities(id),
            version_number INTEGER NOT NULL, snapshot TEXT NOT NULL, created_at TEXT NOT NULL,
            UNIQUE(opportunity_id, version_number)
        )""",
        """CREATE TABLE IF NOT EXISTS publication_approvals (
            id TEXT PRIMARY KEY, opportunity_id TEXT NOT NULL REFERENCES opportunities(id),
            opportunity_version_id TEXT NOT NULL REFERENCES opportunity_versions(id),
            approval_role TEXT NOT NULL, actor_user_id TEXT NOT NULL, decision TEXT NOT NULL,
            evidence_set_hash TEXT NOT NULL, created_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS publication_approval_evidence (
            publication_approval_id TEXT NOT NULL REFERENCES publication_approvals(id),
            evidence_snapshot_id TEXT NOT NULL REFERENCES source_evidence_snapshots(id),
            PRIMARY KEY(publication_approval_id, evidence_snapshot_id)
        )""",
        """CREATE TABLE IF NOT EXISTS ai_agent_configs (
            id TEXT PRIMARY KEY, agent_slug TEXT NOT NULL UNIQUE,
            provider TEXT NOT NULL, model TEXT NOT NULL, base_url TEXT,
            api_key_ciphertext TEXT NOT NULL, key_hint TEXT NOT NULL,
            is_enabled BOOLEAN NOT NULL DEFAULT 0, created_at TEXT NOT NULL, updated_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS ai_agent_config_events (
            id TEXT PRIMARY KEY, agent_slug TEXT NOT NULL, actor_label TEXT NOT NULL DEFAULT 'admin',
            action TEXT NOT NULL, provider TEXT, model TEXT, key_hint TEXT, created_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS user_problems (
            id TEXT PRIMARY KEY, user_id TEXT, problem_text TEXT NOT NULL, normalized_summary TEXT,
            goal_text TEXT, location_code TEXT, status TEXT NOT NULL DEFAULT 'draft',
            created_at TEXT NOT NULL, updated_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS problem_categories (
            problem_id TEXT NOT NULL REFERENCES user_problems(id) ON DELETE CASCADE,
            category_id TEXT NOT NULL REFERENCES categories(id), confidence NUMERIC,
            PRIMARY KEY(problem_id, category_id)
        )""",
    ]
    with engine.begin() as connection:
        connection.exec_driver_sql("PRAGMA foreign_keys = ON")
        for statement in schema:
            connection.exec_driver_sql(statement)
        # Additive compatibility for existing local SQLite demo databases.
        existing_source_columns = {
            row[1] for row in connection.exec_driver_sql("PRAGMA table_info(sources)").fetchall()
        }
        sqlite_source_columns = {
            "verification_status": "TEXT NOT NULL DEFAULT 'pending'",
            "update_frequency": "TEXT NOT NULL DEFAULT 'on_demand'",
            "content_types": "TEXT NOT NULL DEFAULT '[]'",
            "requires_human_review": "BOOLEAN NOT NULL DEFAULT 1",
            "reviewed_at": "TEXT",
            "review_note": "TEXT",
            "source_code": "TEXT",
            "registry_version": "TEXT NOT NULL DEFAULT 'TEMUKAN_curated_v1'",
            "suggested_access_method": "TEXT NOT NULL DEFAULT 'manual'",
            "source_notes": "TEXT",
        }
        for column, definition in sqlite_source_columns.items():
            if column not in existing_source_columns:
                connection.exec_driver_sql(f"ALTER TABLE sources ADD COLUMN {column} {definition}")

        categories = [
            ("usaha", "Usaha", "Memulai dan mengembangkan mata pencaharian.", 1),
            ("pendidikan", "Pendidikan", "Akses pendidikan, beasiswa, dan pelatihan.", 2),
            ("pekerjaan", "Pekerjaan", "Lowongan, keterampilan, dan hak kerja.", 3),
            ("hukum", "Hukum", "Informasi hak, bantuan hukum, dan pengaduan.", 4),
            ("bisnis", "Bisnis", "Legalitas, operasi, pasar, dan pembiayaan usaha.", 5),
            ("pertanian", "Pertanian", "Budidaya, input, hasil tani, dan penyuluhan.", 6),
            ("rumah", "Rumah", "Kelayakan, akses, dan keamanan hunian.", 7),
            ("pengelolaan-keuangan", "Pengelolaan Keuangan", "Keuangan keluarga dan perlindungan konsumen.", 8),
        ]
        category_ids = {}
        for slug, name, description, order in categories:
            category_id = str(uuid4())
            connection.execute(
                text("""INSERT OR IGNORE INTO categories(id,slug,name,description,sort_order)
                    VALUES (:id,:slug,:name,:description,:sort_order)"""),
                {"id": category_id, "slug": slug, "name": name, "description": description, "sort_order": order},
            )
            row = connection.execute(text("SELECT id FROM categories WHERE slug=:slug"), {"slug": slug}).one()
            category_ids[slug] = row.id

        connection.execute(text("UPDATE sources SET base_url='https://kip-kuliah.kemdiktisaintek.go.id/' WHERE name='KIP Kuliah' AND base_url='https://kip-kuliah.kemdiktisaintek.go.id/panduan'"))
        connection.execute(text("UPDATE sources SET base_url='https://kontak157.ojk.go.id/appkpublicportal/' WHERE name='Kontak OJK · APPK' AND base_url='https://kontak157.ojk.go.id/'"))
        connection.execute(text("UPDATE sources SET base_url='https://bphn.go.id/layanan/bantuan-hukum' WHERE name='Portal Bantuan Hukum · BPHN' AND base_url='https://bantuanhukum.bphn.go.id/'"))

        # Shared official-first directory seed. These are candidate references, not
        # approved feeds or public recommendations. Fetching remains disabled.
        registry_path = Path(__file__).resolve().parents[1] / "data" / "official_sources.json"
        source_records = json.loads(registry_path.read_text(encoding="utf-8"))["sources"]
        for record in source_records:
            domain = record["official_domain"]
            connection.execute(
                text("""INSERT OR IGNORE INTO organizations(id,name,organization_type,official_domain,verification_status)
                    VALUES (:id,:name,:organization_type,:domain,'pending')"""),
                {"id": str(uuid4()), "name": record["organization_name"],
                 "organization_type": record["organization_type"], "domain": domain},
            )
            organization = connection.execute(
                text("SELECT id FROM organizations WHERE official_domain=:domain"), {"domain": domain}
            ).one()
            connection.execute(text("""
                INSERT INTO sources(
                    id,organization_id,name,base_url,source_type,trust_level,access_permission_status,
                    authority_type,source_level,access_method,allowed_domains,jurisdiction_notes,contact_url,
                    verification_status,update_frequency,content_types,requires_human_review,review_note,
                    source_code,registry_version,suggested_access_method,source_notes,is_active
                ) VALUES (
                    :id,:organization_id,:name,:base_url,'manual',:trust_level,'pending',
                    :authority_type,:source_level,'manual',:allowed_domains,:notes,:contact_url,
                    'pending',:update_frequency,:content_types,1,:review_note,:source_code,:registry_version,
                    :suggested_access_method,:source_notes,1
                ) ON CONFLICT(base_url) DO UPDATE SET
                    organization_id=excluded.organization_id,name=excluded.name,source_type='manual',
                    trust_level=excluded.trust_level,access_permission_status='pending',
                    authority_type=excluded.authority_type,source_level=excluded.source_level,
                    access_method='manual',allowed_domains=excluded.allowed_domains,
                    jurisdiction_notes=excluded.jurisdiction_notes,contact_url=excluded.contact_url,
                    verification_status='pending',update_frequency=excluded.update_frequency,
                    content_types=excluded.content_types,requires_human_review=1,review_note=excluded.review_note,
                    source_code=excluded.source_code,registry_version=excluded.registry_version,
                    suggested_access_method=excluded.suggested_access_method,source_notes=excluded.source_notes,
                    is_active=1
            """), {
                "id": str(uuid4()), "organization_id": organization.id, "name": record["name"],
                "base_url": record["base_url"], "trust_level": record["trust_level"],
                "authority_type": record["authority_type"], "source_level": record["source_level"],
                "allowed_domains": domain, "notes": record["jurisdiction_notes"],
                "contact_url": record["contact_url"], "update_frequency": record["update_frequency"],
                "content_types": json.dumps(record["content_types"], ensure_ascii=False),
                "review_note": record["review_note"], "source_code": record.get("source_code"),
                "registry_version": record.get("registry_version", "TEMUKAN_curated_v1"),
                "suggested_access_method": record.get("suggested_access_method", "manual"),
                "source_notes": record.get("source_notes"),
            })
            source = connection.execute(
                text("SELECT id FROM sources WHERE base_url=:url"), {"url": record["base_url"]}
            ).one()
            connection.execute(text("DELETE FROM source_categories WHERE source_id=:source"), {"source": source.id})
            connection.execute(text("DELETE FROM source_regions WHERE source_id=:source"), {"source": source.id})
            for slug in record["categories"]:
                connection.execute(text("""
                    INSERT OR IGNORE INTO source_categories(source_id,category_id,relation_type)
                    VALUES (:source,:category,'supports')
                """), {"source": source.id, "category": category_ids[slug]})
            for endpoint in record["endpoints"]:
                connection.execute(text("""
                    INSERT INTO source_endpoints(id,source_id,label,endpoint_type,url,access_method,
                        verification_status,access_permission_status,notes)
                    VALUES (:id,:source,:label,:endpoint_type,:url,'manual','pending','pending',:notes)
                    ON CONFLICT(source_id,url) DO UPDATE SET label=excluded.label,endpoint_type=excluded.endpoint_type,
                        access_method='manual',verification_status='pending',access_permission_status='pending',notes=excluded.notes
                """), {
                    "id": str(uuid4()), "source": source.id, "label": endpoint["label"],
                    "endpoint_type": endpoint["endpoint_type"], "url": endpoint["url"],
                    "notes": record["review_note"],
                })
            if record["source_level"] == "national":
                connection.execute(text("""INSERT INTO source_regions(id,source_id,scope_type,notes)
                    VALUES (:id,:source,'national',:notes)"""),
                    {"id": str(uuid4()), "source": source.id, "notes": record["jurisdiction_notes"]})
            elif record["source_level"] == "province":
                connection.execute(text("""INSERT INTO source_regions(id,source_id,scope_type,province_code,notes)
                    VALUES (:id,:source,'province',:province_code,:notes)"""),
                    {"id": str(uuid4()), "source": source.id, "province_code": record.get("province_code", "32"), "notes": record["jurisdiction_notes"]})
            elif record["source_level"] == "regency_city":
                connection.execute(text("""INSERT INTO source_regions(id,source_id,scope_type,province_code,regency_code,notes)
                    VALUES (:id,:source,'regency_city',:province_code,:regency_code,:notes)"""),
                    {"id": str(uuid4()), "source": source.id, "province_code": record.get("province_code", "32"),
                     "regency_code": record.get("region_code", "3279"), "notes": record["jurisdiction_notes"]})


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
