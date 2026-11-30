-- h0p3 Documents: make CVs founder only.
-- Run once in Supabase: SQL Editor > New query > paste all of this > Run.
-- After this, only the founder (profiles.is_admin = true) can see, open,
-- download, change or delete CV records and CV files. Other documents are unchanged.

create or replace function public.h0p3_is_founder()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin)
$$;

create or replace function public.h0p3_is_cv_file(p_path text)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.documents d
    where d.storage_path = p_path and d.category ~* '^\s*cvs?\s*$'
  )
$$;

grant execute on function public.h0p3_is_founder() to anon, authenticated;
grant execute on function public.h0p3_is_cv_file(text) to anon, authenticated;

-- CV records in the documents table: founder only.
-- RESTRICTIVE, so it narrows whatever document policies already exist.
drop policy if exists "Only founder can use CVs" on public.documents;
create policy "Only founder can use CVs" on public.documents
  as restrictive for all to public
  using (coalesce(category,'') !~* '^\s*cvs?\s*$' or public.h0p3_is_founder())
  with check (coalesce(category,'') !~* '^\s*cvs?\s*$' or public.h0p3_is_founder());

-- CV files in the h0p3-documents bucket: founder only.
drop policy if exists "Only founder can open CV files" on storage.objects;
create policy "Only founder can open CV files" on storage.objects
  as restrictive for all to public
  using (bucket_id <> 'h0p3-documents' or public.h0p3_is_founder() or not public.h0p3_is_cv_file(name));
