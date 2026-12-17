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

 
INSERT INTO opportunity_source_channels (
  source_code, source_name, official_url, source_type, owner_name, scope_description,
  authority_level, discovery_confidence, verification_status, permission_status,
  endpoint_enabled, access_method, refresh_policy, notes
) VALUES
('BKN_SSCASN','SSCASN BKN','https://sscasn.bkn.go.id/','asn_recruitment','BKN','CPNS, PPPK, formasi instansi pusat dan daerah','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('BKN_DIKDIN','Dikdin BKN','https://dikdin.bkn.go.id/','civil_service_school','BKN','Pendaftaran sekolah kedinasan terintegrasi','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('BKN_PORTAL','Badan Kepegawaian Negara','https://www.bkn.go.id/','policy_and_schedule','BKN','Kebijakan, jadwal, pengumuman dan panduan seleksi ASN/sekolah kedinasan','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('TNI_REKRUTMEN','Rekrutmen TNI','https://rekrutmen-tni.mil.id/','military_recruitment','Mabes TNI','Portal pusat informasi penerimaan prajurit; verifikasi jalur dan subportal matra per periode','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('TNI_AD','Rekrutmen TNI Angkatan Darat','https://ad.rekrutmen-tni.mil.id/','military_recruitment','TNI AD','Taruna, Bintara, Tamtama dan prajurit karier; domain/subportal perlu cek per periode','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('TNI_AL','Rekrutmen TNI Angkatan Laut','https://al.rekrutmen-tni.mil.id/','military_recruitment','TNI AL','Taruna, Bintara, Tamtama dan jalur khusus; verifikasi endpoint aktif','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('TNI_AU','Rekrutmen TNI Angkatan Udara','https://au.rekrutmen-tni.mil.id/','military_recruitment','TNI AU','Taruna, Bintara, Tamtama dan jalur khusus; verifikasi endpoint aktif','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('POLRI_PENERIMAAN','Penerimaan Polri','https://penerimaan.polri.go.id/','police_recruitment','Polri','Akpol, Bintara, Tamtama dan pengumuman seleksi','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('POLRI_REKRUTMEN_ASN','Rekrutmen ASN Polri melalui SSCASN','https://sscasn.bkn.go.id/','asn_recruitment','Polri/BKN','Formasi pegawai ASN di lingkungan Polri mengikuti pengadaan ASN nasional','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('SNPMB','SNPMB','https://snpmb.id/','higher_education_admission','Kemdiktisaintek/Panitia SNPMB','SNBP, SNBT, UTBK dan informasi seleksi PTN','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('KIP_KULIAH','KIP Kuliah','https://kip-kuliah.kemdiktisaintek.go.id/','scholarship','Kemdiktisaintek','Bantuan biaya pendidikan tinggi bagi calon mahasiswa/mahasiswa yang memenuhi syarat','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('PIP_DIKDASMEN','Program Indonesia Pintar','https://pip.kemendikdasmen.go.id/','school_education_support','Kemendikdasmen','Informasi PIP pendidikan dasar dan menengah; cek kanal resmi dan status penerima melalui mekanisme sah','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('LPDP','LPDP','https://lpdp.kemenkeu.go.id/','scholarship','Kemenkeu','Beasiswa magister, doktor, program kerja sama dan non-degree','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('LPDP_APPLY','Pendaftaran Beasiswa LPDP Terintegrasi','https://beasiswalpdp-terintegrasi.kemenkeu.go.id/','scholarship_application','LPDP/Kemenkeu','Pendaftaran dan proses aplikasi program LPDP; akun dan submit dilakukan pengguna','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('BIB','Beasiswa Indonesia Bangkit','https://beasiswa.kemenag.go.id/','scholarship','Kemenag/LPDP','Beasiswa pendidikan keagamaan dan bidang terkait; cek program yang dibuka','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('GARUDA','Beasiswa Garuda','https://beasiswagaruda.kemdiktisaintek.go.id/','scholarship','Kemdiktisaintek/LPDP','Program beasiswa Garuda; verifikasi domain dan periode program sebelum publikasi','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('SPAN_PTKIN','SPAN-PTKIN','https://span.ptkin.ac.id/','higher_education_admission','Kemenag','Seleksi prestasi nasional PTKIN','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('UM_PTKIN','UM-PTKIN','https://um.ptkin.ac.id/','higher_education_admission','Kemenag','Ujian masuk PTKIN; jalur dan jadwal per tahun','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('PDDIKTI','PDDikti','https://pddikti.kemdiktisaintek.go.id/','institution_and_program_lookup','Kemdiktisaintek','Verifikasi perguruan tinggi dan program studi; bukan portal pendaftaran','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('KAMPUS_MERDEKA','Kampus Merdeka','https://kampusmerdeka.kemdikbud.go.id/','student_program','Kemdiktisaintek','Program pengalaman belajar/mahasiswa; status program dan pengelola perlu verifikasi terkini','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('MAGANGHUB','Maganghub Kemnaker','https://app.maganghub.kemnaker.go.id/lowongan','internship','Kemnaker','Lowongan program pemagangan, termasuk batch dan persyaratan peserta','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('KARIRHUB','Karirhub SIAPKerja','https://karirhub.kemnaker.go.id/','job_marketplace','Kemnaker','Lowongan kerja dan pencocokan pekerjaan','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('SKILLHUB','Skillhub Kemnaker','https://skillhub.kemnaker.go.id/','vocational_training','Kemnaker','Pelatihan vokasi, peningkatan keterampilan dan sertifikasi','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('SIAPKERJA','SIAPKerja Kemnaker','https://siapkerja.kemnaker.go.id/','employment_services','Kemnaker','Ekosistem layanan ketenagakerjaan dan akun layanan; jangan otomatisasi login','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('BPK_CASN','Rekrutmen ASN BPK','https://rekrutmen-asn.bpk.go.id/','agency_recruitment','BPK','Pengumuman khusus rekrutmen ASN BPK; selalu cek kesesuaian dengan SSCASN','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('BUMN_FHCI','Rekrutmen Bersama BUMN/FHCI','https://rekrutmenbersama.fhcibumn.id/','state_owned_enterprise_recruitment','FHCI/BUMN','Rekrutmen bersama BUMN jika program diselenggarakan; tidak selalu dibuka setiap tahun','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('IPDN','Seleksi Penerimaan Calon Praja IPDN','https://spcp.ipdn.ac.id/','civil_service_school','Kemendagri','Penerimaan calon praja IPDN; jadwal/pendaftaran terintegrasi sesuai kebijakan BKN','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('KEMENHUB_SIPENCATAR','SIPENCATAR Kemenhub','https://sipencatar.kemenhub.go.id/','civil_service_school','Kemenhub','Penerimaan taruna/taruni perguruan tinggi transportasi; cek jalur pola pembibitan/mandiri','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('IMIPAS_CATAR','Penerimaan Taruna Kemenimipas','https://catar.kemenimipas.go.id/','civil_service_school','Kemenimipas','Penerimaan taruna pada pendidikan kedinasan di bawah Kemenimipas jika dibuka','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('KEMENKUM_SEKDIN','Sekolah Kedinasan Kementerian Hukum','https://sekdin.kemenkum.go.id/','civil_service_school','Kemenkum','Penerimaan sekolah kedinasan Kemenkum jika dibuka; validasi nama institusi dan status','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('STIS','SPMB Politeknik Statistika STIS','https://spmb.stis.ac.id/','civil_service_school','BPS','Penerimaan mahasiswa Politeknik Statistika STIS','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('POLTEKSSN','Penerimaan Politeknik Siber dan Sandi Negara','https://penerimaan.poltekssn.ac.id/','civil_service_school','BSSN','Penerimaan taruna Poltek SSN','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('STMKG','Penerimaan STMKG','https://ptb.stmkg.ac.id/','civil_service_school','BMKG','Penerimaan taruna STMKG','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('STIN','Penerimaan STIN','https://ptb.stin.ac.id/','civil_service_school','BIN','Penerimaan taruna Sekolah Tinggi Intelijen Negara; syarat khusus dan keamanan data','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('POLTEKIP_IMIPAS','Politeknik Imigrasi dan Pemasyarakatan','https://catar.kemenimipas.go.id/','civil_service_school','Kemenimipas','Portal penerimaan pendidikan kedinasan terkait imigrasi/pemasyarakatan; nomenklatur dan status kelembagaan wajib diverifikasi','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('AKMIL','Akademi Militer','https://www.akmil.ac.id/','military_education','TNI AD','Informasi pendidikan dan penerimaan Taruna Akademi Militer; pendaftaran diarahkan ke portal resmi TNI','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('AAL','Akademi Angkatan Laut','https://www.aal.ac.id/','military_education','TNI AL','Informasi pendidikan dan penerimaan Taruna AAL; pendaftaran diarahkan ke portal resmi TNI','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('AAU','Akademi Angkatan Udara','https://www.aau.ac.id/','military_education','TNI AU','Informasi pendidikan dan penerimaan Taruna AAU; pendaftaran diarahkan ke portal resmi TNI','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('AKPOL','Akademi Kepolisian','https://akpol.ac.id/','police_education','Polri','Informasi pendidikan Akpol; pendaftaran melalui portal Penerimaan Polri','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.'),
('PPDB_DAERAH','Informasi SPMB Kemendikdasmen dan direktori SPMB daerah','https://pauddikdaspnfi.kemendikdasmen.go.id/layanan/spmb','school_admission','Kemendikdasmen/Pemda','Kebijakan, juknis, dan informasi SPMB daerah; pendaftaran operasional dilakukan melalui portal pemerintah daerah masing-masing','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Sumber informasi kebijakan dan direktori daerah; bukan portal pendaftaran nasional tunggal. Verifikasi setiap portal daerah secara terpisah.'),
('JARVIS_KEMENPERIN','JARVIS Pendidikan Vokasi Industri','https://jarvis.kemenperin.go.id/','vocational_education_admission','Kemenperin','Penerimaan peserta didik politeknik/akademi komunitas di lingkungan pendidikan vokasi industri','A','medium','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Kandidat kanal resmi. Verifikasi domain, pengelola, redirect, pengumuman terbaru, syarat penggunaan, dan izin pengambilan data sebelum ingestion. Status pendaftaran tidak boleh disimpulkan dari homepage.')
('PKN_STAN','SPMB Politeknik Keuangan Negara STAN','https://spmb.pknstan.ac.id/','civil_service_school','Kementerian Keuangan/PKN STAN','Seleksi penerimaan mahasiswa baru PKN STAN; jalur lulusan pendidikan menengah dan pendidikan tinggi sesuai pengumuman tahunan','A','high','pending','pending',FALSE,'manual_review','event_driven_plus_weekly_check','Verifikasi setiap pengumuman, status jalur, ketentuan ikatan dinas, dan hubungan pendaftaran dengan SSCASN pada tahun seleksi berjalan.'),
ON CONFLICT (source_code) DO NOTHING;

COMMIT;
