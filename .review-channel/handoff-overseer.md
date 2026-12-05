# Handoff: old-Mac lead (module + integration lead) · 2026-11-26 · handed to the Team seat

Active seat: **team** since 2026-12-01 for HR and the final app run; **Accounts App baton (BP2, BP3) handed to the new Mac** 2026-12-01 18:45 after BP1 merged (App 971f6369b), see `docs/inbox/erp-lead.md`.

Replace, don't append. Read with `docs/VISION.md`, `docs/PRINCIPLES.md`, `docs/process/workflow-v2-draft.md` §5 (the gated flow, D-97), `.review-channel/lead-decisions.md` (D-81 to the end).

## NOW (2026-12-05 ~15:00, App lane started) — Keep/Drop
**API walkthrough** of device-test.md: 24 PASS / 1 FAIL / 5 App-only (BE 5df20184). FAIL = seed bug: `pay()` skipped the 2nd element (BODY held POST answer) + approve only on CALCULATED; fixed 2f622c9d, 09b8bcfa, 3bf681ed (proven on next reset only). Stack now: Sep + Oct runs APPROVED, EOBI payee acct ends 0099. **Running services do NOT have S17c yet** (restart before device test).
**S17c ACCEPTED** (BE e19564ee + fix 09b5dd35; correctness 15c75739 + security ac9e2d0b ACCEPT): atomic pay change POST .../pay-elements/{rowId}/change, blockedBy on pay view, pay group on runs, GET /runs/{id}/totals (amounts need PAYSLIP.READ). Q18 small-run leak: Jabran said FIX NOW → **S17d ACCEPTED** (BE 8561f653 + fix e8ddbaea; correctness 829590ac + security 2cacb537 ACCEPT): partial callers see run amounts only from APPROVED; <3 people / 1–2 confidential hidden; sibling runs differing by 1–2 hidden; approve refused without PAYSLIP.READ. App: show amountsHidden on run screens. App S1 ACCEPTED (6b0676284 + fix aa1da70be; review 5f47273b7). **RUNNING: App S2 builder (Sonnet)**, incl. S1 LOW (fixed_amount fallback). Menu leak fix App #107 (main) awaits Jabran merge OK.
**App lane:** worktree NeoERP-worktrees/payroll-app-p1, branch payroll/app-p1, draft App #106. Plan 15c835053 + lead decisions 58b5a048f (§5 overrides: BE first for Q1–Q4, seven-step stepper, full mock). S4 row still says two calls → tell the S4 builder: one call (S17c). **RUNNING: App S1 builder (Opus)** → then one Opus-high review, then S2… S12 (money slices S4–S9, S11 two reviews). Order D-97: S18 after Jabran's device test.
**P0:** BE merged; App part = this lane. HR: only Touch ID passkey left, not a blocker (2c9e752).
**Testing access (Jabran asked):** recommended Tailscale (free Personal plan, no domain) for a SEPARATE test stack (own worktree/branch test/shared, own DB/Keycloak/keys, ports +1000; needs a BE config slice: compose names/ports per stack, Keycloak hostname + `tailscale serve` HTTPS, App server URL per build). Jabran 2026-12-05: start it after Payroll and Accounts are both closed (backlog row). TestFlight/Play: needs Apple $99/yr + Play $25, bundle IDs final first (BR-2), Itqan not cleared (BR-1). Image pulls need Jabran's OK.
**Main BE checkout** still detached at payroll/p1 — switch back to main later.
**Keep:** running S1 builder; Tailscale test stack deferred to after Payroll + Accounts (backlog). **Drop:** walkthrough + S17c review details (in files).

## NOW (2026-12-05, local stack seeded — device test ready) — Keep/Drop
- **Local run done (stack runs from NeoERP-worktrees/payroll-p1, terminal tab "payroll-p1 services"):** gateway routes 9c56cb01; payroll dev keys created; reset (Jabran OK) + realtime roles; Jabran ran chmod 600 on .local-secrets files and added HR_FIELD_* to the worktree .env; ORG-FACTS-2 + 4 HR seeds; payroll seed 1st run complete, 2nd run `writes: 0`. Seed fixes b6abb5c7 (Sialkot RUN_EMPTY expected — lead accepted, plan §9 step 11 / device-test changed, 249e8804; double step-up retry; reset runs realtime-db-roles.sh) and 9e084b1f (numeric settings compare).
- **Correction:** the App has NO Payroll P1 screens yet (v1 deleted in HR v2 H0; App P1 lane not built, D-97 order) — Jabran's click-through waits for the App lane.
- **Running:** Sonnet BE tester doing an API walkthrough of device-test.md on the local stack → docs/agents/payroll-p1/api-walkthrough-2026-12-05.md (payroll/p1). Main BE checkout is DETACHED at payroll/p1 9e084b1f (Jabran asked; switch back to main after; stack must keep running from the worktree — its .env HR keys + payroll dev keys seal the seeded data).
- **Next:** walkthrough findings → fix round if needed → S18; then App P1 plan refresh + App lane; then Jabran's App click-through. Before merge: V14 shared-DB check; whole suite only with OK. Backlog 73e95de (company internal minimum → PK pack 2026.2; better-than-law leaving pay → settlement step).
- **PK rates:** EOBI 5 % employer / 1 % employee on notified minimum wage CONFIRMED (EOBI home page; docs/agents/payroll-checks/eobi-official-check-2026-12-05.md). Still open: FY2026-27 federal minimum wage notification; Punjab PESSI rate/ceiling (sites unreachable from here). Backlog d50d162 (worktree setup gaps; company-confirmed-rate option for Jabran).

