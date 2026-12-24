-- Sayaç Rota: multi-user data model
-- Run this whole file in Supabase SQL Editor. It is safe to run more than once.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique check (username = lower(username) and username ~ '^[a-z0-9_.-]{3,24}$'),
  display_name text not null default '',
  avatar_path text,
  role text not null default 'user' check (role in ('user','admin')),
  show_online boolean not null default false,
  last_seen_at timestamptz,
  preferred_map text not null default 'osm' check (preferred_map in ('osm','google','yandex')),
  created_at timestamptz not null default now()
);

create table if not exists public.private_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  recovery_email text not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.route_files (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  name text not null,
  work_date date not null,
  source_name text,
  source_photo_path text,
  address_count integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.work_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  work_date date not null,
  start_at timestamptz,
  end_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, work_date),
  check (end_at is null or start_at is not null)
);
create index if not exists work_sessions_user_date_idx on public.work_sessions(user_id, work_date desc);

create table if not exists public.addresses (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  route_file_id uuid references public.route_files(id) on delete set null,
  neighborhood text not null default '',
  address_text text not null,
  meter_no text,
  latitude double precision,
  longitude double precision,
  status text not null default 'Bekliyor',
  visit_started_at timestamptz,
  visit_ended_at timestamptz,
  notes text not null default '',
  work_date date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((latitude is null and longitude is null) or (latitude between -90 and 90 and longitude between -180 and 180))
);

create table if not exists public.address_shares (
  id uuid primary key default gen_random_uuid(),
  address_id uuid not null references public.addresses(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  shared_with_user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(address_id, shared_with_user_id),
  check (owner_id <> shared_with_user_id)
);

create table if not exists public.address_notes (
  id uuid primary key default gen_random_uuid(),
  address_id uuid not null references public.addresses(id) on delete cascade,
  author_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  body text not null default '',
  photo_path text,
  created_at timestamptz not null default now(),
  check (length(body) > 0 or photo_path is not null)
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  recipient_id uuid not null references auth.users(id) on delete cascade,
  body text not null,
  created_at timestamptz not null default now(),
  read_at timestamptz,
  check (sender_id <> recipient_id),
  check (length(trim(body)) between 1 and 5000)
);

create index if not exists addresses_owner_date_idx on public.addresses(owner_id, work_date);
create index if not exists addresses_route_file_idx on public.addresses(route_file_id);
create index if not exists address_shares_user_idx on public.address_shares(shared_with_user_id);
create index if not exists address_notes_address_created_idx on public.address_notes(address_id, created_at desc);
create index if not exists messages_participants_created_idx on public.messages(sender_id, recipient_id, created_at desc);
create index if not exists messages_recipient_created_idx on public.messages(recipient_id, created_at desc);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  );
$$;

