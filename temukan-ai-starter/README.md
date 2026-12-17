# TEMUKAN AI — Starter Repository

Fondasi awal: mobile-web-first, API-first, dan Android Kotlin-ready.

## Isi
- `docs/PRD.md`: kebutuhan produk.
- `docs/DATABASE_SPEC.md`: spesifikasi database.
- `apps/api`: FastAPI; mode demo SQLite tersedia untuk sandbox.
- `apps/web`: UI responsif Next.js yang memakai API yang sama.
- `database/001_initial.sql`: skema PostgreSQL dan seed delapan kategori.
- `database/002_taxonomy_source_governance.sql`: migration taksonomi, bukti, dan gerbang publikasi.
- `database/003_ai_agent_secrets.sql`: penyimpanan metadata konfigurasi agen dan API key terenkripsi.
- `database/004_expanded_official_source_registry.sql`: katalog gabungan 182 kandidat sumber serta metadata review, endpoint, wilayah, dan log perubahan/sinkronisasi.
- `docs/OFFICIAL_SOURCE_REGISTRY.md`: daftar sumber per kategori dan aturan kurasi/izin akses.
- `QUICKSTART_LOCAL.md`: panduan menjalankan aplikasi di Windows/macOS/Linux.
- `docs/REALTIME_CONVERSATION_PRIVACY.md`: alur tiga agen, persetujuan provider, serta jaminan tidak menyimpan transkrip.
- `apps/api/app/data/upstream/`: snapshot upstream katalog pemerintah v2, master kementerian, peluang karier/pendidikan, dan `docs/sumber.md` untuk provenance.
- `database/tests`: tes acceptance untuk gerbang publikasi.
- `docker-compose.yml`: development lokal.

## Menjalankan di komputer lokal
Lihat [`QUICKSTART_LOCAL.md`](QUICKSTART_LOCAL.md). Cara termudah setelah unzip: `python tools/start-local.py` (Windows dapat memakai `py tools/start-local.py`). Skrip membuat konfigurasi SQLite/rahasia admin lokal dan menyalakan UI serta API; API key AI tetap perlu dimasukkan sendiri lewat `/admin` untuk percakapan dan pencarian web live.

## Menjalankan demo penuh di sandbox (tanpa Docker)
Demo memakai SQLite lokal agar UI dan API dapat berjalan di sandbox tanpa server PostgreSQL. Data seed berisi delapan kategori dan 182 kandidat sumber lintas kategori/nasional-daerah; seluruhnya tetap `pending review`, izin akses `pending`, dan metode akses `manual`. Tidak ada peluang/program contoh yang dipublikasikan. UI percakapan memproses turn secara realtime melalui tiga agen setelah persetujuan eksplisit; transkrip tidak disimpan di database dan hilang saat sesi halaman berakhir. Data yang disetujui dikirim ke provider AI yang dikonfigurasi, sehingga ketentuan retensi provider tetap berlaku.

