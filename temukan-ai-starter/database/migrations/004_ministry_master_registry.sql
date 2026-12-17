-- TEMUKAN AI: complete ministry master registry (49 ministries).
-- Apply after 003_government_source_registry_v2.sql. Additive and idempotent.
-- Directory basis: Setkab official Cabinet profile, accessed 2026-12-17.
-- All homepage endpoints are disabled; permissions and verification remain pending.
BEGIN;

CREATE TABLE IF NOT EXISTS government_ministries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ministry_code VARCHAR(100) NOT NULL UNIQUE,
  official_name VARCHAR(255) NOT NULL,
  government_type VARCHAR(30) NOT NULL CHECK (government_type IN ('coordinating','ministry')),
  official_portal TEXT NOT NULL,
  official_domain VARCHAR(255) NOT NULL,
  source_id UUID NOT NULL REFERENCES sources(id),
  verification_status VARCHAR(30) NOT NULL DEFAULT 'pending'
    CHECK (verification_status IN ('pending','verified','needs_review','rejected','inactive')),
  directory_reference TEXT NOT NULL,
  last_reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ministry_related_sources (
  ministry_id UUID NOT NULL REFERENCES government_ministries(id) ON DELETE CASCADE,
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  relation_type VARCHAR(40) NOT NULL DEFAULT 'service_portal',
  PRIMARY KEY(ministry_id, source_id)
);

CREATE TEMP TABLE ministry_seed (
  code VARCHAR(100), official_name VARCHAR(255), government_type VARCHAR(30),
  domain VARCHAR(255), portal TEXT, category_slugs TEXT, related_codes TEXT
) ON COMMIT DROP;

