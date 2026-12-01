# DECISIONS_comet.md

Master copy: Google Drive > Jiang > Houyuan Team Workspace_comet > 0_Start Here > 0b_DECISIONS_comet. Only Helen changes the decisions.

Houyuan Health Platform — Decisions / 平台决定清单
Owner: Helen Wu. Only Helen adds, changes or removes a decision here. Every tool (Muse, Claude, ChatGPT, China developers) reads this file (in 0_Start Here) before changing anything and must not undo a decision listed below. If a change seems to require breaking a rule, stop and ask Helen instead.


Last updated: 2026-12-01
A. Scope and data / 范围与数据
* A1. Stage 1 does not include medical diagnosis or treatment. 第一阶段不含医疗诊断和治疗。
* A2. Prototypes use sample data only. Real patient data stays in China and runs entirely on the China side (PIPL / DSL / CSL, MLPS 2.0 Level 3). 原型只用示例数据；真实数据只在中国境内。
* A3. Clients use the platform through a WeChat mini-program. Security is built into the prototype. 客户端为微信小程序；原型须包含安全设计。
* A4. The China team builds the real site. Our prototypes are reference blueprints, not the production system. 正式系统由中方团队开发，原型仅作参考。
B. Care model / 服务模式
* B1. Lifelong management — no fixed end date. There is no 90-day close-out (结案). Every 90 days a cycle review / cycle report (阶段复评 / 阶段报告) is done and the plan renews. 长期管理，不设结束时间；每 90 天阶段复评并续期，不再使用"90 天结案"。
* B2. Care content areas can be added at any time to fit each client's needs. 照护领域可按客户需要随时新增。
* B3. Specialist consultation covers whatever each client needs — all consultation types, multi-specialty. 多学科医师会诊，覆盖客户所需的各类专科。
* B4. Listed scales (e.g. PHQ-9) are examples only, not a fixed set. 量表（如 PHQ-9）仅为示例。
C. Roles and features / 角色与功能
* C1. Keep the physician role. 保留医师角色。 ⚠ Conflicts with DEV-002 v2.2 — see E1.
* C2. Keep the Prescriptions tab, reserved and off by default; used only if Chinese rules allow. 保留处方标签，默认关闭，仅在中国法规允许时启用。
* C3. Educational videos uploaded by users are published only after approval. 用户上传的健康教育视频须审核后发布。
* C4. Bilingual Chinese / English, Chinese as default. 中英双语，默认中文。
* C5. The design should be easy to use, visual and streamlined while keeping all functionality. 界面简洁直观，功能不减。
D. Versions and files / 版本与文件
* D1. The Google Drive folder "Houyuan Team Workspace_comet" is the single source of truth for documents and rules. The GitHub repository (helenwugrady-avon/-houyuan-health-website-) holds the website code and must match the file in "1_Prototype website". The Muse app copy and Claude's online page are working drafts; a change counts only once Helen moves it into a "current only" folder and it is logged in 0c_CHANGELOG.
* D2. The developer task sheet YH-PLAT-DEV-002 v2.2 names Houyuan Health Website_Claude_comet as the layout reference. The page in this repository must match it.
* D3. File names: files made by Claude end in _comet; files made by Muse end in _MUSE. Never overwrite another tool's file — save a new version number instead.
* D4. New work goes only into your own inbox (5_Inbox from Muse / 6_Inbox from Claude) with a version number. Helen reviews it and moves it into folders 1–4. Folders 1–4 hold only the current version; older versions go to 9_Archive.
E. Open questions — Helen to decide / 待 Helen 决定
* E1. Physician login — conflicting now, needs Helen's answer.
   * C1 (Helen, earlier): keep a physician login role.
   * YH-PLAT-DEV-002 v2.2 (Muse, Nov 29), task 7 and task 10: consulting physicians (合作会诊医师) are outside doctors with no login; their written opinions are entered by the records clerk (档案录入员).
   * Knock-on conflict: task 11 says that once prescriptions are switched on, only the physician role can write or change prescriptions. With no physician login, nobody could use the Prescriptions tab.
   * Claude's prototype (v1.1) still lets you "view as" each consulting physician.
   * Options: (a) no login for outside physicians, and task 11 names who issues prescriptions instead; (b) physicians log in, with access limited to their invited clients; (c) both — outside physicians don't log in, and an in-house physician role logs in for prescriptions.
* E2. Main page. Should the repository's main page be one merged version (Muse's app updated to include Claude's changes), or should Claude's version sit in a separate claude/ folder?
