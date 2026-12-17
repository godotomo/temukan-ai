CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE categories (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), parent_id UUID REFERENCES categories(id),
 slug VARCHAR(100) NOT NULL UNIQUE, name VARCHAR(160) NOT NULL, description TEXT,
 is_active BOOLEAN NOT NULL DEFAULT TRUE, sort_order INTEGER NOT NULL DEFAULT 0,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE organizations (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), name VARCHAR(255) NOT NULL,
 organization_type VARCHAR(80) NOT NULL DEFAULT 'government', official_domain VARCHAR(255),
 verification_status VARCHAR(40) NOT NULL DEFAULT 'pending' CHECK (verification_status IN ('pending','verified','rejected')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE sources (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), organization_id UUID REFERENCES organizations(id),
 name VARCHAR(255) NOT NULL, base_url TEXT NOT NULL,
 source_type VARCHAR(40) NOT NULL CHECK (source_type IN ('official_api','open_dataset','rss','approved_web','manual')),
 trust_level CHAR(1) NOT NULL DEFAULT 'C' CHECK (trust_level IN ('A','B','C')),
 access_permission_status VARCHAR(40) NOT NULL DEFAULT 'pending' CHECK (access_permission_status IN ('pending','approved','restricted','denied')),
 terms_url TEXT, last_checked_at TIMESTAMPTZ, is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE opportunities (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), organization_id UUID NOT NULL REFERENCES organizations(id),
 slug VARCHAR(180) NOT NULL UNIQUE, title VARCHAR(300) NOT NULL, summary TEXT NOT NULL, description TEXT,
 opportunity_type VARCHAR(80) NOT NULL DEFAULT 'program',
 publication_status VARCHAR(40) NOT NULL DEFAULT 'draft' CHECK (publication_status IN ('draft','pending_review','published','withdrawn')),
 verification_status VARCHAR(40) NOT NULL DEFAULT 'unverified' CHECK (verification_status IN ('unverified','pending','verified','needs_update','rejected')),
 opening_at TIMESTAMPTZ, closing_at TIMESTAMPTZ, application_url TEXT, last_verified_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
 CHECK (opening_at IS NULL OR closing_at IS NULL OR closing_at >= opening_at)
);
CREATE TABLE opportunity_categories (
 opportunity_id UUID NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
 category_id UUID NOT NULL REFERENCES categories(id), PRIMARY KEY(opportunity_id,category_id)
);
CREATE TABLE opportunity_regions (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), opportunity_id UUID NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
 province_code VARCHAR(20), regency_code VARCHAR(20), district_code VARCHAR(20), village_code VARCHAR(30),
 scope_type VARCHAR(30) NOT NULL CHECK (scope_type IN ('national','province','regency','district','village','online')),
 notes TEXT
);
CREATE TABLE source_evidence (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), source_id UUID NOT NULL REFERENCES sources(id),
 opportunity_id UUID REFERENCES opportunities(id), source_url TEXT NOT NULL, document_title TEXT,
 captured_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), content_hash VARCHAR(128) NOT NULL,
 storage_key TEXT, excerpt TEXT, evidence_type VARCHAR(40) NOT NULL DEFAULT 'web_reference',
 review_status VARCHAR(40) NOT NULL DEFAULT 'pending' CHECK (review_status IN ('pending','accepted','rejected'))
);
CREATE TABLE eligibility_rules (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), opportunity_id UUID NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
 rule_key VARCHAR(120) NOT NULL, operator VARCHAR(40) NOT NULL, expected_value JSONB NOT NULL,
 is_mandatory BOOLEAN NOT NULL DEFAULT TRUE, source_evidence_id UUID REFERENCES source_evidence(id), last_verified_at TIMESTAMPTZ
);
CREATE TABLE application_steps (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), opportunity_id UUID NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
 step_order INTEGER NOT NULL, title VARCHAR(255) NOT NULL, description TEXT NOT NULL, official_url TEXT,
 UNIQUE(opportunity_id,step_order)
);
CREATE TABLE opportunity_versions (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), opportunity_id UUID NOT NULL REFERENCES opportunities(id),
 version_number INTEGER NOT NULL CHECK(version_number > 0), snapshot JSONB NOT NULL, changed_by UUID,
 change_reason TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), UNIQUE(opportunity_id,version_number)
);
CREATE TABLE users (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), email VARCHAR(320) UNIQUE, phone_e164 VARCHAR(20) UNIQUE,
 password_hash TEXT, status VARCHAR(40) NOT NULL DEFAULT 'active' CHECK(status IN ('active','disabled','pending_deletion')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE user_profiles (
 user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE, display_name VARCHAR(160),
 birth_year SMALLINT CHECK(birth_year IS NULL OR birth_year BETWEEN 1900 AND 2100),
 education_level VARCHAR(80), occupation VARCHAR(160), preferred_language VARCHAR(12) NOT NULL DEFAULT 'id',
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE user_locations (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 province_code VARCHAR(20), regency_code VARCHAR(20), district_code VARCHAR(20), village_code VARCHAR(30),
 location_precision VARCHAR(20) NOT NULL DEFAULT 'regency' CHECK(location_precision IN ('province','regency','district','village','precise')),
 is_primary BOOLEAN NOT NULL DEFAULT FALSE, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE user_resources (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 resource_type VARCHAR(100) NOT NULL, quantity NUMERIC(14,3), unit VARCHAR(40), description TEXT,
 visibility VARCHAR(20) NOT NULL DEFAULT 'private' CHECK(visibility IN ('private','shared')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE user_problems (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID REFERENCES users(id) ON DELETE SET NULL,
 problem_text TEXT NOT NULL, normalized_summary TEXT, goal_text TEXT, location_code VARCHAR(30),
 status VARCHAR(30) NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','analyzed','archived')),
 consent_context JSONB, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE problem_categories (
 problem_id UUID NOT NULL REFERENCES user_problems(id) ON DELETE CASCADE,
 category_id UUID NOT NULL REFERENCES categories(id), confidence NUMERIC(5,2) CHECK(confidence IS NULL OR confidence BETWEEN 0 AND 100),
 PRIMARY KEY(problem_id,category_id)
);
CREATE TABLE roles (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), slug VARCHAR(80) NOT NULL UNIQUE, name VARCHAR(120) NOT NULL);
CREATE TABLE user_roles (
 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE, role_id UUID NOT NULL REFERENCES roles(id),
 scope_code VARCHAR(30) NOT NULL DEFAULT '', PRIMARY KEY(user_id,role_id,scope_code)
);
CREATE TABLE user_consents (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 purpose VARCHAR(120) NOT NULL, notice_version VARCHAR(40) NOT NULL, granted BOOLEAN NOT NULL,
 granted_at TIMESTAMPTZ, withdrawn_at TIMESTAMPTZ, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE verification_logs (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), opportunity_id UUID NOT NULL REFERENCES opportunities(id),
 reviewer_id UUID NOT NULL REFERENCES users(id), decision VARCHAR(40) NOT NULL, notes TEXT,
 evidence_checked JSONB NOT NULL DEFAULT '{}'::jsonb, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE admin_reviews (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), opportunity_id UUID NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
 assigned_to UUID REFERENCES users(id), status VARCHAR(40) NOT NULL DEFAULT 'pending', review_notes TEXT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE match_results (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), problem_id UUID NOT NULL REFERENCES user_problems(id) ON DELETE CASCADE,
 opportunity_id UUID NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
 relevance_score NUMERIC(5,2) NOT NULL CHECK(relevance_score BETWEEN 0 AND 100),
 eligibility_status VARCHAR(40) NOT NULL CHECK(eligibility_status IN ('eligible','ineligible','unknown','needs_confirmation')),
 reason_codes JSONB NOT NULL DEFAULT '[]'::jsonb, algorithm_version VARCHAR(40) NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE saved_opportunities (
 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 opportunity_id UUID NOT NULL REFERENCES opportunities(id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), PRIMARY KEY(user_id,opportunity_id)
);
CREATE TABLE action_plans (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 problem_id UUID REFERENCES user_problems(id) ON DELETE SET NULL, title VARCHAR(255) NOT NULL,
 status VARCHAR(30) NOT NULL DEFAULT 'active', created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE action_tasks (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), action_plan_id UUID NOT NULL REFERENCES action_plans(id) ON DELETE CASCADE,
 step_order INTEGER NOT NULL, title VARCHAR(255) NOT NULL, description TEXT, due_at TIMESTAMPTZ,
 status VARCHAR(30) NOT NULL DEFAULT 'todo', source_url TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), UNIQUE(action_plan_id,step_order)
);
CREATE TABLE feedback (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID REFERENCES users(id) ON DELETE SET NULL,
 opportunity_id UUID REFERENCES opportunities(id) ON DELETE SET NULL, feedback_type VARCHAR(60) NOT NULL,
 message TEXT, status VARCHAR(30) NOT NULL DEFAULT 'open', created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE notifications (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 notification_type VARCHAR(80) NOT NULL, payload JSONB NOT NULL DEFAULT '{}'::jsonb,
 status VARCHAR(30) NOT NULL DEFAULT 'pending', scheduled_at TIMESTAMPTZ, sent_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE audit_logs (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
 action VARCHAR(100) NOT NULL, resource_type VARCHAR(100) NOT NULL, resource_id UUID,
 correlation_id VARCHAR(100), metadata JSONB NOT NULL DEFAULT '{}'::jsonb, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE ai_runs (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID REFERENCES users(id) ON DELETE SET NULL,
 task_type VARCHAR(100) NOT NULL, provider VARCHAR(100), model VARCHAR(160), prompt_version VARCHAR(80),
 status VARCHAR(30) NOT NULL, latency_ms INTEGER, token_usage JSONB, safe_output_reference JSONB,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_opportunities_publication ON opportunities(publication_status,verification_status,closing_at);
CREATE INDEX idx_opportunities_org ON opportunities(organization_id);
CREATE INDEX idx_evidence_opportunity ON source_evidence(opportunity_id,captured_at DESC);
CREATE INDEX idx_regions_codes ON opportunity_regions(province_code,regency_code,district_code);
CREATE INDEX idx_user_problems_user_created ON user_problems(user_id,created_at DESC);
CREATE INDEX idx_match_problem_score ON match_results(problem_id,relevance_score DESC);
CREATE INDEX idx_audit_resource_created ON audit_logs(resource_type,resource_id,created_at DESC);
INSERT INTO categories(slug,name,description,sort_order) VALUES
 ('usaha','Usaha','Memulai dan mengembangkan usaha.',1),
 ('pendidikan','Pendidikan','Pendidikan formal, beasiswa, dan pelatihan akademik.',2),
 ('pekerjaan','Pekerjaan','Lowongan, pelatihan vokasi, dan sertifikasi.',3),
 ('hukum','Hukum','Informasi hukum, bantuan hukum, dan pengaduan.',4),
 ('bisnis','Bisnis','Pemasaran, legalitas, kemitraan, dan perdagangan.',5),
 ('pertanian','Pertanian','Pertanian, pembibitan, peternakan, dan perikanan.',6),
 ('rumah','Rumah','Perumahan, perbaikan rumah, dan permukiman.',7),
 ('pengelolaan-keuangan','Pengelolaan Keuangan','Literasi, anggaran, tabungan, dan pembiayaan.',8)
ON CONFLICT(slug) DO NOTHING;
INSERT INTO roles(slug,name) VALUES
 ('user','Pengguna'),('content_editor','Editor Konten'),('verifier','Verifikator'),('publisher','Publisher'),
 ('regional_operator','Operator Wilayah'),('admin','Administrator'),('security_auditor','Auditor Keamanan')
ON CONFLICT(slug) DO NOTHING;
