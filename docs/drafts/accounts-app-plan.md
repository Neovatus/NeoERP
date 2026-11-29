# Accounts App flow, part 1: plan (draft, old-Mac lead, 2026-11-29)

Paper plan (L40 check) for the App sides of everything whose BackEnd is already on `main`. Part 2 (later) holds budgets
screens and the items that wait for the hardening fields (B10 list `creditedTotal`, B11 ISO periods, B12 caller's roles on
`actions.post`; also B13 default tax codes and B14 `periodNotice`).

**Evidence base.** App `main` `32731f8bd` (M2 merged: `:core:resources`, `:core:common`, `:core:network`, `:core:testing`,
`:designsystem`, `:build-rules`; registry contract `core/common/.../core/feature/NeoFeature.kt`). BackEnd `origin/main`
`e4d60d7f`. Every claim below was checked with `git grep`/`git show` on those commits. Paths: `acc/` =
`NeoERP-App/composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`; `res/` =
`NeoERP-App/core/resources/src/commonMain/composeResources/values*/`; `BE fx/` = BackEnd `docs/api/fixtures/app/accounts/`;
`App fx/` = `NeoERP-App/composeApp/src/jvmTest/resources/fixtures/app/accounts/`.

Sources read: `docs/PRINCIPLES.md`; `.review-channel/lead-decisions.md` D-99, D-107, D-111, D-112; `docs/accounts-close-list.md`
(App flow A1-A9); `docs/drafts/ADR-028-app-modules.md`; `docs/lessons.md` L40-L44; `docs/backlog.md` rows named below;
`docs/drafts/brief-accounts-hardening.md` (no `hardening-rules-check.md` exists yet); BackEnd
`docs/agents/{be-fixes,own-journal-switch,approval-limits-s5,allocations}/app-followups.md`, `docs/api/accounts-approval-limits.md`
§7.2, §10.5, §10.6, §11, `accounts-a1.md` §10/§10.1, `accounts-b.md` C-8a and credit-note lines, `accounts-allocations.md`,
`app-flows/accounts-allocations.md`; App spec `docs/design/specs/accounts-allocations.md` and rig `accounts-alloc.jsx`.

## 1. Decisions taken in this plan

