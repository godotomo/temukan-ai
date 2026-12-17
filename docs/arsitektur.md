# **Desain Arsitektur Sistem TEMUKAN AI**

**National Opportunity Access Network — Mobile Web First, Android Kotlin Ready**



Arsitektur yang direkomendasikan

Mobile Web → Android Kotlin



Saya merekomendasikan TEMUKAN AI dibangun dengan prinsip **API-first, mobile-first, modular, dan channel-independent**.

Artinya, dari awal sistem tidak dibangun khusus untuk website. Website mobile dan aplikasi Android nantinya akan menjadi dua antarmuka yang menggunakan backend, database, sistem AI, autentikasi, serta sumber data yang sama.

Dengan pendekatan ini, ketika beralih ke Android Kotlin, Anda tidak perlu membangun ulang mesin utama TEMUKAN AI. Anda cukup membangun aplikasi Android yang mengonsumsi API yang sudah digunakan mobile web.

## **1. Keputusan arsitektur utama**

| Komponen           | Teknologi rekomendasi                         |
| ------------------ | --------------------------------------------- |
| Mobile web         | Next.js + TypeScript                          |
| UI                 | Tailwind CSS + komponen mobile-first          |
| Backend API        | Python FastAPI                                |
| Database utama     | PostgreSQL                                    |
| Pencarian semantik | pgvector + PostgreSQL Full-Text Search        |
| Authentication     | OIDC-compatible authentication                |
| AI orchestration   | Python service + Qwen model                   |
| Background jobs    | Redis + Celery atau Dramatiq                  |
| File storage       | S3-compatible object storage                  |
| Android mendatang  | Kotlin + Jetpack Compose                      |
| API contract       | OpenAPI 3.x                                   |
| Deployment         | Docker                                        |
| Monitoring         | OpenTelemetry + Sentry atau alternatif setara |
| CI/CD              | GitHub Actions atau GitLab CI                 |

**Keputusan penting:** gunakan modular monolith untuk tahap awal, bukan microservices. Setiap domain memiliki modul dan batas tanggung jawab yang jelas, tetapi masih berada dalam satu aplikasi backend. Modul yang sudah membutuhkan skala atau isolasi khusus dapat dipisahkan kemudian.

## **2. Gambaran arsitektur keseluruhan**

## **TEMUKAN AI — System Architecture**

**PENGGUNA**

Masyarakat • Admin • Verifikator • Operator daerah

**Mobile Web**

Next.js PWA

**Android App**

Fase berikutnya

Kotlin + Compose

**API GATEWAY / BACKEND ENTRY**

HTTPS • Authentication • Rate Limit • Validation • API Versioning

**FASTAPI — MODULAR BACKEND**

Identity & Access

User Profile

Problem Management

Category Management

Opportunity Catalog

Matching Engine

Verification Workflow

Action Plans

Notifications

Feedback & Analytics

**AI ENGINE**

Qwen • Agents • RAG • Embeddings • Guardrails

**DATA ENGINE**

PostgreSQL • pgvector • Redis • Object Storage

**OFFICIAL DATA CONNECTORS**

Kementerian • Lembaga • Pemerintah Daerah • Dataset Resmi

Seluruh kanal pengguna mengakses data dan layanan melalui API yang sama.

## **3. Arsitektur aplikasi mobile web**

Mobile web menjadi produk pertama yang dapat digunakan masyarakat melalui browser HP tanpa instalasi.

