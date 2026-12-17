-- TEMUKAN AI migration 002 (draft)
-- Apply AFTER temukan-ai-starter/database/001_initial.sql.
-- Adds stable category codes, problem tags, source/evidence governance,
-- and publication gates. Review and test against a disposable PostgreSQL DB first.

BEGIN;

-- 1. Stable public/API codes; retain current Indonesian slugs.
ALTER TABLE categories ADD COLUMN IF NOT EXISTS code VARCHAR(3);
UPDATE categories SET code = CASE slug
  WHEN 'usaha' THEN 'USA'
  WHEN 'pendidikan' THEN 'EDU'
  WHEN 'pekerjaan' THEN 'JOB'
  WHEN 'hukum' THEN 'LAW'
  WHEN 'bisnis' THEN 'BIS'
  WHEN 'pertanian' THEN 'AGR'
  WHEN 'rumah' THEN 'HOM'
  WHEN 'pengelolaan-keuangan' THEN 'FIN'
  ELSE code
END
WHERE code IS NULL;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'categories_code_format_ck') THEN
    ALTER TABLE categories ADD CONSTRAINT categories_code_format_ck
      CHECK (code IS NULL OR code ~ '^[A-Z]{3}$');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'categories_code_not_null_ck') THEN
    ALTER TABLE categories ADD CONSTRAINT categories_code_not_null_ck CHECK (code IS NOT NULL) NOT VALID;
  END IF;
END $$;
ALTER TABLE categories VALIDATE CONSTRAINT categories_code_not_null_ck;
CREATE UNIQUE INDEX IF NOT EXISTS uq_categories_code ON categories(code);

-- 2. Problem-first taxonomy. Tags describe needs; they are not programs.
CREATE TABLE IF NOT EXISTS problem_tags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tag_code VARCHAR(32) NOT NULL UNIQUE,
  slug VARCHAR(100) NOT NULL UNIQUE,
  label VARCHAR(180) NOT NULL,
  description TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  taxonomy_version VARCHAR(20) NOT NULL DEFAULT '1.0',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS category_problem_tags (
  category_id UUID NOT NULL REFERENCES categories(id),
  problem_tag_id UUID NOT NULL REFERENCES problem_tags(id),
  mapping_type VARCHAR(20) NOT NULL DEFAULT 'primary'
    CHECK (mapping_type IN ('primary','related')),
  PRIMARY KEY (category_id, problem_tag_id)
);