| # | Decision | Why (sources) |
|---|---|---|
| P1 | **No M6 in this flow.** Accounts stays in `features.accounts` inside `:composeApp`. New code goes in self-contained packages (`acc/presentation/allocations/`, `acc/data/remote/Allocations*`, `acc/domain/model/Allocation*`) that import only `:core:*`, `:designsystem` and Accounts' own shared types, add no Koin call (koin baseline) and no new feature→feature import, so M6 stays a plain `git mv`. | ADR-028 puts M6 after M3, M4, A5-A7 and A11, none of which has started; a `:feature:accounts` module now would need `:shell`, the typed slots and the Accounts wiring moved out of `NeoAppDi.kt` first (A11). Q4 (sub-modules) also unanswered. Allocations can't be born as its own module: it needs `AccountsResult`, `AccountsError`, `JournalFormats`, the journal detail and the period-close page, all in `:composeApp`. |
| P2 | **Four branches, one App builder at a time**, each cut from `main` with a draft PR into `main` (D-93/D-95), merged by the lead under D-112: AP1 approvals, AP2 be-fixes and tails, AP3 layout and reports, AP4 allocations (two passes on one branch). Order AP1 → AP2 → AP3 → AP4. | PRINCIPLES 5 (small, by feature); AP1/AP2 are the D-107 items 1-3 Jabran named first; AP4 is new screens and the largest; AP3 runs all size tests anyway, so it goes before AP4 adds a menu destination. |
| P3 | **One refusal sheet for `OWNER_OWN_NOT_ALLOWED`** (a shared composable + `OwnerOwnRefusal` rules object in `acc/presentation/approvalsteps/`), used by every path in own-journal-switch A1, replacing the per-kind one-liners in `ApprovalStepsRules.ownerOwnNotAllowed` (`ApprovalStepsRules.kt:211-216`). | Contract §7.2: one code, one `details` shape on every path; the App words it from `code` + `details`, never `message`. |
| P4 | **Dates default to the company's date everywhere** (receivables and payables editors too), read from the scope's `timeZoneId` (`JournalFormats.kt:69`), no client-side "after today" block. | be-fixes A3; BE C-24 "today = company's local date". Today `ReceivablesSupport.kt:354` and `BillEditorScreen.kt:292` use `NeoIsoDate.todayUtc()`. |
| P5 | **"Date after today" on manual journal lines is a warning, never a block** (yellow line under the date, text names the date and the company's today). | backlog:654; BE refuses only cash/bank lines (C-24). Warning = typo guard, the way BC/D365 warn on posting dates outside the user's range. |
| P6 | **FE-T7: a person without `SPREADING.READ` sees no schedule tag on a bill/invoice line** (no number, no summary). The line itself is unchanged. | Least privilege: a reference to a record the person can't open tells them nothing actionable; the tag is navigation. `BillDetailScreen.kt:227` passes `l.spreading` to `SpreadingLineSchedules` regardless of READ. |
| P7 | **FE-T9: module document types get words**, not `raw(code.lowercase())`. `JournalWording.documentTypeName` (`JournalWording.kt:762-764`) maps the known codes (AR_INVOICE, AR_CREDIT_NOTE, AR_WRITE_OFF, AR_RECEIPT, AR_REFUND, AP_BILL, AP_DEBIT_NOTE, AP_PAYMENT, AP_REFUND, PAYROLL_RUN, ALLOCATION, SPREADING); unknown stays plain. A test fails on any code in the BE journal source register without words. | Same rule as `journalSourceName`. |
| P8 | **Allocations show months from `month` (`yyyy-MM`) formatted by the App**, not the server's `periodName`, wherever the answer carries `month` (list, bulk button, run rows). `periodName` is used only where no `month` exists (`reversal.periodName`), until B11. | backlog:634 (English period names in nb/sv/da); keeps AP4 out of part 2. |
| P9 | **Allocations menu entry follows the spreading pattern** (`acc/presentation/SpreadingAccess.kt`): shown when `FINANCE.ALLOCATIONS` is on and the person has `ALLOCATION.READ`; with the feature off the list/detail/keys still open from journal source links, read-only with the `featureOff` notice; the editor is not offered. | Flow contract: reads stay open while off (P-20), editor 403. D-110: add-on off by default. Go-live G4 owns the general "feature off, records exist" rule. |
| P10 | **The App words every allocation code from `details`; texts are the BE table's** (`allocations/app-followups.md` §1-§2b) unless a reviewer finds a wording rule broken (ux §21-22). Danish/Swedish/Norwegian go in as given. | AD-22/AD-23; one source for the words. |

## 2. Follow-up check (L40): today's App code vs every claim

Status: **done** (proof given, no work), **partly**, **not**. "Batch" = where the work lands; "P2" = part 2.

### 2.1 Own-journal switch (`own-journal-switch/app-followups.md`)

| # | Status today (file:line) | Batch |
|---|---|---|
| A1 | **Partly.** Journal post, journal steps, payment and refund approve and spreading word the code by kind only (`ApprovalStepsRules.kt:172,211-216,246`; `JournalEditorViewModel.kt:717`; `JournalDetailState.kt:351`; `PaymentDetailState.kt:149`; `RefundDetail.kt:123`; `SpreadingDetailViewModel.kt:501`). `ApprovalStepErrorDetails` (`ItemApprovalModels.kt:150-177`) has only `kind`: no `approvers`, `count`, `switchOnAlone`. Not mapped at all on AR invoice, credit note, write-off and its undo, AR/AP opening items, bill, debit note, receipt post, opening import "Approve all", SIE history approve, supplier and customer bank change. | AP1 |
| A2 | **Not.** No way-out link to Approval limits on the kind; the journals-covers-subledger sentence doesn't exist. | AP1 |
| A3 | **Partly.** Spreading maps the code (`SpreadingDetailState.kt:264-272`, `SpreadingChangeWording.kt:226`), fixture `App fx/spreading/schedule/refused-owner-own.json` is the old `{}` shape; needs the sheet and the new fixture. | AP1 |
| A4 | **Partly.** Bank change screens word `OTHER_APPROVER_EXISTS` (`SuppliersScreen.kt:608`, `CustomerBank.kt:247`) but not `OWNER_OWN_NOT_ALLOWED` from the write or from `actions.approve.blockedBy`. | AP1 |
| A5 | **Partly.** `blockedBy OWNER_OWN_NOT_ALLOWED` is read on journal, payment, refund, spreading; not on AR `approve`, write-off `reverse`, AP `approve`, receipt `post`, opening import `approve`, bank-change `approve`. | AP1 |
| A6 | **Not.** `canConfirmReason` values in `ApprovalLimitsDtos.kt:172` lack `OTHER_APPROVER_EXISTS`; the confirm 422 `{kind, count, companyLevel, approvers}` is not worded. | AP1 |
| A7 | **Not.** `LIMITS_OWNER_NAMED`: 0 hits. | AP1 |
| A8 | **Done by design.** No run-screen change; the start refusal uses the A1 sheet (comes with A1). | AP1 (A1) |
| A9 | **Partly.** `DECIDERS_UNKNOWN` read from `canConfirmReason` (`LimitsScreen.kt:224`, `ApprovalLimitsWording.kt:117`); `actions.confirm.blockedBy DECIDERS_UNKNOWN` with `alone: false` must disable Confirm and never show the alone tick. | AP1 |
| A10 | **Not.** `submittedUnderOff`: 0 hits. | AP1 |
| A11 | **Done** for the hint: `RefundDetail.kt:123` reads `OWNER_OWN_NOT_ALLOWED` on refund approve; words change with A1. | AP1 (words) |
| A12 | **Not checked in code**: the Owner's decisions report must treat 404 as "no such report". | AP1 |

### 2.2 Approval limits S5-S6 (`approval-limits-s5/app-followups.md`)

| # | Status today | Batch |
|---|---|---|
| A1 | **Not.** Payments have no withdraw: `PaymentDetailState`/`PayablesApi.kt` have withdraw only for bills (`PayablesApi.kt:162`). | AP1 |
| A2 | **Not.** Refund detail has no withdraw call. | AP1 |
| A3 | **Not.** `RefundWording.timeline` (`RefundWording.kt:110-118`) has no `WITHDRAWN`; payments' `PaymentWording.timeline` (`PaymentWording.kt:287-298`) has none either (falls to raw "Withdrawn" in English). Both get it. | AP1 |
| A4 | **Not.** `ItemApprovalStep` (`ItemApprovalModels.kt:40-50`) has no `needs`; NOBODY_CAN line is only "Nobody can approve step n" (`ApprovalStepsRules.kt:171`). | AP1 |
| A5 | **Done** (server-side): the App already renders `unfillable` and `next`; covered by A4's test with the Owner-only example. | AP1 (test) |
| A6 | **Done.** No App string says "above every band → refused" (grep `strings_accounts_approval_limits.xml`). | - |
| A7 | **Partly.** `APPROVAL_ALREADY_GIVEN`/`KEEP_LATER_STEP` worded (`ApprovalStepsRules.kt:244-256`); `plannedStandIn` 0 hits; `OTHER_APPROVER_EXISTS details.approvers` not read on refunds (`RefundWording.kt:84`) or bank changes. | AP1 |
| A8 | **Done** (read-driven: `KEEP_LATER_STEP` in `blockedLine`, `ApprovalStepsRules.kt:170`); one test with the stuck-step example. | AP1 (test) |

### 2.3 be-fixes (`be-fixes/app-followups.md`)

| # | Status today | Batch |
|---|---|---|
| A1 | **Not.** `DOCUMENT_DATE_AHEAD`: 0 hits. | AP2 |
| A2 | **Not.** No post-dated guidance on receipts/payments. | AP2 |
| A3 | **Partly.** Journals, reports, approval limits, dimensions use the company zone (`JournalContexts.kt:143` with `formats.timeZone`, `JournalFormats.kt:69`); receivables and payables editors use UTC (`ReceivablesSupport.kt:354`, `BillEditorScreen.kt:292`, `PaymentEditor.kt:190`, `ReceiptEditor.kt:224`, `RefundEditor.kt:258`, `SupplierRefunds.kt:516`, statements). | AP2 |
| A4 | **Not.** `sharedWith`: 0 hits (`Ageing.kt`, `ApAgeing.kt`). | AP2 |
| A5 | **Not.** `SalesDocumentMapper.kt:126-127` turns null `quantity`/`unitPrice` into "0"; `creditedBy` 0 hits. | AP2 |
| A6 | **Partly.** `authorisedByName` decoded (`AccountsA1Dtos.kt:275`); `postedBySource` 0 hits, so "Spreading job (SP-0007)" shows in English. | AP2 |
| A7 | **Not.** `INTEGRITY_GUARD` 0 hits; DB guard codes fall to generic text. | AP2 |
| A8 | **Partly.** `ORG_UNAVAILABLE` is worded on journals as "We couldn't check branches just now…" (`AccountsWording.kt:788`, `strings_accounts_journal.xml:179`), wrong for the company-date case; receipts/payments/refunds/bills use generic text. | AP2 |
| Guide | **Not.** 6 pages to update (all exist in `docs/user-guide/accounts/`). | AP2 |

### 2.4 D-107 list and close-list A6/A8 tails

| Item | Status today | Batch |
|---|---|---|
| FE-T6 read-only sees "1 waiting for you to approve" | **Not**, cause unknown: badges come from the summaries (`AppShellState.kt:64-90`); first step is to read Maria's `/journals/summary`, `/receivables/summary`, spreading summary on the stack. If a summary counts her, it is a BE bug (row to the hardening flow, not fixed in the App); if the App adds a count without a decide right, fix in App. | AP2 |
| FE-T7 spread tag without READ | **Not** (`BillDetailScreen.kt:227`; same for invoice lines). P6. | AP2 |
| FE-T9 "Ar write off" | **Not** (`JournalWording.kt:762-764`). P7. | AP2 |
| F-R4 credit note Qty/Price | = be-fixes A5. | AP2 |
| "Posted by" spreading job | = be-fixes A6. | AP2 |
| 467 danger border on refused pickers | **Mostly done**: invoice, bill, receipt, payment editors (`RequiredRefusalMarks` at `InvoiceEditor.kt:803`, `BillEditor.kt:1020`, `ReceiptEditor.kt:665`, `PaymentEditor.kt:646`; commit `3ad16e50b`). Left: customer refund and supplier refund adjustment lines. | AP2 |
| 643 spreading cost-centre prefill from branch default | **Not** (no `BranchDefaultFill` use in `acc/presentation/spreading/`). | AP2 |
| 516 F6 spread intent on the draft bill detail; F9 source picker shows account + text | **Not.** | AP2 |
| 616 journal breadcrumb from recurring source | **Not** (`JournalsHost.kt:558`). Decide: crumb follows where the person came from; the recurring link stays inside the page. | AP2 |
| 654 "Date after today" warning | **Not.** P5. | AP2 |
| 469 "Default income account" squeezed at 874×402 | **Open** (label is the column's empty text, `InvoiceEditorScreen.kt:249`); prove with a size scene first. | AP3 |
| Large-text (200 %) journal tables clip dates/numbers | **Open** (backlog:413). Cards earlier at large text. | AP3 |
| 406 older layout faults (ledger/journal listing cards, statement tables) | **Open**; list in App `docs/agents/c2/review.md`. | AP3 |
| C2 403 phone period block → one summary line | **Open.** | AP3 |
| C2 404 GL "from the trial balance" after a TB drill | **Done** (`ReportsWording.kt:338` `fromTrialBalanceChip`, `strings_accounts_report.xml:414`). | - |
| C2 405 P12/P13 note in the filter help | **Open.** | AP3 |
| G25 company switch on a report → "We couldn't find this" | **Needs a reproduction**; one simulator step; if not reproduced in 2 tries → closed with the step (L42). | AP3 |
| 474 required markers (accrual dialog, stand-in "Covers", journal editor, recurring editor, approval-limits "Over") | **Open**; ratchet "fix when touched": AP1 fixes approval-limits "Over" and stand-in "Covers", AP2 fixes the journal editor, AP3 the accrual dialog and recurring editor. | AP1-AP3 |
| 294 OB import: SIE format uses the older wizard | **Open**, design call; **left out of part 1** (needs a design pass; record stays in backlog). | later |
| 295 OB error details | **Done** (`ObImportWords.kt:106,113`, `ObImportController.kt:133,177`). | - |
| A7 reports leftovers: exact dates in the Reports journal listing | **Partly**: the toggle exists in report filters (`ReportRangeFilter.kt:123`); the journal listing's exact dates need BE support → **P2**. | P2 |
| G15/G19/G30/G44 (QA1) | G44 = B12 → **P2**; G15/G19/G30 not in D-107's list → backlog. | P2 / later |
| 640 group repeated warnings | Cross-cutting design-system sweep; not Accounts part 1. | later |
| D-99 spreading `actorId` | **Done** (`SpreadingDetailViewModel.kt:286`, `SpreadingChangeRules.kt:150-169`). | - |
| P2 steps card | **Done** (`ApprovalStepsCardView.kt` on journal, payment, refund, spreading detail); S5 additions = AP1 A4. | - |

### 2.5 Allocations (`allocations/app-followups.md` §1-§4)

**Not built.** No App code reads `/allocations` (`git grep "FINANCE.ALLOCATIONS\|\"ALLOCATION\"\|ALLOCATIONS_NOT_RUN"` → 0 hits; the `allocate` files are payment allocation). No destination, no user-guide page, spec `accounts-allocations.md` still Draft and missing the AD-23 text fixes. → AP4.

## 3. Batches

Sizes: S < half a day, M about a day, L two days or more (one builder, Opus). Every batch: own branch from `main`, draft PR,
one Opus review (high effort for AP1: approvals are money paths), fixes with a test that fails first, targeted tests +
`compileKotlinJvm` + `compileKotlinIosSimulatorArm64`, a simulator pass on the local stack (BackEnd `main` pulled, DB from
seed, L41 spirit), `main` taken in before merge (D-112). **L43:** every batch adds or changes shared text, so each runs all
`*SizeTest` classes, the a11y baselines and `HardcodedUiTextTest` + `MissingTranslationTest` (`:build-rules`) before merge.
Fixture copies: each BE example a batch reads is copied byte-for-byte into `App fx/` (D-85) and a contract test decodes it.

### AP1 · Approval refusals and take back (M-L) · branch `accounts/app-approvals`

| Item | Screen / file | Contract fields (exact) | Strings (en/nb/sv/da) | Tests |
|---|---|---|---|---|
| OJ A1/A3/A4/A10 refusal sheet | new `acc/presentation/approvalsteps/OwnerOwnRefusal.kt` + sheet composable; callers: journal editor/detail, payment, refund, spreading detail/change, invoice/credit note/write-off (`SalesDocumentDetail.kt`), bill/debit note (`BillDetail.kt`), receipt, AR/AP opening items, opening import "Approve all", SIE history approve, supplier/customer bank change | 403 `OWNER_OWN_NOT_ALLOWED` `details {kind, approvers[≤3]{userId,name}, count, switchOnAlone?, submittedUnderOff?}`; `count`/`approvers` may be null | ~10: why-line per kind (3), "Someone else approves this one: {names}", "… and {n} more", "Nobody else can approve this one", way out "give someone the approval right", way out "turn … back on in Approval limits", unknown "Someone else must approve this one", submitted-under-off sentence | `OwnerOwnRefusalTest` over the five BE examples (`journals/post/403-OWNER_OWN_NOT_ALLOWED{,-nobody,-nobody-switch-on-closed,-submitted-under-off,-unknown}.json`): names cap at 3, switch-on offered only on `true`, never a tick; one UI test per caller family that the sheet opens (journal, payment, invoice, bill, receipt, bank change) |
| OJ A2 way out | sheet link → `AccountsApprovalLimits` on `details.kind` | `kind` JOURNAL / SUPPLIER_PAYMENT / CUSTOMER_REFUND | 1: "The journals setting also covers invoices, bills, receipts, write-offs, opening items and SIE history." | link target test |
| OJ A5/A11 hints | the action rows of the callers above | `actions.{approve,reverse,post}.blockedBy = OWNER_OWN_NOT_ALLOWED` | reuse the why-line (no names) | hint test per family |
| OJ A6/A9 confirm | `acc/presentation/approvallimits/` proposal + confirm | 422 `OTHER_APPROVER_EXISTS` `details {kind, count, companyLevel, approvers}`; `actions.confirm {allowed, blockedBy: OTHER_APPROVER_EXISTS \| DECIDERS_UNKNOWN, alone, details}`; `canConfirmReason: OTHER_APPROVER_EXISTS` | 2: "Someone else can decide these items ({names}), so you can't turn this back on alone…", "We couldn't check who else can approve; try again" | decode `confirm/422-OTHER_APPROVER_EXISTS.json`, `proposal/200-owner-switch-on-blocked.json`; alone tick never on `DECIDERS_UNKNOWN` |
| OJ A7 warning | proposal step row | `warnings[] {code: LIMITS_OWNER_NAMED, band (0-based), step (1-based), details {userId, name}}` | 1: "{name} is the Company Owner: they can approve others' items here, never their own." | decode `propose/201-owner-named-warning.json`; Send stays enabled |
| OJ A12 | Owner's decisions report | 404 `NOT_FOUND` | reuse not-found | 404 test |
| S5 A1/A2 Take back | `PaymentDetailState.kt`/`PaymentDetailScreen.kt`, `RefundDetail.kt`/`RefundDetailScreen.kt`, `PayablesApi`/refunds API | `actions.withdraw {allowed, blockedBy: NOT_SUBMITTER\|PERMISSION\|DOCUMENT_STATE\|PLATFORM\|BOOKS_NOT_LIVE}`; `POST /payments/{id}/withdraw` and `/refunds/{id}/withdraw` `{version}`; 403 `NOT_SUBMITTER details.submittedByName`; 409 `DOCUMENT_STATE`, `VERSION_CONFLICT` | 4: button "Take back", done toast, NOT_SUBMITTER sentence, state refusal | decode `payments/withdraw/{request,200-success,403-NOT_SUBMITTER,409-DOCUMENT_STATE}.json`, `refunds/withdraw/{request,200-success}.json`; button follows `actions.withdraw` |
| S5 A3 | `RefundWording.timeline`, `PaymentWording.timeline` | timeline kind `WITHDRAWN` | 1 (shared "Taken back by {name}") | timeline test both |
| S5 A4/A5 NOBODY_CAN card | `ItemApprovalModels.kt` (`needs`), DTO + mapper, `ApprovalStepsCardView.kt` | step `needs {code, reason: NO_HOLDER\|ALL_EXCLUDED, right, holders, excluded, message}` | 6: reason × step type (DECIDE_CODE, ROLE, PERSON) per contract §10.6, `{noun}`/`{right}` per kind; `message` fallback | decode `journals/detail/200-nobody-can.json`; counts, never names |
| S5 A7 | `ApprovalStepsRules.refusal` | `APPROVAL_NOT_IN_STEP details.plannedStandIn {forUserId, forName, from, to}`; `OTHER_APPROVER_EXISTS details.approvers` (refund, bank change) | 2 | refusal tests |
| S5 A8 | read-driven | `actions.approveStep.blockedBy KEEP_LATER_STEP` beside a stuck step | - | one state test |
| 474 part | approval-limits editor "Over", stand-in "Covers" required markers | - | - | `RequiredFieldsCase` entries |

Simulator (iPhone 17 + iPad, nb once): Owner with the journals switch off posts own journal → sheet with names; Owner where
nobody else holds the right → sheet with the switch-on way out; payment submitted by Kari, Kari takes it back; Anna (not
submitter) sees no Take back; a journal with a NOBODY_CAN step shows the card.

### AP2 · be-fixes App sides and small tails (M) · branch `accounts/app-befixes`

| Item | Screen / file | Contract fields | Strings | Tests |
|---|---|---|---|---|
| BF A1 | receipt, advance receipt, customer refund, supplier payment/advance, supplier refund, bill, debit note, journal post/reverse (bank line), cash reversals | 422 `DOCUMENT_DATE_AHEAD` `details {field, <field>, date, today, zone, maxDate, timeZone}` (+ `documentDate` on bills/debit notes) | 2-3: "Dated {date}; today is {today} ({zone}). Post it on or after {date}."; bill variant "The bill is dated …" | decode `journals/post/422-DOCUMENT_DATE_AHEAD.json` (copy); one per family |
| BF A2 | receipt/payment editor | draft/submit accept a future date | 1: "Save it as a draft and post it on its date." (no "due to post" filter: later) | editor state test |
| BF A3 | every editor's "today" | company zone (`scope.timeZoneId`) | - | replace `todayUtc()` callers; test with a zone east of UTC |
| BF A4 | `Ageing.kt`, `ApAgeing.kt` + screens | `control.accounts[].sharedWith {part, firstDate, lastDate}`, `advancesControl.accounts[].sharedWith` (explicit null) | 2: "Also used for customer advances from {date}" / "… for trade receivables …" (+ supplier variants) | mapper + screen test |
| BF A5 / F-R4 | `SalesDocumentMapper.kt:126-127`, credit-note detail + PDF preview | line `creditedBy: QUANTITY\|AMOUNT\|WRITE_OFF`, `quantity`/`unitPrice` null | 0 (show "—") + 1 credited-discount line | mapper test with the three shapes |
| BF A6 | journal list + detail (`JournalWording`) | `postedByName`, `postedBySource {kind: SPREADING_SCHEDULE, id, name}`, `authorisedByName` | 2: "Posted by the spreading job ({name}), authorised by {person}", link | wording test; never the English server name |
| BF A7 | shared error mapping (`AccountsWording.kt` error section) | guard codes of A1 §10.1 (STATE 12, CONTENT 8), `details.source = DATABASE_GUARD`; 409 `INTEGRITY_GUARD details.guard` + `requestId` | ~21 (one per guard code) + 1 "Contact support with the request id {id}" | table test: every catalogue code has words |
| BF A8 | same mapping | 503 `ORG_UNAVAILABLE` | 1: "We couldn't read the company's date just now. Nothing was saved. Try again in a minute." (journal text fixed) | test |
| FE-T6 | stack check first (see 2.4) | summaries' `waitingForYou` | 0 | test only if App-side |
| FE-T7 | `BillDetailScreen.kt:227`, invoice line block | access `SPREADING.READ` | 0 | UI test: no tag without READ |
| FE-T9 | `JournalWording.kt:762-764` | journal `source.documentType` | ~10 type names | register test |
| 467 rest | `RefundEditor.kt`, `SupplierRefunds.kt` | 422 `DIMENSION_REQUIRED`/`DIMENSION_NOT_ALLOWED details.lines[{index, field}]` | 0 | refusal-mark test |
| 643 | spreading editor | branch default (as journal) | 1 "From branch {name}" reused | state test |
| 516 F6/F9 | draft bill detail; journal-line source picker | bill line `spread`; picker items' account + text | 0-1 | UI test |
| 616 | `JournalsHost.kt:558` | - | 0 | route test |
| 654 / P5 | journal editor line date | company today | 1 | state test |
| 474 part | journal editor markers | - | - | baseline shrink |
| Guide | `docs/user-guide/accounts/` `refunds-and-write-offs.md`, `customer-advances.md`, `supplier-advances.md`, `journals.md`, `reports.md`, `spreading.md` | - | en only (guide) | - |

Simulator: receipt dated tomorrow → refusal with the company date; credit note by amount shows "—"; spreading job journal
in nb shows translated "posted by"; read-only Maria's sidebar badge; write-off journal source words.

### AP3 · Layout and reports (S-M) · branch `accounts/app-layout`

| Item | Screen / file | Strings | Tests |
|---|---|---|---|
| 469 | invoice editor lines, 874×402 | 0 | new size scene in `Batch2ScreenSizeTest` (fails first) |
| Large-text journal tables | journal list/detail tables, GL | 0 | `ReportTablesSizeTest`/`A4ScreenSizeTest` at font 200 |
| 406 | ledger/journal listing cards, statement tables (list in App `docs/agents/c2/review.md`) | 0 | size scenes per fault |
| C2 403 | reports/journal period block on phones | 1-2 ("Period: {value}") | `ReportFilterScreenSizeTest` 390 dp |
| C2 405 | filter help P12/P13 | 1 | wording test |
| G25 | report after company switch | 0 | simulator only (L42 cap) |
| 474 part | accrual dialog, recurring editor markers | 0 | baseline shrink |

Simulator: iPhone SE at largest text on journals and GL; iPad landscape invoice editor; company switch on a report.

### AP4 · Allocations (L, two passes) · branch `accounts/app-allocations`

Pass 1 (read and run): destination `AccountsAllocations` in `NeoDestination` (core enum, `:core:common`) + menu after Journals
(spec §3, ALC-4) and route ids from spec §3; list (E25), detail (E26) with preview, history (E11) and run detail (E12); Run
dialog with the early-run question; bulk run (E22) and Reverse and run again (E23) with an `Idempotency-Key` per click kept
across a retry, results from the answer (E24 only for a lost answer); journal detail `source.allocation` (origin, key
version, authors, contributors, dropped targets, early mark, `matchesLedger`/`difference`); journal Origin filter and tag
"Allocation" (ALC-2); **New journal ▾ → Run an allocation** (ALC-1); period close row `ALLOCATIONS_NOT_RUN` (ALC-3);
TWO_PERSON_RULE role `ALLOCATION_CONTRIBUTOR` words; access object `AllocationsAccess` (P9).

Pass 2 (set up): editor (E27, NEW/EDIT/VIEW) with live preview (E8: `lines`, `rounding`, `problems`, `notices`), schedule
picker reused from recurring (`acc/presentation/recurring/`), "Every month" only; keys (E28) and key (E29) with versions
(E17-E21, `frozen`/`frozenBecause`), values editor; spec text fixes (followups §3) applied to App
`docs/design/specs/accounts-allocations.md` and its status set to Built; user-guide page
`docs/user-guide/accounts/allocations.md` + README link.

| Part | Contract fields (exact, from `app-flows/accounts-allocations.md`) |
|---|---|
| Actions everywhere | `{allowed, blockedBy, ackCode}`; send `acknowledgedWarnings: [ackCode]` after the early-run question |
| List | `month`, `periodName`, `periodStatus`, `currency`, `monthToAllocate`, `counts`, `rows[]` (+ `rows[].actions.run`), `nextCursor`, `keysCount`, `bulk {count, ruleIds, blockedBy, ackCode}`, `actions.create`, `actions.bulkRun`, `featureOff`; query `month, status, q, needsYou, cursor, limit` |
| Detail | `rule` (E3, `monthResult`), `preview` (null while off), `history` (12 rows), `actions.{run, reverseAndRun, edit, pause, resume, end}`, `featureOff` |
| Editor | `mode`, `rule`, `form` (E2/E4 body, `version`), `accounts`, `costCentres`, `keys {id, name, unit, dimension}`, `limits {nameMin, nameMax, memoMax, sourceAccountsMax, targetsMin, targetsMax, reasonMin, reasonMax, maxLines, runOrderMax, keyValuesMax, bulkRulesMax}`, `actions.{save, schedule, submitMode}` |
| Keys / key | `rows`, `actions.create`, `featureOff`; `key` (versions with `frozen`, `frozenBecause`, `journals`, `liveRuns`), `version` (null when none), `actions.{newVersion, edit, editValues, delete}` |
| Refusals | 23 codes of followups §1 with their `details`; notices §2; ALC-2 words §2b; `blockedBy` table of the flow doc |

Strings: about 95 keys × 4 languages (followups §1: 23, §2: 13, §2b: 21, screen labels/headings/empty states ~38), texts as
given (P10). New string file `strings_accounts_allocations.xml` in `:core:resources` (one resources module, Q8).

Tests (spec §10 names, with the AD-10 rename): `AllocationSplitTest.largestShareTakesTheLeftover…` (not
`largestRemainder…`), `AllocationAccessTest.menuActionsAndWriterCantPost`, `AllocationListStateTest.monthResultWordsAndBulkRunCount`,
`AllocationEditorStateTest.sharesSumKeyConsequenceLinesAndSaveDisabledReasons` and `.reusesSchedulePickerAndAllocatesMonthBefore`,
`AllocationPreviewTest.balancedJournalWithDimensionsAndRemainderLine` and `.costsChangedAfterRunAndHrUnavailable`,
`AllocationHistoryTest.reverseReturnsMonthToNotRun` (inside-month reversal) + `…reversedInAnotherPeriodBlocksRun` (AD-36),
`KeyTableStateTest.versionsByDateUsedVersionReadOnlyNoteRequired`, `JournalsOriginTest.allocationTagAndSourceLine`;
`AllocationsContractTest` decoding every `BE fx/allocations/flows/*.json` (copied) and the refusal examples; idempotency-key
reuse on retry; the registry/destination test for the new menu entry; new `AllocationsScreenSizeTest` (list, detail,
preview, editor, key; phone, tablet, 4 languages, font 200) and its a11y baseline file.

Simulator (Kystgruppe, Sep 2026): Anna runs "Run 2 for September" → drafts; Kari (writer) can't post, Finance Manager posts
from Journals; reverse and run again with a reason; a key's used version read-only, New version from a later date; Sialkot
PK formats; feature off company → menu hidden, journal source link opens a read-only detail.

## 4. Part 2 (not in this plan's batches)

| Item | Waits for |
|---|---|
| Budgets screens and words (close list A5, spec `accounts-budgets.md`) | BE#27 budgets merge |
| Sales-invoice list `creditedTotal` on rows (App reads it optional today) | B10 |
| Period names in the App's language (A9; allocations `reversal.periodName`, reports, period close) | B11 |
| Two-person banner names the caller's roles; QA1 G44 TWO_PERSON `roles` | B12 |
| Default sales/purchase tax code in bill/invoice editors (A9, backlog:327) | B13 |
| `approval.periodNotice` keep or drop | B14 |
| Reports journal listing exact dates (A7) | BE request support (not briefed) |
| "Nobody can finish this approval" across steps | B5 |
| Lone switch-on flag in the Owner's decisions report (backlog:662) | BE membership history |

## 5. Already done (no work)

D-99 spreading `actorId` match; P2 steps card; S5 A5/A6/A8 (read-driven, AP1 only adds tests); OJ A8; C2 404 GL "from the
trial balance"; backlog 295 OB error details; 467 for invoice/bill/receipt/payment editors.

## 6. For Jabran (critical only)

1. **M6 not in this flow (P1).** Accounts stays in `:composeApp`; new allocation code is kept movable. Creating
   `:feature:accounts` now would first need M3, M4 and A11 (Accounts' wiring out of `NeoAppDi.kt`). Recommendation: keep
   ADR-028's order; say if you want M6 first instead (it would delay this flow by the A-lanes and one quiet window).
2. **Allocation texts in nb/sv/da go in as the BackEnd wrote them (P10)**; a native check (as J7 for Danish) is a go-live
   row, not a blocker. Say if you want a native read before AP4 merges.

## 7. Builder notes (for each brief)

- Links: `docs/PRINCIPLES.md`, this plan, the follow-ups file and contract sections of its rows. Secret-file rule and no AI
  attribution in every brief. One App Gradle job at a time (App lock first).
- The App builder sees only `NeoERP-App` (one-repo rule): the lead copies the BE examples and contract sections the batch
  needs (from BackEnd `origin/main`) into the brief folder `NeoERP-App/docs/agents/accounts-app/<batch>/`; the builder
  moves the examples into `App fx/` byte-for-byte.
- Hand-back ends with "Brief: unclear or missing — …" (D-67); stop every background waiter before the hand-back (L39).

## Lead decisions (old-Mac lead, 2026-11-29, D-112 period)
- **Order:** AP1 → AP2 → AP3 → AP4 on the App lane, after the brand loader and HR-0 (HR-1a/b wait for BE-1b anyway). One builder at a time, each batch its own branch from `main`, review, merge per D-112.
- **M6:** stays after M3/M4/A11 as ADR-028 orders it; this flow keeps Accounts in `:composeApp`, new code in movable packages. No Jabran question: the ADR settles it.
- **nb/sv/da allocation texts:** taken as the BackEnd wrote them; a native-speaker check of all Accounts texts is a go-live row (with N12 Danish labels), not a merge blocker.
- **FE-T6:** first step reads Maria's summary on the stack; if the BackEnd counts her wrongly it moves to hardening.
