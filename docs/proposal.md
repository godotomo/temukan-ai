# PROPOSAL PENGEMBANGAN
# TEMUKAN AI
## National Opportunity Access Network
### Platform Kecerdasan Buatan untuk Menemukan Solusi, Peluang, dan Akses Layanan bagi Masyarakat Indonesia

**Kategori Proyek:** Artificial Intelligence, Social Impact, Digital Public Service, Inclusive Technology

**Pengusul:** [Nama Pengusul / Tim / Organisasi]

**Versi Dokumen:** 1.0

**Tanggal:** 17 Desember 2026

**Status:** Proposal Pengembangan dan Implementasi

---

# RINGKASAN EKSEKUTIF

Indonesia memiliki berbagai program pemerintah, peluang pendidikan, lapangan pekerjaan, bantuan sosial, pelatihan, program pemberdayaan ekonomi, layanan hukum, fasilitas pertanian, serta berbagai bentuk dukungan lainnya.

Namun, keberadaan informasi tersebut belum tentu membuat masyarakat mudah mengaksesnya.

Sebagian masyarakat tidak mengetahui program yang tersedia, tidak memahami persyaratan, kesulitan menemukan lembaga yang tepat, atau tidak memiliki kemampuan untuk mencari informasi melalui berbagai portal yang tersebar.

Permasalahan ini semakin terasa di wilayah perdesaan, daerah terpencil, serta kelompok masyarakat yang memiliki keterbatasan akses informasi dan literasi digital.

**TEMUKAN AI (National Opportunity Access Network)** merupakan sebuah inisiatif pengembangan platform berbasis kecerdasan buatan yang bertujuan membantu masyarakat menemukan solusi dan peluang berdasarkan permasalahan, kebutuhan, kondisi, serta potensi yang mereka miliki.

Berbeda dengan mesin pencari konvensional yang mengharuskan pengguna mengetahui kata kunci atau nama program, TEMUKAN AI menggunakan pendekatan *problem-first discovery*.

Pengguna cukup menceritakan permasalahannya dengan bahasa sehari-hari. Sistem kemudian menganalisis kebutuhan, mengidentifikasi potensi, mencari peluang yang relevan, memeriksa sumber informasi, dan menyusun langkah tindakan yang dapat dilakukan.

TEMUKAN AI dirancang untuk mencakup delapan kategori utama:

1. Usaha.
2. Pendidikan.
3. Pekerjaan.
4. Hukum.
5. Bisnis.
6. Pertanian.
7. Rumah.
8. Pengelolaan Keuangan.

Sistem akan mengutamakan informasi dari sumber pemerintah dan institusi yang telah diverifikasi. Setiap peluang yang dipublikasikan harus memiliki sumber, bukti, status verifikasi, persyaratan, wilayah cakupan, serta informasi waktu yang relevan.

Pengembangan awal akan menggunakan pendekatan mobile-first website dengan teknologi Next.js, FastAPI, PostgreSQL, Qwen, dan QwenWork. Pengujian awal direncanakan melibatkan masyarakat dari beberapa wilayah Indonesia sebelum diperluas secara bertahap.

Tujuan utama proyek ini bukan sekadar menyediakan informasi, melainkan membantu masyarakat mengambil tindakan nyata untuk memperbaiki kondisi ekonomi, pendidikan, pekerjaan, kehidupan sosial, dan kesejahteraannya.

---

# BAB I. PENDAHULUAN

## 1.1 Latar Belakang

Perkembangan teknologi informasi telah menghasilkan banyak portal digital yang menyediakan informasi dan layanan kepada masyarakat.

Berbagai kementerian, pemerintah daerah, perguruan tinggi, lembaga pendidikan, perusahaan, serta institusi sosial telah menyediakan informasi mengenai:

- Bantuan dan pemberdayaan masyarakat.
- Beasiswa dan pendidikan.
- Pelatihan keterampilan.
- Lowongan pekerjaan.
- Program kewirausahaan.
- Pembiayaan usaha.
- Bantuan pertanian.
- Bantuan perumahan.
- Konsultasi dan layanan hukum.
- Program pengembangan ekonomi daerah.

Meskipun demikian, informasi tersebut tersebar di berbagai situs, aplikasi, dokumen, dan kanal komunikasi.

Masyarakat sering kali harus mengetahui terlebih dahulu nama lembaga, nama program, atau istilah tertentu sebelum dapat menemukan informasi yang dibutuhkan.

Kondisi ini menimbulkan kesenjangan antara tersedianya peluang dan kemampuan masyarakat untuk mengakses peluang tersebut.

Sebagai contoh, seseorang yang tinggal di perdesaan mungkin ingin memulai usaha kecil, tetapi tidak mengetahui:

- Potensi usaha yang tersedia di daerahnya.
- Jenis usaha yang sesuai dengan sumber daya yang dimiliki.
- Program pelatihan yang dapat diikuti.
- Bantuan atau pendampingan usaha yang tersedia.
- Lembaga pemerintah yang dapat dihubungi.
- Cara mendapatkan pembeli.
- Persyaratan legalitas usaha.
- Cara memulai usaha dengan keterbatasan modal.

Masalah serupa juga terjadi dalam bidang pendidikan, pekerjaan, hukum, pertanian, perumahan, dan pengelolaan keuangan.

Diperlukan sebuah sistem yang tidak hanya mengumpulkan informasi, tetapi mampu memahami permasalahan masyarakat dan menghubungkannya dengan solusi yang relevan.

TEMUKAN AI dikembangkan untuk menjawab kebutuhan tersebut.

## 1.2 Identifikasi Permasalahan

Permasalahan utama yang menjadi dasar pengembangan TEMUKAN AI adalah:

1. Informasi peluang dan program tersebar di berbagai sumber.
2. Masyarakat tidak selalu mengetahui hak, fasilitas, dan program yang tersedia.
3. Informasi sering disampaikan menggunakan istilah administratif yang sulit dipahami.
4. Masyarakat kesulitan menentukan program yang sesuai dengan kondisi mereka.
5. Informasi yang ditemukan belum tentu masih berlaku.
6. Tidak semua informasi memiliki sumber dan bukti yang mudah diverifikasi.
7. Masyarakat membutuhkan arahan praktis, bukan sekadar daftar tautan.
8. Potensi ekonomi dan sumber daya lokal belum selalu terhubung dengan peluang yang sesuai.
9. Masyarakat dengan literasi digital terbatas membutuhkan cara pencarian yang lebih sederhana.
10. Belum tersedia satu alur terpadu yang menghubungkan permasalahan, peluang, pendampingan, dan tindakan pengguna.

