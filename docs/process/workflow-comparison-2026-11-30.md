# Workflow comparison: old Mac (D-100) vs new Mac (workflow v2) · 2026-11-30

Asked by Jabran 2026-11-28 (backlog "Workflow comparison"). Paper only: built from records, no new runs.
Owner: old-Mac lead. Numbers first (PRINCIPLES 8). Where data is missing, it says so.

## 1. The two ways in one table

| | Old Mac (D-100, from 2026-11-26) | New Mac (workflow v2: D-81, D-86–D-89, D-97, D-107) |
|---|---|---|
| Lead's job | Orchestrator: brief, start agents, check hand-backs, merge | Module lead writes the brief; stages run by a flow-lead session (D-89) or, since be-fixes, by the module lead directly ("direct" mode) |
| Unit | A slice per repo, batched | One flow = one sub-feature, built in full, no splitting (D-97) |
| Stages | Builder → one fresh review → fix → re-check only after a HIGH; simulator per agreed plan. Borrowed from v2 since 11-28: plan check for big flows (L40), rules check + real stack for HR (L41) | Rules check → Architect plan → G1 → Engineer → G2 → Reviewer → G3 → Improver → (App: plan refresh, Engineer, Reviewer, Improver) → simulator / API test on the real stack → final approval |
| Agents | 3–5 per flow (estimate from the file sets: plan check, builder, reviewer, fixer, tester for screens) | 9–15 per BE flow in direct mode; 23–30 in the full flow-lead runs |
| Parallel | Yes: several flows side by side in worktrees | No: one flow at a time, BE then App (D-88, D-97) |
| Records | Brief, report, review, decisions per flow in the repo; no token log | Brief, plan, done list, decisions, review, test results, plus a measures line with tokens and wall time |
| Work done in this window | App refactors (module split A-core, M0–M2), design-system (forms, dates, layouts-focus, top bar), brand, HR-0, gate fixes; later budgets (BE) after the handover | Accounts money BE flows: spreading 1–2, be-fixes, own-journal switch, approval limits S5–S6, allocations |

**The two Macs did different kinds of work.** The new Mac did money rules on the BackEnd. The old Mac did App refactors, UI and brand. So the comparison below is not like for like; section 4 sorts it by work type.

## 2. What was measured

### Old Mac, D-100 (App main, 2026-11-27 17:00 → 2026-11-29 22:00)
Source: `git -C NeoERP-App log origin/main --merges`, review files in `NeoERP-App/docs/agents/{core-modules,core-design-system,brand-loader,hr-0}`.

