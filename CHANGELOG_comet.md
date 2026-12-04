# CHANGELOG_comet.md

Master copy: Google Drive > Jiang > Houyuan Team Workspace_comet > 0_Start Here > 0c_CHANGELOG_comet.

- **2026-12-04 · Claude** — Privacy fix B: replaced the Patient Zero example (based on a real person) with the fictional sample client 方示范 Fang Shifan (示例数据 / sample data) on the test site, the view-only root site and the prototype sources/bundles; internal id `patient-zero` and all care-item / action keys kept so saved test rows still match. Branch only — PR for Helen's review, not merged. _(Where: GitHub branch `fix/sample-client-fang-shifan`)_
- **2026-12-03 · Claude** — Test site phase 2: evening check-in (Today + patient app, one record), staff entry / replies / team forms, medications (list, daily dose ticks, labs) and catch-up file upload (Supabase Storage, private bucket `houyuan-test-files` — run `houyuan-storage_comet.sql` once) wired to the test database; view-only wording replaced; fixed a phase-1 re-render loop on Today. Muse's code unchanged; reference site untouched. _(Where: GitHub `test/` + Drive · 6_Inbox from Claude)_
- **2026-12-01 · Claude** — Prototype v1.1: removed the last 3 '90-day close-out (结案)' lines (now 90-day cycle report, no end date). Online page and 1a file updated; checked in a browser with no errors. _(Where: Drive · 1_Prototype + Claude online page)_
- **2026-12-01 · Claude** — Copied current files into folders 2 and 3 (DEV-002 v2.2 docx/pdf, developer package, tech documentation, sitemap, code zip, finance decision, data structure, database diagram, pricing). Moved Claude's old DEV-002 drafts v1.9–v2.1 to 9_Archive. Originals in 0-Final Files / Handover files untouched. _(Where: Drive · folders 2, 3, 9)_
- **2026-12-01 · Claude** — Checked DEV-002 v2.2: lifelong care is consistent. Conflict found: physicians have no login (tasks 7, 10), but task 11 says only the physician role can write prescriptions. Added to DECISIONS E1. _(Where: Drive · 0b_DECISIONS)_
- **2026-12-01 · Claude** — Set up Houyuan Team Workspace_comet: numbered folders, how-to guide, decisions list, this change log, message to Muse. Found that GitHub (Nov 26) lacks Claude's Nov 27 changes and conflicts with decisions B1 and E1. _(Where: Drive · 0_Start Here)_
- **2026-11-30 · Muse** — 开发工程师资料包（按工作流程编号）_MUSE.zip updated _(Where: Drive · 0-Final Files)_
- **2026-11-29 · Muse** — YH-PLAT-DEV-002 v2.2 (names Houyuan Health Website_Claude_comet as layout reference) _(Where: Drive · 0-Final Files)_
- **2026-11-27 · Claude** — Houyuan Health Website_Claude_comet: My home per role, physician consultation, alerts, client journey, progress tiles, lifelong care (no end date), video upload approval, 中文/双语 switch, _comet downloads. NOT yet in GitHub. _(Where: Claude online page + .html file)_
- **2026-11-27 · Claude** — YH-PLAT-DEV-002 v1.9 → v2.1 _comet drafts _(Where: Drive · 0-Final Files)_
- **2026-11-26 · Muse** — Handover downloads corrected to match current documents _(Where: GitHub (58256a4))_
- **2026-11-25 · Muse** — Catch-up entries page (补录中心), MDT roles, language switch, closable instructions _(Where: GitHub (0e9d0b1))_
- **2026-11-25 · Muse** — Prototype code and GitHub Pages site first added _(Where: GitHub (3917d60))_
