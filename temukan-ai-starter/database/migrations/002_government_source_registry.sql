-- Government Source Registry v1
-- Apply after database/001_initial.sql. Safe to run once per migration ledger.

ALTER TABLE sources
  ADD COLUMN IF NOT EXISTS source_code VARCHAR(100),
  ADD COLUMN IF NOT EXISTS authority_level VARCHAR(20) NOT NULL DEFAULT 'unknown',
  ADD COLUMN IF NOT EXISTS verification_status VARCHAR(30) NOT NULL DEFAULT 'pending',
  ADD COLUMN IF NOT EXISTS access_method VARCHAR(30) NOT NULL DEFAULT 'manual',
  ADD COLUMN IF NOT EXISTS update_frequency VARCHAR(30) NOT NULL DEFAULT 'manual',
  ADD COLUMN IF NOT EXISTS last_verified_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS next_check_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS contact_url TEXT,
  ADD COLUMN IF NOT EXISTS notes TEXT,
  ADD COLUMN IF NOT EXISTS metadata JSONB NOT NULL DEFAULT '{}'::jsonb;

ALTER TABLE sources DROP CONSTRAINT IF EXISTS sources_authority_level_check;
ALTER TABLE sources ADD CONSTRAINT sources_authority_level_check
  CHECK (authority_level IN ('A','B','C','unknown'));
ALTER TABLE sources DROP CONSTRAINT IF EXISTS sources_verification_status_check;
ALTER TABLE sources ADD CONSTRAINT sources_verification_status_check
  CHECK (verification_status IN ('pending','verified','needs_review','rejected','inactive'));
ALTER TABLE sources DROP CONSTRAINT IF EXISTS sources_access_method_check;
ALTER TABLE sources ADD CONSTRAINT sources_access_method_check
  CHECK (access_method IN ('official_api','open_dataset','rss','public_web','manual','partner_feed'));
ALTER TABLE sources DROP CONSTRAINT IF EXISTS sources_update_frequency_check;
ALTER TABLE sources ADD CONSTRAINT sources_update_frequency_check
  CHECK (update_frequency IN ('realtime','daily','weekly','monthly','quarterly','manual'));
CREATE UNIQUE INDEX IF NOT EXISTS uq_sources_source_code ON sources(source_code) WHERE source_code IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_organizations_name_domain ON organizations(name, official_domain) WHERE official_domain IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_sources_registry_status ON sources(verification_status, is_active, authority_level);

CREATE TABLE IF NOT EXISTS source_endpoints (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  endpoint_code VARCHAR(100) NOT NULL,
  label VARCHAR(255) NOT NULL,
  endpoint_url TEXT NOT NULL,
  endpoint_type VARCHAR(30) NOT NULL CHECK (endpoint_type IN ('homepage','api','dataset','rss','program_listing','documentation','contact','terms')),
  access_method VARCHAR(30) NOT NULL CHECK (access_method IN ('official_api','open_dataset','rss','public_web','manual','partner_feed')),
  is_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  permission_status VARCHAR(30) NOT NULL DEFAULT 'pending' CHECK (permission_status IN ('pending','approved','restricted','denied','not_required')),
  terms_url TEXT,
  allowed_host VARCHAR(255),
  polling_interval_minutes INTEGER CHECK (polling_interval_minutes IS NULL OR polling_interval_minutes >= 60),
  max_response_bytes BIGINT NOT NULL DEFAULT 5000000 CHECK (max_response_bytes BETWEEN 1024 AND 50000000),
  expected_content_types TEXT[] NOT NULL DEFAULT ARRAY['text/html','application/json','application/xml','text/xml'],
  last_checked_at TIMESTAMPTZ,
  last_success_at TIMESTAMPTZ,
  last_http_status INTEGER,
  last_error TEXT,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(source_id, endpoint_code)
);
CREATE INDEX IF NOT EXISTS idx_source_endpoints_due ON source_endpoints(is_enabled, permission_status, last_checked_at);
CREATE INDEX IF NOT EXISTS idx_source_endpoints_source ON source_endpoints(source_id);

CREATE TABLE IF NOT EXISTS source_categories (
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  relevance VARCHAR(20) NOT NULL DEFAULT 'primary' CHECK (relevance IN ('primary','secondary','contextual')),
  PRIMARY KEY(source_id, category_id)
);

