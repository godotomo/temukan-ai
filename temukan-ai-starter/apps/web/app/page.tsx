"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";

type Category = {
  id: string;
  slug: string;
  name: string;
  description: string | null;
  sort_order: number;
};

type Source = {
  id: string;
  name: string;
  base_url: string;
  source_type: string;
  trust_level: string;
  access_permission_status: string;
  authority_type: string | null;
  source_level: string | null;
  jurisdiction_notes: string | null;
  contact_url: string | null;
  verification_status: "pending" | "verified" | "rejected" | "needs_update";
  update_frequency: string;
  content_types: string[];
  requires_human_review: boolean;
  source_code: string | null;
  registry_version: string | null;
  suggested_access_method: string | null;
  source_notes: string | null;
  organization_name: string | null;
  last_checked_at: string | null;
};

type Opportunity = {
  id: string;
  title: string;
  summary: string;
  application_url: string | null;
};

type ChatMessage = { role: "user" | "assistant"; content: string; questions?: string[]; sources?: ConversationSource[] };
type ConversationSource = { id: string; name: string; url: string; verification_status: string; access_permission_status: string; source_kind: "live_web" | "catalog"; checked_at: string | null; notes: string | null };
type ConversationTurn = { assistant_message: string; category_slug: string | null; summary: string; follow_up_questions: string[]; sources: ConversationSource[]; search_queries: string[]; checked_at: string | null; agents: string[]; persisted: false };

const categoryMeta: Record<string, { code: string; icon: string; tint: string }> = {
  usaha: { code: "USA", icon: "✳", tint: "mint" },
  pendidikan: { code: "EDU", icon: "▤", tint: "blue" },
  pekerjaan: { code: "JOB", icon: "↗", tint: "gold" },
  hukum: { code: "LAW", icon: "§", tint: "lilac" },
  bisnis: { code: "BIS", icon: "◫", tint: "peach" },
  pertanian: { code: "AGR", icon: "❋", tint: "green" },
  rumah: { code: "HOM", icon: "⌂", tint: "coral" },
  "pengelolaan-keuangan": { code: "FIN", icon: "◎", tint: "sky" },
};

const categoryShort: Record<string, string> = {
  usaha: "Mulai penghasilan mandiri",
  pendidikan: "Sekolah, kuliah & beasiswa",
  pekerjaan: "Kerja & keterampilan",
  hukum: "Hak & bantuan hukum",
  bisnis: "Usaha yang sudah berjalan",
  pertanian: "Budidaya & hasil tani",
  rumah: "Hunian yang layak",
  "pengelolaan-keuangan": "Keuangan keluarga",
};

const contentTypeLabels: Record<string, string> = {
  program: "Program",
  service: "Layanan",
  regulation: "Regulasi",
  guidance: "Panduan",
  dataset: "Dataset",
  statistics: "Statistik",
  regional_data: "Data wilayah",
  directory: "Direktori",
  contact: "Kontak",
  complaint_channel: "Pengaduan",
  scholarship: "Beasiswa",
  training: "Pelatihan",
  job_listing: "Lowongan",
  procurement: "Pengadaan",
  weather: "Cuaca",
  climate: "Iklim",
  financial_literacy: "Literasi keuangan",
  legal_document: "Dokumen hukum",
  market_access: "Akses pasar",
};

function sourceScopeLabel(level: string | null) {
  if (level === "national") return "Nasional";
  if (level === "province") return "Provinsi";
  if (level === "regency_city") return "Kabupaten/kota";
  if (level === "online") return "Daring";
  return "Cakupan perlu dicek";
}

function reviewCadenceLabel(frequency: string) {
  if (frequency === "daily") return "harian (usulan)";
  if (frequency === "weekly") return "mingguan (usulan)";
  if (frequency === "monthly") return "bulanan (usulan)";
  if (frequency === "quarterly") return "triwulanan (usulan)";
  return "sesuai kebutuhan";
}

function ArrowIcon({ diagonal = false }: { diagonal?: boolean }) {
  return diagonal ? (
    <svg aria-hidden="true" viewBox="0 0 20 20" className="arrow-icon"><path d="M5 15 15 5M6 5h9v9" /></svg>
  ) : (
    <svg aria-hidden="true" viewBox="0 0 20 20" className="arrow-icon"><path d="M3.5 10h12m-5-5 5 5-5 5" /></svg>
  );
}

