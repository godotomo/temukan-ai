# TEMUKAN AI — Product Requirements Document

- Versi: 0.1 (baseline awal)
- Status: Draft untuk validasi
- Produk pertama: Mobile Web / PWA
- Kanal berikutnya: Android Kotlin
- Backend: FastAPI, API-first
- Database: PostgreSQL

## 1. Ringkasan

TEMUKAN AI membantu masyarakat menemukan peluang, program, dan layanan yang relevan dengan masalah serta kondisi mereka. Pengguna dapat mencari berdasarkan kategori atau menceritakan masalah dengan bahasa sehari-hari. Sistem menyusun kebutuhan terstruktur, mencari katalog peluang yang memiliki sumber dan bukti, menjelaskan relevansi, lalu membantu pengguna menyusun langkah tindak lanjut.

TEMUKAN AI bukan instansi pemerintah, bukan penentu penerima bantuan, bukan penyelenggara program, dan bukan pengganti tenaga profesional.

## 2. Visi dan tujuan

**Visi:** memperluas akses masyarakat Indonesia terhadap solusi, peluang, dan layanan yang relevan melalui teknologi inklusif dan dapat dipertanggungjawabkan.

Tujuan:
1. Mempermudah pencarian program dan layanan.
2. Mengurangi hambatan informasi, khususnya di wilayah dengan literasi digital/konektivitas terbatas.
3. Menampilkan sumber, persyaratan, wilayah, dan masa berlaku secara transparan.
4. Mengubah rekomendasi menjadi langkah praktis.
5. Menjaga kualitas dan keterkinian katalog.
6. Menyediakan fondasi API yang dapat dipakai web dan Android.

Bukan tujuan MVP: menentukan/menjamin penerimaan bantuan, mengajukan permohonan atas nama pengguna, mengumpulkan data penerima bantuan individual secara massal, bypass akses terbatas, atau mengintegrasikan seluruh instansi sekaligus.

## 3. Pengguna dan peran

| Peran | Kebutuhan |
|---|---|
| Guest | Cari informasi publik tanpa akun |
| User | Simpan profil, masalah, peluang, dan rencana |
| Content editor | Membuat/memperbarui draf peluang |
| Verifier | Memeriksa sumber, bukti, syarat, wilayah, masa berlaku |
| Publisher | Menyetujui/menolak publikasi |
| Regional operator | Mengelola konten sesuai wilayah dan kewenangan |
| Admin | Mengelola konfigurasi dan akses |
| Auditor | Memeriksa jejak aktivitas sesuai kewenangan |

Pemisahan editor, verifikator, dan publisher dianjurkan. Terapkan least privilege.

## 4. Delapan kategori

1. Usaha — memulai usaha, perizinan, pengembangan.
2. Pendidikan — beasiswa, sekolah, kuliah, pelatihan.
3. Pekerjaan — lowongan, vokasi, sertifikasi.
4. Hukum — informasi hukum, bantuan hukum, pengaduan.
5. Bisnis — pemasaran, kemitraan, perdagangan.
6. Pertanian — tanaman, pembibitan, peternakan, perikanan.
7. Rumah — perumahan, perbaikan rumah, permukiman.
8. Pengelolaan Keuangan — anggaran, tabungan, literasi, pembiayaan.

Kategori bersifat many-to-many: satu masalah/peluang dapat terhubung ke beberapa kategori.

## 5. Prinsip produk

- Mobile-first, bahasa sederhana, aksesibilitas.
- Pencarian dasar tanpa akun.
- Data pribadi dikumpulkan seminimal mungkin dan bertahap.
- Sumber dan tanggal verifikasi terlihat.
- Pisahkan skor relevansi dari status kelayakan.
- Informasi yang tidak diketahui ditandai unknown, tidak ditebak.
- AI membantu ekstraksi/pencarian/penjelasan; aturan deterministik menangani syarat yang dapat diuji.
- Publikasi konten penting melalui pemeriksaan manusia.
- Backend dan kontrak API tidak bergantung pada kanal aplikasi.

## 6. Ruang lingkup MVP

### In scope
- Mobile web responsif.
- Beranda, pencarian, kategori, detail peluang.
- Delapan kategori tersedia pada taxonomy.
- Formulir cerita masalah.
- Profil opsional dan bertahap.
- Katalog peluang dengan sumber dan status publikasi.
- Panel admin minimal untuk draf/review/publikasi.
- Filter kategori dan wilayah.
- Matching awal berbasis aturan dan filter.
- Rencana tindakan sederhana.
- Bookmark pengguna terdaftar.
- Audit dasar dan OpenAPI.

### Out of scope
- Android native dan WhatsApp bot.
- Semua konektor pemerintah.
- Penetapan otomatis kelayakan bantuan.
- Pengajuan formulir resmi otomatis.
- Pembayaran/pencairan dana.
- Analitik prediktif nasional.
- Offline sync penuh.

## 7. Alur utama

### A. Pencarian guest
1. Buka web, pilih kategori/ketik kebutuhan.
2. Sistem menampilkan hanya peluang published yang masih aktif.
3. Detail menampilkan penyelenggara, sumber, wilayah, syarat, periode, tanggal verifikasi, tautan resmi.
4. Pengguna melanjutkan ke situs penyelenggara.

### B. Cerita masalah
1. Pengguna menulis masalah.
2. Sistem meminta klarifikasi hanya jika diperlukan.
3. AI mengekstrak kebutuhan, tujuan, wilayah, aset, kemampuan, dan kendala.
4. Pengguna dapat mengoreksi hasil ekstraksi.
5. Sistem mencari peluang dan memeriksa aturan kelayakan.
6. Sistem menampilkan alasan, status kelayakan, sumber, dan langkah selanjutnya.