## 1.3 Contoh Permasalahan Nyata

Salah satu contoh kasus yang menjadi dasar perancangan sistem adalah masyarakat yang tinggal di wilayah perdesaan Kecamatan Sindangbarang, Kabupaten Cianjur, Jawa Barat.

Profil ilustratif pengguna:

| Informasi | Kondisi |
|---|---|
| Usia | 45 tahun |
| Lokasi | Sindangbarang, Cianjur |
| Modal | Belum tersedia |
| Aset | Pekarangan 10–30 m² |
| Ketersediaan air | Sepanjang tahun |
| Sinar matahari | Lebih dari 5 jam |
| Tenaga kerja | Dikelola sendiri |
| Tujuan | Memulai usaha kecil |

Melalui pendekatan pencarian konvensional, pengguna mungkin hanya menemukan informasi umum mengenai pertanian atau kewirausahaan.

Melalui TEMUKAN AI, kondisi tersebut dapat dianalisis menjadi kebutuhan yang lebih spesifik:

- Identifikasi potensi pekarangan.
- Rekomendasi usaha yang sesuai.
- Perhitungan kebutuhan produksi.
- Pencarian calon pembeli.
- Informasi penyuluhan pertanian.
- Informasi kelompok tani.
- Peluang pelatihan dan pendampingan.
- Panduan memulai usaha tanpa pinjaman.

Kasus tersebut menunjukkan bahwa solusi yang dibutuhkan masyarakat tidak selalu berupa bantuan uang. Akses pengetahuan, pendampingan, informasi pasar, dan koneksi dengan lembaga yang tepat juga dapat memberikan dampak nyata.

## 1.4 Rumusan Masalah

Berdasarkan latar belakang tersebut, rumusan masalah proyek ini adalah:

1. Bagaimana membangun sistem yang mampu memahami permasalahan masyarakat menggunakan bahasa alami?
2. Bagaimana menghubungkan permasalahan dengan peluang yang relevan?
3. Bagaimana memastikan informasi yang ditampilkan berasal dari sumber tepercaya?
4. Bagaimana menyesuaikan rekomendasi dengan kondisi geografis, sosial, ekonomi, dan sumber daya pengguna?
5. Bagaimana membantu masyarakat mengubah rekomendasi menjadi tindakan nyata?
6. Bagaimana mengembangkan platform yang dapat digunakan secara inklusif oleh masyarakat di seluruh Indonesia?

---

# BAB II. PROFIL DAN KONSEP PROYEK

## 2.1 Identitas Proyek

| Komponen | Keterangan |
|---|---|
| Nama proyek | TEMUKAN AI |
| Nama lengkap | National Opportunity Access Network |
| Jenis proyek | Platform pencarian solusi berbasis AI |
| Bidang | Artificial Intelligence dan Social Impact |
| Target pengguna | Masyarakat Indonesia |
| Cakupan | Nasional, dimulai dengan uji coba bertahap |
| Platform awal | Mobile-first website |
| Teknologi AI | Qwen dan QwenWork |
| Database | PostgreSQL |
| Backend | Python FastAPI |
| Frontend | Next.js |
| Model operasional | Platform digital berbasis data terverifikasi |

## 2.2 Visi

Menjadi platform kecerdasan buatan yang membantu setiap masyarakat Indonesia menemukan solusi dan peluang untuk meningkatkan kualitas kehidupannya, tanpa dibatasi oleh lokasi, tingkat pendidikan, kondisi ekonomi, atau kemampuan memahami teknologi.

## 2.3 Misi

1. Menghubungkan masyarakat dengan informasi dan peluang yang relevan.
2. Mempermudah akses terhadap program dan layanan resmi.
3. Mengidentifikasi potensi individu dan potensi daerah.
4. Menggunakan kecerdasan buatan untuk memahami permasalahan masyarakat.
5. Menyediakan rekomendasi yang dapat dipertanggungjawabkan.
6. Mengurangi kesenjangan akses informasi antara masyarakat perkotaan dan perdesaan.
7. Mendorong masyarakat agar mampu mengambil tindakan berdasarkan informasi yang benar.
8. Membangun ekosistem data peluang nasional yang terus diperbarui.

## 2.4 Tujuan Umum

Mengembangkan platform berbasis kecerdasan buatan yang mampu mengidentifikasi permasalahan masyarakat dan menghubungkannya dengan solusi, peluang, program, serta layanan yang tersedia dari sumber tepercaya.

## 2.5 Tujuan Khusus

- Membangun basis data peluang dan layanan yang terstruktur.
- Mengembangkan sistem klasifikasi permasalahan.
- Mengintegrasikan model AI untuk analisis kebutuhan.
- Mengembangkan mesin pencarian dan pencocokan peluang.
- Membangun sistem verifikasi informasi.
- Menghasilkan rencana tindakan berdasarkan kebutuhan pengguna.
- Menyediakan informasi yang mudah dipahami dan diakses.
- Mengukur dampak rekomendasi terhadap tindakan pengguna.

## 2.6 Nilai Utama Proyek

TEMUKAN AI dibangun berdasarkan tujuh prinsip:

1. **Problem-first:** dimulai dari permasalahan masyarakat.
2. **Official-first:** mengutamakan sumber resmi dan institusi terverifikasi.
3. **Action-oriented:** setiap rekomendasi memiliki langkah tindak lanjut.
4. **Inclusive:** mudah digunakan berbagai kelompok masyarakat.
5. **Low-cost:** dirancang untuk menghemat biaya akses informasi.
6. **Transparent:** sumber, status, dan alasan rekomendasi dapat diperiksa.
7. **Privacy-first:** data pribadi dikumpulkan seminimal mungkin.

---

# BAB III. RUANG LINGKUP DAN KATEGORI LAYANAN

## 3.1 Delapan Kategori Utama

### A. Usaha

Membantu masyarakat yang ingin memulai usaha atau memperoleh penghasilan mandiri.

Subkategori:

- Memulai usaha dari nol.
- Usaha dengan modal kecil.
- Bantuan dan pendampingan usaha.
- Perizinan usaha.
- Pengembangan produk.
- Pemasaran.
- Pelatihan kewirausahaan.
- Pengembangan UMKM.

### B. Pendidikan

Membantu masyarakat memperoleh akses pendidikan dan peningkatan keterampilan.

Subkategori:

