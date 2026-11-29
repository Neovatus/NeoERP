# ADR-022 stage 1 check (D1–D10) before 4.17

Draft 2026-11-29, not committed. Sources: ADR-022, spec `App/docs/design/specs/accounts-budgets.md` (§12 B1–B8), roadmap 4.17 + decision 3, ADR-021, ADR-023, RULES §7, D-82, allocations AD-24. Code: BackEnd `main` 868af33c. Reference systems are concepts from working knowledge; **no web source opened**. Levels: LEAD / FABLE / JABRAN. B1–B8 already need Jabran (`brief-4b-plan.md:59`).

## 1. Decisions D1–D10

| # | ADR says | Verdict | Concepts (not opened) | Level |
|---|---|---|---|---|
| D1 | Accounts owns budgets; FINANCE only; 5 permission codes | **CONFIRM.** Feature code beside `ALLOCATIONS` (`FinanceFeatures.kt:57`); codes seeded as user V55. | SAP ACDOCP; D365 budget register; BC G/L budgets; NetSuite, Tripletex, Fortnox ledger budgets | LEAD |
| D2 | One budget per year per kind; numbered versions; one official; line = account × month × dimensions; drivers | **CHANGE (3).** (a) B1: versions with a kind label, no budget-per-kind row. (b) Key amounts by `accounting_periods.id` (periods 1–12, `V2:19`), not "month", (rolling horizons cross years). (c) Lines use the existing `dimension_sets` (`V60:105`): one key with actuals (ADR-021 D8). **GAP:** one official flag mixes control budget and forecast (§3). | SAP plan category/version; D365 budget model; BC budget names; NetSuite category; Oracle scenario | (a) JABRAN (B1), (b)(c) LEAD, official split FABLE |
| D3 | Draft → Approved → Locked, reopen; nobody approves own edit/import; one-person opt-out | **CHANGE.** Add "Waiting for approval" (B5). Reopening the official version in place changes stage 2 control figures: **official always points to a frozen approved version** (reopen hands official back to the previous approved one, or revise = copy). Opt-out (Q4) as the owner switch (`ApprovalLimitController.kt:123`). | D365 plan workflow stages; SAP version lock; NetSuite approval routing; Oracle approval units | B5 JABRAN, official rule FABLE, opt-out LEAD |
| D4 | Grid, paste, spread profiles, copy ± %, export | **CONFIRM, two fixes.** "By working days" needs holidays Accounts doesn't hold (HR does, `HolidayDtos.kt`; D1 forbids the dependency): weekdays only, or drop. Rounding: spec §4.4 puts the remainder on the last month, `AllocationSplitter.kt:10-14` on the largest weight; use the splitter. | SAP/BC/D365 distribution keys; Visma even spread | LEAD |
| D5 | Excel/CSV and SIE `#PBUDGET`, whole-file refusal, file hash | **CONFIRM, scope note.** CSV (`CsvImport.kt:47`), XLSX (`ObImportController.kt:53,74`) and code lookup (`DimensionCodeResolver.kt:15`) exist. SIE `#PBUDGET`, `#DIM`, `#OBJEKT` are skipped today (`SieParser.kt:33`); by account it is small, with objects it needs an object→dimension map. **Rule:** budget lines refuse NOT_ALLOWED (`V80:33`) but ignore REQUIRED (budgets sit at higher levels; D-82). | SIE 4; D365/SAP plan at any level | objects in stage 1: JABRAN; REQUIRED rule LEAD |
| D6 | Quantity × unit price; sales/purchase plan by product; generate from actuals | **CHANGE.** Product is refused on every posting until Inventory (`MachinePostingService.kt:253-254`) and has no value owner: "plan vs actual by product" has no actual side. Stage 1: quantity × price on **any** line with a unit (also m², headcount); product part waits for Inventory. | SAP statistical key figures; D365 plan quantity/price; NetSuite statistical accounts | JABRAN (B7 scope) |
| D7 | Actuals = posted journal lines from any source, read from period balances | **CONFIRM, three rules.** (1) Sum `debit_base − credit_base` of `account_period_balances` (`V62:16`) across `txn_currency`. (2) **Exclude the year-end closing journal** (`year_end_closing`, `V13:41`) or the year's P&L actual is 0; period-13 adjustments count in the year total. (3) Department is refused on postings (`PostingValidator.kt:762-763`): department budgets show "Not split by Department" until HR's list reaches Accounts. | SAP plan/actual one key; BC budget vs G/L | LEAD |
| D8 | Forecast = actuals + remaining budget; saved FORECAST versions; full report set | **CONFIRM** computed forecast. Rows from pack layouts (`StatementReadService.kt:166`), filters `DimensionFilter` (`ReportReadRepository.kt:59`). **GAP:** rolling 12/18 months crosses the year: base = period-id lines + version horizon. | Oracle/SAP rolling horizon; NetSuite forecast category | rolling horizon FABLE |
| D9 | Company currency only | **CONFIRM** for stage 1. Base: currency code on the version, so plan rate and group currency need no line migration. | SAP/D365 budget rate type | LEAD |
| D10 | Period close doesn't freeze budgets | **CONFIRM.** | SAP optional plan lock | LEAD |

