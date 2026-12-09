> **Archived 2026-12-09 (D-135):** history only, not rules. The process is [docs/process/workflow.md](../workflow.md).

> **Status (2026-11-27):** in force for **new-Mac (Accounts) flows**. The old Mac keeps `WORKFLOW.md` for its own work. Where they differ on a new-Mac flow, this file wins.

# NeoERP workflow (v2 DRAFT, 2026-11-24, D-81)

> DRAFT, revised after the independent check (`.review-channel/workflow-v2-independent-check.md`). When Jabran approves it,
> it replaces `WORKFLOW.md`; the old text moves to `docs/process/archive/WORKFLOW-v1.md` (history, never read as rules).
> Read [PRINCIPLES.md](../PRINCIPLES.md) first.

This page says how work flows. **What good product looks like** lives in the standards, not here:
domain `docs/domain/RULES.md`; design `NeoERP-App/docs/design/` (`screen-standard.md`, `ux-principles.md`, tokens,
`specs/building-blocks.md`); code per repo `ARCHITECTURE.md` and `AGENTS.md`; the gate `docs/operations/verify.md`; QA `docs/qa/qa-guide.md`.
**Why** a rule exists lives in `.review-channel/lead-decisions.md` (history). When a case is not covered, apply the principles.

## 1. Who decides
- **Jabran:** product scope, money and statutory rules, design approval (no build before the screen design and contract are approved), sign-in/login changes, this workflow, anything a failed gate or an unresolved FIX leaves open.
- **Module lead** (new Mac: Accounts, D-61 trial; old Mac: HR/Payroll): the module plan, briefs, plan checks, merges into its feature branches.
- **Integration lead** (old Mac): every feature → `main`, `core/*` work, shared code.
- **Builder:** everything inside the standards and the brief's goal, recorded as decisions. Stops and asks for: money rules, product scope, a BE↔App contract change, a new pattern where one exists, a write outside its repo. Approved spec decisions are never reopened (a needed change is a note to the lead).
- **Builders commit; only leads push.**

## 2. Branches: module → feature → flow
**Superseded by D-95 (2026-11-25):** every new flow branch is cut from `main` and its PR goes into `main`. The tree below is history. The three feature branches made before D-95 (`core/realtime/feature`, `core/design-system/feature`, `accounts/spreading/feature`) finish as they are; no new module or feature branches.

```
main
 ├── accounts/dimension               simple: one branch, one PR; flows done in order inside it
 ├── accounts/budgets/feature         split: the feature branch (one PR to main)
 │     ├── accounts/budgets/entry     flow → merged into accounts/budgets/feature
 │     └── accounts/budgets/approval
 ├── hr/payroll-posting               cross-module: owned by the module whose user flow it delivers
 └── core/phase-4-fixes               shared work (auth, user, org, audit, outbox, platform)
```
- The prefix names the **owner**; a branch may change other modules' code (the BackEnd is one repo). The plan names every module touched; that module's lead reads its part in the review.
- The plan says simple or split before building. Same branch name in both repos when a feature needs both.
- Two features touching the same files don't run in parallel. Every feature merges `main` in (merge commit) before its PR.
- **Only `main` is hook-protected** (as today). Feature and flow branches need no hook (Jabran 2026-11-24): builders don't push, the lead runs the gate before every merge into a feature branch, and the whole suite runs before every PR to `main`.
- Never `--no-verify`, never force push (also not `--force-with-lease`), no AI attribution in commits, PRs or comments.
- **Close checklist** (lead, before a feature PR): every flow merged, no flow branch or worktree left, gate pushes from the worktree that ran it, record written.

## 3. A feature (the unit that goes to `main`)
1. **Plan** (module lead; Jabran reviews the module plan): the flows, simple or split, order, owner and touched modules, review model, test-session slots.
2. **Flows run one after another** (or in parallel on flow branches when no files are shared). Each flow follows §4.
3. **Feature end:** every flow merged → **feature review** (§6, reads the whole feature in both repos) → fixes (one fixer per repo, §4 step 6) → **whole suite** in both repos with `main` merged in → MERGE verdict → PR to `main` with a merge commit → checkouts fast-forwarded.
For a feature with one flow, the flow review is the feature review.

