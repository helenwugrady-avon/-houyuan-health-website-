-- ============================================================
-- 院后健康 Houyuan Health — TEST database setup (Supabase)
-- ============================================================
-- What this file does, in plain words:
--   It creates the three tables the TEST website needs —
--     * profiles : one row for each tester (name, phone, role)
--     * patients : the patient list — this file seeds it with the
--                  SAME 14 sample patients the website already
--                  shows (P001–P014, same statuses, so the
--                  dashboard still reads Red 2 / Amber 6 / Green 6)
--     * entries  : everything testers save while trying the site —
--                  Today checklist ticks, Log-my-day entries and
--                  catch-up entries, each as one row with the
--                  details kept in a flexible "payload" bag (jsonb)
--   and it turns on Row Level Security (RLS), the database's own
--   lock, with the rules listed under each table.
--
-- How to use it (do this once):
--   1. Open https://supabase.com and sign in.
--   2. Open the "houyuan" project.
--   3. On the left, open "SQL Editor" -> "New query".
--   4. Paste this whole file in and press "Run".
--   It is safe to run more than once — existing tables and rows
--   are left alone (the seed patients are only added if missing).
--
-- ⚠ IMPORTANT — this is a TEST system with SAMPLE data only.
--   The rules below deliberately let ANY signed-in tester read
--   and write EVERYTHING, so the team can learn how the site
--   behaves together. That is fine for sample data and learning.
--   It is NOT safe for real patient data. Real patient data only
--   ever goes into the later production system, built under
--   HIPAA compliance (US) / the China rules (China), with
--   per-role, need-to-know database rules.
-- ============================================================

-- Needed for generating unique ids for new rows.
create extension if not exists "pgcrypto";

-- ------------------------------------------------------------
-- profiles: one row per tester, created automatically when a
-- person first signs up (see the trigger at the bottom). The
-- website fills in display_name, phone and role at registration.
--   role = the tester's post, one of the site's MDT role keys:
--          lead, sales, clerk, manager, dietitian, exercise,
--          counselor, aide, physician, family, patient
-- ------------------------------------------------------------
create table if not exists public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '',   -- the tester's name
  phone        text,                        -- the phone number they signed up with
  role         text not null default '',   -- their MDT role key (see above)
  created_at   timestamptz not null default now()
);

