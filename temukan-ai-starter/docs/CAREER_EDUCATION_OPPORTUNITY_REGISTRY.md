# Registry Peluang Pendidikan, Kedinasan, Beasiswa, dan Karier Pemerintah

**Versi:** 1.0.0  
**Tanggal snapshot:** 17 Desember 2026  
**File data:** `data/career_education_sources_v1.json`

## Tujuan dan batas cakupan

Registry ini melengkapi master 49 kementerian. Ia menginventarisasi kanal resmi nasional untuk:
- Penerimaan murid baru dan pendidikan vokasi.
- Seleksi PTN, PTKIN, dan perguruan tinggi vokasi.
- Sekolah kedinasan dan pendidikan militer/kepolisian.
- Beasiswa dan bantuan pendidikan.
- Pelatihan vokasi, sertifikasi, magang, dan lowongan kerja.
- CPNS, PPPK, rekrutmen ASN kementerian/lembaga, prajurit TNI, anggota Polri, serta rekrutmen BUMN.

Daftar ini adalah **registry sumber**, bukan klaim bahwa semua program sedang dibuka atau bahwa seluruh institusi telah tercakup. Jalur mandiri PTN, penerimaan sekolah daerah, formasi daerah, dan rekrutmen khusus masing-masing instansi memerlukan discovery per institusi/per daerah.

## Kelompok sumber utama