- Beasiswa.
- Bantuan pendidikan.
- Pendidikan kesetaraan.
- Pendidikan tinggi.
- Pelatihan keterampilan.
- Sertifikasi kompetensi.
- Pendidikan anak.
- Pendidikan luar negeri.

### C. Pekerjaan

Membantu masyarakat memperoleh pekerjaan dan meningkatkan kompetensi.

Subkategori:

- Lowongan kerja.
- Pelatihan kerja.
- Magang.
- Sertifikasi profesi.
- Penempatan kerja.
- Pekerjaan luar negeri.
- Informasi karier.
- Peningkatan keterampilan.

### D. Hukum

Membantu masyarakat memahami dan menemukan akses layanan hukum.

Subkategori:

- Bantuan hukum gratis.
- Konsultasi hukum.
- Hukum keluarga.
- Pertanahan.
- Warisan.
- Ketenagakerjaan.
- Administrasi hukum.
- Perlindungan konsumen.

### E. Bisnis

Membantu pelaku usaha mengembangkan bisnis yang sudah berjalan.

Subkategori:

- Pembiayaan usaha.
- Investor.
- Kemitraan.
- Tender dan pengadaan.
- Digitalisasi bisnis.
- Ekspor.
- Distribusi.
- Pengembangan pasar.

### F. Pertanian

Membantu petani, peternak, nelayan, dan masyarakat perdesaan.

Subkategori:

- Bibit dan benih.
- Pupuk dan sarana produksi.
- Bantuan alat pertanian.
- Pelatihan pertanian.
- Peternakan.
- Perikanan.
- Pengolahan hasil pertanian.
- Akses pasar.
- Pendampingan penyuluh.

### G. Rumah

Membantu masyarakat mengakses informasi dan layanan perumahan.

Subkategori:

- Rumah subsidi.
- Renovasi rumah.
- Rumah tidak layak huni.
- Sanitasi.
- Air bersih.
- Pembiayaan perumahan.
- Administrasi pertanahan.
- Informasi perumahan.

### H. Pengelolaan Keuangan

Membantu individu dan keluarga meningkatkan kemampuan pengelolaan keuangan.

Subkategori:

- Pengelolaan pengeluaran.
- Perencanaan anggaran.
- Tabungan.
- Dana darurat.
- Pengelolaan utang.
- Literasi keuangan.
- Pembiayaan resmi.
- Pencegahan penipuan keuangan.

## 3.2 Kategori yang Bersifat Fleksibel

Satu permasalahan dapat terhubung dengan beberapa kategori.

Contoh:

Pengguna ingin mengolah hasil pertanian menjadi produk makanan.

Kategori terkait:

- Pertanian.
- Usaha.
- Bisnis.
- Pengelolaan Keuangan.

Sistem menggunakan relasi banyak-ke-banyak agar satu peluang dapat ditemukan melalui berbagai kategori yang relevan.

## 3.3 Jenis Solusi

Informasi yang disediakan TEMUKAN AI dikelompokkan berdasarkan jenis solusi:

- Bantuan.
- Subsidi.
- Beasiswa.
- Pelatihan.
- Pendanaan.
- Pembiayaan.
- Konsultasi.
- Pendampingan.
- Layanan pemerintah.
- Lowongan pekerjaan.
- Program pemberdayaan.
- Panduan dan prosedur.
- Kemitraan.
- Akses pasar.

---

# BAB IV. SOLUSI YANG DITAWARKAN

## 4.1 Konsep Utama

TEMUKAN AI menggunakan alur:

**Permasalahan → Analisis → Identifikasi Kebutuhan → Pencarian Peluang → Verifikasi → Pencocokan → Rencana Tindakan → Evaluasi**

Pengguna tidak harus mengetahui nama program atau lembaga yang dibutuhkan.

Mereka cukup menjelaskan kondisi dan tujuan yang ingin dicapai.

## 4.2 Alur Penggunaan

1. Pengguna membuka website TEMUKAN AI.
2. Pengguna menjelaskan permasalahannya.
3. Sistem memahami informasi yang diberikan.
4. AI mengidentifikasi kategori dan kebutuhan.
5. Sistem mencari informasi dari database.
6. Mesin verifikasi memeriksa status dan bukti sumber.
7. Mesin pencocokan menentukan relevansi peluang.
8. AI menjelaskan hasil rekomendasi.
9. Sistem menyusun langkah tindakan.
10. Pengguna dapat menyimpan peluang dan mencatat progres.

## 4.3 Fitur Utama

### 1. Problem Discovery

Fitur untuk memahami permasalahan melalui bahasa sehari-hari.

### 2. Opportunity Search

Mesin pencarian peluang berdasarkan kebutuhan, lokasi, sumber daya, dan persyaratan.

### 3. Official Information Verification

Menampilkan sumber, tanggal pemeriksaan, status verifikasi, dan bukti pendukung.

### 4. Personalized Matching

Mencocokkan peluang dengan kondisi pengguna.

### 5. Local Potential Discovery

Mengidentifikasi potensi wilayah berdasarkan data resmi, kondisi yang diberikan pengguna, dan informasi lokal yang telah diperiksa.

### 6. Action Plan Generator

Membuat rencana tindakan yang dapat dilaksanakan.

### 7. Deadline Monitoring

Memantau masa berlaku peluang dan tenggat pendaftaran.

### 8. Progress Tracking

Membantu pengguna mencatat tindakan dan hasil.

### 9. User Feedback

Mengumpulkan umpan balik untuk meningkatkan kualitas sistem.

### 10. Regional Opportunity Dashboard

Menyediakan gambaran kebutuhan dan peluang berdasarkan wilayah menggunakan data agregat yang aman.

---

# BAB V. ARSITEKTUR TEKNOLOGI

## 5.1 Pendekatan Arsitektur

Sistem menggunakan pendekatan modular monolith pada tahap awal.

Pendekatan ini dipilih karena:

- Lebih sederhana untuk dikembangkan.
- Cocok untuk tim kecil.
- Memudahkan pengelolaan database.
- Mengurangi kompleksitas infrastruktur.
- Memungkinkan pemisahan layanan ketika sistem berkembang.

## 5.2 Diagram Arsitektur

