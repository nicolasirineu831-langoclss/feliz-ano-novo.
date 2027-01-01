-- Execute este SQL no Supabase > SQL Editor.
create table if not exists public.site_settings (
  id integer primary key check (id = 1),
  content jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.site_settings enable row level security;

drop policy if exists "Public can read site settings" on public.site_settings;
create policy "Public can read site settings"
on public.site_settings for select to anon, authenticated using (true);

drop policy if exists "Authenticated admin can update site settings" on public.site_settings;
create policy "Authenticated admin can update site settings"
on public.site_settings for all to authenticated
using (true) with check (true);

insert into public.site_settings (id, content)
values (1, '{"kicker":"Uma nova história começa","title":"Feliz\\nAno Novo!","year":"2027","message":"Que este novo ano chegue trazendo paz, saúde, amor e muitos motivos para sorrir. Que não faltem coragem para recomeçar, força para superar os desafios e oportunidades para realizar sonhos.","wish":"Que seja um ano incrível para todos nós!","footer":"Com carinho, boas energias e esperança ✨","bg1":"#29200d","bg2":"#05060a","gold":"#e9bd55","text":"#ffffff","font":"Georgia","image":"","effects":true,"glow":18}'::jsonb)
on conflict (id) do nothing;

-- Bucket público para as imagens usadas na página.
insert into storage.buckets (id, name, public)
values ('site-media', 'site-media', true)
on conflict (id) do update set public = true;

drop policy if exists "Public can view site media" on storage.objects;
create policy "Public can view site media"
on storage.objects for select to anon, authenticated
using (bucket_id = 'site-media');

drop policy if exists "Authenticated admin can upload site media" on storage.objects;
create policy "Authenticated admin can upload site media"
on storage.objects for insert to authenticated
with check (bucket_id = 'site-media');

drop policy if exists "Authenticated admin can update site media" on storage.objects;
create policy "Authenticated admin can update site media"
on storage.objects for update to authenticated
using (bucket_id = 'site-media') with check (bucket_id = 'site-media');
