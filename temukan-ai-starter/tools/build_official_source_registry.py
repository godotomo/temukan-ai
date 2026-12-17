from __future__ import annotations

import json
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
DATA_PATH = ROOT / "apps/api/app/data/official_sources.json"
MIGRATION_PATH = ROOT / "database/004_expanded_official_source_registry.sql"
DOC_PATH = ROOT / "docs/OFFICIAL_SOURCE_REGISTRY.md"

# Registry entries are discovery candidates, not public recommendations. Every entry
# stays pending review and collection permission until an editor checks the official
# owner, scope, current content, terms, and access method.
RAW = [
    ("SAPA UMKM · Kementerian UMKM", "https://umkm.go.id/", "Kementerian Usaha Mikro, Kecil, dan Menengah", ["usaha", "bisnis"], "program_owner", "national", ["program", "service", "guidance"], "Portal kementerian untuk kebijakan, layanan, dan informasi pemberdayaan UMKM."),
    ("OSS Indonesia", "https://oss.go.id/", "Kementerian Investasi dan Hilirisasi/BKPM · OSS", ["usaha", "bisnis"], "application_channel", "national", ["service", "guidance", "regulation"], "Perizinan berusaha, NIB, KBLI, dan panduan berbasis tingkat risiko; persyaratan bergantung kegiatan usaha."),
    ("Program Indonesia Pintar · Kemendikdasmen", "https://pip.kemendikdasmen.go.id/home_v1", "Kementerian Pendidikan Dasar dan Menengah", ["pendidikan", "pengelolaan-keuangan"], "program_owner", "national", ["program", "service", "guidance"], "Informasi PIP; pengecekan atau penjelasan di portal bukan keputusan penerimaan bantuan."),
    ("KIP Kuliah", "https://kip-kuliah.kemdiktisaintek.go.id/", "Kementerian Pendidikan Tinggi, Sains, dan Teknologi", ["pendidikan", "pengelolaan-keuangan"], "program_owner", "national", ["program", "service", "guidance"], "Portal dan pengumuman KIP Kuliah; jadwal serta kelayakan berubah tiap tahun dan diverifikasi oleh perguruan tinggi."),
    ("Karirhub · Kemnaker", "https://karirhub.kemnaker.go.id/", "Kementerian Ketenagakerjaan", ["pekerjaan"], "application_channel", "national", ["job_listing", "service"], "Kanal lowongan kerja; cek tanggal tutup, pemberi kerja, asal lowongan, dan status aktif pada iklan terkait."),
    ("Portal Bantuan Hukum · BPHN", "https://bphn.go.id/layanan/bantuan-hukum", "Badan Pembinaan Hukum Nasional · Kementerian Hukum", ["hukum"], "application_channel", "national", ["service", "directory", "guidance"], "Mekanisme bantuan hukum melalui Organisasi Bantuan Hukum terakreditasi; syarat dan penerimaan ditentukan pemberi bantuan."),
    ("Pustaka Pertanian · Kementan", "https://pustaka.bppsdmp.pertanian.go.id/", "Kementerian Pertanian · BPPSDMP", ["pertanian", "usaha"], "reference_library", "national", ["guidance", "reference"], "Rujukan teknis pertanian; bahan bacaan bukan bukti tersedianya bantuan, input, pembeli, atau layanan lapangan."),
    ("Kementerian Perumahan dan Kawasan Permukiman", "https://pkp.go.id/", "Kementerian Perumahan dan Kawasan Permukiman", ["rumah"], "policy_maker", "national", ["program", "service", "regulation", "guidance"], "Kebijakan dan informasi perumahan; ketersediaan program, kuota, syarat, dan jalur daerah perlu diperiksa."),
    ("Kontak OJK · APPK", "https://kontak157.ojk.go.id/appkpublicportal/", "Otoritas Jasa Keuangan", ["pengelolaan-keuangan", "hukum"], "complaint_channel", "national", ["service", "complaint_channel", "guidance"], "Kanal pengaduan dan perlindungan konsumen jasa keuangan dalam kewenangan OJK."),
    ("Indonesia Anti-Scam Centre · OJK", "https://iasc.ojk.go.id/", "Otoritas Jasa Keuangan · Satgas PASTI", ["pengelolaan-keuangan", "hukum"], "complaint_channel", "national", ["service", "complaint_channel", "guidance"], "Kanal koordinasi laporan penipuan transaksi keuangan; pelaporan tidak menjamin dana kembali dan bukan pengganti laporan polisi."),
    ("SatuBeasiswa · Kemdiktisaintek", "https://satubeasiswa.kemdiktisaintek.go.id/", "Kementerian Pendidikan Tinggi, Sains, dan Teknologi · PPAPT", ["pendidikan"], "application_channel", "national", ["scholarship", "program", "service"], "Portal pencarian/publikasi beasiswa; verifikasi penyelenggara, sumber dana, syarat, jadwal, dan status tiap beasiswa sebelum publikasi."),
    ("PDDikti", "https://pddikti.kemdiktisaintek.go.id/", "Kementerian Pendidikan Tinggi, Sains, dan Teknologi", ["pendidikan"], "data_publisher", "national", ["directory", "dataset", "institution_reference"], "Rujukan data perguruan tinggi dan program studi; bukan sumber utama beasiswa atau jaminan akreditasi untuk semua tujuan."),
    ("Kemendikdasmen", "https://www.kemendikdasmen.go.id/", "Kementerian Pendidikan Dasar dan Menengah", ["pendidikan"], "policy_maker", "national", ["program", "service", "guidance", "data"], "Portal kebijakan, layanan, pengumuman, dan data pendidikan dasar-menengah."),
    ("Kemdiktisaintek", "https://kemdiktisaintek.go.id/", "Kementerian Pendidikan Tinggi, Sains, dan Teknologi", ["pendidikan", "pekerjaan"], "policy_maker", "national", ["program", "service", "guidance", "announcement"], "Informasi program, layanan, pengumuman, dan kebijakan pendidikan tinggi, sains, dan teknologi."),
    ("SSCASN · BKN", "https://sscasn.bkn.go.id/", "Badan Kepegawaian Negara", ["pekerjaan"], "application_channel", "national", ["job_listing", "service", "regulation", "announcement"], "Portal seleksi ASN; aktifkan rujukan hanya pada periode dan pengumuman seleksi yang resmi."),
    ("Skillhub · Kemnaker", "https://skillhub.kemnaker.go.id/", "Kementerian Ketenagakerjaan", ["pekerjaan", "pendidikan", "usaha"], "application_channel", "national", ["training", "program", "service"], "Kanal informasi/pelatihan vokasi; batch, biaya, sasaran, lokasi, kuota, dan persyaratan harus dicek pada programnya."),
    ("SIAPkerja · Kemnaker", "https://siapkerja.kemnaker.go.id/", "Kementerian Ketenagakerjaan", ["pekerjaan"], "application_channel", "national", ["service", "job_listing", "training"], "Ekosistem layanan ketenagakerjaan digital; akses layanan tertentu memerlukan akun dan data pengguna."),
    ("BNSP", "https://bnsp.go.id/", "Badan Nasional Sertifikasi Profesi", ["pekerjaan", "pendidikan"], "program_owner", "national", ["directory", "service", "regulation", "guidance"], "Rujukan sertifikasi dan lembaga sertifikasi profesi; status lisensi/skema perlu dicek langsung."),
    ("SISKOP2MI · KP2MI/BP2MI", "https://siskop2mi.bp2mi.go.id/", "Kementerian Pelindungan Pekerja Migran Indonesia · BP2MI", ["pekerjaan", "hukum"], "application_channel", "national", ["service", "job_listing", "guidance", "complaint_channel"], "Kandidat portal layanan pekerja migran; konfirmasi domain/layanan aktif dan pengumuman langsung sebelum dipakai."),
    ("Badan Pusat Statistik", "https://www.bps.go.id/id", "Badan Pusat Statistik", ["usaha", "pendidikan", "pekerjaan", "bisnis", "pertanian", "rumah", "pengelolaan-keuangan"], "data_publisher", "national", ["dataset", "statistics", "regional_data"], "Statistik resmi dan indikator agregat nasional; gunakan untuk konteks, bukan menetapkan kelayakan individu."),
    ("JDIHN", "https://jdihn.go.id/", "Badan Pembinaan Hukum Nasional · Kementerian Hukum", ["hukum", "bisnis", "usaha", "rumah", "pekerjaan"], "reference_library", "national", ["regulation", "legal_document", "guidance"], "Jaringan dokumentasi hukum; cek penerbit, status berlaku, perubahan, dan tanggal dokumen pada sumber anggota."),
    ("e-Court · Mahkamah Agung", "https://ecourt.mahkamahagung.go.id/", "Mahkamah Agung Republik Indonesia", ["hukum"], "application_channel", "national", ["service", "guidance", "regulation"], "Layanan perkara elektronik; tata cara/persyaratan berbeda menurut peran, jenis perkara, dan pengadilan."),
    ("Peraturan.go.id", "https://peraturan.go.id/", "Kementerian Hukum · Direktorat Jenderal Peraturan Perundang-undangan", ["hukum", "usaha", "bisnis", "pekerjaan", "rumah"], "reference_library", "national", ["regulation", "legal_document"], "Basis data peraturan; validasi status berlaku dan perubahan pada dokumen resmi penerbit."),
    ("Ombudsman Republik Indonesia", "https://ombudsman.go.id/", "Ombudsman Republik Indonesia", ["hukum"], "complaint_channel", "national", ["service", "complaint_channel", "guidance", "directory"], "Informasi pengawasan dan pengaduan pelayanan publik; ruang lingkup dan kelengkapan laporan mengikuti ketentuan Ombudsman."),
    ("SP4N-LAPOR!", "https://lapor.go.id/", "Kementerian PANRB · Kantor Staf Presiden · Ombudsman RI", ["hukum"], "complaint_channel", "national", ["service", "complaint_channel", "guidance"], "Kanal aspirasi/pengaduan pelayanan publik; jangan mengirim data sensitif melalui contoh atau sistem TEMUKAN."),
    ("LKPP", "https://www.lkpp.go.id/", "Lembaga Kebijakan Pengadaan Barang/Jasa Pemerintah", ["usaha", "bisnis", "hukum"], "policy_maker", "national", ["procurement", "regulation", "guidance", "service"], "Kebijakan dan panduan pengadaan pemerintah; aturan dan mekanisme penyedia harus dicek pada proses terkait."),
    ("INAPROC", "https://inaproc.id/", "Lembaga Kebijakan Pengadaan Barang/Jasa Pemerintah", ["usaha", "bisnis"], "application_channel", "national", ["procurement", "dataset", "service", "guidance"], "Portal ekosistem pengadaan pemerintah, termasuk aplikasi SiRUP dan katalog; tidak setiap pengadaan sesuai kapasitas usaha."),
    ("SiRUP · INAPROC", "https://sirup.inaproc.id/", "Lembaga Kebijakan Pengadaan Barang/Jasa Pemerintah", ["usaha", "bisnis"], "data_publisher", "national", ["procurement", "dataset"], "Rencana umum pengadaan; rencana bukan tender aktif, kontrak, atau jaminan kesempatan menang."),
    ("Kementerian Perdagangan", "https://www.kemendag.go.id/", "Kementerian Perdagangan", ["bisnis", "usaha"], "policy_maker", "national", ["program", "service", "regulation", "guidance", "market_information"], "Kebijakan perdagangan, informasi pasar dan layanan; detail ekspor-impor perlu diverifikasi sesuai komoditas."),
    ("Direktorat Jenderal Bea dan Cukai", "https://www.beacukai.go.id/", "Kementerian Keuangan · Direktorat Jenderal Bea dan Cukai", ["bisnis", "usaha"], "application_channel", "national", ["service", "regulation", "guidance", "contact"], "Informasi layanan kepabeanan dan cukai; kewajiban bergantung barang, tujuan, dan transaksi."),
    ("Kementerian Koperasi", "https://kop.go.id/", "Kementerian Koperasi", ["usaha", "bisnis"], "program_owner", "national", ["program", "service", "guidance"], "Informasi kebijakan dan layanan perkoperasian; keikutsertaan program harus dikonfirmasi ke penyelenggara."),
    ("SMESCO Indonesia", "https://smesco.go.id/", "SMESCO Indonesia · lembaga layanan/pengembangan UMKM", ["usaha", "bisnis"], "delivery_partner", "national", ["service", "training", "market_access", "guidance"], "Lembaga layanan dan pengembangan UMKM; dibedakan dari kementerian dan verifikasi status program/biaya."),
    ("Kementerian Pertanian", "https://pertanian.go.id/", "Kementerian Pertanian", ["pertanian", "usaha", "bisnis"], "policy_maker", "national", ["program", "service", "regulation", "guidance", "announcement"], "Kebijakan, berita, layanan, dan informasi pertanian; pengumuman umum bukan konfirmasi bantuan tersedia."),
    ("CYBEX Pertanian", "https://cybex.pertanian.go.id/", "Kementerian Pertanian · BPPSDMP", ["pertanian"], "reference_library", "national", ["guidance", "training", "extension"], "Kandidat portal penyuluhan pertanian; konfirmasi akses aktif dan kebijakan pemanfaatan sebelum integrasi."),
    ("Ditjen Prasarana dan Sarana Pertanian", "https://psp.pertanian.go.id/", "Kementerian Pertanian · Ditjen PSP", ["pertanian", "usaha"], "program_owner", "national", ["program", "regulation", "guidance", "service"], "Informasi sarana/prasarana pertanian dan kebijakan terkait; ketentuan pupuk/subsidi harus diverifikasi per musim/wilayah."),
    ("BMKG", "https://www.bmkg.go.id/", "Badan Meteorologi, Klimatologi, dan Geofisika", ["pertanian", "rumah"], "data_publisher", "national", ["weather", "climate", "warning", "dataset"], "Cuaca/iklim/peringatan untuk konteks risiko; bukan pengganti arahan teknis lokal."),
    ("Badan Pangan Nasional", "https://badanpangan.go.id/", "Badan Pangan Nasional", ["pertanian", "bisnis", "pengelolaan-keuangan"], "policy_maker", "national", ["food_price", "program", "dataset", "regulation"], "Kebijakan pangan, ketersediaan, harga, dan keamanan pangan; data/waktu rilis perlu dicantumkan."),
    ("Badan Karantina Indonesia", "https://karantinaindonesia.go.id/", "Badan Karantina Indonesia", ["pertanian", "bisnis"], "application_channel", "national", ["service", "regulation", "guidance", "contact"], "Karantina hewan, ikan, tumbuhan dan layanan/perizinan terkait; syarat ditentukan komoditas serta rute."),
    ("Kementerian Kelautan dan Perikanan", "https://kkp.go.id/", "Kementerian Kelautan dan Perikanan", ["pertanian", "usaha", "bisnis"], "policy_maker", "national", ["program", "service", "guidance", "regulation"], "Kebijakan dan layanan perikanan/kelautan; program lokal dan syarat kelompok perlu pemeriksaan khusus."),
    ("BP Tapera", "https://www.tapera.go.id/", "Badan Pengelola Tabungan Perumahan Rakyat", ["rumah", "pengelolaan-keuangan"], "program_owner", "national", ["program", "service", "guidance", "dataset"], "Informasi pembiayaan perumahan dan kepesertaan; perubahan layanan/kanal dan syarat harus dikonfirmasi."),
    ("Kementerian Pekerjaan Umum", "https://pu.go.id/", "Kementerian Pekerjaan Umum", ["rumah", "pertanian"], "policy_maker", "national", ["program", "service", "regulation", "guidance"], "Kebijakan/prasarana umum, air dan sanitasi; layanan dan kewenangan dapat berada pada pemda/operator."),
    ("BPJS Kesehatan", "https://www.bpjs-kesehatan.go.id/", "BPJS Kesehatan", ["rumah", "pengelolaan-keuangan"], "application_channel", "national", ["service", "directory", "contact", "guidance"], "Layanan JKN, fasilitas kesehatan, kepesertaan dan pengaduan; jangan mengumpulkan data peserta atau kondisi kesehatan."),
    ("Perlinsos · Kementerian Sosial", "https://perlinsos.kemensos.go.id/", "Kementerian Sosial", ["pengelolaan-keuangan", "rumah"], "application_channel", "national", ["program", "service", "guidance"], "Informasi/kanal perlindungan sosial; data penerima tidak boleh diambil sebagai dataset publik atau disimpan oleh TEMUKAN."),
    ("Cek Bansos · Kementerian Sosial", "https://cekbansos.kemensos.go.id/", "Kementerian Sosial", ["pengelolaan-keuangan", "rumah"], "application_channel", "national", ["service", "guidance"], "Portal pengecekan individu yang memerlukan NIK; tautkan saja, jangan lakukan query otomatis atau simpan hasil personal."),
    ("Informasi DTSEN · Kementerian Sosial", "https://kemensos.go.id/program-bantuan-sosial/dtsen", "Kementerian Sosial · BPS", ["pengelolaan-keuangan", "rumah"], "policy_maker", "national", ["regulation", "guidance", "data_governance"], "Rujukan kebijakan DTSEN; data individual/terbatas bukan data publik yang boleh diambil atau dipakai untuk menyimpulkan kelayakan."),
    ("Otoritas Jasa Keuangan", "https://www.ojk.go.id/", "Otoritas Jasa Keuangan", ["pengelolaan-keuangan", "bisnis", "hukum"], "policy_maker", "national", ["regulation", "directory", "complaint_channel", "guidance"], "Regulasi, informasi legalitas, edukasi, dan kanal konsumen sektor jasa keuangan; legalitas entitas cek pada layanan resmi terkini."),
    ("Sikapi Uangmu · OJK", "https://sikapiuangmu.ojk.go.id/", "Otoritas Jasa Keuangan", ["pengelolaan-keuangan"], "reference_library", "national", ["financial_literacy", "guidance"], "Materi edukasi keuangan; bukan rekomendasi produk atau nasihat keuangan personal."),
    ("LAPS SJK", "https://lapssjk.id/", "Lembaga Alternatif Penyelesaian Sengketa Sektor Jasa Keuangan", ["pengelolaan-keuangan", "hukum"], "complaint_channel", "national", ["service", "complaint_channel", "guidance"], "Lembaga penyelesaian sengketa sektor jasa keuangan berizin OJK; periksa kelayakan sengketa, prosedur, dan kanal terbaru."),
    ("Bank Indonesia", "https://www.bi.go.id/id/default.aspx", "Bank Indonesia", ["pengelolaan-keuangan", "bisnis"], "policy_maker", "national", ["regulation", "dataset", "financial_literacy", "payment_system"], "Informasi sistem pembayaran, kebijakan, dan statistik; bukan kanal bantuan tunai atau jaminan akses kredit."),
    ("Satu Data Indonesia", "https://data.go.id/", "Kementerian PPN/Bappenas · Satu Data Indonesia", ["usaha", "pendidikan", "pekerjaan", "bisnis", "pertanian", "rumah", "pengelolaan-keuangan"], "data_publisher", "national", ["dataset", "regional_data", "statistics"], "Katalog dataset pemerintah; cek metadata, produsen, tahun, definisi, lisensi, dan status mutakhir tiap dataset."),
    ("Satu Data Komdigi", "https://data.komdigi.go.id/", "Kementerian Komunikasi dan Digital", ["usaha", "pekerjaan", "bisnis"], "data_publisher", "national", ["dataset", "digital_connectivity", "statistics"], "Katalog data digital/konektivitas; periksa metadata dan batas penggunaan dataset."),
    ("Pemerintah Provinsi Jawa Barat", "https://jabarprov.go.id/", "Pemerintah Provinsi Jawa Barat", ["usaha", "pendidikan", "pekerjaan", "hukum", "bisnis", "pertanian", "rumah", "pengelolaan-keuangan"], "program_owner", "province", ["program", "service", "announcement", "contact"], "Portal pemerintah provinsi untuk pengumuman dan layanan daerah; status situs/domain serta tiap dinas perlu diperiksa editor."),
    ("Galura · Data Jawa Barat", "https://galura.jabarprov.go.id/", "Pemerintah Provinsi Jawa Barat · Satu Data", ["usaha", "pendidikan", "pekerjaan", "bisnis", "pertanian", "rumah", "pengelolaan-keuangan"], "data_publisher", "province", ["dataset", "regional_data", "statistics"], "Kandidat portal/dataset daerah; validasi ketersediaan layanan, produsen, pembaruan, dan lisensi sebelum mengutip."),
    ("Pemerintah Kota Banjar", "https://banjarkota.go.id/", "Pemerintah Kota Banjar", ["usaha", "pendidikan", "pekerjaan", "hukum", "bisnis", "pertanian", "rumah", "pengelolaan-keuangan"], "program_owner", "regency_city", ["program", "service", "announcement", "contact"], "Portal Pemkot Banjar untuk pengumuman/layanan dan rujukan dinas; kandidat pilot daerah, perlu konfirmasi halaman tiap OPD."),
    ("BPS Kota Banjar", "https://banjarkota.bps.go.id/", "Badan Pusat Statistik Kota Banjar", ["usaha", "pendidikan", "pekerjaan", "bisnis", "pertanian", "rumah", "pengelolaan-keuangan"], "data_publisher", "regency_city", ["dataset", "regional_data", "statistics"], "Statistik agregat Kota Banjar; bukan data kelayakan personal dan cek periode rilis setiap tabel."),
]

