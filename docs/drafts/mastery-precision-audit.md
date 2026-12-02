# Mastery and precision audit (draft, 2026-12-02)

Read-only audit of the product against [MP-1…MP-10](../product/mastery-and-precision.md) (D-120).
Sources: `NeoERP-App` main (`bc002ad12`), `NeoERP-BackEnd` main. No code changed, nothing compiled or run.

Paths below are short:
- `A/` = `NeoERP-App/composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/`
- `HR/` = `NeoERP-App/feature/hr/src/commonMain/kotlin/com/neovatus/neoerp/app/features/hr/`
- `DS/` = `NeoERP-App/designsystem/src/commonMain/kotlin/com/neovatus/neoerp/app/designsystem/`
- `CORE/` = `NeoERP-App/core/`
- `BE/` = `NeoERP-BackEnd/services/`

Each finding is marked **[V]** (verified in code: the line was read) or **[I]** (inferred from structure, names or the absence of code; check before building).
Ranks: **HIGH** = people hit it daily, or a precision risk (wrong number, lost work, dead end on a common task). **MEDIUM** = it hurts, but less often or has a workaround. **LOW** = polish.

## 0. What already holds well (keep it)

- Accounts editors have server-backed drafts, leave guards (`AccountsLeaveGuard`, `rememberNeoDiscardGate`), one idempotency key per open form (`PaymentEditor.kt:190,209`), and `version` on post, approve and reverse. Step-up keeps entries ("Not saved: sign-in needed"). [V]
- The App's document maths (`DocumentMath.kt`) mirrors the server and is tested against the shared vectors; the server's totals replace it after a save (`InvoiceEditor.kt:540`). No `Double` in App money (`MoneyFloatFieldRuleTest`). [V]
- Good defaults already exist: invoice date = today, due date from terms, branch default, the customer's tax code and account (`InvoiceEditor.kt:242,312,437,536`); payment account = company default bank (`PaymentEditor.kt:231`); "Oldest due first" and smart match in allocation (`PaymentAllocate.kt:115`, `ReceiptEditor.kt:59`); a new advance line copies the code of the line above (`PaymentEditor.kt:327`). [V]
- Server-decided actions with reasons: Accounts footers show `disabledReason` (`InvoiceEditorScreen.kt:317`); payment approve shows why a person can't approve (`PaymentDetailScreen.kt:271`); People's access sheet shows each refused save with its next step (`AccessSheet.kt:421`). [V]
- Loads use skeletons (177 `NeoSkeleton` calls), not spinners; there are only 2 `CircularProgressIndicator` calls in features. [V]
- The journal editor is the reference for keyboard work: Ctrl/Cmd+S saves, Ctrl/Cmd+Enter submits, Ctrl/Cmd+Z undoes a removed line, and paste works in the grid (`JournalEditorScreen.kt:126-150`, `JournalLineGrid.kt:352`). [V]

## 1. Top tasks per module: today's steps, and where steps could go

Counts are estimated from the code path: clicks/taps (C), fields typed (F), confirmations (K). Navigation is counted from the module's home page.

### Accounts (owner: new Mac)