CREATE TABLE IF NOT EXISTS source_sync_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id),
  endpoint_id UUID REFERENCES source_endpoints(id),
  run_type VARCHAR(30) NOT NULL CHECK (run_type IN ('manual','scheduled','webhook','backfill')),
  status VARCHAR(30) NOT NULL CHECK (status IN ('queued','running','succeeded','partial','failed','skipped')),
  started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  finished_at TIMESTAMPTZ,
  http_status INTEGER,
  items_seen INTEGER NOT NULL DEFAULT 0,
  items_created INTEGER NOT NULL DEFAULT 0,
  items_updated INTEGER NOT NULL DEFAULT 0,
  error_code VARCHAR(100),
  error_message TEXT,
  metrics JSONB NOT NULL DEFAULT '{}'::jsonb
);
CREATE INDEX IF NOT EXISTS idx_source_sync_logs_source_time ON source_sync_logs(source_id, started_at DESC);

CREATE TABLE IF NOT EXISTS source_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id),
  endpoint_id UUID REFERENCES source_endpoints(id),
  external_id VARCHAR(255),
  canonical_url TEXT NOT NULL,
  title TEXT,
  record_type VARCHAR(50) NOT NULL DEFAULT 'unknown',
  published_at TIMESTAMPTZ,
  observed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  content_hash VARCHAR(128) NOT NULL,
  extracted_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  processing_status VARCHAR(30) NOT NULL DEFAULT 'pending_review'
    CHECK (processing_status IN ('pending_review','accepted','rejected','duplicate','error')),
  linked_opportunity_id UUID REFERENCES opportunities(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(source_id, canonical_url, content_hash)
);
CREATE INDEX IF NOT EXISTS idx_source_records_review ON source_records(processing_status, observed_at DESC);
CREATE INDEX IF NOT EXISTS idx_source_records_source ON source_records(source_id, observed_at DESC);