EXTRA_ENDPOINTS = {
    "Kontak OJK · APPK": [
        {"label": "Kontak 157", "url": "https://kontak157.ojk.go.id/", "endpoint_type": "landing_page"},
    ],
    "Portal Bantuan Hukum · BPHN": [
        {"label": "Portal Informasi Bantuan Hukum", "url": "https://bantuanhukum.bphn.go.id/", "endpoint_type": "service_page"},
    ],
}

CATEGORIES = {"usaha", "pendidikan", "pekerjaan", "hukum", "bisnis", "pertanian", "rumah", "pengelolaan-keuangan"}
AUTHORITY = {"policy_maker", "program_owner", "operator", "application_channel", "data_publisher", "complaint_channel", "delivery_partner", "reference_library"}


def quote(value: str) -> str:
    return "'" + value.replace("'", "''") + "'"


def normalized_url(url: str) -> str:
    parsed = urlparse(url)
    path = parsed.path.rstrip("/")
    return f"{parsed.scheme.lower()}://{parsed.netloc.lower()}{path}"


def inferred_content_types(code: str, name: str, note: str, suggested_method: str) -> list[str]:
    text = f"{code} {name} {note}".lower()
    tags = []
    if suggested_method == "open_dataset" or any(k in text for k in ("dataset", "statistik", "data terbuka", "data wilayah")):
        tags.extend(["dataset", "statistics"])
    if any(k in text for k in ("lowongan", "rekrutmen", "penerimaan", "seleksi", "karier", "cpns", "pppk", "magang")):
        tags.extend(["job_listing", "announcement"])
    if any(k in text for k in ("beasiswa", "kip", "pip", "pendidikan", "spmb", "ptkin", "kedinasan", "taruna")):
        tags.extend(["program", "education", "announcement"])
    if any(k in text for k in ("hukum", "peraturan", "jdih", "regulasi")):
        tags.extend(["regulation", "legal_document"] )
    if any(k in text for k in ("layanan", "portal", "aplikasi", "pengajuan", "pendaftaran")):
        tags.append("service")
    if any(k in text for k in ("cuaca", "iklim", "peringatan")):
        tags.extend(["weather", "warning"])
    if not tags:
        tags.extend(["program", "service", "guidance"])
    return list(dict.fromkeys(tags))