```mermaid
flowchart TB
    USER["Masyarakat Indonesia"]

    subgraph CHANNEL["USER EXPERIENCE"]
      WEB["Mobile First Website"]
      DASH["User Dashboard"]
      ADMIN["Admin Dashboard"]
      WA["WhatsApp - Future"]
    end

    subgraph BACKEND["APPLICATION LAYER"]
      API["FastAPI Backend"]
      AUTH["Authentication"]
      PROBLEM["Problem Management"]
      CATEGORY["Category Engine"]
      MATCH["Matching Engine"]
      ACTION["Action Plan Engine"]
      TRACK["Progress & Reminder"]
    end

    subgraph AI["AI INTELLIGENCE"]
      QW["QwenWork Orchestrator"]
      P["Problem Understanding"]
      D["Opportunity Discovery"]
      V["Verification Assistant"]
      R["Recommendation"]
      A["Action Plan Agent"]
    end

    subgraph DATA["DATA LAYER"]
      DB[("PostgreSQL")]
      VECTOR[("pgvector")]
      FILE[("Object Storage")]
    end

    subgraph INGESTION["DATA INGESTION"]
      SOURCE["Official Sources"]
      COLLECT["Data Collector"]
      NORMAL["Normalization"]
      REVIEW["Human Review"]
      PUBLISH["Approved Data"]
    end

    USER --> WEB
    USER --> WA
    WEB --> API
    DASH --> API
    ADMIN --> API

    API --> AUTH
    API --> PROBLEM
    API --> CATEGORY
    API --> MATCH
    API --> ACTION
    API --> TRACK

    PROBLEM --> QW
    QW --> P
    QW --> D
    D --> V
    V --> R
    R --> A

    MATCH --> DB
    MATCH --> VECTOR
    TRACK --> DB
    API --> FILE

    SOURCE --> COLLECT
    COLLECT --> NORMAL
    NORMAL --> REVIEW
    REVIEW --> PUBLISH
    PUBLISH --> DB
```

## 5.3 Lapisan Sistem

### A. User Experience Layer

Menyediakan antarmuka pengguna.

Teknologi:

- Next.js.
- TypeScript.
- Tailwind CSS.
- Responsive web design.

### B. Application Layer

Mengelola proses bisnis.

Teknologi:

- Python.
- FastAPI.
- REST API.
- Background worker.

### C. AI Intelligence Layer

Mengelola proses pemahaman dan rekomendasi.

Komponen:

- Qwen Language Model.
- QwenWork Orchestration.
- Prompt dan structured output.
- Semantic search.
- AI evaluation.

### D. Data Layer

Menyimpan informasi dan bukti.

Teknologi:

- PostgreSQL.
- Supabase.
- pgvector.
- Object storage.

### E. Data Ingestion Layer

Mengumpulkan, membersihkan, memeriksa, dan menerbitkan informasi.

Komponen:

- Source registry.
- Data connectors.
- Normalization.
- Deduplication.
- Verification workflow.
- Human review.

## 5.4 Lima Agen AI Utama

**Agent 1 — Problem Understanding Agent**

Memahami permasalahan dan kebutuhan pengguna.

**Agent 2 — Opportunity Discovery Agent**

Menemukan peluang dari database dan sumber yang diizinkan.

**Agent 3 — Verification Agent**

Membantu memeriksa informasi, sumber, persyaratan, dan status peluang.

**Agent 4 — Matching & Recommendation Agent**

Mencocokkan peluang dengan kondisi pengguna berdasarkan aturan dan relevansi.

**Agent 5 — Action Plan & Follow-up Agent**

Menyusun rencana tindakan dan tindak lanjut.

Semua agen bekerja dengan batasan akses dan kewenangan yang ditentukan. AI tidak diberi kewenangan untuk menerbitkan peluang tanpa proses verifikasi yang diwajibkan.

## 5.5 Rancangan Database

Entitas utama:

| Tabel | Fungsi |
|---|---|
| users | Akun pengguna |
| user_profiles | Profil dan kondisi pengguna |
| user_problems | Permasalahan yang disampaikan |
| categories | Kategori dan subkategori |
| organizations | Identitas penyelenggara |
| sources | Daftar sumber informasi |
| source_evidence | Bukti informasi |
| opportunities | Data peluang |
| opportunity_categories | Relasi peluang dan kategori |
| opportunity_regions | Wilayah cakupan |
| eligibility_rules | Persyaratan peluang |
| application_steps | Prosedur pendaftaran |
| opportunity_versions | Riwayat perubahan |
| verification_logs | Riwayat verifikasi |
| admin_reviews | Persetujuan publikasi |
| match_results | Hasil pencocokan |
| action_plans | Rencana tindakan |
| action_tasks | Daftar tugas |
| saved_opportunities | Peluang tersimpan |
| notifications | Pemberitahuan |
| user_consents | Persetujuan pengguna |
| feedback | Umpan balik |
| audit_logs | Riwayat aktivitas |
| ai_runs | Riwayat pemrosesan AI |

Struktur database akan dikembangkan melalui SQL migrations dan menerapkan foreign key, indeks, validasi, Row Level Security, serta audit log.

## 5.6 Mesin Pencocokan

Sistem menggunakan dua mekanisme:

1. Structured search untuk memeriksa persyaratan yang terukur.
2. Semantic search untuk menemukan informasi berdasarkan makna permasalahan.

Skor relevansi awal dapat mempertimbangkan:

| Faktor | Bobot awal |
|---|---:|
| Kesesuaian kebutuhan | 25% |
| Kesesuaian lokasi | 20% |
| Kesesuaian sumber daya | 20% |
| Kesesuaian kemampuan dan modal | 15% |
| Kelayakan persyaratan | 15% |
| Keterkinian informasi | 5% |
| Total | 100% |

Bobot merupakan parameter awal yang perlu dievaluasi menggunakan hasil uji coba.

Persyaratan wajib tidak boleh diabaikan hanya karena skor relevansi tinggi.

Sistem harus membedakan hasil yang memenuhi syarat, berpotensi memenuhi syarat, belum cukup informasi, dan tidak memenuhi syarat.

---

# BAB VI. SUMBER DATA DAN VERIFIKASI

## 6.1 Prinsip Pengumpulan Data

TEMUKAN AI mengutamakan:

1. Instansi pemerintah.
2. Lembaga pendidikan resmi.
3. Lembaga pelatihan terverifikasi.
4. Institusi sosial yang dapat diperiksa.
5. Perusahaan dan penyelenggara program yang identitasnya telah diverifikasi.
6. Data terbuka pemerintah.

Penggunaan data harus memperhatikan izin, ketentuan akses, lisensi, dan kebijakan masing-masing sumber.

Sistem tidak akan melewati CAPTCHA, login, pembatasan akses, atau mekanisme perlindungan situs.