CREATE TABLE IF NOT EXISTS problem_problem_tags (
  problem_id UUID NOT NULL REFERENCES user_problems(id) ON DELETE CASCADE,
  problem_tag_id UUID NOT NULL REFERENCES problem_tags(id),
  origin VARCHAR(24) NOT NULL CHECK (origin IN ('user_reported','ai_suggested','staff_assigned')),
  confidence NUMERIC(5,2) CHECK (confidence IS NULL OR confidence BETWEEN 0 AND 100),
  user_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
  confirmed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (problem_id, problem_tag_id),
  CHECK ((user_confirmed = FALSE) OR confirmed_at IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS idx_problem_problem_tags_tag ON problem_problem_tags(problem_tag_id, problem_id);

CREATE TEMP TABLE _problem_tag_seed ON COMMIT DROP AS
SELECT * FROM (VALUES
 ('USA-01','usa.income_need','Ingin mendapat penghasilan mandiri','Mencari sumber penghasilan atau mata pencaharian mandiri.',ARRAY['USA']::text[]),
 ('USA-02','usa.no_startup_capital','Tidak memiliki modal awal','Ingin memulai usaha tetapi modal awal terbatas/tidak tersedia.',ARRAY['USA','FIN']::text[]),
 ('USA-03','usa.business_idea','Belum menentukan usaha yang sesuai','Membutuhkan eksplorasi ide usaha berdasarkan tujuan dan sumber daya.',ARRAY['USA']::text[]),
 ('USA-04','usa.use_home_assets','Ingin memanfaatkan rumah atau pekarangan','Ingin memakai aset rumah/lahan/peralatan yang dimiliki atau tersedia.',ARRAY['USA','AGR']::text[]),
 ('USA-05','usa.validate_market','Belum mengetahui calon pembeli','Perlu menguji permintaan, harga, dan calon pembeli sebelum produksi.',ARRAY['USA','BIS']::text[]),
 ('USA-06','usa.startup_skills','Perlu keterampilan memulai usaha','Perlu pembelajaran dasar kewirausahaan atau keterampilan usaha.',ARRAY['USA','EDU']::text[]),
 ('USA-07','usa.find_mentor','Perlu pendampingan usaha awal','Mencari pendamping/mentor sebelum atau saat memulai usaha.',ARRAY['USA','BIS']::text[]),

 ('EDU-01','edu.school_cost','Biaya sekolah menghambat belajar','Biaya personal pendidikan atau perlengkapan menjadi hambatan.',ARRAY['EDU','FIN']::text[]),
 ('EDU-02','edu.dropout_risk','Berisiko berhenti atau tidak melanjutkan sekolah','Ada risiko putus sekolah atau tidak melanjutkan karena hambatan tertentu.',ARRAY['EDU']::text[]),
 ('EDU-03','edu.scholarship_search','Mencari beasiswa atau bantuan pendidikan','Mencari bantuan pendidikan berdasarkan jenjang dan kriteria resmi.',ARRAY['EDU']::text[]),
 ('EDU-04','edu.higher_education_access','Ingin kuliah dengan keterbatasan akses/biaya','Mencari jalur masuk dan dukungan pembiayaan perguruan tinggi.',ARRAY['EDU','FIN']::text[]),
 ('EDU-05','edu.equivalency_access','Perlu pendidikan kesetaraan atau kembali belajar','Mencari jalur kesetaraan atau kembali ke pendidikan formal/nonformal.',ARRAY['EDU']::text[]),
 ('EDU-06','edu.learning_support','Perlu dukungan belajar atau pendidikan anak','Mencari layanan/dukungan pendidikan dan belajar untuk anak atau diri sendiri.',ARRAY['EDU']::text[]),

 ('JOB-01','job.unemployed','Sedang tidak bekerja dan mencari kerja','Mencari pekerjaan atau pendapatan dari pekerjaan.',ARRAY['JOB','FIN']::text[]),
 ('JOB-02','job.find_vacancy','Perlu lowongan sesuai kualifikasi/lokasi','Mencari lowongan yang masih aktif dan sesuai profil.',ARRAY['JOB']::text[]),
 ('JOB-03','job.skill_gap','Perlu pelatihan atau peningkatan keterampilan','Ada kesenjangan kompetensi untuk masuk/bertahan di pekerjaan.',ARRAY['JOB','EDU']::text[]),
 ('JOB-04','job.certification','Perlu sertifikasi kompetensi','Mencari sertifikasi yang diakui untuk pekerjaan tertentu.',ARRAY['JOB','EDU']::text[]),
 ('JOB-05','job.workplace_rights','Menghadapi masalah hak atau kondisi kerja','Masalah upah, PHK, THR, keselamatan, atau relasi kerja.',ARRAY['JOB','LAW']::text[]),
 ('JOB-06','job.migrant_work_safety','Mencari kerja luar negeri secara aman','Mencari lowongan/penempatan migran resmi dan informasi perlindungan.',ARRAY['JOB','LAW']::text[]),

 ('LAW-01','law.need_legal_information','Perlu informasi hak atau prosedur hukum','Membutuhkan informasi hukum umum dan rujukan resmi.',ARRAY['LAW']::text[]),
 ('LAW-02','law.need_free_legal_aid','Perlu bantuan hukum dengan biaya terbatas','Mencari bantuan hukum gratis/terjangkau dan organisasi yang berwenang.',ARRAY['LAW']::text[]),
 ('LAW-03','law.family_matter','Menghadapi masalah keluarga atau waris','Perlu rujukan hukum/layanan terkait perkara keluarga atau waris.',ARRAY['LAW']::text[]),
 ('LAW-04','law.land_or_housing_dispute','Menghadapi masalah tanah atau hunian','Sengketa/persoalan dokumen atau penguasaan tanah dan rumah.',ARRAY['LAW','HOM']::text[]),
 ('LAW-05','law.employment_dispute','Menghadapi perselisihan hubungan kerja','Perlu informasi/pengaduan/rujukan penyelesaian perselisihan kerja.',ARRAY['LAW','JOB']::text[]),
 ('LAW-06','law.consumer_dispute','Menghadapi sengketa konsumen','Perlu kanal pengaduan/penyelesaian sengketa konsumen.',ARRAY['LAW','FIN','BIS']::text[]),
 ('LAW-07','law.public_service_complaint','Menghadapi masalah pelayanan publik','Keluhan/aspirasi atas pelayanan instansi publik.',ARRAY['LAW']::text[]),

 ('BIS-01','bis.business_registration','Perlu legalitas atau perizinan usaha','Perlu memahami NIB, KBLI, izin berbasis risiko atau izin sektoral.',ARRAY['BIS','USA']::text[]),
 ('BIS-02','bis.cashflow_bookkeeping','Kesulitan pembukuan atau arus kas usaha','Perlu mengelola pencatatan dan arus kas usaha berjalan.',ARRAY['BIS','FIN']::text[]),
 ('BIS-03','bis.access_to_finance','Perlu akses pembiayaan usaha','Mencari pembiayaan usaha resmi; bukan berarti otomatis cocok berutang.',ARRAY['BIS','FIN']::text[]),
 ('BIS-04','bis.market_access','Kesulitan akses pasar atau penjualan','Perlu pembeli, distribusi, pemasaran, atau kanal digital.',ARRAY['BIS','USA']::text[]),
 ('BIS-05','bis.product_quality','Perlu peningkatan mutu atau sertifikasi produk','Perlu standar, mutu, kemasan, izin/sertifikasi produk.',ARRAY['BIS']::text[]),
 ('BIS-06','bis.supply_chain','Kesulitan bahan baku/logistik/rantai pasok','Perlu memperbaiki input, pemasok, logistik atau rantai nilai.',ARRAY['BIS','AGR']::text[]),
 ('BIS-07','bis.partnership_procurement','Mencari kemitraan atau akses pengadaan','Mencari kemitraan, offtaker, pengadaan atau relasi usaha.',ARRAY['BIS','USA']::text[]),
 ('BIS-08','bis.export_growth','Ingin ekspansi atau menembus pasar ekspor','Mencari kesiapan dan prosedur pengembangan pasar/ekspor.',ARRAY['BIS']::text[]),

 ('AGR-01','agr.seed_or_seedling','Perlu benih, bibit atau persemaian','Mencari pengetahuan/input benih/bibit dan jalur penyediaan yang tepat.',ARRAY['AGR','USA']::text[]),
 ('AGR-02','agr.fertilizer_or_inputs','Menghadapi masalah pupuk atau sarana produksi','Mencari informasi input, subsidi, dan mekanisme resmi.',ARRAY['AGR','FIN']::text[]),
 ('AGR-03','agr.crop_management','Perlu panduan budidaya atau pengendalian masalah tanaman','Perlu informasi teknis/penyuluhan terkait budidaya.',ARRAY['AGR']::text[]),
 ('AGR-04','agr.land_water_climate','Menghadapi kendala lahan, air atau cuaca','Perlu menyesuaikan kegiatan pertanian dengan kondisi sumber daya dan iklim.',ARRAY['AGR','HOM']::text[]),
 ('AGR-05','agr.livestock_aquaculture','Menghadapi masalah peternakan atau perikanan budidaya','Mencari pengetahuan/layanan terkait ternak atau budidaya perairan.',ARRAY['AGR']::text[]),
 ('AGR-06','agr.postharvest_processing','Perlu penanganan pascapanen atau pengolahan hasil','Mencari penyimpanan, pengolahan, mutu atau nilai tambah hasil.',ARRAY['AGR','BIS','USA']::text[]),
 ('AGR-07','agr.market_price','Kesulitan mengetahui harga atau menjual hasil tani','Mencari informasi harga, calon pembeli, distribusi dan pasar lokal.',ARRAY['AGR','BIS','FIN']::text[]),
 ('AGR-08','agr.extension_or_farmer_group','Perlu penyuluh atau kelompok tani','Mencari penyuluhan, kelompok tani atau kelembagaan pertanian.',ARRAY['AGR']::text[]),

 ('HOM-01','hom.uninhabitable_home','Tinggal di rumah tidak layak huni','Mencari jalur penilaian/dukungan rumah layak sesuai program aktif.',ARRAY['HOM','FIN']::text[]),
 ('HOM-02','hom.home_repair','Perlu memperbaiki rumah','Mencari program/layanan perbaikan dan syarat resminya.',ARRAY['HOM']::text[]),
 ('HOM-03','hom.affordable_home','Mencari hunian terjangkau atau rumah subsidi','Mencari opsi rumah dan skema yang sesuai kemampuan.',ARRAY['HOM','FIN']::text[]),
 ('HOM-04','hom.housing_finance','Perlu memahami pembiayaan perumahan','Perlu informasi KPR/subsidi, risiko cicilan, dan syarat pemberi dana.',ARRAY['HOM','FIN']::text[]),
 ('HOM-05','hom.water_sanitation','Menghadapi masalah air bersih atau sanitasi rumah','Mencari layanan/program air dan sanitasi sesuai kewenangan wilayah.',ARRAY['HOM']::text[]),
 ('HOM-06','hom.housing_documents','Menghadapi masalah dokumen hunian/tanah','Perlu informasi administrasi, bukti penguasaan, atau rujukan hukum.',ARRAY['HOM','LAW']::text[]),

 ('FIN-01','fin.budgeting','Kesulitan mengatur anggaran keluarga','Perlu memahami pemasukan/pengeluaran dan menyusun anggaran sederhana.',ARRAY['FIN']::text[]),
 ('FIN-02','fin.debt_pressure','Menghadapi tekanan utang/angsuran keluarga','Perlu memahami kewajiban, pilihan dukungan dan risiko pinjaman baru.',ARRAY['FIN','LAW']::text[]),
 ('FIN-03','fin.saving_emergency','Perlu membangun tabungan atau dana darurat','Perlu panduan mengelola tabungan sesuai kemampuan.',ARRAY['FIN']::text[]),
 ('FIN-04','fin.legal_finance_access','Mencari layanan keuangan yang legal dan sesuai','Perlu mengecek legalitas, biaya, risiko dan kewenangan pengawas.',ARRAY['FIN','BIS']::text[]),
 ('FIN-05','fin.scam_or_illegal_offer','Mencurigai penipuan atau tawaran keuangan ilegal','Perlu langkah keselamatan, kanal laporan dan bukti yang perlu disimpan.',ARRAY['FIN','LAW']::text[]),
 ('FIN-06','fin.consumer_complaint','Perlu mengadukan layanan jasa keuangan/pembayaran','Mencari kanal pengaduan sesuai produk dan otoritas yang berwenang.',ARRAY['FIN','LAW']::text[]),
 ('FIN-07','fin.income_shock','Mengalami kehilangan pendapatan atau guncangan ekonomi','Perlu menata kewajiban dan menemukan dukungan sosial/pekerjaan yang relevan.',ARRAY['FIN','JOB','USA']::text[])
) AS seed(tag_code, slug, label, description, category_codes);

INSERT INTO problem_tags(tag_code, slug, label, description)
SELECT tag_code, slug, label, description FROM _problem_tag_seed
ON CONFLICT (slug) DO UPDATE SET
  tag_code = EXCLUDED.tag_code,
  label = EXCLUDED.label,
  description = EXCLUDED.description,
  taxonomy_version = '1.0',
  updated_at = NOW();

INSERT INTO category_problem_tags(category_id, problem_tag_id, mapping_type)
SELECT c.id, p.id,
  CASE WHEN c.code = split_part(p.tag_code, '-', 1) THEN 'primary' ELSE 'related' END
FROM _problem_tag_seed t
JOIN problem_tags p ON p.slug = t.slug
CROSS JOIN LATERAL unnest(t.category_codes) AS mapped(code)
JOIN categories c ON c.code = mapped.code
ON CONFLICT (category_id, problem_tag_id) DO UPDATE SET mapping_type = EXCLUDED.mapping_type;

-- 3. Source registry metadata. Permission controls collection, not source trust.
ALTER TABLE sources ADD COLUMN IF NOT EXISTS authority_type VARCHAR(32);
ALTER TABLE sources ADD COLUMN IF NOT EXISTS source_level VARCHAR(24);
ALTER TABLE sources ADD COLUMN IF NOT EXISTS access_method VARCHAR(24);
ALTER TABLE sources ADD COLUMN IF NOT EXISTS allowed_domains TEXT[] NOT NULL DEFAULT '{}';
ALTER TABLE sources ADD COLUMN IF NOT EXISTS jurisdiction_notes TEXT;
ALTER TABLE sources ADD COLUMN IF NOT EXISTS freshness_days INTEGER;
ALTER TABLE sources ADD COLUMN IF NOT EXISTS next_review_at TIMESTAMPTZ;
ALTER TABLE sources ADD COLUMN IF NOT EXISTS contact_url TEXT;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'sources_authority_type_ck') THEN
    ALTER TABLE sources ADD CONSTRAINT sources_authority_type_ck CHECK (
      authority_type IS NULL OR authority_type IN
      ('policy_maker','program_owner','operator','application_channel','data_publisher','complaint_channel','delivery_partner','reference_library')
    );
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'sources_source_level_ck') THEN
    ALTER TABLE sources ADD CONSTRAINT sources_source_level_ck CHECK (
      source_level IS NULL OR source_level IN ('national','province','regency_city','district','village','multi_region','online')
    );
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'sources_access_method_ck') THEN
    ALTER TABLE sources ADD CONSTRAINT sources_access_method_ck CHECK (
      access_method IS NULL OR access_method IN ('official_api','open_dataset','rss','approved_web','manual')
    );
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'sources_freshness_days_ck') THEN
    ALTER TABLE sources ADD CONSTRAINT sources_freshness_days_ck CHECK (freshness_days IS NULL OR freshness_days > 0);
  END IF;