INSERT INTO ministry_seed(code,official_name,government_type,domain,portal,category_slugs,related_codes) VALUES
('KEMENKO_POLKAM','Kementerian Koordinator Bidang Politik dan Keamanan','coordinating','polkam.go.id','https://polkam.go.id/','hukum,pekerjaan',''),
('KEMENKO_KUMHAM_IMIPAS','Kementerian Koordinator Bidang Hukum, Hak Asasi Manusia, Imigrasi, dan Pemasyarakatan','coordinating','kumham-imipas.go.id','https://kumham-imipas.go.id/','hukum',''),
('KEMENKO_EKON','Kementerian Koordinator Bidang Perekonomian','coordinating','ekon.go.id','https://www.ekon.go.id/','usaha,bisnis,pengelolaan-keuangan','KUR_EKON'),
('KEMENKO_PMK','Kementerian Koordinator Bidang Pembangunan Manusia dan Kebudayaan','coordinating','kemenkopmk.go.id','https://www.kemenkopmk.go.id/','pendidikan,pekerjaan,rumah',''),
('KEMENKO_INFRA','Kementerian Koordinator Bidang Infrastruktur dan Pembangunan Kewilayahan','coordinating','kemenkoinfra.go.id','https://kemenkoinfra.go.id/','rumah,pertanian,usaha',''),
('KEMENKO_PEMBERDAYAAN','Kementerian Koordinator Bidang Pemberdayaan Masyarakat','coordinating','pemberdayaan.go.id','https://pemberdayaan.go.id/','usaha,pendidikan,pekerjaan',''),
('KEMENKO_PANGAN','Kementerian Koordinator Bidang Pangan','coordinating','kemenkopangan.go.id','https://kemenkopangan.go.id/','pertanian,usaha,bisnis','BAPANAS'),
('SETNEG','Kementerian Sekretariat Negara','ministry','setneg.go.id','https://www.setneg.go.id/','hukum,pendidikan',''),
('KEMENDAGRI','Kementerian Dalam Negeri','ministry','kemendagri.go.id','https://www.kemendagri.go.id/','hukum,rumah,usaha','DUKCAPIL'),
('KEMLU','Kementerian Luar Negeri','ministry','kemlu.go.id','https://www.kemlu.go.id/','pekerjaan,pendidikan,hukum',''),
('KEMHAN','Kementerian Pertahanan','ministry','kemhan.go.id','https://www.kemhan.go.id/','pekerjaan,pendidikan',''),
('KEMENAG','Kementerian Agama','ministry','kemenag.go.id','https://kemenag.go.id/','pendidikan,usaha',''),
('KEMENKUM','Kementerian Hukum','ministry','kemenkum.go.id','https://www.kemenkum.go.id/','hukum,usaha,bisnis','BPHN,JDIHN,PERATURAN'),
('KEMENHAM','Kementerian Hak Asasi Manusia','ministry','kemenham.go.id','https://kemenham.go.id/','hukum','KOMNASHAM'),
('KEMENIMIPAS','Kementerian Imigrasi dan Pemasyarakatan','ministry','kemenimipas.go.id','https://kemenimipas.go.id/','pekerjaan,hukum',''),
('KEMENKEU','Kementerian Keuangan','ministry','kemenkeu.go.id','https://www.kemenkeu.go.id/','usaha,bisnis,pengelolaan-keuangan','DJP'),
('KEMENDIKDASMEN','Kementerian Pendidikan Dasar dan Menengah','ministry','kemendikdasmen.go.id','https://kemendikdasmen.go.id/','pendidikan','PIP_DIKDASMEN'),
('KEMDIKTISAINTEK','Kementerian Pendidikan Tinggi, Sains, dan Teknologi','ministry','kemdiktisaintek.go.id','https://kemdiktisaintek.go.id/','pendidikan,pekerjaan,usaha','KIP_KULIAH,BEASISWA_KMD,PDDIKTI'),
('KEMENBUD','Kementerian Kebudayaan','ministry','kemenbud.go.id','https://www.kemenbud.go.id/','pendidikan,usaha',''),
('KEMENKES','Kementerian Kesehatan','ministry','kemkes.go.id','https://kemkes.go.id/','rumah','SATUSEHAT'),
('KEMENSOS','Kementerian Sosial','ministry','kemensos.go.id','https://kemensos.go.id/','rumah,pengelolaan-keuangan','PERLINSOS,CEKBANSOS'),
('KEMNAKER','Kementerian Ketenagakerjaan','ministry','kemnaker.go.id','https://kemnaker.go.id/','pekerjaan,pendidikan,usaha','KEMNAKER_SKILLHUB,KEMNAKER_KARIRHUB'),
('KP2MI','Kementerian Pelindungan Pekerja Migran Indonesia','ministry','kp2mi.go.id','https://kp2mi.go.id/','pekerjaan,hukum',''),
('KEMENPERIN','Kementerian Perindustrian','ministry','kemenperin.go.id','https://www.kemenperin.go.id/','usaha,bisnis,pekerjaan',''),
('KEMENDAG','Kementerian Perdagangan','ministry','kemendag.go.id','https://www.kemendag.go.id/','usaha,bisnis',''),
('ESDM','Kementerian Energi dan Sumber Daya Mineral','ministry','esdm.go.id','https://www.esdm.go.id/','usaha,bisnis,rumah',''),
('PU','Kementerian Pekerjaan Umum','ministry','pu.go.id','https://pu.go.id/','rumah,usaha',''),
('PKP','Kementerian Perumahan dan Kawasan Permukiman','ministry','pkp.go.id','https://pkp.go.id/','rumah','RUMAH_GO_ID'),
('KEMENDESA','Kementerian Desa dan Pembangunan Daerah Tertinggal','ministry','kemendesa.go.id','https://www.kemendesa.go.id/','usaha,pertanian,pendidikan',''),
('TRANSMIGRASI','Kementerian Transmigrasi','ministry','transmigrasi.go.id','https://www.transmigrasi.go.id/','pekerjaan,usaha,rumah',''),
('KEMENHUB','Kementerian Perhubungan','ministry','dephub.go.id','https://www.dephub.go.id/','pekerjaan,usaha,bisnis',''),
('KOMDIGI','Kementerian Komunikasi dan Digital','ministry','komdigi.go.id','https://www.komdigi.go.id/','pendidikan,usaha,bisnis','DOMAIN_GO_ID'),
('KEMTAN','Kementerian Pertanian','ministry','pertanian.go.id','https://pertanian.go.id/','pertanian,usaha,bisnis','CYBEX'),
('KEHUTANAN','Kementerian Kehutanan','ministry','kehutanan.go.id','https://www.kehutanan.go.id/','pertanian,usaha',''),
('KKP','Kementerian Kelautan dan Perikanan','ministry','kkp.go.id','https://kkp.go.id/','pertanian,usaha,bisnis',''),
('ATR_BPN','Kementerian Agraria dan Tata Ruang/Badan Pertanahan Nasional','ministry','atrbpn.go.id','https://www.atrbpn.go.id/','rumah,usaha,hukum',''),
('BAPPENAS','Kementerian Perencanaan Pembangunan Nasional/Bappenas','ministry','bappenas.go.id','https://www.bappenas.go.id/','usaha,pendidikan,pekerjaan,pertanian,rumah','SDI'),
('PANRB','Kementerian Pendayagunaan Aparatur Negara dan Reformasi Birokrasi','ministry','menpan.go.id','https://www.menpan.go.id/','pekerjaan,hukum',''),
('BUMN','Kementerian Badan Usaha Milik Negara','ministry','bumn.go.id','https://www.bumn.go.id/','pekerjaan,usaha,bisnis',''),
('KEMENDUKBANGGA','Kementerian Kependudukan dan Pembangunan Keluarga/BKKBN','ministry','bkkbn.go.id','https://www.bkkbn.go.id/','rumah,pendidikan',''),
('KLH','Kementerian Lingkungan Hidup/Badan Pengendalian Lingkungan Hidup','ministry','kemenlh.go.id','https://www.kemenlh.go.id/','pertanian,usaha,rumah',''),
('BKPM','Kementerian Investasi dan Hilirisasi/Badan Koordinasi Penanaman Modal','ministry','bkpm.go.id','https://www.bkpm.go.id/','usaha,bisnis','OSS'),
('KEMENKOP','Kementerian Koperasi','ministry','kop.go.id','https://kop.go.id/','usaha,bisnis',''),
('KEMENUMKM','Kementerian Usaha Mikro, Kecil, dan Menengah','ministry','umkm.go.id','https://umkm.go.id/','usaha,bisnis',''),
('KEMENPAR','Kementerian Pariwisata','ministry','kemenpar.go.id','https://kemenpar.go.id/','usaha,bisnis,pekerjaan',''),
('EKRAF','Kementerian Ekonomi Kreatif/Badan Ekonomi Kreatif','ministry','ekraf.go.id','https://ekraf.go.id/','usaha,bisnis,pekerjaan',''),
('KEMENPPPA','Kementerian Pemberdayaan Perempuan dan Perlindungan Anak','ministry','kemenpppa.go.id','https://www.kemenpppa.go.id/','hukum,pekerjaan,pendidikan',''),
('KEMENPORA','Kementerian Pemuda dan Olahraga','ministry','kemenpora.go.id','https://www.kemenpora.go.id/','pendidikan,pekerjaan,usaha',''),
('HAJI','Kementerian Haji dan Umrah','ministry','haji.go.id','https://haji.go.id/','usaha,pekerjaan','');