Terminal 1 — API:
```bash
cd apps/api
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt
DATABASE_URL='sqlite:///./temukan_demo.db' APP_ENV=demo DEBUG=true .venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
Terminal 2 — UI:
```bash
cd apps/web
npm install
npm run dev
```
Buka port 3000 untuk UI. Frontend memakai path relatif `/api/*`; Next.js meneruskannya ke API di port 8000 dari sisi server. API docs: `/docs` pada port 8000.

SQLite hanya untuk demo/pengembangan sandbox. Untuk menyimpan data sungguhan atau pilot, gunakan PostgreSQL, migrasi, autentikasi, kebijakan privasi, dan review keamanan.

## Admin konfigurasi agen AI
Halaman tersedia di `/admin`. Tersedia tiga peran (klasifikasi kebutuhan, pencarian web live dengan sitasi, peringkas/penanya lanjutan). API key disimpan terenkripsi dan tetap nonaktif setelah disimpan; admin harus mengaktifkan tiap agen secara terpisah. Untuk percakapan dengan info web terbaru, provider `source_research` wajib mendukung native web search: OpenAI Responses `web_search`, Anthropic `web_search`, atau Google Gemini `google_search`. OpenRouter/endpoint kompatibel tanpa search tool tidak diam-diam jatuh kembali ke katalog; percakapan menjelaskan pencarian live gagal.

Sebelum login admin, set rahasia pada environment API (jangan commit ke repository). Backend menolak password admin lemah/default di produksi dan menolak key sesi/enkripsi yang lemah atau belum diset. Buat key enkripsi baru hanya untuk instalasi baru; jaga agar tetap sama selama ciphertext masih diperlukan:
```bash
export TEMUKAN_ADMIN_PASSWORD='kata-sandi-admin-yang-kuat'
export TEMUKAN_ADMIN_SESSION_SECRET="$(python -c 'import secrets; print(secrets.token_urlsafe(48))')"
export TEMUKAN_KEY_ENCRYPTION_KEY="$(.venv/bin/python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())')"
```
Jaga `TEMUKAN_KEY_ENCRYPTION_KEY` tetap sama selama data terenkripsi masih dibutuhkan; jika hilang, API key tersimpan tidak dapat dipulihkan. Atur `ADMIN_COOKIE_SECURE=true` saat UI diakses melalui HTTPS; untuk `http://localhost`, biarkan false. UI tidak pernah membaca kembali isi key; server menyimpan ciphertext dan hanya menampilkan empat karakter terakhir.

## Menjalankan dengan PostgreSQL via Docker Compose
1. `cp .env.example .env`
2. Ubah `POSTGRES_PASSWORD` menjadi password development yang kuat.
3. `docker compose up --build`
4. API docs: `http://localhost:8000/docs`.
5. Liveness: `/api/v1/health/live`; readiness: `/api/v1/health/ready`.

Skema `001_initial.sql` dan migration `002`–`004` dimuat otomatis hanya ketika PostgreSQL membuat data volume baru. Untuk volume yang sudah ada, jalankan migration `004_expanded_official_source_registry.sql` setelah `002`–`003` dan backup, misalnya dengan `docker compose exec -T postgres sh -lc 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/004_expanded_official_source_registry.sql`; jangan hapus volume yang berisi data yang dibutuhkan. Seed 182 entry tidak mengizinkan pengambilan otomatis: lihat `docs/OFFICIAL_SOURCE_REGISTRY.md` untuk batas review dan sumber.

## Uji gerbang publikasi (database disposable)
Setelah database development siap dan migration `002` telah diterapkan, jalankan acceptance test yang seluruh datanya di-rollback:
```bash
docker compose exec -T postgres sh -lc 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/tests/002_publication_gate_acceptance.sql
```
Jangan jalankan tes ini pada database produksi.

## Endpoint awal
- `GET /api/v1/health/live`
- `GET /api/v1/health/ready`
- `GET /api/v1/categories`
- `GET /api/v1/sources?category=usaha`
- `GET /api/v1/opportunities` (hanya peluang yang lolos gerbang publikasi)
- `POST /api/v1/conversation/turn` (stateless, persetujuan eksternal AI wajib, tidak menyimpan transkrip; memerlukan tiga agen yang telah diaktifkan)
- `POST /api/v1/problems` (deprecated, returns `410`; draft persistence is disabled)

`POST /problems` belum memiliki autentikasi dan hanya cocok untuk pengujian lokal. Jangan masukkan data pribadi nyata. Sebelum pilot publik, wajib tambahkan OIDC/session, RBAC, otorisasi kepemilikan, rate limit, consent, audit, migration Alembic, tests, dan review keamanan.

## Menjalankan API di luar Docker
Python 3.11+:
```bash
cd apps/api
python -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
export DATABASE_URL='postgresql+psycopg://...'
uvicorn app.main:app --reload --port 8000
```
Pastikan database telah dibuat dan `database/001_initial.sql` dijalankan.

## Status
Starter ini belum production-ready. Halaman admin mengatur secret provider dengan password server; belum ada OIDC/RBAC penuh atau workflow review/publikasi peluang. Runtime percakapan multi-agen tersedia dalam mode sandbox dan nonaktif sampai ketiga konfigurasi diaktifkan. Belum ada RAG, matching peluang yang tervalidasi, notifikasi, rate limiting terdistribusi, atau observability produksi.