### C. Verifikasi konten
1. Editor membuat/memperbarui draf.
2. Bukti sumber disimpan.
3. Verifier memeriksa identitas penyelenggara, isi, syarat, wilayah, periode, tautan.
4. Verifier menyetujui, menolak, atau meminta perbaikan.
5. Publisher menyetujui publikasi.
6. Sistem mencatat aktor, waktu, dan versi bukti.

## 8. Kebutuhan fungsional

| ID | Kebutuhan | Prioritas | Acceptance criteria |
|---|---|---|---|
| FR-001 | Daftar kategori | P0 | API mengembalikan kategori aktif dengan slug stabil |
| FR-002 | Pencarian peluang | P0 | Hanya published dan belum expired tampil sebagai aktif |
| FR-003 | Detail peluang | P0 | Sumber, status, wilayah, syarat, tanggal verifikasi terlihat |
| FR-004 | Input masalah | P0 | Teks tervalidasi dan dapat disimpan |
| FR-005 | Multi-kategori | P1 | Satu masalah dapat memiliki banyak kategori |
| FR-006 | Profil bertahap | P1 | Field opsional dan dapat diperbarui |
| FR-007 | Bookmark | P1 | User terautentikasi dapat menyimpan peluang |
| FR-008 | Verifikasi konten | P0 | Draf-review-publish dan audit trail tersedia |
| FR-009 | Rencana tindakan | P1 | User dapat membuat dan memperbarui tugas |
| FR-010 | Matching | P1 | Alasan dan status kelayakan terpisah |
| FR-011 | Feedback | P2 | Pengguna dapat melaporkan data salah/kedaluwarsa |
| FR-012 | Notifikasi | P2 | Preferensi notifikasi tersedia |
| FR-013 | PWA | P1 | Installable; cache aman untuk aset inti |
| FR-014 | Android compatibility | P0 | API terdokumentasi dan channel-independent |

## 9. Aturan bisnis

- Hanya `publication_status=published` yang tampil publik.
- Peluang melewati `closing_at` tidak tampil sebagai aktif.
- Program resmi harus memiliki sumber primer atau bukti otoritatif yang dapat ditelusuri.
- Tanggal, kuota, nominal, manfaat, dan syarat tidak boleh ditebak AI.
- Setiap perubahan penting membuat versi/evidence baru.
- `publication_status` berbeda dari `verification_status`.

Status kelayakan: `eligible`, `ineligible`, `unknown`, `needs_confirmation`. Satu syarat wajib yang terbukti gagal menghasilkan `ineligible`; data yang belum diketahui tidak boleh dianggap memenuhi. Skor relevansi bukan probabilitas diterima.

## 10. Non-functional requirements

| ID | Area | Target awal |
|---|---|---|
| NFR-001 | Kinerja | p95 <800 ms untuk endpoint non-AI pada kondisi uji terdefinisi |
| NFR-002 | Reliability | Monitoring, alert, backup, dan restore test |
| NFR-003 | Security | HTTPS, least privilege, secret management, audit |
| NFR-004 | Privacy | Data minimization, consent, retention, deletion workflow |
| NFR-005 | Accessibility | Sasaran WCAG 2.2 AA |
| NFR-006 | Compatibility | Browser mobile modern dan desktop |
| NFR-007 | API | OpenAPI, version prefix `/api/v1` |
| NFR-008 | Portability | Dockerized services dan konfigurasi environment |

## 11. UX

Desain mulai dari lebar 360 px. Bahasa Indonesia sederhana, percakapan realtime dengan persetujuan sebelum pemrosesan AI eksternal, tanpa menyimpan transkrip percakapan, status tidak hanya dibedakan dengan warna, target sentuh nyaman, navigasi keyboard, teks dapat diperbesar, dan halaman ringan untuk koneksi terbatas.

## 12. KPI pilot

Target untuk diuji, bukan klaim capaian: 100% peluang published memiliki sumber/bukti; 100% peluang aktif memiliki status dan tanggal verifikasi; pengguna memahami langkah selanjutnya; relevansi rekomendasi dinilai pengguna; laporan informasi salah/kedaluwarsa ditangani; waktu verifikasi terukur.

## 13. Risiko

| Risiko | Mitigasi |
|---|---|
| Informasi kedaluwarsa | Jadwal pemeriksaan, expiry, laporan pengguna |
| Halusinasi AI | RAG, validasi schema, citation checks, human review |
| Salah menilai kelayakan | Rule engine deterministik dan status unknown |
| Kebocoran data | Minimasi data, kontrol akses, enkripsi, audit |
| Tidak ada izin scraping | API/open data/izin tertulis; jangan bypass kontrol |
| Kesenjangan digital | Bahasa sederhana, mobile-first, kanal bantuan |
| Ketergantungan model | Adapter model dan evaluasi alternatif |

## 14. Keputusan terbuka sebelum pilot

Pengelola dan badan hukum; kebijakan retensi; penyedia OIDC; provider/model AI dan lokasi pemrosesan; hosting dan lokasi data; SLA; izin tiap sumber; daftar program prioritas; format kode wilayah resmi.

## 15. Definition of Done MVP

1. Endpoint P0 berjalan dan diuji.
2. Pencarian publik hanya menampilkan published.
3. Detail peluang menampilkan sumber dan verifikasi.
4. Input masalah tervalidasi.
5. Admin dapat menjalankan workflow review.
6. Perubahan penting tercatat.
7. Tidak ada secret dalam repository.
8. Backup/restore diuji.
9. Privacy notice dan consent relevan tersedia.
10. Pengujian keamanan dasar dan aksesibilitas dilakukan.