-- Seed categories and government organizations/sources. Endpoints remain disabled until reviewed.
WITH seed AS (
 SELECT * FROM (VALUES
 ('OSS','Sistem OSS','oss.go.id','https://oss.go.id/','public_web','weekly','Perizinan berusaha berbasis risiko dan NIB.','usaha,bisnis'),
 ('KUR_EKON','Kredit Usaha Rakyat','ekon.go.id','https://kur.ekon.go.id/','public_web','weekly','Informasi kebijakan dan skema KUR.','usaha,bisnis,pengelolaan-keuangan'),
 ('SDI','Satu Data Indonesia','data.go.id','https://data.go.id/','open_dataset','weekly','Katalog data terbuka pemerintah pusat dan daerah.','usaha,pendidikan,pekerjaan,pertanian,rumah,pengelolaan-keuangan'),
 ('BPS','Badan Pusat Statistik','bps.go.id','https://www.bps.go.id/','open_dataset','monthly','Statistik resmi sosial, ekonomi, tenaga kerja, dan wilayah.','usaha,pendidikan,pekerjaan,bisnis,pertanian,rumah,pengelolaan-keuangan'),
 ('KEMNAKER_SKILLHUB','Kemnaker Skillhub','kemnaker.go.id','https://skillhub.kemnaker.go.id/','public_web','weekly','Informasi pelatihan vokasi.','pendidikan,pekerjaan,usaha'),
 ('KEMNAKER_KARIRHUB','Kemnaker Karirhub','kemnaker.go.id','https://karirhub.kemnaker.go.id/','public_web','daily','Informasi lowongan dan layanan karier.','pekerjaan'),
 ('PIP_DIKDASMEN','Program Indonesia Pintar','kemendikdasmen.go.id','https://pip.kemendikdasmen.go.id/','public_web','weekly','Informasi program bantuan pendidikan; pengecekan individu tetap di kanal resmi.','pendidikan,pengelolaan-keuangan'),
 ('KIP_KULIAH','KIP Kuliah','kemdiktisaintek.go.id','https://kip-kuliah.kemdiktisaintek.go.id/','public_web','weekly','Informasi bantuan pendidikan tinggi.','pendidikan'),
 ('BEASISWA_KMD','Beasiswa Kemdiktisaintek','kemdiktisaintek.go.id','https://beasiswa.kemdiktisaintek.go.id/','public_web','weekly','Informasi program beasiswa pendidikan tinggi.','pendidikan'),
 ('PDDIKTI','Pangkalan Data Pendidikan Tinggi','kemdiktisaintek.go.id','https://pddikti.kemdiktisaintek.go.id/','public_web','monthly','Referensi institusi dan data pendidikan tinggi.','pendidikan,pekerjaan'),
 ('BPHN','Badan Pembinaan Hukum Nasional','bphn.go.id','https://bphn.go.id/','public_web','monthly','Informasi bantuan hukum dan organisasi bantuan hukum.','hukum'),
 ('JDIHN','Jaringan Dokumentasi dan Informasi Hukum Nasional','jdihn.go.id','https://jdihn.go.id/','open_dataset','weekly','Dokumentasi dan informasi hukum.','hukum,bisnis,usaha'),
 ('PERATURAN','Portal Peraturan Perundang-undangan','peraturan.go.id','https://peraturan.go.id/','public_web','weekly','Referensi peraturan perundang-undangan.','hukum,bisnis,usaha'),
 ('KEMTAN','Kementerian Pertanian','pertanian.go.id','https://pertanian.go.id/','public_web','weekly','Program, kebijakan, dan informasi sektor pertanian.','pertanian,usaha,bisnis'),
 ('CYBEX','Cyber Extension Pertanian','pertanian.go.id','https://cybex.pertanian.go.id/','public_web','weekly','Materi penyuluhan dan teknologi pertanian.','pertanian'),
 ('BMKG','Badan Meteorologi Klimatologi dan Geofisika','bmkg.go.id','https://www.bmkg.go.id/','public_web','daily','Informasi cuaca dan iklim; gunakan API resmi jika tersedia dan diizinkan.','pertanian,rumah'),
 ('BAPANAS','Badan Pangan Nasional','badanpangan.go.id','https://badanpangan.go.id/','public_web','weekly','Informasi kebijakan dan kondisi pangan.','pertanian,usaha,bisnis,pengelolaan-keuangan'),
 ('KARANTINA','Badan Karantina Indonesia','karantinaindonesia.go.id','https://karantinaindonesia.go.id/','public_web','monthly','Persyaratan karantina komoditas.','pertanian,bisnis'),
 ('LKPP_DATA','Satu Data Pengadaan LKPP','data.lkpp.go.id','https://data.lkpp.go.id/','open_dataset','weekly','Dataset pengadaan pemerintah dan CKAN API.','usaha,bisnis'),
 ('INAPROC','INAPROC','inaproc.id','https://inaproc.id/','public_web','daily','Ekosistem pengadaan barang/jasa pemerintah.','usaha,bisnis'),
 ('SIRUP','SiRUP LKPP','inaproc.id','https://sirup.inaproc.id/sirup/','public_web','daily','Rencana umum pengadaan; cek peluang paket dan jadwal pada portal.','usaha,bisnis'),
 ('KATALOG_INAPROC','Katalog Elektronik INAPROC','inaproc.id','https://katalog.inaproc.id/','public_web','weekly','Katalog produk untuk pengadaan pemerintah.','usaha,bisnis'),
 ('RUMAH_GO_ID','Ekosistem Digital Perumahan Nasional','rumah.go.id','https://rumah.go.id/','public_web','weekly','Informasi dan pencarian perumahan.','rumah'),
 ('TAPERA','BP Tapera','tapera.go.id','https://www.tapera.go.id/','public_web','monthly','Informasi program dan kebijakan pembiayaan perumahan.','rumah,pengelolaan-keuangan'),
 ('OJK','Otoritas Jasa Keuangan','ojk.go.id','https://www.ojk.go.id/','public_web','weekly','Regulasi, edukasi, dan perlindungan konsumen jasa keuangan.','pengelolaan-keuangan,bisnis'),
 ('SIKAPIUANGMU','Sikapi Uangmu OJK','ojk.go.id','https://sikapiuangmu.ojk.go.id/','public_web','monthly','Literasi dan edukasi keuangan.','pengelolaan-keuangan'),
 ('BI','Bank Indonesia','bi.go.id','https://www.bi.go.id/','public_web','weekly','Informasi sistem pembayaran dan kebijakan Bank Indonesia.','pengelolaan-keuangan,bisnis'),
 ('BPJSKES','BPJS Kesehatan','bpjs-kesehatan.go.id','https://www.bpjs-kesehatan.go.id/','public_web','monthly','Informasi program JKN dan layanan peserta.','rumah,pengelolaan-keuangan'),
 ('PERLINSOS','Portal Perlinsos','kemensos.go.id','https://perlinsos.kemensos.go.id/','public_web','weekly','Informasi program perlindungan sosial; bukan sumber data penerima untuk scraping.','pengelolaan-keuangan,rumah'),
 ('CEKBANSOS','Cek Bansos','kemensos.go.id','https://cekbansos.kemensos.go.id/','manual','monthly','Kanal pengecekan individual. Jangan scrape data penerima atau meminta NIK untuk pencarian umum.','pengelolaan-keuangan'),
 ('LAPOR','SP4N-LAPOR!','lapor.go.id','https://www.lapor.go.id/','public_web','monthly','Kanal pengaduan pelayanan publik.','hukum,rumah'),
 ('JABAR_DATA','Satu Data Jawa Barat','jabarprov.go.id','https://opendata.jabarprov.go.id/','open_dataset','weekly','Dataset pemerintah Provinsi Jawa Barat; validasi endpoint portal sebelum sinkronisasi.','usaha,pendidikan,pekerjaan,pertanian,rumah,pengelolaan-keuangan'),
 ('PEMKOT_BANJAR','Pemerintah Kota Banjar','banjarkota.go.id','https://banjarkota.go.id/','public_web','weekly','Pengumuman dan program pemerintah daerah.','usaha,pendidikan,pekerjaan,pertanian,rumah,hukum')
 ) AS t(code, org_name, domain, url, method, frequency, notes, category_slugs)
)
INSERT INTO organizations(name, organization_type, official_domain, verification_status)
SELECT DISTINCT org_name, 'government', domain, 'pending' FROM seed
ON CONFLICT DO NOTHING;

