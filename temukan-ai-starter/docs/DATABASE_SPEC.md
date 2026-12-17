# Database Specification — TEMUKAN AI

- Versi: 0.1
- DBMS: PostgreSQL 16/17
- Primary key: UUID
- Timestamp: `timestamptz` UTC
- Ekstensi awal: `pgcrypto`; `pgvector` saat semantic search dibangun.

## 1. Prinsip

1. Kategori many-to-many.
2. Organisasi, sumber, peluang, bukti, dan versi dipisahkan.
3. Status verifikasi berbeda dari status publikasi.
4. Skor relevansi berbeda dari status kelayakan.
5. Data pribadi dipisahkan dari katalog publik.
6. Perubahan penting dapat diaudit.
7. Unknown disimpan sebagai NULL/unknown, tidak ditebak.
8. Kode wilayah memiliki sumber dan versi referensi.
9. Jangan menganggap situs resmi berarti API/scraping diizinkan.

## 2. Domain dan tabel

| Domain | Tabel |
|---|---|
| Identity | users, roles, user_roles, user_consents |
| User context | user_profiles, user_locations, user_resources, user_problems |
| Taxonomy | categories, category_relations, problem_categories |
| Catalog | organizations, opportunities, opportunity_categories, opportunity_regions, eligibility_rules, application_steps |
| Sources | sources, source_evidence, opportunity_versions |
| Verification | verification_logs, admin_reviews |
| Matching | match_results, saved_opportunities |
| Action | action_plans, action_tasks |
| Engagement | feedback, notifications |
| Governance | audit_logs, ai_runs |

## 3. ERD konseptual

```mermaid
erDiagram
  USERS ||--o| USER_PROFILES : has
  USERS ||--o{ USER_PROBLEMS : creates
  USERS ||--o{ USER_CONSENTS : grants
  USERS ||--o{ SAVED_OPPORTUNITIES : saves
  USERS ||--o{ ACTION_PLANS : owns
  USER_PROBLEMS ||--o{ PROBLEM_CATEGORIES : classified
  CATEGORIES ||--o{ PROBLEM_CATEGORIES : maps
  CATEGORIES ||--o{ OPPORTUNITY_CATEGORIES : maps
  ORGANIZATIONS ||--o{ OPPORTUNITIES : organizes
  SOURCES ||--o{ SOURCE_EVIDENCE : provides
  OPPORTUNITIES ||--o{ SOURCE_EVIDENCE : supported_by
  OPPORTUNITIES ||--o{ OPPORTUNITY_VERSIONS : versioned
  OPPORTUNITIES ||--o{ ELIGIBILITY_RULES : has
  OPPORTUNITIES ||--o{ OPPORTUNITY_REGIONS : available_in
  USER_PROBLEMS ||--o{ MATCH_RESULTS : matched_from
  OPPORTUNITIES ||--o{ MATCH_RESULTS : matched_to
  ACTION_PLANS ||--o{ ACTION_TASKS : contains
```

## 4. Tabel dan kolom penting

### Identity
- `users`: `id UUID PK`, `email UNIQUE NULL`, `phone_e164 UNIQUE NULL`, `password_hash NULL`, `status`, timestamps. Jika memakai OIDC, simpan issuer/subject pada tabel identity terpisah. Jangan simpan plaintext password.
- `roles`: `id`, `slug UNIQUE`, `name`.
- `user_roles`: `user_id`, `role_id`, `scope_code`; role tidak otomatis memberi akses global.
- `user_consents`: `user_id`, `purpose`, `notice_version`, `granted`, `granted_at`, `withdrawn_at`.

### User context
- `user_profiles`: `user_id PK/FK`, `display_name`, `birth_year` opsional, `education_level`, `occupation`, `preferred_language`.
- `user_locations`: `user_id`, kode provinsi/kabupaten/kecamatan/desa, `location_precision`, `is_primary`. Alamat dan koordinat presisi tidak diperlukan untuk pencarian umum.
- `user_resources`: `user_id`, `resource_type`, `quantity`, `unit`, `description`, `visibility`.
- `user_problems`: `user_id NULL`, `problem_text`, `normalized_summary NULL`, `goal_text NULL`, `location_code NULL`, `status`, timestamps. Guest problem tidak boleh disimpan tanpa pemberitahuan dan dasar yang sesuai.
- `problem_categories`: composite PK `(problem_id, category_id)`, `confidence` opsional.

### Taxonomy
- `categories`: `id`, `parent_id`, `slug UNIQUE`, `name`, `description`, `is_active`, `sort_order`.
- `category_relations`: relasi kategori terkait jika diperlukan; cegah siklus parent-child melalui validasi aplikasi.

