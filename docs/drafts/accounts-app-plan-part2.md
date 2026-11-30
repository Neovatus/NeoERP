# Accounts App flow, part 2: plan (draft, old-Mac lead, 2026-11-30)

Paper plan (L40 check) for the App sides of **budgets** (BE#27) and **hardening** (BE#28), both on BackEnd `main`.
Part 1 (`accounts-app-plan.md`, AP1-AP4) is merged on App `main` `c338390e3`; its §1 decisions P1-P10, §7 builder
notes and the lead decisions at its end still hold and are not repeated.

**Evidence base.** App `origin/main` `c338390e3`; BackEnd `origin/main` read with `git show` only. Every "file:line"
below was checked with `git grep` / `git show` on App `c338390e3`. Paths as part 1: `acc/` =
`NeoERP-App/composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`; `res/` =
`NeoERP-App/core/resources/src/commonMain/composeResources/values*/`; `BE fx/` = BackEnd
`docs/api/fixtures/app/accounts/`; `App fx/` = `NeoERP-App/composeApp/src/jvmTest/resources/fixtures/app/accounts/`.

Sources read: BackEnd `docs/agents/budgets/app-followups.md` (BUD-1/2/3 texts and notes),
`docs/agents/hardening/app-followups.md` (AF-1..AF-13), `docs/api/accounts-budgets.md` §1-§4, §10.1, §10.2, §10.8,
§11.1-§11.7, `accounts-a1.md` "Hardening amendments", `accounts-approval-limits.md` §10.6,
`accounts-opening-items-import.md` §4.4 (J2), `accounts-a0.md` §6.12 (AC418 defaults); App spec
`docs/design/specs/accounts-budgets.md`; App reviews `docs/agents/accounts-app-ap{1,2,3,4}/review.md`.

## 1. Batches and order

| Order | Batch | What | Size | Branch |
|---|---|---|---|---|
| 1 | **HF1** | Hardening App sides: AF-1 B5, AF-3 B7, AF-4 B11, AF-5 B12, AF-6 B10, AF-8 J2, AF-9 J3, AF-11 B15, AF-13 B8; checks for B13, B14, B18, B4, B6 | **M** (~1.5k lines incl. tests, ~30 keys) | `accounts/app-hf1-hardening` |
| 2 | **BP1** | Budgets core: package, data layer, versions list, version detail and life cycle, the grid (typing, paste, Undo, change log, driver lines), settings and spread profiles, menu and feature gate | **XL**, two passes on one branch (BP1a list/detail/life cycle/settings; BP1b grid) (~6-7k lines, ~230 keys) | `accounts/app-bp1-budgets-core` |
| 3 | **BP2** | Entry tools: spread, copy ± %, revise, generate from actuals, import (CSV/XLSX/SIE) with check report, template, version export, long writes (202 jobs) | **L** (~3.5k lines, ~140 keys) | `accounts/app-bp2-budget-tools` |
| 4 | **BP3** | Budget vs actual vs forecast report (area home), compares, flags, drill, Save as forecast, saved views, report export, overview card | **L/XL** (~4.5k lines, ~120 keys) | `accounts/app-bp3-budget-report` |

Why this order: HF1 is small, touches only existing screens and closes the part-1 "waits for B10-B14" list, so it
goes while the lead prepares the budgets briefs. BP1 → BP2 → BP3 follow the BackEnd passes BUD-1/2/3 (each pass's
contract and texts are complete on their own); BP3 needs BP1's version picker and BP2's job polling. One App builder at
a time, each branch cut from `main` with a draft PR into `main` (D-93/D-95), merged by the lead after review (D-112).
BP1's two passes share one branch and one review (as AP4).

## 2. Decisions taken in this plan

| # | Decision | Why (sources) |
|---|---|---|
| Q1 | **Budgets lives in `acc/budgets/{data,domain,presentation,ui}`**, self-contained as `acc/allocations/` is (imports `:core:*`, `:designsystem` and Accounts' shared types only; no Koin call; no feature→feature import). | Part 1 P1 (M6 stays a `git mv`); allocations already proved the shape (`acc/allocations/data/AllocationsApi.kt` …). |
| Q2 | **Menu and gate as allocations (P9):** Accounts → Budgets after Reports, shown when `FINANCE.BUDGETS` is on and the person has `ACCOUNTS.BUDGET.READ`. Feature off: menu hidden; reads still open from a link, read-only with the `featureOff` notice; no write offered. Buttons come only from `actions.*.allowed` / `blockedBy` (contract §4.1), never re-derived. | Contract §1 (reads answer while off, writes 403); budgets follow-ups §3. |
| Q3 | **Area home:** BP1 opens the versions list of the current fiscal year; BP3 switches the home to the report (spec §3) with the versions list one click away. | The report does not exist until BP3; the spec's home is kept, only staged. |
| Q4 | **Grid saving = save on cell commit** (leaving the cell, Enter, Tab), not per keystroke: a typed cell is one E14 `PATCH` with the line's `version`; a paste, a block delete, Add line and Remove line are one E15 batch with `contentVersion` and an `Idempotency-Key` (reused on a retry after no answer). The "Saved 10:41" line updates from `versionHead`. | Spec B4 (autosave); contract §1 concurrency and idempotency; Excel/Adaptive/Anaplan commit per cell. |
| Q5 | **Undo = the person's own batches of this page, newest first** (Ctrl/⌘ Z and an Undo button): E17 with the batch id the write answered; `UNDO_STALE` / `UNDO_NOT_AVAILABLE` / a 422 line code are shown and the grid stays as it is (follow-ups §3, review 1 M1/M2). Anyone's batch can be undone from the change log (E16) per batch; per-line history opens from the row menu. | Spec §4.3 "Undo per action" (BD-37); contract E16/E17. |
| Q6 | **Natural sign on screen, ledger sign on the wire.** The App flips by `account.normalBalance` both ways (typed revenue 650 000 → `"-650000.00"`); totals revenue/cost/result shown natural ("Result 4 400 000,00 profit"). One pure function, tested both ways for debit- and credit-normal accounts, driver lines too (`side × q × p`). | Contract §1 Money, §4.3 E14 (`side −1`); follow-ups §3. |
| Q7 | **Empty vs zero:** a missing cell is empty (no budget), `"0.00"` shows `0`; clearing a cell sends `"amount": null`; typing 0 sends `"0.00"`. | Contract §1 "No budget is no row"; spec change BD-37 §4.3. |
| Q8 | **Grid width:** the entry grid (`designsystem/.../NeoEntryGrid.kt`) from **760 dp**; below it each line is a card (account, dimensions, year total) that opens a month sheet to edit that line (twelve fields, driver: quantity and price). Paste, block select and the change log by batch are wide-screen only; Spread/Undo stay on phone. | AP3 lesson (entry tables from 760 dp, `building-blocks.md` 3c); industry mobile planning tools edit per line. |
| Q9 | **Paging:** grid pages of 200 lines by cursor (E13 default), loaded as the person scrolls; account-group subtotals use the server's `totals.scope` / `totals.version` and "Totals include lines not shown" when `filtered` or `linesNotShown` (never summed in the App across pages). | Contract §4.3; spec §6 "totals computed on the server". |
| Q10 | **Stale version = "Load their version"** everywhere in budgets: a 409 `VERSION_CONFLICT {changedByName, changedAt}` shows "{name} changed this version at {time}" with **Load their version** (re-reads detail and the grid page); the typed cell keeps its value marked until then. No "Keep mine as a copy" in the grid (the Copy tool does that on purpose). Approve's 409 reloads, 428 is a bug (logged, generic text). | AP4 F1 lesson; follow-ups §3. |
| Q11 | **Long writes (202)** reuse the export/SIE action pattern (`acc/data/mapper/ExportsMapper.kt:112` `actionOf`, polling `statusUrl`): progress line on the version; `SUCCEEDED` opens the version; `FAILED` words the refusal code with BUD-2 texts; `blockedBy: JOB_RUNNING` disables writes with "A job is running on this version". | Contract §10.8. |
| Q12 | **Words:** every budgets code and label in four languages from the follow-ups tables as written (part 1 P10 and the lead decision: native check is a go-live row). The App translates only what the BackEnd gave in English: the import-template text (BUD-2), the 30 unit names (F-5; `units-of-measure.json` codes) and screen labels from the spec. Word only what the server says: no extra advice the server's text does not give (AP1 F2). | Follow-ups §1, BUD-2/3; AP1 lesson. |
| Q13 | **Drill** (BP3) opens the existing general ledger with the row's `drill.ledgers[].query` mapped onto `GlRules` filters (`acc/presentation/reports/gl/GeneralLedgerViewModel.kt:228`), one account directly, several: pick the account first. Budget figure → the grid filtered by `drill.lineIds`. No drill when `canDrill` is false; `drillUnavailable` worded under the report. | Follow-ups BUD-3 drill (review 3 M1). |
| Q14 | **Report export, version export and import file downloads** go through the existing exports list (`GET /exports`, `/file`); `EXPORT_TOO_LARGE` and the 403 after a right was removed are worded. | Contract §10.1 E41, §11.1 E43. |
| Q15 | **Filters show only dimensions the company has** (same pickers as the reports' `NeoMultiSelect`): Department only with HR, Product only with Inventory; a version not split by a filtered dimension shows `budgetNotSplitBy` above the table. | Contract §2 `splitDimensions`, BUD-3 notes. |
| Q16 | **B12 banner wording** is a role list, not a verb sentence: "Someone else must post it: you are its {creator, submitter and editor}", role nouns joined with the locale's list join (en/nb/sv/da "and"/"og"/"och"/"og"). Avoids 2^5 sentence variants per language. | AF-5; contract A1 B12 (`CREATOR`, `SUBMITTER`, `EDITOR`, `TEMPLATE_CONTRIBUTOR`, `ALLOCATION_CONTRIBUTOR`). |
| Q17 | **B11 scope = journals only** (list cell, detail fact line and the period notice). The other English names (spreading History, recurring months, scheduled reversals, year-end, allocations `reversal.periodName`) stay on the BackEnd backlog row "B11 rest". | AF-4. |
| Q18 | **J2: the opening-items import stops looping.** Approve all and Continue start with `background: true`; the page polls `GET …/{id}` (`approvalRun`) every 3 s while the page is open (stops on leave, resumes on return); 409 `APPROVAL_RUN_ACTIVE` with `stillRunning: true` is never an error. | AF-8; contract opening-items §4.4 J2. |

## 3. Follow-up check (L40): App `main` vs every claim

Status: **done** (proof, no work), **partly**, **not**. "Batch" = where the work lands.

### 3.1 Hardening (`hardening/app-followups.md`)

| Row | Claim | App today (file:line) | Status | Batch |
|---|---|---|---|---|
| AF-1 B5 | `approval.finish {possible, code, openSteps, fillableAtOnce}`; "Nobody can finish this approval: add {n} more people who may approve" | `ItemApprovalDtos.kt` has no `finish`; per-step only: `presentation/approvalsteps/ApprovalStepsRules.kt:109` (`unfillable`) | not | HF1 |
| AF-2 B14 | drop `approval.periodNotice`, word from `period.status` | the DTOs never read it (no hit in `data/`); the notice is built locally from the period: `journals/state/JournalDetailState.kt:472-480` | done (but :480 passes the English `p.name`: fixed by AF-4) | HF1 (AF-4) |
| AF-3 B7 | send each draft line's `id` on PUT; identity by id; 400 `lines[i].id: duplicate` | `data/remote/dto/AccountsA1Dtos.kt:358` `JournalLineBodyDto` has no `id`; `:191` `lineNo` | not | HF1 |
| AF-4 B11 | journal `period.startDate/endDate/isAdjustment`; month and year in the person's language; adjustment from `number` + `fiscalYearCode` | `AccountsA1Dtos.kt:23` `JournalPeriodDto` (id, number, name, status, fiscalYearCode); `domain/model/JournalModels.kt:104`; list cell `journals/state/JournalsListState.kt:182`; notice `JournalDetailState.kt:480` | not | HF1 |
| AF-5 B12 | `actions.post.roles` / `actions.approve.roles` name the caller's part | `AccountsA1Dtos.kt:229` `JournalActionDto(allowed, blockedBy)`; banner by `blockedBy` only, `JournalDetailState.kt:349`; refusal path already reads `details.roles` (`presentation/AccountsWording.kt:745`) | partly | HF1 |
| AF-6 B10 | sales-invoice list `creditedTotal`: show "Credited" on rows | read optional `data/remote/dto/ReceivablesDtos.kt:76` (comment :75 "server's list omits it" now stale); used only for "credited in full" `receivables/SalesDocumentsList.kt:147`; no amount shown | partly | HF1 |
| AF-7 B18 | badges follow approve rights (reader 0) | the App shows the server's counts (`presentation/AccountsCounts.kt`); no change | done | HF1 simulator check |
| AF-8 J2 | `background: true`, poll `approvalRun`, `pausedReason`, starter-only Continue, `IMPORT_STATE` with `runId`, `APPROVAL_RUN_ACTIVE stillRunning` | approve body `data/remote/OpeningImportApi.kt:143-144,195` (no `background`); loops `presentation/openingimport/OpeningImportPageController.kt:284` (submit-all) and `:356-359` (continue); `OpeningRunDto` `OpeningImportDtos.kt:66` has no `pausedReason`; status `PAUSED_NO_RIGHT` known (`domain/model/OpeningImportModels.kt:41`); starter-only Continue `OpeningImportPageController.kt:96` | partly | HF1 |
| AF-9 J3 | projects add/edit/deactivate/reactivate on `DIMENSIONS.MANAGE` **or** `PROJECTS.MANAGE`; delete stays `DIMENSIONS.MANAGE`; role editor shows "Projects · Manage" | `presentation/DimensionsAccess.kt:82` one flag `manageDimensions` from `DIMENSIONS_MANAGE`; no `PROJECTS.MANAGE` anywhere; role-editor label is built from the code's parts (`people/presentation/PeopleLabels.kt:96`), so the word "Projects" must exist in `neoPermissionWordLabel` | not | HF1 |
| AF-10 B4 | allocation `limits.maxLines` 5000; journal detail renders up to 5 000 lines lazily | `allocations/data/AllocationsSetupDtos.kt:109` reads `maxLines` | done for the limit; builder confirms the journal detail lines are in a lazy list (test with 5 000 lines) | HF1 |
| AF-11 B15 | chart preview `journals`: "Delete or post the {n} journals first" | `data/remote/dto/AccountsA0Dtos.kt:186` `ChartPreviewDto` has no `journals` | not | HF1 |
| AF-12 B6 | spreading History `POSTED_AGAIN.details.laterFiscalYear` IAS 8 note | read: `data/remote/dto/SpreadingChangeDtos.kt:96`, `domain/model/SpreadingChangeModels.kt:146`, mapper `SpreadingChangeMapper.kt:110` | done (builder confirms the History item shows it, one test) | HF1 |
| AF-13 B8 | new examples `ob-import/confirm-acknowledge-required.json`, `dimension-rules/set-rules/add-account(-request).json` | not in `App fx/` | not | HF1 |
| B13 | company default sales/purchase tax codes prefill the editors | AC418 already: `payables/BillEditor.kt:310,388`, `payables/DebitNoteEditor.kt:272`, `receivables/InvoiceEditor.kt:239`, `receivables/CreditNoteEditor.kt:273`, `payables/PayablesSupport.kt:116`; test `commonTest/.../payables/CompanyDefaultTaxPrefillTest.kt` | done (no AF row; simulator check only) | HF1 simulator |

### 3.2 Budgets (`budgets/app-followups.md`)

Nothing of budgets exists in the App (no `budget` package, DTO or string; only the spec and rig
`docs/design/screen-rig/accounts-budgets.jsx`). Every row is **not**; the batch column says where it lands.

| Follow-up | Batch |
|---|---|
| §1 BUD-1 message texts (58 code rows + status, kind, role and action labels; `ACCOUNT_LINES_INACTIVE` warning) | BP1 |
| §1 unit names nb/sv/da for the 30 pack units (F-5) | BP1 (driver lines) |
| §2 spec text changes BD-37 (§2 Owner row, §4.2, §4.3, §4.7, §4.8, §9, §11 rig: no Department split, Cost centre × Project) | BP1 (spec + rig) |
| §3 contract notes: `actions`, natural sign, empty vs `0`, `If-Match` on Approve, line `version` / `contentVersion`, `Idempotency-Key`, `fiscalYear.exists` "Projected", `waitingForYou` / `needsYou`, unknown enums, "Edited by" = last content change, Undo refusals, role 409 on Make official | BP1 |
| BUD-2 texts (34 code rows + `TOO_MANY_CELLS`, `TOO_FEW_CELLS`, `XLSX_FORMULA_NO_VALUE`, percent `min -100.0`, `lineIds max 50000`) | BP2 |
| BUD-2 notes: template text (App translates nb/sv/da), driver spread = quantity, Copy's three targets, 202 jobs, SIE "Account totals only" and year picker, spec §4.4 rounding text | BP2 |
| BUD-3 texts (`ACTUALS_THROUGH_INVALID` ×3, `VIEW_NAME_TAKEN`, `VIEW_FILTERS_INVALID`) and notes (actuals hidden, committed hidden, not split by, forecast sources and open-period marker, flags, quantities, drill, zero-budget flag "—", Save as forecast, views, export and `EXPORT_TOO_LARGE`, `ACCOUNT_NOT_BUDGETABLE INACTIVE`, clearing a view filter with a blank key, spec §4.6 text) | BP3 |
| User-guide page `docs/user-guide/accounts/budgets.md` (none exists) | BP1 creates; BP2, BP3 extend |

## 4. HF1: hardening App sides (size M)

**Files.** `data/remote/dto/ItemApprovalDtos.kt` + `ItemApprovalMapper.kt` + model (`finish`);
`presentation/approvalsteps/ApprovalStepsRules.kt` (+ the steps card text); `AccountsA1Dtos.kt` (`JournalLineBodyDto.id`,
`JournalPeriodDto.startDate/endDate/isAdjustment`, `JournalActionDto.roles`), `JournalsMapper.kt:180`,
`JournalModels.kt:104`, the journal editor state (line identity by id), `JournalsListState.kt`, `JournalDetailState.kt`
(:349 banner, :480 notice), `JournalWording.kt` (period words, role list); `ReceivablesDtos.kt:75-76`,
`SalesDocumentsList.kt` (a "Credited" amount under Open when > 0); `OpeningImportApi.kt`, `OpeningImportDtos.kt`
(`background`, `pausedReason`, 409 `runId`), `OpeningImportPageController.kt` (no loop; poll), its wording;
`DimensionsAccess.kt` (`manageProjects`), the projects page actions, `AccountsAccess.kt` `ALL_CODES` (+
`PROJECTS.MANAGE`, i.e. `ACCOUNTS.PROJECTS.MANAGE`),
`neoPermissionWordLabel` word "Projects" if missing; `AccountsA0Dtos.kt:186` (`journals`) and the Replace chart dialog;
mocks for each; `App fx/` additions (AF-13 files, hardening examples the brief names).

**Contract fields.** `approval.finish {possible, code: "NOBODY_CAN_FINISH", openSteps, fillableAtOnce}` (null when
decided/Standard); `lines[].id` on PUT, 400 `fieldErrors["lines[i].id"] = "duplicate"`; `period {id, number, name,
status, fiscalYearCode, startDate, endDate, isAdjustment}`; `actions.post.roles[]`, `actions.approve.roles[]` (only with
`blockedBy` `CONTRIBUTOR` / `TEMPLATE_CONTRIBUTOR`); list row `creditedTotal`; opening import approve `{…, background:
true}`, `approvalRun.pausedReason` (`NO_RIGHT`, `NOT_COMPANY_OWNER`, `MODULE_OFF`, `BOOKS_NOT_LIVE`, null), 409
`IMPORT_STATE {runId}`, 409 `APPROVAL_RUN_ACTIVE {runId, batchInProgress, stillRunning, retryAfterSeconds}`;
`ACCOUNTS.PROJECTS.MANAGE`; chart preview `journals`.

**Strings** (en/nb/sv/da): finish line (plural n), five role nouns + banner frame, adjustment-period word, "Credited",
four paused reasons + paused title, "Delete or post the {n} journals first" (plural), "Projects" permission word:
**~30 keys × 4 ≈ 120 entries**. Paused text as AF-8 gives it.

**Tests** (one per view-model or rules change; mapper tests read `App fx/` byte-for-byte):
`finish` null/possible/not possible → line and count (n = `openSteps − fillableAtOnce`, never below 1); line id round
trip (saved draft → edit → PUT carries the same ids, new line none; reordering keeps ids); duplicate-id 400 shown as a
save failure, not a crash; period words in four locales from `startDate` (Jan year and July year), adjustment period;
period notice uses the worded period; banner role list for each single role and a three-role set; list "Credited" shown
only when > 0 and absent field = 0; J2: start sends `background: true`, polling stops on `DONE`, `PAUSED_NO_RIGHT` each
reason worded, Continue only for the starter, `stillRunning` 409 keeps polling with no error, leaving the page stops
polling; projects actions with `PROJECTS.MANAGE` only (add/edit/deactivate/reactivate yes, delete no); chart preview
`journals > 0` text; a 5 000-line allocation journal detail composes (lazy). All `*SizeTest` + a11y baselines once
(L43); new controls announce their name and state.

**Simulator** (local demo stack, iPhone + desktop):
1. Finance Manager → a journal needing two steps where only one free approver exists → expected "Nobody can finish this
   approval: add 1 more people who may approve" (en) and the same in nb.
2. Accountant creates and submits a journal, opens it → expected banner "Someone else must post it: you are its creator
   and submitter"; no Post button.
3. Journals list in nb → period column "september 2026"; a period-13 journal shows the adjustment period of its year.
4. Edit a draft journal: change line 2, delete line 1, save, reopen → expected the edited line kept (same line), no
   duplicate lines.
5. Sales invoices list, an invoice credited in part → "Credited" amount on the row.
6. Opening items import, Approve all (≥ 450 items) → progress grows without the page looping; remove the starter's right
   in another session → "Paused: you no longer may approve these items…"; another person sees no Continue.
7. Accountant with Projects · Manage only → can add and deactivate a project, no Delete.
8. Use a different chart with journals in the books → "Delete or post the {n} journals first" before Replace.
9. Reader → "waiting for you" badges show 0. New supplier bill → tax code prefilled with the company default (B13).

## 5. BP1: budgets core (size XL, two passes)

**Pass BP1a: data, list, detail, life cycle, settings.**
Files (new, `acc/budgets/`): `data/BudgetsApi.kt` (E1-E26), `BudgetsDtos.kt`, `BudgetsMapper.kt`,
`BudgetsRepositoryImpl.kt`; `domain/BudgetModels.kt`, `BudgetsRepository.kt`; `presentation/BudgetsAccess.kt`,
`BudgetsWording.kt`, `BudgetVersionsState/ViewModel.kt`, `BudgetVersionState/ViewModel.kt` (detail + life cycle),
`BudgetSettingsState/ViewModel.kt` (settings + spread profiles); `ui/BudgetVersionsScreen.kt`, `BudgetVersionHeader.kt`,
`BudgetLifeCycleDialogs.kt` (Ask, Withdraw, Send back with reason, Approve with Make official / Make current forecast
ticks, Make official, Lock, Reopen with reason, Delete with Undo/Restore), `BudgetSettingsScreen.kt`; mock
`data/mock/MockBudgetsRepository.kt` (story of contract §0: FY2027 Original v1, Revised v2, the self-approval refusal);
menu entry and routes in `AccountsRoute.kt` (`budgets`, `budgets|versions`, `budgets|v|<id>`, `budgets|settings`);
Settings → Budgets row; `App fx/budgets/` (the 63 BE fixtures byte-for-byte); spec and rig edits (BD-37);
`docs/user-guide/accounts/budgets.md`.

Contract fields: list E7 (`fiscalYearStart`, `officialBudget`, `currentForecast`, `waitingForYou`, `rows[]` as §4.2 incl.
`yearCode`, `needsYou`, `editedByName/At` = last content change, `approvedByName/At`, `ownerSelfApproval`,
`actions {makeOfficial, delete}`, `page.nextCursor`), filters `kind`, `status`, `needsYou`, `includeDeleted`; detail E9
(all §4.1 fields; `ETag` kept as `contentVersion`; `fiscalYear.exists` false → "Projected"; `contributors[].reasons`,
`asked`, `approval.ownerSelfApproval` → "Approved by its editor", `sentBack`, `reopened`, `deleted`, `warnings[]
ACCOUNT_LINES_INACTIVE`, `actions` 14 keys); create E8 (`kind`, `fiscalYearStart` or `horizonFrom/To`, `splitDimensions`,
`cycleCode`, `note`, `Idempotency-Key`); PATCH E10 (add/remove split dimensions); E11/E12 delete/restore; E18-E25 with
`version` / `contentVersion` and **E21 `If-Match: "<contentVersion>"`**; E26 roles; E2-E6 settings
(`forecastActualsThrough`, `varianceFlagPercent` one decimal, `balanceSheetRanges[]` replaced whole) and profiles (12
weights, 4 decimals, preview as %).

**Pass BP1b: the grid.**
Files: `presentation/BudgetGridState.kt`, `BudgetGridViewModel.kt`, `BudgetGridRules.kt` (sign flip, parse in company
format, paste parsing, cell → request), `BudgetChangeLogState/ViewModel.kt`; `ui/BudgetGridScreen.kt` (on `NeoEntryGrid`
from 760 dp), `BudgetLineCards.kt` + `BudgetLineSheet.kt` (below 760 dp), `BudgetGridFooter.kt` (totals scope/whole
version; Ask or Approve as the only primary), `BudgetChangeLog.kt`, `BudgetAddLine.kt` (A1 account picker limited to
budgetable accounts; dimension pickers for the version's split only).

Contract fields: E13 page (`contentVersion`, `periodStarts`, `lines[] {id, version, clientRowId, account {id, number,
name, type, normalBalance}, dimensions{10}, dimensionValues, kind, unit, source, sourceRef, blockId, note, cells[]
{periodStart, amount, quantity, unitPrice}, yearTotal, quantityTotal, updatedByName, updatedAt}`, `totals {scope,
version, filtered, linesNotShown}`, `page`); filters `accountFrom/To`, `accountGroup`, the dimension ids; E14 `{version,
cells?, kind?, unitCode?, note?}` → `{line, versionHead}`, `DRIVER_AMOUNT_MISMATCH {periodStart, expected, given}`; E15
`{contentVersion, items[ADD|UPDATE|REMOVE]}` ≤ 2 000 → `{batchId, undoable, lines, removed, versionHead}`, refusal
`details.lines[] {index, clientRowId, lineId}` (refused cells listed under the grid), `LINE_DUPLICATE_KEY {accountNumber,
dimensions, lineId, source, items}`; E16 change log (`tool`, `change`); E17 Undo `{contentVersion}`.

**Strings:** BUD-1 table (~58 codes + labels: kinds 3, statuses 5, roles 2, actions 11, "Waiting for you", "Approved by
its editor", "Not split by {dimension}") ≈ 85 keys; 30 unit names; screen labels (list columns, header, footer, grid
menus, change-log tools and changes 17, settings, profiles, dialogs, empty states, "Projected", "Saved {time}", "Totals
include lines not shown", "A job is running on this version") ≈ 115 keys. **~230 keys × 4 ≈ 920 entries.**

**Tests:** mapper per fixture (detail, list, grid page, line patch, line batch, changes, settings, profiles, units,
each BUD-1 refusal file); `BudgetsAccess` (menu on/off, READ only, platform read-only, feature off read-only); actions →
buttons (each `blockedBy` worded or hidden, `SELF_APPROVAL` shows the sentence, not a disabled Approve); Approve sends
`If-Match` (fake transport asserts the header), 409 reload, 428 logged; Idempotency-Key reused on retry after no answer;
sign flip both ways incl. driver (`333 × 0,125` → `-41.63` on 3000); empty vs `0` vs clear; NO and PK number formats in
typing and paste; paste of a block with one bad cell → listed refusal, nothing written; Undo own batch and `UNDO_STALE`
kept grid; stale line → "Load their version"; `waitingForYou` badge and `needsYou` filter; unknown enum → Unknown; list
"Edited by" vs "Approved by" apart; phone card + sheet edit; all `*SizeTest` + a11y (grid and list at 200 %, nothing cut;
every grid cell and control announces name, value and state).

**Simulator** (demo company with `FINANCE.BUDGETS` on; Accountant and Finance Manager personas):
1. Accountant → Accounts → Budgets → New version → Original FY2027, split by Cost centre → expected Draft "Original v1".
2. Grid (desktop): add 3000 on SAL as Quantity × price 2 600 × 250 for Jan-Dec → Amount 650 000,00 a month, natural sign;
   add 6300 HQ, type 185 000 in January, paste a row of 11 values → "Saved" line updates; Ctrl/⌘ Z removes the paste.
3. Clear a cell → empty; type 0 → `0`.
4. Ask for approval → Waiting for approval; as Accountant no Approve, the sentence instead.
5. Finance Manager → "Waiting for you 1" → Approve with Make official → Official tag; list shows editor and approver apart.
6. Second Finance Manager edits a line of a Revised Draft, then tries Approve → "You edited this version, so someone else
   approves it."
7. Two sessions edit one line → second sees "{name} changed this version at {time}" · Load their version.
8. iPhone: the grid is line cards; edit March of a line in the sheet; nothing cut at the largest text size.
9. Feature off company → no Budgets menu; a version link opens read-only with the feature-off notice.

## 6. BP2: entry tools (size L)

**Files** (`acc/budgets/`): `BudgetsApi.kt` + DTOs/mapper for E27-E41; `presentation/BudgetSpreadState/ViewModel.kt`,
`BudgetCopyState/ViewModel.kt` (copy ± % and revise), `BudgetGenerateState/ViewModel.kt`, `BudgetImportState/ViewModel.kt`,
`BudgetJobs.kt` (202 polling, Q11); `ui/BudgetSpreadDialog.kt`, `BudgetCopyDialog.kt`, `BudgetGenerateDialog.kt`,
`BudgetImportScreen.kt` (choose file via `NeoFileDrop` / `NeoFilePickerField`, target, check → row report → confirm, with
warnings to acknowledge), `BudgetExport.kt`; the New version split button (Blank · Copy a version · From last year's
actuals · Generate from actuals · Import a file); spec §4.4, §4.6 text; user-guide sections.

**Contract fields:** E27/E28 `{lineIds[] ≤ 50 000, yearTotal? (one line only; driver = quantity), profile {type, profileId?},
unitPrice?, actuals?, contentVersion}` → preview (per line months, the cent note "goes to the month with the largest
weight") / batch / 202; E29/E30 `{source {type VERSION|ACTUALS, versionId?, fiscalYearStart?, actuals?}, target {mode
NEW_DRAFT|REPLACE|ADD, …, contentVersion?}, accountFrom?, accountTo?, adjustments[{accountFrom, accountTo, percent}]}`
→ `{linesAdded, linesReplaced, …}`; E31 revise; E32/E33 generate (`sourceFrom/To`, `actuals`, `splitDimensions`,
`growth[]`, `priceChangePercent`, `quantityChangePercent`, `target`) → `{linesAdded, periodsDropped,
periodsWithoutActuals[], …}`; E34 multipart (`file`, `target`, `options {accountTotalsOnly, sieYear}`, `format`) → import
`CHECKED` / 422 `IMPORT_ROWS_INVALID`; E35 import; E36 `report.csv`; E37 file; E38 confirm `{acknowledgedWarnings[]}`;
E39 discard; E40 template; E41 export `{format CSV|XLSX}` → export job; percents −100.0…999.9 one decimal; 202 `{actionId,
status, statusUrl, versionId}`; `BUDGET_JOB_RUNNING {actionId, kind}`; `ACTUALS_NOT_ALLOWED {needs}`.

**Strings:** BUD-2 table (~37 rows) + template text (translated by the App) + dialog labels (profiles Even / Working
days / Last year / saved, targets 3, "What will change", periods without actuals, SIE tick and year picker, job states)
≈ **140 keys × 4 ≈ 560 entries.**

**Tests:** mapper per BUD-2 fixture (spread even, copy preview, generate preview, import checked CSV / sign warning / SIE
totals-only, confirm, 202 job, each refusal); spread preview names the cent month; driver spread total = quantity;
percent field refuses below −100 locally with the server's text and sends one decimal; copy three targets send the right
`mode`; `target.contentVersion` sent and stale 409 → Load their version; import row report download; warnings must be
ticked before Confirm (`IMPORT_WARNINGS_NOT_ACKNOWLEDGED` words the codes); job polling: SUCCEEDED opens the version,
FAILED words the code, page leave stops polling; `ACTUALS_NOT_ALLOWED` hides the actuals options; size + a11y as BP1.

**Simulator:** 1. Draft → select 6800 → Spread → Even, 100 000 → preview "8 333,37 in January…" → Apply → Undo restores.
2. Copy ± %: Original v1 → new Draft, +3 % on 6xxx → "What will change" totals → open the new Draft. 3. Generate from
actuals (last 12 months) as a person without P&L report right → the option is not offered / refusal worded.
4. Import the template CSV with one bad account → row report names the row; fix → Import → Draft opens. 5. SIE with
objects → refusal; tick "Account totals only" → checked. 6. A copy over 2 000 lines → progress, then the version opens.
7. Export the version as XLSX → the file appears in the exports list.

## 7. BP3: report, forecast, views (size L/XL)

**Files** (`acc/budgets/`): DTOs/mapper/API for E42-E48; `presentation/BudgetReportState/ViewModel.kt`,
`BudgetReportRules.kt` (parameters ↔ query, view merge, natural sign, flag colour by `good`, "—" for null %),
`BudgetViewsState/ViewModel.kt`, `BudgetForecastState/ViewModel.kt`; `ui/BudgetReportScreen.kt` (toolbar wraps on narrow;
first column sticky; `NeoDataTable` from 760 dp, cards per row below), `BudgetReportFilters.kt`, `BudgetDrill.kt`
(Q13), `BudgetSaveViewDialog.kt`, `BudgetForecastDialog.kt`, report export through the exports list; home route switch
(Q3); overview card (see §9 point 1); spec §4.1 / §4.6 text; user-guide report sections.

**Contract fields:** E42 parameters (§11.2: `fiscalYearStart`, `basis`, `versionId`, `compare` + `compareVersionId`,
`time` + `from/to`, `anchor`, `columns`, `actuals`, `actualsThrough`, account range and group, dimension filters with
`untagged`, `groupBy` 1-2, `flagPercent`, `viewId`, blank key clears a view value, `cursor`, `limit`); answer cells
`budget`, `actual`, `forecast`, `variance`, `variancePercent`, `flag` + `good`, `flagged`, `compareBudget`,
`compareActual`, `quantity` + `unitCode`, columns `forecastSource(s)`, `mayChange`, `actualsThrough {periodStart, rule,
companyToday}`, `actualsHidden` / `actualsHiddenFor`, `committedAvailable`, `budgetNotSplitBy`, `drill {ledgers[],
ledger, lineIds}`, `canDrill`, `drillUnavailable` (`BEFORE_ALLOCATIONS`, `FILTER_NOT_IN_LEDGER`, `SPANS_YEARS`),
`includesAdjustmentPeriod`, `page.rowCount`; E43 `{format PDF|XLSX|CSV, …params}` → 202, `EXPORT_TOO_LARGE`; E44
`{horizonFrom, horizonTo, actualsThrough?, actuals?, splitDimensions?, accountFrom?, accountTo?, cycleCode?, note?}` →
FORECAST Draft / 202, `ACCOUNT_NOT_BUDGETABLE {lines[{accountNumber, reason: INACTIVE, amount}]}`; E45-E48 views `{id,
name, shared, mine, ownerName, filters, version}`.

**Strings:** BUD-3 codes (5) + the notes' texts given in four languages (~14) + toolbar, compares 5, time modes 8,
columns, group-by, forecast source words 3, "open period", flags 4, view picker ("Mine", "Shared", Save view, Save as
new, Share with the company), Save as forecast dialog, empty states 2, filters-in-force line ≈ **120 keys × 4 ≈ 480
entries.**

**Tests:** mapper per BUD-3 fixture (report by cost centre, forecast saved, export 202, views, each refusal);
parameters round trip incl. view + own changes and blank-key clear; variance colour and sign for a revenue and a cost
account, colour never alone; zero budget with spending "—"; `actualsHidden` hides actual, variance, drill and flags;
committed hidden; "Not split by" row last; forecast marker and source words; drill: one account opens GL with the
query's filters, several → account pick; budget figure → grid filtered by `lineIds`; `canDrill` false words the reason;
Save as forecast opens the Draft or follows 202, `ACCOUNT_NOT_BUDGETABLE INACTIVE` words account and amount; views:
only the owner renames/deletes, `VIEW_NAME_TAKEN`; export `EXPORT_TOO_LARGE`; phone layout and 200 % (nothing cut).

**Simulator:** 1. Finance Manager → Budgets → report FY2026 official version, Month, by cost centre → 6300 HQ August
budget vs actual, variance sign/colour right for cost; revenue row the other way. 2. Tap an actual → the general ledger
of that account and month; tap a budget → the grid on that line. 3. Basis Forecast → "Actuals to Sep · budget from Oct".
4. Save as forecast (Oct 2026 - Sep 2027) → the FORECAST Draft opens. 5. Filter cost centre = HQ, Save view, Share; a
second person sees it under Shared and cannot rename it. 6. Controller without P&L report right → budget columns only and
the sentence above the report. 7. Export PDF → exports list; iPhone: rows as cards, toolbar wraps.

## 8. Builder rules for every batch (lessons from AP1-AP4)

- **Announce on controls:** every new control and grid cell announces its name, value and state; a required picker says
  "required" in its own description (AP1 F1); repeated row buttons carry the row's name ("Remove 6300 HQ", AP4 F4).
- **Word only what the server says** (AP1 F2): texts from the follow-ups tables; no added next step the server's text
  does not hold; every refusal reached on every path that can meet it (AP2 F1: check all post/approve paths).
- **Never commit PNGs:** size-test shots stay out of the commit (AP1 F3).
- **A test per view-model change**, and run all `*SizeTest` + a11y baselines once per batch (AP1 F4, L43).
- **Nothing cut at 200 %** is tested, not claimed (AP3 F2): large-text tests include the a11y lines.
- **Entry tables from 760 dp** (AP3 F1, `building-blocks.md` 3c), cards below.
- **Stale version = "Load their version"** (AP4 F1); money fields take the company format and word scale refusals with
  the server's details (AP4 F2).
- A spec marked Built describes only what was built (AP4 F5): BP1-BP3 each update `accounts-budgets.md` status per
  section.
- Part 1 §7 notes apply: brief folder `NeoERP-App/docs/agents/accounts-app/<batch>/` holds the copied contract sections
  and examples; secret-file rule and no AI attribution in every brief; one App Gradle job at a time; hand-back ends with
  "Brief: unclear or missing — …"; lane-ready lists user-guide and developer pages changed.

## 9. For Jabran (critical only)

1. **Accounts overview "Budget" card without "58 % of cost used" in this flow.** The spec (§3) wants the card with that
   figure; the BackEnd has no summary for it, and computing it would mean a full report call on every overview open.
   Recommendation: BP3 ships the card with fiscal year, official version and **Open report**; the "% used" figure becomes
   a BackEnd row (a small summary on E26 or E7) and comes later. Say if you want the figure now (then BP3 reads E42
   year-to-date totals and the overview gets slower).

Everything else is decided above from the spec, the contract and the reviews; the lead's part-1 decisions (no M6, texts
as the BackEnd wrote them, native check at go-live) carry over.

## Lead decision (2026-11-30)
- Overview Budget card ships without the "% of cost used" figure; a BackEnd budget summary endpoint is a backlog row (no full report call on every overview open).