-- ------------------------------------------------------------
-- patients: the patient list. One row per patient.
--   id     = the short code the site shows (P001 … P014)
--   status = 绿 (green) / 黄 (amber) / 红 (red)
--   measures = all the body / lab numbers as one jsonb bag,
--              with the same field names the website uses
--              (weightKg, hba1cPct, systolic, …)
-- ------------------------------------------------------------
create table if not exists public.patients (
  id           text primary key,
  sex          text not null default '',
  age          integer not null default 0,
  source       text not null default '',   -- 医生转诊 / 小程序 / 社区筛查
  stage        text not null default '',   -- e.g. 第24周
  follow_up    date,
  goal         text not null default '',   -- 维持 / 减重 / 增肌
  status       text not null default '',   -- 绿 / 黄 / 红
  checkin_days integer not null default 0, -- check-ins in the last 7 days
  measures     jsonb not null default '{}'::jsonb,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

-- ------------------------------------------------------------
-- entries: one row per thing a tester saves.
--   kind       = 'today_tick' (a Today checklist item ticked)
--              | 'log_day'    (a Log-my-day entry)
--              | 'catchup'    (a catch-up entry)
--                (kept as free text so new kinds can be added
--                 later without changing the table)
--   patient_id = the patient code (P001 …), or NULL when the
--                entry is not about one of the listed patients —
--                e.g. Today ticks are for the sample client (id patient-zero, 方示范 / Fang Shifan) and
--                catch-up entries may have no patient picked;
--                the label the tester saw is kept in payload.
--                (Plain text on purpose, no foreign key, so
--                 those rows are allowed.)
--   entry_date = the date the entry BELONGS to (a catch-up entry
--                can belong to a past date)
--   payload    = the details as a jsonb bag, e.g.
--                today_tick: {"item":"breakfast","done":true}
--                log_day:    {"meals":"…","minutes":{…},"sleepHours":6.7,…}
--                catchup:    {"type":"lab","note":"…","patientLabel":"P003",…}
--   entered_by / entered_by_name = who saved it (every entry
--                records who did it)
-- ------------------------------------------------------------
create table if not exists public.entries (
  id              uuid primary key default gen_random_uuid(),
  patient_id      text,
  kind            text not null,
  entry_date      date not null default current_date,
  payload         jsonb not null default '{}'::jsonb,
  entered_by      uuid references auth.users (id) on delete set null,
  entered_by_name text not null default '',
  created_at      timestamptz not null default now()
);

create index if not exists entries_kind_idx on public.entries (kind);
create index if not exists entries_patient_idx on public.entries (patient_id);
create index if not exists entries_date_idx on public.entries (entry_date);

-- ------------------------------------------------------------
-- Turn the locks on.
-- ------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.patients enable row level security;
alter table public.entries  enable row level security;

-- ------------------------------------------------------------
-- profiles rules: a person can see and change only their own row.
-- ------------------------------------------------------------
drop policy if exists "profiles: read own" on public.profiles;
create policy "profiles: read own"
  on public.profiles for select
  using (auth.uid() = id);

drop policy if exists "profiles: insert own" on public.profiles;
create policy "profiles: insert own"
  on public.profiles for insert
  with check (auth.uid() = id);

drop policy if exists "profiles: update own" on public.profiles;
create policy "profiles: update own"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- ------------------------------------------------------------
-- patients rules — TEST system: any signed-in tester can read
-- and change the (sample) patient list, so the team can try
-- everything together. Sample data only — see the warning at
-- the top of this file.
-- ------------------------------------------------------------
drop policy if exists "patients: testers can read" on public.patients;
create policy "patients: testers can read"
  on public.patients for select
  using (auth.uid() is not null);

drop policy if exists "patients: testers can write" on public.patients;
create policy "patients: testers can write"
  on public.patients for insert
  with check (auth.uid() is not null);

drop policy if exists "patients: testers can update" on public.patients;
create policy "patients: testers can update"
  on public.patients for update
  using (auth.uid() is not null)
  with check (auth.uid() is not null);

drop policy if exists "patients: testers can delete" on public.patients;
create policy "patients: testers can delete"
  on public.patients for delete
  using (auth.uid() is not null);

-- ------------------------------------------------------------
-- entries rules — TEST system: any signed-in tester can read
-- and write entries (that is the point of the shared test
-- database: the team sees each other's test entries).
-- Sample data only — see the warning at the top of this file.
-- ------------------------------------------------------------
drop policy if exists "entries: testers can read" on public.entries;
create policy "entries: testers can read"
  on public.entries for select
  using (auth.uid() is not null);

drop policy if exists "entries: testers can write" on public.entries;
create policy "entries: testers can write"
  on public.entries for insert
  with check (auth.uid() is not null);

drop policy if exists "entries: testers can update" on public.entries;
create policy "entries: testers can update"
  on public.entries for update
  using (auth.uid() is not null)
  with check (auth.uid() is not null);

drop policy if exists "entries: testers can delete" on public.entries;
create policy "entries: testers can delete"
  on public.entries for delete
  using (auth.uid() is not null);

-- ------------------------------------------------------------
-- Housekeeping: keep updated_at honest, and give every new
-- account its profile row automatically when they sign up.
-- ------------------------------------------------------------
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists patients_touch_updated_at on public.patients;
create trigger patients_touch_updated_at
  before update on public.patients
  for each row execute function public.touch_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, phone)
  values (new.id, new.phone)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ------------------------------------------------------------
-- Seed: the same 14 sample patients the website already shows
-- (extracted from the site itself, so ids, names of fields,
-- statuses and numbers match exactly — the dashboard keeps
-- reading Red 2 / Amber 6 / Green 6).
-- "on conflict do nothing": re-running this file never
-- duplicates them and never overwrites a tester's edits.
-- ------------------------------------------------------------
insert into public.patients (id, sex, age, source, stage, follow_up, goal, status, checkin_days, measures)
values
  ('P001', '女', 42, '医生转诊', '第24周', '2026-11-20', '维持', '绿', 6, '{"weightKg":74.2,"bodyFatPct":34.7,"visceralFat":9,"skeletalMuscleKg":24.3,"waistCm":88,"bmrKcal":1372,"overallScore":72,"autonomicBalance":69,"hba1cPct":5.5,"fastingGlucose":5.8,"ldl":3.8,"triglycerides":2.5,"systolic":140,"diastolic":79,"gripKg":28,"walk6m":542,"fmsTotal":15,"phq9":7,"gad7":5,"psqi":6}'::jsonb),
  ('P002', '女', 38, '小程序', '第24周', '2026-11-18', '维持', '黄', 5, '{"bodyFatPct":32.1,"visceralFat":7,"skeletalMuscleKg":23.1,"waistCm":82,"bmrKcal":1320,"overallScore":70,"autonomicBalance":66,"fastingGlucose":6,"ldl":3.5,"triglycerides":2.1,"gripKg":26,"walk6m":530,"fmsTotal":14,"phq9":6,"gad7":4,"psqi":6,"weightKg":68.4,"hba1cPct":5.9,"systolic":138,"diastolic":82}'::jsonb),
  ('P003', '女', 51, '医生转诊', '第12周', '2026-11-17', '减重', '黄', 3, '{"bodyFatPct":38.2,"visceralFat":11,"skeletalMuscleKg":25,"waistCm":94,"bmrKcal":1410,"overallScore":64,"autonomicBalance":61,"fastingGlucose":6.3,"ldl":4,"triglycerides":2.9,"gripKg":24,"walk6m":498,"fmsTotal":13,"phq9":8,"gad7":6,"psqi":8,"weightKg":81.5,"hba1cPct":6.1,"systolic":145,"diastolic":88}'::jsonb),
  ('P004', '男', 45, '小程序', '第24周', '2026-11-19', '维持', '绿', 6, '{"bodyFatPct":27.4,"visceralFat":10,"skeletalMuscleKg":30.2,"waistCm":92,"bmrKcal":1650,"overallScore":74,"autonomicBalance":70,"fastingGlucose":5.9,"ldl":3.6,"triglycerides":2.2,"gripKg":36,"walk6m":560,"fmsTotal":16,"phq9":5,"gad7":3,"psqi":5,"weightKg":82.1,"hba1cPct":5.7,"systolic":135,"diastolic":80}'::jsonb),
  ('P005', '男', 47, '医生转诊', '第12周', '2026-11-15', '减重', '红', 2, '{"bodyFatPct":30.8,"visceralFat":13,"skeletalMuscleKg":31.5,"waistCm":101,"bmrKcal":1720,"overallScore":61,"autonomicBalance":58,"fastingGlucose":6.9,"ldl":4.3,"triglycerides":3.4,"gripKg":34,"walk6m":487,"fmsTotal":12,"phq9":10,"gad7":7,"psqi":8,"weightKg":89.3,"hba1cPct":6.4,"systolic":152,"diastolic":92}'::jsonb),
  ('P006', '男', 52, '社区筛查', '第12周', '2026-11-16', '减重', '黄', 4, '{"bodyFatPct":31.5,"visceralFat":14,"skeletalMuscleKg":32,"waistCm":104,"bmrKcal":1745,"overallScore":62,"autonomicBalance":60,"fastingGlucose":6.6,"ldl":4.2,"triglycerides":3.1,"gripKg":33,"walk6m":476,"fmsTotal":12,"phq9":8,"gad7":6,"psqi":7,"weightKg":92.7,"hba1cPct":6.2,"systolic":148,"diastolic":90}'::jsonb),
  ('P007', '女', 35, '小程序', '第24周', '2026-11-21', '维持', '绿', 7, '{"bodyFatPct":29.6,"visceralFat":6,"skeletalMuscleKg":22.4,"waistCm":78,"bmrKcal":1290,"overallScore":78,"autonomicBalance":74,"fastingGlucose":5.5,"ldl":3.1,"triglycerides":1.6,"gripKg":27,"walk6m":575,"fmsTotal":17,"phq9":4,"gad7":3,"psqi":5,"weightKg":63.8,"hba1cPct":5.4,"systolic":128,"diastolic":78}'::jsonb),
  ('P008', '男', 58, '社区筛查', '第24周', '2026-11-20', '维持', '绿', 6, '{"bodyFatPct":28.9,"visceralFat":12,"skeletalMuscleKg":29.8,"waistCm":97,"bmrKcal":1620,"overallScore":68,"autonomicBalance":64,"fastingGlucose":6,"ldl":3.9,"triglycerides":2.6,"gripKg":32,"walk6m":512,"fmsTotal":14,"phq9":6,"gad7":4,"psqi":7,"weightKg":85.6,"hba1cPct":5.8,"systolic":139,"diastolic":84}'::jsonb),
  ('P009', '女', 44, '医生转诊', '第12周', '2026-11-18', '减重', '黄', 5, '{"bodyFatPct":35.8,"visceralFat":10,"skeletalMuscleKg":24.8,"waistCm":90,"bmrKcal":1395,"overallScore":66,"autonomicBalance":63,"fastingGlucose":6.2,"ldl":3.9,"triglycerides":2.7,"gripKg":25,"walk6m":505,"fmsTotal":13,"phq9":7,"gad7":5,"psqi":7,"weightKg":76.9,"hba1cPct":6,"systolic":142,"diastolic":86}'::jsonb),
  ('P010', '男', 49, '小程序', '第24周', '2026-11-19', '维持', '黄', 4, '{"bodyFatPct":29.7,"visceralFat":13,"skeletalMuscleKg":31,"waistCm":100,"bmrKcal":1705,"overallScore":63,"autonomicBalance":59,"fastingGlucose":6.7,"ldl":4.4,"triglycerides":3.3,"gripKg":35,"walk6m":490,"fmsTotal":13,"phq9":9,"gad7":6,"psqi":8,"weightKg":88.2,"hba1cPct":6.3,"systolic":150,"diastolic":91}'::jsonb),
  ('P011', '女', 40, '小程序', '第24周', '2026-11-21', '维持', '绿', 6, '{"bodyFatPct":31.2,"visceralFat":7,"skeletalMuscleKg":23.6,"waistCm":81,"bmrKcal":1335,"overallScore":73,"autonomicBalance":69,"fastingGlucose":5.7,"ldl":3.4,"triglycerides":1.9,"gripKg":27,"walk6m":548,"fmsTotal":16,"phq9":5,"gad7":4,"psqi":9,"weightKg":66.5,"hba1cPct":5.6,"systolic":131,"diastolic":79}'::jsonb),
  ('P012', '男', 55, '医生转诊', '第12周', '2026-11-14', '减重', '红', 1, '{"bodyFatPct":32.6,"visceralFat":15,"skeletalMuscleKg":32.4,"waistCm":107,"bmrKcal":1760,"overallScore":58,"autonomicBalance":55,"fastingGlucose":7.4,"ldl":4.6,"triglycerides":3.8,"gripKg":31,"walk6m":462,"fmsTotal":11,"phq9":9,"gad7":8,"psqi":9,"weightKg":94.8,"hba1cPct":6.8,"systolic":158,"diastolic":96}'::jsonb),
  ('P013', '女', 37, '小程序', '第24周', '2026-11-20', '维持', '绿', 7, '{"bodyFatPct":30.1,"visceralFat":6,"skeletalMuscleKg":22.9,"waistCm":79,"bmrKcal":1305,"overallScore":76,"autonomicBalance":72,"fastingGlucose":5.6,"ldl":3.2,"triglycerides":1.7,"gripKg":26,"walk6m":566,"fmsTotal":17,"phq9":4,"gad7":3,"psqi":5,"weightKg":64.2,"hba1cPct":5.5,"systolic":129,"diastolic":77}'::jsonb),
  ('P014', '男', 61, '社区筛查', '第12周', '2026-11-17', '减重', '黄', 3, '{"bodyFatPct":30.2,"visceralFat":14,"skeletalMuscleKg":30.6,"waistCm":102,"bmrKcal":1680,"overallScore":60,"autonomicBalance":57,"fastingGlucose":7,"ldl":4.5,"triglycerides":3.5,"gripKg":30,"walk6m":455,"fmsTotal":11,"phq9":10,"gad7":7,"psqi":8,"weightKg":90.4,"hba1cPct":6.5,"systolic":151,"diastolic":93}'::jsonb)
on conflict (id) do nothing;

-- Done. After running this, testers can register on the website,
-- and their Today ticks, Log-my-day entries and catch-up entries
-- will save here, shared with the whole test team.
