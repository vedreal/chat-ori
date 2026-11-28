# ChatOri — Kirim Video Original 100%

Aplikasi chatting sederhana (mirip WhatsApp / Messenger) dengan Supabase
sebagai backend. Video dikirim sebagai file mentah, tanpa konversi apa pun,
sehingga penerima mengunduh video yang persis sama dengan aslinya.

## Fitur

- Daftar / Masuk dengan email `@gmail.com`, username, dan password.
  Tanpa OTP. Password tidak disimpan apa adanya, hanya hash SHA-256
  (salt + password) yang tersimpan.
- Cari username lain, lalu mulai mengobrol.
- Chat teks + kirim video (maksimal 500 MB per video).
- Video tersimpan di Supabase Storage byte demi byte. Setiap video
  menampilkan ukuran, tipe, dan sidik SHA-256 sebagai bukti keaslian,
  plus tombol unduh dengan nama file asli.
- Riwayat chat tersimpan permanen di tabel `messages`. Hapus pesan atau
  hapus riwayat hanya menyembunyikan untuk user itu sendiri
  (kolom `deleted_by`); riwayat lawan chat tidak berubah.
- Realtime (pesan baru muncul otomatis) + polling tiap 8 detik sebagai
  cadangan.

## Deploy di Vercel

1. Buat proyek gratis di https://supabase.com (paket Free: storage 1 GB).
2. Di Supabase, buka **SQL Editor**, jalankan file `supabase-setup.sql`.
3. Di Vercel, import repo ini, lalu isi **Environment Variables**:
   - `SUPABASE_URL` = alamat proyek, contoh `https://xxxx.supabase.co`
   - `SUPABASE_ANON_KEY` = anon key dari Project Settings → API
4. Deploy. Build (`node build.js`) membuat `config.js` dari env vars
   tersebut. Kunci tidak pernah tersimpan di repo ini.
5. Buka aplikasi, daftar akun, cari username lawan chat, mulai mengobrol.

## Catatan keamanan

- Auth di aplikasi ini bersifat kustom (bukan Supabase Auth), supaya bisa
  login dengan username dan tanpa OTP. Akibatnya, aturan akses (RLS)
  di SQL ini memberi akses `anon` ke tabel dan bucket; yang melindungi
  konten adalah nama file UUID yang tidak bisa ditebak dan aturan di
  aplikasi. Jangan membagikan Anon Key ke publik dan jangan pernah
  memakai `service_role` key di aplikasi ini.
- File video di bucket `chat-videos` bersifat publik lewat URL-nya
  (seperti file "siapa pun yang punya link"). Siapa pun yang memegang
  link video bisa mengunduhnya.

## Teknologi

Satu file `index.html` (HTML + CSS + JS), Supabase JS v2 via CDN,
`build.js` untuk menyuntikkan env vars saat deploy.
Tidak ada framework. Deploy di Vercel sebagai situs statis.