WITH seed AS (
 SELECT * FROM (VALUES
 ('OSS','Sistem OSS','oss.go.id','https://oss.go.id/','public_web','weekly','Perizinan berusaha berbasis risiko dan NIB.','usaha,bisnis'),
 ('KUR_EKON','Kredit Usaha Rakyat','ekon.go.id','https://kur.ekon.go.id/','public_web','weekly','Informasi kebijakan dan skema KUR.','usaha,bisnis,pengelolaan-keuangan'),
 ('SDI','Satu Data Indonesia','data.go.id','https://data.go.id/','open_dataset','weekly','Katalog data terbuka pemerintah pusat dan daerah.','usaha,pendidikan,pekerjaan,pertanian,rumah,pengelolaan-keuangan'),
 ('BPS','Badan Pusat Statistik','bps.go.id','https://www.bps.go.id/','open_dataset','monthly','Statistik resmi sosial, ekonomi, tenaga kerja, dan wilayah.','usaha,pendidikan,pekerjaan,bisnis,pertanian,rumah,pengelolaan-keuangan'),
 ('KEMNAKER_SKILLHUB','Kemnaker Skillhub','kemnaker.go.id','https://skillhub.kemnaker.go.id/','public_web','weekly','Informasi pelatihan vokasi.','pendidikan,pekerjaan,usaha'),
 ('KEMNAKER_KARIRHUB','Kemnaker Karirhub','kemnaker.go.id','https://karirhub.kemnaker.go.id/','public_web','daily','Informasi lowongan dan layanan karier.','pekerjaan'),
 ('PIP_DIKDASMEN','Program Indonesia Pintar','kemendikdasmen.go.id','https://pip.kemendikdasmen.go.id/','public_web','weekly','Informasi program bantuan pendidikan; pengecekan individu tetap di kanal resmi.','pendidikan,pengelolaan-keuangan'),
 ('KIP_KULIAH','KIP Kuliah','kemdiktisaintek.go.id','https://kip-kuliah.kemdiktisaintek.go.id/','public_web','weekly','Informasi bantuan pendidikan tinggi.','pendidikan'),
 ('BEASISWA_KMD','Beasiswa Kemdiktisaintek','kemdiktisaintek.go.id','https://beasiswa.kemdiktisaintek.go.id/','public_web','weekly','Informasi program beasiswa pendidikan tinggi.','pendidikan'),
 ('PDDIKTI','Pangkalan Data Pendidikan Tinggi','kemdiktisaintek.go.id','https://pddikti.kemdiktisaintek.go.id/','public_web','monthly','Referensi institusi dan data pendidikan tinggi.','pendidikan,pekerjaan'),
 ('BPHN','Badan Pembinaan Hukum Nasional','bphn.go.id','https://bphn.go.id/','public_web','monthly','Informasi bantuan hukum dan organisasi bantuan hukum.','hukum'),
 ('JDIHN','Jaringan Dokumentasi dan Informasi Hukum Nasional','jdihn.go.id','https://jdihn.go.id/','open_dataset','weekly','Dokumentasi dan informasi hukum.','hukum,bisnis,usaha'),
 ('PERATURAN','Portal Peraturan Perundang-undangan','peraturan.go.id','https://peraturan.go.id/','public_web','weekly','Referensi peraturan perundang-undangan.','hukum,bisnis,usaha'),
 ('KEMTAN','Kementerian Pertanian','pertanian.go.id','https://pertanian.go.id/','public_web','weekly','Program, kebijakan, dan informasi sektor pertanian.','pertanian,usaha,bisnis'),
 ('CYBEX','Cyber Extension Pertanian','pertanian.go.id','https://cybex.pertanian.go.id/','public_web','weekly','Materi penyuluhan dan teknologi pertanian.','pertanian'),
 ('BMKG','Badan Meteorologi Klimatologi dan Geofisika','bmkg.go.id','https://www.bmkg.go.id/','public_web','daily','Informasi cuaca dan iklim; gunakan API resmi jika tersedia dan diizinkan.','pertanian,rumah'),
 ('BAPANAS','Badan Pangan Nasional','badanpangan.go.id','https://badanpangan.go.id/','public_web','weekly','Informasi kebijakan dan kondisi pangan.','pertanian,usaha,bisnis,pengelolaan-keuangan'),
 ('KARANTINA','Badan Karantina Indonesia','karantinaindonesia.go.id','https://karantinaindonesia.go.id/','public_web','monthly','Persyaratan karantina komoditas.','pertanian,bisnis'),
 ('LKPP_DATA','Satu Data Pengadaan LKPP','data.lkpp.go.id','https://data.lkpp.go.id/','open_dataset','weekly','Dataset pengadaan pemerintah dan CKAN API.','usaha,bisnis'),
 ('INAPROC','INAPROC','inaproc.id','https://inaproc.id/','public_web','daily','Ekosistem pengadaan barang/jasa pemerintah.','usaha,bisnis'),
 ('SIRUP','SiRUP LKPP','inaproc.id','https://sirup.inaproc.id/sirup/','public_web','daily','Rencana umum pengadaan; cek peluang paket dan jadwal pada portal.','usaha,bisnis'),
 ('KATALOG_INAPROC','Katalog Elektronik INAPROC','inaproc.id','https://katalog.inaproc.id/','public_web','weekly','Katalog produk untuk pengadaan pemerintah.','usaha,bisnis'),
 ('RUMAH_GO_ID','Ekosistem Digital Perumahan Nasional','rumah.go.id','https://rumah.go.id/','public_web','weekly','Informasi dan pencarian perumahan.','rumah'),
 ('TAPERA','BP Tapera','tapera.go.id','https://www.tapera.go.id/','public_web','monthly','Informasi program dan kebijakan pembiayaan perumahan.','rumah,pengelolaan-keuangan'),
 ('OJK','Otoritas Jasa Keuangan','ojk.go.id','https://www.ojk.go.id/','public_web','weekly','Regulasi, edukasi, dan perlindungan konsumen jasa keuangan.','pengelolaan-keuangan,bisnis'),
 ('SIKAPIUANGMU','Sikapi Uangmu OJK','ojk.go.id','https://sikapiuangmu.ojk.go.id/','public_web','monthly','Literasi dan edukasi keuangan.','pengelolaan-keuangan'),
 ('BI','Bank Indonesia','bi.go.id','https://www.bi.go.id/','public_web','weekly','Informasi sistem pembayaran dan kebijakan Bank Indonesia.','pengelolaan-keuangan,bisnis'),
 ('BPJSKES','BPJS Kesehatan','bpjs-kesehatan.go.id','https://www.bpjs-kesehatan.go.id/','public_web','monthly','Informasi program JKN dan layanan peserta.','rumah,pengelolaan-keuangan'),
 ('PERLINSOS','Portal Perlinsos','kemensos.go.id','https://perlinsos.kemensos.go.id/','public_web','weekly','Informasi program perlindungan sosial; bukan sumber data penerima untuk scraping.','pengelolaan-keuangan,rumah'),
 ('CEKBANSOS','Cek Bansos','kemensos.go.id','https://cekbansos.kemensos.go.id/','manual','monthly','Kanal pengecekan individual. Jangan scrape data penerima atau meminta NIK untuk pencarian umum.','pengelolaan-keuangan'),
 ('LAPOR','SP4N-LAPOR!','lapor.go.id','https://www.lapor.go.id/','public_web','monthly','Kanal pengaduan pelayanan publik.','hukum,rumah'),
 ('JABAR_DATA','Satu Data Jawa Barat','jabarprov.go.id','https://opendata.jabarprov.go.id/','open_dataset','weekly','Dataset pemerintah Provinsi Jawa Barat; validasi endpoint portal sebelum sinkronisasi.','usaha,pendidikan,pekerjaan,pertanian,rumah,pengelolaan-keuangan'),
 ('PEMKOT_BANJAR','Pemerintah Kota Banjar','banjarkota.go.id','https://banjarkota.go.id/','public_web','weekly','Pengumuman dan program pemerintah daerah.','usaha,pendidikan,pekerjaan,pertanian,rumah,hukum')
 ) AS t(code, org_name, domain, url, method, frequency, notes, category_slugs)
)
INSERT INTO sources(organization_id, source_code, name, base_url, source_type, trust_level, access_permission_status,
 authority_level, verification_status, access_method, update_frequency, notes, is_active)