END $$;

-- Permission is scoped to a source + collection method, not just a domain.
CREATE TABLE IF NOT EXISTS source_access_policies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  access_method VARCHAR(24) NOT NULL CHECK (access_method IN ('official_api','open_dataset','rss','approved_web','manual')),
  permission_status VARCHAR(40) NOT NULL CHECK (permission_status IN ('pending','approved','restricted','denied')),
  allowed_domains TEXT[] NOT NULL DEFAULT '{}',
  terms_url TEXT,
  reviewed_by UUID REFERENCES users(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMPTZ,
  effective_from TIMESTAMPTZ,
  effective_until TIMESTAMPTZ,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (source_id, access_method),
  CHECK (effective_until IS NULL OR effective_from IS NULL OR effective_until > effective_from)
);
CREATE INDEX IF NOT EXISTS idx_source_access_policies_status
  ON source_access_policies(source_id, permission_status, access_method);

CREATE TABLE IF NOT EXISTS source_regions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  scope_type VARCHAR(24) NOT NULL CHECK (scope_type IN ('national','province','regency_city','district','village','online')),
  province_code VARCHAR(20),
  regency_code VARCHAR(20),
  district_code VARCHAR(20),
  village_code VARCHAR(30),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (
    (scope_type = 'national') OR (scope_type = 'online') OR
    (scope_type = 'province' AND province_code IS NOT NULL) OR
    (scope_type = 'regency_city' AND regency_code IS NOT NULL) OR
    (scope_type = 'district' AND district_code IS NOT NULL) OR
    (scope_type = 'village' AND village_code IS NOT NULL)
  )
);
CREATE INDEX IF NOT EXISTS idx_source_regions_codes
  ON source_regions(province_code, regency_code, district_code, village_code);