[Ini Lokasi Baru Fitur Favorit Kamu di JAKI || Jakarta Smart City](https://images.openai.com/static-rsc-4/395dlh3jmrjGcWMnGrnU5DtW8fTPlSuTIEHletbANs36bdoDVuBSkbZjEzqa8TMLpzCGNnOlsFRacId_NGtKVlxJusCayDlngFw6ZYPaNPtyXyiu3E5oYNew3ndPj5wwAIgZFhz0mdj7bGh7ZK3CNZ7ehPjM8v-3Ab3H1iUuAmQ?purpose=inline)

[smartcity.jakarta.go.id](https://smartcity.jakarta.go.id/id/blog/ini-lokasi-baru-fitur-favorit-kamu-di-jaki/?utm_source=chatgpt.com)

### **Modul antarmuka pengguna**

| Modul             | Fungsi                                      |
| ----------------- | ------------------------------------------- |
| Beranda           | Pencarian peluang dan layanan               |
| Ceritakan Masalah | Input masalah dalam bahasa sehari-hari      |
| Profil Kondisi    | Wilayah, pendidikan, kemampuan, sumber daya |
| Kategori          | Delapan kategori TEMUKAN AI                 |
| Hasil Rekomendasi | Peluang yang sesuai dengan kebutuhan        |
| Detail Peluang    | Syarat, manfaat, sumber, dan batas waktu    |
| Rencana Aksi      | Langkah-langkah yang dapat dilakukan        |
| Peluang Tersimpan | Bookmark dan daftar pantauan                |
| Notifikasi        | Perubahan status dan pengingat              |
| Profil Saya       | Pengaturan, persetujuan, dan privasi        |
| Bantuan           | Panduan dan pengaduan                       |

### **Standar pengalaman pengguna**

- Tampilan dirancang mulai dari layar 360 px.
- Bahasa sederhana, tidak menggunakan istilah birokrasi tanpa penjelasan.
- Tombol utama besar dan mudah digunakan.
- Formulir dapat disimpan sebagai draft.
- Pengguna dapat mencari tanpa membuat akun.
- Data tidak hilang ketika koneksi internet terputus selama proses pengisian yang didukung.
- Mendukung aksesibilitas, ukuran huruf yang dapat diperbesar, dan navigasi keyboard.
- Menampilkan sumber resmi dan tanggal verifikasi dengan jelas.

### **Teknologi frontend**

```
apps/
└── mobile-web/
    ├── app/
    │   ├── (public)/
    │   │   ├── page.tsx
    │   │   ├── cari/
    │   │   ├── kategori/
    │   │   └── peluang/
    │   ├── (account)/
    │   │   ├── profil/
    │   │   ├── tersimpan/
    │   │   └── rencana/
    │   └── admin/
    ├── components/
    ├── features/
    │   ├── discovery/
    │   ├── matching/
    │   ├── opportunities/
    │   ├── profile/
    │   └── action-plans/
    ├── lib/
    ├── services/
    ├── hooks/
    └── public/
```

Frontend tidak boleh mengakses database secara langsung. Semua operasi data dilakukan melalui backend API.

## **4. Backend architecture — pusat seluruh layanan**

Backend menjadi pusat kendali TEMUKAN AI. Semua aplikasi, termasuk mobile web, Android, dan kemungkinan WhatsApp di masa depan, berkomunikasi melalui API yang sama.

### **4.1 Pembagian modul backend**

| Modul                 | Tanggung jawab                                  |
| --------------------- | ----------------------------------------------- |
| `identity`            | Registrasi, login, sesi, dan identitas pengguna |
| `access_control`      | Role, permission, dan otorisasi                 |
| `user_profile`        | Profil, pendidikan, kemampuan, dan sumber daya  |
| `problem_management`  | Menyimpan masalah dan kebutuhan pengguna        |
| `taxonomy`            | Delapan kategori dan subkategori                |
| `opportunity_catalog` | Menyimpan peluang, program, dan layanan         |
| `source_registry`     | Daftar sumber resmi pemerintah                  |
| `data_ingestion`      | Mengambil dan memperbarui informasi sumber      |
| `verification`        | Pemeriksaan bukti dan persetujuan publikasi     |
| `matching`            | Menghitung kecocokan peluang                    |
| `recommendation`      | Mengurutkan dan menjelaskan rekomendasi         |
| `action_planning`     | Membuat rencana tindakan                        |
| `notification`        | Pengingat dan perubahan informasi               |
| `feedback`            | Penilaian dan laporan masyarakat                |
| `analytics`           | Statistik penggunaan dan dampak                 |
| `audit`               | Jejak aktivitas dan perubahan data              |
| `ai_orchestration`    | Mengatur alur kerja model AI                    |

Setiap modul memiliki tanggung jawab, skema validasi, dan lapisan akses datanya sendiri. Hindari satu file backend besar yang menangani semua fungsi.

### **4.2 Struktur proyek backend**

```
temukan-ai/
├── apps/
│   ├── mobile-web/
│   └── api/
│       ├── app/
│       │   ├── main.py
│       │   ├── core/
│       │   │   ├── config.py
│       │   │   ├── security.py
│       │   │   ├── database.py
│       │   │   └── logging.py
│       │   ├── api/
│       │   │   └── v1/
│       │   ├── modules/
│       │   │   ├── identity/
│       │   │   ├── profiles/
│       │   │   ├── problems/
│       │   │   ├── taxonomy/
│       │   │   ├── opportunities/
│       │   │   ├── sources/
│       │   │   ├── ingestion/
│       │   │   ├── verification/
│       │   │   ├── matching/
│       │   │   ├── recommendations/
│       │   │   ├── action_plans/
│       │   │   ├── notifications/
│       │   │   ├── feedback/
│       │   │   ├── analytics/
│       │   │   └── audit/
│       │   ├── ai/
│       │   │   ├── orchestrator/
│       │   │   ├── agents/
│       │   │   ├── prompts/
│       │   │   ├── retrieval/
│       │   │   ├── embeddings/
│       │   │   └── guardrails/
│       │   └── workers/
│       ├── migrations/
│       ├── tests/
│       ├── Dockerfile
│       └── requirements.txt
├── packages/
│   ├── api-contracts/
│   └── shared-types/
├── infrastructure/
│   ├── docker/
│   ├── deployment/
│   └── monitoring/
├── docs/
│   ├── architecture/
│   ├── api/
│   └── security/
└── README.md
```

### **4.3 Standar API**

Gunakan REST API dengan prefix versi agar kontrak tidak berubah secara mendadak.

Contoh endpoint:

| Method | Endpoint                     | Fungsi                |
| ------ | ---------------------------- | --------------------- |
| POST   | `/api/v1/auth/register`      | Registrasi            |
| POST   | `/api/v1/auth/login`         | Login                 |
| GET    | `/api/v1/categories`         | Daftar kategori       |
| POST   | `/api/v1/problems`           | Membuat masalah       |
| POST   | `/api/v1/discovery/analyze`  | Analisis masalah      |
| GET    | `/api/v1/opportunities`      | Pencarian peluang     |
| GET    | `/api/v1/opportunities/{id}` | Detail peluang        |
| POST   | `/api/v1/matching/run`       | Mencari kecocokan     |
| GET    | `/api/v1/recommendations`    | Mengambil rekomendasi |
| POST   | `/api/v1/action-plans`       | Membuat rencana aksi  |
| GET    | `/api/v1/action-plans/{id}`  | Melihat rencana       |
| PATCH  | `/api/v1/action-tasks/{id}`  | Memperbarui progres   |
| POST   | `/api/v1/feedback`           | Mengirim umpan balik  |
| GET    | `/api/v1/sources`            | Melihat sumber data   |

Endpoint admin harus berada dalam kontrol akses terpisah, misalnya `/api/v1/admin/verification` dan `/api/v1/admin/opportunities`.

Contoh respons rekomendasi:

```
{
  "request_id": "req_123",
  "status": "completed",
  "recommendations": [
    {
      "opportunity_id": "opp_123",
      "title": "Pelatihan keterampilan usaha",
      "category": ["usaha", "pekerjaan"],
      "match_score": 86,
      "eligibility_status": "needs_confirmation",
      "reason": [
        "Sesuai dengan lokasi pengguna",
        "Tidak membutuhkan modal awal yang besar"
      ],
      "source": {
        "name": "Instansi penyelenggara",
        "url": "https://example.go.id",
        "last_verified_at": "2026-12-17"
      }
    }
  ]
}
```

`example.go.id` di atas hanya placeholder format, bukan tautan program sungguhan. Skor kecocokan juga tidak berarti pengguna otomatis memenuhi syarat. Status kelayakan harus tetap dipisahkan dari skor rekomendasi.

## **5. AI architecture — mesin kecerdasan TEMUKAN AI**

AI adalah mesin untuk memahami masalah, menemukan informasi, dan menyusun penjelasan. AI bukan sumber kebenaran dan bukan pihak yang menetapkan kelayakan bantuan pemerintah.

### **5.1 Lima agen utama**

1. **Problem Understanding Agent**

   Mengubah cerita pengguna menjadi data terstruktur: masalah, kebutuhan, lokasi, kemampuan, aset, keterbatasan, dan tujuan.
2. **Opportunity Discovery Agent**

   Menelusuri katalog peluang yang sudah dimiliki sistem, mencari program dan layanan yang relevan.
3. **Verification Agent**

   Memeriksa sumber, penyelenggara, periode, persyaratan, dan bukti. Hasil pemeriksaan tidak otomatis dipublikasikan tanpa persetujuan yang diperlukan.
4. **Matching & Recommendation Agent**

   Memilih peluang yang paling relevan berdasarkan data pengguna dan aturan kelayakan.
5. **Action Plan Agent**

   Mengubah rekomendasi menjadi langkah-langkah praktis yang bisa dikerjakan pengguna.

### **5.2 Alur AI dari awal sampai akhir**

\#chatgpt-mermaid-\_r_1h8\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_1h8\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_1h8\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_1h8\_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-\_r_1h8\_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1h8\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_1h8\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_1h8\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_1h8\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_1h8\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_1h8\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_1h8\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1h8\_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1h8\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_1h8\_ p{margin:0;}#chatgpt-mermaid-\_r_1h8\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1h8\_ .cluster-label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1h8\_ .cluster-label span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1h8\_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-\_r_1h8\_ .label text,#chatgpt-mermaid-\_r_1h8\_ span{fill:rgb(13, 13, 13);color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1h8\_ .node rect,#chatgpt-mermaid-\_r_1h8\_ .node circle,#chatgpt-mermaid-\_r_1h8\_ .node ellipse,#chatgpt-mermaid-\_r_1h8\_ .node polygon,#chatgpt-mermaid-\_r_1h8\_ .node path{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-\_r_1h8\_ .rough-node .label text,#chatgpt-mermaid-\_r_1h8\_ .node .label text,#chatgpt-mermaid-\_r_1h8\_ .image-shape .label,#chatgpt-mermaid-\_r_1h8\_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-\_r_1h8\_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-\_r_1h8\_ .rough-node .label,#chatgpt-mermaid-\_r_1h8\_ .node .label,#chatgpt-mermaid-\_r_1h8\_ .image-shape .label,#chatgpt-mermaid-\_r_1h8\_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-\_r_1h8\_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-\_r_1h8\_ .root .anchor path{fill:rgb(143, 143, 143)!important;stroke-width:0;stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1h8\_ .arrowheadPath{fill:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1h8\_ .edgePath .path{stroke:rgb(143, 143, 143);stroke-width:1px;}#chatgpt-mermaid-\_r_1h8\_ .flowchart-link{stroke:rgb(143, 143, 143);fill:none;}#chatgpt-mermaid-\_r_1h8\_ .edgeLabel{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_1h8\_ .edgeLabel p{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1h8\_ .edgeLabel rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1h8\_ .labelBkg{background-color:rgba(252, 252, 252, 0.5);}#chatgpt-mermaid-\_r_1h8\_ .cluster rect{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_1h8\_ .cluster text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1h8\_ .cluster span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1h8\_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(243, 243, 243);border:1px solid rgba(0, 0, 0, 0.1);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-\_r_1h8\_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1h8\_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-\_r_1h8\_ .icon-shape,#chatgpt-mermaid-\_r_1h8\_ .image-shape{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_1h8\_ .icon-shape p,#chatgpt-mermaid-\_r_1h8\_ .image-shape p{background-color:rgb(252, 252, 252);padding:2px;}#chatgpt-mermaid-\_r_1h8\_ .icon-shape .label rect,#chatgpt-mermaid-\_r_1h8\_ .image-shape .label rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1h8\_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-\_r_1h8\_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-\_r_1h8\_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_1h8\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_1h8\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_1h8\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_1h8\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1h8\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_1h8\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1h8\_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_1h8\_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_1h8\_ .node tspan[font-weight="normal"],#chatgpt-mermaid-\_r_1h8\_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-\_r_1h8\_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-width:1px;}#chatgpt-mermaid-\_r_1h8\_ .node rect,#chatgpt-mermaid-\_r_1h8\_ .node circle,#chatgpt-mermaid-\_r_1h8\_ .node ellipse,#chatgpt-mermaid-\_r_1h8\_ .node polygon,#chatgpt-mermaid-\_r_1h8\_ .node path{fill:rgb(229, 243, 255);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_1h8\_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-\_r_1h8\_ .mermaid-decision .label-container{fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-dasharray:2,2;}#chatgpt-mermaid-\_r_1h8\_ .edgePaths .flowchart-link{stroke:rgb(143, 143, 143);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-\_r_1h8\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1h8\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}Pengguna menceritakanmasalahProblem UnderstandingData penting sudah cukup?Tanyakan klarifikasiSimpan profil kebutuhanOpportunity DiscoveryCari katalog peluangRetrieval: SQL + Full Text +VectorEligibility Rules EngineMatching & RankingRecommendationExplanationAction Plan AgentTampilkan hasil dan sumberPengguna melakukantindakanProgress dan feedbackBelumSudah

### **5.3 Contoh analisis masalah**

Pengguna menulis:

> Saya tinggal di desa, belum punya modal, memiliki pekarangan kecil, dan ingin mempunyai penghasilan sendiri.

AI mengekstrak informasi menjadi struktur seperti berikut:

```
{
  "problem_type": [
    "income_generation",
    "micro_business"
  ],
  "categories": [
    "usaha",
    "pertanian",
    "pengelolaan_keuangan"
  ],
  "resources": {
    "land_area_m2": null,
    "water_available": null,
    "sunlight_hours": null,
    "capital": 0,
    "labor": "self_managed"
  },
  "constraints": [
    "no_initial_capital"
  ],
  "goals": [
    "generate_income"
  ],
  "missing_information": [
    "land_area_m2",
    "water_available",
    "sunlight_hours",
    "location"
  ]
}
```

Angka dan kondisi yang belum disampaikan harus bernilai `null`, bukan ditebak. AI boleh bertanya untuk melengkapi data, tetapi jangan memaksa pengguna mengisi semua informasi untuk sekadar mencari peluang umum.

### **5.4 Model AI dan Qwen**

Qwen dapat menjadi salah satu model utama untuk analisis bahasa Indonesia, ekstraksi data, klasifikasi, dan pembuatan rencana. Pilihan model perlu diuji dengan data evaluasi Indonesia sebelum ditetapkan.

Rancangan model:

| Kebutuhan             | Komponen                                     |
| --------------------- | -------------------------------------------- |
| Pemahaman bahasa      | Qwen instruction model                       |
| Ekstraksi terstruktur | Qwen + JSON schema validation                |
| Embedding             | Model embedding multilingual yang dievaluasi |
| Reranking             | Reranker multilingual                        |
| Pencarian dokumen     | PostgreSQL FTS + pgvector                    |
| Pengendalian jawaban  | Rule engine + citation validation            |
| Pemeriksaan kualitas  | Dataset uji dan human review                 |

**Catatan implementasi:** QwenWork atau platform orkestrasi tertentu dapat dipakai jika memang tersedia dan sesuai kebutuhan. Namun, arsitektur tidak boleh bergantung pada fitur yang belum diuji. Buat adapter model agar penyedia model dapat diganti tanpa mengubah modul bisnis.

### **5.5 RAG dan sumber informasi**

Gunakan Retrieval-Augmented Generation (RAG) untuk memastikan AI menjawab berdasarkan informasi yang sudah tersimpan dan terverifikasi.

Alurnya:

1. Ambil dokumen dari sumber resmi sesuai izin.
2. Simpan dokumen asli atau snapshot bukti.
3. Ekstrak teks dan metadata.
4. Pecah menjadi potongan dokumen dengan identitas sumber.
5. Buat embedding.
6. Simpan embedding dan metadata.
7. Cari dokumen relevan berdasarkan pertanyaan pengguna.
8. Berikan dokumen tersebut kepada model.
9. Validasi kutipan dan tautan.
10. Tampilkan sumber kepada pengguna.

Setiap klaim tentang syarat, tenggat, jumlah bantuan, dan penyelenggara harus dapat dilacak ke bukti sumbernya.

## **6. Data architecture — rancangan database**

Saya menyarankan PostgreSQL sebagai database utama. Gunakan satu database dengan pemisahan schema atau batas modul yang jelas pada tahap awal.

### **6.1 Kelompok tabel utama**

| Domain      | Tabel                                                                             |
| ----------- | --------------------------------------------------------------------------------- |
| Identitas   | `users`, `user_sessions`, `roles`, `permissions`, `user_roles`                    |
| Profil      | `user_profiles`, `user_skills`, `user_resources`, `user_locations`                |
| Masalah     | `user_problems`, `problem_answers`, `problem_categories`                          |
| Kategori    | `categories`, `category_relations`                                                |
| Peluang     | `organizations`, `opportunities`, `opportunity_categories`, `opportunity_regions` |
| Sumber      | `sources`, `source_evidence`, `source_documents`, `source_versions`               |
| Persyaratan | `eligibility_rules`, `application_steps`, `opportunity_benefits`                  |
| Verifikasi  | `verification_logs`, `admin_reviews`, `publication_approvals`                     |
| Pencocokan  | `match_results`, `match_factors`, `recommendation_feedback`                       |
| Rencana     | `action_plans`, `action_tasks`, `task_progress`                                   |
| Interaksi   | `saved_opportunities`, `notifications`, `feedback`                                |
| AI          | `ai_runs`, `ai_messages`, `ai_evaluations`                                        |
| Tata kelola | `user_consents`, `audit_logs`, `data_retention_logs`                              |

### **6.2 Relasi database**

\#chatgpt-mermaid-\_r_1hk\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_1hk\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_1hk\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_1hk\_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-\_r_1hk\_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hk\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_1hk\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_1hk\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_1hk\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_1hk\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_1hk\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_1hk\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1hk\_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1hk\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_1hk\_ p{margin:0;}#chatgpt-mermaid-\_r_1hk\_ .entityBox{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);}#chatgpt-mermaid-\_r_1hk\_ .relationshipLabelBox{fill:rgb(243, 243, 243);opacity:0.7;background-color:rgb(243, 243, 243);}#chatgpt-mermaid-\_r_1hk\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_1hk\_ .labelBkg{background-color:rgba(243, 243, 243, 0.5);}#chatgpt-mermaid-\_r_1hk\_ .edgeLabel{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1hk\_ .edgeLabel .label rect{fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1hk\_ .edgeLabel .label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hk\_ .edgeLabel .label{fill:rgb(83, 154, 248);font-size:14px;}#chatgpt-mermaid-\_r_1hk\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hk\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_1hk\_ .node rect,#chatgpt-mermaid-\_r_1hk\_ .node circle,#chatgpt-mermaid-\_r_1hk\_ .node ellipse,#chatgpt-mermaid-\_r_1hk\_ .node polygon{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-\_r_1hk\_ .relationshipLine{stroke:rgb(143, 143, 143);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_1hk\_ .marker{fill:none!important;stroke:rgb(143, 143, 143)!important;stroke-width:1;}#chatgpt-mermaid-\_r_1hk\_ [data-look=neo].labelBkg{background-color:rgba(243, 243, 243, 0.5);}#chatgpt-mermaid-\_r_1hk\_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_1hk\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_1hk\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_1hk\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_1hk\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hk\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_1hk\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hk\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}USERSUSER_PROFILESUSER_PROBLEMSSAVED_OPPORTUNITIESACTION_PLANSPROBLEM_CATEGORIESCATEGORIESOPPORTUNITY_CATEGORIESORGANIZATIONSOPPORTUNITIESELIGIBILITY_RULESSOURCE_EVIDENCESOURCESMATCH_RESULTSACTION_TASKSUSER_CONSENTSAUDIT_LOGShassubmitssavesownsclassifiedincludesincludespublishesclassifiedrequiressupported_byprovidesmatchedgeneratescontainsgrantsgenerates

### **6.3 Prinsip desain data**

- Gunakan UUID untuk identitas internal.
- Simpan waktu dalam UTC, tampilkan dalam zona waktu pengguna.
- Simpan riwayat perubahan peluang, bukan hanya versi terbaru.
- Pisahkan identitas pengguna dari data analisis jika memungkinkan.
- Gunakan foreign key dan constraint untuk menjaga integritas.
- Gunakan indeks geografis jika pencarian radius dibutuhkan.
- Simpan sumber asli dan bukti perubahan.
- Terapkan retention policy dan mekanisme penghapusan data pengguna.
- Jangan menyimpan NIK atau dokumen sensitif untuk kebutuhan pencarian umum.

### **6.4 Sistem kategori fleksibel**

Delapan kategori utama harus dapat saling terhubung. Misalnya, masalah seseorang tentang membuka usaha pertanian bisa masuk kategori usaha, pertanian, bisnis, dan pengelolaan keuangan.

Jangan menggunakan satu kolom kategori tunggal pada tabel peluang. Gunakan tabel relasi many-to-many.

## **7. Opportunity Data Engine — mesin pengumpulan peluang resmi**

Ini salah satu komponen paling penting karena kualitas TEMUKAN AI sangat bergantung pada kualitas informasi yang dimiliki.

### **7.1 Arsitektur pengumpulan data**

\#chatgpt-mermaid-\_r_1hr\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_1hr\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_1hr\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_1hr\_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-\_r_1hr\_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hr\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_1hr\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_1hr\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_1hr\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_1hr\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_1hr\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_1hr\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1hr\_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1hr\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_1hr\_ p{margin:0;}#chatgpt-mermaid-\_r_1hr\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hr\_ .cluster-label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hr\_ .cluster-label span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hr\_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-\_r_1hr\_ .label text,#chatgpt-mermaid-\_r_1hr\_ span{fill:rgb(13, 13, 13);color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hr\_ .node rect,#chatgpt-mermaid-\_r_1hr\_ .node circle,#chatgpt-mermaid-\_r_1hr\_ .node ellipse,#chatgpt-mermaid-\_r_1hr\_ .node polygon,#chatgpt-mermaid-\_r_1hr\_ .node path{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-\_r_1hr\_ .rough-node .label text,#chatgpt-mermaid-\_r_1hr\_ .node .label text,#chatgpt-mermaid-\_r_1hr\_ .image-shape .label,#chatgpt-mermaid-\_r_1hr\_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-\_r_1hr\_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-\_r_1hr\_ .rough-node .label,#chatgpt-mermaid-\_r_1hr\_ .node .label,#chatgpt-mermaid-\_r_1hr\_ .image-shape .label,#chatgpt-mermaid-\_r_1hr\_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-\_r_1hr\_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-\_r_1hr\_ .root .anchor path{fill:rgb(143, 143, 143)!important;stroke-width:0;stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1hr\_ .arrowheadPath{fill:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1hr\_ .edgePath .path{stroke:rgb(143, 143, 143);stroke-width:1px;}#chatgpt-mermaid-\_r_1hr\_ .flowchart-link{stroke:rgb(143, 143, 143);fill:none;}#chatgpt-mermaid-\_r_1hr\_ .edgeLabel{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_1hr\_ .edgeLabel p{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1hr\_ .edgeLabel rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1hr\_ .labelBkg{background-color:rgba(252, 252, 252, 0.5);}#chatgpt-mermaid-\_r_1hr\_ .cluster rect{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_1hr\_ .cluster text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hr\_ .cluster span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hr\_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(243, 243, 243);border:1px solid rgba(0, 0, 0, 0.1);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-\_r_1hr\_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1hr\_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-\_r_1hr\_ .icon-shape,#chatgpt-mermaid-\_r_1hr\_ .image-shape{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_1hr\_ .icon-shape p,#chatgpt-mermaid-\_r_1hr\_ .image-shape p{background-color:rgb(252, 252, 252);padding:2px;}#chatgpt-mermaid-\_r_1hr\_ .icon-shape .label rect,#chatgpt-mermaid-\_r_1hr\_ .image-shape .label rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1hr\_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-\_r_1hr\_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-\_r_1hr\_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_1hr\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_1hr\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_1hr\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_1hr\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hr\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_1hr\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1hr\_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_1hr\_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_1hr\_ .node tspan[font-weight="normal"],#chatgpt-mermaid-\_r_1hr\_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-\_r_1hr\_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-width:1px;}#chatgpt-mermaid-\_r_1hr\_ .node rect,#chatgpt-mermaid-\_r_1hr\_ .node circle,#chatgpt-mermaid-\_r_1hr\_ .node ellipse,#chatgpt-mermaid-\_r_1hr\_ .node polygon,#chatgpt-mermaid-\_r_1hr\_ .node path{fill:rgb(229, 243, 255);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_1hr\_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-\_r_1hr\_ .mermaid-decision .label-container{fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-dasharray:2,2;}#chatgpt-mermaid-\_r_1hr\_ .edgePaths .flowchart-link{stroke:rgb(143, 143, 143);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-\_r_1hr\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1hr\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}Daftar sumber resmiSource SchedulerOfficial API / Open Dataset /RSS / Approved WebData IngestionRaw Evidence StorageDocument ExtractionAI Structured ExtractionSchema ValidationDuplicate DetectionVerification QueueHuman ReviewerPublished OpportunityCatalogRejected / Correction QueueSearch Index + EmbeddingsRecommendation EngineApprovedRejected

### **7.2 Siklus pembaruan informasi**

Setiap sumber memiliki jadwal pemeriksaan sendiri.

| Jenis informasi         | Frekuensi pemeriksaan awal             |
| ----------------------- | -------------------------------------- |
| Lowongan kerja          | Harian                                 |
| Beasiswa                | Harian atau sesuai periode pendaftaran |
| Pelatihan               | Harian atau mingguan                   |
| Bantuan sosial          | Mingguan atau sesuai pengumuman        |
| Peraturan               | Mingguan                               |
| Informasi pertanian     | Mingguan                               |
| Program daerah          | Mingguan                               |
| Informasi umum instansi | Bulanan                                |

Jadwal tersebut merupakan usulan operasional, bukan jaminan bahwa sumber menerbitkan pembaruan dengan frekuensi tersebut.

### **7.3 Status informasi**

| Status           | Arti                              |
| ---------------- | --------------------------------- |
| `discovered`     | Baru ditemukan                    |
| `extracted`      | Data telah diekstrak              |
| `pending_review` | Menunggu pemeriksaan              |
| `verified`       | Bukti dan sumber telah diperiksa  |
| `published`      | Sudah disetujui untuk ditampilkan |
| `needs_update`   | Perlu pemeriksaan ulang           |
| `expired`        | Sudah melewati periode berlaku    |
| `rejected`       | Tidak memenuhi standar            |
| `withdrawn`      | Ditarik dari publikasi            |

Informasi yang sudah kedaluwarsa tidak boleh tetap ditampilkan sebagai peluang aktif. Pengguna tetap boleh melihatnya sebagai arsip dengan label kedaluwarsa.

### **7.4 Panel verifikator**

**Contoh rancangan antrean verifikasi**

Status contoh

Menunggu pemeriksaan

**Program pelatihan keterampilan**

Sumber: domain instansi resmi • Ditemukan: 17 Desember 2026

Identitas penyelenggara

Teridentifikasi

Tautan sumber

Dapat diakses

Persyaratan

Belum lengkap

Tanggal penutupan

Belum diketahui

Tampilan ilustratif. Data program bukan data nyata.

Minta perbaikan

Tolak

Setujui

Persetujuan publikasi harus didasarkan pada bukti yang cukup. Jika syarat penting belum diketahui, jangan memaksakan status `verified` atau `published`.

## **8. Matching Engine — mesin pencocokan peluang**

Mesin pencocokan tidak boleh hanya menggunakan AI generatif. Kombinasikan filter deterministik, pencarian semantik, dan sistem pemeringkatan.

### **8.1 Urutan pencocokan**

1. Filter status publikasi.
2. Filter wilayah.
3. Periksa persyaratan wajib.
4. Periksa batas waktu.
5. Cari kesesuaian kebutuhan dan tujuan.
6. Periksa sumber daya dan kemampuan pengguna.
7. Hitung skor relevansi.
8. Susun alasan rekomendasi.
9. Tampilkan keterbatasan dan informasi yang masih perlu dikonfirmasi.

### **8.2 Contoh pembobotan**

Bobot awal yang bisa diuji:

| Faktor                         | Bobot    |
| ------------------------------ | -------- |
| Kesesuaian kebutuhan           | 25%      |
| Kesesuaian lokasi              | 20%      |
| Kesesuaian sumber daya         | 20%      |
| Kesesuaian kemampuan dan modal | 15%      |
| Kesesuaian persyaratan         | 15%      |
| Kebaruan informasi             | 5%       |
| **Total**                      | **100%** |

Rumus:

\\[ S = 0.25N + 0.20L + 0.20R + 0.15K + 0.15E + 0.05F \\]

Dengan:

- \\(N\\): kebutuhan
- \\(L\\): lokasi
- \\(R\\): sumber daya
- \\(K\\): kemampuan dan modal
- \\(E\\): kesesuaian persyaratan
- \\(F\\): kebaruan informasi

Skor ini adalah skor relevansi, bukan peluang keberhasilan atau kepastian diterima.

**Aturan wajib:** syarat yang terbukti tidak terpenuhi harus menggugurkan rekomendasi untuk program tersebut. Persyaratan yang belum diketahui menghasilkan status `unknown` atau `needs_confirmation`, bukan dianggap terpenuhi.

### **8.3 Penjelasan rekomendasi kepada pengguna**

Contoh:

> Peluang ini direkomendasikan karena tersedia untuk wilayah Anda dan berhubungan dengan kebutuhan pelatihan yang Anda sampaikan. Namun, batas usia dan persyaratan dokumen belum dapat dipastikan. Silakan periksa pengumuman resmi sebelum mendaftar.

Penjelasan harus menyertakan sumber, tanggal pemeriksaan, dan tautan pendaftaran.

## **9. Sistem lokasi dan cakupan wilayah**

TEMUKAN AI harus dirancang untuk Indonesia, termasuk desa dan wilayah dengan koneksi internet terbatas.

Gunakan struktur wilayah hierarkis:

```
Indonesia
└── Provinsi
    └── Kabupaten / Kota
        └── Kecamatan
            └── Desa / Kelurahan
```

Data kode wilayah sebaiknya merujuk pada referensi resmi Kemendagri dan BPS yang sesuai dengan kebutuhan penggunaannya. Simpan kode dan versi referensi wilayah, bukan hanya nama wilayah dalam teks bebas.

Kemampuan pencarian:

- Peluang nasional.
- Peluang khusus provinsi.
- Peluang kabupaten/kota.
- Peluang kecamatan atau desa jika data tersedia.
- Peluang lintas wilayah yang bisa diakses secara daring.
- Peluang berdasarkan radius jika pengguna mengizinkan penggunaan lokasi.

Lokasi presisi harus bersifat opsional. Untuk sebagian besar rekomendasi, kecamatan dan kabupaten/kota sudah cukup. Jangan meminta koordinat rumah jika tidak diperlukan.

## **10. Arsitektur Android Kotlin mendatang**

Fase setelah mobile web stabil

Ketika mobile web sudah berjalan, aplikasi Android menggunakan backend yang sama. Tidak perlu memindahkan logika AI ke dalam Android.

Saya merekomendasikan Kotlin + Jetpack Compose dengan pola Clean Architecture dan MVVM.

### **10.1 Struktur Android**

```
android/
└── app/
    └── src/main/
        ├── java/id/temukanai/
        │   ├── MainActivity.kt
        │   ├── core/
        │   │   ├── network/
        │   │   ├── database/
        │   │   ├── auth/
        │   │   ├── designsystem/
        │   │   └── common/
        │   ├── data/
        │   │   ├── remote/
        │   │   ├── local/
        │   │   ├── repository/
        │   │   └── mapper/
        │   ├── domain/
        │   │   ├── model/
        │   │   ├── repository/
        │   │   └── usecase/
        │   └── feature/
        │       ├── home/
        │       ├── discovery/
        │       ├── categories/
        │       ├── opportunities/
        │       ├── matching/
        │       ├── actionplan/
        │       ├── profile/
        │       └── settings/
        └── res/
```

### **10.2 Teknologi Android**

| Komponen             | Teknologi                 |
| -------------------- | ------------------------- |
| Bahasa               | Kotlin                    |
| UI                   | Jetpack Compose           |
| Arsitektur           | MVVM + Clean Architecture |
| Network              | Retrofit + OkHttp         |
| Serialization        | Kotlinx Serialization     |
| Dependency Injection | Hilt                      |
| Local database       | Room                      |
| Background tasks     | WorkManager               |
| Navigation           | Navigation Compose        |
| Secure token storage | Android Keystore          |
| Image loading        | Coil                      |
| Testing              | JUnit + Compose UI Test   |

### **10.3 Cara mobile web dan Android berbagi backend**

\#chatgpt-mermaid-\_r_1ik\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_1ik\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_1ik\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_1ik\_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-\_r_1ik\_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1ik\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_1ik\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_1ik\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_1ik\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_1ik\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_1ik\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_1ik\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1ik\_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1ik\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_1ik\_ p{margin:0;}#chatgpt-mermaid-\_r_1ik\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1ik\_ .cluster-label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1ik\_ .cluster-label span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1ik\_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-\_r_1ik\_ .label text,#chatgpt-mermaid-\_r_1ik\_ span{fill:rgb(13, 13, 13);color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1ik\_ .node rect,#chatgpt-mermaid-\_r_1ik\_ .node circle,#chatgpt-mermaid-\_r_1ik\_ .node ellipse,#chatgpt-mermaid-\_r_1ik\_ .node polygon,#chatgpt-mermaid-\_r_1ik\_ .node path{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-\_r_1ik\_ .rough-node .label text,#chatgpt-mermaid-\_r_1ik\_ .node .label text,#chatgpt-mermaid-\_r_1ik\_ .image-shape .label,#chatgpt-mermaid-\_r_1ik\_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-\_r_1ik\_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-\_r_1ik\_ .rough-node .label,#chatgpt-mermaid-\_r_1ik\_ .node .label,#chatgpt-mermaid-\_r_1ik\_ .image-shape .label,#chatgpt-mermaid-\_r_1ik\_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-\_r_1ik\_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-\_r_1ik\_ .root .anchor path{fill:rgb(143, 143, 143)!important;stroke-width:0;stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1ik\_ .arrowheadPath{fill:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1ik\_ .edgePath .path{stroke:rgb(143, 143, 143);stroke-width:1px;}#chatgpt-mermaid-\_r_1ik\_ .flowchart-link{stroke:rgb(143, 143, 143);fill:none;}#chatgpt-mermaid-\_r_1ik\_ .edgeLabel{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_1ik\_ .edgeLabel p{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1ik\_ .edgeLabel rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1ik\_ .labelBkg{background-color:rgba(252, 252, 252, 0.5);}#chatgpt-mermaid-\_r_1ik\_ .cluster rect{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_1ik\_ .cluster text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1ik\_ .cluster span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1ik\_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(243, 243, 243);border:1px solid rgba(0, 0, 0, 0.1);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-\_r_1ik\_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_1ik\_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-\_r_1ik\_ .icon-shape,#chatgpt-mermaid-\_r_1ik\_ .image-shape{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_1ik\_ .icon-shape p,#chatgpt-mermaid-\_r_1ik\_ .image-shape p{background-color:rgb(252, 252, 252);padding:2px;}#chatgpt-mermaid-\_r_1ik\_ .icon-shape .label rect,#chatgpt-mermaid-\_r_1ik\_ .image-shape .label rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_1ik\_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-\_r_1ik\_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-\_r_1ik\_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_1ik\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_1ik\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_1ik\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_1ik\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1ik\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_1ik\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_1ik\_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_1ik\_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_1ik\_ .node tspan[font-weight="normal"],#chatgpt-mermaid-\_r_1ik\_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-\_r_1ik\_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-width:1px;}#chatgpt-mermaid-\_r_1ik\_ .node rect,#chatgpt-mermaid-\_r_1ik\_ .node circle,#chatgpt-mermaid-\_r_1ik\_ .node ellipse,#chatgpt-mermaid-\_r_1ik\_ .node polygon,#chatgpt-mermaid-\_r_1ik\_ .node path{fill:rgb(229, 243, 255);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_1ik\_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-\_r_1ik\_ .mermaid-decision .label-container{fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-dasharray:2,2;}#chatgpt-mermaid-\_r_1ik\_ .edgePaths .flowchart-link{stroke:rgb(143, 143, 143);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-\_r_1ik\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_1ik\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}Next.js Mobile WebTEMUKAN APIKotlin AndroidFastAPI ServicesPostgreSQLAI EngineNotification ServiceOfficial Data EngineObject Storage

Keduanya menggunakan kontrak API yang sama. Gunakan OpenAPI sebagai sumber kontrak, lalu hasilkan tipe TypeScript untuk web dan client Kotlin untuk Android.

Dengan demikian, jika endpoint berubah, dokumentasi dan client dapat diperbarui secara terkontrol.

### **10.4 Fitur Android yang bisa ditambahkan**

- Notifikasi push.
- Pengingat tenggat pendaftaran.
- Simpan peluang untuk dibaca offline.
- Draft cerita masalah saat tidak ada internet.
- Sinkronisasi otomatis ketika koneksi kembali.
- Unggah dokumen jika benar-benar dibutuhkan.
- Berbagi peluang melalui aplikasi lain.
- Lokasi perangkat dengan persetujuan pengguna.
- Deep link menuju halaman peluang.

Jangan membangun semua kemampuan offline sejak awal. Prioritaskan cache katalog, draft, dan sinkronisasi sederhana.

## **11. Keamanan, privasi, dan keandalan**

TEMUKAN AI berpotensi mengelola informasi pribadi, kondisi ekonomi, kebutuhan hukum, dan informasi sosial masyarakat. Karena itu, keamanan harus menjadi bagian arsitektur sejak awal.

### **11.1 Kontrol keamanan**

| Area        | Kontrol                                                 |
| ----------- | ------------------------------------------------------- |
| Komunikasi  | HTTPS/TLS                                               |
| Autentikasi | OIDC atau mekanisme sesi yang aman                      |
| Otorisasi   | RBAC dan pemeriksaan kepemilikan data                   |
| Database    | Least privilege dan row-level security jika sesuai      |
| Password    | Hash dengan algoritma password yang kuat                |
| Token       | Masa berlaku terbatas, rotasi, dan pencabutan           |
| File        | Validasi tipe, ukuran, dan akses file                   |
| API         | Rate limit, validasi input, dan proteksi penyalahgunaan |
| AI          | Prompt injection defense dan output validation          |
| Audit       | Catat aktivitas sensitif dan perubahan data             |
| Backup      | Backup terjadwal dan uji pemulihan                      |
| Monitoring  | Log, metrik, tracing, dan peringatan insiden            |

### **11.2 Role dan hak akses**

| Role                | Hak akses                                |
| ------------------- | ---------------------------------------- |
| `guest`             | Mencari informasi publik                 |
| `user`              | Mengelola profil dan rencana pribadi     |
| `content_editor`    | Mengelola draf informasi peluang         |
| `verifier`          | Memeriksa bukti dan informasi            |
| `publisher`         | Menyetujui publikasi                     |
| `regional_operator` | Mengelola data wilayah sesuai kewenangan |
| `admin`             | Mengelola sistem dan pengguna            |
| `security_auditor`  | Memeriksa jejak audit sesuai penugasan   |

Sebaiknya pemisahan antara penyunting, verifikator, dan penerbit diterapkan agar satu orang tidak dapat mengubah sekaligus menyetujui informasi penting tanpa pengawasan.

### **11.3 Privasi pengguna**

- Pencarian dasar dapat dilakukan tanpa akun.
- Jangan meminta NIK untuk pencarian peluang umum.
- Data profil dikumpulkan secara bertahap.
- Minta persetujuan sebelum menyimpan data sensitif.
- Pengguna dapat mengakses, memperbarui, dan meminta penghapusan data sesuai ketentuan.
- Jangan mengirim data pribadi ke penyedia AI eksternal tanpa dasar pemrosesan dan kontrol yang sesuai.
- Hindari penggunaan data pribadi untuk pelatihan model tanpa dasar hukum dan persetujuan yang diperlukan.

Acuan utamanya adalah UU Pelindungan Data Pribadi dan ketentuan penyelenggaraan sistem elektronik yang berlaku.

## **12. Infrastruktur dan deployment**

Untuk awal pengembangan, tidak perlu membeli server dengan spesifikasi besar. Bangun infrastruktur yang mudah dipindahkan dan dikembangkan.

### **12.1 Infrastruktur tahap awal**

**Production environment**

**Domain dan HTTPS**

DNS • TLS • CDN • WAF

**Application Server**

Next.js • FastAPI • Worker

**PostgreSQL**

Data + pgvector

**Redis**

Cache + Queue

**Object Storage**

Dokumen dan bukti

**Monitoring**

Logs + Metrics

### **12.2 Lingkungan pengembangan**

Pisahkan tiga lingkungan:

| Lingkungan  | Tujuan                  |
| ----------- | ----------------------- |
| Development | Pengembangan lokal      |
| Staging     | Pengujian sebelum rilis |
| Production  | Layanan masyarakat      |

Gunakan konfigurasi dan kredensial terpisah. Data produksi tidak boleh disalin begitu saja ke development.

### **12.3 Docker Compose tahap pengembangan**

Contoh layanan dasar:

```
services:
  api:
    build: ./apps/api
    ports:
      - "8000:8000"
    env_file:
      - .env
    depends_on:
      - postgres
      - redis

  web:
    build: ./apps/mobile-web
    ports:
      - "3000:3000"
    depends_on:
      - api

  postgres:
    image: pgvector/pgvector:pg17
    environment:
      POSTGRES_DB: temukan
      POSTGRES_USER: temukan_app
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine

  worker:
    build: ./apps/api
    command: celery -A app.workers.celery_app worker
    depends_on:
      - redis
      - postgres

volumes:
  postgres_data:
```

Ini contoh awal untuk development, bukan konfigurasi produksi. Untuk produksi, gunakan secret manager, health checks, database backup, pembatasan jaringan, TLS, dan kebijakan akses yang benar. Jangan memasukkan password asli ke repository.

## **13. Strategi pengembangan bertahap**

Saya tidak menyarankan langsung mengembangkan seluruh delapan kategori, lima agen AI, semua integrasi pemerintah, dan aplikasi Android secara bersamaan.

Bangun fondasi yang dapat diperluas, lalu validasi manfaatnya kepada pengguna.

## **Roadmap pengembangan**

1. **Fase 1 — Fondasi sistem**

   Prioritas pertama

   Durasi indikatif: minggu 1–3.
   - Repository dan struktur proyek.
   - PostgreSQL dan autentikasi.
   - FastAPI dan OpenAPI.
   - Sistem kategori.
   - Desain mobile web.
   - Database sumber resmi.
2. **Fase 2 — Katalog peluang**

   Durasi indikatif: minggu 4–6.
   - Source registry.
   - Data ingestion.
   - Panel admin.
   - Verifikasi manual.
   - Katalog peluang.
   - Riwayat perubahan dan bukti.
3. **Fase 3 — Mesin AI**

   Durasi indikatif: minggu 7–10.
   - Problem Understanding.
   - Pencarian hybrid.
   - RAG.
   - Eligibility engine.
   - Matching.
   - Penjelasan rekomendasi.
4. **Fase 4 — Pengalaman pengguna**

   Durasi indikatif: minggu 11–13.
   - Rencana aksi.
   - Peluang tersimpan.
   - Notifikasi.
   - Feedback.
   - PWA dan offline draft.
5. **Fase 5 — Pilot dan evaluasi**

   Durasi indikatif: minggu 14–16.
   - Pengujian pengguna.
   - Evaluasi relevansi rekomendasi.
   - Pemeriksaan keamanan.
   - Evaluasi sumber.
   - Perbaikan UX.
6. **Fase 6 — Android Kotlin**

   Durasi indikatif: setelah API dan mobile web stabil.
   - Kotlin + Compose.
   - Integrasi API.
   - Login dan profil.
   - Pencarian dan rekomendasi.
   - Cache offline.
   - Push notification.

Durasi merupakan estimasi perencanaan untuk tim kecil, bukan komitmen waktu atau jaminan penyelesaian.

## **14. Pembagian tim pengembangan**

Untuk memulai, tim kecil sudah cukup.

| Peran                       | Tanggung jawab               |
| --------------------------- | ---------------------------- |
| Product Owner               | Visi, kebutuhan, prioritas   |
| Full-stack Developer        | Mobile web dan integrasi     |
| Backend Developer           | API, database, keamanan      |
| AI Engineer                 | Model, RAG, matching         |
| Data & Verification Officer | Sumber resmi dan verifikasi  |
| UI/UX Designer              | Desain pengalaman masyarakat |
| QA / Security               | Pengujian dan keamanan       |

Satu orang dapat menjalankan lebih dari satu peran di tahap awal, tetapi proses persetujuan publikasi tetap perlu pemisahan tanggung jawab yang memadai.

## **15. Standar kualitas dan target teknis**

Target berikut dapat digunakan sebagai kriteria penerimaan produk awal.

| Area          | Target awal                                                                                |
| ------------- | ------------------------------------------------------------------------------------------ |
| API           | Seluruh endpoint memiliki dokumentasi OpenAPI                                              |
| Web           | Berfungsi pada layar mobile dan desktop                                                    |
| Accessibility | Pengujian WCAG 2.2 AA sebagai sasaran                                                      |
| Keamanan      | Tidak ada kerentanan kritis yang belum ditangani saat rilis                                |
| Database      | Backup dan uji pemulihan berhasil                                                          |
| Sumber        | 100% peluang yang dipublikasikan memiliki bukti                                            |
| AI            | Jawaban program penting dapat dilacak ke sumber                                            |
| Eligibility   | Tidak ada kelayakan yang ditebak oleh AI                                                   |
| Kinerja       | Target p95 API utama di bawah 800 ms untuk operasi non-AI pada kondisi uji yang ditetapkan |
| Reliability   | Monitoring error dan availability tersedia                                                 |
| Android       | Menggunakan API yang sama dengan mobile web                                                |

Waktu respons AI perlu diukur terpisah dari API biasa karena proses inferensi model dapat lebih lambat.

## **16. Strategi migrasi mobile web ke Android**

Agar perpindahan tidak menimbulkan pembangunan ulang, ada beberapa hal yang harus dilakukan sejak hari pertama.

| Harus dilakukan sejak mobile web  | Manfaat ketika Android hadir                 |
| --------------------------------- | -------------------------------------------- |
| Semua fungsi melalui API          | Android tinggal menggunakan API              |
| OpenAPI menjadi kontrak resmi     | Client Kotlin dapat dibuat dari kontrak      |
| Business logic berada di backend  | Tidak ada duplikasi aturan bisnis            |
| Data pengguna tersimpan di server | Profil dapat dipakai lintas perangkat        |
| Desain komponen konsisten         | UX web dan Android lebih seragam             |
| Authentication terstandar         | Pengelolaan sesi lebih mudah                 |
| API memiliki versi                | Perubahan tidak merusak aplikasi lama        |
| ID data konsisten                 | Bookmark dan rencana aksi dapat disinkronkan |

Satu hal penting: jangan membangun logika matching di JavaScript frontend. Jangan pula memindahkan AI ke dalam APK. Seluruh keputusan utama tetap berada di backend sehingga hasil mobile web dan Android konsisten.

## **17. Prioritas implementasi yang saya rekomendasikan**

Berikut batasan MVP yang realistis:

## **MVP TEMUKAN AI**

Dikerjakan pertama

**Wajib tersedia**

- Mobile web responsif.
- Pencarian tanpa login.
- Registrasi dan profil opsional.
- Delapan kategori di struktur data.
- Input masalah dalam bahasa sehari-hari.
- Katalog peluang dengan sumber resmi.
- Panel verifikasi admin.
- Pencarian dan matching.
- Rencana tindakan sederhana.
- Riwayat sumber dan tanggal verifikasi.
- Keamanan dan audit dasar.

**Dikerjakan setelah MVP**

- Integrasi WhatsApp.
- Aplikasi Android Kotlin.
- Push notification.
- Sinkronisasi offline tingkat lanjut.
- Dashboard analitik nasional.
- Integrasi API lintas instansi.
- Rekomendasi personal yang lebih kompleks.

## **18. Keputusan arsitektur final**

Saya merekomendasikan keputusan berikut dijadikan standar proyek:

| Keputusan         | Standar                                             |
| ----------------- | --------------------------------------------------- |
| Pola arsitektur   | Modular monolith                                    |
| Frontend awal     | Next.js + TypeScript                                |
| Backend           | FastAPI                                             |
| Database          | PostgreSQL + pgvector                               |
| Cache dan antrean | Redis                                               |
| AI                | Qwen melalui model adapter                          |
| Pencarian         | Hybrid search                                       |
| Kontrak API       | OpenAPI 3.x                                         |
| Android           | Kotlin + Jetpack Compose                            |
| Integrasi data    | API resmi / open data / akses yang diizinkan        |
| Publikasi peluang | Human-reviewed                                      |
| Keamanan          | Privacy by design                                   |
| Deployment        | Docker dan CI/CD                                    |
| Strategi skala    | Modular monolith → layanan terpisah bila diperlukan |

**Kesimpulan arsitektur:** bangun TEMUKAN AI sebagai satu platform layanan nasional yang memiliki satu backend, satu basis data utama, satu katalog sumber resmi, dan satu mesin rekomendasi. Mobile web dan Android hanya menjadi kanal akses yang berbeda.

Dengan demikian, investasi awal di mobile web tetap menjadi fondasi untuk pengembangan Android, bukan pekerjaan sementara yang harus dibuang.

## **19. Langkah teknis berikutnya: membangun fondasi proyek**

Agar desain ini dapat langsung diterjemahkan menjadi kode, saya menyarankan urutan dokumen implementasi:

1. **PRD (Product Requirements Document):** semua fitur dan perilaku pengguna.
2. **Database Specification:** ERD final, tabel, indeks, dan aturan integritas.
3. **API Specification:** seluruh endpoint, request, response, dan error codes.
4. **UI/UX Specification:** alur layar mobile web.
5. **AI Specification:** agent, prompt, retrieval, matching, dan evaluasi.
6. **Security Specification:** autentikasi, RBAC, privasi, audit, dan deployment.
7. **Implementation Backlog:** tugas pengembangan yang dapat langsung dikerjakan.

Saran saya, kita mulai dari **PRD dan Database Specification terlebih dahulu**, lalu membangun repository dan backend dasar. Ini akan mencegah perubahan database dan API berulang ketika aplikasi Android mulai dikembangkan.