# Government Source Registry v1

## Tujuan

Government Source Registry (GSR) adalah katalog terkontrol untuk sumber informasi pemerintah pusat/daerah dan layanan publik yang relevan dengan delapan kategori TEMUKAN AI. Registry memisahkan **identitas instansi**, **sumber**, **endpoint**, **izin akses**, **sinkronisasi**, dan **rekaman hasil pengambilan**.

## Status awal

- Katalog awal berisi 33 sumber.
- Semua endpoint seed dibuat `is_enabled=false` dan `permission_status=pending` (pengecualian kanal manual diberi `not_required`, tetapi tetap disabled).
- Status verifikasi awal sumber adalah `pending`; daftar ini bukan pernyataan bahwa setiap URL/endpoint sudah diuji atau memiliki izin crawling.
- API yang tersedia hanya membaca katalog: `GET /api/v1/government-sources` dan filter `?category=pertanian`.
- Tidak ada scheduler atau crawler otomatis yang dijalankan.

## Authority / trust model

| Field | Makna |
|---|---|
| `authority_level=A` | Sumber instansi pemerintah atau kanal resmi pemerintah yang menjadi rujukan primer; tidak berarti setiap isi otomatis benar/terkini. |
| `trust_level=A/B/C` | Klasifikasi kepercayaan internal untuk sumber; A resmi, B institusi mitra terverifikasi, C petunjuk yang belum diverifikasi. |
| `verification_status` | `pending`, `verified`, `needs_review`, `rejected`, `inactive`. |
| `permission_status` | Izin/ketentuan akses endpoint: `pending`, `approved`, `restricted`, `denied`, `not_required`. |

Sumber baru hanya boleh ditandai `verified` setelah pemilik instansi, domain, konten, dan relevansi endpoint diperiksa. Endpoint pengambilan data hanya dapat diaktifkan setelah akses diizinkan/ditetapkan tidak memerlukan izin khusus dan review teknis selesai.

## Database

Migration `database/migrations/002_government_source_registry.sql` menambahkan metadata registry pada `sources`, lalu membuat:

- `source_endpoints`: satu sumber dapat memiliki homepage, API, dataset, RSS, halaman program, dokumentasi, terms, dan contact.
- `source_categories`: relasi banyak-ke-banyak dengan delapan kategori.
- `source_sync_logs`: audit eksekusi sinkronisasi, status, jumlah item, error, dan metrik.
- `source_records`: rekaman hasil pengambilan sebelum diproses menjadi opportunity; default `pending_review`.

Tabel `source_evidence` tetap menjadi tempat bukti yang terhubung ke opportunity. Jangan mempublikasikan `source_records` secara langsung.

## Ingestion design

1. **Registry review** — verifikator memeriksa pemilik, domain, halaman terms/kebijakan, kategori, dan cakupan wilayah.
2. **Endpoint approval** — setiap endpoint disimpan terpisah dan default nonaktif. Simpan referensi izin, host yang diizinkan, tipe konten, batas ukuran, dan frekuensi.
3. **Connector selection** — gunakan urutan preferensi: API resmi → open dataset/API dataset → RSS → ekspor yang disediakan instansi → pengambilan halaman publik yang diizinkan → input manual.
4. **Fetch** — satu endpoint pada satu waktu; HTTPS saja; host harus sama dengan allowlist; tidak mengikuti redirect; batas waktu, tipe konten, dan ukuran respons dibatasi.
5. **Normalize** — connector khusus format menghasilkan record kanonis: judul, URL kanonis, tipe, tanggal publikasi, payload terstruktur, dan content hash.
6. **Deduplicate/change detect** — gunakan `(source_id, canonical_url, content_hash)` dan catat perubahan; jangan menimpa bukti historis.
7. **AI extraction** — AI boleh mengusulkan ringkasan, kategori, syarat, tanggal, dan wilayah, tetapi nilai penting harus disertai kutipan/evidence locator dan confidence.
8. **Human review** — editor/verifikator menerima atau menolak; hanya setelah disetujui opportunity dapat dipublikasikan.
9. **Monitor** — catat HTTP status, waktu pemeriksaan, perubahan, error, freshness, dan tanggal verifikasi.

### Kebijakan akses

- Jangan bypass login, CAPTCHA, paywall, rate limits, robots restrictions, atau kontrol akses.
- Jangan scrape data pribadi penerima bantuan, data NIK, akun, atau halaman hasil pengecekan individual. Cek Bansos disimpan sebagai kanal manual untuk mengarahkan warga ke layanan resmi.
- Jangan menganggap domain pemerintah otomatis memberikan izin untuk crawling atau redistribusi.
- Hindari query string/token pribadi; jangan simpan cookie atau kredensial pengguna.
- Terapkan rate limit per host, cache, retry eksponensial, circuit breaker, dan contact/permission trail sebelum production.
- Patuhi UU PDP dan ketentuan penggunaan masing-masing instansi.

## Fetcher code

`apps/api/app/modules/government_sources/fetcher.py` menyediakan primitive fetch satu endpoint yang telah disetujui. Ia menolak HTTP, host yang tidak cocok, endpoint nonaktif, izin yang belum disetujui, redirect, content type tak dikenal, dan respons terlalu besar. Fungsi ini belum menjadi scheduler/connector lengkap dan tidak menulis data ke database.

## API

`GET /api/v1/government-sources?category=pertanian&limit=50&offset=0`

Read-only. Endpoint tidak mengungkap endpoint internal atau mengeksekusi fetch. Authentication/RBAC untuk dashboard administrasi harus ditambahkan sebelum registry dikelola dari UI publik.

## Apply migration

Fresh database via Docker Compose: migration 002 otomatis dijalankan setelah `001_initial.sql` pada saat volume PostgreSQL pertama kali dibuat.

Existing database: jalankan dari root repository:

```bash
docker compose exec -T postgres sh -lc 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' \
  < database/migrations/002_government_source_registry.sql
```

Jika variabel tidak tersedia di shell host, gunakan nilai yang sama dengan `.env`. Jangan menghapus volume database hanya untuk menerapkan migration.

## Known limitations / next work

- Belum ada Alembic migration ledger; file SQL harus dicatat/dijalankan satu kali pada database yang sudah ada.
- Seed catalog memerlukan review manual URL, pemilik, terms, dan cakupan endpoint.
- Belum ada parser khusus CKAN, RSS, API, HTML, atau dokumen.
- Belum ada scheduler, worker queue, retry policy, per-host rate limiter, dan dashboard review.
- Belum ada integration test terhadap PostgreSQL yang berjalan.
- Endpoint katalog bersifat read-only dan belum dilindungi RBAC; jangan membuka administrasi sumber ke publik.


> **Pembaruan katalog:** dokumen ini menjelaskan desain dan baseline Registry v1 (33 sumber). Untuk katalog gabungan terbaru, gunakan `data/government_sources_v2.json` dan `docs/GOVERNMENT_SOURCE_REGISTRY_V2.md` (75 entri kandidat) serta migration `003_government_source_registry_v2.sql`. V1 dipertahankan sebagai catatan historis; endpoint baru tetap disabled-by-default dan memerlukan review izin/verifikasi.