def add_registry_record(records: list[dict], by_url: dict[str, dict], *, code: str, version: str,
                        name: str, url: str, organization: str, categories: list[str],
                        notes: str, suggested_method: str = "public_web", frequency: str = "on_demand",
                        authority: str = "policy_maker", level: str = "national", source_type: str = "manual") -> None:
    assert set(categories) <= CATEGORIES, (code, categories)
    assert suggested_method in {"public_web", "open_dataset", "manual", "manual_review", "rss", "api"}, (code, suggested_method)
    assert frequency in {"daily", "weekly", "monthly", "quarterly", "on_demand"}, (code, frequency)
    host = urlparse(url).hostname
    assert host and url.startswith("https://"), (code, url)
    key = normalized_url(url)
    existing = by_url.get(key)
    entry_code = f"{version}:{code}"
    new_notes = notes.strip()
    if existing:
        existing["categories"] = sorted(set(existing["categories"]) | set(categories))
        codes = set((existing.get("source_code") or "").split(";")) - {""}
        codes.add(entry_code)
        existing["source_code"] = ";".join(sorted(codes))
        versions = set((existing.get("registry_version") or "").split(";")) - {""}
        versions.add(version)
        existing["registry_version"] = ";".join(sorted(versions))
        suggestions = set((existing.get("suggested_access_method") or "").split(";")) - {""}
        suggestions.add(suggested_method)
        existing["suggested_access_method"] = ";".join(sorted(suggestions))
        note_items = [x.strip() for x in existing.get("source_notes", "").split("\n") if x.strip()]
        if new_notes and new_notes not in note_items:
            note_items.append(new_notes)
        existing["source_notes"] = "\n".join(note_items)
        # This is an editorial review proposal, never a fetch/sync schedule. Prefer the shortest review interval.
        rank = {"daily": 1, "weekly": 2, "monthly": 3, "quarterly": 4, "on_demand": 5}
        if rank[frequency] < rank[existing["update_frequency"]]:
            existing["update_frequency"] = frequency
        existing["content_types"] = list(dict.fromkeys(existing["content_types"] + inferred_content_types(code, name, new_notes, suggested_method)))
        if level != "national" and existing["source_level"] == "national":
            existing["source_level"] = level
        return

    review_note = "Kandidat dari katalog eksternal TEMUKAN. Belum diverifikasi dan tidak disetujui untuk ekstraksi otomatis; konfirmasi pemilik domain, fungsi, periode, cakupan, ketentuan, dan metode akses sebelum digunakan."
    if code == "KUR_EKON":
        review_note += " Pemeriksaan awal 17 Desember 2026 pernah menampilkan halaman Account Suspended; status harus dicek ulang dan sumber ini tidak boleh dipakai sebagai aktif tanpa verifikasi."
    record = {
        "name": name, "base_url": url, "organization_name": organization,
        "organization_type": "government", "official_domain": host, "categories": sorted(set(categories)),
        "authority_type": authority, "source_level": level,
        "content_types": inferred_content_types(code, name, new_notes, suggested_method),
        "access_method": "manual", "suggested_access_method": suggested_method,
        "access_permission_status": "pending", "trust_level": "A", "verification_status": "pending",
        "update_frequency": frequency, "requires_human_review": True, "freshness_days": None,
        "contact_url": None, "jurisdiction_notes": new_notes or f"Kandidat rujukan {name}; periksa cakupan dan informasi terbaru pada portal resmi.",
        "source_notes": new_notes, "source_code": entry_code, "registry_version": version,
        "review_note": review_note,
        "endpoints": [{"label": "Halaman utama/layanan", "url": url, "endpoint_type": "landing_page", "verification_status": "pending"}],
    }
    if level == "province":
        record["region_code"] = "32"
    elif level == "regency_city":
        record["province_code"] = "32"
        record["region_code"] = "3279" if "banjar" in code.lower() or "banjar" in name.lower() else "3203"
    records.append(record)
    by_url[key] = record


