-- h0p3 Documents: stop the same person joining twice.
-- Run once in Supabase: SQL Editor > New query > paste all of this > Run.
-- A person cannot be added twice with the same email address,
-- or with the same phone number (+27 and 0 versions count as the same number).
-- This applies to the public team form and to the founder's Add person form.

create unique index if not exists people_unique_email
  on public.people (lower(btrim(email)))
  where email is not null and btrim(email) <> '';

create unique index if not exists people_unique_phone
  on public.people (right(regexp_replace(phone, '\D', '', 'g'), 9))
  where phone is not null and length(regexp_replace(phone, '\D', '', 'g')) >= 9;
