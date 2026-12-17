-- Government Source Registry v2: additive national and regional source expansion.
-- Apply after 002_government_source_registry.sql. Idempotent seed; no existing rows are deleted.
-- IMPORTANT: All new endpoints remain disabled and permission/verification pending.
BEGIN;

CREATE TEMP TABLE gsr_v2_seed (
  code varchar(100), source_name varchar(255), domain varchar(255), url text,
  method varchar(30), frequency varchar(30), notes text, category_slugs text
) ON COMMIT DROP;

INSERT INTO gsr_v2_seed(code,source_name,domain,url,method,frequency,notes,category_slugs) VALUES
('BPJPH','Badan Penyelenggara Jaminan Produk Halal','halal.go.id','https://bpjph.halal.go.id/','public_web','weekly','Layanan dan kebijakan jaminan produk halal; periksa persyaratan dan periode program pada sumber primer.','usaha,bisnis'),
('SIHALAL','Portal SiHALAL','halal.go.id','https://ptsp.halal.go.id/','manual','weekly','Portal layanan pengajuan sertifikasi halal. Arahkan pengguna ke portal; jangan mengotomasi login atau mengirim data pemohon.','usaha,bisnis'),
('BPJSTK','BPJS Ketenagakerjaan','bpjsketenagakerjaan.go.id','https://www.bpjsketenagakerjaan.go.id/','public_web','monthly','Informasi program jaminan sosial ketenagakerjaan, kepesertaan, manfaat, dan kanal layanan.','pekerjaan,usaha,pengelolaan-keuangan'),
('KEMENKES','Kementerian Kesehatan','kemkes.go.id','https://kemkes.go.id/','public_web','weekly','Kebijakan, program, dan layanan sektor kesehatan.','rumah'),
('SATUSEHAT','SATUSEHAT','kemkes.go.id','https://satusehat.kemkes.go.id/','manual','monthly','Portal layanan kesehatan digital. Jangan meminta kredensial atau mengakses rekam medis pengguna.','rumah'),
('KEMENAG','Kementerian Agama','kemenag.go.id','https://kemenag.go.id/','public_web','weekly','Program pendidikan keagamaan, layanan keagamaan, dan kebijakan terkait.','pendidikan,usaha'),
('KEMENKOP','Kementerian Koperasi','kop.go.id','https://kop.go.id/','public_web','weekly','Kebijakan, program, dan pendampingan koperasi.','usaha,bisnis'),
('KEMENUMKM','Kementerian Usaha Mikro, Kecil, dan Menengah','umkm.go.id','https://umkm.go.id/','public_web','weekly','Program pemberdayaan, pembinaan, dan informasi UMKM.','usaha,bisnis'),
('KEMENPERIN','Kementerian Perindustrian','kemenperin.go.id','https://kemenperin.go.id/','public_web','weekly','Informasi pembinaan industri, standardisasi, dan program industri.','usaha,bisnis,pekerjaan'),
('KKP','Kementerian Kelautan dan Perikanan','kkp.go.id','https://kkp.go.id/','public_web','weekly','Program budidaya, perikanan, kelautan, dan layanan sektor KKP.','pertanian,usaha,bisnis'),
('KEHUTANAN','Kementerian Kehutanan','kehutanan.go.id','https://kehutanan.go.id/','public_web','weekly','Program kehutanan, perhutanan sosial, dan informasi sektor kehutanan.','pertanian,usaha'),
('KLH','Kementerian Lingkungan Hidup','kemenlh.go.id','https://kemenlh.go.id/','public_web','weekly','Kebijakan lingkungan, persampahan, dan program lingkungan hidup.','usaha,pertanian,rumah'),
('KEMENDESA','Kementerian Desa dan Pembangunan Daerah Tertinggal','kemendesa.go.id','https://kemendesa.go.id/','public_web','weekly','Program pembangunan desa, pemberdayaan ekonomi desa, dan informasi daerah tertinggal.','usaha,pertanian,pendidikan'),
('TRANSMIGRASI','Kementerian Transmigrasi','transmigrasi.go.id','https://www.transmigrasi.go.id/','public_web','monthly','Informasi kebijakan dan program transmigrasi; cek persyaratan pada pengumuman resmi.','pekerjaan,usaha,rumah'),
('KEMENHUB','Kementerian Perhubungan','kemenhub.go.id','https://kemenhub.go.id/','public_web','weekly','Regulasi, layanan, dan program transportasi.','usaha,bisnis,pekerjaan'),
('KOMDIGI','Kementerian Komunikasi dan Digital','komdigi.go.id','https://www.komdigi.go.id/','public_web','weekly','Program literasi digital, layanan komunikasi, dan kebijakan ruang digital.','pendidikan,usaha,bisnis'),
('KEMENKEU','Kementerian Keuangan','kemenkeu.go.id','https://www.kemenkeu.go.id/','public_web','weekly','Informasi kebijakan fiskal, APBN, perpajakan, dan layanan keuangan negara.','usaha,bisnis,pengelolaan-keuangan'),
('DJP','Direktorat Jenderal Pajak','pajak.go.id','https://www.pajak.go.id/','public_web','weekly','Informasi administrasi dan edukasi perpajakan. Akses akun pajak tetap dilakukan pengguna pada kanal resmi.','usaha,bisnis,pengelolaan-keuangan'),
('BAPPENAS','Kementerian PPN/Bappenas','bappenas.go.id','https://www.bappenas.go.id/','public_web','monthly','Perencanaan pembangunan nasional dan kebijakan pembangunan.','usaha,pendidikan,pekerjaan,pertanian,rumah'),
('ESDM','Kementerian Energi dan Sumber Daya Mineral','esdm.go.id','https://www.esdm.go.id/','public_web','weekly','Informasi energi, sumber daya mineral, dan program terkait.','usaha,bisnis,rumah'),
('KEMLU','Kementerian Luar Negeri','kemlu.go.id','https://kemlu.go.id/','public_web','monthly','Informasi layanan konsuler, perlindungan WNI, dan peluang kerja sama luar negeri.','pekerjaan,pendidikan'),
('BKN','Badan Kepegawaian Negara','bkn.go.id','https://www.bkn.go.id/','public_web','weekly','Informasi kebijakan ASN dan seleksi aparatur sipil negara.','pekerjaan,pendidikan'),
('BNPB','Badan Nasional Penanggulangan Bencana','bnpb.go.id','https://www.bnpb.go.id/','public_web','daily','Informasi risiko, kesiapsiagaan, dan penanggulangan bencana.','rumah,pertanian'),
('BRIN','Badan Riset dan Inovasi Nasional','brin.go.id','https://brin.go.id/','public_web','monthly','Informasi riset, inovasi, pendanaan, dan kolaborasi penelitian.','pendidikan,usaha,pertanian'),
('OMBUDSMAN','Ombudsman Republik Indonesia','ombudsman.go.id','https://ombudsman.go.id/','public_web','monthly','Informasi pengawasan pelayanan publik dan tata cara pengaduan.','hukum,rumah'),
('KOMNASHAM','Komisi Nasional Hak Asasi Manusia','komnasham.go.id','https://www.komnasham.go.id/','public_web','monthly','Informasi hak asasi manusia dan kanal pengaduan resmi.','hukum'),
('BSSN','Badan Siber dan Sandi Negara','bssn.go.id','https://bssn.go.id/','public_web','monthly','Informasi keamanan siber dan literasi keamanan digital.','usaha,bisnis,pendidikan'),
('ANRI','Arsip Nasional Republik Indonesia','anri.go.id','https://anri.go.id/','public_web','monthly','Layanan dan referensi arsip nasional.','hukum,pendidikan'),
('PERPUSNAS','Perpustakaan Nasional Republik Indonesia','perpusnas.go.id','https://perpusnas.go.id/','public_web','monthly','Layanan perpustakaan, literasi, dan sumber belajar.','pendidikan,pekerjaan'),
('BPOM','Badan Pengawas Obat dan Makanan','pom.go.id','https://www.pom.go.id/','public_web','weekly','Informasi regulasi dan layanan pengawasan obat serta makanan; relevan untuk usaha pangan/produk.','usaha,bisnis'),
('KPU','Komisi Pemilihan Umum','kpu.go.id','https://www.kpu.go.id/','public_web','monthly','Informasi kelembagaan dan layanan informasi kepemiluan.','hukum'),
('DUKCAPIL','Direktorat Jenderal Dukcapil','kemendagri.go.id','https://dukcapil.kemendagri.go.id/','public_web','monthly','Informasi administrasi kependudukan. Jangan mengumpulkan NIK untuk pencarian peluang umum.','rumah,hukum'),
('PPATK','Pusat Pelaporan dan Analisis Transaksi Keuangan','ppatk.go.id','https://www.ppatk.go.id/','public_web','monthly','Edukasi dan informasi pencegahan tindak pidana pencucian uang.','pengelolaan-keuangan,bisnis'),
('KPPU','Komisi Pengawas Persaingan Usaha','kppu.go.id','https://kppu.go.id/','public_web','monthly','Informasi persaingan usaha dan advokasi kebijakan persaingan.','usaha,bisnis'),
('LPS','Lembaga Penjamin Simpanan','lps.go.id','https://lps.go.id/','public_web','monthly','Informasi penjaminan simpanan dan resolusi bank.','pengelolaan-keuangan'),
('DOMAIN_GO_ID','Domain.go.id — Direktori Domain Instansi','domain.go.id','https://domain.go.id/','manual','monthly','Referensi tata kelola dan pencarian domain .go.id/.desa.id. Gunakan sebagai discovery seed; setiap situs turunan harus diverifikasi lagi.','usaha,pendidikan,pekerjaan,hukum,bisnis,pertanian,rumah,pengelolaan-keuangan'),
('INDONESIA_KL','Direktori Kementerian dan Lembaga','indonesia.go.id','https://indonesia.go.id/profile/kementerian-lembaga','manual','monthly','Direktori penemuan situs kementerian/lembaga; tautan hasil direktori perlu diverifikasi ke instansi pemilik.','usaha,pendidikan,pekerjaan,hukum,bisnis,pertanian,rumah,pengelolaan-keuangan'),
('JABAR_GALURA','Galura Data Jawa Barat','jabarprov.go.id','https://galura.jabarprov.go.id/','open_dataset','weekly','Portal dataset terbuka Jawa Barat; dokumentasi dan izin penggunaan tiap dataset tetap diperiksa.','usaha,pendidikan,pekerjaan,pertanian,rumah,pengelolaan-keuangan'),
('JABAR_PORTAL','Portal Pemerintah Provinsi Jawa Barat','jabarprov.go.id','https://jabarprov.go.id/','public_web','weekly','Informasi program, layanan, dan pengumuman Pemerintah Provinsi Jawa Barat.','usaha,pendidikan,pekerjaan,hukum,bisnis,pertanian,rumah'),
('CIANJUR_KAB','Pemerintah Kabupaten Cianjur','cianjurkab.go.id','https://cianjurkab.go.id/','public_web','weekly','Portal pemerintah kabupaten untuk pengumuman dan program daerah; validasi tautan dinas dan unit pelaksana.','usaha,pendidikan,pekerjaan,hukum,bisnis,pertanian,rumah'),
('BPS_CIANJUR','BPS Kabupaten Cianjur','cianjurkab.bps.go.id','https://cianjurkab.bps.go.id/','open_dataset','monthly','Statistik resmi Kabupaten Cianjur untuk konteks wilayah dan perencanaan; bukan dasar tunggal kelayakan program.','usaha,pendidikan,pekerjaan,bisnis,pertanian,rumah,pengelolaan-keuangan'),
('JDIH_BPJPH','JDIH BPJPH','halal.go.id','https://jdih.halal.go.id/','public_web','monthly','Dokumentasi dan informasi hukum resmi BPJPH; verifikasi status berlaku setiap dokumen sebelum digunakan.','hukum,usaha,bisnis');