def add_upstream_registries(records: list[dict]) -> None:
    by_url = {normalized_url(r["base_url"]): r for r in records}
    upstream_dir = ROOT / "apps/api/app/data/upstream"
    government = json.loads((upstream_dir / "government_sources_v2.json").read_text(encoding="utf-8"))
    for source in government["sources"]:
        name = source["name"]
        code = source["code"]
        notes = source.get("notes", "")
        if code == "KUR_EKON":
            notes += " Pemeriksaan baca-saja 17 Desember 2026 sebelumnya menampilkan Account Suspended; belum membuktikan status layanan atau izin integrasi."
        level = "province" if code in {"JABAR_DATA", "JABAR_GALURA", "JABAR_PORTAL"} else "regency_city" if code in {"PEMKOT_BANJAR", "CIANJUR_KAB", "BPS_CIANJUR"} else "national"
        authority = "data_publisher" if source.get("access_method") == "open_dataset" else "reference_library" if code in {"JDIHN", "PERATURAN", "JDIH_BPJPH"} else "complaint_channel" if code in {"LAPOR", "OMBUDSMAN"} else "application_channel" if code in {"SIHALAL", "SATUSEHAT", "CEKBANSOS", "SIRUP", "KATALOG_INAPROC"} else "program_owner" if code in {"KUR_EKON", "PIP_DIKDASMEN", "KIP_KULIAH", "TAPERA", "BPJPH", "BPJSTK"} else "policy_maker"
        add_registry_record(records, by_url, code=code, version="government_sources_v2",
            name=name, url=source["url"], organization=source.get("organization", "Instansi pemerintah; verifikasi pemilik"),
            categories=source.get("categories", []), notes=notes,
            suggested_method=source.get("access_method", "manual"), frequency=source.get("frequency", "on_demand"),
            authority=authority, level=level)

    ministries = json.loads((upstream_dir / "ministries_v1.json").read_text(encoding="utf-8"))
    for ministry in ministries["ministries"]:
        add_registry_record(records, by_url, code=ministry["code"], version="ministries_v1",
            name=ministry["name"], url=ministry["official_portal"], organization=ministry["name"],
            categories=ministry.get("categories", []), notes=ministry.get("discovery_basis", "Portal kandidat dari direktori kementerian."),
            suggested_method="manual", frequency="on_demand", authority="policy_maker", level="national")

    career = json.loads((upstream_dir / "career_education_sources_v1.json").read_text(encoding="utf-8"))
    for source in career["sources"]:
        source_type = source.get("source_type", "")
        if source_type in {"scholarship", "scholarship_application", "school_education_support"}:
            categories = ["pendidikan", "pengelolaan-keuangan"] if source_type == "school_education_support" else ["pendidikan"]
        elif source_type in {"higher_education_admission", "civil_service_school", "military_education", "police_education", "vocational_education_admission", "institution_and_program_lookup", "student_program"}:
            categories = ["pendidikan"]
        elif source_type in {"military_recruitment", "police_recruitment", "asn_recruitment", "agency_recruitment", "job_marketplace", "internship", "employment_services", "state_owned_enterprise_recruitment", "policy_and_schedule"}:
            categories = ["pekerjaan"]
        else:
            categories = ["pendidikan", "pekerjaan"]
        if source_type in {"scholarship", "scholarship_application"}:
            authority = "application_channel"
        elif source_type in {"institution_and_program_lookup"}:
            authority = "data_publisher"
        elif source_type in {"policy_and_schedule"}:
            authority = "policy_maker"
        else:
            authority = "application_channel"
        review_policy = source.get("refresh_policy", "event_driven_plus_weekly_check")
        frequency = "daily" if "daily" in review_policy else "weekly" if "weekly" in review_policy or "event_driven" in review_policy else "monthly"
        notes = f"Cakupan registry: {source.get('scope', '')}. {source.get('notes', '')}".strip()
        add_registry_record(records, by_url, code=source["code"], version="career_education_sources_v1",
            name=source["name"], url=source["url"], organization=source.get("owner", "Pemilik program perlu diverifikasi"),
            categories=categories, notes=notes, suggested_method=source.get("access_method", "manual_review"),
            frequency=frequency, authority=authority, level="national", source_type=source_type)

    # Additional official references listed in docs/sumber.md but outside the three machine registries.
    docs_sources = [
        ("BIG", "Badan Informasi Geospasial", "https://www.big.go.id/", "Data geospasial nasional dan referensi batas/peta wilayah; cek lisensi tiap dataset.", ["usaha", "hukum", "pertanian", "rumah"], "data_publisher", "monthly"),
        ("INA_GEO", "Ina-Geoportal", "https://tanahair.indonesia.go.id/", "Kandidat portal peta dan data geospasial; periksa metadata, lisensi, dan akses per dataset.", ["usaha", "pertanian", "rumah"], "data_publisher", "monthly"),
        ("PERATURAN_BPK", "Database Peraturan BPK", "https://peraturan.bpk.go.id/", "Penelusuran peraturan dan status; validasi dokumen pada penerbit dan JDIH terkait.", ["hukum", "usaha", "bisnis", "pekerjaan", "rumah"], "reference_library", "weekly"),
        ("LPDP", "LPDP", "https://lpdp.kemenkeu.go.id/", "Beasiswa dan pendanaan pendidikan; periode, jalur, dan syarat berubah per batch.", ["pendidikan"], "program_owner", "weekly"),
        ("EMIS", "EMIS Kementerian Agama", "https://emis.kemenag.go.id/", "Data dan layanan pendidikan Kemenag; akses tertentu terbatas dan bukan untuk pengambilan data personal.", ["pendidikan"], "data_publisher", "monthly"),
        ("JDIH_MA", "JDIH Mahkamah Agung", "https://jdih.mahkamahagung.go.id/", "Dokumentasi hukum Mahkamah Agung; validasi status dan dokumen sumber.", ["hukum"], "reference_library", "monthly"),
        ("MA", "Mahkamah Agung Republik Indonesia", "https://mahkamahagung.go.id/", "Informasi kelembagaan dan layanan peradilan; jangan menyimpulkan hasil perkara.", ["hukum"], "policy_maker", "monthly"),
        ("MKRI", "Mahkamah Konstitusi", "https://www.mkri.id/", "Putusan dan informasi konstitusi; pastikan dokumen dan tanggal putusan.", ["hukum"], "reference_library", "monthly"),
        ("KY", "Komisi Yudisial", "https://komisiyudisial.go.id/", "Informasi pengawasan perilaku hakim dan layanan kelembagaan.", ["hukum"], "complaint_channel", "monthly"),
        ("BRMP", "Badan Perakitan dan Modernisasi Pertanian", "https://brmp.pertanian.go.id/", "Kandidat rujukan teknologi dan inovasi pertanian; verifikasi struktur instansi dan halaman aktif.", ["pertanian", "usaha"], "reference_library", "monthly"),
        ("SURVEY_PERTANIAN", "Sistem Informasi Pertanian Kementan", "https://survey.pertanian.go.id/", "Kandidat sistem informasi pertanian; sebagian layanan dapat terbatas untuk petugas, jangan otomatisasi akun.", ["pertanian"], "application_channel", "on_demand"),
        ("PANEL_HARGA", "Panel Harga Pangan", "https://panelharga.badanpangan.go.id/", "Informasi harga pangan; periksa tanggal, komoditas, satuan, cakupan pasar, dan status dataset.", ["pertanian", "usaha", "bisnis", "pengelolaan-keuangan"], "data_publisher", "daily"),
        ("SIKUMBANG", "SiKumbang · BP Tapera", "https://sikumbang.tapera.go.id/", "Kandidat informasi rumah yang terdaftar; verifikasi cakupan, data listing, serta syarat pemanfaatan.", ["rumah"], "data_publisher", "weekly"),
        ("KEMENSOS", "Kementerian Sosial", "https://kemensos.go.id/", "Informasi kebijakan dan program sosial; data individual bansos bukan dataset publik.", ["rumah", "pengelolaan-keuangan"], "policy_maker", "weekly"),
        ("KEMENDAGRI", "Kementerian Dalam Negeri", "https://www.kemendagri.go.id/", "Kebijakan pemerintahan daerah dan administrasi; data kependudukan individual dilarang dikumpulkan.", ["hukum", "rumah", "usaha"], "policy_maker", "weekly"),
        ("KEMENKUM", "Kementerian Hukum", "https://www.kemenkum.go.id/", "Kebijakan dan layanan hukum; cek struktur organisasi/domain terkini.", ["hukum", "usaha", "bisnis"], "policy_maker", "weekly"),
    ]
    for code, name, url, notes, categories, authority, frequency in docs_sources:
        add_registry_record(records, by_url, code=code, version="docs_sumber_md", name=name, url=url,
            organization=name, categories=categories, notes=notes, suggested_method="manual",
            frequency=frequency, authority=authority, level="national")


