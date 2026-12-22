-- Run once on an existing project (after restrict_access.sql): adds site photos

-- site photos (stored in the database, one row per photo)
create table if not exists public.document_photos(
  id uuid primary key default gen_random_uuid(),
  document_id uuid not null references public.documents(id) on delete cascade,
  pos int not null default 0,
  cap text default '',
  img text not null,            -- compressed JPEG as a data URL
  created_at timestamptz default now());
create index if not exists document_photos_doc_idx on public.document_photos (document_id, pos);
alter table public.document_photos enable row level security;
-- a photo is accessible exactly when its document is accessible (documents policies apply inside the subquery)
drop policy if exists "photos read" on public.document_photos;
drop policy if exists "photos insert" on public.document_photos;
drop policy if exists "photos update" on public.document_photos;
drop policy if exists "photos delete" on public.document_photos;
create policy "photos read" on public.document_photos for select to authenticated using (exists (select 1 from public.documents d where d.id=document_id));
create policy "photos insert" on public.document_photos for insert to authenticated with check (exists (select 1 from public.documents d where d.id=document_id));
create policy "photos update" on public.document_photos for update to authenticated using (exists (select 1 from public.documents d where d.id=document_id)) with check (exists (select 1 from public.documents d where d.id=document_id));
create policy "photos delete" on public.document_photos for delete to authenticated using (exists (select 1 from public.documents d where d.id=document_id));
