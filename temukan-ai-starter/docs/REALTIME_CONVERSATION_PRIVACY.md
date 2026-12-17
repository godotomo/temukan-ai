# Percakapan realtime TEMUKAN AI

## Alur percakapan dan data terbaru

`POST /api/v1/conversation/turn` menerima riwayat singkat (hanya di memori browser), rentang usia opsional, kabupaten/kota opsional, kategori pilihan, dan persetujuan. Setiap turn menjalankan tiga peran:

1. `problem_classifier` merangkum kebutuhan secara netral, memilih kategori dan menyiapkan kata kunci pencarian generik.
2. `source_research` melakukan pencarian web langsung memakai tool native provider yang dikonfigurasi: OpenAI Responses `web_search`, Anthropic `web_search`, atau Google Gemini `google_search`. Hasilnya tidak dibatasi ke katalog internal. Katalog TEMUKAN tetap untuk halaman direktori, bukan batas cakupan pencarian percakapan.
3. `evidence_summarizer` menyusun jawaban dan pertanyaan lanjutan dari hasil pencarian serta tautan sitasi.

Setiap turn melakukan pencarian baru; TEMUKAN tidak men-cache transkrip atau hasil. Balasan menampilkan waktu pencarian dan tautan sumber. Hasil live berarti halaman ditemukan oleh mesin/provider pencarian, **bukan** bahwa TEMUKAN telah membuka, memeriksa, atau mengesahkan halaman tersebut. Tanggal publikasi/masa berlaku perlu diperiksa pada laman pemilik. Indeks pencarian provider bisa tertinggal dari perubahan yang sangat baru; tidak ada sistem yang dapat menjamin setiap perubahan sudah terindeks pada detik yang sama. Program, syarat, tenggat, dan kelayakan tidak boleh dinyatakan pasti tanpa bukti laman resmi yang berlaku.

Jika provider agen `source_research` tidak mendukung native live search, sistem mengembalikan error dengan aman dan tidak menyamarkannya sebagai pencarian terbaru berbasis katalog. Pengaturan provider pencarian: Google grounding, OpenAI Responses web search, atau Anthropic web search. Endpoint OpenRouter/kompatibel tidak otomatis mendukung tools pencarian.

## Data dan penyimpanan

- UI hanya meminta rentang usia dan nama kabupaten/kota secara opsional; tidak meminta tanggal lahir atau alamat lengkap.
- NIK, email, nomor telepon, pola nomor rekening, dan alamat rumah pada field lokasi ditolak sebelum pemanggilan agen. Pengenal pribadi lain mungkin tidak tertangkap filter; UI tetap meminta pengguna untuk tidak mengirimnya.
- Percakapan diproses oleh provider AI; ringkasan kebutuhan/kata kunci dan kabupaten/kota (bila diisi) juga dapat dikirim ke tool pencarian provider. Consent di UI menyatakan hal ini.
- `conversation/turn` tidak menyimpan isi percakapan, usia, lokasi, atau hasil pencarian ke tabel percakapan, `user_problems`, maupun `ai_runs`. Riwayat hanya di state halaman browser. Refresh/menutup halaman atau tombol “Akhiri dan hapus sesi” menghapusnya dari halaman.
- Endpoint lama `POST /api/v1/problems` mengembalikan `410 Gone`; draft/transkrip tidak dibuat.
- Data yang dikirim ke provider tunduk pada kebijakan retensi dan pemrosesan provider masing-masing, bukan kendali database TEMUKAN.

## Operasional

API key disimpan terenkripsi dan agen tetap nonaktif sampai admin mengaktifkannya. Ketiga peran perlu aktif. Batas sandbox saat ini maksimal lima turn per alamat klien per sepuluh menit dalam satu proses API; sebelum penggunaan publik perlu rate limiting terdistribusi, kontrol abuse, kebijakan provider, pengelolaan biaya dan review keamanan.

Pencarian web membantu menemukan informasi paling mutakhir yang tersedia di indeks provider, tetapi bukan pengganti verifikasi manusia. Aplikasi tidak melakukan scraping massal, login, bypass CAPTCHA, akses data individual bansos/BPJS/SATUSEHAT, ataupun pendaftaran otomatis. Hasil AI bukan keputusan kelayakan atau jaminan program sedang dibuka.