## 4. A flow: six steps (Jabran 2026-11-24)
| # | Step | Who | Done when |
|---|---|---|---|
| 1 | **Brief:** goal, rules, Definition of Done (§5), links to the standards; "not a limit" ([template](../templates/brief.md)) | lead | written |
| 2 | **Discover, plan, implement and test the flow:** reads both repos, finds every path and writer, writes the plan, builds BE first then App, writes the tests for all cases and runs **only the tests of what it implemented** | builder, one per repo | the flow works end to end; its tests pass; hand-back with plan, decisions, "found outside the brief" |
| 3 | **Review and test:** code review of BE + App together; screen tests (UI flow, sizes in en/nb/sv/da); simulator test of the flow | reviewer (**one Opus 5.5 at high effort**, every flow) + tester agent | findings listed, or approved → step 6's merge |
| 4 | **Set the goal again:** the findings become a fix brief | lead | written |
| 5 | **Fix:** the **same builder** (resumed) implements the fixes, each with a failing-first test, and runs only those tests. It checks its work against the Definition of Done again and writes, per finding, **how it was missed and why** (which DoD line, brief gap or wrong assumption) | the same builder, one per repo | its tests pass; the "missed and why" list is in the hand-back |
| 6 | **Review and test again** (only after a HIGH; MEDIUM fixes are proven by their tests and merged, Jabran 2026-11-24) (same reviewer and tester, on the fixes and the flow they touch) → **approved → merged into the feature branch** (no gate run per flow); not approved → back to step 4 | reviewer + tester; lead merges | `Verdict: ACCEPT` |

**Finding validity (Jabran 2026-11-25):** the reviewer marks each finding **CONFIRMED** (failing test, reproduction, or both sides of the seam read with file:line) or **PLAUSIBLE**; a finding without a concrete failure is not reported. Only CONFIRMED HIGH/MEDIUM block; PLAUSIBLE ones go to the builder to check. The builder's first step per finding is the failing test: it fails on the old code → valid, fix it; it can't be made to fail → "not valid, because …" with evidence; the reviewer accepts or answers once with proof; still disagreeing → the lead decides. The lead counts invalid findings per reviewer and fixes the review brief where they repeat. **Re-review rule (Jabran 2026-11-24, no loops):** after the first review: ACCEPT → merge; only LOW → backlog, merge; MEDIUM → the same builder fixes each with a failing-first test, the lead checks the tests exist and pass, merge, **no re-review**; HIGH → fixed with a test, **one re-check of the HIGH fix only** by the same reviewer; if that still fails → **stop**: the lead decides or asks Jabran. **Never a third review.** **Steps 3–6 are scoped to the flow, not the feature** (Jabran 2026-11-24): the review reads the flow's changes; screen tests cover the flow's screens; the simulator runs the flow's own steps (none for a flow without screens); fixes and the second review and test cover only what the fixes touched. The **simulator test runs per flow** (Jabran 2026-11-25); the feature's end is only the feature review (code and flows together). After two rounds of steps 4–6 without approval, the lead decides or asks Jabran. Tooling and gate work runs the same steps with a done line and a time box. Tooling Definition of Done also: counts and identity checks on the current `main`; tests are judged by what they check, not what they name.

**Who runs a flow (D-89, Jabran 2026-11-25):** the module lead writes the brief and starts **one fresh flow-lead session per flow**; that session runs every stage with **sub-agents** (BE builder, App builder, combined reviewer + tester, fixer), verifies the done-list rows between stages itself, merges the flow into the feature branch and ends. It never builds, reviews or tests itself. The module lead never builds, reviews or tests; features reach `main` through the old-Mac (integration) lead with Jabran's gate answer.

## The gated flow (D-97, Jabran and both leads, 2026-11-25; replaces the stage table above where they differ)
One flow = one sub-feature, built in full: **no splitting**.

