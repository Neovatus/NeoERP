# Accounts close list

Built 2026-11-29 from `docs/backlog.md`, the four BackEnd `app-followups.md` files (be-fixes, own-journal-switch, approval-limits-s5, allocations), the App spreading reports, `JABRAN-TODO.md`, `docs/drafts/accounts-roadmap.md` and `PROJECT-STATE.md`. Rows were checked against the code where a grep was cheap; a row says "checked" when it was. Paths are relative to the workspace root; BE = `NeoERP-BackEnd`, App = `NeoERP-App`; `backlog:N` is a line in `docs/backlog.md`.

**Accounts is closed when:** (1) every "BE now" row is done or moved on purpose; (2) every "App flow" row is done after the App modules exist (D-107); (3) "Later feature" and "Go-live" rows are recorded where they will be found (roadmap and go-live doc), not forgotten. Note: `JABRAN-TODO.md` was last updated 2026-11-22, so its Accounts rows may already be answered.

## BE now

| # | Item | Source | Why |
|---|---|---|---|
| B1 | Budgets stage 1 (versions, grid, budget vs actual vs forecast, approval, import, stage-2 bases; V90, user V56) | BE `docs/agents/budgets/brief.md`; roadmap 4.17; branch `accounts/budgets` | Last planned BackEnd flow of Phase 4b; briefed, not built. Includes per-cost-centre budget rights base (backlog:676). |
| B2 | Bank-evidence uploads (supplier, customer) call `requireLive` outside a transaction: `findForShare` is MANDATORY-transactional, so 500 on the real service. Checked: still open | backlog:518; `SupplierBankEvidenceService.kt:78`, `CustomerBankEvidenceService.kt:68`, `AccountsSetupJdbc` `findForShare` | Bank-detail money path; spreading's copy was fixed (6a29e6fb), these two were not. Needs a test with real wiring. |
| B3 | Accounts audit claim never counts attempts, so a crash-looping event retries forever | backlog:433; `AuditOutboxJdbcAdapter.kt:77-79` (only `markFailed` adds, :115). Checked: open | Audit trail stalls silently; count at claim and park after N. |
| B4 | Allocation journals: lift the 1000-line ceiling for this origin | backlog:674; `AllocationSupport.kt:93` takes `JournalDraftService.MAX_LINES` | Large customers (many targets × groups) get `ALLOCATION_TOO_MANY_LINES`; the engine already sets limits per journal type. |
| B5 | Approval read for "nobody can finish this approval" across steps (distinct people, contributors excluded) | backlog:675; AL-S5 §10.6 covers per-step only (unconfirmed for cross-step) | A poster learns too late; wrong "KEEP_LATER_STEP" for the one free approver. |
| B6 | Spreading audit gaps: dimension fix re-inserts WAITING_POST_AGAIN without REVERSE audit row; no SKIP audit row for a move that starts skipped; History `POSTED_AGAIN` lacks `laterFiscalYear` | backlog:641, 511, 643; `SpreadingRunPoster.kt:230-249` | Audit completeness on money journals. |
| B7 | Draft journal lines get a new UUID and `lineNo` on every save | backlog:463; `JournalDraftService.kt:797-800` | Blocks any per-line state across saves (spreading intent, notes). |
| B8 | Missing tests/examples: BOOKS_NOT_LIVE hint order; `HAS_JOURNALS details.count`; invoice `LINE_INCOMPLETE` taxCode HTTP test; `OB_ACKNOWLEDGE_REQUIRED` example; Add-account `dimensionRules` fixture; S0 REPEATABLE READ snapshot test | backlog:60, 89, 487, 639, 504, 17 | Proof gaps for rules already built. |
| B9 | Flaky `DimensionSetConcurrencyTest` (fixed 30 s wait, `…ConcurrencyTest.kt:48`) | backlog:424 | Gate noise; scale the wait or bound the pool. |
| B10 | Contract gap: sales-invoice list rows omit `creditedTotal` (only the detail has it: `ReceivablesJson.kt:148`, list is `documents` at :72). Checked: open | backlog:326 | App reads it as optional; send it or drop it from accounts-b §7.5. |
| B11 | Server period names ("Jan 2026") reach the App in English; send an ISO period (year + number) | backlog:631 | nb/sv/da show English months and wrapped dates; BE contract first, then App. |
| B12 | Journal detail: caller's roles on `actions.post` for the two-person banner | backlog:435 | Banner is generic until the field exists. |
| B13 | Company default sales and purchase tax code (setting or pack flag) instead of the highest-rate rule | backlog:327 | NO domestic bill can default to an import VAT code: wrong VAT. |
| B14 | `approval.periodNotice`: set in the BE (`JournalApprovalStepsTest.kt:226`) but no example and the App ignores it; decide keep or drop | backlog:491 | Contract says one thing, App does another. |
| B15 | Small tidy batch: report `branchId`/`costCentreId` params, free-value slot check (269 items 3-4); chart-preview `journals` count (56); company-deleted event (23); export-job lock eviction (220); demo data with overdue buckets (297) | backlog:269, 56, 23, 220, 297 | Low; picked up while touching the files. |
| B16 | Docs: `db-design.md` has no Accounts sections for V63, V64, V66-V71, V84-V87 (checked); accounts contract headers still "draft/not built" (roadmap rows 4, 6, 8); add go-live rows for A1 speed, audit lag and AR/AP alerts (none exist; checked) | backlog:275, 293; roadmap:57-61 | Part of "recorded". |
| B17 | Closing run: accounts-service full suite and money invariants once on `main` after budgets (skipped after FC-55) | backlog:645; D-106 | Proof that the closed state is green. |