### Catalog
- `organizations`: `name`, `organization_type`, `official_domain`, `verification_status`. Identitas organisasi terverifikasi tidak berarti izin akses data telah diberikan.
- `sources`: `organization_id`, `name`, `base_url`, `source_type`, `trust_level A/B/C`, `access_permission_status`, `terms_url`, `last_checked_at`, `is_active`.
- `opportunities`: `organization_id`, `slug UNIQUE`, `title`, `summary`, `description`, `opportunity_type`, `publication_status`, `verification_status`, `opening_at`, `closing_at`, `application_url`, `last_verified_at`.
- `opportunity_categories`: composite PK `(opportunity_id, category_id)`.
- `opportunity_regions`: `opportunity_id`, kode wilayah, `scope_type`, `notes`.
- `eligibility_rules`: `opportunity_id`, `rule_key`, `operator`, `expected_value JSONB`, `is_mandatory`, `source_evidence_id`, `last_verified_at`. Operator harus whitelist, bukan ekspresi bebas.
- `application_steps`: `opportunity_id`, `step_order`, `title`, `description`, `official_url`.

### Evidence and verification
- `source_evidence`: `source_id`, `opportunity_id`, `source_url`, `document_title`, `captured_at`, `content_hash`, `storage_key`, `excerpt`, `evidence_type`, `review_status`. Simpan bukti secara proporsional dan sesuai ketentuan sumber.
- `opportunity_versions`: `opportunity_id`, `version_number`, `snapshot JSONB`, `changed_by`, `change_reason`, `created_at`.
- `verification_logs`: `opportunity_id`, `reviewer_id`, `decision`, `notes`, `evidence_checked`, `created_at`.
- `admin_reviews`: `opportunity_id`, `assigned_to`, `status`, `review_notes`, timestamps.

### Matching and action
- `match_results`: `problem_id`, `opportunity_id`, `relevance_score`, `eligibility_status`, `reason_codes JSONB`, `algorithm_version`, `created_at`. Skor bukan probabilitas diterima.
- `saved_opportunities`: composite PK `(user_id, opportunity_id)`.
- `action_plans`: `user_id`, `problem_id`, `title`, `status`, timestamps.
- `action_tasks`: `action_plan_id`, `step_order`, `title`, `description`, `due_at`, `status`, `source_url`.

### Engagement and governance
- `feedback`: `user_id`, `opportunity_id`, `feedback_type`, `message`, `status`, `created_at`.
- `notifications`: `user_id`, `notification_type`, payload minimal, `status`, `scheduled_at`, `sent_at`.
- `audit_logs`: `actor_user_id`, `action`, `resource_type`, `resource_id`, `correlation_id`, metadata minimal, `created_at`. Jangan log token/password.
- `ai_runs`: `user_id`, `task_type`, provider/model, `prompt_version`, status, latency, token usage, referensi output aman. Hindari menyimpan data pribadi dalam trace tanpa kebutuhan.

## 5. Status penting

`publication_status`: `draft`, `pending_review`, `published`, `withdrawn`.

`verification_status`: `unverified`, `pending`, `verified`, `needs_update`, `rejected`.

Eligibility: `eligible`, `ineligible`, `unknown`, `needs_confirmation`.

Record publik harus memenuhi aturan publikasi yang ditetapkan. Status `verified` sendiri tidak otomatis membuat record tampil.

## 6. Indeks awal

- Unique: `categories.slug`, `opportunities.slug`.
- `opportunities(publication_status, verification_status, closing_at)`.
- `opportunities(organization_id)`.
- `source_evidence(opportunity_id, captured_at DESC)`.
- `opportunity_regions(province_code, regency_code, district_code)`.
- `user_problems(user_id, created_at DESC)`.
- `match_results(problem_id, relevance_score DESC)`.
- `audit_logs(resource_type, resource_id, created_at DESC)`.
- GIN JSONB/full-text hanya untuk query yang terukur.
- pgvector index setelah volume dan pola query diketahui.

## 7. Integritas

Gunakan FK, unique constraints, check constraints, `closing_at >= opening_at` jika keduanya ada, score 0–100, dan unique bookmark. Jangan hard-delete bukti audit tanpa kebijakan retensi yang sah.

## 8. Keamanan

- Pisahkan role migrasi dan runtime; runtime bukan superuser.
- Terapkan RLS setelah autentikasi dan batas kepemilikan ditetapkan.
- Jangan percaya `user_id` dari body sebagai bukti kepemilikan.
- Query data privat harus memakai identitas dari token/session tervalidasi.
- Enkripsi koneksi dan backup.
- Batasi operator sesuai wilayah dan tugas.
- Jangan jadikan NIK sebagai field profil default.

## 9. Migrasi

Semua perubahan skema melalui Alembic/version control. Uji migration pada database kosong dan staging. Backup sebelum perubahan berisiko. Gunakan expand-and-contract untuk perubahan kompatibilitas. Seed taxonomy harus idempotent.

## 10. Keputusan yang masih perlu validasi

OIDC provider; guest account strategy; retensi problem text dan AI trace; kode wilayah dan jadwal sinkronisasi; batas penyimpanan snapshot; kebutuhan PostGIS; kebutuhan multi-tenant mitra.


## Government Source Registry (migration 002)

Registry sumber pemerintah menambah metadata pada `sources` dan tabel `source_endpoints`, `source_categories`, `source_sync_logs`, serta `source_records`. Rincian kolom, status, kebijakan akses, dan alur pengambilan data ada di `GOVERNMENT_SOURCE_REGISTRY.md`. Semua endpoint awal dinonaktifkan dan berstatus izin pending sampai diverifikasi.