| # | Stage | Who / model | Gate (done when) |
|---|---|---|---|
| 0 | Rules check (money and legal flows) | 1 Opus research agent | every open rule answered with sources; lead decides, Jabran only critical |
| 1 | Architect: brief + discovery + plan, both repos | brief: module lead; discovery + plan: 1 Opus planner | brief as actions → outputs → exceptions; plan has every caller, flaw and edge case with a test, test data, simulator steps, done rows |
| G1 | Plan check | flow lead | plan matches the brief; 2 caller greps re-run; no open questions |
| 2 | Backend Engineer (contract + examples first; seed run on the stack) | 1 Opus builder | — |
| G2 | Backend build | flow lead | compiles + own tests + always-run set green, read from result files |
| 3 | Backend Reviewer (beyond the diff) | 1 Opus 5.5 high | — |
| G3 | Triage | flow lead | CONFIRMED HIGH/MEDIUM → Improver; LOW → backlog |
| 4 | Backend Improver (only with findings) | Opus | failing-first test per finding; one re-check only after a HIGH → backend done, contract final |
| G1b | App plan refresh | flow lead | App plan updated to the finished backend |
| 5 | App Engineer | 1 Opus builder | — |
| G2 | App build | flow lead | JVM/iOS/Android compile + own tests + always-run + size tests green |
| 6 | App Reviewer (App + seams with the backend) | 1 Opus 5.5 high | — |
| G3 | Triage | flow lead | as above |
| 7 | App Improver (only with findings) | Opus | as above |
| 8 | Simulator test: real app on the real stack | tester Opus medium (new screens) / Sonnet (re-tests); flow lead prepares stack, data, sign-ins | every step PASS with shots; messages explain; flow lead checks money screens |
| 9 | Fixes for simulator findings | Opus 5.5 medium (they cross BE and App and need the end-to-end view) | failing-first test; re-test only touched steps |
| ✅ | Final approval | flow lead marks the PR ready after Jabran has seen it; the integration lead merges to `main` (D-95) | PR merged; measures line |

Rules: a new agent per stage, titled repo · role · model · feature; no helper agents; one `docs/agents/<feature>/state.md` per flow (stage, heads, PRs, open questions); questions climb only after each level checked the sources (builder → flow lead → module lead → Jabran, critical only); Jabran talks to the flow lead directly; `main`, migration and decision numbers through the integration lead; pull + grep before taking a decision number; our design-system numbers; merge is a click when reviewed, tested and the base hasn't moved.

**Agents per stage (D-89 addendum, Jabran 2026-11-25): every stage is a new agent.**

| # | Stage | Agent (new) | Model | Reads / writes |
|---|---|---|---|---|
| 1 | Brief | module lead (no agent) | — | — |
| 2 | BE discovery + plan | BE planner | Opus | reads both repos; writes BE `plan.md` + done rows (complete enough that another agent can build from it) |
| — | Plan check | flow-lead session | — | re-runs one or two caller greps; OK in the plan |
| 3 | BE build | BE builder | Sonnet when the plan decides everything; Opus for money, security or design-heavy | builds from `plan.md` + `done.md` only; contract + examples; own tests |
| 4 | App discovery + plan | App planner (after the BE is done and reviewed, D-97; never in parallel) | Opus | reads both repos + the BE plan; writes App `plan.md` + done rows |
| — | Plan check | flow-lead session | — | — |
| 5 | App build (after the BE contract) | App builder | as step 3 | UI tests on the JSON mock data source |
| — | Verify done rows | flow-lead session | — | fresh run, opens the tests |
| 6 | Review BE + App together | reviewer | Opus 5.5 high | reads both; writes `review.md` |
| 7 | Screen tests + simulator | tester | Opus medium for new screens, Sonnet for re-tests | screen rows with shots |
| 8 | Fix | fixer per repo | Sonnet if mechanical, Opus for money/security | failing-first test per finding |
| 9 | Re-check (only after a HIGH) | the same reviewer, resumed | Opus 5.5 high | that fix only |
| 10 | PR ready for `main` | flow-lead session | — | spot-checks two rows, marks the PR ready, measures line, ends; the integration lead merges (D-95) |

