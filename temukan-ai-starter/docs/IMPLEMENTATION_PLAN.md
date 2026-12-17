# Implementation Plan

1. Validasi PRD dan database spec bersama calon pengguna/pengelola.
2. Tetapkan badan pengelola, privacy notice, retensi, dan sumber prioritas.
3. Lengkapi backend foundation: migration Alembic, tests, category/opportunity CRUD admin.
4. Implementasikan authentication OIDC dan RBAC sebelum data privat dipakai publik.
5. Bangun workflow draf-review-publish dan audit trail.
6. Bangun mobile web: kategori, pencarian, detail, cerita masalah, bookmark, action plan.
7. Tambahkan eligibility rules dan matching terukur.
8. Tambahkan RAG/AI setelah katalog dan evidence berkualitas.
9. Pilot dan evaluasi lintas wilayah.
10. Bangun Android Kotlin menggunakan OpenAPI yang sama.


## Government Source Registry v1

Implemented as an initial registry layer: 33 candidate government sources, endpoint metadata, category mappings, sync logs, source records, read-only API listing, and a disabled-by-default HTTPS fetch primitive. Before live ingestion, complete source-by-source terms/permission review, RBAC/admin UI, connector-specific parsers, scheduler/worker, rate limits, and PostgreSQL integration tests.