| Domain peluang | Kanal awal |
|---|---|
| CPNS/PPPK ASN | [SSCASN](https://sscasn.bkn.go.id/), [BKN](https://www.bkn.go.id/) |
| Sekolah kedinasan | [Dikdin BKN](https://dikdin.bkn.go.id/) dan portal sekolah masing-masing |
| TNI | [Rekrutmen TNI](https://rekrutmen-tni.mil.id/) dan kanal matra |
| Polri | [Penerimaan Polri](https://penerimaan.polri.go.id/) |
| PTN | [SNPMB](https://snpmb.id/) |
| PTKIN | [SPAN-PTKIN](https://span.ptkin.ac.id/), [UM-PTKIN](https://um.ptkin.ac.id/) |
| PKN STAN | [SPMB PKN STAN](https://spmb.pknstan.ac.id/) |
| Beasiswa | [LPDP](https://lpdp.kemenkeu.go.id/), [KIP Kuliah](https://kip-kuliah.kemdiktisaintek.go.id/), [Beasiswa Indonesia Bangkit](https://beasiswa.kemenag.go.id/) |
| Pendidikan vokasi | [JARVIS Kemenperin](https://jarvis.kemenperin.go.id/), [SIPENCATAR Kemenhub](https://sipencatar.kemenhub.go.id/), [SPMB PKN STAN](https://spmb.pknstan.ac.id/) |
| Pelatihan/magang/kerja | [Skillhub](https://skillhub.kemnaker.go.id/), [Maganghub](https://app.maganghub.kemnaker.go.id/lowongan), [Karirhub](https://karirhub.kemnaker.go.id/) |
| BUMN | Portal FHCI ketika program Rekrutmen Bersama BUMN diselenggarakan |

## Jalur yang harus dibedakan

1. **CPNS**: seleksi calon PNS pada instansi pemerintah.
2. **PPPK**: pengadaan pegawai pemerintah dengan perjanjian kerja; jenis formasi mengikuti ketentuan pengadaan.
3. **ASN kementerian/lembaga**: tetap mengikuti sistem pengadaan ASN dan pengumuman instansi; jangan menganggap semua halaman karier kementerian sebagai lowongan.
4. **TNI**: penerimaan prajurit (Taruna/Akademi, Bintara, Tamtama, dan jalur khusus sesuai pengumuman). Ini bukan CPNS.
5. **Polri**: Akpol, Bintara, Tamtama dan jalur khusus sesuai pengumuman. Ini bukan CPNS.
6. **ASN di lingkungan TNI/Polri**: formasi pegawai sipil yang diumumkan sebagai pengadaan ASN; pisahkan dari rekrutmen prajurit/anggota.
7. **Sekolah kedinasan**: pendidikan pada instansi penyelenggara. Ikatan dinas, pembiayaan, status CPNS setelah lulus, kewajiban penempatan, dan konsekuensi mengundurkan diri harus dibaca dari aturan program tahun berjalan; jangan menjanjikan pengangkatan otomatis.
8. **PTN/PTKIN**: jalur nasional (SNBP/SNBT atau SPAN/UM-PTKIN) dan jalur mandiri masing-masing kampus. Portal nasional tidak mencakup seluruh jalur mandiri.
9. **Beasiswa**: bantuan pendidikan bukan penerimaan mahasiswa. Seseorang bisa perlu mendaftar kampus dan beasiswa melalui dua proses terpisah.
10. **Pelatihan/magang/kerja**: bukan otomatis hubungan kerja ASN atau pegawai tetap.

## Cakupan sekolah kedinasan dan verifikasi tahun berjalan

Pengumuman BKN untuk seleksi sekolah kedinasan 2026 menyebut sembilan kementerian/lembaga penyelenggara: Kementerian Keuangan (PKN STAN), Kementerian Dalam Negeri (IPDN), Kementerian Perhubungan, Kementerian Imigrasi dan Pemasyarakatan, Kementerian Hukum, BPS (Politeknik Statistika STIS), BIN (STIN), BSSN (Poltek SSN), dan BMKG (STMKG). Ini adalah daftar penyelenggara pada siklus 2026 yang menjadi baseline discovery, bukan jaminan bahwa semua sekolah membuka penerimaan setiap tahun. PKN STAN ditambahkan sebagai kanal terpisah. Untuk sekolah di bawah Kemenhub dan Kemenimipas, inventarisasi harus diteruskan hingga politeknik/akademi dan portal penerimaan spesifik.

Referensi: [BKN — jadwal seleksi sekolah kedinasan 2026](https://www.bkn.go.id/kepala-bkn-pantau-jadwalnya-pendaftaran-seleksi-sekolah-kedinasan-tahun-2026-dimulai-18-agustus/), [SPMB PKN STAN](https://spmb.pknstan.ac.id/).

## Model data minimal untuk setiap pengumuman

- `program_id`, `source_code`, `owner_ministry_or_agency`
- `opportunity_type`, `program_name`, `year`, `cohort_or_batch`
- `announcement_url`, `original_document_url`, `application_url`
- `published_at`, `registration_open_at`, `registration_close_at`
- `status`: `announced`, `upcoming`, `open`, `closed`, `selection`, `results_published`, `cancelled`, `unknown`
- `education_level`, `eligible_majors`, `age_min`, `age_max`, `citizenship`, `special_requirements`
- `quota`, `placement_or_campus`, `benefits`, `costs`, `bond_or_service_obligation`
- `eligibility_rule_text`, `eligibility_rule_version`, `last_verified_at`, `verification_evidence`

Jangan mengekstrak atau menyimpulkan persyaratan yang tidak tertulis. Simpan kutipan/tautan dokumen sumber dan versi tahun seleksi.

## Kebijakan verifikasi dan ingestion

- Semua source baru dimulai dengan `verification_status=pending`, `permission_status=pending`, `endpoint_enabled=false`.
- Verifikasi kepemilikan domain melalui portal induk kementerian/lembaga, tautan resmi, dokumen pengumuman, dan redirect HTTPS.
- Untuk portal pihak ketiga yang digunakan sebagai vendor seleksi, catat sebagai `service_provider` dan hubungkan ke instansi pemilik; jangan menganggap vendor sebagai otoritas pengumuman.
- Utamakan RSS/API/dataset resmi atau unduhan dokumen publik. Jika tidak tersedia, gunakan review manual dan frekuensi rendah.
- Jangan bypass CAPTCHA, login, paywall, rate limit, atau kontrol akses. Jangan mengotomasi submit pendaftaran.
- Jangan mengambil data pribadi pelamar, NIK, nomor peserta, hasil individual, atau dokumen sensitif secara massal.
- Status `open` hanya boleh ditetapkan dari pengumuman aktif dengan tanggal yang masih berlaku dan diverifikasi ulang.
- Untuk seleksi tahunan, simpan arsip per tahun; jangan menimpa jadwal atau persyaratan tahun sebelumnya.

## Prioritas perluasan berikutnya

1. **Discovery per kementerian dari 49 master**: halaman karier, biro SDM, direktorat, UPT, politeknik, akademi, beasiswa, pelatihan, dan program magang.
2. **Seluruh sekolah kedinasan**: validasi daftar lembaga penyelenggara per tahun, perubahan nomenklatur, ikatan dinas, dan portal pendaftaran.
3. **PTN/PTKIN**: inventaris portal jalur mandiri setiap kampus, politeknik negeri, PT vokasi, dan kalender akademik.
4. **Pendidikan daerah**: SPMB/PPDB provinsi/kabupaten/kota serta sekolah negeri/kejuruan.
5. **Rekrutmen instansi**: kanal SDM masing-masing kementerian/lembaga, termasuk formasi khusus dan tenaga kontrak yang sah.
6. **TNI/Polri**: jalur tiap matra/Polda, sekolah pembentukan, dan ASN sipil pada instansi tersebut.
7. **BUMN dan badan layanan**: hanya program resmi yang diumumkan perusahaan/holding/FHCI; bedakan dari ASN.

## Sumber riset awal (snapshot 17 Desember 2026)

- [BKN — jadwal sekolah kedinasan 2026](https://www.bkn.go.id/kepala-bkn-pantau-jadwalnya-pendaftaran-seleksi-sekolah-kedinasan-tahun-2026-dimulai-18-agustus/)
- [SSCASN](https://sscasn.bkn.go.id/)
- [SNPMB](https://snpmb.id/)
- [Penerimaan Polri](https://penerimaan.polri.go.id/)
- [Rekrutmen TNI](https://rekrutmen-tni.mil.id/)
- [LPDP](https://lpdp.kemenkeu.go.id/)
- [Maganghub Kemnaker](https://app.maganghub.kemnaker.go.id/lowongan)
- [JARVIS Kemenperin](https://jarvis.kemenperin.go.id/)

Referensi ini merupakan titik awal. Keberadaan URL di registry tidak sama dengan verifikasi endpoint, izin crawling, atau status program sedang dibuka.