SELECT o.id, s.code, s.org_name, s.url,
 CASE s.method WHEN 'open_dataset' THEN 'open_dataset' WHEN 'official_api' THEN 'official_api' WHEN 'rss' THEN 'rss' ELSE 'approved_web' END,
 'A', 'pending', 'A', 'pending', s.method, s.frequency, s.notes, TRUE
FROM seed s JOIN organizations o ON o.official_domain=s.domain AND o.name=s.org_name
ON CONFLICT DO NOTHING;

WITH seed AS (
 SELECT * FROM (VALUES
 ('OSS','https://oss.go.id/','homepage','public_web'),('KUR_EKON','https://kur.ekon.go.id/','homepage','public_web'),
 ('SDI','https://data.go.id/','homepage','open_dataset'),('BPS','https://www.bps.go.id/','homepage','open_dataset'),
 ('KEMNAKER_SKILLHUB','https://skillhub.kemnaker.go.id/','homepage','public_web'),('KEMNAKER_KARIRHUB','https://karirhub.kemnaker.go.id/','homepage','public_web'),
 ('PIP_DIKDASMEN','https://pip.kemendikdasmen.go.id/','homepage','public_web'),('KIP_KULIAH','https://kip-kuliah.kemdiktisaintek.go.id/','homepage','public_web'),
 ('BEASISWA_KMD','https://beasiswa.kemdiktisaintek.go.id/','homepage','public_web'),('PDDIKTI','https://pddikti.kemdiktisaintek.go.id/','homepage','public_web'),
 ('BPHN','https://bphn.go.id/','homepage','public_web'),('JDIHN','https://jdihn.go.id/','homepage','open_dataset'),
 ('PERATURAN','https://peraturan.go.id/','homepage','public_web'),('KEMTAN','https://pertanian.go.id/','homepage','public_web'),
 ('CYBEX','https://cybex.pertanian.go.id/','homepage','public_web'),('BMKG','https://www.bmkg.go.id/','homepage','public_web'),
 ('BAPANAS','https://badanpangan.go.id/','homepage','public_web'),('KARANTINA','https://karantinaindonesia.go.id/','homepage','public_web'),
 ('LKPP_DATA','https://data.lkpp.go.id/','homepage','open_dataset'),('INAPROC','https://inaproc.id/','homepage','public_web'),
 ('SIRUP','https://sirup.inaproc.id/sirup/','homepage','public_web'),('KATALOG_INAPROC','https://katalog.inaproc.id/','homepage','public_web'),
 ('RUMAH_GO_ID','https://rumah.go.id/','homepage','public_web'),('TAPERA','https://www.tapera.go.id/','homepage','public_web'),
 ('OJK','https://www.ojk.go.id/','homepage','public_web'),('SIKAPIUANGMU','https://sikapiuangmu.ojk.go.id/','homepage','public_web'),
 ('BI','https://www.bi.go.id/','homepage','public_web'),('BPJSKES','https://www.bpjs-kesehatan.go.id/','homepage','public_web'),
 ('PERLINSOS','https://perlinsos.kemensos.go.id/','homepage','public_web'),('CEKBANSOS','https://cekbansos.kemensos.go.id/','homepage','manual'),
 ('LAPOR','https://www.lapor.go.id/','homepage','public_web'),('JABAR_DATA','https://opendata.jabarprov.go.id/','homepage','open_dataset'),
 ('PEMKOT_BANJAR','https://banjarkota.go.id/','homepage','public_web')
 ) AS t(code,url,etype,method)
)
INSERT INTO source_endpoints(source_id, endpoint_code, label, endpoint_url, endpoint_type, access_method, allowed_host, is_enabled, permission_status)
SELECT s.id, 'HOME', 'Homepage resmi', seed.url, seed.etype, seed.method,
 split_part(split_part(seed.url,'://',2),'/',1), FALSE,
 CASE WHEN seed.method='manual' THEN 'not_required' ELSE 'pending' END
