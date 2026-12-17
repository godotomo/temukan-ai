# TEMUKAN AI — Starter Repository

Fondasi awal: mobile-web-first, API-first, dan Android Kotlin-ready.

## Isi
- `docs/PRD.md`: kebutuhan produk.
- `docs/DATABASE_SPEC.md`: spesifikasi database.
- `docs/GOVERNMENT_SOURCE_REGISTRY.md` dan `docs/GOVERNMENT_SOURCE_REGISTRY_V2.md`: tata kelola dan katalog sumber pemerintah.
- `docs/MINISTRY_SOURCE_REGISTRY.md` dan `data/ministries_v1.json`: master registry 49 kementerian.
- `docs/CAREER_EDUCATION_OPPORTUNITY_REGISTRY.md` dan `data/career_education_sources_v1.json`: registry 42 kanal pendidikan, kedinasan, beasiswa, pelatihan, magang, ASN, TNI, Polri, dan BUMN.
- `docs/PROBLEM_CATEGORY_SOURCE_REGISTRY.md` dan `data/problem_category_sources_v1.json`: 91 sumber resmi yang dipetakan ke delapan kategori permasalahan.
- `database/migrations/005_career_education_opportunity_registry.sql`: tabel kanal sumber dan pengumuman peluang.
- `database/migrations/006_problem_category_source_registry.sql`: tabel sumber resmi per kategori dan relasi kategori.
- `data/government_sources_v2.json`: katalog gabungan sumber pemerintah v2.
- `apps/api`: starter FastAPI.
- `database/001_initial.sql`: skema PostgreSQL dan seed delapan kategori.
- `docker-compose.yml`: development lokal.

## Menjalankan
1. `cp .env.example .env`
2. Ubah `POSTGRES_PASSWORD` menjadi password development yang kuat.
3. `docker compose up --build`
4. Buka `http://localhost:8000/docs`.
5. Liveness: `/api/v1/health/live`; readiness: `/api/v1/health/ready`.

Skema awal dan migration Government Source Registry v1/v2 dimuat otomatis hanya ketika PostgreSQL membuat data volume baru. Pada database yang sudah ada, jalankan migration 002, 003, 004, 005, dan 006 secara berurutan sesuai petunjuk di `docs/GOVERNMENT_SOURCE_REGISTRY_V2.md`. Jika volume lama sudah ada dan ingin mengulang database development, setelah memastikan tidak ada data yang perlu disimpan jalankan `docker compose down -v`, lalu `docker compose up --build`.

## Endpoint awal
- `GET /api/v1/health/live`
- `GET /api/v1/health/ready`
- `GET /api/v1/categories`
- `GET /api/v1/government-sources` (katalog sumber, read-only)
- `GET /api/v1/opportunities`
- `POST /api/v1/problems`

`POST /problems` belum memiliki autentikasi dan hanya cocok untuk pengujian lokal. Jangan masukkan data pribadi nyata. Sebelum pilot publik, wajib tambahkan OIDC/session, RBAC, otorisasi kepemilikan, rate limit, consent, audit, migration Alembic, tests, dan review keamanan.

## Menjalankan API di luar Docker
Python 3.11+:
```bash
cd apps/api
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export DATABASE_URL='postgresql+psycopg://...'
uvicorn app.main:app --reload --port 8000
```
Pastikan database telah dibuat dan `database/001_initial.sql` dijalankan.

## Status
Starter ini belum production-ready dan belum mencakup authentication, admin workflow, AI/RAG, matching, integrasi sumber resmi yang aktif, scheduler/worker ingestion, notifikasi, atau observability produksi. Government Source Registry v2 memperluas katalog kandidat sumber; semua endpoint tetap disabled-by-default dan memerlukan review izin/teknis. Primitive fetch belum menjadi scheduler atau konektor produksi.