INSERT INTO organizations(name,organization_type,official_domain,verification_status)
SELECT DISTINCT source_name,'government',domain,'pending' FROM gsr_v2_seed
ON CONFLICT DO NOTHING;

INSERT INTO sources(organization_id,source_code,name,base_url,source_type,trust_level,access_permission_status,
 authority_level,verification_status,access_method,update_frequency,notes,is_active)
SELECT o.id,x.code,x.source_name,x.url,
 CASE x.method WHEN 'open_dataset' THEN 'open_dataset' WHEN 'official_api' THEN 'official_api'
 WHEN 'rss' THEN 'rss' ELSE 'approved_web' END,
 'A','pending','A','pending',x.method,x.frequency,x.notes,TRUE
FROM gsr_v2_seed x
JOIN organizations o ON o.name=x.source_name AND o.official_domain=x.domain
ON CONFLICT DO NOTHING;

INSERT INTO source_endpoints(source_id,endpoint_code,label,endpoint_url,endpoint_type,access_method,allowed_host,is_enabled,permission_status)
SELECT s.id,'HOME','Portal/sumber resmi',x.url,
 CASE WHEN x.method='manual' THEN 'homepage' ELSE 'homepage' END,
 x.method,split_part(split_part(x.url,'://',2),'/',1),FALSE,
 CASE WHEN x.method='manual' THEN 'not_required' ELSE 'pending' END
FROM gsr_v2_seed x JOIN sources s ON s.source_code=x.code
ON CONFLICT(source_id,endpoint_code) DO NOTHING;

INSERT INTO source_categories(source_id,category_id,relevance)
SELECT s.id,c.id,'primary'
FROM gsr_v2_seed x
JOIN sources s ON s.source_code=x.code
CROSS JOIN LATERAL unnest(string_to_array(x.category_slugs,',')) AS category_slug(slug)
JOIN categories c ON c.slug=category_slug.slug
ON CONFLICT DO NOTHING;

COMMIT;