**Flow lead looks at the money screens (Jabran 2026-11-25):** before the merge the flow lead opens the screenshots of every money step (caps, refusals, previews, approval cards) itself, not only the tester's PASS.

**Branches (D-95, Jabran 2026-11-25; replaces D-94):** each flow branch is cut from `main` and its PR goes into `main` (trunk-based); the feature switch stays off until the feature is complete; the gate runs before each PR to `main` on Jabran's yes. No module or feature branches.

**New Mac: no worktrees (D-92, Jabran 2026-11-25):** flows run in the checkouts `NeoERP-BackEnd` / `NeoERP-App` with the flow branch checked out, one task per repo in sequence; Jabran reads the code in his editor.

**No helper agents (Jabran 2026-11-25):** one agent per stage does its own work; planners and builders never start helpers; a stage too big for one agent means the flow is split. One research check per flow, before the brief.

**Who answers a question (Jabran 2026-11-25):** three levels.
0. **Planner / builder first:** checks the brief's decided rules and sources and the industry standard (named ERPs, the law) itself; a clear answer that fits what's decided is its own decision, recorded with the source. Only what would change a decided rule, the scope or the contract, or where the sources disagree, goes up.
   - **Concepts, not copies (Jabran 2026-11-28):** "make sure we are not copying any system; we make our rules from industry standards, taking the concepts of how they handle it, so we get the best of them." Name the reference systems for the concept; our rule, names and screens are our own.
1. **Flow lead:** checks each planner/builder question with a research agent against industry practice (named ERPs, with sources), the law (NO/SE/DK/PK bookkeeping, VAT, tax; IFRS), our conventions (`docs/domain/RULES.md`, `lead-decisions.md`, design system, ADRs) and the spec. A clear answer that fits what is already decided: the flow lead decides it, records it with sources in `docs/agents/<feature>/decisions.md`, and the builder goes on.
2. **Module lead:** anything that changes the brief, an approved decision, the spec, the contract across flows, or another flow or feature; or where the sources disagree.
3. **Jabran:** only critical points: product scope, legal/licence/cost exposure, or changing something he approved. One question, with a sourced recommendation.
The flow lead lists every question it decided (with sources) in the hand-back and the measures line; the module lead spot-checks them at the merge.

**A PR for every branch (Jabran 2026-11-25):** as soon as a branch has code and is pushed, the lead who cut it opens a **draft PR to its base** (flow → feature, feature → `main`, phase → `main`) so Jabran sees every branch and its size on GitHub. The owning lead marks it ready after review and tests. Merging is done as now (the lead merges and pushes the base); GitHub then shows the PR as merged. A branch merged or dropped without that closes its PR with a one-line reason.

**Agent titles (Jabran 2026-11-25):** every agent's title shows repo, role and model: "<BE|App|BE+App> <role> · <model> · <feature>" (e.g. "BE builder · Opus · spreading"); helper agents too.

A builder that finds the plan wrong or incomplete stops and reports to the flow lead (a plan gap is counted like a brief gap); it never fills a gap from guesswork. **In sequence (D-88, Jabran 2026-11-25):** until the mock backend is on `main`, the steps run one after another with no overlap: the BE builds everything and its done list is verified, then the App plans and builds, then the combined review. **D-97 replaces the parallel option:** even with the mock backend on `main`, each repo is finished and reviewed before the next starts (App plan refresh at Gate 1b).

