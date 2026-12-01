-- h0p3 Documents: make the Documents tab founder only.
-- Run once in Supabase: SQL Editor > New query > paste all of this > Run.
-- After this, only the founder (profiles.is_admin = true) can see, open,
-- download, add, change or delete any record in the documents table or any
-- file in the h0p3-documents bucket. Vacancies and other tabs are unchanged.

create or replace function public.h0p3_is_founder()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin)
$$;
grant execute on function public.h0p3_is_founder() to anon, authenticated;

-- Documents table: founder only. RESTRICTIVE, so it narrows any existing policies.
drop policy if exists "Only founder can use documents" on public.documents;
create policy "Only founder can use documents" on public.documents
  as restrictive for all to public
  using (public.h0p3_is_founder())
  with check (public.h0p3_is_founder());

-- Files in the h0p3-documents bucket: founder only.
drop policy if exists "Only founder can open documents files" on storage.objects;
create policy "Only founder can open documents files" on storage.objects
  as restrictive for all to public
  using (bucket_id <> 'h0p3-documents' or public.h0p3_is_founder())
  with check (bucket_id <> 'h0p3-documents' or public.h0p3_is_founder());