function Mark() {
  return (
    <span className="brand-mark" aria-hidden="true">
      <svg viewBox="0 0 40 40"><path d="M8 20c0-6.7 5.3-12 12-12s12 5.3 12 12-5.3 12-12 12" /><path d="M20 8v12l8 8" /><circle cx="20" cy="20" r="3" /></svg>
    </span>
  );
}

export default function Home() {
  const [categories, setCategories] = useState<Category[]>([]);
  const [sources, setSources] = useState<Source[]>([]);
  const [sourceTotal, setSourceTotal] = useState(0);
  const [opportunities, setOpportunities] = useState<Opportunity[]>([]);
  const [selectedCategory, setSelectedCategory] = useState<string | null>(null);
  const [search, setSearch] = useState("");
  const [apiReady, setApiReady] = useState(false);
  const [loadingSources, setLoadingSources] = useState(true);
  const [mounted, setMounted] = useState(false);
  const [error, setError] = useState("");
  const [sending, setSending] = useState(false);
  const [chatInput, setChatInput] = useState("");
  const [chatMessages, setChatMessages] = useState<ChatMessage[]>([]);
  const [ageBand, setAgeBand] = useState("prefer_not");
  const [locationCity, setLocationCity] = useState("");
  const [externalAiConsent, setExternalAiConsent] = useState(false);
  const [chatError, setChatError] = useState("");
  const [chatTurn, setChatTurn] = useState<ConversationTurn | null>(null);

  useEffect(() => {
    // Keep navigation identical in SSR and the first browser render. In embedded
    // previews/extensions, admin anchors may be rewritten before hydration.
    setMounted(true);
    fetch("/api/v1/categories")
      .then((response) => {
        if (!response.ok) throw new Error("API tidak merespons");
        return response.json();
      })
      .then((data: Category[]) => {
        setCategories(data);
        setApiReady(true);
      })
      .catch(() => {
        setError("Server demo belum siap. Coba muat ulang halaman sebentar lagi.");
        setApiReady(false);
      });

    fetch("/api/v1/sources?limit=250")
      .then((response) => (response.ok ? response.json() : []))
      .then((data: Source[]) => setSourceTotal(data.length))
      .catch(() => setSourceTotal(0));

    fetch("/api/v1/opportunities")
      .then((response) => (response.ok ? response.json() : []))
      .then((data: Opportunity[]) => setOpportunities(data))
      .catch(() => setOpportunities([]));
  }, []);

  useEffect(() => {
    setLoadingSources(true);
    const query = selectedCategory ? `?category=${encodeURIComponent(selectedCategory)}` : "";
    fetch(`/api/v1/sources${query}`)
      .then((response) => {
        if (!response.ok) throw new Error("Gagal memuat direktori");
        return response.json();
      })
      .then((data: Source[]) => {
        setSources(data);
        setError("");
      })
      .catch(() => setError("Direktori sumber belum dapat dimuat."))
      .finally(() => setLoadingSources(false));
  }, [selectedCategory]);

  const visibleSources = useMemo(() => {
    const needle = search.trim().toLocaleLowerCase("id-ID");
    if (!needle) return sources;
    return sources.filter((source) =>
      `${source.name} ${source.organization_name ?? ""} ${source.jurisdiction_notes ?? ""} ${source.source_notes ?? ""} ${source.content_types.join(" ")}`.toLocaleLowerCase("id-ID").includes(needle),
    );
  }, [sources, search]);

  function chooseCategory(slug: string | null) {
    setSelectedCategory(slug);
    document.getElementById("sumber")?.scrollIntoView({ behavior: "smooth", block: "start" });
  }

  async function sendChatTurn(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const text = chatInput.trim();
    if (!text || !externalAiConsent || !apiReady || sending) return;
    const nextMessages: ChatMessage[] = [...chatMessages, { role: "user" as const, content: text }].slice(-12);
    setChatMessages(nextMessages);
    setChatInput("");
    setChatError("");
    setSending(true);
    try {
      const response = await fetch("/api/v1/conversation/turn", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          messages: nextMessages.map(({ role, content }) => ({ role, content })),
          age_band: ageBand,
          location_city: locationCity.trim() || null,
          category_slug: selectedCategory,
          external_ai_consent: externalAiConsent,
        }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.detail ?? "Analisis belum berhasil.");
      const turn = result as ConversationTurn;
      setChatTurn(turn);
      setChatMessages([...nextMessages, { role: "assistant" as const, content: turn.assistant_message, questions: turn.follow_up_questions, sources: turn.sources }].slice(-12));
    } catch (turnError) {
      setChatMessages(chatMessages);
      setChatInput(text);
      setChatError(turnError instanceof Error ? turnError.message : "Analisis belum berhasil. Coba lagi nanti.");
    } finally {
      setSending(false);
    }
  }

  function clearConversation() {
    setChatMessages([]);
    setChatTurn(null);
    setChatInput("");
    setChatError("");
    setAgeBand("prefer_not");
    setLocationCity("");
    setExternalAiConsent(false);
  }

  return (
    <main>
      <div className="topline">
        <div className="topline-inner">
          <span className="live-dot" />
          <span>Versi awal · Direktori sumber resmi nasional</span>
          <span className="topline-note">Tidak menjanjikan bantuan atau kelayakan</span>
        </div>
      </div>

      <header className="site-header">
        <a className="brand" href="#beranda" aria-label="TEMUKAN AI, ke beranda">
          <Mark />
          <span className="brand-word">temukan<span>ai</span></span>
        </a>
        <nav className="main-nav" aria-label="Navigasi utama">
          <a href="#kategori">Kategori masalah</a>
          <a href="#sumber">Sumber resmi</a>
          <a href="#tentang">Tentang</a>
          {mounted && <a href="/admin">Admin</a>}
        </nav>
        <a className="header-cta" href="#ceritakan">Mulai dari masalah <ArrowIcon /></a>
      </header>

      <section className="hero" id="beranda">
        <div className="hero-copy">
          <div className="eyebrow"><span className="eyebrow-line" /> BANTUAN DIMULAI DENGAN MEMAHAMI</div>
          <h1>Dari masalah nyata,<br /><em>ke langkah</em> yang bisa dilakukan.</h1>
          <p className="hero-lead">Ceritakan kebutuhanmu. TEMUKAN membantu menelusuri sumber resmi dan jalur layanan yang relevan—dengan bukti, bukan janji.</p>
          <div className="hero-actions">
            <a href="#kategori" className="button button-dark">Jelajahi kategori <ArrowIcon /></a>
            <a href="#ceritakan" className="text-link">Ceritakan kebutuhan <ArrowIcon /></a>
          </div>
          <div className="hero-trust"><span className="trust-check">✓</span> Sumber resmi sebagai titik awal <span className="trust-divider">·</span> Ditinjau manusia sebelum dipublikasikan</div>
        </div>

        <div className="hero-art" aria-label="Ilustrasi alur dari kebutuhan menuju sumber resmi">
          <div className="art-orbit orbit-one" /><div className="art-orbit orbit-two" />
          <div className="art-sun" />
          <div className="art-paper paper-back"><div /><div /><div /></div>
          <div className="art-paper paper-front">
            <div className="paper-top"><span className="paper-seal">T</span><span className="paper-status">SUMBER TERVERIFIKASI</span></div>
            <div className="paper-title">Langkah yang<br />lebih jelas.</div>
            <div className="paper-rule" />
            <div className="paper-row"><span className="paper-tick">✓</span><span>Masalah dipahami</span></div>
            <div className="paper-row"><span className="paper-tick">✓</span><span>Sumber resmi ditemukan</span></div>
            <div className="paper-row paper-muted"><span className="paper-wait">···</span><span>Periksa kelayakan langsung</span></div>
          </div>
          <div className="art-note note-top"><span className="note-icon">01</span><span>Mulai dari<br /><b>ceritamu</b></span></div>
          <div className="art-note note-bottom"><span className="note-icon note-icon-green">02</span><span>Rujuk ke<br /><b>sumber resmi</b></span></div>
          <div className="art-star star-one">✳</div><div className="art-star star-two">✦</div>
          <div className="art-caption">Bukan semua jawaban.<br /><b>Langkah berikutnya.</b></div>
        </div>
      </section>

      <section className="quick-stats" aria-label="Ringkasan katalog">
        <div className="stat-intro">Direktori yang dibangun<br />dengan <b>tanggung jawab.</b></div>
        <div className="stat"><strong>{categories.length || 8}</strong><span>kategori kebutuhan</span></div>
        <div className="stat"><strong>{sourceTotal}</strong><span>sumber resmi awal</span></div>
        <div className="stat"><strong>{opportunities.length}</strong><span>peluang aktif terverifikasi</span></div>
        <div className={`api-status ${apiReady ? "ready" : "pending"}`}><span />{apiReady ? "Server tersambung" : "Menghubungkan server"}</div>
      </section>

      <section className="section categories-section" id="kategori">
        <div className="section-heading">
          <div><div className="eyebrow"><span className="eyebrow-line" /> TEMUKAN ARAH YANG SESUAI</div><h2>Setiap kebutuhan punya<br /><em>jalur yang berbeda.</em></h2></div>
          <p>Mulai dari situasimu, bukan dari nama program. Pilih kategori untuk melihat titik awal dari sumber resmi.</p>
        </div>
        <div className="category-grid">
          {categories.map((category) => {
            const meta = categoryMeta[category.slug] ?? { code: "", icon: "•", tint: "mint" };
            const active = selectedCategory === category.slug;
            return (
              <button key={category.slug} className={`category-card ${meta.tint} ${active ? "selected" : ""}`} onClick={() => chooseCategory(active ? null : category.slug)}>
                <span className="category-symbol">{meta.icon}</span>
                <span className="category-code">{meta.code}</span>
                <span className="category-name">{category.name}</span>
                <span className="category-description">{categoryShort[category.slug] ?? category.description}</span>
                <span className="category-arrow"><ArrowIcon diagonal /></span>
              </button>
            );
          })}
        </div>
        {!categories.length && <div className="inline-loading">Memuat kategori…</div>}
      </section>

      <section className="sources-section" id="sumber">
        <div className="section sources-inner">
          <div className="section-heading sources-heading">
            <div><div className="eyebrow eyebrow-light"><span className="eyebrow-line" /> OFFICIAL-FIRST, BUKAN ASAL SARAN</div><h2>Mulai dari <em>sumbernya.</em></h2></div>
            <p>Katalog lintas kementerian, lembaga, layanan, data, regulasi, dan sumber daerah. Entry kandidat belum menjadi rekomendasi sampai diperiksa manusia.</p>
          </div>
          <div className="source-toolbar">
            <div className="source-filter-label">{selectedCategory ? `Untuk ${categories.find((c) => c.slug === selectedCategory)?.name ?? "kategori pilihan"}` : "Sumber nasional yang dipetakan"}</div>
            <label className="search-box"><span className="search-glass" /><input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Cari instansi atau kebutuhan…" aria-label="Cari sumber resmi" />{search && <button onClick={() => setSearch("")} aria-label="Hapus pencarian">×</button>}</label>
          </div>
          {error && <div className="notice-error" role="status">{error}</div>}
          {loadingSources ? <div className="source-loading">Menyiapkan direktori sumber…</div> : (
            <div className="source-grid">
              {visibleSources.map((source, index) => (
                <article className="source-card" key={source.id}>
                  <div className="source-card-top"><span className="source-number">{String(index + 1).padStart(2, "0")}</span><span className={`source-review-state ${source.verification_status === "verified" ? "is-verified" : "is-pending"}`}><span />{source.verification_status === "verified" ? "DITINJAU" : "KANDIDAT · REVIEW MANUSIA"}</span></div>
                  <h3>{source.name}</h3>
                  {source.organization_name && <div className="source-org">{source.organization_name}</div>}
                  <p>{source.jurisdiction_notes ?? "Kandidat rujukan resmi. Periksa rincian, cakupan, dan pembaruan langsung ke instansi."}</p>
                  {source.source_notes && source.source_notes !== source.jurisdiction_notes && <div className="source-registry-note">{source.source_notes.split("\n")[0]}</div>}
                  <div className="source-content-types">{source.content_types.slice(0, 4).map((type) => <span key={type}>{contentTypeLabels[type] ?? type.replaceAll("_", " ")}</span>)}</div>
                  <div className="source-meta"><span>{sourceScopeLabel(source.source_level)} · tinjau {reviewCadenceLabel(source.update_frequency)}</span><span>Akses: manual · izin {source.access_permission_status === "approved" ? "disetujui" : source.access_permission_status === "denied" ? "ditolak" : source.access_permission_status === "restricted" ? "terbatas" : "pending"}</span></div>
                  <a href={source.base_url} target="_blank" rel="noreferrer" className="source-link">Buka situs instansi <ArrowIcon diagonal /></a>
                </article>
              ))}
              {!visibleSources.length && <div className="empty-sources"><span>⌕</span><b>Belum ada sumber yang cocok.</b><p>Coba kata kunci lain atau pilih kategori berbeda.</p></div>}
            </div>
          )}
          <div className="source-footnote"><span className="footnote-mark">i</span><span>Semua entri masih menunggu verifikasi dan izin akses; interval tinjauan yang tampil hanya usulan, bukan jadwal sinkronisasi. Peninjauan dilakukan manual. Label sumber resmi tidak berarti program sedang terbuka atau setiap datanya publik. TEMUKAN tidak mengambil data otomatis tanpa izin.</span></div>
        </div>
      </section>

      <section className="section opportunities-section" id="peluang">
        <div className="section-heading opportunities-heading">
          <div><div className="eyebrow"><span className="eyebrow-line" /> PELUANG YANG BISA DIPERTANGGUNGJAWABKAN</div><h2>Tanpa bukti, <em>belum tayang.</em></h2></div>
          <p>Hanya peluang yang sudah diperiksa manusia dan punya bukti sumber terkini yang akan muncul di sini.</p>
        </div>
        {opportunities.length ? <div className="opportunity-grid">{opportunities.map((item) => <article className="opportunity-card" key={item.id}><div className="opportunity-badge">TERVERIFIKASI</div><h3>{item.title}</h3><p>{item.summary}</p>{item.application_url && <a href={item.application_url} target="_blank" rel="noreferrer">Lihat jalur resmi <ArrowIcon diagonal /></a>}</article>)}</div> : (
          <div className="empty-opportunities"><div className="empty-illustration"><span className="empty-sun" /><span className="empty-page"><i /><i /><i /></span><span className="empty-check">✓</span></div><div><span className="empty-label">KATALOG TERJAGA</span><h3>Belum ada peluang aktif<br />yang lolos verifikasi.</h3><p>Kami memilih untuk tidak menampilkan klaim yang belum memiliki bukti, jadwal, dan pemeriksaan manusia.</p><a href="#sumber">Jelajahi sumber resmi <ArrowIcon /></a></div></div>
        )}
      </section>

      <section className="story-section" id="ceritakan">
        <div className="story-layout">
          <div className="story-copy">
            <div className="eyebrow eyebrow-light"><span className="eyebrow-line" /> PERCAKAPAN REALTIME · TANPA DRAFT</div>
            <h2>Ceritakan situasinya.<br /><em>Agen akan bertanya lanjut.</em></h2>
            <p>Percakapan dianalisis bergantian oleh tiga peran: pemetaan kebutuhan, pencarian web langsung untuk info terbaru, lalu penyusunan langkah serta pertanyaan lanjutan dengan tautan sumber.</p>
            <div className="story-promise"><span>✓</span><span>Usia hanya rentang; lokasi cukup kabupaten/kota. Keduanya boleh dilewati.</span></div>
            <div className="story-promise"><span>✓</span><span>Tidak meminta NIK, alamat lengkap, nomor rekening, atau dokumen pribadi.</span></div>
            <div className="story-promise"><span>✓</span><span>Tidak ada draft/transkrip di database. Sesi hilang saat halaman ditutup atau dimuat ulang.</span></div>
            <div className="story-promise"><span>✓</span><span>Jawaban dikirim ke provider AI eksternal hanya setelah persetujuan; cek kebijakan provider yang Anda konfigurasi.</span></div>
          </div>
          <div className="problem-form conversation-panel">
            <div className="form-title"><span>↔</span><div><h3>Percakapan dengan TEMUKAN</h3><p>3 agen · kandidat sumber bukan keputusan kelayakan</p></div></div>
            <div className="conversation-profile">
              <div><label className="field-label" htmlFor="age-band">Rentang usia <small>(opsional)</small></label><select id="age-band" value={ageBand} onChange={(event) => setAgeBand(event.target.value)}><option value="prefer_not">Lewati</option><option value="under_18">Di bawah 18 tahun</option><option value="18_24">18–24 tahun</option><option value="25_34">25–34 tahun</option><option value="35_44">35–44 tahun</option><option value="45_59">45–59 tahun</option><option value="60_plus">60 tahun atau lebih</option></select></div>
              <div><label className="field-label" htmlFor="city">Kabupaten/kota <small>(opsional)</small></label><input id="city" maxLength={80} placeholder="Misalnya: Kota Banjar" value={locationCity} onChange={(event) => setLocationCity(event.target.value)} /></div>
            </div>
            <label className="consent-line external-ai-consent"><input type="checkbox" checked={externalAiConsent} onChange={(event) => event.target.checked ? setExternalAiConsent(true) : clearConversation()} /><span>Saya setuju isi percakapan diproses provider AI dan ringkasan kebutuhan serta kabupaten/kota (jika diisi) dipakai untuk pencarian web langsung. TEMUKAN tidak menyimpan transkrip; kebijakan retensi provider AI/pencarian dapat berbeda.</span></label>
            <div className="chat-transcript" aria-live="polite" aria-label="Riwayat percakapan">
              {!chatMessages.length && <div className="chat-message is-assistant"><span className="chat-role">TEMUKAN</span><p>Halo. Apa kebutuhan utama yang ingin kamu selesaikan? Kamu bisa memilih kategori di atas, lalu ceritakan situasinya secara umum. Jangan tulis NIK, alamat rumah, nomor telepon, atau data rekening.</p></div>}
              {chatMessages.map((message, index) => <div className={`chat-message ${message.role === "user" ? "is-user" : "is-assistant"}`} key={`${index}-${message.role}`}><span className="chat-role">{message.role === "user" ? "KAMU" : "TEMUKAN · 3 AGEN"}</span><p>{message.content}</p>{message.questions?.length ? <div className="chat-questions"><b>Agar lebih tepat, boleh jelaskan:</b><ul>{message.questions.map((question, qIndex) => <li key={`${qIndex}-${question}`}>{question}</li>)}</ul></div> : null}{message.sources?.length ? <div className="chat-sources"><b>Rujukan kandidat dari katalog</b>{message.sources.map((source) => <a href={source.url} target="_blank" rel="noreferrer" key={source.id}>{source.name}<small>{source.source_kind === "live_web" ? "hasil web live · belum diverifikasi manual TEMUKAN · akses belum dinilai" : "katalog TEMUKAN"}{source.checked_at ? ` · dicari ${new Date(source.checked_at).toLocaleString("id-ID")}` : ""}</small></a>)}</div> : null}</div>)}
              {sending && <div className="chat-message is-assistant"><span className="chat-role">TEMUKAN · 3 AGEN</span><p className="chat-thinking">Menganalisis kebutuhan dan rujukan kandidat…</p></div>}
            </div>
            {chatError && <div className="form-error" role="alert">{chatError}</div>}
            {chatTurn && <div className="chat-session-note">Ringkasan sementara: {chatTurn.summary} · web dicari langsung {chatTurn.checked_at ? `pada ${new Date(chatTurn.checked_at).toLocaleString("id-ID")}` : "barusan"} · tautan belum diverifikasi manual · tidak disimpan</div>}
            <form className="chat-compose" onSubmit={sendChatTurn}>
              <label className="field-label" htmlFor="chat-input">Balasan atau pertanyaanmu</label>
              <textarea id="chat-input" rows={3} maxLength={2000} placeholder="Ceritakan tujuan, kendala, dan apa yang sudah dicoba. Hindari data identitas." value={chatInput} onChange={(event) => setChatInput(event.target.value)} />
              <div className="chat-compose-foot"><span>{chatInput.length}/2.000 · tidak disimpan sebagai draft</span><button className="button button-dark submit-button" disabled={sending || !apiReady || !externalAiConsent || !chatInput.trim()}>{sending ? "Menganalisis…" : "Kirim & lanjutkan"}<ArrowIcon /></button></div>
              <div className="chat-controls"><button type="button" onClick={clearConversation} disabled={!chatMessages.length && !externalAiConsent}>Akhiri dan hapus sesi dari halaman ini</button><span>{!apiReady ? "Menunggu koneksi server…" : "Balasan baru dibuat setelah tiga agen diaktifkan admin."}</span></div>
            </form>
          </div>
        </div>
      </section>

      <section className="closing-band" id="tentang">
        <div className="closing-mark"><Mark /></div>
        <div><span className="closing-kicker">PANDUAN YANG JUJUR, LANGKAH YANG NYATA</span><p>Teknologi membantu mencari dan memahami.<br /><b>Sumber resmi dan manusia menjaga kebenaran.</b></p></div>
        <a href="#beranda" className="back-top" aria-label="Kembali ke atas">↑</a>
      </section>

      <footer className="site-footer">
        <a className="brand footer-brand" href="#beranda"><Mark /><span className="brand-word">temukan<span>ai</span></span></a>
        <div className="footer-note">Demo sandbox · Sesi percakapan tidak disimpan · Bukan layanan darurat</div>
        {mounted && <a className="footer-admin-link" href="/admin">Admin</a>}
        <div className="footer-copy">© TEMUKAN AI · Rancangan awal</div>
      </footer>
    </main>
  );
}