## 6.2 Sumber Awal

| Sumber | Kegunaan | Situs |
|---|---|---|
| SatuBeasiswa | Informasi beasiswa | https://satubeasiswa.kemdiktisaintek.go.id/ |
| Kemdiktisaintek | Informasi pendidikan dan beasiswa | https://beasiswa.kemdiktisaintek.go.id/ |
| Skillhub Kemnaker | Pelatihan vokasi | https://skillhub.kemnaker.go.id/ |
| Karirhub Kemnaker | Informasi pekerjaan | https://karirhub.kemnaker.go.id/ |
| Portal Perlinsos | Informasi layanan perlindungan sosial | https://perlinsos.kemensos.go.id/ |
| Cek Bansos | Prosedur pengecekan bantuan sosial | https://cekbansos.kemensos.go.id/ |
| Satu Data Indonesia | Data terbuka pemerintah | https://data.go.id/ |

Daftar tersebut merupakan titik awal pengembangan, bukan pernyataan bahwa seluruh sumber telah menyediakan API atau memberikan izin pengambilan data otomatis.

Data pribadi penerima bantuan dan data sosial yang aksesnya dibatasi tidak boleh dikumpulkan atau dipublikasikan secara sembarangan.

## 6.3 Tingkat Kepercayaan Data

| Tingkat | Keterangan | Kebijakan |
|---|---|---|
| A | Sumber pemerintah resmi | Dapat diterbitkan setelah verifikasi |
| B | Institusi terverifikasi | Dapat diterbitkan setelah pemeriksaan |
| C | Belum terverifikasi | Tidak ditampilkan sebagai peluang resmi |

## 6.4 Siklus Verifikasi

1. Sumber didaftarkan.
2. Data diambil dengan metode yang diizinkan.
3. Bukti asli disimpan.
4. AI melakukan ekstraksi.
5. Data dinormalisasi.
6. Duplikasi diperiksa.
7. Persyaratan dan tanggal divalidasi.
8. Admin melakukan pemeriksaan.
9. Data yang disetujui dipublikasikan.
10. Sistem melakukan pemeriksaan ulang.

Setiap informasi publik harus memiliki:

- Nama penyelenggara.
- Judul peluang.
- Deskripsi.
- Persyaratan.
- Wilayah cakupan.
- Tautan resmi.
- Tanggal sumber diperiksa.
- Status informasi.
- Bukti pendukung.

---

# BAB VII. IMPLEMENTASI DAN PILOT PROJECT

## 7.1 Strategi Implementasi

Implementasi dilakukan bertahap agar sistem dapat diuji sebelum diperluas secara nasional.

Tahap awal difokuskan pada:

- Pengembangan fondasi teknologi.
- Pengumpulan data peluang.
- Pengujian delapan kategori.
- Pengujian sistem AI.
- Pengujian pengalaman pengguna.
- Evaluasi manfaat terhadap masyarakat.

## 7.2 Wilayah Pengujian

Rancangan awal pengujian menggunakan lima klaster geografis:

| Klaster | Kota acuan | Tujuan |
|---|---|---|
| Sumatra | Medan | Menguji kebutuhan wilayah barat |
| Jawa | Bandung | Menguji kebutuhan wilayah perkotaan dan perdesaan |
| Kalimantan | Pontianak | Menguji kebutuhan wilayah tengah |
| Sulawesi | Makassar | Menguji kebutuhan wilayah timur |
| Indonesia Timur | Ambon | Menguji kebutuhan wilayah kepulauan |

Kota-kota tersebut merupakan acuan rekrutmen dan pengujian, bukan pernyataan adanya mitra atau lokasi implementasi yang telah disepakati.

Pengujian awal direncanakan melibatkan 50–100 pengguna.

Jumlah tersebut merupakan sampel uji coba awal dan tidak dimaksudkan sebagai sampel representatif seluruh penduduk Indonesia.

## 7.3 Contoh Pilot: Cianjur Selatan

Sebagai contoh implementasi, TEMUKAN AI akan menguji kasus masyarakat perdesaan yang ingin memulai usaha dengan keterbatasan modal.

Contoh tahapan:

1. Pengguna menjelaskan kondisi.
2. Sistem mengidentifikasi kategori Usaha dan Pertanian.
3. Sistem memahami ketersediaan pekarangan dan sumber daya.
4. Sistem mencari informasi pertanian dan pendampingan resmi.
5. Sistem menghasilkan beberapa alternatif usaha.
6. Sistem menyusun estimasi biaya dan risiko.
7. Sistem memberikan langkah mencari calon pembeli.
8. Pengguna melaporkan hasil percobaan.

Contoh rekomendasi yang dapat diuji:

- Pembibitan sayuran.
- Budidaya sayuran pekarangan.
- Pengumpulan hasil kebun berdasarkan pesanan.

Rekomendasi tersebut harus divalidasi dengan kondisi lapangan, permintaan pasar, dan masukan penyuluh atau pihak yang kompeten.

## 7.4 Tahapan Pengembangan

### Fase 1 — Fondasi Sistem

- Penyusunan kebutuhan produk.
- Struktur repository.
- Database dan SQL migrations.
- Kategori dan subkategori.
- Source registry.
- Backend API.
- Website mobile-first.
- Dashboard admin.

### Fase 2 — Integrasi Kecerdasan Buatan

- Integrasi Qwen.
- Integrasi QwenWork.
- Problem Understanding Agent.
- Opportunity Discovery Agent.
- Verification Workflow.
- Matching Engine.
- Action Plan Generator.

### Fase 3 — Pilot Project

- Pengumpulan data.
- Pengujian delapan kategori.
- Uji coba lintas wilayah.
- Pengujian akses internet terbatas.
- Evaluasi rekomendasi.
- Evaluasi kepuasan pengguna.

### Fase 4 — Pengembangan Nasional

- Perluasan sumber informasi.
- Integrasi WhatsApp.
- Pengembangan layanan daerah.
- Penambahan mitra institusi.
- Pengembangan analitik regional.
- Peningkatan kapasitas infrastruktur.

## 7.5 Jadwal Pelaksanaan

Estimasi jadwal awal:

| Fase | Durasi | Keluaran |
|---|---|---|
| Perencanaan dan desain | 2 minggu | Dokumen kebutuhan dan desain teknis |
| Fondasi database dan backend | 3–4 minggu | Database dan API |
| Frontend dan dashboard | 3 minggu | Website dan dashboard |
| Integrasi AI | 3–4 minggu | Workflow AI dan matching |
| Pengujian dan verifikasi | 2 minggu | Hasil pengujian dan perbaikan |
| Pilot project | 4 minggu | Laporan uji coba |
| Evaluasi | 1 minggu | Rekomendasi pengembangan |

