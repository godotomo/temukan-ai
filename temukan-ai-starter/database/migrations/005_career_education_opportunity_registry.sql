-- TEMUKAN AI: registry for education, scholarships, cadet schools and recruitment channels.
-- Apply after 004_ministry_master_registry.sql. Additive, idempotent; does not enable crawling.
BEGIN;

CREATE TABLE IF NOT EXISTS opportunity_source_channels (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_code VARCHAR(100) NOT NULL UNIQUE,
  source_name VARCHAR(255) NOT NULL,
  official_url TEXT NOT NULL,
  source_type VARCHAR(60) NOT NULL,
  owner_name VARCHAR(255) NOT NULL,
  scope_description TEXT NOT NULL,
  authority_level VARCHAR(10) NOT NULL DEFAULT 'A',
  discovery_confidence VARCHAR(20) NOT NULL DEFAULT 'medium'
    CHECK (discovery_confidence IN ('high','medium','low')),
  verification_status VARCHAR(30) NOT NULL DEFAULT 'pending'
    CHECK (verification_status IN ('pending','verified','needs_review','rejected','inactive')),
  permission_status VARCHAR(30) NOT NULL DEFAULT 'pending'
    CHECK (permission_status IN ('pending','approved','restricted','denied','not_required')),
  endpoint_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  access_method VARCHAR(40) NOT NULL DEFAULT 'manual_review',
  refresh_policy VARCHAR(80) NOT NULL DEFAULT 'event_driven_plus_weekly_check',
  notes TEXT NOT NULL,
  last_verified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (endpoint_enabled = FALSE OR
    (verification_status = 'verified' AND permission_status IN ('approved','not_required')))
);

CREATE INDEX IF NOT EXISTS idx_opportunity_source_type
  ON opportunity_source_channels(source_type);
CREATE INDEX IF NOT EXISTS idx_opportunity_source_status
  ON opportunity_source_channels(verification_status, permission_status, endpoint_enabled);

CREATE TABLE IF NOT EXISTS opportunity_program_announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  external_program_key VARCHAR(180) UNIQUE,
  source_channel_id UUID NOT NULL REFERENCES opportunity_source_channels(id),
  owner_name VARCHAR(255) NOT NULL,
  program_name VARCHAR(500) NOT NULL,
  opportunity_type VARCHAR(60) NOT NULL,
  program_year SMALLINT,
  cohort_or_batch VARCHAR(120),
  announcement_url TEXT NOT NULL,
  original_document_url TEXT,
  application_url TEXT,
  published_at TIMESTAMPTZ,
  registration_open_at TIMESTAMPTZ,
  registration_close_at TIMESTAMPTZ,
  status VARCHAR(30) NOT NULL DEFAULT 'unknown'
    CHECK (status IN ('announced','upcoming','open','closed','selection','results_published','cancelled','unknown')),
  education_level TEXT[],
  eligible_majors TEXT[],
  age_min SMALLINT,
  age_max SMALLINT,
  citizenship VARCHAR(80),
  special_requirements JSONB NOT NULL DEFAULT '{}'::jsonb,
  quota INTEGER,
  placement_or_campus TEXT,
  benefits JSONB NOT NULL DEFAULT '{}'::jsonb,
  costs JSONB NOT NULL DEFAULT '{}'::jsonb,
  bond_or_service_obligation TEXT,
  eligibility_rule_text TEXT,
  eligibility_rule_version VARCHAR(80),
  verification_status VARCHAR(30) NOT NULL DEFAULT 'pending'
    CHECK (verification_status IN ('pending','verified','needs_review','rejected','expired')),
  verification_evidence JSONB NOT NULL DEFAULT '[]'::jsonb,
  last_verified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (age_min IS NULL OR age_min >= 0),
  CHECK (age_max IS NULL OR age_max >= 0),
  CHECK (age_min IS NULL OR age_max IS NULL OR age_max >= age_min),
  CHECK (quota IS NULL OR quota >= 0),
  CHECK (registration_close_at IS NULL OR registration_open_at IS NULL OR
    registration_close_at >= registration_open_at)
);

CREATE INDEX IF NOT EXISTS idx_opportunity_program_type_status
  ON opportunity_program_announcements(opportunity_type, status);
CREATE INDEX IF NOT EXISTS idx_opportunity_program_year
  ON opportunity_program_announcements(program_year, status);
CREATE INDEX IF NOT EXISTS idx_opportunity_program_dates
  ON opportunity_program_announcements(registration_open_at, registration_close_at);

COMMIT;
