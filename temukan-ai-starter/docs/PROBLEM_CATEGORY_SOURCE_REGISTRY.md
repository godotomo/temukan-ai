# Official Problem Category Source Registry

**Snapshot:** 17 Desember 2026  
**Data:** `data/problem_category_sources_v1.json`  
**Migration:** `database/migrations/006_problem_category_source_registry.sql`

## Tujuan

Memetakan sumber resmi pemerintah ke delapan kategori masalah TEMUKAN AI. Kategori masalah adalah cara pengguna menjelaskan kebutuhan; satu sumber dapat dipakai oleh lebih dari satu kategori. Registry ini merupakan baseline nasional, bukan daftar final seluruh portal kementerian, pemerintah daerah, kampus, rumah sakit, atau unit layanan.

## Delapan kategori dan cakupan

### 1. Usaha
- Memulai usaha: KBLI, NIB, izin berbasis risiko, kewajiban sektoral.
- Pengembangan: pembinaan UMKM/koperasi, PLUT, SMESCO, pembiayaan KUR/LPDB.
- Produk: BPJPH/SiHALAL, BPOM, SNI, merek dan kekayaan intelektual.
- Pasar: InaExport dan Katalog Elektronik LKPP.

### 2. Pendidikan
- Sekolah/kuliah: Kemendikdasmen, SNPMB, SPAN-PTKIN, UM-PTKIN.
- Beasiswa/bantuan: KIP Kuliah, PIP, LPDP, Beasiswa Indonesia Bangkit.
- Validasi: PDDikti dan BAN-PT.
- Sekolah kedinasan: Dikdin BKN; jalur dan jadwal tetap merujuk pengumuman tahun berjalan.
- Materi: Rumah Pendidikan dan SIBI.

### 3. Pekerjaan
- Lowongan: Karirhub dan SIAPKerja.
- Magang/pelatihan: Maganghub dan Skillhub.
- ASN: BKN dan SSCASN.
- TNI/Polri: portal penerimaan resmi masing-masing; bukan jalur CPNS.
- Hak dan perlindungan pekerja: Kemnaker dan BPJS Ketenagakerjaan.

### 4. Hukum
- Bantuan hukum: BPHN dan direktori organisasi bantuan hukum.
- Peraturan: JDIHN dan Peraturan.go.id.
- Putusan: Direktori Putusan MA dan Mahkamah Konstitusi.
- Pengaduan: SP4N-LAPOR!, Ombudsman, Komnas HAM, Komnas Perempuan, KPAI dan KPK.
- Batas penting: SP4N-LAPOR! menangani masalah pelayanan publik, bukan menggantikan laporan tindak pidana atau proses pengadilan.

### 5. Bisnis
- Investasi/perizinan: OSS, BKPM, INATRADE.
- Pasar: InaExport dan Katalog Elektronik LKPP.
- Kepatuhan: BPOM, BPJPH, BSN, DJKI/PDKI.
- Pembiayaan dan regulasi: KUR, LPDB, OJK, DJP.
- Kebutuhan spesifik sektor harus diarahkan ke regulator teknis yang berwenang.

### 6. Pertanian
- Kebijakan dan program: Kementerian Pertanian, PSP, Bapanas dan KKP.
- Input pertanian: informasi pupuk subsidi, benih, alsintan, irigasi.
- Pendataan: SIMLUHTAN dan e-RDKK merupakan sistem administrasi dengan akses terbatas; bukan sumber untuk scraping massal.
- Pengetahuan: Cyber Extension dan BRMP.
- Cuaca/iklim: BMKG.
- Harga/pangan: Bapanas dan BPS.

### 7. Rumah
- Rumah subsidi: Kementerian PKP, BP Tapera, SiKasep/FLPP dan program perumahan terkait.
- Tanah: ATR/BPN, Sentuh Tanahku dan BHUMI.
- Bangunan: SIMBG untuk PBG/SLF sesuai kewenangan.
- Infrastruktur: Kementerian PU.
- Portal daerah dan Dinas Perumahan/DPMPTSP wajib ditambahkan per wilayah.