def main() -> None:
    records = []
    for name, url, organization, categories, authority, level, content_types, notes in RAW:
        assert set(categories) <= CATEGORIES, (name, categories)
        assert authority in AUTHORITY, (name, authority)
        host = urlparse(url).hostname
        assert host and url.startswith("https://"), (name, url)
        records.append({
            "name": name,
            "base_url": url,
            "organization_name": organization,
            "organization_type": "institution" if authority == "delivery_partner" else "government",
            "official_domain": host,
            "categories": categories,
            "authority_type": authority,
            "source_level": level,
            "content_types": content_types,
            "access_method": "manual",
            "suggested_access_method": "manual",
            "source_code": None,
            "registry_version": "TEMUKAN_curated_v1",
            "source_notes": notes,
            "access_permission_status": "pending",
            "trust_level": "B" if authority == "delivery_partner" else "A",
            "verification_status": "pending",
            "update_frequency": "on_demand",
            "requires_human_review": True,
            "freshness_days": None,
            "contact_url": None,
            "jurisdiction_notes": notes,
            "review_note": "Kandidat direktori. Belum disetujui untuk ekstraksi otomatis atau rekomendasi publik; verifikasi pemilik domain, halaman, cakupan, status, dan izin akses oleh reviewer TEMUKAN.",
            "endpoints": [
                {"label": "Halaman utama/layanan", "url": url, "endpoint_type": "landing_page", "verification_status": "pending"},
                *[{**endpoint, "verification_status": "pending"} for endpoint in EXTRA_ENDPOINTS.get(name, [])],
            ],
        })

    add_upstream_registries(records)

    DATA_PATH.parent.mkdir(parents=True, exist_ok=True)
    DATA_PATH.write_text(json.dumps({"schema_version": 1, "catalog_count": len(records), "sources": records}, ensure_ascii=False, indent=2) + "\n")

    sql = [
        "-- Expanded official-first source directory. All entries are candidates only:",
        "-- trust class is not a collection permit; review and permission intentionally remain pending.",
        "BEGIN;",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS verification_status VARCHAR(24) NOT NULL DEFAULT 'pending';",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS update_frequency VARCHAR(24) NOT NULL DEFAULT 'on_demand';",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS content_types TEXT[] NOT NULL DEFAULT '{}';",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS requires_human_review BOOLEAN NOT NULL DEFAULT TRUE;",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMPTZ;",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS review_note TEXT;",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS source_code TEXT;",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS registry_version TEXT NOT NULL DEFAULT 'TEMUKAN_curated_v1';",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS suggested_access_method TEXT NOT NULL DEFAULT 'manual';",
        "ALTER TABLE sources ADD COLUMN IF NOT EXISTS source_notes TEXT;",
        "DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='sources_verification_status_ck') THEN ALTER TABLE sources ADD CONSTRAINT sources_verification_status_ck CHECK (verification_status IN ('pending','verified','rejected','needs_update')); END IF; END $$;",
        "DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='sources_update_frequency_ck') THEN ALTER TABLE sources ADD CONSTRAINT sources_update_frequency_ck CHECK (update_frequency IN ('daily','weekly','monthly','quarterly','on_demand')); END IF; END $$;",
        "CREATE TABLE IF NOT EXISTS source_endpoints (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE, label VARCHAR(180) NOT NULL, endpoint_type VARCHAR(32) NOT NULL CHECK (endpoint_type IN ('landing_page','service_page','api','dataset','rss','directory','contact','terms','legal_document')), url TEXT NOT NULL, access_method VARCHAR(24) NOT NULL DEFAULT 'manual' CHECK (access_method IN ('official_api','open_dataset','rss','approved_web','manual')), verification_status VARCHAR(24) NOT NULL DEFAULT 'pending' CHECK (verification_status IN ('pending','verified','rejected','needs_update')), access_permission_status VARCHAR(24) NOT NULL DEFAULT 'pending' CHECK (access_permission_status IN ('pending','approved','restricted','denied')), last_checked_at TIMESTAMPTZ, notes TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), UNIQUE(source_id,url));",
        "CREATE INDEX IF NOT EXISTS idx_source_endpoints_status ON source_endpoints(source_id, verification_status, access_permission_status);",
        "CREATE TABLE IF NOT EXISTS source_regions (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE, scope_type VARCHAR(24) NOT NULL CHECK (scope_type IN ('national','province','regency_city','district','village','online')), province_code VARCHAR(20), regency_code VARCHAR(20), district_code VARCHAR(20), village_code VARCHAR(30), notes TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), CHECK ((scope_type IN ('national','online')) OR (scope_type='province' AND province_code IS NOT NULL) OR (scope_type='regency_city' AND regency_code IS NOT NULL) OR (scope_type='district' AND district_code IS NOT NULL) OR (scope_type='village' AND village_code IS NOT NULL)));",
        "CREATE INDEX IF NOT EXISTS idx_source_regions_lookup ON source_regions(scope_type, province_code, regency_code);",
        "CREATE TABLE IF NOT EXISTS source_sync_logs (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE, endpoint_id UUID REFERENCES source_endpoints(id) ON DELETE SET NULL, status VARCHAR(24) NOT NULL CHECK (status IN ('queued','running','succeeded','failed','blocked','skipped')), access_method VARCHAR(24) NOT NULL, started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), finished_at TIMESTAMPTZ, http_status INTEGER, items_seen INTEGER NOT NULL DEFAULT 0, error_code VARCHAR(80), notes TEXT, CHECK (items_seen >= 0));",
        "CREATE INDEX IF NOT EXISTS idx_source_sync_logs_recent ON source_sync_logs(source_id, started_at DESC);",
        "CREATE TABLE IF NOT EXISTS source_change_logs (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE, endpoint_id UUID REFERENCES source_endpoints(id) ON DELETE SET NULL, change_type VARCHAR(32) NOT NULL CHECK (change_type IN ('content_changed','endpoint_changed','terms_changed','status_changed','scope_changed','ownership_changed')), observed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), previous_hash VARCHAR(128), current_hash VARCHAR(128), summary TEXT, reviewer_id UUID REFERENCES users(id) ON DELETE SET NULL, reviewed_at TIMESTAMPTZ, review_decision VARCHAR(24) CHECK (review_decision IS NULL OR review_decision IN ('pending','accepted','rejected')));",
        "CREATE INDEX IF NOT EXISTS idx_source_change_logs_recent ON source_change_logs(source_id, observed_at DESC);",
        "UPDATE sources SET base_url='https://kip-kuliah.kemdiktisaintek.go.id/' WHERE name='KIP Kuliah' AND base_url='https://kip-kuliah.kemdiktisaintek.go.id/panduan';",
        "UPDATE sources SET base_url='https://kontak157.ojk.go.id/appkpublicportal/' WHERE name='Kontak OJK · APPK' AND base_url='https://kontak157.ojk.go.id/';",
        "UPDATE sources SET base_url='https://bphn.go.id/layanan/bantuan-hukum' WHERE name='Portal Bantuan Hukum · BPHN' AND base_url='https://bantuanhukum.bphn.go.id/';",
    ]

    for r in records:
        sql.extend([
            f"INSERT INTO organizations(id,name,organization_type,official_domain,verification_status) SELECT gen_random_uuid(),{quote(r['organization_name'])},{quote(r['organization_type'])},{quote(r['official_domain'])},'pending' WHERE NOT EXISTS (SELECT 1 FROM organizations WHERE official_domain={quote(r['official_domain'])});",
            f"UPDATE organizations SET name={quote(r['organization_name'])}, organization_type={quote(r['organization_type'])}, verification_status=CASE WHEN verification_status='verified' THEN 'verified' ELSE 'pending' END WHERE official_domain={quote(r['official_domain'])};",
            f"INSERT INTO sources(id,organization_id,name,base_url,source_type,trust_level,access_permission_status,authority_type,source_level,access_method,allowed_domains,jurisdiction_notes,contact_url,is_active,verification_status,update_frequency,content_types,requires_human_review,review_note,source_code,registry_version,suggested_access_method,source_notes) SELECT gen_random_uuid(),o.id,{quote(r['name'])},{quote(r['base_url'])},'manual',{quote(r['trust_level'])},'pending',{quote(r['authority_type'])},{quote(r['source_level'])},'manual',ARRAY[{quote(r['official_domain'])}]::text[],{quote(r['jurisdiction_notes'])},NULL,TRUE,'pending',{quote(r['update_frequency'])},ARRAY[{','.join(quote(x) for x in r['content_types'])}]::text[],TRUE,{quote(r['review_note'])},{quote(r['source_code']) if r.get('source_code') else 'NULL'},{quote(r['registry_version'])},{quote(r['suggested_access_method'])},{quote(r['source_notes']) if r.get('source_notes') else 'NULL'} FROM organizations o WHERE o.official_domain={quote(r['official_domain'])} AND NOT EXISTS (SELECT 1 FROM sources s WHERE s.base_url={quote(r['base_url'])});",
            f"UPDATE sources SET organization_id=(SELECT id FROM organizations WHERE official_domain={quote(r['official_domain'])} ORDER BY created_at NULLS LAST LIMIT 1), name={quote(r['name'])},source_type='manual',trust_level={quote(r['trust_level'])},access_permission_status='pending',authority_type={quote(r['authority_type'])},source_level={quote(r['source_level'])},access_method='manual',allowed_domains=ARRAY[{quote(r['official_domain'])}]::text[],jurisdiction_notes={quote(r['jurisdiction_notes'])},verification_status='pending',update_frequency={quote(r['update_frequency'])},content_types=ARRAY[{','.join(quote(x) for x in r['content_types'])}]::text[],requires_human_review=TRUE,review_note={quote(r['review_note'])},source_code={quote(r['source_code']) if r.get('source_code') else 'NULL'},registry_version={quote(r['registry_version'])},suggested_access_method={quote(r['suggested_access_method'])},source_notes={quote(r['source_notes']) if r.get('source_notes') else 'NULL'} WHERE id=(SELECT id FROM sources WHERE base_url={quote(r['base_url'])} ORDER BY created_at NULLS LAST,id LIMIT 1);",
            f"DELETE FROM source_categories sc USING sources s WHERE sc.source_id=s.id AND s.base_url={quote(r['base_url'])};",
            f"INSERT INTO source_categories(source_id,category_id,relation_type) SELECT s.id,c.id,'supports' FROM sources s CROSS JOIN categories c WHERE s.base_url={quote(r['base_url'])} AND c.slug IN ({','.join(quote(x) for x in r['categories'])}) ON CONFLICT DO NOTHING;",
        ])
        for endpoint in r["endpoints"]:
            sql.append(
                f"INSERT INTO source_endpoints(source_id,label,endpoint_type,url,access_method,verification_status,access_permission_status,notes) SELECT s.id,{quote(endpoint['label'])},{quote(endpoint['endpoint_type'])},{quote(endpoint['url'])},'manual','pending','pending',{quote(r['review_note'])} FROM sources s WHERE s.base_url={quote(r['base_url'])} ON CONFLICT(source_id,url) DO UPDATE SET label=EXCLUDED.label,endpoint_type=EXCLUDED.endpoint_type,verification_status='pending',access_permission_status='pending',notes=EXCLUDED.notes;"
            )
        if r["source_level"] == "province":
            province_code = str(r.get("province_code", "32"))
            sql.append(f"INSERT INTO source_regions(source_id,scope_type,province_code,notes) SELECT id,'province',{quote(province_code)},{quote(r['jurisdiction_notes'])} FROM sources WHERE id=(SELECT id FROM sources WHERE base_url={quote(r['base_url'])} ORDER BY created_at NULLS LAST,id LIMIT 1) AND NOT EXISTS (SELECT 1 FROM source_regions x WHERE x.source_id=sources.id AND x.scope_type='province' AND x.province_code={quote(province_code)});")
        elif r["source_level"] == "regency_city":
            province_code = str(r.get("province_code", "32"))
            region_code = str(r.get("region_code", "3279"))
            sql.append(f"INSERT INTO source_regions(source_id,scope_type,province_code,regency_code,notes) SELECT id,'regency_city',{quote(province_code)},{quote(region_code)},{quote(r['jurisdiction_notes'])} FROM sources WHERE id=(SELECT id FROM sources WHERE base_url={quote(r['base_url'])} ORDER BY created_at NULLS LAST,id LIMIT 1) AND NOT EXISTS (SELECT 1 FROM source_regions x WHERE x.source_id=sources.id AND x.scope_type='regency_city' AND x.regency_code={quote(region_code)});")
        elif r["source_level"] == "national":
            sql.append(f"INSERT INTO source_regions(source_id,scope_type,notes) SELECT id,'national',{quote(r['jurisdiction_notes'])} FROM sources WHERE id=(SELECT id FROM sources WHERE base_url={quote(r['base_url'])} ORDER BY created_at NULLS LAST,id LIMIT 1) AND NOT EXISTS (SELECT 1 FROM source_regions x WHERE x.source_id=sources.id AND x.scope_type='national');")

    sql.extend([
        "WITH ranked AS (SELECT id, row_number() OVER (PARTITION BY base_url ORDER BY created_at NULLS LAST,id) AS rn FROM sources WHERE is_active=TRUE) UPDATE sources s SET is_active=FALSE FROM ranked r WHERE s.id=r.id AND r.rn>1;",
        "DELETE FROM source_categories sc USING sources s WHERE sc.source_id=s.id AND s.is_active=FALSE;",
        "DELETE FROM source_endpoints e USING sources s WHERE e.source_id=s.id AND s.is_active=FALSE;",
        "DELETE FROM source_regions r USING sources s WHERE r.source_id=s.id AND s.is_active=FALSE;",
        "CREATE UNIQUE INDEX IF NOT EXISTS uq_sources_active_base_url ON sources(base_url) WHERE is_active=TRUE;",
    ])
    sql.append("COMMIT;")
    MIGRATION_PATH.write_text("\n".join(sql) + "\n")

    lines = [
        "# Katalog registri sumber resmi TEMUKAN AI",
        "",
        f"Katalog gabungan memuat **{len(records)} sumber/entry unik** untuk delapan kategori. Ini adalah *source registry* untuk pengelolaan rujukan, bukan daftar peluang aktif.",
        "",
        "## Status, kehati-hatian, dan izin akses",
        "",
        "- Semua entry berstatus `pending`, `access_permission_status=pending`, `access_method=manual`, dan `requires_human_review=true`. Tidak ada endpoint yang diaktifkan untuk ingestion.",
        "- `update_frequency` adalah usulan interval peninjauan editorial dari registry asal, bukan SLA pembaruan sumber atau jadwal crawler. `suggested_access_method` hanya petunjuk asal katalog, bukan izin akses; metode aktual tetap `manual`.",
        "- Katalog menggabungkan 55 kandidat kurasi lokal, registry sumber pemerintah v2 (75), master kementerian v1 (49), registry pendidikan/karier v1 (42), dan rujukan tambahan dari dokumen `docs/sumber.md`, dengan deduplikasi URL normalisasi. Angka 75 mengikuti array aktual dan `source_count` di JSON; narasi `docs/sumber.md` menyebut 74, sehingga ada selisih dokumentasi satu entri.",
        "- Snapshot upstream disimpan pada `apps/api/app/data/upstream/` beserta hash lokal; URL di snapshot merupakan data katalog yang belum diverifikasi ulang dan diperlakukan sebagai kandidat.",
        "- Sumber dapat ditampilkan sebagai **kandidat direktori**; tidak menjadi dasar rekomendasi publik sampai halaman dan klaimnya diperiksa manusia serta mendapat bukti terbaru yang diterima.",
        "- `trust_level` A/B hanya mengelompokkan asal institusi/otoritas. Itu **bukan** izin scraping, akses data pribadi, atau bukti program sedang dibuka.",
        "- Akses otomatis belum diaktifkan. Jangan mengambil data di balik login, CAPTCHA, data penerima bantuan, data peserta, atau informasi pribadi. Gunakan API/open dataset hanya setelah ketentuan dan izin endpoint diperiksa.",
        "- Program dinamis wajib menyertakan periode, wilayah, syarat, tautan aplikasi resmi, tanggal observasi, dan reviewer. Kelayakan tidak ditentukan AI.",
        "- `kur.ekon.go.id` dimasukkan hanya sebagai kandidat pending karena saat pemeriksaan 17 Desember 2026 pernah menampilkan halaman akun ditangguhkan. Ini bukan bukti layanan tutup maupun aktif; lakukan verifikasi manual sebelum dijadikan rujukan.",
        "",
        "## Katalog per kategori",
        "",
    ]
    categories = [
        ("usaha", "Usaha"), ("pendidikan", "Pendidikan"), ("pekerjaan", "Pekerjaan"),
        ("hukum", "Hukum"), ("bisnis", "Bisnis"), ("pertanian", "Pertanian"),
        ("rumah", "Rumah"), ("pengelolaan-keuangan", "Pengelolaan Keuangan"),
    ]
    for slug, label in categories:
        lines.extend([f"### {label}", "", "| Sumber | Peran / cakupan | Fungsi utama | Akses & peninjauan | URL |", "|---|---|---|---|---|"])
        for r in records:
            if slug in r["categories"]:
                access_review = f"manual (usulan {r['suggested_access_method']}) · izin {r['access_permission_status']} · tinjau {r['update_frequency']} · human review"
                role_scope = f"{r['authority_type']} · {r['source_level']}"
                lines.append(f"| {r['name']} | {role_scope} | {r['jurisdiction_notes']} | {access_review} · {r['verification_status']} | [{r['official_domain']}]({r['base_url']}) |")
        lines.append("")
    lines.extend([
        "## Schema dan proses",
        "",
        "Migration `004_expanded_official_source_registry.sql` menambah metadata verifikasi/freshness, kode dan provenance registry, usulan metode akses, `source_endpoints`, `source_regions`, `source_sync_logs`, dan `source_change_logs`.",
        "",
        "1. Editor memastikan instansi, pemilik domain, status layanan, dan tautan layanan dari halaman resmi.",
        "2. Catat scope wilayah, bentuk informasi, sumber hukum/data, tanggal terakhir cek, serta kontak resmi.",
        "3. Periksa lisensi/ketentuan penggunaan untuk setiap endpoint dan metode. Tetap `manual` sampai jalur akses disetujui.",
        "4. Catat hasil pemeriksaan dan bukti; hanya reviewer yang berwenang mengubah status menjadi `verified`.",
        "5. Interval review adalah anjuran operasional; tidak ada sinkronisasi terjadwal. Deteksi/perubahan tidak otomatis memperbarui rekomendasi. Reviewer menerima atau menolak bukti baru.",
        "6. Catatan KUR: `kur.ekon.go.id` tetap dicatat sebagai kandidat pending meski pernah menampilkan Account Suspended pada pemeriksaan 17 Desember 2026; jangan menganggap aktif sebelum pengecekan manual baru.",
        "",
        "## Cakupan daerah",
        "",
        "Katalog seed menyertakan kandidat Jawa Barat dan Kota Banjar. Perluasan nasional sebaiknya dilakukan dari kode wilayah Kemendagri/BPS dan direktori OPD resmi, bukan menebak pola subdomain atau melakukan crawling massal.",
        "",
    ])
    DOC_PATH.write_text("\n".join(lines))
    print(f"Wrote {len(records)} candidate sources to {DATA_PATH.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