| # | Task | Today (estimate) | Steps that could go |
|---|---|---|---|
| 1 | Create and submit a one-line sales invoice | Invoices → New (2C) · customer: type ~4 chars + pick (1F+1C) · line: description, qty, price (3F) · Submit for approval (1C). ≈ **4C + 4F**, about 40–60 keys. Defaults fill date, due date, branch, tax and account. [V] | Ctrl+S / Ctrl+Enter as in the journal editor (no mouse at the end); "Copy as new" from an earlier invoice [I: none found]; remember the last item/description per customer; paste lines from a sheet as the journal grid does. Saves ≈1C and most of the typing on repeat invoices. |
| 2 | Enter a supplier bill | Bills → New (2C) · supplier (1F+1C) · supplier invoice no. and date (2F) · lines (3F) · Submit (1C). ≈ **4C + 6F** [V structure, I count] | Same as 1; plus default the supplier's usual expense account and tax code on new lines (the invoice editor already does this for customers); Ctrl+Enter. |
| 3 | Pay a supplier (record + someone else approves) | Recorder: Payments → New (2C) · supplier (1F+1C) · "Oldest due first" (1C) · amount (1F) · Save + Submit (2C). Approver: list → open (1C) · Approve (1C) · sheet: tick bank-change box when shown, Approve (1–2C) + step-up. ≈ **6C + 2F**, then **3–4C** per payment for the approver. [V] | Bulk approve from the list (none today) [V: no selection in Accounts lists]; record + submit in one action ("Save and submit"); the approver's sheet should carry the full amount and payee (see MP-7) so the record page needn't be read first. |
| 4 | Record a customer receipt | Receipts → New (2C) · customer (1F+1C) · amount (1F) · smart match proposes allocation (0–1C) · Save/Submit (1–2C). ≈ **5C + 2F** [V] | Remember the last bank account used per person instead of always the company default (`ReceiptEditor.kt:274`); Ctrl+Enter. |
| 5 | Post a manual journal | Journals → New (2C) · grid typed by keyboard (account, debit/credit, memo per line) · Ctrl+Enter. Keyboard-first already. [V] | Reference task; carry its key map to the other editors (cross-cutting C2). |

### HR (owner: Team seat)

| # | Task | Today (estimate) | Steps that could go |
|---|---|---|---|
| 1 | Add an employee | Employees → Add employee (1C) · legal name (1F) · start date prefilled · branch, department, position (3 pickers, 3–6C) · contract form and pay basis (defaults) · Save (1C). ≈ **5–8C + 1–2F** [V `HrAddEmployeeViewModel.kt`] | Default the branch when there is one branch, or the branch of the person's workspace context; remember the last department/position added in this session (bulk hiring); check fields as you type (MP-6); "Save and add another". |
| 2 | Change job (transfer, promotion) | Record → Change job (2C) · effective date prefilled (today) · change 1–3 facts (1–3C/F) · reason (1F) · Save (1C). ≈ **4–6C + 1–2F** [V `HrChangeJobViewModel.kt`] | Already prefilled from the row valid on the date. Could open from the directory row menu (skip opening the record). |
| 3 | Find an employee | Directory search (debounced) + filters; open row (1C). [V `HrDirectoryViewModel.kt:139-146`] | Global search/palette (the top bar search does nothing today, see MP-2); keep filters when coming back to the directory [I: view model is composition-scoped]. |
| 4 | Change bank account / pay details | Record → Pay tab → Change bank (3C) · structured bank fields (2–4F) · effective date · reason (1F) · document (optional) · Send for approval (1C). ≈ **5C + 4–6F** [V `HrPayPanels.kt:113`] | Fine as is for a money-and-security change (MP-7 needs the second person); only keyboard submit is missing. |
| 5 | Add a department or position | Organisation → Add (1–2C) · name/code (2F) · Save (1C); or quick add from a picker in Add employee. [V `HrOrgQuickAddViewModel.kt`] | The empty Organisation page has no "Add department" action (MP-4 below). |

### Org / company settings (owner: Team seat)

| # | Task | Today (estimate) | Steps that could go |
|---|---|---|---|
| 1 | Edit company details | Organization → company → edit card (2–3C) · fields · Save (1C). [V `CompanyRecordForms.kt:111`] | Inline edit is not needed; keyboard save. |
| 2 | Add a branch | Company → Branches → Add (2–3C) · name, code, location (3–5F) · Save (1C). [V `CompanyRecordForms.kt:244`] | Default country/time zone/currency from the company [I]. |
| 3 | Turn a module or feature on for a branch | Company → Modules tab → module row → switch (3–4C) · reason gate (1F + 1C). [V `CompanyModulesTab.kt`] | Bulk: one reason for several switches (one gate per save, not per switch) [I]. |
| 4 | Handle a request (Requests inbox) | Requests → open → Approve/Reject + reason (3–4C + 1F). [V `RequestInboxScreen.kt`] | A unified "Waiting for me" across modules (C5). |
| 5 | Enroll a company (platform staff) | 5-step wizard: company & region, agreement & modules, accounts start, owner invitation, review & send. ≈ **15–25C + 10–15F** [V `OrganizationEnrollmentUiState.kt:37-51`] | The wizard is held in memory only (MP-3 below): a crash or sign-out loses it. Save a server draft per step. |