FROM seed JOIN sources s ON s.source_code=seed.code
ON CONFLICT(source_id,endpoint_code) DO NOTHING;

WITH map AS (
 SELECT s.id AS source_id, unnest(string_to_array(x.category_slugs,',')) AS slug
 FROM sources s JOIN (VALUES
 ('OSS','usaha,bisnis'),('KUR_EKON','usaha,bisnis,pengelolaan-keuangan'),('SDI','usaha,pendidikan,pekerjaan,pertanian,rumah,pengelolaan-keuangan'),
 ('BPS','usaha,pendidikan,pekerjaan,bisnis,pertanian,rumah,pengelolaan-keuangan'),('KEMNAKER_SKILLHUB','pendidikan,pekerjaan,usaha'),('KEMNAKER_KARIRHUB','pekerjaan'),
 ('PIP_DIKDASMEN','pendidikan,pengelolaan-keuangan'),('KIP_KULIAH','pendidikan'),('BEASISWA_KMD','pendidikan'),('PDDIKTI','pendidikan,pekerjaan'),
 ('BPHN','hukum'),('JDIHN','hukum,bisnis,usaha'),('PERATURAN','hukum,bisnis,usaha'),('KEMTAN','pertanian,usaha,bisnis'),('CYBEX','pertanian'),
 ('BMKG','pertanian,rumah'),('BAPANAS','pertanian,usaha,bisnis,pengelolaan-keuangan'),('KARANTINA','pertanian,bisnis'),('LKPP_DATA','usaha,bisnis'),
 ('INAPROC','usaha,bisnis'),('SIRUP','usaha,bisnis'),('KATALOG_INAPROC','usaha,bisnis'),('RUMAH_GO_ID','rumah'),('TAPERA','rumah,pengelolaan-keuangan'),
 ('OJK','pengelolaan-keuangan,bisnis'),('SIKAPIUANGMU','pengelolaan-keuangan'),('BI','pengelolaan-keuangan,bisnis'),('BPJSKES','rumah,pengelolaan-keuangan'),
 ('PERLINSOS','pengelolaan-keuangan,rumah'),('CEKBANSOS','pengelolaan-keuangan'),('LAPOR','hukum,rumah'),('JABAR_DATA','usaha,pendidikan,pekerjaan,pertanian,rumah,pengelolaan-keuangan'),
 ('PEMKOT_BANJAR','usaha,pendidikan,pekerjaan,pertanian,rumah,hukum')
 ) AS x(code,category_slugs) ON x.code=s.source_code
)
INSERT INTO source_categories(source_id,category_id)
SELECT map.source_id,c.id FROM map JOIN categories c ON c.slug=map.slug
ON CONFLICT DO NOTHING;
