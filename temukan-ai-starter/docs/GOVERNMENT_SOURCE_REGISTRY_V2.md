# Government Source Registry v2 — Expansion Notes

Tanggal katalog: 17 Desember 2026  
Branch implementasi: `feat/government-source-registry-v2`

## Ringkasan

Registry v2 memperluas katalog awal 33 sumber dengan 42 entri tambahan (75 total entri dalam file JSON gabungan). Perluasan meliputi jaminan produk halal, jaminan sosial ketenagakerjaan, kesehatan, kementerian/lembaga lintas sektor, direktori domain pemerintah, dan sumber data Pemerintah Provinsi Jawa Barat serta Kabupaten Cianjur.

File:
- `data/government_sources_v2.json`: katalog gabungan v2; v1 dipertahankan.
- `database/migrations/003_government_source_registry_v2.sql`: seed SQL tambahan yang idempotent.
- `docs/GOVERNMENT_SOURCE_REGISTRY_V2.md`: catatan perubahan dan prosedur review.

## Sumber tambahan penting

| Kode | Sumber | Portal | Kategori utama |
|---|---|---|---|
| BPJPH | Badan Penyelenggara Jaminan Produk Halal | https://bpjph.halal.go.id/ | Usaha, Bisnis |
| JDIH_BPJPH | JDIH BPJPH | https://jdih.halal.go.id/ | Hukum, Usaha, Bisnis |
| SIHALAL | Portal layanan SiHALAL | https://ptsp.halal.go.id/ | Usaha, Bisnis |
| BPJSTK | BPJS Ketenagakerjaan | https://www.bpjsketenagakerjaan.go.id/ | Pekerjaan, Usaha, Keuangan |
| KEMENKES | Kementerian Kesehatan | https://kemkes.go.id/ | Rumah |
| SATUSEHAT | Portal SATUSEHAT | https://satusehat.kemkes.go.id/ | Rumah |
| KEMENAG | Kementerian Agama | https://kemenag.go.id/ | Pendidikan, Usaha |
| KEMENKOP / KEMENUMKM | Kementerian Koperasi / UMKM | https://kop.go.id/ · https://umkm.go.id/ | Usaha, Bisnis |
| KKP | Kementerian Kelautan dan Perikanan | https://kkp.go.id/ | Pertanian, Usaha |
| DJP | Direktorat Jenderal Pajak | https://www.pajak.go.id/ | Usaha, Bisnis, Keuangan |
| BKN | Badan Kepegawaian Negara | https://www.bkn.go.id/ | Pekerjaan |
| OMBUDSMAN | Ombudsman RI | https://ombudsman.go.id/ | Hukum, Rumah |
| DOMAIN_GO_ID | Domain.go.id | https://domain.go.id/ | Discovery lintas kategori |
| INDONESIA_KL | Direktori Kementerian/Lembaga | https://indonesia.go.id/profile/kementerian-lembaga | Discovery lintas kategori |
| JABAR_GALURA | Galura Data Jawa Barat | https://galura.jabarprov.go.id/ | Data daerah |
| JABAR_PORTAL | Pemerintah Provinsi Jawa Barat | https://jabarprov.go.id/ | Program daerah |
| CIANJUR_KAB / BPS_CIANJUR | Pemkab dan BPS Kabupaten Cianjur | https://cianjurkab.go.id/ · https://cianjurkab.bps.go.id/ | Program dan statistik daerah |

Daftar lengkap, kode, catatan, metode akses, frekuensi pemeriksaan, dan kategori tersedia di JSON v2.

## Model klasifikasi dan batas kepercayaan

- `authority_level=A` berarti kandidat sumber primer dari instansi pemerintah, bukan pernyataan bahwa domain, setiap konten, atau endpoint sudah lolos verifikasi operasional.
- `verification_status=pending` untuk semua sumber baru sampai pemilik domain, fungsi portal, tautan, dan relevansi diperiksa.
- `access_permission_status=pending` untuk endpoint web/API; metode `manual` hanya berarti pengguna diarahkan ke portal dan bukan di-fetch oleh sistem.
- Semua endpoint ditambahkan dengan `is_enabled=false`. Tidak ada crawler/scheduler yang diaktifkan oleh migration ini.

