-- ============================================================
-- 院后健康 Houyuan Health — TEST file storage (Supabase), phase 2
-- Claude · 2026-12-03 · v1
-- ============================================================
-- What this does, in plain words:
--   Creates ONE private file box ("bucket") called
--   houyuan-test-files for the attachments the test site now
--   uploads (catch-up files, prescription and lab-report
--   attachments), and the rules for it:
--     * only signed-in testers can upload, open or delete files
--     * files are private: nobody without a sign-in can open them;
--       the site opens each file through a link that expires
--       after 5 minutes
--     * one file at most 10 MB; photos (JPG/PNG), PDF, Excel, CSV
--
-- How to use it (once):
--   Supabase → the "Houyuan" project → SQL Editor → New query →
--   paste this whole file → Run. Safe to run more than once.
--
-- Until this has been run, everything on the test site works
-- except attaching a file; trying to attach one shows a plain
-- message ("file storage is not set up yet").
--
-- ⚠ Same rule as the table rules (houyuan-schema.sql): this is
--   the TEST system — any signed-in tester can open any test
--   file, so the team can try everything together. SAMPLE FILES
--   ONLY. Real prescriptions, lab reports or anything from a real
--   patient or family member never go here (decision A2: real
--   data only in the production system in China).
-- ============================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'houyuan-test-files', 'houyuan-test-files', false, 10485760,
  array[
    'image/jpeg', 'image/png', 'application/pdf', 'text/csv',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
  ]
)
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Rules (storage.objects already has Row Level Security on).
drop policy if exists "houyuan test files: testers can upload" on storage.objects;
create policy "houyuan test files: testers can upload"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'houyuan-test-files');

drop policy if exists "houyuan test files: testers can open" on storage.objects;
create policy "houyuan test files: testers can open"
  on storage.objects for select to authenticated
  using (bucket_id = 'houyuan-test-files');

-- Delete: only the person who uploaded the file.
drop policy if exists "houyuan test files: uploader can delete" on storage.objects;
create policy "houyuan test files: uploader can delete"
  on storage.objects for delete to authenticated
  using (bucket_id = 'houyuan-test-files' and owner_id = (select auth.uid()::text));
