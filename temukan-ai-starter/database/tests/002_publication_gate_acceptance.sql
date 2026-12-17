-- Run only against a disposable database after 001_initial.sql and 002_taxonomy_source_governance.sql.
-- All inserted records are rolled back at the end.
BEGIN;

DO $$
DECLARE
  v_org UUID;
  v_source UUID;
  v_evidence UUID;
  v_snapshot UUID;
  v_verifier UUID;
  v_publisher UUID;
  v_dual_role UUID;
  v_verifier_role UUID;
  v_publisher_role UUID;
  v_opportunity UUID;
  v_version UUID;
  v_evidence_hash TEXT;
  v_rejected BOOLEAN;
BEGIN
  INSERT INTO organizations(name) VALUES ('Acceptance Test Organization') RETURNING id INTO v_org;
  SELECT id INTO v_verifier_role FROM roles WHERE slug = 'verifier';
  SELECT id INTO v_publisher_role FROM roles WHERE slug = 'publisher';

  INSERT INTO users(email) VALUES ('acceptance-verifier@example.invalid') RETURNING id INTO v_verifier;
  INSERT INTO users(email) VALUES ('acceptance-publisher@example.invalid') RETURNING id INTO v_publisher;
  INSERT INTO users(email) VALUES ('acceptance-dual-role@example.invalid') RETURNING id INTO v_dual_role;
  INSERT INTO user_roles(user_id, role_id) VALUES
    (v_verifier, v_verifier_role), (v_publisher, v_publisher_role),
    (v_dual_role, v_verifier_role), (v_dual_role, v_publisher_role);

  INSERT INTO sources(organization_id, name, base_url, source_type, trust_level, access_permission_status)
  VALUES (v_org, 'Acceptance Official Source', 'https://example.gov.id', 'manual', 'A', 'approved')
  RETURNING id INTO v_source;

  INSERT INTO opportunities(organization_id, slug, title, summary)
  VALUES (v_org, 'acceptance-publication-gate', 'Acceptance opportunity', 'Acceptance summary')
  RETURNING id INTO v_opportunity;

  INSERT INTO source_evidence(source_id, opportunity_id, source_url, content_hash, review_status, claim_key)
  VALUES (v_source, v_opportunity, 'https://example.gov.id/program', 'hash-v1', 'accepted', 'program_status')
  RETURNING id INTO v_evidence;
  SELECT ss.id INTO v_snapshot FROM source_evidence_snapshots ss
  WHERE ss.evidence_id = v_evidence AND ss.version_number = 1;
  SELECT encode(sha256(convert_to(jsonb_agg(jsonb_build_array(ss.id::text, ss.content_hash) ORDER BY ss.id)::text, 'UTF8')), 'hex')
  INTO v_evidence_hash FROM source_evidence_snapshots ss WHERE ss.id = v_snapshot;

  INSERT INTO opportunity_versions(opportunity_id, version_number, snapshot)
  VALUES (v_opportunity, 1, '{"title":"Acceptance opportunity"}'::jsonb)
  RETURNING id INTO v_version;
  INSERT INTO publication_approvals(opportunity_id, opportunity_version_id, approval_role, actor_user_id, decision, evidence_set_hash)
  VALUES
    (v_opportunity, v_version, 'verifier', v_verifier, 'approved', v_evidence_hash),
    (v_opportunity, v_version, 'publisher', v_publisher, 'approved', v_evidence_hash);
  INSERT INTO publication_approval_evidence(publication_approval_id, evidence_snapshot_id)
  SELECT a.id, v_snapshot FROM publication_approvals a WHERE a.opportunity_id = v_opportunity;

  UPDATE opportunities SET publication_status = 'published', verification_status = 'verified',
    last_verified_at = NOW(), next_review_at = NOW() + INTERVAL '30 days'
  WHERE opportunities.id = v_opportunity;
  IF (SELECT o.publication_status FROM opportunities o WHERE o.id = v_opportunity) <> 'published' THEN
    RAISE EXCEPTION 'Expected valid opportunity to publish';
  END IF;

  -- A newer evidence snapshot cannot inherit the prior version's approval.
  UPDATE source_evidence SET content_hash = 'hash-v2' WHERE source_evidence.id = v_evidence;
  v_rejected := FALSE;
  BEGIN
    UPDATE opportunities SET updated_at = NOW() WHERE opportunities.id = v_opportunity;
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM NOT LIKE 'At least one approved link to a latest accepted snapshot%' THEN
      RAISE;
    END IF;
    v_rejected := TRUE;
  END;
  IF NOT v_rejected THEN
    RAISE EXCEPTION 'Expected publication gate to reject stale evidence snapshot';
  END IF;

  -- One person cannot act as both verifier and publisher.
  INSERT INTO opportunities(organization_id, slug, title, summary)
  VALUES (v_org, 'acceptance-same-actor', 'Same actor opportunity', 'Acceptance summary')
  RETURNING id INTO v_opportunity;
  INSERT INTO source_evidence(source_id, opportunity_id, source_url, content_hash, review_status, claim_key)
  VALUES (v_source, v_opportunity, 'https://example.gov.id/second', 'hash-second', 'accepted', 'program_status')
  RETURNING id INTO v_evidence;
  SELECT ss.id INTO v_snapshot FROM source_evidence_snapshots ss
  WHERE ss.evidence_id = v_evidence AND ss.version_number = 1;
  SELECT encode(sha256(convert_to(jsonb_agg(jsonb_build_array(ss.id::text, ss.content_hash) ORDER BY ss.id)::text, 'UTF8')), 'hex')
  INTO v_evidence_hash FROM source_evidence_snapshots ss WHERE ss.id = v_snapshot;
  INSERT INTO opportunity_versions(opportunity_id, version_number, snapshot)
  VALUES (v_opportunity, 1, '{"title":"Same actor opportunity"}'::jsonb)
  RETURNING id INTO v_version;
  INSERT INTO publication_approvals(opportunity_id, opportunity_version_id, approval_role, actor_user_id, decision, evidence_set_hash)
  VALUES
    (v_opportunity, v_version, 'verifier', v_dual_role, 'approved', v_evidence_hash),
    (v_opportunity, v_version, 'publisher', v_dual_role, 'approved', v_evidence_hash);
  INSERT INTO publication_approval_evidence(publication_approval_id, evidence_snapshot_id)
  SELECT a.id, v_snapshot FROM publication_approvals a WHERE a.opportunity_id = v_opportunity;
  v_rejected := FALSE;
  BEGIN
    UPDATE opportunities SET publication_status = 'published', verification_status = 'verified',
      last_verified_at = NOW(), next_review_at = NOW() + INTERVAL '30 days'
    WHERE opportunities.id = v_opportunity;
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'Verifier and publisher must be different users' THEN
      RAISE;
    END IF;
    v_rejected := TRUE;
  END;
  IF NOT v_rejected THEN
    RAISE EXCEPTION 'Expected publication gate to reject identical verifier and publisher';
  END IF;
END;
$$;

ROLLBACK;