Estimasi keseluruhan sekitar 18–20 minggu, dengan kemungkinan perubahan berdasarkan kapasitas tim, akses sumber data, integrasi teknologi, dan hasil pengujian.

---

# BAB VIII. SUMBER DAYA DAN ORGANISASI PELAKSANA

## 8.1 Struktur Tim

| Posisi | Tanggung jawab |
|---|---|
| Project Lead | Strategi, koordinasi, dan keputusan proyek |
| Product & Research Lead | Riset kebutuhan dan validasi solusi |
| Backend & Data Engineer | Database, API, dan integrasi data |
| AI Engineer | Model AI dan orkestrasi QwenWork |
| Frontend Engineer | Website dan dashboard |
| Data Verification Officer | Pemeriksaan dan publikasi informasi |
| Community Liaison | Hubungan dengan masyarakat dan lembaga lokal |

Untuk tahap awal, beberapa peran dapat dirangkap sesuai kapasitas tim.

## 8.2 Mitra Potensial

TEMUKAN AI membuka peluang kerja sama dengan:

- Kementerian dan lembaga pemerintah.
- Pemerintah provinsi dan kabupaten.
- Perguruan tinggi.
- Balai penyuluhan pertanian.
- Lembaga pelatihan.
- Organisasi pemberdayaan masyarakat.
- Komunitas UMKM.
- Kelompok tani.
- Lembaga bantuan hukum.
- Institusi sosial.
- Mitra teknologi.

Seluruh pihak di atas merupakan calon mitra potensial. Kerja sama hanya dinyatakan resmi setelah terdapat persetujuan atau dokumen kesepakatan.

## 8.3 Kebutuhan Infrastruktur

- Hosting aplikasi.
- Database terkelola.
- Penyimpanan dokumen dan bukti.
- Layanan model AI.
- Layanan orkestrasi AI.
- Domain dan sertifikat keamanan.
- Monitoring dan pencatatan aktivitas.
- Backup dan pemulihan data.
- Koneksi internet untuk operasional.

---

# BAB IX. RENCANA ANGGARAN

## 9.1 Prinsip Anggaran

Anggaran disusun berdasarkan kebutuhan implementasi, bukan berdasarkan asumsi jumlah dana yang sudah tersedia.

Biaya aktual akan ditentukan setelah:

- Penentuan ukuran tim.
- Penetapan durasi kontrak.
- Pemilihan penyedia infrastruktur.
- Pemilihan model AI.
- Pemeriksaan biaya penggunaan API.
- Penentuan skala data dan pengguna.
- Penetapan kebutuhan operasional pilot.

## 9.2 Komponen Anggaran

| No. | Komponen | Keterangan |
|---|---|---|
| 1 | Analisis dan desain | Riset kebutuhan, UX, arsitektur |
| 2 | Pengembangan backend | API dan logika aplikasi |
| 3 | Pengembangan frontend | Website dan dashboard |
| 4 | Integrasi AI | Qwen, QwenWork, evaluasi |
| 5 | Infrastruktur | Hosting, database, storage |
| 6 | Pengumpulan data | Registrasi sumber dan normalisasi |
| 7 | Verifikasi data | Pemeriksaan dan persetujuan |
| 8 | Pengujian | QA, keamanan, dan evaluasi |
| 9 | Pilot project | Rekrutmen dan pendampingan pengguna |
| 10 | Dokumentasi | Dokumentasi teknis dan operasional |
| 11 | Operasional | Komunikasi, administrasi, dan koordinasi |
| 12 | Cadangan | Biaya tidak terduga |

## 9.3 Model Pembiayaan

Sumber pembiayaan yang dapat dijajaki:

1. Hibah inovasi dan teknologi.
2. Program kompetisi atau hackathon.
3. Program tanggung jawab sosial perusahaan.
4. Kerja sama pemerintah.
5. Pendanaan riset perguruan tinggi.
6. Hibah lembaga sosial.
7. Pendanaan investor berdampak sosial.
8. Kemitraan teknologi.

Rincian nominal anggaran akan disusun dalam Rencana Anggaran Biaya (RAB) tersendiri setelah kebutuhan personel, harga layanan, dan ruang lingkup pilot ditetapkan.

## 9.4 Prinsip Akses Masyarakat

Pada tahap awal, pencarian informasi dasar dan penjelasan peluang dirancang agar dapat diakses masyarakat tanpa biaya konsultasi.

Setiap kemungkinan model pendapatan harus tetap menjaga akses masyarakat berpenghasilan rendah dan tidak memengaruhi objektivitas rekomendasi.

---

# BAB X. KEAMANAN, ETIKA, DAN TATA KELOLA

## 10.1 Perlindungan Data Pribadi

Sistem akan dirancang dengan memperhatikan Undang-Undang Nomor 27 Tahun 2022 tentang Pelindungan Data Pribadi serta ketentuan hukum lain yang relevan.

Prinsip penerapan:

- Minimasi data.
- Persetujuan pengguna.
- Pembatasan akses.
- Pengamanan transmisi.
- Pengaturan masa penyimpanan.
- Penghapusan data sesuai kebijakan.
- Pengendalian penggunaan data oleh pihak ketiga.
- Transparansi pemrosesan AI.

NIK, data penerima bantuan, informasi rekening, dan informasi sensitif lainnya tidak akan diminta untuk pencarian peluang umum.

## 10.2 Keamanan Sistem

Kontrol teknis:

- HTTPS/TLS.
- Authentication.
- Role-Based Access Control.
- Row Level Security.
- Validasi input.
- Rate limiting.
- Audit logs.
- Backup berkala.
- Pemantauan kesalahan.
- Pengamanan API key.
- Pengujian keamanan.

## 10.3 Etika Penggunaan AI

TEMUKAN AI tidak boleh:

1. Mengarang program bantuan.
2. Menampilkan informasi kedaluwarsa sebagai peluang aktif.
3. Menjamin pengguna pasti menerima bantuan.
4. Mengubah persyaratan resmi tanpa bukti.
5. Menyimpulkan kelayakan hukum atau administratif tanpa dasar.
6. Memberikan nasihat hukum atau keuangan profesional seolah-olah merupakan keputusan resmi.
7. Menggunakan data pribadi tanpa dasar pemrosesan yang sesuai.
8. Mempublikasikan data yang belum melalui proses verifikasi.