## 5. Definition of Done (every flow; the brief adds its own lines)
**Done list (D-87, Jabran 2026-11-25):** each flow keeps one open list, `docs/agents/<feature>/done.md` ([template](../templates/done.md)), from the brief to the merge. Every step **verifies** the rows it inherits (re-reads the file, opens and runs the test, looks at the screen) before it adds its own, and moves on only when they hold; evidence comes from that step's own run, never from memory or a summary. Anyone adds rows **inside the scope of the flow's Definition of Done** (the brief's goal and scope edges); nothing limits the rows within it; what is found outside goes under "Outside the scope" (reported or backlog, not built). The lead checks the plan's rows before the build and spot-checks two rows before the merge.
1. The flow works end to end in both repos for **every path and every writer** discovery found.
2. **Tests for all cases**, from a test table written before the code (case → expected → test name):
   success and each variant · refusals with the right error code · edge values (empty, zero, negative, very large, rounding, max length, period edges, closed period, other currency) · rights and company (no permission, another company, stand-in, feature off) · repeats and races (double submit, retry after timeout, same event twice, two users, two accounts with the same value) · **contract** (BE accepts the published examples; the App sends exactly them; the App reads responses where a field is **an explicit `null`**, missing or empty, and an unknown enum value, without breaking) · screens (Compose UI flow test; size tests in en, nb, sv, da with the automated accessibility checks: labels, selected state, 44-pt targets, unique element ids, required `*` ⇔ announced; a "required fields" case per form; error and empty states).
3. Each fix has a test that fails on the old code.
4. Standards kept: nothing duplicated ("where else?" answered: fixed / not affected / left because …), architecture kept, every deviation written down.
5. Feature checklist: release flag, permissions and company scope (every query scoped; Payroll keeps the company column), demo data with the awkward cases, user-guide and developer pages (or "none: reason"), four languages.
6. Migrations: listed against the latest origin (no number clash); an applied migration is never edited.
7. Hand-back: what ran (command, sha, counts from that run), decisions taken, found outside the brief, the filled review checklist, `Brief: unclear or missing — …`.

## 6. Reviews
- Template: [review.md](../templates/review.md). The reviewer writes the same file into `docs/agents/<feature>/review.md` in **each repo the flow changed** (the gate reads it from there).
- **Own pass first, end to end** (brief + standards → the flow through both repos: seams, error paths, rights, data, languages) → then a verdict on each builder decision → then the test table (a missing case is a finding).
- **Severity:** HIGH = wrong money or books, a cross-company read/write, an auth bypass, data loss or duplication. MEDIUM = a broken flow or a wrong decision in a real case. LOW = everything else (backlog, doesn't block).
- One reviewer per flow and per feature review; no second reviewer; no re-stamps after a clean rebase; reviewers don't re-run the builder's tests (only to prove a finding); a finding needs file:line and a concrete failure.
- Money and security guardrails stay: a test per finding before close; money invariants after every seed and full run (a break stops the push); company isolation by the tenant architecture test now and database row security by ADR before the first customer; accountant sign-off and pen test before go-live.

## 6b. Documents and speed (Jabran 2026-11-24)
- **Documents are part of the work, not reviewed on their own:** feature docs (user guide, developer pages, contract examples) are written by the builder with the code and updated in the same commit when behaviour changes; the flow's one review covers them. Briefs and plans: written by the lead at the start, updated when scope changes, no review. ADRs: the lead writes, Jabran approves; one independent check only for big decisions (all platforms, money, security), never a second round: the lead applies the check and finishes it.
- **One review round per flow:** the reviewer re-checks only a HIGH fix; the lead checks MEDIUM fixes against their tests.
- **Found outside the brief:** fixed in the same round only when it is the same bug in the same area; everything else goes to the backlog unless it is HIGH.
- **Time box per job:** a fix ≤ 45 min, a flow ≤ 3 h; over the box the agent reports instead of continuing.
- **Parallel by default:** up to 2 BackEnd + 2 App builders on the old Mac (gradle-job.sh slots), the new Mac's own work beside; flows of different features run side by side.

## 7. Tests and gates
- **Builder and fixer: only the tests they wrote or changed, plus a compile of the changed modules; never service suites or the whole suite** (Jabran 2026-11-24). Exception: gate/tooling work proves its own scope rules. **Gate (lead): never per flow, and at the feature's end only when Jabran says so** (Jabran 2026-11-25: "gate script and full run need to be asked, as we don't need that all time, as we reviewed the feature"). Default before a feature PR to `main`: the feature review + the builders' own tests. The lead asks Jabran, with the reason (e.g. gate scripts, shared modules or migrations changed), whether to run the scoped gate or the whole suite. Gate-script edits (e.g. `KNOWN_FILES` pins) are also asked. A failure the gate finds goes back to the same builder.
- Gradle: one job per repo at a time (locks and Gradle homes in `verify.md`); the old Mac may run one BE and one App gate together; no backend stack or simulator during a gate; after a Mac restart check Docker and the infra containers first.
- Test output stays out of the conversation (`-q`, logs to files, read the summary and "0 failed" before any push).
- Stack and simulators run only while someone tests, stopped right after; no idle Gradle daemons.

## 8. Records (one owner each)
| Record | Holds | Writer |
|---|---|---|
| `PROJECT-STATE.md` | features in flight, `main` heads, next work | integration lead |
| `.review-channel/<module>-plan.md` | the module's features, flows, order, slots | module lead |
| `docs/agents/<feature>/` in each repo | brief, plan, hand-backs, review, test table | the agents |
| `.review-channel/lead-decisions.md` | decisions and their reasons (history) | leads |
| `docs/backlog.md` | LOWs and later work, each with an owner | anyone |
| `.review-channel/handoff-<role>.md` | handoff (replace, don't append) | each lead |
| `.review-channel/claims.md`, `docs/inbox/erp-lead.md` | who works on what; messages between the Macs | leads |
Per flow the lead records time, first-pass gate result, review and fix rounds and cost in one line of `.review-channel/v2-trial-measures.md` (trial).

## 9. Agents and models
- Builders: Opus (money, security, migrations always Opus); Sonnet for fully decided small work; Haiku for mechanical work. Codex only when Jabran asks.
- Reviewers: **one Opus 5.5 at high effort** for every flow and feature review (Jabran 2026-11-24); Fable only when Jabran asks (e.g. a big ADR). Testers (Jabran 2026-11-24): screen-size tests are automated (written by the builder, run by Gradle, no model). Simulator: **Opus medium** for a flow with new screens (incl. the accessibility and look pass), **Sonnet** for re-tests after fixes, in chunks of ~4 steps; the flow's Opus reviewer judges the findings and looks at the size-test shots. **Simulator driver: AXe** (`/opt/homebrew/bin/axe`: tap/type by label or by the element's `testTag` id, accessibility tree, screenshots); check `which axe` before starting the stack and a tester; turn autocorrect off in test simulators. The desktop app's iOS Simulator tool is an alternative for first looks.
- A sub-agent for independence (reviews), large context (builders) or parallel work (testers); otherwise the lead does it. Fixes resume the builder that knows the code.
- Effort: default for builders; reviews at high (Opus 5.5); otherwise when Jabran asks.

## 10. Secrets, machines, limits
- **Never** open, print, grep or copy `.env` (incl. `infra/.env`), `.local-secrets/**`, token and session files, `~/.gradle/gradle.properties`, `~/.netrc`, `~/.npmrc`, `~/.aws/**`, keychains or keys; read one key only when needed. In a new BackEnd worktree run `chmod 700 .local-secrets && chmod 600 .local-secrets/* .env infra/.env`. Every brief, review and tester template repeats this.
- No GitHub Actions or workflows without Jabran's OK.
- Two Macs: claims first; pull before work, push right after. New Mac (16 GB) builds and runs scoped gates for its module; old Mac (36 GB) runs heavy runs, simulators, `core/*` and every feature → `main`.
- Usage: start new work up to 99 % of the plan limit; at 99 % finish the step, hand off, stop. Lead compacts at ~50 % context with a keep line; other sessions hand off at ~80 %.

## 11. Changing this workflow
Only at a review point (after a module's feature set). A new rule needs the incident or number behind it, the principle it serves and a check date; rules that didn't help are removed. Between reviews, problems go to the topics list.

## Order (Jabran 2026-11-24)
1. `core/phase-4-fixes`: done 2026-11-24 (merged to `main`).
2. Full v2 trial on real features: the first Accounts feature (new Mac) and the first HR feature (old Mac), in parallel.
3. Later features: `core/backend-decisions` (the App shows the server's decisions), `accounts/editor-speed` (fewer calls per screen).
GATE-3 hook work is dropped (no hooks for feature branches); its other items go to the backlog and come back only with an incident.
