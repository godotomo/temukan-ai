-- TEMUKAN AI migration 003.
-- Stores provider credentials encrypted by the API; the encryption key must live outside PostgreSQL.
BEGIN;

CREATE TABLE IF NOT EXISTS ai_agent_configs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_slug VARCHAR(64) NOT NULL UNIQUE CHECK (agent_slug IN
    ('problem_classifier','source_research','evidence_summarizer')),
  provider VARCHAR(32) NOT NULL CHECK (provider IN ('openai','anthropic','google','openrouter','custom')),
  model VARCHAR(160) NOT NULL,
  base_url TEXT,
  api_key_ciphertext TEXT NOT NULL,
  key_hint VARCHAR(4) NOT NULL,
  is_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ai_agent_config_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_slug VARCHAR(64) NOT NULL,
  actor_label VARCHAR(80) NOT NULL DEFAULT 'admin',
  action VARCHAR(32) NOT NULL CHECK (action IN ('secret_saved','secret_removed')),
  provider VARCHAR(32),
  model VARCHAR(160),
  key_hint VARCHAR(4),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_ai_agent_config_events_slug_date
  ON ai_agent_config_events(agent_slug, created_at DESC);

COMMIT;