CREATE TABLE IF NOT EXISTS source_categories (
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES categories(id),
  relation_type VARCHAR(24) NOT NULL DEFAULT 'supports'
    CHECK (relation_type IN ('supports','provides_service','publishes_data','handles_complaint')),
  PRIMARY KEY (source_id, category_id, relation_type)
);

CREATE TABLE IF NOT EXISTS source_problem_tags (
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  problem_tag_id UUID NOT NULL REFERENCES problem_tags(id),
  relation_type VARCHAR(20) NOT NULL DEFAULT 'supports'
    CHECK (relation_type IN ('supports','publishes_data','accepts_application','handles_complaint','provides_guidance')),
  PRIMARY KEY (source_id, problem_tag_id, relation_type)
);

CREATE TABLE IF NOT EXISTS source_registry_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id),
  actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  event_type VARCHAR(32) NOT NULL CHECK (event_type IN
    ('discovered','assessed','access_approved','access_restricted','access_denied','checked','marked_inactive','reactivated')),
  access_method VARCHAR(24),
  evidence_url TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_source_registry_events_source_date
  ON source_registry_events(source_id, created_at DESC);

-- 4. Evidence snapshots are append-only; existing evidence rows are snapshotted once.
ALTER TABLE source_evidence ADD COLUMN IF NOT EXISTS published_at TIMESTAMPTZ;
ALTER TABLE source_evidence ADD COLUMN IF NOT EXISTS modified_at TIMESTAMPTZ;
ALTER TABLE source_evidence ADD COLUMN IF NOT EXISTS mime_type VARCHAR(120);
ALTER TABLE source_evidence ADD COLUMN IF NOT EXISTS capture_method VARCHAR(24)
  CHECK (capture_method IS NULL OR capture_method IN ('official_api','open_dataset','rss','approved_web','manual_reference'));