create or replace function public.can_access_address(p_address_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select
    public.is_admin()
    or exists (
      select 1 from public.addresses a
      where a.id = p_address_id and a.owner_id = auth.uid()
    )
    or exists (
      select 1 from public.address_shares s
      where s.address_id = p_address_id and s.shared_with_user_id = auth.uid()
    );
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_username text;
  v_display_name text;
begin
  v_username := lower(trim(coalesce(new.raw_user_meta_data ->> 'username', '')));
  v_display_name := trim(coalesce(new.raw_user_meta_data ->> 'display_name', ''));
  if v_username = '' then
    v_username := 'user_' || substr(replace(new.id::text, '-', ''), 1, 12);
  end if;

  insert into public.profiles (id, username, display_name)
  values (new.id, v_username, coalesce(nullif(v_display_name, ''), v_username));

  insert into public.private_profiles (user_id, recovery_email)
  values (new.id, lower(new.email));

  return new;
end;
$$;

drop trigger if exists on_auth_user_created_sayac_rota on auth.users;
create trigger on_auth_user_created_sayac_rota
after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.private_profiles enable row level security;
alter table public.route_files enable row level security;
alter table public.work_sessions enable row level security;
alter table public.addresses enable row level security;
alter table public.address_shares enable row level security;
alter table public.address_notes enable row level security;
alter table public.messages enable row level security;

-- Profiles contain only work-facing fields; recovery emails are kept separately.
drop policy if exists "profiles readable by signed-in users" on public.profiles;
create policy "profiles readable by signed-in users"
on public.profiles for select to authenticated using (true);

drop policy if exists "users update own profile" on public.profiles;
create policy "users update own profile"
on public.profiles for update to authenticated
using (id = auth.uid() or public.is_admin())
with check (id = auth.uid() or public.is_admin());

drop policy if exists "users read own private profile or admin" on public.private_profiles;
create policy "users read own private profile or admin"
on public.private_profiles for select to authenticated
using (user_id = auth.uid() or public.is_admin());

drop policy if exists "users update own recovery email" on public.private_profiles;
create policy "users update own recovery email"
on public.private_profiles for update to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "route file owner or admin" on public.route_files;
create policy "route file owner or admin"
on public.route_files for all to authenticated
using (owner_id = auth.uid() or public.is_admin())
with check (owner_id = auth.uid() or public.is_admin());

drop policy if exists "work sessions owner or admin" on public.work_sessions;
create policy "work sessions owner or admin"
on public.work_sessions for all to authenticated
using (user_id = auth.uid() or public.is_admin())
with check (user_id = auth.uid() or public.is_admin());

drop policy if exists "address owner shared user or admin read" on public.addresses;
create policy "address owner shared user or admin read"
on public.addresses for select to authenticated
using (public.can_access_address(id));

drop policy if exists "address owner or admin insert" on public.addresses;
create policy "address owner or admin insert"
on public.addresses for insert to authenticated
with check (owner_id = auth.uid() or public.is_admin());

drop policy if exists "address owner or admin update" on public.addresses;
create policy "address owner or admin update"
on public.addresses for update to authenticated
using (owner_id = auth.uid() or public.is_admin())
with check (owner_id = auth.uid() or public.is_admin());

drop policy if exists "address owner or admin delete" on public.addresses;
create policy "address owner or admin delete"
on public.addresses for delete to authenticated
using (owner_id = auth.uid() or public.is_admin());

drop policy if exists "share owner or recipient read" on public.address_shares;
create policy "share owner or recipient read"
on public.address_shares for select to authenticated
using (owner_id = auth.uid() or shared_with_user_id = auth.uid() or public.is_admin());

drop policy if exists "address owner creates share" on public.address_shares;
create policy "address owner creates share"
on public.address_shares for insert to authenticated
with check (
  owner_id = auth.uid()
  and exists (select 1 from public.addresses a where a.id = address_id and a.owner_id = auth.uid())
);

drop policy if exists "address owner removes share" on public.address_shares;
create policy "address owner removes share"
on public.address_shares for delete to authenticated
using (owner_id = auth.uid() or public.is_admin());

drop policy if exists "notes readable to address collaborators" on public.address_notes;
create policy "notes readable to address collaborators"
on public.address_notes for select to authenticated
using (public.can_access_address(address_id));

drop policy if exists "collaborators add notes" on public.address_notes;
create policy "collaborators add notes"
on public.address_notes for insert to authenticated
with check (author_id = auth.uid() and public.can_access_address(address_id));

drop policy if exists "author edits own notes" on public.address_notes;
create policy "author edits own notes"
on public.address_notes for update to authenticated
using (author_id = auth.uid() or public.is_admin())
with check (author_id = auth.uid() or public.is_admin());

drop policy if exists "author deletes own notes" on public.address_notes;
create policy "author deletes own notes"
on public.address_notes for delete to authenticated
using (author_id = auth.uid() or public.is_admin());

drop policy if exists "message participants read" on public.messages;
create policy "message participants read"
on public.messages for select to authenticated
using (sender_id = auth.uid() or recipient_id = auth.uid() or public.is_admin());

drop policy if exists "sender sends own messages" on public.messages;
create policy "sender sends own messages"
on public.messages for insert to authenticated
with check (sender_id = auth.uid() and recipient_id <> auth.uid());

drop policy if exists "recipient marks message read" on public.messages;
create policy "recipient marks message read"
on public.messages for update to authenticated
using (recipient_id = auth.uid())
with check (recipient_id = auth.uid());

-- Remove anonymous access explicitly; authenticated access is granted below.
revoke all on public.profiles, public.private_profiles, public.route_files, public.work_sessions,
  public.addresses, public.address_shares, public.address_notes, public.messages from anon;
revoke all on function public.is_admin() from public, anon;
revoke all on function public.can_access_address(uuid) from public, anon;

-- Prevent normal users from changing role or email/account metadata via a broad update.
revoke all on public.profiles from anon;
grant select on public.profiles to authenticated;
grant update (username, display_name, avatar_path, show_online, last_seen_at, preferred_map) on public.profiles to authenticated;

revoke all on public.private_profiles from anon;
grant select, update (recovery_email, updated_at) on public.private_profiles to authenticated;

grant select, insert, update, delete on public.route_files to authenticated;
grant select, insert, update, delete on public.addresses to authenticated;
grant select, insert, delete on public.address_shares to authenticated;
grant select, insert, update, delete on public.address_notes to authenticated;
revoke update on public.messages from authenticated;
grant select, insert on public.messages to authenticated;
grant update (read_at) on public.messages to authenticated;
grant select, insert, update on public.work_sessions to authenticated;

grant execute on function public.is_admin() to authenticated;
grant execute on function public.can_access_address(uuid) to authenticated;

-- Private storage bucket for photos attached to an address/note.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('address-photos', 'address-photos', false, 10485760, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = false, file_size_limit = 10485760;

drop policy if exists "address photos read by owner collaborators or admin" on storage.objects;
create policy "address photos read by owner collaborators or admin"
on storage.objects for select to authenticated
using (
  bucket_id = 'address-photos'
  and public.can_access_address((storage.foldername(name))[2]::uuid)
);

drop policy if exists "users upload photos to accessible addresses" on storage.objects;
create policy "users upload photos to accessible addresses"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'address-photos'
  and (storage.foldername(name))[1] = auth.uid()::text
  and public.can_access_address((storage.foldername(name))[2]::uuid)
);

drop policy if exists "users update own address photos" on storage.objects;
create policy "users update own address photos"
on storage.objects for update to authenticated
using (bucket_id = 'address-photos' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'address-photos' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "users delete own address photos" on storage.objects;
create policy "users delete own address photos"
on storage.objects for delete to authenticated
using (bucket_id = 'address-photos' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));

-- Private source-photo bucket used for photos containing several addresses.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('route-uploads', 'route-uploads', false, 15728640, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = false, file_size_limit = 15728640;

drop policy if exists "route uploads owner read" on storage.objects;
create policy "route uploads owner read"
on storage.objects for select to authenticated
using (bucket_id = 'route-uploads' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));

drop policy if exists "route uploads owner insert" on storage.objects;
create policy "route uploads owner insert"
on storage.objects for insert to authenticated
with check (bucket_id = 'route-uploads' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "route uploads owner delete" on storage.objects;
create policy "route uploads owner delete"
on storage.objects for delete to authenticated
using (bucket_id = 'route-uploads' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));

-- Make direct messages available to Supabase Realtime, if not already published.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'messages'
     ) then
    execute 'alter publication supabase_realtime add table public.messages';
  end if;
end $$;
