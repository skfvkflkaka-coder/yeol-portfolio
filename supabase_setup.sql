-- YEOL portfolio: Supabase SQL Editor에서 전체 실행하세요.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;

create table if not exists public.site_settings (
  id text primary key check (id = 'main'),
  data jsonb not null,
  updated_at timestamptz not null default now()
);

insert into public.site_settings (id, data) values ('main', '{
  "homeKicker":"WELCOME TO MY WORLD",
  "homeTitle":"Hello,\nI''m YEOL.",
  "homeDescription":"안녕하세요, 일러스트레이터 열입니다.\n그림으로 취향과 이야기를 수집하고, 저만의 시선으로 표현합니다.",
  "homeFooterLeft":"ILLUSTRATION & VISUAL STORIES",
  "homeFooterRight":"SCROLL NOT REQUIRED ↓",
  "contactKicker":"HAVE A NICE DAY",
  "contactTitle":"Let''s talk.",
  "twitter":"YOUR_ID",
  "instagram":"YOUR_ID",
  "email":"your@email.com"
}'::jsonb) on conflict (id) do nothing;

create table if not exists public.categories (
  name text primary key,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);
insert into public.categories (name, sort_order) values
 ('ILLUSTRATION',0),('CHARACTER',1),('ETC.',2)
on conflict (name) do nothing;

create table if not exists public.works (
  id uuid primary key default gen_random_uuid(),
  category text not null references public.categories(name) on update cascade on delete restrict,
  image_path text not null,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
alter table public.site_settings enable row level security;
alter table public.categories enable row level security;
alter table public.works enable row level security;

drop policy if exists "admins can read own admin row" on public.admin_users;
create policy "admins can read own admin row" on public.admin_users for select to authenticated using (user_id = auth.uid());

drop policy if exists "public can read site settings" on public.site_settings;
create policy "public can read site settings" on public.site_settings for select to anon, authenticated using (true);
drop policy if exists "admins can write site settings" on public.site_settings;
create policy "admins can write site settings" on public.site_settings for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "public can read categories" on public.categories;
create policy "public can read categories" on public.categories for select to anon, authenticated using (true);
drop policy if exists "admins can manage categories" on public.categories;
create policy "admins can manage categories" on public.categories for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "public can read works" on public.works;
create policy "public can read works" on public.works for select to anon, authenticated using (true);
drop policy if exists "admins can manage works" on public.works;
create policy "admins can manage works" on public.works for all to authenticated using (public.is_admin()) with check (public.is_admin());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('portfolio-images','portfolio-images',true,20971520,array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update set public=true, file_size_limit=20971520, allowed_mime_types=array['image/jpeg','image/png','image/webp','image/gif'];

drop policy if exists "public can view portfolio images" on storage.objects;
create policy "public can view portfolio images" on storage.objects for select to anon, authenticated using (bucket_id = 'portfolio-images');
drop policy if exists "admins can upload portfolio images" on storage.objects;
create policy "admins can upload portfolio images" on storage.objects for insert to authenticated with check (bucket_id = 'portfolio-images' and public.is_admin());
drop policy if exists "admins can update portfolio images" on storage.objects;
create policy "admins can update portfolio images" on storage.objects for update to authenticated using (bucket_id = 'portfolio-images' and public.is_admin()) with check (bucket_id = 'portfolio-images' and public.is_admin());
drop policy if exists "admins can delete portfolio images" on storage.objects;
create policy "admins can delete portfolio images" on storage.objects for delete to authenticated using (bucket_id = 'portfolio-images' and public.is_admin());

-- 관리자 계정을 Supabase Authentication > Users에서 먼저 생성한 뒤,
-- 아래 YOUR_ADMIN_EMAIL을 실제 관리자 이메일로 바꾸어 실행하세요.
-- insert into public.admin_users (user_id)
-- select id from auth.users where email = 'YOUR_ADMIN_EMAIL'
-- on conflict (user_id) do nothing;

-- Supabase Data API 접근 권한 (실제 쓰기 가능 여부는 위 RLS 정책으로 제한됩니다.)
grant usage on schema public to anon, authenticated;
grant select on public.site_settings, public.categories, public.works to anon, authenticated;
grant insert, update, delete on public.site_settings, public.categories, public.works to authenticated;
grant select on public.admin_users to authenticated;