- **28 App PRs merged** in ~53 h (#21–#48), plus BE #25/#26 (docs, gate pins) and the realtime/design-system/gate-fixes feature PRs it carried to `main` (#10, #12, #13, #19).
- **Wall time, first commit → merge** (builder start is earlier; add roughly 15–60 min): median about **1 h** for real flows.
  Examples: M2 (241 files) 1 h 40 m; M1b (231) 1 h 28 m; M1 (475) 2 h 03 m; brand loader 1 h 02 m; HR-0 (159) 27 m; layouts-focus part 1 5 h 13 m (4 simulator rounds); forms (526 files) ~12 h incl. the night.
- **Reviews:** 22 review files; 14 FIX, 8 ACCEPT. A grep count gives about **1 HIGH** (android-state) and **~22 MEDIUM**, the rest LOW. Approximate: the files do not share one table format.
- **Second review rounds:** 3 flows (m0b, forms, layouts-focus).
- **Simulator rounds:** forms 2, layouts-focus 4 (two of them on one iPad keyboard edge case → L42).
- **Tokens: not logged.** No measures line was written for old-Mac flows after 11-26. This is the biggest gap in the comparison.
- **Main red after a merge: 5 incidents in 2 days**, plus one latent fault:

| Incident | Cause | Repaired by |
|---|---|---|
| 6 size tests red after dates #23 + forms #22 | shared text/layout changed; size tests not run (L43) | #25 size-baselines |
| View-model rule + allocation baseline red | spreading pages from #16 used `remember`; baseline keyed on old text | #26 main-red-2 (its review found 1 more MEDIUM) |
| 6 tests red (2 already red before 11-28) | stale expectations and stale baseline lines after dates, forms, layouts-focus | #32 main-red-3 |
| nb/da date scene test | dates G3 format change | #34 |
| `HardcodedUiTextTest` | lead's own Dock fix #44 added a literal; only the brand test ran | inside #45 |
| (latent) iOS/Android test sources did not compile | old: coroutines-test only on the JVM classpath; nobody compiled test sources for iOS/Android | #40 |

  All were **test seams, baselines and stale expectations**. None was a product or money defect. All come from "targeted tests only" at merge (D-106) without a rule for which neighbouring tests a change must run.

### New Mac, v2 (BackEnd main)
Source: `.review-channel/v2-trial-measures.md`, `git -C NeoERP-BackEnd log origin/main --merges`.

| Flow | Mode | Agents | Tokens | Wall (start → merge) | Review HIGH/MED | Found by API/sim test | Jabran |
|---|---|---|---|---|---|---|---|
| spreading flow 1 `schedule` | flow lead, full | ~23 | not logged | not logged | 1 / 1 | 5 tester findings (F1–F5), 1 evidence-upload 500 | Q1–Q6 (3 changed by him) + G4/G5/G7/G8 |
| spreading flow 2 `change` | flow lead, full D-97 | 30 | 8.2 M | 33 h incl. night | BE 2 H + re-check 1 H; App 1 H | **3 real HIGH money** + 11 MED, then 1 HIGH in the re-test | Q1/Q2 (FC-21/22); ~1 h wait on the cap decision |
| be-fixes | direct | 9 | 2.84 M | ~4 h 50 m | 0 / 3 | 2 MED | 0 rule questions (he corrected the lead for asking 3) |
| own-journal-switch | direct | 10 | 2.53 M | ~3 h 45 m | 0 / 0 | 1 MED | 0 |
| approval-limits S5–S6 | direct | 9 | 3.0 M | ~6 h 50 m | 1 / 1 | load target missed (3 causes) | 0 |
| allocations | flow lead | 15 | 4.8 M | ~9 h 40 m (~2 h waiting) | 0 / 7 (two reviews) | 1 MED + 3 script bugs | 1 (release); ~2 h wait on Q-1/Q-2 |

- **4 BE flows merged in ~28 h** (be-fixes → allocations), one at a time.
- **Direct mode cost about a third of the full flow-lead run** (2.5–3.0 M and 9–10 agents vs 8.2 M and 30), on smaller scopes.
- **Main red:** be-fixes broke `Phase2ApiSuiteTest` (an outside call not covered by its targeted set); S5 then found 4 stale tests on `main` (export mock, migration head ×2, user route parity from realtime, an old-Mac merge). Same cause as on the old Mac: targeted sets that miss neighbours.
- **After merge:** "none yet" for every v2 money flow. Too early to call: the Accounts full run is still owed (D-101 known gap, release-gates row).

### The v2 trial before D-100 (old Mac flow leads, 2026-11-24/25)
Small App/BE flows (realtime, mock-backend, a11y-checks, contracts) ran v2-light: 1 builder + 1 Opus high reviewer, **0.55–0.8 M tokens, 37–76 min each, 0 HIGH, 1–3 MEDIUM**. This is the closest thing to a token figure for the old Mac's kind of work. A D-100 flow has about the same agents (plus a plan check or a tester), so **an estimate of ~0.7–1.5 M tokens per old-Mac flow** is reasonable. It is an estimate, not a measure.

## 3. Comparison by criterion

| Criterion | Old Mac (D-100) | New Mac (v2) | Evidence |
|---|---|---|---|
| Speed (start → merge) | **Faster**: ~1–2 h per flow, several in parallel; 28 PRs in 2 days | 4–10 h per direct flow, 33 h for the full D-97 flow; one at a time | git merge times; measures lines |
| Cost per merged change | ~0.7–1.5 M (estimate) | 2.5–4.8 M direct; 8.2 M full | measures; v2-light lines as proxy |
| Money/rule quality before merge | Not tested on money work in this window | **Strong**: API and simulator tests on the real stack found what reviews missed (spreading flow 2: 3 real HIGH after two reviews; be-fixes, own-journal, allocations: one MED each) | lessons 10 of flow 2; measures |
| Main red after merge | 5 incidents + 1 latent in 2 days (test seams) | 1 caused + 4 stale found in 2 days (test seams) | §2 tables |
| Rework | 3 of ~14 flows needed a second review; 1 flow 4 sim rounds | allocations 2 reviews; S5 and allocations scripts that "could never pass" found late (L44) | review files; L44 |
| Jabran's load | Low on rules (D-102: decide from sources). Merges needed his word until D-112 (wait minutes not logged) | Low after be-fixes (0 rule questions in 3 flows). Higher in full flows: 10 questions in spreading 1; 1–2 h waits in spreading 2 and allocations | decisions; measures |
| Lead's load | Lead holds many threads; its own slips (Dock string, a wrong revert in small-phone) | Flow lead context ~60 % in spreading flow 1 (aim 50 %); direct mode lighter | handoff; measures |
| Records | Thin: no tokens, no wall-time line, review formats differ | Rich: measures line per flow, done lists, decisions with sources | files |

## 4. Fit by work type

| Work type | Better fit | Why |
|---|---|---|
| Money, books, approvals, legal rules (BE) | **v2 gated, direct mode** | The rules check ("what exists" saved rebuilds in S5 and own-journal), worked numeric examples, and the real-stack API/simulator test are what caught the money bugs. Review alone missed 3 HIGH in spreading flow 2. |
| Security, auth, company isolation | v2 gated | Same reason; the cost of a miss is high (PRINCIPLES 3). |
| Mechanical refactors (module split, renames, file moves) | **D-100** | Plan check + Sonnet builder + one Opus review merged 200–475-file moves in 1.5–2 h with 0 HIGH. The full v2 stage set adds agents but no checks these flows need. Risk is test seams, not rules. |
| UI and design-system changes | D-100 plus a simulator and the size tests | Simulator found the real gaps (forms F6 side panels, layouts focus). Main red came from shared text/layout without size tests (L43). |
| Cross-repo features (BE + App) | v2 order (BE contract final, then App) | D-97 order stopped App rework on a moving contract; D-107 showed parallel App work collides with big moves. |
| Docs, brand assets, small fixes | D-100, one Sonnet agent + one review | v2's stages are overhead here. |

## 5. Strengths and weak spots

**D-100, strengths.** Fast. Cheap in agents. Parallel. The lead stays free for Jabran. Good for wide, well-understood changes. It adopts good ideas quickly (L40–L43 came from real slips within a day).

**D-100, weak spots.** Few records: no tokens, no wall-time lines, so cost can't be proven. Merge safety depends on the builder choosing the right tests: 5 main-red incidents in 2 days. The lead carries many threads and made two slips itself. The plan check is optional, so brief gaps show up late (forms F6).

**v2, strengths.** Catches money bugs before merge. Decisions are written with sources. Done lists make "done" checkable. Jabran is asked rarely once the lead decides from sources. The measures lines make the process improvable.

**v2, weak spots.** Expensive and slow: 9–30 agents and 2.5–8.2 M tokens per flow; one flow at a time. Full flow-lead mode added a session and context with little extra catch (direct mode found as much at a third of the cost). Scripts (seed, acceptance, load) were checked late (S5, allocations). Its targeted sets missed neighbours too (Phase2ApiSuiteTest). WORKFLOW.md, the v2 draft and decisions D-81…D-112 now overlap and contradict in places; briefs carry long rule blocks.

## 6. Recommendation: one workflow with two tracks

Keep one lead role per Mac as orchestrator (D-100 §1). Drop the separate flow-lead session (direct mode is the default). Pick the track at the brief.

### Track A: money, books, security, legal (v2 gated, direct)
1. Rules check first: list what already exists, open rules with sources, stack blockers (release flag, migration numbers, seed users) answered before G1 (L44).
2. One Opus plan: action × state table, data shapes, every caller (both repos), worked number examples for every money formula.
3. Engineer builds and runs seed, acceptance and load scripts on the stack in its own stage.
4. One Opus 5.5 high review. Improver fixes each HIGH/MEDIUM with a test that fails first. Re-check only after a HIGH.
5. API test (BE) or simulator test (App) on the real stack before merge; money fixes re-tested on the stack.
6. BE contract final before the App starts. Fable only on a real judgement point.

### Track B: UI, refactors, infra, docs, brand (D-100)
1. Brief. Plan check (Opus, ~10 min) only when the flow is longer than a day or touches a shared component (L40).
2. One builder (Sonnet when the plan decides everything, else Opus). One fresh Opus review. Fix. Re-check only after a HIGH.
3. Simulator only for new or changed screens, per the plan; edge cases stop after two rounds (L42).
4. Parallel flows allowed when they touch different areas.

### Both tracks: merge safety and records (new, short)
1. **Neighbour set before every merge**, named in the brief: tests that fake a changed bean or call; all `*SizeTest` + a11y baselines when shared text, formats or layout change (L43); i18n checks when a string literal is added; iOS/Android test-source compile for App; packages that own cross-cutting coverage tests (L44).
2. `main` taken in (merge), neighbour set + compiles green on the result, then merge (D-106, D-112).
3. **One measures line per merged flow on both Macs**: agents, tokens (from hand-backs), wall time, findings by severity in review vs test vs after merge, main red caused.
4. One integrator for `main`, migration and decision numbers (reserved at the rules check).
5. One App writer per area at a time (D-107 lesson); the module split decides the areas.
6. Done list per flow (D-87) kept; hand-backs ≤10 lines (L35); waiters stop themselves (L39).

### What to drop
- The flow-lead session per flow (D-89) as the default.
- Planner and builder as separate agents for small or mechanical flows (D-89 addendum): keep it only for Track A flows bigger than a day.
- The WORKFLOW.md stage line and the parts of the v2 draft this replaces: one short process page instead, so briefs link it rather than copy rule blocks.
- 20-minute progress notes for builders under an hour of work.

### Brief block (copy into briefs)
> Track A (money/security) or B (other): ___. A: rules check → plan with worked numbers → build with stack scripts → one Opus high review → failing-first fixes → API/simulator test on the stack. B: plan check if >1 day or shared component → build → one Opus review → fix → simulator for changed screens. Both: run the neighbour set named below before hand-back; re-check only after a HIGH; measures line at merge.

## 7. Decisions for Jabran

1. **Adopt the two-track workflow on both Macs** and retire the D-100 addendum's exception and the old WORKFLOW.md stage line (replace with one page). Recommendation: yes.
2. **A scheduled full run** (one BE + one App run, for example once a day when no Gradle job runs) to catch main red early. It changes D-106 ("full runs only on your word"). Evidence: 5 + 5 test-seam reds in 2 days, each found by a later builder. Recommendation: yes, once a day; the neighbour set alone may not be enough.
3. **Direct mode as the new Mac's default** (no flow-lead session), already practised since be-fixes. Recommendation: yes.
4. **Who owns which App areas** when the new Mac restarts App work after M2 (D-107). Needs his word on the area split.

## 8. Data gaps

- Old-Mac tokens per flow after 11-26: not logged. Estimated from the v2-light lines.
- Builder start times on the old Mac: only first commit → merge is known.
- Minutes Jabran waited for merge OKs before D-112: not logged.
- Defects found after merge in the v2 money flows: "none yet", but the Accounts full run is still owed (D-101).
- The two Macs did different work, so speed and cost differences are partly the work, not the process.

Sources: `.review-channel/lead-decisions.md` (D-81, D-86–D-89, D-93, D-95, D-97, D-100, D-104, D-106, D-107, D-112), `.review-channel/v2-trial-measures.md`, `docs/lessons.md` (L35–L44), `docs/backlog.md`, `.review-channel/handoff-overseer.md`, `docs/process/workflow-v2-draft.md`, `docs/templates/brief.md`, `docs/templates/done.md`, App and BackEnd `origin/main` merge logs, App `docs/agents/**` review and report files.