## 2. Gaps a large customer needs

| Gap | Where | Note | Level |
|---|---|---|---|
| Budget by dimension combinations | Stage 1 (covered) | B2 + `dimension_sets` | LEAD |
| Rights per cost centre / department (budget owner edits and sees only their part) | Stage 1 base | Scope keys on lines now; enforcement with ADR-023 D5 (B8) | JABRAN |
| Top-down entry: account group or total spread over accounts/dimension values by key | Stage 1 base | Reuse `AllocationSplitter` + `KeyResolver` (`AllocationKey.kt:101`, AD-24 "budget by key") | FABLE |
| Plan allocations (budget the allocated cost the way actuals are allocated) | Later, base exists | Else targets show allocated actuals against no budget | FABLE |
| Rolling forecast across years | Stage 1 base | D2b + horizon | FABLE |
| Seasonality, %, last year's actuals | Stage 1 (D4) | 12 weights per period | LEAD |
| Approval of versions | Stage 1 | B5 + "Waiting for you" count | JABRAN (B5) |
| Approval by part (department slices) | Later | D365 org hierarchy, SAP planning units | — |
| Cell-level change history (who changed what, when) | Stage 1 | Append-only log (SAP change documents) | LEAD |
| Line notes / justification | Stage 1 (small) | D365 plan justification | LEAD |
| Multi-company: same budget cycle across 30 companies | Stage 1 base | Cycle code on versions to line companies up; group roll-up with Phase 7 (decision 15) | FABLE |
| Copy a budget template to other companies | Later | Never cross-company reads (RULES §7, ADR-012) | — |
| Foreign-currency budgets, plan rate | Later (with 5.9) | D9 base | — |
| Import template XLSX + CSV | Stage 1 | As OB import | LEAD |
| Large volume (5,000 cost centres × accounts × 12) | Stage 1 | Row per line × period; server totals; paged grid | LEAD |
| SIE `#PBUDGET` export, SAF-T | Later | Q11 | — |

## 3. Bases stage 1 must lay for stage 2

| Base | ADR shape enough? | Needed |
|---|---|---|
| **Official version** | **No:** one flag for all kinds; reopen keeps it official as Draft. | Two flags: **official budget** (control basis, always approved and frozen) and **current forecast**. CHECK reads only the first. FABLE. |
| **Committed column** | Mostly. | Report API returns measures `BUDGET, ACTUAL, FORECAST, COMMITTED`; COMMITTED not sent in stage 1. LEAD. |
| **Inputs path** (D16) | **No:** lines have no source. | `source` (MANUAL, IMPORT, SIE, COPY, GENERATED, later MODULE) + `source_ref` + block id per line, so a resend replaces its block. LEAD. |
| **Matching rule** | Implicit. | One pure function, budget key (null = any) ↔ actual set, used by the stage 1 report and stage 2 buckets. LEAD. |
| **Account groups** | Unclear. | D12 groups = the report's pack layouts. LEAD. |
| **Events** | Yes. | D15 `approved`/`reopened`; payload carries both flags. |
| **ADR-023 facts** | Yes, with expanded `DimensionSetV1` (ADR-023 D3). | — |

## 4. Size and flow

- **Tables (one accounts migration + one user-service code seed):** versions, version split dimensions, lines, line amounts (line × period), version events, line change log, spread profiles (+ weights), settings (separation, budgetable ranges), imports (hash, row report), saved views (+ share), counters. About 11–12.
- **Endpoints:** versions list/create/get/delete (4); submit, approve, make official, lock, reopen, copy (6); grid read/patch (2); spread, copy ± %, generate, each preview + apply (6); import check/confirm/report (3) + template (1); export (1); budget vs actual, drill, export job (3); saved views (4); settings + profiles (4). **About 34.**
- **Files:** BackEnd about 90–110 incl. 30–40 tests. App lane separate (5 screens, 4 dialogs).
- **One flow?** Yes, like allocations (AD-27): one contract frozen at G1, three passes: **BUD-1** versions, lines, life cycle, settings; **BUD-2** import, copy, spread, generate; **BUD-3** reports, forecast, views, export. Fits only with SIE objects and product drivers out; with them, a second flow. Never posts, but add an invariant test: actual totals = trial balance for the same filter.

## For the lead's decision list

- **FABLE:** official budget vs current forecast flags and the reopen rule (D2/D3/§3); rolling horizon across years (D8); top-down spread by key and plan allocations; multi-company cycle code.
- **JABRAN:** B1 (versions with kind label); B5 (Waiting for approval); D5 SIE objects in stage 1; D6/B7 product drivers wait for Inventory (generic quantity × price now); rights per cost centre in stage 1 vs ADR-023 (B8).
