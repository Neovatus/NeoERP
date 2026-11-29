# Brief (draft, branch cut after budgets merges): Accounts hardening · `accounts/hardening` → `main` · BackEnd only (D-107)

Status: drafted 2026-11-29 by the module lead; becomes `NeoERP-BackEnd/docs/agents/hardening/brief.md` when the branch is cut from `main` after BE#27 (budgets) merges. Source list: `docs/accounts-close-list.md` "BE now" B2–B16.

Read first: `docs/PRINCIPLES.md`, `docs/templates/brief.md`, `docs/templates/done.md`, `docs/process/workflow-v2-draft.md` §5. Run **direct** (module lead runs the stages, as be-fixes): it is a fix batch, not a feature.

**Migration numbers:** ask the old-Mac lead first (spares V91 / user V57 requested for budgets; this flow asks for its own).

**Open questions:** decided rules and the industry standard (concepts, not copies) first; decide what's clear; Fable for judgement points. **Lead decides here (from the close list, no Jabran question):** J2 opening-items "Approve all" as a server-driven background run; J3 split `ACCOUNTS.DIMENSIONS.MANAGE` into project and definition rights (the spec wants accountants to create projects); J4 branch on clearing control lines and proportional dimension splitting of clearing lines (concept: SAP document splitting; AR/AP by branch must net to zero).

## Goal
Close every Accounts backend bug, gap and missing proof before leaving Accounts for Inventory, and give the coming App flow the contract fields it needs.

## Scope (close-list rows; check each against today's code first, file:line + grep; already fixed → proof, no change)
| # | Item |
|---|---|
| B2 | Bank-evidence uploads (supplier, customer) run `requireLive` inside the transaction: no 500 |
| B3 | Audit outbox claim counts attempts and parks an event after N, with an alert line |
| B4 | Allocation journals: lift the 1 000-line ceiling for this origin (engine limits per origin) |
| B5 | Approval read "nobody can finish this approval" across steps (distinct people, contributors excluded) |
| B6 | Spreading audit gaps: REVERSE row on the dimension fix re-insert; SKIP row for a move that starts skipped; `laterFiscalYear` on History POSTED_AGAIN |
| B7 | Draft journal lines keep their id and `lineNo` across saves |
| B8 | Missing tests and examples (BOOKS_NOT_LIVE hint order, `HAS_JOURNALS details.count`, invoice LINE_INCOMPLETE taxCode, OB_ACKNOWLEDGE_REQUIRED example, Add-account `dimensionRules` fixture, S0 REPEATABLE READ snapshot) |
| B9 | Flaky `DimensionSetConcurrencyTest` |
| B10 | Sales-invoice list rows carry `creditedTotal` |
| B11 | Periods sent as ISO (year + number) beside the name, so the App words them per language |
| B12 | Journal detail: the caller's roles on `actions.post` for the two-person banner |
| B13 | Company default sales and purchase tax code (setting or pack flag), not the highest-rate rule |
| B14 | `approval.periodNotice`: keep with an example, or drop (decide) |
| B15 | Small tidy batch (report `branchId`/`costCentreId` params, free-value slot check, chart-preview journals count, company-deleted event, export-job lock eviction, demo data with overdue buckets) |
| B16 | Docs: `db-design.md` Accounts sections V63–V90; contract headers "built"; go-live rows for A1 speed, audit lag, AR/AP alerts |
| J2–J4 | as above (lead decisions, Fable where judgement is needed) |

After merge: **B17**, one full accounts-service run + money invariants on `main` (Jabran: a full run when the module is complete).

## Definition of Done
Each row: fixed with a test red on the old code (or proof it was already fixed); contract additive with exact real examples; App needs written to `app-followups.md`; money-invariants green; targeted tests for touched areas + every test faking a changed bean; an API test on the local stack for B2, B3, B5, B10–B13 and J2–J4.

## Lessons applied
Settle stack blockers at G1; what exists first; new scripts run on the stack in the engineer stage; one shared check + one table-driven test; done means complete; one reviewer (Opus 5.5 high) with the money/rights angle; no worktrees; one Gradle job per repo; never `cat` or pipe a token file.

## Never
- `--no-verify`, force push, AI attribution, GitHub workflows; builders don't push, merge or rebase; never edit an applied migration.
- Never open, print, grep the content of or copy `.env` files (incl. tracked `infra/.env`), `.local-secrets/**`, token/session files, `~/.gradle/gradle.properties` and other user-level `gradle.properties`, `~/.netrc`, `~/.npmrc`, `~/.aws/**`, or keys. Read one key only when needed (`grep -c '^key=' file`).

## Lead decisions after the rules check and Fable check (old-Mac lead, 2026-11-29)
Sources: `docs/drafts/hardening-rules-check.md` (bd16e50), `docs/drafts/hardening-fable-check.md` (17fc026).
- **Scope:** B13 and the fixed parts of B6/B8/B15 get proof only. B8 "S0 snapshot" and B15 "company-deleted event" move to an org-service backlog row. **J4 leaves this flow** and becomes its own flow after hardening (Fable's rounding rule: split by each part's remaining open amount, round down, leftover cents to the largest fractions; settle the clearing-line → item link at its G1).
- **J2 (background approval):** yes, with Fable's changes: three outcomes (right → post; definite no → `PAUSED_NO_RIGHT`; user-service down → post nothing, stay `RUNNING`); only the starter resumes; the worker builds the caller from fresh codes (`platform = false`); the start call refuses platform / Enter-company sessions.
- **J3:** `ACCOUNTS.PROJECTS.MANAGE` (Owner, Finance Manager, Accountant); **user-service migration V58** (assigned by the module lead; V57 stays budgets' spare).
- **B3 (audit outbox):** count attempts at claim, no migration; park only when attempts ≥ 20 **and** the row is older than 72 h; a separate alert on the oldest pending age; `markPublished` accepts `PARKED`; fix the backoff off-by-one. **Also in B3:** an additive `occurredAt` from the sender, stored by audit-service (today it stamps the receive time, `AuditService.kt:57`), so delayed or replayed events keep their real time (audit trail: bokføringsforskriften §§ on documentation of changes; ISA audit-trail practice).
- **Added rows (2026-11-30, lead):**
  - **B18 (FE-T6, from App AP2 decisions C11):** `/receivables/summary` and `/payables/summary` count invoices, credit notes, bills, debit notes and payments "waiting for you" without checking the person's approve right (those endpoints need only READ), while `/journals/summary` and `/payments/summary` do check it. Count only items the caller may approve; test per kind (reader without approve right → 0 waiting).
  - **B19 (seed):** `seed-demo-phase3.sh` fails on a second day ("draft invoice F": its Idempotency-Key replays a draft dated the day before against today's date). Make the seed date-stable or state-driven, like the budgets seed fix (D229).
  - **Backlog, not this flow:** GL filters by allocation origin and dimensions (A2 contract change) so budget drill can carry them (budgets E3-17).