## App flow (after D-107)

| # | Item | Source | Why |
|---|---|---|---|
| A1 | Owner own-journal switch: one refusal sheet for `OWNER_OWN_NOT_ALLOWED`, hints, `OTHER_APPROVER_EXISTS`, `LIMITS_OWNER_NAMED`, `DECIDERS_UNKNOWN` (A1-A12) | BE `docs/agents/own-journal-switch/app-followups.md` | BE merged (0c712ac3); App has nothing. |
| A2 | Approval limits S5-S6: payment/refund "Take back", WITHDRAWN label, NOBODY_CAN card, approve-refusal words, steps card (P2) (A1-A8) | BE `docs/agents/approval-limits-s5/app-followups.md`; roadmap 4.8 | BE merged (873feb90). |
| A3 | be-fixes App sides: DOCUMENT_DATE_AHEAD texts, post-dated guidance, ageing `sharedWith`, null qty/price on credit notes, "Posted by Spreading job", guard-code texts, 503; 6 user-guide pages (A1-A8) | BE `docs/agents/be-fixes/app-followups.md` | BE merged (1fe75dce). |
| A4 | Allocations screens (list, detail, editor, keys, bulk run, reverse and run again), 30+ refusal and outcome texts in 4 languages, spec fixes, user guide | BE `docs/agents/allocations/app-followups.md` §1-4 | BE merged (868af33c); App not built. |
| A5 | Budgets screens and words | spec `accounts-budgets.md`; follows B1 | Same pattern as A4. |
| A6 | Dimension-rule screens: danger border on refused pickers; required markers; squeezed "Default income account" label; branch inactive default cannot be cleared; journal breadcrumb; spreading cost-centre prefill | backlog:467, 474, 469, 488, 616, 640 | Rules built; edges unfinished. |
| A7 | Report and QA1 leftovers (4.18): exact dates, phone period line, GL hint, P12/P13 note, balance sheet "As at", QA1 G15/G19/G25/G30/G44 | backlog:395-412; roadmap 4.18 | Needs BE exact-date support first for one item. |
| A8 | Spreading and OB-import leftovers: spread intent on draft bill, journal-line source picker, OB wizard unify and error details, "Date after today" warning, posted credit note 0 qty (App side of B10-B12) | backlog:516, 294-295, 651, 642 | Small App tails. |
| A9 | Quick-add and picker tails, default tax code in editors, period-name formatting | backlog:324-327, 631 | Wait on B11, B13. |

## Later feature

| # | Item | Source | Why |
|---|---|---|---|
| L1 | Document output, e-invoicing (NO EHF send and receive, DK, FI, IS), FBR provider F2; folds signed subtotals, customer-language lines, advance receipt text | Phase 5.1-5.4; backlog:243, 251, 276, 278, 283, 287 | First in Phase 5. |
| L2 | Bank and cash, reconciliation, payment files, first-payment-to-new-bank-account step (AS-8), frozen-snapshot payment files (AS-9), match on both references | Phase 5.6-5.8; backlog:280, 667-668 | Bank slice not started. |
| L3 | Multi-currency incl. payment rate-move band (AS-4); FX | Phase 5.9; backlog:666 | Needs FX documents first. |
| L4 | Advance deductions across a VAT rate change | Phase 5.11 | Due before first production customer or 2027-07-01. |
| L5 | Pack edition: advance accounts take project/cost centre, PK-WHT rates, C18 overlay, `advance_input_tax_point` in CSV | Phase 5.12; backlog:268, 296, 289, 263 | Pack content, statutory. |
| L6 | Invoice and bill reversal (SOURCE_REFUNDED guard, advance restore) | Phase 5.14; backlog:262, 265 | No reversal path yet. |
| L7 | Posting V2, integrations (machine endpoints pinned to test client), payroll posting | Phase 5.13-5.15; backlog doc line 81 | Timed by Payroll. |
| L8 | Attachments; close workbench, task list, SoD review, exports, trend P&L, comparatives, fixed assets | Phase 5.5, 5b.1-5b.7 | After Phase 5. |
| L9 | Tax returns, SAF-T (NO, DK), SIE ties, SAF-T reader | Phase 6; backlog:277, 313, 98 | Per-country launch gates. |
| L10 | Consolidation, intercompany, franchise charges and group view | Phase 7, L.3-L.4 | After launch. |
| L11 | Allocations: whole-quarter/half-year/year runs (`ALLOCATION_SCHEDULE_MONTHLY_ONLY`), headcount key from HR | backlog:673; L.9 | Monthly only by decision AD-38. |
| L12 | Spreading: tax-difference report, K2 hint, "Needs you" notification, later-fiscal-year warning | backlog:505-508 | Needs notification service and tax rules. |
| L13 | Post-dated cheque register, posting-date override, flag a lone switch-on after removing an approver | backlog:650, 652, 659 | Not needed now (BF-4). |
| L14 | Budgets stage 2 (check, reserve, commitments); ADR-023 reporting; branch-limited access; hash-chained ledger; GRNI to Purchasing; payee verification go-live | roadmap L.5-L.14 | Wait on other modules or ADRs. |