Untuk bidang hukum, keuangan, dan persoalan berisiko tinggi, sistem harus menjelaskan batasan informasi dan mengarahkan pengguna kepada lembaga atau tenaga profesional yang berwenang.

## 10.4 Pengawasan Manusia

Keputusan publikasi data, penanganan laporan informasi salah, dan perubahan status peluang harus memiliki mekanisme pemeriksaan manusia.

AI berfungsi membantu proses, bukan menggantikan tanggung jawab penyelenggara.

---

# BAB XI. INDIKATOR KEBERHASILAN DAN DAMPAK

## 11.1 Indikator Teknis

Target awal:

| Indikator | Target |
|---|---:|
| Kategori utama | 8 |
| Sumber informasi terdaftar | 7 |
| Peluang terverifikasi | 30–50 |
| Bukti sumber pada data publik | 100% |
| Pengguna uji coba | 50–100 |
| Kesalahan kritis pada sampel pengujian | 0 |
| Ketersediaan dokumentasi API | 100% endpoint MVP |

## 11.2 Indikator Pengalaman Pengguna

- Pengguna memahami hasil rekomendasi.
- Pengguna dapat menemukan informasi sumber.
- Pengguna memahami persyaratan peluang.
- Pengguna mengetahui langkah selanjutnya.
- Pengguna dapat menggunakan sistem tanpa pendampingan intensif.
- Pengguna dapat memberikan umpan balik.

Target awal: minimal 80% peserta pengujian dapat memahami tindakan berikutnya setelah menggunakan sistem.

## 11.3 Indikator Dampak Sosial

Indikator dampak yang akan diukur:

1. Jumlah pengguna yang menemukan peluang baru.
2. Jumlah pengguna yang menghubungi lembaga terkait.
3. Jumlah pengguna yang mengikuti pelatihan.
4. Jumlah pengguna yang mengajukan pendaftaran.
5. Jumlah pengguna yang memperoleh pendampingan.
6. Jumlah pengguna yang memulai atau mengembangkan usaha.
7. Jumlah pengguna yang berhasil mengakses layanan.
8. Jumlah tindakan nyata yang dapat diverifikasi.

TEMUKAN AI akan membedakan antara rekomendasi yang diberikan, tindakan yang dilaporkan, dan hasil yang telah diverifikasi. Ketiganya tidak boleh dianggap sebagai ukuran keberhasilan yang sama.

## 11.4 Evaluasi Dampak

Evaluasi dilakukan melalui:

- Survei sebelum dan sesudah penggunaan.
- Wawancara pengguna.
- Analisis aktivitas sistem.
- Pelaporan tindak lanjut.
- Verifikasi hasil dengan persetujuan pengguna.
- Analisis tingkat keberhasilan rekomendasi.

Tujuan evaluasi adalah memastikan bahwa platform memberikan manfaat nyata, bukan sekadar meningkatkan jumlah interaksi dengan AI.

---

# BAB XII. RISIKO DAN MITIGASI

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Informasi tidak akurat | Pengguna salah mengambil tindakan | Verifikasi sumber dan bukti |
| Informasi kedaluwarsa | Peluang tidak dapat diakses | Pemeriksaan status berkala |
| Akses sumber dibatasi | Pengumpulan data terhambat | API resmi, kerja sama, dan pengumpulan manual |
| Kesalahan AI | Rekomendasi tidak tepat | Rule engine dan evaluasi manusia |
| Kebocoran data | Kerugian pengguna | RLS, enkripsi, audit, dan minimasi data |
| Internet terbatas | Pengguna kesulitan mengakses | Desain ringan dan optimasi jaringan |
| Rendahnya literasi digital | Sistem sulit digunakan | Antarmuka sederhana dan panduan |
| Kurangnya calon mitra | Implementasi daerah terhambat | Kemitraan bertahap |
| Biaya operasional meningkat | Keberlanjutan terganggu | Optimasi penggunaan AI dan infrastruktur |
| Rendahnya kepercayaan | Pengguna enggan menggunakan | Transparansi sumber dan status verifikasi |

---

# BAB XIII. KEBERLANJUTAN PROYEK

## 13.1 Keberlanjutan Teknologi

Arsitektur dirancang modular agar dapat dikembangkan tanpa harus membangun ulang sistem utama.

Pengembangan berikutnya dapat meliputi:

- Penambahan sumber informasi.
- Peningkatan model AI.
- Penambahan bahasa daerah secara bertahap.
- Integrasi WhatsApp.
- Pengembangan aplikasi mobile.
- Pemetaan peluang daerah.
- Integrasi dengan lembaga mitra.

## 13.2 Keberlanjutan Data

Basis data peluang akan dipelihara melalui:

- Pemeriksaan berkala.
- Pembaruan status.
- Penghapusan data kedaluwarsa.
- Penambahan bukti sumber.
- Pengelolaan riwayat perubahan.
- Evaluasi kualitas informasi.

## 13.3 Keberlanjutan Operasional

Operasional jangka panjang dapat dikembangkan melalui kombinasi:

- Kemitraan institusi.
- Hibah.
- Pendanaan program sosial.
- Kerja sama riset.
- Dukungan perusahaan teknologi.
- Layanan khusus institusi yang tidak mengurangi akses dasar masyarakat.

## 13.4 Pengembangan Ekosistem

Dalam jangka panjang, TEMUKAN AI berpotensi menjadi penghubung antara:

- Masyarakat.
- Pemerintah.
- Perguruan tinggi.
- Pelaku usaha.
- Lembaga pendidikan.
- Kelompok tani.
- Lembaga sosial.
- Penyedia layanan resmi.

---

# BAB XIV. KEUNGGULAN DAN NILAI INOVASI

## 14.1 Perbedaan dengan Mesin Pencari Konvensional

| Mesin pencari konvensional | TEMUKAN AI |
|---|---|
| Mencari berdasarkan kata kunci | Memulai dari permasalahan |
| Pengguna harus mengetahui istilah | Pengguna cukup bercerita |
| Menampilkan banyak tautan | Menyusun solusi yang relevan |
| Tidak selalu memahami kondisi pengguna | Mempertimbangkan profil dan sumber daya |
| Sumber tersebar | Data dikelola dalam satu sistem |
| Hasil berupa informasi | Hasil berupa rekomendasi dan tindakan |
| Tidak selalu memantau tindak lanjut | Mendukung progres dan pengingat |

