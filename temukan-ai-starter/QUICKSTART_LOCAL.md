# Menjalankan TEMUKAN AI di komputer lokal

## Persyaratan

- Python 3.11 atau lebih baru
- Node.js 20.9 atau lebih baru (npm ikut terpasang)
- Koneksi internet saat pertama kali memasang dependensi

## Cara termudah (Windows, macOS, atau Linux)

1. Ekstrak ZIP ke folder yang bisa ditulis.
2. Buka Terminal/PowerShell di folder `temukan-ai-starter`.
3. Jalankan:

```text
python tools/start-local.py
```

Pada Windows jika perintah `python` tidak tersedia, gunakan:

```text
py tools/start-local.py
```

Skrip menyiapkan virtual environment Python, memasang dependensi jika belum ada, memasang paket web dari lockfile, membuat database SQLite demo lokal, lalu menyalakan API dan UI. Buka **http://localhost:3000**. Tekan `Ctrl+C` di jendela terminal untuk menghentikan keduanya.

Saat pertama kali dijalankan, skrip membuat `apps/api/.env` dengan rahasia lokal acak dan menampilkan kata sandi admin **sekali**. Simpan kata sandi itu untuk membuka `http://localhost:3000/admin`. Jika hilang, buka `apps/api/.env` pada komputer sendiri untuk menggantinya; jangan kirim atau unggah file tersebut.

## Mengaktifkan percakapan AI dan pencarian web live

Aplikasi dan katalog demo dapat dibuka tanpa API key AI, tetapi percakapan AI memerlukan key provider berbayar/berkuota yang Anda miliki:

1. Buka `/admin` dan masuk memakai kata sandi lokal dari terminal.
2. Atur provider, ID model, dan API key untuk ketiga peran; simpan, lalu aktifkan setiap agen.
3. Untuk peran **Pencarian sumber**, pilih provider yang mendukung web search native: Google Gemini (`google_search`), OpenAI Responses (`web_search`), atau Anthropic (`web_search`). Peran ini memerlukan izin/billing/quota web search dari provider. Provider OpenRouter atau endpoint kompatibel tidak otomatis mendukung pencarian live.
4. Kembali ke halaman utama, setujui pengiriman data sebelum mengirim turn percakapan.

Jika belum memiliki API key, halaman katalog tetap bisa dicoba, tetapi percakapan tidak akan menghasilkan jawaban AI atau hasil pencarian web live. Jangan masukkan API key produksi bersama ZIP; simpan hanya pada halaman admin lokal dan tinjau biaya serta kebijakan privasi provider terlebih dahulu.

## Data lokal dan keamanan

- SQLite tersimpan di `apps/api/temukan_demo.db`; rahasia admin tersimpan di `apps/api/.env`. Keduanya dibuat pada komputer Anda dan sengaja tidak disertakan di ZIP.
- Percakapan tidak disimpan dalam database aplikasi; state percakapan berada di halaman browser sampai sesi diakhiri/halaman ditutup. Kebijakan retensi provider eksternal tetap berlaku.
- Demo bind ke `localhost` agar tidak terbuka ke jaringan lokal.
- Ini prototipe lokal, bukan layanan produksi atau penentu kelayakan program.

## Pemecahan masalah

- Jika port 3000/8000 telah digunakan, hentikan aplikasi lain pada port tersebut lalu jalankan ulang.
- Jika Next.js gagal mulai setelah ekstraksi, hapus `apps/web/node_modules` lalu jalankan `python tools/start-local.py` lagi.
- Jika virtual environment rusak, hapus `apps/api/.venv` lalu jalankan skrip kembali.
- Jika perlu mulai ulang demo dari nol, hentikan server dan hapus `apps/api/temukan_demo.db` (ini menghapus semua data database lokal). Jangan menghapus `.env` kecuali ingin membuat ulang rahasia admin; key terenkripsi yang dibuat dengan rahasia lama tidak dapat dibuka dengan kunci baru.