### People / RBAC (owner: Team seat)

| # | Task | Today (estimate) | Steps that could go |
|---|---|---|---|
| 1 | Invite a person | People → Invite person (1C) · email, name, where (2–3F + 1C) · roles (1–3C) · Review · Send (2C). ≈ **5–7C + 2–3F** [V `AccessSheet.kt`, `PeopleListUi.kt:131`] | Offer the last role set used in this company; Ctrl+Enter on Review. |
| 2 | Change a person's roles | Person → Access tab → Change access (2C) · roles (1–3C) · review + reason (1F) · Save (1C) + step-up. [V `PeopleViewModel.kt:237`] | Fine; the step-up is right. |
| 3 | Deactivate / reactivate | Person → menu → Deactivate (2–3C) · reason (1F) · confirm (1C). [V `PeopleViewModel.kt:231`] | Bulk from the list for leavers [I: no selection]. |
| 4 | Create / edit a role | Roles → New/role → permission grid (many C) · Save (1C). [V `RolePageUi.kt:191` guard] | "Start from an existing role" [I]. |
| 5 | Resend an invitation | Invitations card → Resend (1–2C). [V `PeopleViewModel.kt:209`] | — |

### Shell, navigation, sign-in (owner: Team seat)

| # | Task | Today (estimate) | Steps that could go |
|---|---|---|---|
| 1 | Sign in | App → Sign in (1C) → browser: username, password, second factor (2–3F) → back. Kept sign-in after that. [V `NeoLoginScreen.kt`, PKCE] | — (identity provider's own steps). |
| 2 | Open a module page | Sidebar module → area (1–2C). [V] | A command palette (Ctrl/Cmd+K) to jump to any page or "New invoice". |
| 3 | Find a record by number or name | No global search: the top bar search field takes typing but does nothing (see MP-2). The person must open the module list and search there (2–3C + F). [V] | Wire the top bar search to a cross-module search (C1). |
| 4 | Switch company | Top bar company line → pick (2C). Leave guard asks if work is unsaved. Lands on the new company's home. [V `AppShellState.kt:137`, `NeoSmartTopBar.kt:502`] | Stay on the same page in the new company when it exists there (accountants switching between group companies). |
| 5 | Step-up for a critical action | Sheet → Continue → browser sign-in → back, call retried with the same key. [V building-blocks "Step-up sheet"] | — (security; keep). |

## 2. Findings per MP point

### MP-1 Minimum effort

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F1-1 | HIGH | Keyboard save/submit exists only in the journal editor and the budget grid. Invoice, credit note, bill, debit note, payment, receipt, refund, customer, supplier, every HR panel and every Org/People form need the mouse for Save/Submit. | Only `JournalEditorScreen.kt:126-150`, `BudgetGridScreen.kt:745` handle Ctrl/Cmd keys in features [V] | Shared key map (C2): Ctrl/Cmd+S save, Ctrl/Cmd+Enter primary, Esc cancel, provided by `NeoPageHeader` / `NeoSidePanel` / `NeoFooterActions` so screens get it without code. | Shared |
| F1-2 | MEDIUM | No bulk actions on document lists: approvers open each bill/payment/invoice and approve one by one (3–4 clicks each). HR and People lists have no selection either. | No selection state in Accounts lists, HR directory or People list (only Allocations and Dimensions use multi-select) [V by search] | Server bulk-approve endpoint that answers per item; list selection + "Approve 12 (total 48 300,00)" sheet showing every amount and payee (keeps MP-7). | Accounts; Shared for the list selection block |
| F1-3 | MEDIUM | Defaults are company defaults, never the person's last choice: bank account in payment/receipt, branch in HR add, last department/position in HR add. | `PaymentEditor.kt:231`, `ReceiptEditor.kt:274`, `HrAddEmployeeViewModel.kt:96` start form has no branch [V] | Remembered-defaults service (C3) keyed by person + company + field; still overridable, never for money amounts. | Shared, then Accounts/HR adopt |
| F1-4 | MEDIUM | No "copy as new" for invoices/bills; repeat invoices are retyped (recurring exists only for journals). | No copy/duplicate action in receivables/payables [I] | "Copy as new" on the record's ⋯ menu, server creates the draft from the source. | Accounts |
| F1-5 | LOW | Company switch always lands on the new company's home page. | `NeoSmartTopBar.kt:502` [V] | Keep the route when the destination exists in the other company. | Shared |
| F1-6 | LOW | Document lines can't be pasted from a spreadsheet (the journal grid can). | Paste only in `JournalEditorViewModel.kt`, budgets [V] | Reuse the journal grid's paste parser for invoice/bill lines. | Accounts |

### MP-2 No dead ends

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F2-1 | HIGH | The top bar search field is drawn on every desktop/tablet screen and accepts typing, but the text goes nowhere. People try it daily and nothing happens. | `A/ui/shell/topbar/NeoSmartTopBar.kt:124` (local `searchQuery`), `:204-205`, `:238-239` (only `searchQuery = it`), `:841` [V] | Either wire it to a cross-module search (C1) or hide it until wired. Hiding is a one-line change and should go now. | Shared |
| F2-2 | HIGH | Generic 403 wording with no next step for every user-service refusal without a specific code, and for the client-side guard: "You do not have permission to perform this action." | `CORE/common/.../core/iam/IamErrors.kt:82,93`; `A/core/permissions/NeoPermissionGuard.kt:43` [V] | Shared refusal pattern (C4): the server sends `details.neededPermission` / `details.whoCan`; the App says "Only someone with ‹right› can … Ask ‹role/person›" with a link. | Shared (+ BE user-service) |
| F2-3 | MEDIUM | HR receives `blockedBy` for every action ("ENDED", "LATER_CHANGE_EXISTS", "SELF", "TEAM_SCOPE"), but no screen reads it: a hidden action has no one-line reason. | Mapped in `HR/data/HrMappers.kt:78`, documented `HR/domain/HrModels.kt:129-131`; no use in `HR/presentation` [V] | Show the one-line reason where the action would be (caption under the header, as Accounts does at `PaymentDetailScreen.kt:271`). | HR |
| F2-4 | MEDIUM | Lookups that fail are swallowed: withholding codes, dimension catalog, role rules and branches fall back to empty, so the form silently offers nothing. | `PaymentEditor.kt:230-237` and `ReceiptEditor.kt` `runCatching { … }.getOrDefault(…)` [V] | Record which lookups failed (the invoice editor already has `lookupsFailed`, `InvoiceEditor.kt:242`) and show a retry line. | Accounts |
| F2-5 | MEDIUM | Two error-body shapes on the server: the shared `ErrorResponse` (top-level `code`) and org/user-service's own bodies (code inside `details`, or optional). The App must guess, and falls back to by-status words. | `BE/../shared/neoerp-security/.../ErrorResponse.kt`; `BE/org-service/.../ApiErrorResponse.kt` (19 constructions in `GlobalExceptionHandler.kt`); `BE/user-service/.../ErrorResponse.kt:12` [V] | Move org-service and user-service onto the shared `ErrorResponse`; a contract test that every 4xx carries `code`. | Shared (BE) |
| F2-6 | LOW | HR Organisation empty state has no action: "No departments" with no "Add department". | `HR/presentation/organisation/HrOrganisationScreen.kt:218` [V] | Pass `primaryAction` when `manages`. | HR |
| F2-7 | LOW | The client-side `checkAccess`/`hasAccess` helpers are unused, yet still carry the generic refusal. | No callers found in features [V] | Delete them so nobody reintroduces client-side rights. | Shared |

### MP-3 Never lose work

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F3-1 | HIGH | A 401 on save (token expired, refresh refused) signs the person out at once. Everything typed in an open editor, panel or wizard that is not yet a server draft is lost: a new invoice before its first save, every HR panel, Org forms, the enrollment wizard. | `CORE/network/.../NeoSessionExpiry.kt` `signOutOnSessionExpiry` → `session.signOut()`; `A/app/session/AppSession.kt:71`; `AppShellState.kt:297` clears guards [V] | Before signing out, keep the open form (local encrypted draft of the screen state, or a "Sign in to continue" sheet like step-up that retries the same call). Step-up already proves the pattern. | Shared |
| F3-2 | MEDIUM | The company enrollment wizard (5 steps, the longest form in the product) lives only in memory. | `OrganizationEnrollmentUiState.kt:54-70`; no persistence in `presentation/enrollment` [V] | Save a server draft per step (the idempotency key already exists). | Shared (Org) |
| F3-3 | MEDIUM | No offline or crash draft anywhere: forms survive navigation only through leave guards. A closed laptop lid or app kill loses unsaved work. | No local draft store found [I] | Same store as F3-1: snapshot the form state on change, restore with "You have unsaved ‹invoice› from 10:42 — Restore / Discard". | Shared |
| F3-4 | LOW | HR Add employee and a few other HR forms say "Someone changed this first. Reload, then make your change again" while Change job and Personal keep the typing. | `HR/presentation/form/HrFormRules.kt:103`, `strings_hr_form.xml:26` vs `:34-35` [V] | Use the "kept what you entered" path everywhere. | HR |

### MP-4 For experts and beginners

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F4-1 | HIGH | No command palette and no global shortcut: experts can't jump to a page, a record or "New bill" by keyboard. The top bar notes that ⌘K is not wired. | `NeoSmartTopBar.kt:841` [V] | C1 command palette. | Shared |
| F4-2 | MEDIUM | No saved views on lists; filters reset when the person leaves and comes back. Reports keep their filters, lists don't. | `ReportEffect.SavedFiltersDropped` only in reports; list view models are composition-scoped (`rememberNeoViewModel`, `HrRoutes.kt:84`) [I] | Remember the last filters per list per person (C3), then named saved views. | Shared |
| F4-3 | LOW | No shortcut hints (tooltips with keys) anywhere, since only one editor has keys. | [I] | Comes with C2. | Shared |

### MP-5 Exact numbers

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F5-1 | HIGH | **Customer credit limit typed in a Nordic/DE format is saved 100 times too large.** The form strips every comma before parsing and sending: "50 000,50" (NO) becomes `5000050`. On edit the field shows the wire text ("50000.50"), not the company format. The field is a plain text input, not `NeoInputKind.Amount`. | `A/features/accounts/presentation/receivables/Customers.kt:261` (shows `toWire()`), `:274` and `:288` (`replace(",", "")`); `CustomersScreen.kt:271` (plain `NeoInput`) [V] | Parse with `AccountsAmount.parseTyped(text, scale, company format)` and show with `formats.money`; use `NeoInputKind.Amount`. Add a test per format (NO, DE, PK). Fix now. | Accounts |
| F5-2 | MEDIUM | Four editors have a local `plain()` that turns typed quantities, prices and discounts into wire text without the shared ambiguity refusal: "1,25" in a PK/US company becomes 125; "1.250" in a Nordic company is read as 1.25 instead of refused. | `InvoiceEditor.kt:543-545`, `CreditNoteEditor.kt:403`, `BillEditor.kt:752`, `DebitNoteEditor.kt:438` [V] | One shared typed-number parser (`NeoNumericInput` / `NeoMoney.parseTyped`) with the building-blocks refusal ("Use , for decimals …"); delete the four copies. | Accounts |
| F5-3 | MEDIUM | The App computes document totals live (mirroring the server). That is allowed as a preview, but MP-5 says the server decides; today nothing marks the figure as a preview, and a mismatch would only show after save. | `InvoiceEditor.kt:540` "the server's totals replace them after a save"; `DocumentMath.kt` [V] | Keep the shared-vector test as a release gate; optionally call the server's preview endpoint on line change (debounced) and show its total. | Accounts |
| F5-4 | LOW | XLSX export writes money as `Double` cells. | `BE/accounts-service/.../export/XlsxExportWriter.kt:123` [V] | Fine for display; document the 15-digit limit or write numeric strings with a number format for very large amounts. | Accounts (BE) |

### MP-6 Correct by design

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F6-1 | MEDIUM | Validation only after Save in HR Add employee and the Accounts customer form: errors appear all at once on the first click, against the screen standard ("a validation error shows once the field has a value"). | `HR/presentation/add/HrAddEmployeeViewModel.kt` `save()` is the only caller of `check()`; `Customers.kt:295-301` [V] | Run the same `check()` on field change once the field has a value (or on blur); keep the submit check. Likely more forms do the same [I]. | HR / Accounts |
| F6-2 | MEDIUM | Access changes (roles, overrides) apply with step-up but without a second person; MP-6/MP-7 ask for a second person where access changes. | No approval request type for membership changes in `BE/user-service/.../rbac/membership` [I] | Product decision first: which grants need a second approver (Owner role, platform rights, money rights). | Shared (People/RBAC) |
| F6-3 | LOW | HR Add employee hides nothing it can't take, but branch/department/position are not narrowed to what the person's team scope allows until the server refuses. | `REFERENCE_NOT_IN_COMPANY` / `DEPARTMENT_NOT_ASSIGNABLE` handled after save, `HrAddEmployeeViewModel.kt` `refused()` [V] | Server sends only assignable options in the job options read. | HR |

### MP-7 What you see is what you sign

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F7-1 | HIGH | The payment Approve sheet does not show the payee or the payment amount. It says "settles N bills for ‹settled total›"; with an on-account remainder or an advance the money leaving is different, and the advance variant shows no amount at all. Payee and masked account are only on the page behind the sheet. | `PaymentDetailScreen.kt:462-500`; `PaymentDetailState.kt:186-191`; `strings_accounts_payment.xml:37-39` [V] | Put "Pay ‹amount› to ‹payee›, ‹bank ••1234›" at the top of the sheet (D-115 T3 rule), from the server's detail. Check receipts, refunds and supplier refunds for the same. | Accounts |
| F7-2 | MEDIUM | See F6-2 (no second person on access changes). | [I] | — | Shared |

### MP-8 Consistency

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F8-1 | MEDIUM | About 700 raw `.dp` values in feature code (Accounts 627, Org 41, HR 31) and no build rule against them; widths such as `widthIn(min = 140.dp, max = 200.dp)` vary per screen. | Count by search; `build-rules` has no raw-dp test [V] | Add layout tokens for field widths (short/medium/date/amount) and a build rule allowing raw dp only in `designsystem`; move Accounts first (`home/AccountsUi.kt` has 50). | Shared, then Accounts |
| F8-2 | MEDIUM | Four copies of typed-number parsing (F5-2) and one ad-hoc one (F5-1) instead of the shared `NeoMoney`/`NeoNumericInput`. | As F5-1/F5-2 [V] | As F5-2. | Accounts |
| F8-3 | LOW | Material `Text` imported in 52 feature files beside `NeoText`. | Search [V] | Move to `NeoText`; add to `BuildingBlockChecksTest`. | Shared |
| F8-4 | LOW | HR directory's empty state draws its own button under `NeoSpotState` instead of the spot's `primaryAction`. | `HrDirectoryScreen.kt:277-286` [V] | Use `primaryAction`. | HR |

### MP-9 Craft in the details

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F9-1 | MEDIUM | Moments (`changedAt`, `postedAt`, `checkedAt`, `createdAt`) are shown with `formats.date(x.take(10))`: the UTC date, not the company's time zone. A refund posted at 00:30 in Oslo or 03:00 in Karachi shows the day before. About 35 call sites. | `RefundEditor.kt:207`, `RefundWording.kt:81`, `RefundDetail.kt:206`, `SupplierRefundsScreen.kt:574,601`, `AccountRulesPage.kt:179`, `OpeningImportWording.kt:431`, `PeriodCloseState.kt:580`; `NeoFormat.date(iso)` itself does `take(10)` (`NeoFormat.kt:54`) while `momentDate` exists (`:60`) [V] | Use `momentDate` for instants; make `date(String)` refuse a string with a time part (test), so the compiler/tests catch the rest. | Accounts (Shared for `NeoFormat`) |
| F9-2 | LOW | Export controller's default date formatter is raw ISO `take(10)`. | `ExportController.kt:79` [V] | Default to the company formatter; the caller may already pass one [I]. | Accounts |
| F9-3 | LOW | 1 186 `i18n-ignore` markers; most are legitimate (codes, joins), but they are not reviewed. | Search [V] | A yearly sample review; no action now. | Shared |

### MP-10 Fast and calm

| ID | Rank | Finding | Evidence | Fix | Owner |
|---|---|---|---|---|---|
| F10-1 | MEDIUM | Every save waits for the server with the primary button reading "Saving…" (45 sites); nothing is optimistic, and there are no response-time budgets in code or tests. | `core_msg_saving` used 45 times [V]; no budget found [I] | Set budgets per action class (read < 300 ms, save < 800 ms p95) in the BE perf tests; optimistic updates for low-risk toggles (filters, module switches with undo). | Shared |
| F10-2 | LOW | List refresh dims the table (alpha 0.6) while reloading; acceptable, but realtime refreshes may move rows under the pointer. | `HrDirectoryScreen.kt:293` [V]; realtime reorder [I] | Hold reorder while the pointer is over the list; show "3 new — show" instead. | Shared |

## 3. Cross-cutting improvements (lift many screens at once)

| ID | Improvement | What it gives | Size | Owner |
|---|---|---|---|---|
| C1 | **Command palette + global search** (Ctrl/Cmd+K, and the existing top bar field): pages, "New ‹document›", records by number/name across modules, server search endpoint per module behind one gateway call. | MP-1, MP-2 (F2-1), MP-4 (F4-1). Removes 2–3 clicks from every "find" and "new" task. | L (App M, BE M: one search endpoint per service + gateway fan-out) | Shared (Team seat) |
| C2 | **Shared keyboard map** in the design system: Ctrl/Cmd+S save, Ctrl/Cmd+Enter primary, Esc cancel, `/` focuses the list search, `N` new on lists; wired through `NeoPageHeader`, `NeoSidePanel`, `NeoDialogSheet`, `NeoFooterActions`, `NeoListToolbar`; shortcut hints in tooltips on desktop. | MP-1 (F1-1), MP-4. Every form gains keyboard submit without screen code. | M | Shared (Team seat) |
| C3 | **Remembered-defaults service** (per person + company + key, server-stored so it follows the person): last bank account, branch, department, list filters, sort, page size. Never for amounts. | MP-1 (F1-3), MP-4 (F4-2). | M (BE S: one preferences table; App S–M) | Shared (Team seat) |
| C4 | **Refusal with next step** pattern: every 4xx carries `code` + `details.next` (`{kind: ASK, who: "Approver" }`, `{kind: OPEN, route}`, `{kind: FIX_FIELD, field}`); one App block `NeoRefusal` renders words + a link/button. Includes moving org/user-service to the shared error body. | MP-2 (F2-2, F2-3, F2-5). | M (BE M, App S) | Shared (Team seat); each module lead fills its codes |
| C5 | **"Waiting for me"** inbox across modules (approvals, requests, bank-change confirmations) with bulk approve that shows each amount and payee. | MP-1 (F1-2), MP-7. The approver's daily task drops from 3–4 clicks per item to one sheet. | L | Shared (Team seat) for the inbox; Accounts and HR feed it |
| C6 | **Never-lose-work store**: local, encrypted snapshot of open forms; restore after sign-out, crash or 401; a "Sign in to continue" sheet that retries the call (like step-up) instead of signing out. | MP-3 (F3-1, F3-3). | M | Shared (Team seat) |
| C7 | **Layout width tokens + raw-dp build rule** | MP-8/MP-9 (F8-1). | S (rule) + M (Accounts migration) | Shared; Accounts migrates |
| C8 | **Moment vs date rule** in `NeoFormat` (refuse time parts in `date(String)`; tests) | MP-9 (F9-1). | S | Shared |

## 4. Ranked top 15 (all owners)

| Rank | ID | What | MP | Rank | Owner | Size |
|---|---|---|---|---|---|---|
| 1 | F5-1 | Customer credit limit saved ×100 in comma-decimal formats | 5, 9 | HIGH | Accounts (new Mac) | S |
| 2 | F7-1 | Payment Approve sheet without payee and amount | 7 | HIGH | Accounts (new Mac) | S |
| 3 | F2-1 | Top bar search does nothing (hide now, wire via C1) | 2, 4 | HIGH | Shared (Team seat) | S / L |
| 4 | F3-1 / C6 | Sign-out on 401 loses typed work | 3 | HIGH | Shared (Team seat) | M |
| 5 | F1-1 / C2 | Shared keyboard map (save/submit/cancel) | 1, 4 | HIGH | Shared (Team seat) | M |
| 6 | F2-2 / C4 | Refusals with a next step; one error body on the server | 2 | HIGH | Shared (Team seat) | M |
| 7 | F4-1 / C1 | Command palette + global search | 1, 4 | HIGH | Shared (Team seat) | L |
| 8 | F5-2 | Four local number parsers without the ambiguity refusal | 5, 8 | MEDIUM | Accounts (new Mac) | S |
| 9 | F9-1 | UTC dates shown for moments (≈35 sites) | 9 | MEDIUM | Accounts (new Mac); `NeoFormat` rule Shared | S |
| 10 | F2-3 | HR hidden actions without `blockedBy` reason | 2 | MEDIUM | HR (Team seat) | S |
| 11 | F6-1 | Validation only after Save (HR Add employee, Customer form) | 6 | MEDIUM | HR (Team seat) / Accounts (new Mac) | S |
| 12 | F1-2 / C5 | Bulk approve + "Waiting for me" | 1, 7 | MEDIUM | Shared (Team seat); Accounts endpoint | L |
| 13 | F2-4 | Failed lookups swallowed in payment/receipt editors | 2, 6 | MEDIUM | Accounts (new Mac) | S |
| 14 | F1-3 / C3 | Remembered defaults (bank account, branch, filters) | 1, 4 | MEDIUM | Shared (Team seat); HR and Accounts adopt | M |
| 15 | F8-1 / C7 | Raw dp in features, no rule | 8, 9 | MEDIUM | Shared (Team seat); Accounts migrates | S + M |

**By owner**

- **Accounts (new Mac):** 1 F5-1, 2 F7-1, 8 F5-2, 9 F9-1, 13 F2-4; then F1-4 (copy as new), F5-3, F9-2, and the Accounts side of C5 (bulk approve endpoint) and C7 (dp migration).
- **HR (Team seat):** 10 F2-3, 11 F6-1 (Add employee); then F3-4, F2-6, F8-4, F6-3, and adopting C3 for branch/department defaults.
- **Shared / design system (Team seat):** 3 F2-1, 4 F3-1/C6, 5 C2, 6 C4, 7 C1, 12 C5, 14 C3, 15 C7; then F3-2 (enrollment draft), F6-2 (second person on access: needs Jabran's product call), C8, F10-1.

## 5. Open questions

- F6-2 / F7-2: which access changes need a second person (Owner role? platform rights? money rights)? Product decision.
- C1: search scope per module and rights (the server must filter by the person's rights; no client-side filtering).
- F10-1: the response-time budgets themselves (numbers above are a starting proposal).
