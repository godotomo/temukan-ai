# Master Registry Seluruh Kementerian TEMUKAN AI

**Versi:** 1.0.0  
**Tanggal inventaris:** 17 Desember 2026  
**Cakupan:** 49 kementerian Kabinet Merah Putih — 7 kementerian koordinator dan 42 kementerian.

## Dasar inventaris

Daftar nama jabatan dan tautan portal mengacu pada [Profil Kabinet — Sekretariat Kabinet](https://setkab.go.id/profil-kabinet/), yang menyatakan jumlah 49 kementerian dan menampilkan tautan portal masing-masing. Direktori [Kementerian/Lembaga Indonesia.go.id](https://indonesia.go.id/profile/kementerian-lembaga) digunakan sebagai referensi silang. Snapshot registry disimpan di `data/ministries_v1.json`.

## Cakupan dan prinsip

- Satu baris `government_ministries` untuk setiap kementerian; kementerian koordinator dipisahkan melalui `government_type=coordinating`.
- Satu source record `MINISTRY_<CODE>` dan endpoint homepage untuk portal resmi setiap kementerian.
- Portal program/layanan khusus yang sudah ada di Government Source Registry dihubungkan melalui `ministry_related_sources`. Ini mencegah portal layanan seperti KIP Kuliah, Skillhub, OSS, SiRUP, dan SiHALAL hilang di balik homepage kementerian.
- Semua endpoint homepage nonaktif; izin dan verifikasi pending. Portal yang dicantumkan dalam direktori resmi tetap harus dicek domain, redirect, terms, serta ketentuan pemanfaatan sebelum ingestion.
- Perubahan nama kementerian/domain harus direkam sebagai perubahan registry, bukan mengganti sejarah secara diam-diam.

## Kelompok kementerian

| Kelompok | Jumlah |
|---|---:|
| Kementerian koordinator | 7 |
| Kementerian | 42 |
| **Total** | **49** |

## Skema

Migration `004_ministry_master_registry.sql` membuat:
- `government_ministries`: master daftar 49 kementerian dan portal resmi.
- `ministry_related_sources`: relasi kementerian ke portal program/layanan yang sudah ada.
- source record dan endpoint homepage terpisah untuk masing-masing kementerian.

## Penerapan

Database baru: Docker Compose memuat migration 001–004 pada inisialisasi volume baru.

Database existing: jalankan migration sekali, berurutan setelah 003:

```bash
docker compose exec -T postgres sh -lc 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/migrations/004_ministry_master_registry.sql
```

Jangan menghapus volume database untuk menerapkan migration.

## Verifikasi

Setelah migration:
```sql
SELECT government_type, count(*) FROM government_ministries GROUP BY government_type;
SELECT ministry_code, official_name, official_portal, verification_status
FROM government_ministries ORDER BY government_type, official_name;
```

Hasil yang diharapkan: 7 `coordinating`, 42 `ministry`, total 49. Pemeriksaan ini belum dijalankan terhadap PostgreSQL pada saat penyusunan file.

## Keterbatasan

Registry ini mencatat homepage resmi kementerian dan relasi layanan yang sudah ada di katalog. Ini belum berarti semua direktorat jenderal, badan, UPT, unit pelaksana, program, dataset, API, RSS, dan kanal layanan di bawah setiap kementerian sudah ditemukan. Tahap berikutnya adalah inventarisasi per kementerian: unit eselon I, portal program, bantuan/hibah/beasiswa/pelatihan, perizinan, data terbuka, JDIH, PPID, dan kanal pengaduan.