## 14.2 Nilai Inovasi

Inovasi TEMUKAN AI terletak pada integrasi beberapa kemampuan:

1. Problem understanding.
2. Opportunity discovery.
3. Official information verification.
4. Personalized matching.
5. Local potential discovery.
6. Action planning.
7. Outcome tracking.

Gabungan kemampuan tersebut diarahkan untuk mengubah akses informasi menjadi akses terhadap peluang yang dapat ditindaklanjuti.

## 14.3 Dampak yang Diharapkan

**Bagi masyarakat:**

- Lebih mudah menemukan peluang.
- Lebih memahami program yang tersedia.
- Memperoleh panduan yang sesuai kebutuhan.
- Mengurangi waktu pencarian informasi.
- Mendapatkan akses ke lembaga yang tepat.

**Bagi pemerintah dan institusi:**

- Memperluas jangkauan informasi program.
- Membantu masyarakat memahami persyaratan.
- Memperoleh gambaran kebutuhan masyarakat secara agregat.
- Menemukan kesenjangan akses informasi.

**Bagi daerah:**

- Membantu menghubungkan potensi lokal dengan peluang ekonomi.
- Mendukung pemberdayaan masyarakat.
- Mempermudah penyebaran informasi program.
- Membantu identifikasi kebutuhan berdasarkan wilayah.

---

# BAB XV. PENUTUP

TEMUKAN AI merupakan inisiatif pengembangan teknologi kecerdasan buatan yang berorientasi pada penyelesaian permasalahan masyarakat.

Proyek ini berangkat dari pemahaman bahwa banyak peluang sebenarnya telah tersedia, tetapi belum tentu diketahui, dipahami, atau dapat diakses oleh seluruh masyarakat.

Melalui pendekatan berbasis permasalahan, data yang terverifikasi, kecerdasan buatan, dan sistem rekomendasi yang dapat ditindaklanjuti, TEMUKAN AI diharapkan dapat menjadi jembatan antara kebutuhan masyarakat dan berbagai solusi yang tersedia.

Pengembangan proyek ini tidak hanya berorientasi pada teknologi, tetapi juga pada manfaat sosial, pemerataan akses informasi, pemberdayaan ekonomi, dan peningkatan kualitas kehidupan masyarakat Indonesia.

Dengan dukungan teknologi, institusi, pemerintah, komunitas, serta mitra strategis, TEMUKAN AI diharapkan dapat berkembang menjadi jaringan akses peluang nasional yang inklusif, transparan, dan berkelanjutan.

**TEMUKAN AI — Karena setiap orang berhak mengetahui peluang yang tersedia dan memiliki kesempatan untuk memperbaiki kehidupannya.**

---

# LAMPIRAN A. CONTOH HASIL ANALISIS TEMUKAN AI

## Studi Kasus: Memulai Usaha di Sindangbarang, Cianjur

### Profil Pengguna

| Atribut | Informasi |
|---|---|
| Usia | 45 tahun |
| Kecamatan | Sindangbarang |
| Kabupaten | Cianjur |
| Modal | Belum tersedia |
| Lahan | 10–30 m² |
| Air | Tersedia sepanjang tahun |
| Sinar matahari | Lebih dari 5 jam |
| Tenaga | Dikelola sendiri |

### Hasil Analisis

Kategori utama: Usaha.

Kategori pendukung:

- Pertanian.
- Bisnis.
- Pengelolaan Keuangan.

### Kebutuhan

- Pengetahuan memulai usaha.
- Pemanfaatan pekarangan.
- Akses bibit.
- Calon pembeli.
- Pendampingan.
- Perencanaan keuangan sederhana.

### Rekomendasi Awal

1. Pembibitan sayuran.
2. Budidaya sayuran daun.
3. Penjualan hasil kebun berdasarkan pesanan.

### Tindakan

1. Konsultasi dengan penyuluh pertanian.
2. Survei calon pembeli.
3. Memeriksa harga bahan dan bibit.
4. Memulai produksi kecil.
5. Mengukur hasil dan keuntungan.
6. Mengembangkan usaha berdasarkan permintaan pasar.

Studi kasus ini merupakan contoh desain penggunaan sistem. Hasil rekomendasi dan angka keuangan harus divalidasi dengan kondisi lapangan sebelum menjadi panduan operasional.

---

# LAMPIRAN B. DOKUMEN TEKNIS YANG AKAN DIKEMBANGKAN

| No. | Dokumen | Keluaran |
|---|---|---|
| 1 | Product Requirements Document | Spesifikasi kebutuhan produk |
| 2 | Software Architecture Document | Arsitektur sistem |
| 3 | Database Design Document | ERD dan struktur database |
| 4 | SQL Migration | Implementasi database |
| 5 | API Specification | Kontrak endpoint |
| 6 | AI Workflow Specification | Desain agen dan orkestrasi |
| 7 | Data Governance Policy | Kebijakan pengumpulan dan verifikasi |
| 8 | Security Design | Keamanan dan privasi |
| 9 | User Interface Specification | Desain website dan dashboard |
| 10 | Test Plan | Pengujian sistem |
| 11 | Deployment Guide | Panduan instalasi |
| 12 | Operational Manual | Panduan pengelolaan |

---

# LAMPIRAN C. IDENTITAS PENGUSUL

**Nama Pengusul:** [Isi nama]

**Nama Tim/Organisasi:** [Isi nama tim atau organisasi]

**Alamat:** [Isi alamat]

**Email:** [Isi email]

**Nomor Kontak:** [Isi nomor kontak]

**Website:** [Isi jika tersedia]

**Penanggung Jawab Proyek:** [Isi nama]

---

# PERNYATAAN PENGUSUL

Dengan ini kami menyatakan bahwa proposal pengembangan TEMUKAN AI disusun sebagai rencana pengembangan teknologi yang berorientasi pada kepentingan masyarakat dan peningkatan akses terhadap peluang serta layanan yang tersedia.

Kami berkomitmen untuk mengembangkan sistem dengan memperhatikan akurasi informasi, transparansi sumber, perlindungan data pribadi, keamanan sistem, dan tanggung jawab penggunaan kecerdasan buatan.

Kami terbuka terhadap kerja sama, pendampingan, pengujian, serta evaluasi bersama pihak pemerintah, institusi pendidikan, komunitas, dan mitra strategis.

**Tempat, Tanggal:** __________________________

**Pengusul / Penanggung Jawab**

Nama: __________________________

Jabatan: ________________________

Tanda Tangan: ___________________