## Prosedur penerapan

Untuk database baru, jalankan migration berurutan setelah 001 dan 002. Untuk database existing, jalankan sekali:

```bash
docker compose exec -T postgres sh -lc 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/migrations/003_government_source_registry_v2.sql
```

Migration menggunakan transaksi, tabel sementara, dan `ON CONFLICT DO NOTHING`; migration ini tidak menghapus atau memperbarui data existing. Catat pelaksanaan migration di deployment runbook sampai Alembic/migration ledger tersedia.

## Review wajib sebelum aktivasi

1. Pastikan instansi dan domain masih sesuai struktur organisasi terbaru.
2. Periksa sertifikat HTTPS, redirect, host tujuan, halaman terms/kebijakan, kontak, dan fungsi endpoint.
3. Identifikasi metode yang diizinkan: API resmi, open data, RSS, ekspor, atau akses manual.
4. Simpan bukti pemeriksaan, reviewer, waktu, dan dasar izin.
5. Batasi endpoint manual (misalnya SiHALAL, SATUSEHAT, Cek Bansos) sebagai tautan rujukan; jangan mengotomasi login, mengakses data akun, atau mengumpulkan data pribadi.
6. Aktifkan endpoint satu per satu hanya setelah review teknis dan legal.

## Penemuan sumber pemerintah daerah

Gunakan portal resmi seperti Domain.go.id, direktori kementerian/lembaga Indonesia.go.id, dan data.go.id untuk menemukan kandidat. Direktori bukan bukti izin scraping maupun jaminan bahwa semua tautan masih aktif. Untuk tiap daerah, inventarisasi sekurang-kurangnya portal pemda, BPS, Bappeda, DPMPTSP, dinas teknis, JDIH, serta portal data terbuka. Simpan tingkat wilayah dan kode wilayah pada tahap model data berikutnya.

## Batas cakupan v2

Ini adalah katalog kurasi awal, bukan inventaris lengkap seluruh kementerian, lembaga, 38 provinsi, 514 kabupaten/kota, kecamatan, dan desa. Tidak ada klaim bahwa seluruh URL telah diuji secara live atau tersedia API. Sumber daerah ditambahkan bertahap berdasarkan bukti resmi dan kebutuhan pengguna.


## Bukti direktori dan sumber regional yang ditinjau

- Domain.go.id menjelaskan bahwa domain .go.id dipakai instansi pemerintah dan .desa.id untuk pemerintah desa. Portal tersebut juga merujuk PM Komdigi Nomor 5 Tahun 2025. Ini mendukung penggunaan Domain.go.id sebagai sumber discovery, bukan sebagai izin crawling. Referensi: https://domain.go.id/ dan https://domain.go.id/kebijakan/berkas/pm-komdigi-no-5-tahun-2025.pdf
- Galura Data Jawa Barat menyatakan sebagai portal data resmi Pemerintah Provinsi Jawa Barat dan menampilkan dataset dari perangkat daerah. Referensi: https://galura.jabarprov.go.id/
- Portal BPJS Kesehatan menampilkan layanan JKN, informasi/pengaduan, fasilitas kesehatan, dan Mobile JKN. Referensi: https://www.bpjs-kesehatan.go.id/
- BPJPH menampilkan saluran pengaduan resmi dan pusat bantuan. Referensi: https://bpjph.halal.go.id/hubungi

Tautan SiHALAL dan BPJS Ketenagakerjaan dimasukkan sebagai kandidat rujukan portal; sebelum statusnya dinaikkan menjadi verified, lakukan pengecekan langsung terhadap halaman utama, pemilik domain, dan ketentuan akses.


## Fokus tahap berikutnya: seluruh kementerian

Untuk memastikan tidak ada kementerian yang terlewat, lihat master directory `data/ministries_v1.json` dan `docs/MINISTRY_SOURCE_REGISTRY.md`. Daftar ini berisi 49 kementerian (7 koordinator + 42 kementerian), memakai tautan portal dari Profil Kabinet Sekretariat Kabinet. Migration 004 membuat tabel master kementerian dan relasi ke portal program/layanan yang telah terdaftar. Jangan menyamakan tercatat di direktori dengan endpoint yang sudah diverifikasi atau diizinkan untuk crawling.
