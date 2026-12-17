"use client";

import { FormEvent, useEffect, useState } from "react";
import "./admin.css";

type AgentConfig = {
  agent_slug: string;
  name: string;
  purpose: string;
  runtime_status: string;
  provider: string | null;
  model: string | null;
  base_url: string | null;
  key_hint: string | null;
  configured: boolean;
  is_enabled: boolean;
  updated_at: string | null;
};

type Provider = "openai" | "anthropic" | "google" | "openrouter" | "custom";

const providers: { value: Provider; label: string }[] = [
  { value: "openai", label: "OpenAI" },
  { value: "anthropic", label: "Anthropic" },
  { value: "google", label: "Google AI" },
  { value: "openrouter", label: "OpenRouter" },
  { value: "custom", label: "Endpoint kompatibel" },
];

const providerLabel = (value: string | null) => providers.find((provider) => provider.value === value)?.label ?? value ?? "Belum diatur";

export default function AdminPage() {
  const [ready, setReady] = useState(false);
  const [adminConfigured, setAdminConfigured] = useState(false);
  const [authenticated, setAuthenticated] = useState(false);
  const [password, setPassword] = useState("");
  const [configs, setConfigs] = useState<AgentConfig[]>([]);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    fetch("/api/v1/admin/session", { credentials: "same-origin" })
      .then(async (response) => {
        const result = await response.json();
        setAdminConfigured(Boolean(result.configured));
        setAuthenticated(Boolean(result.authenticated));
        if (result.authenticated) await loadConfigs();
      })
      .catch(() => setError("API admin tidak dapat dijangkau."))
      .finally(() => setReady(true));
  }, []);

  async function loadConfigs() {
    const response = await fetch("/api/v1/admin/agents", { credentials: "same-origin" });
    if (!response.ok) throw new Error((await response.json()).detail ?? "Gagal memuat konfigurasi.");
    setConfigs(await response.json());
  }

  async function login(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    try {
      const response = await fetch("/api/v1/admin/login", {
        method: "POST",
        credentials: "same-origin",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ password }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.detail ?? "Login gagal.");
      setAuthenticated(true);
      setPassword("");
      await loadConfigs();
    } catch (loginError) {
      setError(loginError instanceof Error ? loginError.message : "Login gagal.");
    } finally {
      setBusy(false);
    }
  }

  async function saveConfig(event: FormEvent<HTMLFormElement>, agent: AgentConfig) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    const apiKey = String(data.get("api_key") ?? "");
    if (!apiKey) {
      setError("Masukkan API key untuk menyimpan konfigurasi.");
      return;
    }
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const response = await fetch("/api/v1/admin/agents", {
        method: "POST",
        credentials: "same-origin",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          agent_slug: agent.agent_slug,
          provider: data.get("provider"),
          model: data.get("model"),
          base_url: String(data.get("base_url") ?? "").trim() || null,
          api_key: apiKey,
        }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.detail ?? "Gagal menyimpan key.");
      (event.currentTarget as HTMLFormElement).reset();
      setNotice(`Key untuk ${agent.name} tersimpan terenkripsi (••••${result.key_hint}). Agen tetap nonaktif sampai Anda mengaktifkannya.`);
      await loadConfigs();
    } catch (saveError) {
      setError(saveError instanceof Error ? saveError.message : "Gagal menyimpan key.");
    } finally {
      setBusy(false);
    }
  }

  async function toggleAgentRuntime(agent: AgentConfig) {
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const response = await fetch(`/api/v1/admin/agents/${agent.agent_slug}/runtime`, {
        method: "PATCH",
        credentials: "same-origin",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ enabled: !agent.is_enabled }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.detail ?? "Status agen gagal diubah.");
      setNotice(agent.is_enabled ? `${agent.name} dinonaktifkan.` : `${agent.name} aktif. Analisis akan mengirim data percakapan ke provider ini.`);
      await loadConfigs();
    } catch (toggleError) {
      setError(toggleError instanceof Error ? toggleError.message : "Status agen gagal diubah.");
    } finally {
      setBusy(false);
    }
  }

  async function removeConfig(agent: AgentConfig) {
    if (!window.confirm(`Hapus konfigurasi dan API key ${agent.name}?`)) return;
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const response = await fetch(`/api/v1/admin/agents/${agent.agent_slug}`, { method: "DELETE", credentials: "same-origin" });
      const result = await response.json();
      if (!response.ok) throw new Error(result.detail ?? "Gagal menghapus key.");
      setNotice(`Konfigurasi ${agent.name} dihapus.`);
      await loadConfigs();
    } catch (removeError) {
      setError(removeError instanceof Error ? removeError.message : "Gagal menghapus key.");
    } finally {
      setBusy(false);
    }
  }

  async function logout() {
    await fetch("/api/v1/admin/logout", { method: "POST", credentials: "same-origin" });
    setAuthenticated(false);
    setConfigs([]);
    setNotice("");
  }

  return (
    <main className="admin-page">
      <header className="admin-header">
        <a className="admin-brand" href="/"><span className="admin-symbol">T</span><span>temukan<span>ai</span></span></a>
        <a className="admin-back" href="/">← Kembali ke aplikasi</a>
      </header>
      <section className="admin-shell">
        <div className="admin-kicker"><span /> AREA ADMIN · KEAMANAN KREDENSIAL</div>
        <div className="admin-title-row"><div><h1>Konfigurasi <em>agen AI.</em></h1><p>Kelola provider dan key tanpa mengekspos rahasia ke browser.</p></div>{authenticated && <button className="logout-button" onClick={logout}>Keluar</button>}</div>

        <div className="admin-security"><span className="security-icon">◆</span><div><b>Key dienkripsi di sisi server.</b><p>API key tidak dikembalikan ke UI dan tidak disimpan di localStorage. Kunci enkripsi harus dijaga di environment server.</p></div></div>

        {!ready ? <div className="admin-loading">Memeriksa sesi admin…</div> : !adminConfigured ? (
          <div className="admin-blocked"><h2>Admin belum dikonfigurasi di server.</h2><p>Atur <code>TEMUKAN_ADMIN_PASSWORD</code>, <code>TEMUKAN_ADMIN_SESSION_SECRET</code>, dan <code>TEMUKAN_KEY_ENCRYPTION_KEY</code> pada environment API, lalu restart server.</p><p>Jangan kirim API key atau rahasia enkripsi melalui chat atau file repository.</p></div>
        ) : !authenticated ? (
          <form className="admin-login" onSubmit={login}>
            <div className="login-number">01</div><h2>Masuk ke pengaturan</h2><p>Gunakan kata sandi admin yang disetel pada server sandbox.</p>
            <label htmlFor="admin-password">Kata sandi admin</label><input id="admin-password" type="password" autoComplete="current-password" value={password} onChange={(event) => setPassword(event.target.value)} required />
            {error && <div className="admin-error" role="alert">{error}</div>}
            <button className="admin-primary" disabled={busy}>{busy ? "Memeriksa…" : "Masuk"}<span>→</span></button>
          </form>
        ) : (
          <>
            <div className="agent-summary"><div><strong>{configs.filter((agent) => agent.is_enabled).length}</strong><span>agen aktif</span></div><div><strong>{configs.filter((agent) => agent.configured).length}</strong><span>agen terkonfigurasi</span></div><p>Aktifkan ketiga peran. Untuk info terbaru, provider agen “Pencarian sumber” harus mendukung web search live: Google Search grounding, OpenAI Responses web_search, atau Anthropic web_search. OpenRouter/endpoint kompatibel tanpa search tool tetap tidak memberi hasil web realtime. Saat aktif, data yang disetujui pengguna dikirim ke provider terkait.</p></div>
            {error && <div className="admin-error global-message" role="alert">{error}</div>}
            {notice && <div className="admin-notice global-message" role="status">✓ {notice}</div>}
            <div className="agent-list">
              {configs.map((agent, index) => (
                <article className="agent-card" key={agent.agent_slug}>
                  <div className="agent-card-head"><div className="agent-index">0{index + 1}</div><div className="agent-heading"><div className="agent-state"><span /> {agent.runtime_status}</div><h2>{agent.name}</h2><p>{agent.purpose}</p></div><div className={`config-status ${agent.configured ? "configured" : "empty"}`}>{agent.configured ? "KEY TERSIMPAN" : "BELUM DIATUR"}</div></div>
                  {agent.configured && <div className="current-config"><span>Provider <b>{providerLabel(agent.provider)}</b></span><span>Model <b>{agent.model}</b></span><span>Key <b>••••{agent.key_hint}</b></span><span>Status <b>{agent.is_enabled ? "Aktif" : "Nonaktif"}</b></span>{agent.updated_at && <span>Diperbarui <b>{new Date(agent.updated_at).toLocaleString("id-ID")}</b></span>}<button className="runtime-toggle" onClick={() => toggleAgentRuntime(agent)} disabled={busy}>{agent.is_enabled ? "Nonaktifkan" : "Aktifkan agen"}</button><button onClick={() => removeConfig(agent)} disabled={busy}>Hapus</button></div>}
                  <form className="agent-config-form" onSubmit={(event) => saveConfig(event, agent)}>
                    <div className="config-fields">
                      <div><label htmlFor={`${agent.agent_slug}-provider`}>Provider</label><select id={`${agent.agent_slug}-provider`} name="provider" defaultValue={agent.provider ?? "openai"}>{providers.map((provider) => <option key={provider.value} value={provider.value}>{provider.label}</option>)}</select></div>
                      <div><label htmlFor={`${agent.agent_slug}-model`}>Nama model</label><input id={`${agent.agent_slug}-model`} name="model" defaultValue={agent.model ?? ""} placeholder="Masukkan ID model dari provider" required maxLength={160} /></div>
                      <div className="wide-field"><label htmlFor={`${agent.agent_slug}-base`}>Base URL <small>opsional, untuk endpoint kustom</small></label><input id={`${agent.agent_slug}-base`} name="base_url" defaultValue={agent.base_url ?? ""} placeholder="https://endpoint-provider.example/v1" maxLength={500} /></div>
                      <div className="wide-field"><label htmlFor={`${agent.agent_slug}-key`}>API key {agent.configured && <small>— isi hanya jika ingin mengganti</small>}</label><input id={`${agent.agent_slug}-key`} name="api_key" type="password" autoComplete="new-password" placeholder={agent.configured ? "Masukkan key baru untuk mengganti" : "Tempel key provider di sini"} minLength={12} maxLength={4096} required /></div>
                    </div>
                    <div className="agent-form-foot"><span>Field key dikosongkan setelah disimpan. Agen tetap nonaktif.</span><button className="save-button" disabled={busy}>{busy ? "Menyimpan…" : "Simpan terenkripsi"}<span>↗</span></button></div>
                  </form>
                </article>
              ))}
            </div>
          </>
        )}
        <div className="admin-footer"><span>Konfigurasi hanya untuk sandbox/demo.</span><span>Jangan aktifkan agen tanpa pengujian, batas biaya, dan review keamanan.</span></div>
      </section>
    </main>
  );
}