ALTER TABLE source_evidence ADD COLUMN IF NOT EXISTS claim_key VARCHAR(80);
ALTER TABLE source_evidence ADD COLUMN IF NOT EXISTS reviewed_by UUID REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE source_evidence ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMPTZ;

CREATE TABLE IF NOT EXISTS source_evidence_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  evidence_id UUID NOT NULL REFERENCES source_evidence(id),
  version_number INTEGER NOT NULL CHECK (version_number > 0),
  source_url TEXT NOT NULL,
  document_title TEXT,
  content_hash VARCHAR(128) NOT NULL,
  storage_key TEXT,
  excerpt TEXT,
  mime_type VARCHAR(120),
  published_at TIMESTAMPTZ,
  modified_at TIMESTAMPTZ,
  capture_method VARCHAR(24) NOT NULL CHECK (capture_method IN ('official_api','open_dataset','rss','approved_web','manual_reference')),
  claim_key VARCHAR(80),
  review_status VARCHAR(40) NOT NULL CHECK (review_status IN ('pending','accepted','rejected')),
  reviewed_by UUID REFERENCES users(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMPTZ,
  captured_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (evidence_id, version_number)
);
CREATE INDEX IF NOT EXISTS idx_evidence_snapshots_evidence_date
  ON source_evidence_snapshots(evidence_id, captured_at DESC);

INSERT INTO source_evidence_snapshots(
  evidence_id, version_number, source_url, document_title, content_hash,
  storage_key, excerpt, mime_type, capture_method, claim_key,
  review_status, reviewed_by, reviewed_at, captured_at
)
SELECT e.id, 1, e.source_url, e.document_title, e.content_hash,
       e.storage_key, e.excerpt, e.mime_type,
       COALESCE(e.capture_method, 'manual_reference'), e.claim_key,
       e.review_status, e.reviewed_by, e.reviewed_at, e.captured_at
FROM source_evidence e
WHERE NOT EXISTS (
  SELECT 1 FROM source_evidence_snapshots s WHERE s.evidence_id = e.id AND s.version_number = 1
);

CREATE OR REPLACE FUNCTION prevent_evidence_snapshot_mutation()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'Evidence snapshots are append-only; create a new version instead';
END;
$$;
DROP TRIGGER IF EXISTS trg_evidence_snapshots_immutable ON source_evidence_snapshots;
CREATE TRIGGER trg_evidence_snapshots_immutable
BEFORE UPDATE OR DELETE ON source_evidence_snapshots
FOR EACH ROW EXECUTE FUNCTION prevent_evidence_snapshot_mutation();

-- Keep a versioned snapshot whenever the evidence projection is inserted or changed.
CREATE OR REPLACE FUNCTION snapshot_source_evidence()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  next_version INTEGER;
BEGIN
  SELECT COALESCE(MAX(version_number), 0) + 1 INTO next_version
  FROM source_evidence_snapshots WHERE evidence_id = NEW.id;
  INSERT INTO source_evidence_snapshots(
    evidence_id, version_number, source_url, document_title, content_hash,
    storage_key, excerpt, mime_type, published_at, modified_at, capture_method,
    claim_key, review_status, reviewed_by, reviewed_at, captured_at
  ) VALUES (
    NEW.id, next_version, NEW.source_url, NEW.document_title, NEW.content_hash,
    NEW.storage_key, NEW.excerpt, NEW.mime_type, NEW.published_at, NEW.modified_at,
    COALESCE(NEW.capture_method, 'manual_reference'), NEW.claim_key,
    NEW.review_status, NEW.reviewed_by, NEW.reviewed_at, NEW.captured_at
  );
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS trg_snapshot_source_evidence ON source_evidence;
CREATE TRIGGER trg_snapshot_source_evidence
AFTER INSERT OR UPDATE ON source_evidence
FOR EACH ROW EXECUTE FUNCTION snapshot_source_evidence();

