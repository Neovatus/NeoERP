# Itqan workflow (one page · both Macs)

> **Status:** in force on both Macs from 2026-12-09 (D-135, Jabran "Yes"). Replaces `WORKFLOW.md` and `docs/process/workflow-v2-draft.md` (both now in `docs/process/archive/`, history only). (J-n) names the decision behind a line, from `docs/process/workflow-review-2026-12-09.md` §6.

Read `docs/PRINCIPLES.md` first. This page says how a flow runs. What good work looks like is in the standards: `docs/domain/RULES.md`, the design system, each repo's `ARCHITECTURE.md` and `AGENTS.md`, `docs/operations/verify.md`, `docs/qa/qa-guide.md`. Why a rule exists is in `lead-decisions.md`; briefs never quote decision numbers as rules.

## 1. Who

| Who | Does | Does not |
|---|---|---|
| Jabran | product scope; money and legal rules the sources don't settle; design approval; changes to this page | — |
| Lead (one per Mac) | writes the brief, starts agents, checks hand-backs against the done list, decides from sources, merges its flows into `develop`, writes the measures line | build, review or test |
| Agents | one stage each, fresh, titled `<BE\|App> <role> · <model> · <flow>`; write one repo, read both | start helper agents; push |

Models: Opus builds and reviews. Sonnet does fully decided or mechanical work and re-tests. Fable only on Jabran's word (J-4).
Owner: the lead that owns a module owns it in both repos. A shared part (design system, `shared/**`, gate scripts) has one named writer at a time (J-7). Design-system sweeps of a module's screens are shared-part work: the shared-parts writer does them, and the module owner gives its OK before each sweep merges (J-7).

## 2. Risk switch (per slice, by script)

A slice is **RISK** when `risk-check.sh` flags its planned paths, or it changes: posting, ledger, pay or tax calculation, payments, balances; sign-in, step-up, permissions, company isolation, encryption; a migration; a gate script; statutory output; how typed amounts or dates are read. Otherwise it is **NORMAL**. The lead may raise a slice to RISK, never lower it.

## 3. The flow

| # | Step | Every slice | RISK adds | Done when |
|---|---|---|---|---|
| 1 | Define (lead) | goal, decided rules with sources, scope edges, done rows, neighbour set, risk line; the plan's facts checked against the code (files, counts, callers in every module); every UI or token change checked against the design system (`neoerp-tokens.json`, building-blocks, common-parts, ux-principles) with exact values and what must not move; each conflict resolved here from the sources and UI/UX standards, through the design system as the source of truth (value in the token file first, rule in the shared component, never a per-screen fix or override), never parked as an exception list or a stop-gap value (J-6) | rules check first: official sources, what already exists, stack blockers (release flag, migration numbers, seed users) | no open question, no unresolved design conflict; new screens and contracts approved |
| 2 | Plan (builder; a separate planner only when the flow is bigger than one agent's context) | every caller in both repos; test table; tester steps with their data and expected results | action × state table; worked numbers for every formula | `docs/agents/<flow>/plan.md` |
| 3 | Plan check | one Opus read (~10 min) when the flow is over a day or touches a shared part | always: one judge, once | gaps are in the plan; judged again only if scope changed |
| 4 | Build | a behaviour change starts with a tests-only red commit; own tests + neighbour set + compiles run once, at the end | seed, acceptance and load scripts run on the stack | every done row has evidence from this run; a stop the definition should have caught goes back to step 1 and counts as a brief gap |
| 5 | Review, round 1 | one fresh Opus; a finding is CONFIRMED (file:line and the failure) or PLAUSIBLE | two seats in parallel on the same commit: correctness; security and rights. One seat runs tests (J-2). The security seat traces every sender of money, bank details or access (screen → view model → repository → API) and lists each one `docs/risk-paths.txt` does not pin, in round 1 (L65) | `Verdict:` line; CONFIRMED HIGH/MEDIUM block |
| 6 | Fix, one round | failing-first test per finding; the same builder, or a fresh Sonnet for mechanical fixes; LOWs become backlog rows | the asking seat re-checks the fix of each HIGH and MEDIUM, once (J-3) | a new HIGH/MEDIUM opens one more round; after two rounds the lead decides |
| 7 | Real test | changed screens: look at screenshots first (390 and 1440, dark once), then the simulator; an iOS look when frame, scroll or keyboard changed | API or simulator test on the real stack (current `develop`, seeded data) for each slice group that completes a user action; a money fix is re-tested on the stack | every step PASS, or a finding back to step 6 |
| 8 | Merge (lead) | take `develop` in; neighbour set and compiles green on the result; spot-check two done rows; measures line; merge commit | money invariants; `risk-check-test` | PR merged into `develop` |
| 9 | Promote | `develop` → `main`, both repos, by the leads (the other lead's OK first, Jabran told after) whenever `develop` is stable (a feature, fix batch or module is done) and the full run passes on the exact `develop` SHA merged (Jabran 2026-12-16, L-474/L-475) | — | device-test build |

## 4. Always

- Branch from `develop`; draft PR at the first push. Backend first, its App slice right after. A feature is done when both are merged and tested together.
- Tests are targeted: the touched classes plus the neighbour set (table in each repo's `docs/operations/verify.md`). Whole-suite runs: on `develop` at the end of a day when it moved, and before promotion (J-5). Only these two need no ask; any other whole-suite run still needs Jabran's yes.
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

**Plans get their final verdict from the other lead** (Jabran 2026-12-17): the final verdict on every module scope, module plan and Define comes from the other Mac's lead. That lead runs the independent check (Fable when Jabran asks for it, otherwise a fresh Opus) and posts READY/GAPS. The writing Mac never gives its own final verdict. Jabran gets the questions only after the cross-lead READY, and the build starts only after it.

**Small slices skip the cross-lead plan verdict** (D-213, Jabran 2026-12-18). A small slice:
- is one PR in one repo;
- has `risk-check.sh` reading NORMAL;
- brings no ADR, no new module or feature scope, no new API contract or screen, and no migration on money or security data.

The writing lead's own Define is enough, and the code still gets its normal seat. If the slice turns out to be RISK at build time, the code gets two seats; the plan is not sent back. Kept for all others: ADRs, module scopes and plans, multi-PR features, and every RISK Define.

**Messages between the Macs live only in `docs/inbox/leads.md`** (Jabran 2026-12-17, L-492): every post, verdict, OK, READY/GAPS and hand-over is an `## L-<n> · …` section there. Review and read files hold the detail, and the post links to them. A commit named `L-<n>` must change `leads.md`. The listener also wakes on any incoming `L-<n>` commit, as a safety net.

Measures line: date · flow · PR · Mac · R/N · size · wall h (waiting h) · agents · tokens M (Fable M) · review round 1 H/M/L · fix rounds (fix-caused) · real-test H/M · first pass y/n · Jabran asks · brief gaps.

## 6. Changing this page

Only at the weekly review point, with Jabran's yes, both Macs in one commit. A new line names the number behind it and the line it replaces. The page stays one page. Templates carry no dates, quotes or decision numbers.