## Go-live

| # | Item | Source | Why |
|---|---|---|---|
| G1 | A1 posting speed on a representative host: p95 251 ms (target 150), 16.9 posts/s (target 50); lock-hold time | backlog:59, 669 | Jabran 2026-11-28: end of Accounts. |
| G2 | Audit outbox lag: 174,179 rows (about 5 h) pending after the S5 load run, ~550 rows/min | backlog:669 | Same host test; no go-live row yet (B16). |
| G3 | Alert rules on AR/AP control-difference gauges; money invariants on a schedule | backlog:255; ERP-Q3 | Gauges exist, no alerts. |
| G4 | Read-only pages when a feature is off but records exist; FE-2 membership check cache; org token cache; auth Hikari leak | backlog:270, 272, 274 | Hardening lane G.7. |
| G5 | Remove D-202 subject fallback; ACC-R16 shared reveal limiter; ACC-R13 plaintext-column drop test; commons-fileupload2 GA | backlog:371, 229; go-live ACC-R16, ACC-R13 | Hardening lane G.8. |
| G6 | Pack content UNCHECKED against official sources (SE extension numbers, NO SAF-T, PK sources); NO books made before V85 lack 1749 | backlog:7-9, 510 | Accountant sign-off ERP-Q1 per country. |
| G7 | Demo passwords committed: never on a hosted stack; ERP-Q1, ERP-Q2, ERP-Q4, ERP-Q5 | backlog:388; go-live doc | Release gates. |

## Jabran

| # | Item | Source | Why |
|---|---|---|---|
| J1 | Opening items: hand-entered original invoice number, or import-only | backlog:436 | Product scope. |
| J2 | Opening-items "Approve all" as a server-driven background run | backlog:490 | BE-App contract change. |
| J3 | Split `ACCOUNTS.DIMENSIONS.MANAGE` into project and definition rights | backlog:318 | Spec wants accountants to create projects. |
| J4 | Branch on clearing control lines; proportional dimension splitting of clearing lines | backlog:638, 470 | AR/AP by branch may not net to zero. |
| J5 | Map 18 NO accounts to SAF-T standard accounts; Regnskap Norge names licence (C4); chart top-up for 1749 | backlog:509-510; TODO C4 | Needs legal or accountant input. |
| J6 | FBR: document date or issue time decides NOT_REQUIRED | backlog:278 | Question for accountant. |
| J7 | Danish labels "Stornér" and "Fjern" native check; refresh the to-do list (P1-P4, K1-K4, C1-C3, G1-G4, N5, N8 are Phase 5, country or go-live) | backlog:576; `JABRAN-TODO.md` | Only a Danish speaker; list is 7 days old. |

## Already done (not listed as open)

DELETE guard on posted journal events (`V11:163`); audit dedup by event id (`AuditEventHttpSender.kt:79`, audit V7/V8); decide-roles read and `confirmedByUserId` (user `UserRouteRuleParityTest.kt:459`, `ConfirmedByUserIdTest`); import `discardedByName` (`JournalImportController.kt:197`); refund transfer details without a route (`RefundController.kt:318`); wrong-company journal request (`JournalsHost.kt:124`); company-local today, post-dated rules, guard errors, ageing ties (BE#21 `1fe75dce`); own-journal switch, AL S5-S6, allocations merged; realtime (RT-0..5) on `main`; `reports.md` and `year-end.md` user-guide pages exist; ADR-005 note and `accounts.md` banner exist.

## Totals

BE now 17 · App flow 9 · Later feature 14 · Go-live 7 · Jabran 7 (54 rows).

## Suggested order for "BE now"

1. **Flow 1, hardening (B2-B9, B14-B15):** bank-evidence transaction, audit attempts, allocation ceiling, cross-step approval read, spreading audit rows, stable draft line id, tests, flaky test, tidy. Money and audit first; no migration needed.
2. **Flow 2, budgets (B1):** already briefed on `accounts/budgets`; then run B17 on `main`.
3. **Flow 3, App contract gaps (B10-B13, B16):** list `creditedTotal`, ISO periods, banner roles, default tax codes, docs and go-live rows. Do before the App modules start, so the App flow has every field.