-- 5. A publication approval is attached to a precise version.
ALTER TABLE opportunities ADD COLUMN IF NOT EXISTS next_review_at TIMESTAMPTZ;
ALTER TABLE opportunities ADD COLUMN IF NOT EXISTS withdrawn_at TIMESTAMPTZ;
ALTER TABLE opportunities ADD COLUMN IF NOT EXISTS withdrawal_reason TEXT;

CREATE TABLE IF NOT EXISTS publication_approvals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opportunity_id UUID NOT NULL REFERENCES opportunities(id),
  opportunity_version_id UUID NOT NULL REFERENCES opportunity_versions(id),
  approval_role VARCHAR(16) NOT NULL CHECK (approval_role IN ('verifier','publisher')),
  actor_user_id UUID NOT NULL REFERENCES users(id),
  decision VARCHAR(20) NOT NULL CHECK (decision IN ('approved','rejected','changes_requested')),
  evidence_set_hash VARCHAR(128) NOT NULL,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (opportunity_version_id, approval_role),
  UNIQUE (id, opportunity_id)
);
CREATE INDEX IF NOT EXISTS idx_publication_approvals_opportunity
  ON publication_approvals(opportunity_id, created_at DESC);

-- Approval evidence is pinned to immutable evidence snapshots, not mutable current rows.
CREATE TABLE IF NOT EXISTS publication_approval_evidence (
  publication_approval_id UUID NOT NULL REFERENCES publication_approvals(id),
  evidence_snapshot_id UUID NOT NULL REFERENCES source_evidence_snapshots(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (publication_approval_id, evidence_snapshot_id)
);
CREATE INDEX IF NOT EXISTS idx_publication_approval_evidence_snapshot
  ON publication_approval_evidence(evidence_snapshot_id);

CREATE OR REPLACE FUNCTION validate_publication_approval_evidence()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  target_opportunity_id UUID;
  evidence_opportunity_id UUID;
  snapshot_is_current BOOLEAN;
  snapshot_is_accepted BOOLEAN;
  source_is_trusted BOOLEAN;
BEGIN
  SELECT a.opportunity_id, e.opportunity_id,
    (ss.version_number = (SELECT MAX(ss2.version_number) FROM source_evidence_snapshots ss2 WHERE ss2.evidence_id = e.id)),
    ss.review_status = 'accepted', s.is_active AND s.trust_level IN ('A','B')
  INTO target_opportunity_id, evidence_opportunity_id, snapshot_is_current, snapshot_is_accepted, source_is_trusted
  FROM publication_approvals a
  JOIN source_evidence_snapshots ss ON ss.id = NEW.evidence_snapshot_id
  JOIN source_evidence e ON e.id = ss.evidence_id
  JOIN sources s ON s.id = e.source_id
  WHERE a.id = NEW.publication_approval_id;

  IF target_opportunity_id IS NULL THEN
    RAISE EXCEPTION 'Publication approval does not exist';
  END IF;
  IF evidence_opportunity_id IS NOT NULL AND evidence_opportunity_id <> target_opportunity_id THEN
    RAISE EXCEPTION 'Evidence belongs to a different opportunity';
  END IF;
  IF snapshot_is_current IS DISTINCT FROM TRUE OR snapshot_is_accepted IS DISTINCT FROM TRUE OR source_is_trusted IS DISTINCT FROM TRUE THEN
    RAISE EXCEPTION 'Approval evidence must be the latest accepted snapshot from an active A/B source';
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS trg_validate_publication_approval_evidence ON publication_approval_evidence;
CREATE TRIGGER trg_validate_publication_approval_evidence
BEFORE INSERT ON publication_approval_evidence
FOR EACH ROW EXECUTE FUNCTION validate_publication_approval_evidence();

CREATE OR REPLACE FUNCTION prevent_publication_approval_evidence_mutation()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'Approval evidence links are immutable; create a new opportunity version and approvals';
END;
$$;
DROP TRIGGER IF EXISTS trg_publication_approval_evidence_immutable ON publication_approval_evidence;
CREATE TRIGGER trg_publication_approval_evidence_immutable
BEFORE UPDATE OR DELETE ON publication_approval_evidence
FOR EACH ROW EXECUTE FUNCTION prevent_publication_approval_evidence_mutation();

CREATE TABLE IF NOT EXISTS opportunity_publication_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opportunity_id UUID NOT NULL REFERENCES opportunities(id),
  opportunity_version_id UUID REFERENCES opportunity_versions(id),
  actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  from_status VARCHAR(40),
  to_status VARCHAR(40) NOT NULL,
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_publication_events_opportunity_date
  ON opportunity_publication_events(opportunity_id, created_at DESC);

CREATE OR REPLACE FUNCTION validate_publication_approval()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM opportunity_versions v
    WHERE v.id = NEW.opportunity_version_id
      AND v.opportunity_id = NEW.opportunity_id
      AND v.id = (
        SELECT v2.id FROM opportunity_versions v2
        WHERE v2.opportunity_id = NEW.opportunity_id
        ORDER BY v2.version_number DESC LIMIT 1
      )
  ) THEN
    RAISE EXCEPTION 'Approval must reference the current opportunity version';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM user_roles ur JOIN roles r ON r.id = ur.role_id
    WHERE ur.user_id = NEW.actor_user_id AND r.slug = NEW.approval_role
  ) THEN
    RAISE EXCEPTION 'Actor does not have required role: %', NEW.approval_role;
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS trg_validate_publication_approval ON publication_approvals;
CREATE TRIGGER trg_validate_publication_approval
BEFORE INSERT OR UPDATE ON publication_approvals
FOR EACH ROW EXECUTE FUNCTION validate_publication_approval();