INSERT INTO organizations(name,organization_type,official_domain,verification_status)
SELECT official_name,'government',domain,'pending' FROM ministry_seed
ON CONFLICT DO NOTHING;

INSERT INTO sources(organization_id,source_code,name,base_url,source_type,trust_level,
 access_permission_status,authority_level,verification_status,access_method,update_frequency,notes,is_active)
SELECT o.id,'MINISTRY_'||m.code,m.official_name,m.portal,'approved_web','A','pending','A','pending',
 'public_web','weekly','Homepage resmi kementerian; katalog direktori, verifikasi dan izin endpoint masih pending.',TRUE
FROM ministry_seed m
JOIN organizations o ON o.name=m.official_name AND o.official_domain=m.domain
ON CONFLICT DO NOTHING;

INSERT INTO source_endpoints(source_id,endpoint_code,label,endpoint_url,endpoint_type,access_method,
 is_enabled,permission_status,allowed_host,metadata)
SELECT s.id,'OFFICIAL_HOME','Portal resmi kementerian',m.portal,'homepage','public_web',
 FALSE,'pending',m.domain,
 jsonb_build_object('discovery_basis','Setkab Profil Kabinet','government_type',m.government_type)
FROM ministry_seed m
JOIN sources s ON s.source_code='MINISTRY_'||m.code
ON CONFLICT(source_id,endpoint_code) DO NOTHING;

INSERT INTO government_ministries(ministry_code,official_name,government_type,official_portal,
 official_domain,source_id,verification_status,directory_reference)
SELECT m.code,m.official_name,m.government_type,m.portal,m.domain,s.id,'pending',
 'https://setkab.go.id/profil-kabinet/'
FROM ministry_seed m
JOIN sources s ON s.source_code='MINISTRY_'||m.code
ON CONFLICT(ministry_code) DO NOTHING;

INSERT INTO source_categories(source_id,category_id,relevance)
SELECT s.id,c.id,'primary'
FROM ministry_seed m
JOIN sources s ON s.source_code='MINISTRY_'||m.code
CROSS JOIN LATERAL unnest(string_to_array(m.category_slugs,',')) AS slug(value)
JOIN categories c ON c.slug=slug.value
ON CONFLICT DO NOTHING;

INSERT INTO ministry_related_sources(ministry_id,source_id,relation_type)
SELECT gm.id,rs.id,'service_portal'
FROM ministry_seed m
JOIN government_ministries gm ON gm.ministry_code=m.code
CROSS JOIN LATERAL unnest(string_to_array(NULLIF(m.related_codes,''),',')) AS rel(code)
JOIN sources rs ON rs.source_code=rel.code
ON CONFLICT DO NOTHING;

COMMIT;