## NOW (2026-12-05, S17 ACCEPTED — P1 build done except S18) — Keep/Drop
- **Payroll P1 S0–S17 ACCEPTED** (S17 f5240cd3; branch payroll/p1, draft BE #68). Reviews S17: corr FIX 9bc4cf56 → ACCEPT a46b4704; sec FIX 721ddf3e → ACCEPT 0e25a3b0. Backlog: 1618271 (PK PESSI/EOBI rates awaiting official notifications, HIGH for PK go-live), e89dd41 (O-24).
- **Jabran 2026-12-05: YES to both** — local settings + demo secrets stay tracked in the private repo (8bc622a1, 856ba3ae); a builder adds gateway local routes [16]/[17]/[18] (named RequestSize) — Sonnet builder running.
- **Next (lead + Jabran):** after the gateway builder: payroll-dev-keys.sh, allow-unchecked flag, restart, reset-local-dev.sh (ask first), seed twice (2nd writes 0), device test (device-test.md), then S18. Before merge: V14 shared-DB check, whole suite only with Jabran's OK.
- Codex PK per-question file still awaited.

## NOW (2026-12-05, S16 ACCEPTED, S17 builder 1 running) — Keep/Drop
- **Payroll P1 S16 ACCEPTED** (67dc899b; head c78fdab0; V38–V39, gateway routes[17]). Reviews: corr FIX 07914152 → ACCEPT 2c16915f; sec FIX 1d355929 → ACCEPT 0c114460. Backlog edebae8 (import >10 000 rows), 3706eac (preview sweep).
- **S17 builder 1 running** (brief-s17 + lead changes: writes the seed but does not run it or reset the stack; no local properties/secrets edits; operator steps in local-demo-data.md). Then reviews, fix round, accept. Then the lead + Jabran: local gateway lines, dev HMAC ring + allow-unchecked flag via operator script, reset + seed twice with real step-up sign-ins; then S18 after Jabran's device test.
- **Jabran owes:** local gateway properties (routes [16] comparison, [17] tax-card import, payroll-service [18], named RequestSize). Codex PK per-question file still awaited.

## NOW (2026-12-05, S15 ACCEPTED, S16 builder 1 running) — Keep/Drop
- **Payroll P1 S15 ACCEPTED** (05e15ea0; head aa25a37f; V34–V37 + org-service V45). Reviews: corr FIX 557f7cbd → ACCEPT 6b10fd17; sec FIX 0be86d2a → ACCEPT 7227e623. Go-live P-30b, P-35, P-37. Inbox: ERP lead (V45 + HR scopes), HR lead (holiday body confirm, facts sort/q).
- **S16 builder 1 running** (brief-s16 tax-card import transport). Then reviews, fix round, re-checks, accept; then S17; S18 after Jabran's device test.
- **Jabran owes:** local gateway properties edit (route [16] payroll-comparison-upload, payroll-service → [17], named RequestSize) or OK that it holds no secrets; S16 will add another upload route. Codex PK per-question file still awaited.

## NOW (2026-12-05, S14 ACCEPTED, S15 builder 1 running) — Keep/Drop
- **Payroll P1 S14 ACCEPTED** (ca285e69; head f2b10f26; V28–V33). Reviews: corr FIX 420bba61 → re-check ACCEPT 8261316c; sec FIX b28de067 → re-check ACCEPT 7b69330b. Gateway RequestSize named-form fix (SIE route too). Backlog: 8b431cb, a1708ce, 9fd0236. Hand-off: payment_events guard in brief-s17.
- **S15 builder 1 running** (brief-s15: C-3, P1-38, machine reads, S5 hand-offs, sort, absence FTE). Then reviews (corr + sec high), fix round, re-checks, accept; then S16, S17; S18 after Jabran's device test.
- **Jabran owes:** local git-ignored gateway properties edit (route [16] payroll-comparison-upload, payroll-service → [17], named RequestSize; deployment-settings.md) or OK that the file holds no secrets. Codex PK per-question file still awaited.

## NOW (2026-12-05, S14 builder 4 running) — Keep/Drop

- **Payroll P1 S14 in build:** builders 1–3 pushed (9a9f5d0e V28; 0116bc53/947438fb V29; 248f38c8/18842f3b V30). Lead decisions in done-s14.md (checker may approve; off-cycle no variance rows; real flag count in all tests; employeeIds on POST /runs; XLSX reader to `shared`; negative-net correction refused in P1 → P3 + practitioner; correction payslip = full corrected result + corrections section; correction variances vs paid; bank change after approve → payment-event hold, P3 pay step refuses; V29 pre-push edit accepted once). **Builder 4 running**: P1-26 opt-in, P1-36, XLSX move, parallel upload + gateway route, prepare answer, O-6 change list, Nordic limits, docs. Then two reviews, fix, re-checks.
- **Codex PK research:** only a checkpoint (docs/agents/pakistan-payroll-official-check/plan.md, uncommitted, Codex-owned). Asked Jabran for per-question answers in docs/agents/payroll-checks/pk-official-check-codex-2026-12-04.md; then I re-verify on official links, trim practitioner list, feed rules via a slice. Unresolved: Zakat (#2), CNIC X (#10); FBR 2026 consolidated PDFs not accessed.
- Remaining: S15, S16, S17, S18 (after device test).

## NOW (2026-12-05 early, S13 ACCEPTED, S14 running) — Keep/Drop

- **Payroll P1 S13 ACCEPTED** (605c2468; migrations V24–V27). Four eyes by consumed-change set with before/after images; O-6 refined (consumed only when the approved run's period overlaps the change's effect) + **accepted limit MEDIUM-M** (multi-edit by a maker with write+approve; mitigations: S14 change list for approvers, backlog net-effect rule + go-live role check 072c8ce). Approve/withdraw refuse LATER_RUN_APPROVED; lock order fixed, deadlocks → 409 RUN_BUSY; PARALLEL not withdrawable; payslips FINAL-only for employees; frozen results immutable (triggers).
- **S14 builder running** (variance + checks, payment events, correction/off-cycle §10.8, parallel comparison + upload route; next migration after V27). Hand-offs from S12/S13 are in brief-s14. Then two reviews, fix, re-checks.
- Remaining after S14: S15, S16, S17, S18 (S18 after Jabran's first device test).
- Jabran told about MEDIUM-M decision (can ask to block it fully before go-live).

## NOW (2026-12-04 late night, S12 ACCEPTED, S13 running) — Keep/Drop

- **Payroll P1 S12 ACCEPTED** (0187f3b3; corr re-check MERGE 9957079e, sec re-check MERGE 63436094; fix 05a5e3bc). Off-cycle runs pay one-offs only (projection view, core, all countries); BELOW_MINIMUM_WAGE = PK.BASIC + PK.STATUTORY_ALLOWANCE; PROVIDER_RULE_UNKNOWN guard; shared sensitive scan with planted tests. V14 checksum now -1704394647 (branch-only). Hand-offs: brief-s14 items 1–5, brief-s17 (BASIC template, accumulator keys).
- **S13 builder running** (approve gate, payslips, YTD freeze, four-eyes; next migration after V23). On hand-back: push, more builders if half, two reviews, fix, re-checks.
- Practitioner list now 12 + gratuity-opening clause (Q12 = D5 strict reading of minimum-wage allowances).
- Jabran asked: P1 = foundation (S0–S10, S13–S18, country-neutral) + Pakistan (S11, S12 provider/pack).

## NOW (2026-12-04 night, S11 ACCEPTED, S12 running) — Keep/Drop

- **Payroll P1 S11 ACCEPTED** (eddc4a2f; corr re-check 2 MERGE 6aac896a, sec re-check MERGE e40e6aca; fixes 6a8fd50a…37c524ca, V23). §7.2a built (gratuity 13(iii)/(iv), medical 139(a)); vehicle/loans fail closed; s.235 never credited; EOBI size ≥1 + warning; arrears at current rows. Hand-offs in brief-s12. **S12 builder running** (pk-14…26, determinism, sensitive scan) → push, two reviews, fix, re-checks.
- Practitioner list (11 items) given to Jabran in chat; add: gratuity opening clause 13(iii)/(iv) before go-live.
- V14 checksum changed again (branch-only) → reset branch DBs; check no shared DB before merge.

## NOW (2026-12-04 eve, S11 built, reviews running) — Keep/Drop

- **Payroll P1 S11 COMPLETE (builder 2: b94b0981, cf3b94c6, 6ae0c193; pushed).** Lead decision 446e364c: drop ARREARS_PRIOR_YEAR_RATES (s.12(7) = employee election), arrears taxed at current rows with relating-year breakdown; pk-07 may change for that only. **Two reviews running** (correctness Opus, security Opus high), range e88e58a0..446e364c → then one fix round (incl. the arrears change + done-s11 hand-offs), re-checks, accept.
- **X age 60:** 2018 Transgender Act read (na.gov.pk gazette): no age rule; s.9(3)(c) no benefit limits by gender identity → general rule 60, PARTLY (workspace 4786aea).
- **PK gov sites still unreachable** (pakistancode/ophrd TLS errors, eobi TLS, pessi/punjablaws/labour.kp/kpcode timeouts); browser pane refused too. Remaining items need Jabran or the practitioner to fetch.
- **CNIC count for Accounts V96 done:** all 0, posted in inbox (87ffe64); stack stopped.

## NOW (2026-12-05, S10 accepted, S11 running) — Keep/Drop

- **Payroll P1:** S9 and S10 ACCEPTED (S10: e88e58a0; re-checks 75b9b161 corr, 49996768 sec; migrations V20 base_key, V21 PAY_ELEMENT change kind). **S11: part 1 pushed (29ac0281, V22 variant + base_key, neutral age keys; lead decisions 4205096c: previous employer by declaration, X age 60 UNCHECKED, V14 checksum branch-only → check no shared DB applied V14 before merge). S11 builder 2 running parts 2–5.** On hand-back: push (builder commits only), more builders if it stops at half, then two reviews, one fix round, re-checks.
- **Official checks copied into BE repo** for builders: docs/agents/payroll-p1/official-checks/ (ac4dc10e). Workspace originals: docs/agents/payroll-checks/ (P8/P15/P16 findings 9a18bdd, FBR WHT card 8838dc3).
- **Decisions in briefs:** S11 Zakat not deducted by employer until practitioner (fail closed); bonus default FULL_IN_MONTH (P1-A2; stale SPREAD line fixed 885dac95); publicTraceKeys per provider; JOB_SEGMENT_MISSING/FTE_MISSING/OVERLAP fail closed.
- **Jabran:** has the 9-question practitioner list; sites EOBI/PESSI/Punjab/KP/PakistanCode unreachable from here (curl 000) — practitioner must supply those notifications. Downloads done with OK: P8, P15, P16, FBR TY2027 WHT card.

## NOW (2026-12-05, after S9) — Keep/Drop

- **Payroll P1:** S9 ACCEPTED (6ee4bbb4; correctness re-check MERGE e679d924, security re-check 2 MERGE ded528b2). **S10 builder running** (brief-s10 incl. all S9 hand-offs); on hand-back: push, two reviews (correctness + security), one fix round, re-checks.
- **Lead decisions recorded in briefs:** S10 `base_key` on pay_elements; S11 neutral threshold `variant` column (EOBI/SEOBI age limit), no sex in any stored key/trace, sex words in the guard; S14 YTD tie-break; S17 dev HMAC ring (per machine, `local-dev` id refused outside local).
- **PK research done:** docs/agents/payroll-checks/pk-practitioner-questions.md (9f5a139). Jabran has the trimmed 9-question list; **waiting on his OK for PDFs P8, P15, P16**. Pack row changes found (Sindh gratuity PF exclusion, Zakat, adjustable electricity) only via a payroll slice (S11).
- Q17 (retroactive Sindh min wage correction) still my design call before S14.

## NOW (2026-12-05, before /compact #4) — Keep/Drop
**Running (2 agents):** (1) Payroll P1 **S9 builder 3** (Opus, part 4b finish; parts 1–4a done) in NeoERP-worktrees/payroll-p1, branch payroll/p1. On hand-back: push, then two reviews (correctness + security). The fix round also adds SWIFT's example PK36SCBL0000001123456702 as a test vector. (2) **PK research agent** (Opus): official answers to pk-2026-1-sources.md §12/§14/§15 (Q1–Q17, B1–B5). Writes docs/agents/payroll-checks/pk-practitioner-questions.md (not committed). Web pages only; it lists PDFs that need Jabran's OK. On hand-back: show Jabran answered/unanswered + PDFs to approve, commit the file, and update the pack rows only through a payroll slice.
**Accepted:** S3–S8. **Official checks done** (docs/agents/payroll-checks/official-sources-2026-12-05.md): surcharge withdrawn TY2027 (pack right), TY2027 slabs, ITO s.12(1)/(7), NO/SE cash basis, SWIFT PK 4!a16!c. UNVERIFIED: an SBP-wide IBAN mandate (not needed: IBAN-only is a product rule).
**Jabran 2026-12-05:** check OFFICIAL sources before any legal/format decision (memory lead-decides-with-sources, lesson L51). Q17 (Sindh retroactive minimum wage correction) = lead's design call.
**Next:** S9 review cycle → S10–S18. **Waiting on Jabran:** PK practitioner (list shrinks after research), HR device session, whole-suite OK for BE #65, PROJECT-STATE refresh offer.
**Keep:** rules in memory; the two running agents. **Drop:** S3–S8 review details (in files), earlier Q&A on reviewers and the engine/provider model.

## NOW (2026-12-04 late, before /compact #2) — Keep/Drop
**Keep (running):**
- BE Payroll P1 on `payroll/p1` (worktree `NeoERP-worktrees/payroll-p1`, draft BE #68; plan `docs/agents/payroll-p1/plan.md`, briefs `briefs/brief-s0..s18.md`). S0, S1, S2 ACCEPTED. **S3 built (908a5a56 + part 2 9e77ec91); reviews:** second (data) FIX 068278ac — M1 thresholds `unit`/`amount_key` not in contract §5.3 (P1-A2 line), M2 `PK.TAX.SURCHARGE` floor_key meaning (contract line before S9), 8 LOWs, all docs-only; done-s3's "SEOBI no base key" should say Q11. **Security reviewer (agent a38f24a0a8b373616) still running.** Then one fix round (fresh fixer), both re-check, then S4 (HR/Org enablers) and S5 (setup, user V64 reserved).
- Decisions today: O-19 revised by lead on Jabran's request = FULL_IN_MONTH default (s.149/s.161/s.205), SPREAD option, forced FULL for leavers/June/off-cycle; O-20 = practitioner two rounds (round 1 now: §14 questions, §12 contested, blockers B1–B5; round 2 after S12). Jabran must engage the PK practitioner. EOBI coverage 10 (5 contested, struck-down amendments). ITO s.219 rounding for tax.
- Next BE tidy batch (old Mac, after S3): shared step-up kit Clock bean (inbox reply sent), BE gradle.properties jvmargs (backlog), D-130 E4 JWT key + HR union sealing + go-live rows.
- Jabran device session: `docs/jabran-device-test-hr.md` (stack stopped).
**Done this session:** Payroll P0 merged (BE #66, no whole suite per phase — Jabran rule, memory updated); UI sweep #101, #102 (HR/People), #103 (platform O1–O9) merged, App main 64807ca09; Accounts lead told A1–A31 can start, user V64 reserved for payroll P1, risk-check pin in their #67.
**Rules added today (memory):** no whole suite per phase; no duplicate test runs (builder once, reviewers only prove findings, one runner per test, foreground only); decide law/design myself with sources, ask Jabran only for downloads/irreversible/overriding his decisions; no downloads without Jabran's OK.
**Drop:** P0 and sweep worktrees (removed), earlier batch notes.

## NOW (2026-12-03 ~22:00, Team seat, before /compact) — Keep/Drop
**Keep:**
- **HR declared COMPLETE (lead part)** — PROJECT-STATE row + `docs/hr-closeout.md` "Status now" (S1-S5). Merged today: BE #60/#61 (3f0f2087), **BE #64 F19 passkey (dbd8a922, whole suite 0 failed)**; App #91-#95, #74 brand logo; workspace brand concepts committed (0e984c8).
- **Running:** (1) App reviewer (Opus 5.5) on **App PR #96** `hr/closeout-polish` (worktree `NeoERP-worktrees/hr-closeout-polish`, head ce037d41b; items 1-11: ESS bell removed, phone side-panel footer pinned, Unlink close, touch hint, invitations search, "No work areas", NeoBesideOrBelow, ESS Me reload, NeoGapStack empty-section-no-gap in shell + Home) → review file `docs/agents/hr-closeout-polish/review-opus.md`; on ACCEPT: App compile check, merge #96 (merge commit), remove worktree. (2) Design agent (Opus) on **page-anatomy** spec + rig (`NeoERP-worktrees/page-anatomy`, branch `design/page-anatomy`, brief `docs/agents/page-anatomy/brief.md`): survey.md, `docs/design/specs/page-anatomy.md` (PA-n rules, phone/tablet/desktop: page header+buttons, list toolbar **Concept A chosen by Jabran 2026-12-03**, card header, tables, action homes, spacing, reviewer checklist), rig `page-anatomy.jsx`. Then: publish rig for Jabran + open questions with recommendations; **no UI migration until he approves; then UI improvement in one sweep** (Jabran: "finalize all, then UI improvement at once").
- **Draft BE PR #65** (critical-actions.md: ESS rows adopted; accounts sent) — merge with the next BE batch that runs the whole suite (light marker is phase-only).
- **After #96 merges:** restart local stack on new main (`NEOERP_RUN_MODE=jar scripts/run-all-services.sh` from NeoERP/NeoERP-BackEnd; stack is STOPPED now, Docker up; local Keycloak has F19 realm and superadmin passkey required action seeded), then send Jabran ONE test list (test-steps format): Touch ID passkey + HR-3b step 24 / Enter company (superadmin, desktop app), HR-3a step 12 airplane mode, VoiceOver incl. tab selected trait, Android + desktop smoke. Jabran tests only after HR fully on main.
- **Sent:** inbox `accounts-lead.md` 2026-12-03 ACTION: accounts-service has no step-up (SEC-1 §6.1-6.6) — check for reply. Payroll P0 builds step-up into pay-run approve/release.
- Decisions today: D-b (already built BE #58/App #87), D-j (IAM backlog :788), D-k no; item 8 "10.5 MB" stays (FD-4 company number format).
- Worktrees left: `seed-d16` (TOTP secrets; delete after Jabran's device session), `mod-m1`, `m1a-run` (other lanes, do not touch), plus the two running above.
**Drop:** run 8/9/9b step details (in App `docs/agents/hr-3b/tester-results-2026-12-03-retest.md`), F19 review rounds (in BE `docs/agents/hr-f19-passkey/`).

## NOW (2026-11-30 ~04:30) — paused at the weekly limit; resume after 13:00 CET
Rules in force: D-112 standing merge (gates per PR, report after); lead decides with sources, Fable if unsure, Jabran only critical; stop + handoff at 99 % weekly.
**Merged since M2:** App #47 brand loader, #48 HR-0, #49 AP1, #50 AP2, #51 AP3, #52 AP4 allocations, #53 HF1 (App main **5f1926ba9**). BE #27 budgets, #28 hardening (BE main **07e426d5**; user V58, audit V9; user V57 burned). **B17 done** (3 502/0, invariants OK).
**Open, in order:**
1. ~~BE PR #15 HR H0 → main~~ **MERGED** → BE main `e7203228` (2026-11-30 ~05:00; tests + main-merge review ACCEPT + stack: hr V10/V11, payroll V6/V7, route check 31/0 unsigned, invariants OK; the 35 signed-in route checks can't run until the script reads token files itself → backlog). Old notes: (head 99b0c812 on `phase/hrp-v2`; main merged in, main-merge review ACCEPT + fixes, stack: hr V10/V11 + payroll V6/V7 applied, route check 31/0). **Blocked on Jabran:** `.local-secrets/demo-passwords` resets to 644 on branch switches (tracked in git since af2e2c26) → `chmod 600` (he allowed it once) and his call on untracking it (`git rm --cached` + .gitignore). Then: tokens, the 35 token route checks, `seed-demo-budgets.sh all` + `seed-demo-hardening.sh` (expect unchanged), invariants → merge (D-112). Jabran's BE checkout is back on `main`.
State 2026-12-03 ~13:30 · baton team. Merged today: BE #57 (D16 seed, one-time no-suite exception, Jabran OK), BE #58 f4b447a0 (HR Unlink + link/invite push + one open invite, V19/V20; 2 Opus reviews ACCEPT; suite re-run: only user-service GrantSecondApproverIntegrationTest SSL connect error (env), module re-run green). Seeds ran (plain + --d16) from NeoERP-worktrees/seed-d16 — KEEP that worktree: it holds the new demo TOTP secrets + Sara's line (passwords file is tracked in BE repo on purpose). HR-3b run 5/6 done (see NeoERP-App/docs/agents/hr-3b/tester-results-2026-12-03-retest.md, uncommitted in App main). Simulator passkey impossible (F19) → step 24 + desktop smoke with Jabran's Touch ID. Running: App #87 hr/unlink-app (worktree NeoERP-worktrees/hr-unlink-app) builder fixing review MEDIUM (NeoReasonGateDialog tags + restore size scene) + LOWs → re-check → merge D-112. Then: restart stack on BE main f4b447a0, rebuild iOS, device retest (Unlink, F17, F18, #85 real Link return, step 21 team manager), then remaining batches in docs/hr-closeout.md (BE-A seeds + make-demo-tokens host guard, BE-C change requests, App-B, HR-3a leftovers, Android/desktop smoke, passkey, HR user guide, D-122 App plan, cleanup). Jabran decisions: Unlink in HR; passkey/smoke/VoiceOver required for HR complete; seed scripts → LIGHT_GLOBS queued with next BE suite batch.
3. **Accounts App part 2:** BP1 (budgets versions/approval/grid, two passes) → BP2 (tools/import/export/jobs) → BP3 (budget vs actual report home, views, drill). Plan: `docs/drafts/accounts-app-plan-part2.md` (Q1–Q18 decided).
4. **Final app run** iOS/Android/desktop en+nb with the local BackEnd (seed DBs current), incl. simulator steps from AP1–AP4/HF1 done files, G25 company switch on an open report, reduced-motion readers, the 200 % "Credited" check.
- **For Jabran:** the four workflow-comparison decisions (`docs/process/workflow-comparison-2026-11-30.md`); demo-passwords chmod/untrack; J4 C-23 reclass question when J4 starts; extra usage $30 / $10 limit.
- **Stack:** stopped at handover (docker infra stays up). Restart from the branch you work on: `NEOERP_RUN_MODE=jar scripts/run-all-services.sh`.
- Small: `mod-m1` worktree holds untracked M1 checkpoint note + shots (check shots for credentials before deleting).

## NOW (2026-11-29 ~19:00, before /compact) — Keep/Drop
**Keep:**
- **Running:** M2 builder (Sonnet) on App `core/modules/m2-designsystem` (draft PR #46, worktree `NeoERP-worktrees/mod-m2`): brief `docs/agents/core-modules/m2-brief.md` + plan check `m2-plan-check.md` (154 main + 60 test files to `:designsystem`; helpers `NeoSelectTestSupport`/`isWhole` into `:core:testing`; 5 internal names public; risk-paths 16–17; self-test case update). Next: Opus review of M2 → Jabran's merge OK.
- **After M2 merges (Jabran-agreed plan):** one full test run on main, then the final app run **with the local BackEnd** (mock mode exists only on desktop; iOS/Android dev builds are localLive) on iOS sim, Android `Pixel_10a`, desktop, en + nb: sign in, Home, Journals, a `files/` screen, a dialog. Rebuild local DBs from seed first (BE has V88, V89, user V55 new). Desktop shots need macOS screen-recording permission or another way.
- **Then:** workflow comparison D-100 vs v2 (after the module split; Jabran's deadline Monday evening). Then HR-1 on `:feature:hr` (L40 plan check, L41 rules check + current stack); new Mac restarts App work (D-107).
- **App main** d06147da (M1 complete: `:core:resources` #41, `:core:common`/`:core:network`/`:core:testing` #42, `:build-rules` #45). Brand: #33/#36/#37/#39 files, #35 app, #38 tile+name, #43 desktop name + 48 dp tile, #44 Dock (menu says Itqan; dev-run Dock tooltip "java" accepted; packaged app fine). #40 iOS/Android test sources compile. BE: #25 release gates BR-1/BR-2, #26 gate pins; new Mac merged S5 #23, allocations #24 (accounts V89, user V55; V90/V56 reserved).
- **Rules in force:** per-step checks only for M steps (targeted tests, 3 compiles, link, assemble, review; size tests when resources/DS move); gate self-test only when gate files change; L40–L43 trials; testers stop the default-home Gradle daemon after xcodebuild; secret files untouched; waiter only on own run; merges need Jabran's word.
- **Open backlog from today:** Kotlin daemon memory default (JVM+Android in one job OOM), module-graph staleness check (M8, R46), running iOS/Android tests (only compile), loader part B (after M2), iPad keyboard (L42), breadcrumb, pinned header, server period names, wide-screen cap, invite 500, baseline update writer.
**Drop:** all earlier per-agent details (in reports under `docs/agents/**`).

## TODO by Mon 2026-11-30: workflow comparison D-100 vs v2 (backlog). 2026-11-27 design-system App#13 merged 0f2ce756. Next: form-a11y + DS-2 parts (incl. AccountRulesPage two tap targets), M0-c, M0-b. Earlier: realtime merged (BE 8d19c4b1, App aae94140); gate-fixes #19 233a5d36. Next: design-system #13 onto main. Earlier: M0-a merged to App main b7668aa7 (D-106). #16 merged (BE cf713a7c, App 7b9fd136). D-105–D-107. Next: gate-fixes #19 (fixer running) → realtime → design-system. Earlier: window-class merged into feature 70938bae (review ACCEPT, sim PASS). layouts-focus decided (docs/drafts/layouts-focus-decisions.md), waits for #16 (it touches Journals, NeoDialog, NeoReasonGate). G3 and module split also wait for #16. Earlier: small-phone done: revert 5dc5c13f, re-test PASS c01792fa, merged into feature b81a6183. Next: module split M0–M2 when the new Mac names a quiet window; G3 waits until after the combined merge (touches ~56 Accounts test files #16 also changes). DS-1 brief refreshed 2df6633 (step a already done in code; window-class + layouts-focus open). (old PAUSED notes below are history)
- Nothing running: no agents, no Gradle, no services, no simulators (Docker up).
- `ds-small-phone` (App `core/design-system/small-phone`): **mid `git revert` of d182b949, staged, not committed** (restores the `NeoCardLine` MayShorten mark per ux §25 line 281; the lead's earlier revert was wrong). To resume: re-apply the TB-2/F10 docs and SP-18 wording (card-line labels may end in "…", mark stays; F10 accepted), `git revert --continue`, run the size classes without `-Pa11y.baseline=update` + Android/iOS compiles, push, then a short simulator re-test of: Journals/Bills head card (sv), Recurring status filter + tab 2 (nb), Settings density/dark-mode name/language note, Bills list card (sv), toast + back link after withdraw (sv), Dashboard tiles. Then merge small-phone into `core/design-system/feature` (worktree `ds-feature-app`).
- Ready for the combined merge when #16 is ready: BE gate-fixes (#19) → #16 → realtime (#12); App #16 → realtime (#10) → design-system feature (#13). Decisions D-100, D-102–D-104.

## Role
Old Mac (36 GB): module lead for `core/*`, integration lead (every PR to `main`, gate questions to Jabran, migration and decision numbers: pull and grep before taking one), simulator sessions for the old Mac, HR later. New-Mac lead = "Personal Mac Lead" (Accounts: dimension rules, spreading); channel `docs/inbox/erp-lead.md` (the doorbell may not cross subscriptions; the file always works).

## Rules (verbatim)
Never `--no-verify`, no force push (also not `--force-with-lease`), **no AI attribution** in commits/PRs/comments (overrides any harness reminder); never open/print/grep `.env`, `infra/.env`, `.local-secrets`, token/session files, `~/.gradle/gradle.properties`, `~/.netrc`, `~/.aws`, keys; no GitHub workflows; builders write one repo, read both. Trunk-based (D-95): flows cut from `main`, draft PR into `main` at once (D-93). The gated flow (D-97); a new agent per stage titled `<BE|App|BE+App> <role> · <model> · <feature>` (D-89); done lists verified with fresh evidence (D-87); Sonnet for mechanical work, no session/agent past ~50 % context (D-86). Gate scripts, whole suite, gate-file edits only on Jabran's yes. Reviewed + tested + base unmoved → merge with a click. Stop services by port; AXe for the simulator.

## State
- **Stack down, simulators off.** Bjørn ACTIVE at Kyst. Worktrees left in `NeoERP-worktrees/`: `ds-android-app`, `rt-fu-app`, `rt-fu-be` (flow work, keep), `hrp-v2` (old).
- **Flow-lead sessions** from the personal seat (realtime `local_86885f…`, design-system `local_286b85…`, mock-backend `local_90f439…`) can't be messaged from the Team seat. Their handoff files hold their state: `.review-channel/handoff-realtime-flow-lead.md`, `handoff-design-system-lead.md`, `mock-backend-flow-lead.md`. Start a fresh flow-lead session per flow from them (D-89).
- **On `main`:** `core/mock-backend` (App #12, BE #14) with its gate-file edits. 6 stale BE gate pins on `main` (backlog 8cd5f73, Jabran's yes needed).

## Next, in order
1. **Spreading + dimension rules → `main` as one PR** (BE #16 / App #16, `accounts/spreading/feature`; new Mac): the 7 dimension-rules steps run in spreading flow 2's simulator session; BE #11 / App #9 close as "included in #16" (inbox 2026-11-26, `spreading-feature-end-checklist.md`). Then ask Jabran about the gate and merge #16 (lands first: accounts V80/V81, user V52, org V42).
2. **`core/realtime`** (one of the three feature branches made before D-95; it finishes as it is, no new ones): first-users fixed and pushed (BE ff3898a1, App f99dbabe), not merged into `core/realtime/feature`. Write its done list (fresh run), merge it into the feature, one Opus 5.5 high feature review (sub-agent), then ask Jabran about the gate items (lead-decisions: pins, gateway routes, migrations accounts V82/V83, user V53, org V43, realtime V1/V2, deploy order), PR `core/realtime/feature` → `main` (draft PRs exist: BE #12, App #10). After dimension-rules and spreading per the order.
3. **`core/design-system`:** android-state built at App e264c945 on `core/design-system/android-state` (draft App #14), not reviewed. Done list → Opus high review → fixes → Android emulator check here (AVD Pixel_10a; steps in `handoff-design-system-lead.md`) → merge. Under D-95 take `core/design-system/feature` (a11y-checks + contracts; draft App #13) to `main` with Jabran's gate answer (gate files listed in lead-decisions), then later flows from `main`. **Next flow: `small-phone`** (backlog section 2e2e2ee: dialog actions wrap, mobile top bar per Jabran, 44 pt Back/filter chip, list header cuts, ellipsis/overflow size check, Settings density row), then module split (quiet window), window-class, layouts-focus (wide-screen rule D-85).
4. **Then (VISION.md order):** `core/notifications`, a core fix batch (MEDIUM/security backlog items + the stale pins), HR H1 (time and attendance core, D-98, ADR-035 draft).

## Waiting on Jabran
- Gate answers per feature at its end (dimension-rules, realtime, design-system).
- The 6 stale BE pins on `main` (look at each change, then new blobs).
- VISION.md §7 open questions 2–6 (size, first package, pricing, positioning, wording).
- Country packs for time and attendance after the "Not verified" items (`.review-channel/rules-check-time-attendance.md`); a Pakistani labour lawyer and a Nordic payroll accountant.

## Records
Decisions `lead-decisions.md` (last D-98 + addendum; the new Mac takes D-99 next); measures `v2-trial-measures.md` (D-87–D-89 trial section); backlog `docs/backlog.md`; memory copy `docs/lead-memory/`.

## Compact keep line
/compact keep: .review-channel/handoff-overseer.md (read first, with docs/process/lead-seats.md and docs/process/workflow-v2-draft.md §5); role = old-Mac module + integration lead; rules verbatim incl. no AI attribution and secrets; the "Next, in order" list; what waits on Jabran. Drop: finished agents' reports, file dumps, command outputs.
