# Workflow review: one way for both Macs · 2026-12-09

> **Progress notes (CET).** 02:15 reading done for WORKFLOW.md, the v2 draft, PRINCIPLES, the 2026-11-30 comparison, the
> measures, lessons, D-81…D-134, Phase 4 timing and rework, both templates; Payroll P1 review files counted on
> `origin/payroll/p1`. 02:24 Accounts close and design-system rounds read (`origin/develop`); numbers table built.
> 02:30 findings, the one page, lesson verdicts and decisions written; cited line numbers re-checked. **Status: finished.**

Asked by Jabran 2026-12-09 (`docs/inbox/accounts-lead.md:2157`). One reviewer, no helper agents, no Gradle, no commits.
Read-only except this file. The old Mac's comparison (`workflow-comparison-2026-11-30.md`) was an input, not the answer.

## 1. Summary

1. **The two Macs are closer than their documents.** Both now run the same skeleton: plan → plan check → build with
   failing-first tests → fresh review → one fix round → real test → merge into `develop`. They differ in five places only:
   how many reviewers on money work (old Mac 2, new Mac 1), who judges the plan (new Mac Fable each flow, old Mac one
   Opus per feature), when the real-stack test runs (new Mac per flow, old Mac after 18 slices), parallel work, and records.
2. **The documents are the problem.** Four sources claim to be the process (WORKFLOW.md, the v2 draft, D-100 with its
   addendum, two repo skills from October): 16 400 words, at least 12 direct contradictions, and the live rule on money
   reviews has no decision number.
3. **Two tracks is right in content, wrong in shape.** Money, security and legal work does need more gates. But the
   track should not be picked by work type at the brief. It should be one flow with a **risk switch per slice, set by
   the risk-path script**. "UI" plans contain money slices (shared-components plan, PR-01/PR-02).
4. **What the numbers support** (section 2): a second reviewer with a security angle finds blocking findings the first
   one does not (Payroll: its first review said FIX in 12 of 15 slices, overlap compared in 3; Phase 4: 45 % of
   findings came from one reviewer only). A judge on the plan moves findings before the build (4 of 4 Accounts BE
   flows then had 0 HIGH/MEDIUM in review; small flows, no control). Fixes often cause or leave open a defect (17 % of
   Phase 4's HIGH/MEDIUM findings; 28 % of Payroll re-checks returned FIX), so MEDIUM fixes on risk work need a re-check. One fix round per review works (4/3/3 →
   1/1/1). Reviews alone miss money bugs that a real-stack test finds (spreading flow 2: 4 HIGH after two reviews).
   Targeted tests without a neighbour rule let `main` go red (at least 8 incidents in 8 days, none logged).
5. **What is not measured:** tokens on the old Mac (none since 2026-11-26), tokens on the new Mac after 2026-11-28,
   Fable's share, defects found after merge (no row since 2026-11-22), Jabran's waiting time. No like-for-like run
   exists: the Macs did different work, so no number here proves one Mac's way is cheaper.
6. **Proposal:** one page (Appendix A, about 1 100 words with its tables, against 11 700 in WORKFLOW.md and the v2
   draft today) replaces both on both Macs the same day.
   One measures line per merged flow (Appendix B). Lessons become suggested edits to templates, checks and that page
   (Appendix D). 44 open lessons get a verdict (Appendix C): 36 Convention, 2 Trial, 6 Drop. Eight decisions for Jabran
   (section 6).

Findings: **5 High, 12 Medium, 5 Low** (22).

## 2. Numbers first

| Set | Work | Units | Wall time | Agents | Tokens | Review runs per unit | Round 1 result | Fix rounds | Found by real test after review | Reds caused on `main` | Source |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Phase 4 lanes, both Macs, 11-21/22 | mixed, gate-heavy | 15 lanes | mean 5.0 h (22 % build, 32 % review + fix, 28 % gate, 18 % merge wait) | not logged | per agent only (155–888 k) | 4.9 (74 files) | FIX in all 12 two-reviewer lanes | 26; 10 of them fix-caused | 10 escaped defects | — | `phase4-lane-timing.md:257-287`, `phase4-rework.md:210-212` |
| v2-light, old-Mac flow leads, 11-25 | small infra flows | 11 | 37–76 min (two at ~2.5 h) | 2 | 0.4–0.8 M | 1 | 0 HIGH, 1–3 MED each | 1 | — | not logged | `v2-trial-measures.md:18-34` |
| v2 full, flow-lead session, 11-25/27 | spreading flow 2 (BE + App money) | 1 | 33 h incl. night | 30 | 8.2 M | 5 | BE 2 H, App 1 H | 9 BE fixers | **3 real HIGH + 11 MED, then 1 HIGH in the re-test** | — | `v2-trial-measures.md:48,60` |
| v2 direct, new Mac, 11-27/28 | Accounts BE money | 4 | 3 h 45 – 9 h 40 | 9–15 | 2.5–4.8 M | 1–2 | 0/3, 0/0, 1/1, 0/7 (H/M) | 1–2 | 2 MED; 1 MED; load target missed; 1 MED + 3 script bugs | 1 (be-fixes → `Phase2ApiSuiteTest`) | `:62-68` |
| v2 + plan judge, new Mac, 12-02/03 | Accounts close BE (be-close, request-lines, J4, small-reads) | 4 | 3 h 24 – 7 h 15 | 5–10 | **not logged** | 1 (J4: +1) | **0 HIGH / 0 MEDIUM in all four** (3–6 LOW) | 1 | stack PASS in all four | 1 (J4 → guard catalogue test, L46) | `:76,80,83,84` |
| v2 App before L49, 12-02/04 | audit-fixes, names-only, lazy-lines | 3 | about 1 day each (lazy-lines 12 h) | not logged | not logged | 3–4 | 2 M; 3 M; 1 M | **4, 3, 3** | 1 HIGH (simulator); 1 HIGH caused by a fix | 1 (names-only → `CreditedLinesUiTest`, L45) | `:82,85,86` |
| v2 App after L49 / D-132, 12-04/08 | UI sweep, App batch, App full close | 3 | 9 h 10; ~1.5 days (499 files); not logged | not logged | not logged | 2 | 3 M; 1 M; 2 M | **1, 1, 1** | 2 MED device bugs (batch) | 4 rule reds inside the batch | `:87,88`; App `accounts-app-full-close/state.md` |
| D-100, old Mac, 11-27/29 | App refactors, UI, brand | 28 PRs | median ~1 h first commit → merge | 3–5 (estimate) | **not logged** (estimate 0.7–1.5 M) | 22 files: 14 FIX, 8 ACCEPT | ~1 HIGH, ~22 MED | 3 flows needed a second round | forms 2, layouts-focus 4 simulator rounds | **5 + 1 latent in 2 days** | `workflow-comparison-2026-11-30.md:22-43` |
| D-100, old Mac, 12-04/05 | Payroll P1 BE (money + legal), S0–S17 | 18 slices | 25 h 19 m in all = **1.4 h per slice** | not logged | **not logged** | 3.2 (57 files; 2 seats) | 41 of 47 first reviews FIX (87 %, all P1 files) | 7 of 25 re-checks FIX (28 %); 4 slices needed a second re-check | first stack run only after S17: 24 PASS / 1 FAIL, then 3 follow-up slices (14 more review files) | not merged yet | git `origin/payroll/p1` (331 commits), `docs/agents/payroll-p1/` |
| D-100, old Mac, 12-07/09 | design system, App PR #115 (specs and drawings) | 1 PR, 152 files, +22 k lines | 31 h | not logged | **not logged** | **4 review passes: 77, 54, 74, 30 findings (235)** | — | one per pass | — | — | App `docs/design/reviews/design-system-*-2026-12-0{7,8}.md`, CHANGELOG |