### 8. Pengelolaan Keuangan
- Bantuan sosial: Kemensos dan Cek Bansos; jangan mengambil data pribadi penerima.
- Pajak: DJP/Coretax.
- Perlindungan konsumen: OJK/Kontak 157.
- Sistem pembayaran/kurs: Bank Indonesia.
- Simpanan: LPS.
- Jaminan sosial: BPJS Kesehatan dan BPJS Ketenagakerjaan.
- Data kondisi sosial-ekonomi: BPS dan Satu Data Indonesia.

## Referensi aturan dan sumber kunci yang sudah ditelusuri

- [OSS RBA](https://oss.go.id/) adalah kanal perizinan berusaha berbasis risiko. PP 28/2025 mengatur NIB untuk risiko rendah dan kewajiban sertifikat standar/izin untuk tingkat risiko tertentu. Lihat [PP 28/2025](https://peraturan.bpk.go.id/Details/319773/pp-no-28-tahun-2025). Jangan menggunakan ringkasan PP 5/2021 yang telah digantikan sebagai aturan operasional terkini.
- [BPHN](https://bphn.go.id/faq) menjelaskan layanan bantuan hukum, JDIH dan pengaduan.
- [SP4N-LAPOR!](https://www.lapor.go.id/) adalah kanal pengaduan pelayanan publik; bukan pengganti mekanisme pidana/peradilan.
- [PSP Kementan](https://psp.pertanian.go.id/faq/kategori/11) menjelaskan syarat pupuk subsidi dan kanal pengecekan; kriteria/alokasi harus diverifikasi terhadap peraturan tahun berjalan.
- [Pupuk Bersubsidi](https://pupukbersubsidi.pertanian.go.id/ceksubsidi/search) adalah titik pemeriksaan informasi alokasi; jangan mengambil data pribadi.
- [JDIHN](https://jdihn.go.id/) dan [Peraturan.go.id](https://peraturan.go.id/) untuk dokumen hukum.
- [BPS](https://www.bps.go.id/) dan [Satu Data Indonesia](https://data.go.id/) untuk data resmi.

## Struktur data

File JSON memuat:
- `categories`: slug kategori, contoh permasalahan, dan daftar source code.
- `sources`: kode, nama, URL, pemilik, jenis sumber, kategori terkait, fungsi dan status tata kelola.
- `authority_level=A`: sumber dimaksudkan sebagai sumber pemerintah/otoritas resmi; tidak berarti endpoint telah diuji.
- `verification_status=pending`, `permission_status=pending`, `endpoint_enabled=false`: default aman.

Migration 006 membuat tabel `problem_category_sources` dan `problem_category_source_links`, serta seed seluruh source dan relasi kategori. Migration bersifat additive dan tidak mengaktifkan crawler.

## Tata kelola

1. Verifikasi pemilik domain dan tautan resmi dari kementerian/lembaga induk.
2. Catat apakah sumber merupakan regulator, portal layanan, data terbuka, pengumuman, atau aplikasi berakun.
3. Untuk sumber berakun/terbatas (contoh Coretax, e-RDKK, SIMLUHTAN, layanan kepesertaan), hanya tampilkan panduan publik; jangan mengotomasi login, transaksi atau pengambilan data pribadi.
4. Jangan menyamakan keberadaan portal dengan program aktif. Program harus memiliki dokumen/pengumuman, periode berlaku, dan bukti verifikasi.
5. Sumber daerah harus ditambahkan per provinsi/kabupaten/kota; jangan mengasumsikan portal nasional mencakup seluruh layanan lokal.
6. Setiap jawaban AI harus mengutamakan dokumen sumber asli, tanggal berlaku, kewenangan instansi dan batasan program.
7. Untuk hukum/keuangan/pertanahan, tampilkan informasi umum dan rujukan resmi; jangan memberi kepastian hasil hukum, kelayakan kredit atau status hak tanah tanpa verifikasi otoritatif.

## Prioritas perluasan

- Lengkapi direktori layanan 49 kementerian dengan unit eselon I/II, UPT, program dan portal aplikasi.
- Inventarisasi kanal pemerintah daerah (DPMPTSP, Dinas UMKM, Dinas Pendidikan, Disnaker, Dinas Pertanian, Dinas Perumahan, Dinas Sosial, Biro Hukum).
- Tambahkan sumber layanan sektoral spesifik: kesehatan, energi, transportasi, lingkungan, kebencanaan, kependudukan, perlindungan konsumen.
- Petakan open data/API, RSS, katalog dataset, PPID, JDIH, kanal pengaduan dan kontak resmi per instansi.
