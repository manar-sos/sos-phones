-- SOS Phones : reattach Mailed to the site.  Safe to re-run.
--
-- Run this whenever the Mailed table has been dropped and created again.
-- Dropping a table also drops its read policy, its grants and its indexes. The
-- functions survive, so nothing errors: with row level security on and no read
-- policy, the site simply sees an empty table.
--
-- To replace the rows without losing any of this, empty the table instead:
--   truncate public."Mailed";
begin;

alter table public."Mailed" enable row level security;

drop policy if exists mailed_read on public."Mailed";
create policy mailed_read on public."Mailed" for select to anon, authenticated using (true);

-- Supabase grants everything on a new table; the site only ever reads this one
revoke all    on public."Mailed" from anon, authenticated;
grant  select on public."Mailed" to   anon, authenticated;

create index if not exists mailed_folio_idx         on public."Mailed" (public.folio_norm("FOLIO"));
create index if not exists mailed_folio_date_idx    on public."Mailed" (public.folio_norm("FOLIO"), "Date");
create index if not exists mailed_date_col_idx      on public."Mailed" ("Date");
create index if not exists mailed_vendor_only_idx   on public."Mailed" (btrim("Vendor"));
create index if not exists mailed_distress_only_idx on public."Mailed" (btrim("Distress"));

commit;

analyze public."Mailed";