CREATE OR REPLACE FUNCTION prevent_publication_approval_mutation()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'Publication approvals are immutable; create a new opportunity version';
END;
$$;
DROP TRIGGER IF EXISTS trg_publication_approvals_immutable ON publication_approvals;
CREATE TRIGGER trg_publication_approvals_immutable
BEFORE UPDATE OR DELETE ON publication_approvals
FOR EACH ROW EXECUTE FUNCTION prevent_publication_approval_mutation();

CREATE OR REPLACE FUNCTION validate_opportunity_publication()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  latest_version_id UUID;
  verifier_actor UUID;
  publisher_actor UUID;
  evidence_set_json TEXT;
  expected_evidence_hash TEXT;
  verifier_evidence_hash TEXT;
  publisher_evidence_hash TEXT;
BEGIN
  IF NEW.publication_status = 'published' THEN
    IF NEW.verification_status <> 'verified' THEN
      RAISE EXCEPTION 'Only verified opportunities may be published';
    END IF;
    IF NEW.last_verified_at IS NULL OR NEW.next_review_at IS NULL OR NEW.next_review_at <= NOW() THEN
      RAISE EXCEPTION 'A current verification and future review deadline are required';
    END IF;
    IF NEW.closing_at IS NOT NULL AND NEW.closing_at < NOW() THEN
      RAISE EXCEPTION 'An opportunity past its closing date cannot be published as active';
    END IF;
    IF NOT EXISTS (
      SELECT 1 FROM publication_approvals a
      JOIN publication_approval_evidence pae ON pae.publication_approval_id = a.id
      JOIN source_evidence_snapshots ss ON ss.id = pae.evidence_snapshot_id
      JOIN source_evidence e ON e.id = ss.evidence_id
      JOIN sources s ON s.id = e.source_id
      WHERE a.opportunity_id = NEW.id
        AND a.approval_role IN ('verifier','publisher')
        AND a.decision = 'approved'
        AND (e.opportunity_id IS NULL OR e.opportunity_id = NEW.id)
        AND ss.review_status = 'accepted'
        AND ss.version_number = (
          SELECT MAX(ss2.version_number) FROM source_evidence_snapshots ss2 WHERE ss2.evidence_id = e.id
        )
        AND s.trust_level IN ('A','B') AND s.is_active = TRUE
    ) THEN
      RAISE EXCEPTION 'At least one approved link to a latest accepted snapshot from an active A/B source is required';
    END IF;

    SELECT v.id INTO latest_version_id
    FROM opportunity_versions v
    WHERE v.opportunity_id = NEW.id
    ORDER BY v.version_number DESC LIMIT 1;
    IF latest_version_id IS NULL THEN
      RAISE EXCEPTION 'An opportunity version snapshot is required before publication';
    END IF;

    SELECT a.actor_user_id INTO verifier_actor
    FROM publication_approvals a
    WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
      AND a.approval_role = 'verifier' AND a.decision = 'approved';
    SELECT a.actor_user_id INTO publisher_actor
    FROM publication_approvals a
    WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
      AND a.approval_role = 'publisher' AND a.decision = 'approved';
    IF verifier_actor IS NULL OR publisher_actor IS NULL THEN
      RAISE EXCEPTION 'Current version requires verifier and publisher approvals';
    END IF;
    IF NOT EXISTS (
      SELECT 1 FROM publication_approvals a
      JOIN publication_approval_evidence pae ON pae.publication_approval_id = a.id
      WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
        AND a.approval_role = 'verifier' AND a.decision = 'approved'
    ) OR NOT EXISTS (
      SELECT 1 FROM publication_approvals a
      JOIN publication_approval_evidence pae ON pae.publication_approval_id = a.id
      WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
        AND a.approval_role = 'publisher' AND a.decision = 'approved'
    ) THEN
      RAISE EXCEPTION 'Both current approvals must be explicitly linked to evidence snapshots';
    END IF;
    IF EXISTS (
      SELECT pae.evidence_snapshot_id
      FROM publication_approval_evidence pae
      JOIN publication_approvals a ON a.id = pae.publication_approval_id
      WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
        AND a.approval_role = 'verifier' AND a.decision = 'approved'
      EXCEPT
      SELECT pae.evidence_snapshot_id
      FROM publication_approval_evidence pae
      JOIN publication_approvals a ON a.id = pae.publication_approval_id
      WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
        AND a.approval_role = 'publisher' AND a.decision = 'approved'
    ) OR EXISTS (
      SELECT pae.evidence_snapshot_id
      FROM publication_approval_evidence pae
      JOIN publication_approvals a ON a.id = pae.publication_approval_id
      WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
        AND a.approval_role = 'publisher' AND a.decision = 'approved'
      EXCEPT
      SELECT pae.evidence_snapshot_id
      FROM publication_approval_evidence pae
      JOIN publication_approvals a ON a.id = pae.publication_approval_id
      WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
        AND a.approval_role = 'verifier' AND a.decision = 'approved'
    ) THEN
      RAISE EXCEPTION 'Verifier and publisher approvals must reference the same evidence set';
    END IF;
    SELECT jsonb_agg(jsonb_build_array(ss.id::text, ss.content_hash) ORDER BY ss.id)::text
    INTO evidence_set_json
    FROM publication_approval_evidence pae
    JOIN publication_approvals a ON a.id = pae.publication_approval_id
    JOIN source_evidence_snapshots ss ON ss.id = pae.evidence_snapshot_id
    WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
      AND a.approval_role = 'verifier' AND a.decision = 'approved';
    expected_evidence_hash := encode(sha256(convert_to(evidence_set_json, 'UTF8')), 'hex');

    SELECT a.evidence_set_hash INTO verifier_evidence_hash
    FROM publication_approvals a
    WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
      AND a.approval_role = 'verifier' AND a.decision = 'approved';
    SELECT a.evidence_set_hash INTO publisher_evidence_hash
    FROM publication_approvals a
    WHERE a.opportunity_id = NEW.id AND a.opportunity_version_id = latest_version_id
      AND a.approval_role = 'publisher' AND a.decision = 'approved';
    IF verifier_evidence_hash <> expected_evidence_hash OR publisher_evidence_hash <> expected_evidence_hash THEN
      RAISE EXCEPTION 'Approval evidence hash does not match the linked immutable evidence set';
    END IF;

    IF verifier_actor = publisher_actor THEN
      RAISE EXCEPTION 'Verifier and publisher must be different users';
    END IF;
  END IF;

  IF TG_OP = 'UPDATE' AND OLD.publication_status = 'published'
     AND NEW.publication_status = 'published'
     AND (NEW.title IS DISTINCT FROM OLD.title
       OR NEW.summary IS DISTINCT FROM OLD.summary
       OR NEW.description IS DISTINCT FROM OLD.description
       OR NEW.application_url IS DISTINCT FROM OLD.application_url
       OR NEW.opening_at IS DISTINCT FROM OLD.opening_at
       OR NEW.closing_at IS DISTINCT FROM OLD.closing_at
       OR NEW.verification_status IS DISTINCT FROM OLD.verification_status
       OR NEW.last_verified_at IS DISTINCT FROM OLD.last_verified_at
       OR NEW.next_review_at IS DISTINCT FROM OLD.next_review_at) THEN
    RAISE EXCEPTION 'Unpublish to pending_review, create a new version, and obtain fresh approvals before editing public content';
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS trg_validate_opportunity_publication ON opportunities;
CREATE TRIGGER trg_validate_opportunity_publication
BEFORE INSERT OR UPDATE ON opportunities
FOR EACH ROW EXECUTE FUNCTION validate_opportunity_publication();

CREATE OR REPLACE FUNCTION log_opportunity_publication_event()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  current_version_id UUID;
BEGIN
  IF TG_OP = 'INSERT' OR NEW.publication_status IS DISTINCT FROM OLD.publication_status THEN
    SELECT v.id INTO current_version_id FROM opportunity_versions v
    WHERE v.opportunity_id = NEW.id ORDER BY v.version_number DESC LIMIT 1;
    INSERT INTO opportunity_publication_events(
      opportunity_id, opportunity_version_id, from_status, to_status, reason
    ) VALUES (
      NEW.id, current_version_id,
      CASE WHEN TG_OP = 'INSERT' THEN NULL ELSE OLD.publication_status END,
      NEW.publication_status,
      CASE WHEN NEW.publication_status = 'withdrawn' THEN NEW.withdrawal_reason ELSE NULL END
    );
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS trg_log_opportunity_publication_event ON opportunities;
CREATE TRIGGER trg_log_opportunity_publication_event
AFTER INSERT OR UPDATE OF publication_status ON opportunities
FOR EACH ROW EXECUTE FUNCTION log_opportunity_publication_event();

COMMIT;