How to read it:

- **Speed is not comparable.** A Payroll slice is one row of one approved plan on a 36 GB Mac with Gradle slots. An
  Accounts flow carries its own rules check, plan, judge and stack test on a 16 GB Mac with one heavy job at a time;
  four of its measures lines name waits for the other repo's Gradle, stack or simulator slot (`v2-trial-measures.md:80,84,85,86`).
- **Payroll counts** come from the review files' `Verdict:` lines. Findings by severity are in section 3 (WR-02) and
  come from the same lines; where a verdict line gives no count, I did not guess one.
- **Missing data** is listed in section 7.

## 3. Findings

Severity: **High** = costs money, time or defects now, on both Macs. **Medium** = a rule that is wrong, missing or not followed. **Low** = tidy-up.

| Id | Sev | What | Evidence | Fix |
|---|---|---|---|---|
| WR-01 | High | Four sources each claim to be the process, and they disagree on who follows what. Two repo skills from October still teach the old "Advisor" stage line. Total 16 400 words (WORKFLOW 7 262, v2 draft 4 405, brief template 2 682, done 887, review 584, PRINCIPLES 556). | `WORKFLOW.md:3` (v2 wins); `workflow-v2-draft.md:1` (v2 for the new Mac, WORKFLOW for the old); `CLAUDE.md:17` and `lead-decisions.md:935` (old Mac follows neither); `AGENTS.md:3` (everyone follows WORKFLOW.md); `docs/process/lead-seats.md:20` (old-Mac seats follow D-97 and D-89); `NeoERP-BackEnd/.claude/skills/neoerp-backend-workflow/SKILL.md:26` and `NeoERP-App/.claude/skills/neoerp-workflow/SKILL.md:28` (341 and 455 lines, last changed 2026-10-09 and 2026-10-24, point at WORKFLOW.md). Contradictions: Appendix E. | Appendix A replaces WORKFLOW.md and the v2 draft in one commit. Both go to `docs/process/archive/`. AGENTS.md, CLAUDE.md, `.codex/CODEX.md`, lead-seats.md and the two skills become pointers to the page. Appendix F says where WORKFLOW.md's other sections go. J-1. |
| WR-02 | High | The rule on reviewers for money and security work has three versions, and the one in use on the old Mac has no decision number. The evidence favours a second seat with a different angle. | One reviewer: `WORKFLOW.md:122`, `workflow-v2-draft.md:140`, `lead-decisions.md:777` (addendum 9), `:932` (D-100 "one reviewer, no second seat"). Two: `docs/PRINCIPLES.md:15-17`, `WORKFLOW.md:124,349,353`; Payroll plan §8 (`payroll-p1/plan.md:270` on `origin/payroll/p1`); "confirmed by Jabran 2026-12-04" only in `docs/inbox/accounts-lead.md:2084`. **Payroll P1:** the security seat's first review was FIX in 12 of 15 slices (S3–S17), incl. one HIGH (S13: a maker could approve a run their own change affected); in the three slices I compared finding by finding (S9, S13, S16) the two seats shared no finding. **Phase 4:** 24 of 53 first-round HIGH/MEDIUM rows came from one reviewer only (`phase4-rework.md:166-181`). A review costs about 0.2–0.4 M tokens (`v2-trial-measures.md:14-34`), under 15 % of a 2.5–4.8 M risk flow. | Two seats in round 1 (correctness; security and rights), same commit, in parallel, **only on RISK slices**; one reviewer elsewhere. Same on both Macs. Give it a decision number. J-2. |
| WR-03 | High | Measures are missing or uneven. The old Mac has logged nothing since 2026-11-26. The new Mac stopped logging tokens after allocations (2026-11-28) and has no line for at least 12 later flows. The file has three table shapes plus free-form rows. | `v2-trial-measures.md:12,39,46` (three headers), `:76-88` (no token figure); `grep -c` for `be-step-up`, `list-sort`, `collation`, `full-close`, `payroll` in that file = 0; last change 2026-12-05. Briefs still ask for the line (`accounts-be-step-up/brief.md:47`, `accounts-be-list-sort/brief.md:40`). Payroll P1: 72 review files, no token or agent count anywhere. PRINCIPLES 8 (`docs/PRINCIPLES.md:36-39`) asks for it per lane. | Appendix B: one fixed line per merged flow in `docs/process/measures.md`, written at the merge step on both Macs. No line, no merge. J-8. |
| WR-04 | High | "Targeted tests only" has no rule for which neighbour tests to run, so `main` went red again and again, each time found by a later builder. None of it is in the escaped-defects log. | Old Mac: 5 incidents + 1 latent in 2 days (`workflow-comparison-2026-11-30.md:32-43`). New Mac: be-fixes → `Phase2ApiSuiteTest`, 4 stale tests found at S5 (`:59`); names-only → `CreditedLinesUiTest` (`docs/lessons.md:121`); J4 → `DatabaseGuardCatalogueTest` (`:124`). On branches: #67 20 example tests, #69 7 classes (`:130`), Payroll S6 → `PayrollRunSchemaTest` (`:136`). `docs/process/escaped-defects.md`: 9 rows, all dated 2026-11-22. | (1) One neighbour table per repo in `docs/operations/verify.md` (Appendix A §4; it merges L43, L45, L46, L48, L50). (2) One full run per repo on `develop` at the end of a day when it moved, and before each promotion. J-5. (3) Every red found after merge gets an escaped-defects row with its origin flow. |
| WR-05 | High | Reviews miss money bugs that a real-stack test finds, and the old Mac's money flow ran its first stack test only after 18 accepted slices. | Spreading flow 2: 3 real HIGH + 11 MED in the simulator after two review rounds, 1 more HIGH in the re-test (`v2-trial-measures.md:48,60`). Payroll P1: first API walkthrough on 2026-12-05 after S17 (`payroll-p1/api-walkthrough-2026-12-05.md`: 24 PASS, 1 FAIL from a seed that had never run end to end), then slices S17c–S17e and one follow-up with 14 more review files the same day. L41 (`docs/lessons.md:104`) asks for the stack test but not when. | RISK flows: a stack test for each slice group that completes a user action, not per slice and not at the end. Seed and acceptance scripts run on the stack in the build step. Appendix A step 4 and 7. |
| WR-06 | Medium | Fix rounds cause defects, yet the v2 rule says MEDIUM fixes get no re-check. | Phase 4: 13 of 75 HIGH/MEDIUM rows caused or left open by a fix; 10 of 26 FIX rounds exist for that reason (`phase4-rework.md:210-212`). Payroll P1: 7 of 25 re-checks returned FIX. names-only: a HIGH introduced by the fix for M1, caught by the re-check (`v2-trial-measures.md:85`). Rule: `workflow-v2-draft.md:56`, `lead-decisions.md:781`. | RISK slices: the seat that asked re-checks the fix diff of each HIGH **and MEDIUM**, once. NORMAL slices: the failing-first test proves a MEDIUM, no re-check. J-3. |
| WR-07 | Medium | The comparison picks the track by work type at the brief. That is a judgement call, and plans mix both kinds. | The shared-components plan ("UI") gave every batch one review, though C2 changes how typed amounts are read and C5 decides one-tap Post and Pay (`docs/inbox/accounts-lead.md:2084-2085`, PR-01, PR-02). L16 is already a Convention: risk scope comes from `docs/risk-paths.txt` and a script, never from judgement (`docs/lessons.md:59`). | One flow. A risk switch per slice from `risk-check.sh` on the planned paths plus a short list (Appendix A §2). The lead may raise a slice to RISK, never lower it. J-1. |
| WR-08 | Medium | The plan judge (called "G2" on the new Mac) is the gate with the best yield on risk work, but no workflow text describes it, and in the v2 draft "G2" means the build gate. | `workflow-v2-draft.md:69,75` (G2 = build). Yield: 4 of 4 BE flows with a judged plan had 0 HIGH/MEDIUM in review (`v2-trial-measures.md:76,80,83,84`); J4's judge added 13 required changes; the step-up judge found 3 real defects that 112 green test rows had missed (`docs/lessons.md:127`); L40's first use took 4 minutes and found 18 surfaces where the brief named 3 (`:106`). Cost side: lazy-lines had 3 judge rounds, the first took 2 h 40 (`:133`). | Name it "plan check". RISK: always, one judge, once per flow. NORMAL: one Opus read when the flow is over a day or touches a shared part. A re-plan is judged again only when scope changed. |
| WR-09 | Medium | Three Fable rules are in force and practice follows none of them exactly. Fable's cost is not logged. | "Only when Jabran asks": `workflow-v2-draft.md:170`, `lead-decisions.md:777`. "Substantial new-Mac decisions need Fable approval": `docs/lead-memory/new-mac-lead-effort-decisions.md:16` (probation rule, 2026-11-21). "One Fable check per flow on judgement points": `docs/lead-memory/lead-decides-with-sources.md:12` (2026-11-29). Practice: at least 15 Fable runs in 11 new-Mac flows between 2026-12-02 and 12-05 (`v2-trial-measures.md:76-88`; lazy-lines 3). Usage: 63 % of the week spent with two flows open (`lead-decisions.md:1114`), 99 % on 2026-12-06 (BE `accounts-be-full-close/state.md`). Old Mac Payroll: no Fable. | One rule on the page. J-4. Fable tokens get their own number on the measures line. |
| WR-10 | Medium | The separate flow-lead session costs about three times a direct run and adds a relay. It is still the written rule and still in use on the new Mac. | 8.2 M and 30 agents (flow lead) against 2.5–3.0 M and 9–10 agents (direct) (`v2-trial-measures.md:48,62-66`; different scope sizes). Relay: the module lead gave the flow lead about 9, 11, 20 and 14 answers in four flows (`:82,85,86,87`). Rule: `workflow-v2-draft.md:58`, `lead-decisions.md:835`. The old Mac dropped it (`:933`) and merged 28 PRs in 53 h as one orchestrator. | One lead per Mac runs the stages directly. A second lead session only for a second flow running at the same time; it then holds the lead's full authority for that flow. J-6. |
| WR-11 | Medium | The brief template is 2 682 words, carries 16 dated quotes, contradicts itself and is stale. Real briefs on both Macs average about 750 words. | `docs/templates/brief.md:1` ("cut from `main`, PR into `main` (D-95)"; D-134 changed that, `lead-decisions.md:1135`); `:14` and `:87-90` (discovery is the builder's) against `workflow-v2-draft.md:90-92` (separate planner); `:38` (no time budget) against `workflow-v2-draft.md:147` (fix ≤ 45 min, flow ≤ 3 h); `:131` (about 150 words on wait loops). Briefs: 25 Accounts briefs mean 742 words; 19 Payroll slice briefs mean 754 words. Payroll's shape works: one plan, slice briefs that name the plan row and carry the last slice's hand-offs (`payroll-p1/briefs/brief-s13.md`). | Template ≤ 600 words of standing text: who you are, goal, decided rules with sources, scope, done rows, neighbour set, risk line, hand-back, never. No dates, quotes or decision numbers. Everything else links the page or a standard. Slice briefs point at plan rows. |
| WR-12 | Medium | The lessons register does not move. 44 of 59 entries are still Proposed or Trial. Trial lessons from 2026-11-20 carry no evidence. Five ids are used twice. One trial was never measured. | `docs/lessons.md:44-51` (L01–L08, Evidence "—"); `:76-80` against `:82-95` (L33, L34, L35, L37 used twice); `:135` and `:145` (L50 twice); L37 asked for `docs/process/slicing-comparison.md`, which does not exist. Counts: table 14 Convention / 16 Trial / 7 Proposed; sections 1 / 8 / 13. | Appendix C gives every open lesson a verdict and renumbers the duplicates. New lessons become suggested edits (Appendix D), not register rows. |
| WR-13 | Medium | Feedback is collected but does not change the templates. The same lesson comes back, and prose rules that failed are answered with more prose. | "Brief: unclear or missing" is counted per flow (18 in one flow, `v2-trial-measures.md:16`) but `review.md` and `done.md` have not changed since 2026-11-26 and `brief.md` since 2026-12-02. Repeats: wait loops at least 7 times (`docs/lessons.md:78,98,113,130`, `docs/templates/brief.md:131`); L43 twice (`:112,117`); L45 twice (`:121`); "script only checked with `bash -n`" three times (`v2-trial-measures.md:41,66,68`). | Appendix D. A repeat that prose did not stop becomes a check or a script (a shared wait script; the neighbour table). J-8. |
| WR-14 | Medium | The design-system work ran four independent review passes in 31 hours; each found a new set (77, 54, 74, 30). On code the workflow forbids a third review. The cause was checking by script and fixing copies, not the shared part. | App `docs/design/reviews/design-system-consistency-review-2026-12-07.md` (77), `…-fable-review-2026-12-07.md` (54), `…-independent-review-2026-12-08.md` (74), `…-verification-review-2026-12-08.md` (30); `docs/lessons.md:149,155` (L52, L54): "the 230-page sweep found nothing, while looking at screenshots found two real faults". Rule: `workflow-v2-draft.md:56` ("never a third review"). | Appendix A step 7 and §4: look at screenshots first; a fix goes into the shared part once. Spec and visual work gets one independent review and, on Jabran's word, one verification review. |
| WR-15 | Medium | Backend flows parked their App part in follow-up files. The last App batch grew to 89 needs, about 21 builder turns and 1½ days. | `docs/lessons.md:146`; `v2-trial-measures.md:88` (177 commits, 499 files). Origin: D-107 paused new-Mac App work (`lead-decisions.md:977`). PRINCIPLES 5 already says one feature = one backend lane + one App lane (`docs/PRINCIPLES.md:24`). | Backend first, its App slice right after; done when both are merged and tested together. D-107 has expired and is retired. J-7 for who owns which App area. |
| WR-16 | Medium | Who merges is unclear. The v2 draft says the integration lead merges after Jabran has seen the PR. D-112's standing merge ran out with the baton on 2026-12-01. Since D-134 each lead merges into `develop`. | `workflow-v2-draft.md:81`; `lead-decisions.md:1002-1005`, `:1135-1138`; BE `accounts-be-full-close/state.md` ("the module lead merges #78 into `develop`"). | Appendix A step 8 and 9: each lead merges its own flows into `develop` when the merge checklist holds; promotion to `main` only on Jabran's word. |
| WR-17 | Medium | The comparison's four decisions were never put on Jabran's list; they have been open for 9 days. | `workflow-comparison-2026-11-30.md:134-139`; `JABRAN-TODO.md` has no row for them (search for "comparison": no match). | Put section 6 of this file on JABRAN-TODO as one block. It replaces the comparison's four (mapping in section 6). |
| WR-18 | Low | "One fix round per review" (L49) works and should stop being a proposal. | Fix rounds before: 4, 3, 3 (`v2-trial-measures.md:82,85,86`). After: 1 in UI sweep, App batch, BE and App full close, request-lines, small-reads (`:80,84,87,88`; the two full-close state files). Payroll needed a second re-check in 4 of 18 slices, each for a new or still-open HIGH/MEDIUM, which L49 allows. | Convention. Cap: after two fix rounds the lead decides. |
| WR-19 | Low | A separate planner and builder on every flow (D-89 addendum) is not needed for small flows. Thin data: one flow. | small-reads: one engineer in three stops (plan → judge → red → fix), 0 HIGH/MEDIUM, 3 LOW (`v2-trial-measures.md:84`). Rule: `workflow-v2-draft.md:90-92`. | The builder plans and builds when the flow fits one context (≤ 50 %). A separate planner only above that. |
| WR-20 | Low | Time rules contradict each other and the boxes are not met. | `workflow-v2-draft.md:147` (fix ≤ 45 min, flow ≤ 3 h); `docs/templates/brief.md:38` (no time budget); `lead-decisions.md:1127` (step in at 50 % over). No new-Mac flow in section 2 finished inside 3 h. | Drop the boxes. The plan gives a time per stage; the lead steps in at 50 % over. Progress notes only for runs over an hour. |
| WR-21 | Low | Shared records have gone stale, and PRINCIPLES points at mechanisms that no longer exist. | Last change: `.review-channel/test-ledger.md` 2026-11-22, `.review-channel/claims.md` 2026-11-29, `docs/lead-memory/` 2026-11-30. `docs/PRINCIPLES.md:13,18,25,31` cite the test ledger, review tiers (D-46), the phase plan (D-53, D-61). | Retire the test ledger and claims (draft PRs and PROJECT-STATE show who works on what). Refresh the examples in PRINCIPLES when the page lands. Rules that bind agents live in the repo, not in lead memory (L25). |
| WR-22 | Low | The workflow has been changed by same-day addenda, which is how the contradictions got in. | D-81 took 12 addenda on 2026-11-24: the reviewer model changed twice (`lead-decisions.md:769` Fable high, `:777` Opus 5.5 high) and the fixer three times (`:769` same builder, `:775` new builder, `:778` same builder). The v2 draft's own rule (`workflow-v2-draft.md:181`: change only at a review point) was not used. | Appendix A §6 and Appendix D: changes to the page only at the weekly review point, one commit, both Macs. |

## 4. Answers to the six questions

### Q1. Is the two-track recommendation right?

| The comparison says | Verdict | Why / what changes |
|---|---|---|
| Money, books, security, legal → gated flow | Right | WR-05, WR-08: stack test and plan judge are where money bugs were caught |
| UI, refactor, infra, docs → lighter D-100 cycle | Right, with three additions | neighbour set (WR-04), look at screenshots first and fix the shared part once (WR-14), plan check when a shared part is touched (L40) |
| Pick the track by work type at the brief | Change | one flow, risk switch **per slice, by script** (WR-07) |
| Track A: one Opus 5.5 high review | Change | two seats on RISK slices (WR-02); the comparison was written before Payroll P1 ran that way |
| Re-check only after a HIGH | Change | RISK: re-check HIGH and MEDIUM fixes (WR-06) |
| Drop the flow-lead session; direct mode | Right | WR-10 |
| Drop planner ≠ builder for small flows | Right | WR-19 (thin data) |
| A scheduled daily full run | Right in aim | tie it to `develop` and to promotion (WR-04, J-5) |
| Drop 20-minute notes under an hour | Right | WR-20 |
| (not in the comparison) | Add | the plan judge as a named step; the stack test per slice group on the old Mac's own money flow; the feedback loop; a per-Mac token figure instead of an estimate |

### Q2. Overlaps and contradictions; one page; decisions retired
Contradictions: Appendix E (12 rows). The page: Appendix A. Retired decisions: Appendix F.

### Q3. The minimum measures line
Appendix B. Nine numbers at merge, two more at the weekly review.

### Q4. The feedback loop
Appendix D. Each finding class, brief gap, correction from Jabran and escaped defect becomes one suggested edit with a target file. Checks before template lines; template lines before page lines.

### Q5. Lesson verdicts
Appendix C. 44 open: **36 Convention, 2 Trial, 6 Drop.** They fold into about 12 lines on the page and templates. The second L50 becomes **L55**; four more duplicate ids are renumbered L56–L59.

### Q6. The review cost rules

| Rule | Verdict | Change | Evidence |
|---|---|---|---|
| Two reviews on money and security | **Keep, narrow, same on both Macs** | only RISK slices; two different angles; round 1 only; one seat runs tests; no re-stamp after a clean merge of `develop` | WR-02 |
| Fable only when Jabran asks | **Keep the sentence; fix the practice** | one standing ask (J-4) or none; Fable tokens logged | WR-09 |
| One fixer round per review | **Keep; make it a Convention** | re-check covers HIGH and MEDIUM on RISK slices; LOWs become backlog rows; after two rounds the lead decides | WR-06, WR-18 |
| (add) One judge on the plan, once | **Add** | RISK always; NORMAL when over a day or a shared part | WR-08 |
| Reviewers do not re-run the builder's tests | Keep | — | `WORKFLOW.md:119` (17 of 25 review runs were repeats) |

## 5. What stays different between the Macs (machine, not process)

| | Old Mac (36 GB) | New Mac (16 GB) |
|---|---|---|
| Gradle | 2 slots per repo through `scripts/gradle-job.sh` | one heavy job at a time (Gradle or simulator) |
| Checkouts | worktrees under `NeoERP-worktrees/` | the two checkouts, one flow branch per repo |
| Also runs | the test stack, the end-of-day full run, promotion builds | — |
| Parallel flows | yes, when they share no files | BE and App flows side by side only when the machine allows |

## 6. Decisions for Jabran

| # | Decision | Recommendation | Reason |
|---|---|---|---|
| J-1 | Adopt the one page (Appendix A) on both Macs on the same day. WORKFLOW.md and the v2 draft go to the archive. The D-100 addendum's exception ends. Risk is set per slice by the script. | **Yes** | Four sources, 16 400 words, 12 contradictions (WR-01). Both Macs already work in the page's shape. Replaces the comparison's decision 1. |
| J-2 | RISK slices get two reviewers in round 1 (correctness; security and rights), same commit, in parallel. Everything else gets one. | **Yes** | The second seat found blocking findings in 12 of 15 Payroll slices and shares few findings with the first (WR-02). Cost under 15 % of a risk flow. Changes "one is enough" (2026-11-27). |
| J-3 | On RISK slices the asking reviewer re-checks the fix of each HIGH and MEDIUM, once. Elsewhere the failing-first test proves a MEDIUM. | **Yes** | Fixes caused or left open 17 % of Phase 4's HIGH/MEDIUM findings; 28 % of Payroll re-checks returned FIX (WR-06). Changes D-81 addendum 12 for RISK slices only. |
| J-4 | Fable: keep "only when Jabran asks", and grant one standing ask: Fable judges the plan of a RISK flow once. All other judging and every review is Opus 5.5 high. Weekly cap as today (plan under 40 %, stop at 45 %). Look again after 5 flows with the Fable token numbers. | **Yes, with the cap** | The judged plans gave 0 HIGH/MEDIUM in review in 4 of 4 BE flows (WR-08). But Fable's cost was never logged and Opus was never tried as judge on the same work, so the standing ask is on trial, not settled (WR-09). The other choice, Opus as judge everywhere, is cheaper and unproven. |
| J-5 | Full runs: one per repo on `develop` at the end of a day when it moved (old Mac, a script, no agent), and one before each promotion to `main`. A red goes to the origin flow's lead as an escaped-defect row. | **Yes** | At least 8 reds on `main` plus 4 stale tests in 8 days, each found by a later builder (WR-04). Changes D-106. Replaces the comparison's decision 2. Today's run time is not recorded (last figure: 8–12 min per repo, 2026-11-22). |
| J-6 | No separate flow-lead session. One lead per Mac runs the stages directly. | **Yes** | About a third of the tokens and no relay (WR-10). Replaces the comparison's decision 3. |
| J-7 | Ownership: the lead that owns a module owns it in both repos (Accounts: new Mac; HR and Payroll: old Mac). Shared parts (design system, `shared/**`, gate scripts) have one named writer at a time: today the new Mac for the shared components. Backend slice, then its App slice; no "App later" batch. | **Yes** | The 89-need batch (WR-15); D-107's collisions. Replaces the comparison's decision 4. |
| J-8 | Measures and feedback: the measures line (Appendix B) is part of the merge step on both Macs. The lessons register closes with the verdicts in Appendix C. New lessons are suggested edits (Appendix D), reviewed once a week. | **Yes** | The old Mac logs nothing, the new Mac no tokens (WR-03); 44 lessons open, repeats not stopped (WR-12, WR-13). |

## 7. Data gaps

- Old-Mac tokens and agent counts: none since 2026-11-26 (Payroll P1, design system #115 included).
- New-Mac tokens: none after 2026-11-28. Fable's share: never split out.
- Defects found after merge: `escaped-defects.md` has no row after 2026-11-22; the v2 money flows still read "none yet".
- The result of a full Accounts run at the close: not found in the records I read.
- Minutes Jabran waited, and minutes flows waited for him: not logged.
- No like-for-like run. One reviewer against two, Fable against Opus as judge, and one Mac's way against the other's were never tried on the same work.
- Payroll per-slice time comes from commit times only. Payroll finding counts come from verdict lines; overlap between the two seats was compared in three slices, not all.
- Today's full-run time per repo is not recorded.

---

## Appendix A. The proposed one-page workflow

> Replaces `WORKFLOW.md` and `docs/process/workflow-v2-draft.md`. Lines marked (J-n) wait for that decision.

# NeoERP workflow (one page · both Macs)

Read `docs/PRINCIPLES.md` first. This page says how a flow runs. What good work looks like is in the standards: `docs/domain/RULES.md`, the design system, each repo's `ARCHITECTURE.md` and `AGENTS.md`, `docs/operations/verify.md`, `docs/qa/qa-guide.md`. Why a rule exists is in `lead-decisions.md`; briefs never quote decision numbers as rules.

## 1. Who

| Who | Does | Does not |
|---|---|---|
| Jabran | product scope; money and legal rules the sources don't settle; design approval; promotion to `main`; changes to this page | — |
| Lead (one per Mac) | writes the brief, starts agents, checks hand-backs against the done list, decides from sources, merges its flows into `develop`, writes the measures line | build, review or test |
| Agents | one stage each, fresh, titled `<BE\|App> <role> · <model> · <flow>`; write one repo, read both | start helper agents; push |

Models: Opus builds and reviews. Sonnet does fully decided or mechanical work and re-tests. Fable only on Jabran's word (J-4).
Owner: the lead that owns a module owns it in both repos. A shared part (design system, `shared/**`, gate scripts) has one named writer at a time (J-7).

## 2. Risk switch (per slice, by script)

A slice is **RISK** when `risk-check.sh` flags its planned paths, or it changes: posting, ledger, pay or tax calculation, payments, balances; sign-in, step-up, permissions, company isolation, encryption; a migration; a gate script; statutory output; how typed amounts or dates are read. Otherwise it is **NORMAL**. The lead may raise a slice to RISK, never lower it.

## 3. The flow

| # | Step | Every slice | RISK adds | Done when |
|---|---|---|---|---|
| 1 | Brief (lead) | goal, decided rules with sources, scope edges, done rows, neighbour set, risk line | rules check first: official sources, what already exists, stack blockers (release flag, migration numbers, seed users) | no open question; new screens and contracts approved |
| 2 | Plan (builder; a separate planner only when the flow is bigger than one agent's context) | every caller in both repos; test table; tester steps with their data and expected results | action × state table; worked numbers for every formula | `docs/agents/<flow>/plan.md` |
| 3 | Plan check | one Opus read (~10 min) when the flow is over a day or touches a shared part | always: one judge, once | gaps are in the plan; judged again only if scope changed |
| 4 | Build | a behaviour change starts with a tests-only red commit; own tests + neighbour set + compiles run once, at the end | seed, acceptance and load scripts run on the stack | every done row has evidence from this run |
| 5 | Review, round 1 | one fresh Opus; a finding is CONFIRMED (file:line and the failure) or PLAUSIBLE | two seats in parallel on the same commit: correctness; security and rights. One seat runs tests (J-2) | `Verdict:` line; CONFIRMED HIGH/MEDIUM block |
| 6 | Fix, one round | failing-first test per finding; the same builder, or a fresh Sonnet for mechanical fixes; LOWs become backlog rows | the asking seat re-checks the fix of each HIGH and MEDIUM, once (J-3) | a new HIGH/MEDIUM opens one more round; after two rounds the lead decides |
| 7 | Real test | changed screens: look at screenshots first (390 and 1440, dark once), then the simulator; an iOS look when frame, scroll or keyboard changed | API or simulator test on the real stack (current `develop`, seeded data) for each slice group that completes a user action; a money fix is re-tested on the stack | every step PASS, or a finding back to step 6 |
| 8 | Merge (lead) | take `develop` in; neighbour set and compiles green on the result; spot-check two done rows; measures line; merge commit | money invariants; `risk-check-test` | PR merged into `develop` |
| 9 | Promote | `develop` → `main`, both repos, on Jabran's word, after one full run per repo | — | device-test build |

## 4. Always

- Branch from `develop`; draft PR at the first push. Backend first, its App slice right after. A feature is done when both are merged and tested together.
- Tests are targeted: the touched classes plus the neighbour set (table in each repo's `docs/operations/verify.md`). Whole-suite runs: on `develop` at the end of a day when it moved, and before promotion (J-5).
- A fix to a shared part goes into the shared part once, with every user of it named.
- Decide from sources, in this order: law and official sources; industry practice (named systems; concepts, not copies); our rules and approved designs. Record the decision with its source. To Jabran: one question with a recommendation.
- One done list per flow. A tick means verified in this step. Hand-backs are at most 10 lines and end with "Brief: unclear or missing — …".
- No agent past about 50 % context: split the stage. Start new work up to 99 % of the plan limit, then finish the step and hand off.
- Machines: the old Mac (36 GB) runs Gradle slots, the test stack and the full runs; the new Mac (16 GB) runs one heavy job at a time. Use `scripts/gradle-job.sh` and the wait script; never write a wait loop. Stack and simulators are up only while someone tests.
- Never: a secret file opened or printed, `--no-verify`, a force push, AI attribution, a GitHub workflow, an applied migration edited.

## 5. Records

| Record | Holds |
|---|---|
| `PROJECT-STATE.md` | flows in flight, heads, next work |
| `docs/agents/<flow>/` in the repo | brief, plan, done list, decisions, review files, state |
| `docs/process/measures.md` | one line per merged flow |
| `docs/process/escaped-defects.md` | every defect or red found after merge, with its origin flow |
| `docs/process/skill-edits.md` | feedback as suggested edits to checks, templates and this page |
| `docs/backlog.md`, `lead-decisions.md`, `docs/inbox/` | later work; decisions (history); messages between the Macs |

Measures line: date · flow · PR · Mac · R/N · size · wall h (waiting h) · agents · tokens M (Fable M) · review round 1 H/M/L · fix rounds (fix-caused) · real-test H/M · first pass y/n · Jabran asks · brief gaps.

## 6. Changing this page

Only at the weekly review point, with Jabran's yes, both Macs in one commit. A new line names the number behind it and the line it replaces. The page stays one page. Templates carry no dates, quotes or decision numbers.

*(end of the page)*

### The neighbour set (goes into each repo's `docs/operations/verify.md`, not onto the page)

| The change touches | Also run |
|---|---|
| shared text, string formats, fonts, a shared component's layout | every `*SizeTest` and the a11y baselines (L43) |
| any App production code | the whole `:build-rules:jvmTest` at the end of each builder turn; the i18n checks when a string literal was added (L43, L48) |
| a bean, call, harness or fixture that other tests fake or use | every class that fakes or uses it, found by grep (L48) |
| `db/migration/**` | `DatabaseGuardCatalogueTest`, migration-head and upgrade tests, architecture tests (L46) |
| a guard's source list (RLS policies, GRANTS, step-up inventory, critical actions) | the test classes that read that list (L50) |
| a contract or its examples | the producer's `…examples.*` tests and the App's mapping tests (L48) |
| a screen | every test class that asserts that screen, not only the plan's list (L45) |
| a new job or path in a service | the packages that own cross-cutting coverage tests, e.g. `OwnerOwnPathsCoverageTest` (L44) |
| iOS or Android test sources | the test-source compile for that target |

## Appendix B. The measures line

File: `docs/process/measures.md` (new; `.review-channel/v2-trial-measures.md` closes as history). One row per merged flow, written by the lead in the merge step. Fixed columns; "n/l" is not allowed.

| # | Field | Group | Where it comes from |
|---|---|---|---|
| — | date · flow · PR · Mac · R or N | identity | lead |
| 1 | size: files, lines added / removed | — | `git diff --shortstat <base>...<head>` |
| 2 | wall hours, brief commit → merge; of which waiting (Jabran, machine slot) | cost | git times; the lead notes waits |
| 3 | agents (count) | cost | lead |
| 4 | tokens in M: total, and Fable apart | cost | each agent's usage line at hand-back |
| 5 | review round 1: HIGH / MEDIUM / LOW confirmed | quality | review files |
| 6 | fix rounds; findings caused by a fix | quality | review and re-check files |
| 7 | real test: HIGH / MEDIUM found after review | quality | tester file |
| 8 | first pass: round-1 verdict ACCEPT y/n; merge check green at first try y/n | reliability | review file; merge run |
| 9 | Jabran asks; brief gaps | reliability, feedback | lead; "Brief: unclear or missing" lines |

Filled at the weekly review, per origin flow, from `escaped-defects.md`: **10** defects found after merge; **11** reds caused on `develop`.

Example: `2026-12-10 | payroll S18 approval limits | BE#NN | old | R | 41 files +2 100/−300 | 3.2 h (0.4) | 5 | 1.9 M (Fable 0) | 0/2/5 | 1 (0) | 0/1 | review n, merge y | 0 asks, 2 gaps`

Fields 1 and 2 can come from a small script instead of by hand (L27, Trial).

## Appendix C. Verdict per open lesson

Line numbers are `docs/lessons.md`. "Lives in" says where the rule goes; most fold into a line that already exists.

| Id (new id) | Lesson, short | Verdict | Lives in / reason |
|---|---|---|---|
| L01 | retest only what a fix touched | Convention | page step 7; used in every flow since D-97 |
| L02 | Sonnet testers in small chunks | Convention, changed | tester template: at most 2 device steps per Sonnet tester; Opus for a first look at new screens (`v2-trial-measures.md:88`) |
| L03 | repeat faults become build rules | Convention | Appendix D target 1; `:build-rules` now holds 127 tests |
| L04 | reviewers load one checklist, not a copy in each brief | Convention | `docs/templates/review.md` is that checklist; briefs link it |
| L05 | fix the shared component, not the one screen | Convention, merged into L54 | page §4 |
| L06 | iOS-only checks become JVM tests where possible | Convention | Appendix D target 1; L31 keeps the device look |
| L07 | lead reads small things itself, big reads go to an agent | Convention | lead habit (memory) |
| L08 | grant simulator access when a device boots | Drop | a line in `tester.md`, not a lesson |
| L20 | a separate verifier signs each merge batch | Drop | not used since Phase 4; merge waits were 18 % of lane time; replaced by the two-row spot-check |
| L21 | a fix needs a failing-first test | Convention | page step 6 |
| L22 | reviewers write a failing test per finding and re-run the builder's tests | Drop | replaced by CONFIRMED/PLAUSIBLE and "reviewers don't re-run" |
| L25 | binding rules live in the repo; a new rule deletes the old text | Convention | page §6; WR-01 and WR-02 are what happens without it |
| L26 | expected results written from the rules, not from the code | Convention, changed | page step 2: tester steps and expected results are written in the plan, with the rule id and the seeded rules (`v2-trial-measures.md:58`) |
| L27 | scorecard numbers from scripts | **Trial** | Appendix B fields 1–2 by script; check after 5 flows |
| L28 | link-and-claim check of guide files each batch | Drop | never ran; a dead-link check belongs in the weekly review |
| L30 | Projects coordinator as lead | Drop | no evidence in 19 days; the nearest try (flow-lead session) cost about 3× |
| L31 | iOS look for frame, scroll, keyboard changes | Convention | page step 7; iOS-only crashes in pickers and BP3 (`v2-trial-measures.md:74,78`) |
| L32 | clean up after builds and tests | Convention | page §4, machines |
| L33, table row (**L56**) | a money fix asks "where else?" across document types before review | Convention | done list row "where else?" |
| L34, table row (**L57**) | a finding that predates the flow goes to the backlog | Convention, merged into L49 | page step 6 |
| L35, table row (**L58**) | builders never write wait loops | Convention, as a script | merged with L39; prose failed at least 7 times |
| L38 | small checks in the warm cache; one heavy job on the new Mac | Convention | section 5 |
| L37, table row (**L59**) | never `cat` a token file | Convention | a security guardrail, not a trial; brief template "Never" |
| L33, section | one Gradle lock per repo | Convention | section 5 (old Mac; the new Mac runs one heavy job) |
| L34, section | Gradle slots with their own home | Convention | section 5 (old Mac); in daily use in the Payroll briefs |
| L35, section | agents write their own report files; hand-backs ≤ 10 lines | Convention | page §4 |
| L36 | self-check table, fix with its test, gate-format reviews, all targets compiled, neighbours | Convention | its five parts already live in the done list, L21, `review.md`, the brief and the neighbour set |
| L37, section | slice by service (A/B/C trial) | Drop | never measured; `slicing-comparison.md` was not written. The rule that held: a slice fits one agent's context |
| L39 | agents stop their own background waits | Convention, as a script | with L58 |
| L40 | plan check before big flows | Convention | page step 3; two positive uses (layouts-focus, the judged Accounts plans) |
| L41 | rules check and real-stack test for HR flows | Convention, widened | every RISK flow; stack test per slice group (WR-05) |
| L42 | edge cases stop after two failed simulator rounds | **Trial** | one source flow, no later record; check on the next two UI flows |
| L43 | shared text or layout change runs the size tests | Convention | neighbour table; seen again on 2026-11-29 |
| L44 | settle stack blockers at the plan gate | Convention | page step 1 |
| L45 | final run covers every test of the touched screens | Convention | neighbour table, with L48's wording ("asserts the touched code", not "by package") |
| L46 | a migration change runs the guard catalogue test | Convention | neighbour table |
| L47 | security gate tests use real seeded data and a stale sign-in; assert "no trace" | Convention | a security guardrail, not a trial; review and brief templates for RISK slices |
| L48 | briefs must not contradict the targeted-test rule (+ machine notes) | Convention; machine notes become a script | page §4; the wait and busy checks go into one script, not into 30 lines of prose |
| L49 | one fixer round per review | Convention | page step 6 (WR-18) |
| L50 (first, guard lists) | a change to a guard's list runs the tests that read it | Convention | neighbour table. **Keeps the id L50** |
| L50 (second) → **L55** | a feature is done when BE and App are both merged | Convention | page §4 (WR-15) |
| L52 | visual work: look at screenshots first | Convention | page step 7 (WR-14) |
| L53 | "Don't spawn sub-agents"; whitespace check after a broad replace | Convention (first part); the `git diff -w` check stays on trial for bulk edits | page §1; hand-back line for bulk edits |
| L54 | a shared part exists once | Convention | page §4 |

Tally: **36 Convention, 2 Trial (L27, L42), 6 Drop (L08, L20, L22, L28, L30, L37 section).**
Renumbering: second L50 → L55; table rows L33 → L56, L34 → L57, L35 → L58, L37 → L59 (the section entries keep their ids, because WORKFLOW.md and the memory files cite those).

## Appendix D. The feedback loop

**Rule: a lesson is a suggested edit, or it is nothing.** One row per item in `docs/process/skill-edits.md`:

| date | source (flow + finding id, or Jabran's words, at most 15) | miss class | target file | the edit (the exact line to add, change or delete) | status (proposed / applied `<sha>` / rejected: why) |
|---|---|---|---|---|---|

| What comes in (it already exists in every flow) | Who writes the row | When |
|---|---|---|
| "Brief: unclear or missing — …" at the end of each hand-back | lead | at the hand-back |
| the fixer's "how it was missed and why" per finding | lead | at the fix hand-back |
| an invalid finding (reviewer was wrong) | lead | at triage |
| a correction from Jabran | lead, in the same turn | at once |
| an escaped defect or a red on `develop` | origin flow's lead | when the row is logged |
| a machine slip (overlapping runs, leftover waiters) | lead | at the hand-back |

**Targets, in this order.** The first one that fits wins.

1. **A check**: a test, a build rule, a script. The agent cannot forget it.
2. **A template line**: `docs/templates/brief.md`, `review.md`, `tester.md`, `done.md`, or a repo's `AGENTS.md`.
3. **The workflow page.**
4. **`docs/PRINCIPLES.md`.**

| Who applies | What | When |
|---|---|---|
| the lead, at once, then tells the other lead | targets 1 and 2 | the source is a HIGH, a correction from Jabran, or the **second** row with the same miss class and target |
| nobody yet | targets 1 and 2 | first time, not a HIGH: the row stays "proposed" |
| both leads, one commit, after Jabran's yes | targets 3 and 4 | the weekly review point only |

**Miss classes** (from `phase4-rework.md`, so old and new numbers compare): 1 brief silent or unclear · 2 builder missed the brief or spec · 3 missing or weak test · 4 platform or build · 5 regression · 6 security or company scope · 7 money or format · 8 gate or process · 9 seam (BE↔App, or a test seam) · 10 caused by a fix.

**Budgets.** Brief template ≤ 600 words of standing text, review template ≤ 400, the page one page. An edit that goes over removes or merges a line in the same commit. Templates carry no dates, quotes or decision numbers; the history is the skill-edits row.

**Weekly review point** (or at a module close), one lead, about 30 minutes: count the week's rows by miss class and target; apply or reject every "proposed" row older than a week; for each line added in the last two weeks say keep, change or drop from its numbers in `measures.md` (PRINCIPLES 8); send Jabran at most 10 lines.

Three rows this would have produced:

| Source | Target | Edit |
|---|---|---|
| wait loops left running, at least 7 times (L35 row, L39, L48) | 1: a shared wait script next to `gradle-job.sh` | brief template: "Wait with the wait script. Never write a loop." Delete the 150 words at `brief.md:131`. |
| Jabran 2026-12-09: "Is it not the code you check instead of screenshot?" | 2: `tester.md` and the brief template's visual line | "Look at a screenshot of each changed page at 390 and 1440, dark once, before any script sweep. List the pages you looked at." |
| seed scripts only checked with `bash -n` (spreading 1, S5, allocations, Payroll seed) | 2: done list template, build row | "A script the flow adds has run on the stack; paste its last line." |

## Appendix E. Where the sources contradict each other

| # | Topic | Source A | Source B | The page says |
|---|---|---|---|---|
| 1 | Which document rules | `WORKFLOW.md:3`: v2 wins. `AGENTS.md:3`: follow WORKFLOW.md | `workflow-v2-draft.md:1`: old Mac keeps WORKFLOW.md. `CLAUDE.md:17`: old Mac follows neither. `lead-seats.md:20`: old-Mac seats follow D-97 | one page, both Macs |
| 2 | Reviewers on money and security | two: `PRINCIPLES.md:15-17`, `WORKFLOW.md:124,349,353` | one: `WORKFLOW.md:122`, `workflow-v2-draft.md:140`, `lead-decisions.md:932` | two seats on RISK slices (J-2) |
| 3 | Re-check after a fix | "two review rounds per checkpoint": `WORKFLOW.md:161` | "MEDIUM: no re-review; never a third review": `workflow-v2-draft.md:56`. Practice: Payroll up to re-check 3 | step 6 (J-3) |
| 4 | Branch base | `phase/*`: `WORKFLOW.md:128,227,353`. `main`: `workflow-v2-draft.md:105`, `brief.md:1`, `done.md:1`, `review.md:1` | `develop`: `lead-decisions.md:1135` (D-134) | `develop`; promotion to `main` |
| 5 | Full runs | one per merge batch before push: `WORKFLOW.md:227` | only when Jabran asks: `workflow-v2-draft.md:151`, D-106 | end of day on `develop` when it moved; before promotion (J-5) |
| 6 | What a builder runs | touched services' full suites + architecture tests: `WORKFLOW.md:129` | only tests it wrote: `workflow-v2-draft.md:151`. Always-run set: `brief.md:46-48`. "No new rule": `lessons.md:130` | touched classes + neighbour set |
| 7 | Who runs a flow | a flow-lead session per flow; the module lead never builds or tests: `workflow-v2-draft.md:58` | orchestrator lead, no flow-lead session: `lead-decisions.md:924-933` | one lead per Mac (J-6) |
| 8 | Planner and builder | discovery is the builder's first step: `lead-decisions.md:764`, `brief.md:14,87` | separate agents: `lead-decisions.md:841`, `workflow-v2-draft.md:90-92` | the builder plans unless the flow is bigger than one context |
| 9 | Who fixes | the same builder, resumed: `lead-decisions.md:778`, `PRINCIPLES.md:27` | a new builder: `lead-decisions.md:775`. A fresh Sonnet: `:823` | same builder, or a fresh Sonnet for mechanical fixes |
| 10 | Fable | critical problems only: `WORKFLOW.md:147`. Only when Jabran asks: `workflow-v2-draft.md:170` | second reviewer on tier 2: `WORKFLOW.md:124`. Judge of new-Mac decisions: lead memory (WR-09) | J-4 |
| 11 | Records per flow | "Do not create routine `review.md`, `done.md`": `WORKFLOW.md:104` | done list and review file required: `workflow-v2-draft.md:126,137` | §5 |
| 12 | Time | boxes (fix ≤ 45 min, flow ≤ 3 h): `workflow-v2-draft.md:147`; `WORKFLOW.md:173` | "No time budget": `brief.md:38` | no boxes; the lead steps in at 50 % over the plan's time |

Also: "G2" is the build gate in `workflow-v2-draft.md:69` and the plan judge in every Accounts flow since 2026-12-02 (WR-08). Parallel work is "by default" in `workflow-v2-draft.md:148` and "in sequence" in `:123`; section 5 makes it a machine rule.

## Appendix F. Decisions the page retires, and where WORKFLOW.md's other sections go

"Retired" means: the entry stays in `lead-decisions.md` as history with a line "folded into the workflow page <date>"; nobody cites it as a rule.

| Decision | What happens | Note |
|---|---|---|
| D-81 and its 12 addenda (v2 direction) | Retired | surviving rules are on the page; addenda 1, 7, 9, 10 contradicted each other within a day |
| D-86 (cost rules) | Folded | Sonnet for mechanical work; 50 % context |
| D-87 (done list) | Folded | page §4; template stays |
| D-88 (one flow at a time, in order) | Retired | BE-then-App stays; "one at a time" is the 16 GB machine rule |
| D-89 and addendum (flow-lead session; planner ≠ builder) | Retired | kept: a fresh agent per stage, agent titles (J-6) |
| D-92 (new Mac works in the checkouts) | Folded | section 5 |
| D-93 (draft PR per branch) | Folded | page §4 |
| D-94, D-95 (branch trees; flows into `main`) | Retired | replaced by D-134 |
| D-97 (the gated flow) | Retired | its stages are the RISK column |
| D-100 and the 2026-11-28 addendum | Retired | the orchestrator role is page §1; the exception ends (J-1) |
| D-101, D-106 (no full gate) | Retired | replaced by steps 8–9 and the end-of-day run (J-5) |
| D-102 (decide from sources) | Folded | page §4 |
| D-104 (reviewed gate-file changes land) | Folded | moves to `verify.md`; weakening a check stays Jabran's |
| D-107 (new Mac pauses App work) | Retired | expired 2026-12-01 |
| D-112 (standing merge for the old-Mac lead) | Retired | expired with the baton; replaced by step 8 |
| D-132 (fewer loops) | Folded | scope complete in plan r1; targeted tests; one fix round |
| D-134 (`develop`) | Folded | steps 8–9 |
| Older, cited by WORKFLOW.md or PRINCIPLES: D-46 (review tiers), D-47 (gate scope), D-49 (who tests), D-51 (speed rules), D-53 (phase plan), D-61, D-65 | Retired with WORKFLOW.md | D-46's idea survives as the risk switch |
| Older, kept as a line: D-56 (usage 99 %), D-67 (brief-gap line), D-69 (automate what repeats) | Folded | page §4, Appendix D |
| Product and domain decisions (D-82–D-85, D-90, D-91, D-96, D-98, D-99, D-103, D-105, D-108–D-111, D-113–D-131, D-133) | Stay | not process. D-114 and D-120 stay linked from the brief template |

| WORKFLOW.md section | Goes to |
|---|---|
| One owner per record; task checkpoint fields (`:12-110`) | page §5; `state.md` in the flow folder |
| Working mode, models, review tiers, speed rules (`:112-152`) | page §1–§4; the rest retired |
| Guardrails against agent loops (`:154-179`) | page step 6 and §4 |
| Checkpoints, docs are part of done, test scope (`:181-242`) | done list template; the neighbour table in `verify.md` |
| UI quality gates (`:244-277`) | App `AGENTS.md` and the design standards (they say what good looks like) |
| Builder scope (`:279-294`) | brief template, scope block |
| Context limit and handoff (`:296-310`) | `docs/process/lead-seats.md` |
| QA rounds, secrets note, money guardrails, two Macs, standing merge, builder and test Mac (`:336-356`) | `docs/qa/qa-guide.md`; the "Never" line and BackEnd `AGENTS.md` for the tracked secret files; PRINCIPLES 3 and 7; section 5 of this review |
