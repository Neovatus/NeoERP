# ADR-022 stage 1: Fable decisions on the rules check

Draft 2026-11-29, not committed. Fable 5.2 audit of `adr-022-stage1-check.md`. Code checked on BackEnd `main` 868af33c. Reference systems from working knowledge, no web source.

## Two findings first

1. **Jabran already answered B1–B8** (`brief-4b-plan.md` "Decisions (Jabran 2026-11-22)": B1–B4, B6–B8 as recommended; B5 after the Fable check). Only a *change* to an approved answer goes back to him.
2. **Period-id keys (check D2b) don't hold.** The next fiscal year can be created only three months before it starts, and OPEN (`FiscalCalendar.kt:92-94`, `FiscalYearService.kt:117`). Budget rounds start earlier; an 18-month forecast reaches a year that cannot exist (F2).

## FABLE points

### F1. Official budget, current forecast, reopen: DECIDE

- Two roles, not one flag: `OFFICIAL_BUDGET` (kinds Original, Revised) and `CURRENT_FORECAST` (kind Forecast), stored as pointers `(company, role, fiscal-year start) → version`, unique, moved in one transaction with a note, only onto an Approved or Locked version (B5 c6).
- Stage 2 `CHECK` reads `OFFICIAL_BUDGET` only. Report Forecast = actuals + remaining periods of the current forecast, else the official budget.
- **Reopen of a version holding a role is refused** (`VERSION_IN_USE`); next step **Revise** = copy to a new Draft, kind Revised, editors carried (B5 c4). Reopen stays for versions with no role. Not "hand back to the previous approved": that silently changes stage 2 limits.
- Amends D3, spec §4.7/§7, D15 payload; a test per rule. Tell Jabran; no scope change.
- Concepts: SAP budget versus plan versions, changes by supplement documents; D365 budget register versus budget plans.

### F2. Rolling horizon across fiscal years: DECIDE

- Line amounts are keyed by **period start date**, not period id. Actuals join on `accounting_periods (company_id, start_date)` (index `V6:298`), periods 1–12; period 13 counts in the year total.
- A version carries `horizon_from` / `horizon_to`. Original and Revised: one fiscal year, existing or projected (the calendar continued by month). Forecast: 1–24 contiguous periods across years; it can be current forecast for each year it touches.
- APIs return the period column list; nothing assumes 12. A year created with other dates than projected flags its versions for review.
- Why: ADR-021 D1 (documents carry a date, never a period id); stage 2 buckets use `window_start` (D13); a November order for January must be checkable before that year exists.
- Concepts: BC budget entries by date.

### F3. Top-down spread and plan allocations: DECIDE

- B3 (approved) stands: no amounts on account groups. Top-down is an entry tool writing ordinary lines.
- Base now: one distribute preview/apply contract (`across`: PERIODS, DIMENSION_VALUES, ACCOUNTS; `weights`: PROFILE, KEY, ACTUALS) on `AllocationSplitter`; line `source`, `source_ref`, block id (check §3); amounts signed in ledger sign, negatives allowed. Stage 1 builds PERIODS; DIMENSION_VALUES by allocation key follows, no migration.
- Plan allocations: later, same block base. But allocations default to "the same accounts, cost centre moves" (`accounts-allocations.md:200`): after a run the sender shows zero actual against a full budget. **Stage 1 condition (BUD-3):** report option "Actuals: with allocations (default) / before allocations", from journal source ALLOCATION (`JournalModels.kt:461`).
- Concepts: SAP plan assessment cycles; D365 budget plan allocation schedules.

### F4. Multi-company cycle code: DECIDE, one column

- `cycle_code` on the version, nullable (e.g. `BUD-2027`); Copy and Revise carry it; it travels in the D15 payload and the ADR-023 fact. Not unique, no master table: no group owner exists before Phase 7 (decision 15).
- Concepts: SAP version id shared across company codes; D365 budget cycle.

## JABRAN points

| Point | Result |
|---|---|
| **B1** kind label | **DECIDED** (approved). Condition: the kind fixes which role a version may hold (F1); fixed after first approval. |
| **B5** Waiting for approval | **DECIDED** (approved; Fable conditions 1–8). F1 changes only reopen. |
| **B8** rights per cost centre | **DECIDED** (approved): READ and EDIT cover the whole company in stage 1. Condition: every read, write, total, export and drill passes one `BudgetScope` predicate (returns all now). **Correction:** ADR-023 will not supply this scope; it mirrors the source module (D5, Q11). "Budget owner per cost centre" is an Accounts feature (additive table; D365 planning by organisation hierarchy): backlog row before stage 2. |
| **B7** product drivers | **NEEDS JABRAN** (Q1): changes the approved "product dimension only". |
| **SIE objects** | **NEEDS JABRAN** (Q2): narrows accepted D5 and its acceptance test. |

## Needs Jabran

**Q1 (B7).** "You approved quantity × price lines for products only, but no posting can carry a product until Inventory exists (`MachinePostingService.kt:254-255`). Allow quantity × price on any budget line, with a unit, split by any dimension that works today, including your own such as 'Product group', and add real products when Inventory ships?" **Recommend yes**; `item_id` is already in the dimension sets. Trade-off: no plan by real product until Inventory. Concepts: SAP statistical key figures, D365 quantity × unit price.

**Q2 (SIE).** "Swedish SIE files split the budget by cost centre and project. Read only account totals in 4.17 and build the cost-centre/project reading once, for journals and budgets together, as the next flow? Or inside 4.17?" **Recommend totals now, shared 'SIE objects' flow next**: the parser ignores `#DIM`/`#OBJEKT` (`SieParser.kt:33`), and a cost-centre budget is useless while imported actuals carry none. Trade-off: until then the split comes only through Excel import. Either way the row with an empty object list is the account total; never add object rows to it (confirm in SIE 4).
