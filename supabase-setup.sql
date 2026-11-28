-- ============================================================
-- ChatOri — setup Supabase
-- Jalankan file ini di Supabase Dashboard → SQL Editor → New query
-- (sekali saja, untuk proyek baru)
-- ============================================================

-- ---------- tabel users ----------
-- Auth kustom tanpa OTP: email @gmail.com + username + password.
-- Password TIDAK disimpan apa adanya, hanya hash SHA-256(salt+password).
create table if not exists public.users (
  id uuid primary key default gen_random_uuid(),
  email text not null unique,
  username text not null unique,
  password_hash text not null,
  salt text not null,
  created_at timestamptz not null default now(),
  constraint email_harus_gmail check (email ilike '%@gmail.com')
);
create index if not exists users_username_idx on public.users (username);
create index if not exists users_email_idx on public.users (email);

-- ---------- tabel messages ----------
-- Riwayat chat permanen. Hapus hanya menyembunyikan untuk user itu
-- sendiri (deleted_by berisi id user yang menghapus); pesan tetap ada
-- untuk lawan chat sampai dia juga menghapusnya.
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.users(id),
  receiver_id uuid not null references public.users(id),
  body text,
  file_path text,
  file_name text,
  file_size bigint,
  file_hash text,
  file_type text,
  created_at timestamptz not null default now(),
  deleted_by uuid[] not null default '{}'
);
create index if not exists messages_participants_idx
  on public.messages (sender_id, receiver_id, created_at desc);

-- Realtime: pesan baru muncul otomatis di aplikasi
alter publication supabase_realtime add table public.messages;

-- ---------- RLS (Row Level Security) ----------
-- Auth aplikasi ini kustom (bukan Supabase Auth), jadi akses diberikan
-- ke peran anon. Yang melindungi konten adalah nama file UUID yang
-- tidak bisa ditebak dan aturan di aplikasi. JANGAN bagikan Anon Key
-- ke publik, dan JANGAN PERNAH memakai service_role key di aplikasi.
alter table public.users enable row level security;
alter table public.messages enable row level security;

create policy "anon bisa baca users"
  on public.users for select to anon using (true);
create policy "anon bisa daftar users"
  on public.users for insert to anon with check (true);
create policy "anon bisa baca messages"
  on public.messages for select to anon using (true);
create policy "anon bisa kirim messages"
  on public.messages for insert to anon with check (true);
create policy "anon bisa ubah messages (hapus untuk diri sendiri)"
  on public.messages for update to anon using (true) with check (true);

-- ---------- Storage bucket untuk video ----------
-- Bucket PUBLIK: file bisa diakses lewat URL-nya (streaming & unduh).
-- Nama file memakai UUID sehingga link tidak bisa ditebak.
-- Video disimpan byte demi byte, TANPA konversi — kualitas 100% original.
insert into storage.buckets (id, name, public)
values ('chat-videos', 'chat-videos', true)
on conflict (id) do nothing;

create policy "anon bisa upload video"
  on storage.objects for insert to anon
  with check (bucket_id = 'chat-videos');
create policy "anon bisa baca video"
  on storage.objects for select to anon
  using (bucket_id = 'chat-videos');
