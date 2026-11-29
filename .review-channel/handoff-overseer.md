# Handoff: old-Mac lead (module + integration lead) · 2026-11-26 · handed to the Team seat

Active seat: team from 2026-11-26 until about Tuesday 2026-12-01 (Jabran: the personal subscription goes to the new Mac, ~60 % used). Seats and baton: `docs/process/lead-seats.md`. First time back: `docs/process/lead-catch-up-2026-11-26.md`.

Replace, don't append. Read with `docs/VISION.md`, `docs/PRINCIPLES.md`, `docs/process/workflow-v2-draft.md` §5 (the gated flow, D-97), `.review-channel/lead-decisions.md` (D-81 to the end).

## NOW (2026-11-29 ~21:30) — lanes (Jabran: "all handed to you, complete them")
M2 merged (App #46 → 32731f8bd); no full App run after M2 (Jabran: small change; full run when modules/features complete, D-106). Accounts baton from the new Mac (inbox afabbb9); spares accounts V91 / user V57 reserved for budgets.
- **BE lane:** B1 budgets BUD-2 copy fix + load (running, Opus engineer, Jabran's BE checkout on `accounts/budgets`) → B2 review + improver → B3 BUD-3 → B4 review + improver → B5 API test + merge readiness → Jabran's merge OK → B6 hardening build → B7 full accounts-service run → B8 A1 speed + audit lag. HR BE (if HR-1 needs it) between B5 and B6.
- **App lane:** A1 brand loader build (running, Sonnet, App#47) → A2 HR-1 → A3 Accounts App part 1 (4 finished app-followups) → A4 part 2 (budgets screens + hardening fields B10–B12) → A5 final app run iOS/Android/desktop en+nb.
- **Paper lane:** P1 hardening rules check (running) · P2 HR-1 plan check (running) · P3 Accounts App plan (next) · P4 workflow comparison D-100 vs v2 by Monday evening.
- Leftover: worktree `NeoERP-worktrees/mod-m1` holds untracked `m1-checkpoint-run.md` + `shots/` (check shots for credentials before keeping or deleting).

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
