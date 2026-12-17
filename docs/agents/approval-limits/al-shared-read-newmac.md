# AL-SHARED: read by the new Mac (cross-lead seat)

**Verdict: AGREE WITH CHANGES.** One definition at the approval-limits source, with a pass-without-approval amount
beside the bands, is the right shape. Nine changes (C1–C9) are needed before it is decided; C1–C4 are money and
rights. As written it is not yet safe: nothing stops the amount being set on payments, journals or pay runs (C1), an
existing fail-closed rule would turn into fail-open (C2), and the storage is still not decided (C4).

Read 2026-12-17. Proposal: `docs/drafts/accounts-roadmap.md` § "Accounts prerequisites for Purchasing and Inventory",
"AL-SHARED: proposal for the approval-limits source" (WS `44f7a590`). Code and contracts: BE `origin/develop`
`98886f975`, `git show` / `git grep` only, no Gradle. **AL** = BE `docs/api/accounts-approval-limits.md`. Vendor pages
are paraphrased, with the page to open.

## 1. Answers

| Question | Answer |
|---|---|
| Safe for money and rights? | **Not as written; yes with C1, C2, C3, C5 and C6.** The proposal puts `autoPassBelow` in the shared policy shape "per kind". The shape is used by `JOURNAL`, `SUPPLIER_PAYMENT`, `CUSTOMER_REFUND` (AL §1) and `PAYROLL_PAY_RUN` (AL §14), where two people are a backend rule (D-R8, BE `docs/security/standard-roles.md:368`). The kind must opt in, and the money-out kinds never do |
| Does it keep 0 = nothing without approval? | **Yes in words** (item 2: NOT NULL, `>= 0`, default 0, no "unlimited"; RULES §10). It holds in code only if the test is strictly "below", the amount is never negative, "no stored version" means 0, and "feature off or unknown" means 0 (C2, C3) |
| Does a one-person company dead-end? | **No.** Item: amount 0 → the Standard one step (AL §2 L-2) → the Owner approves their own, audited (rule 7, `standard-roles.md:49-53`); with `ownerOwnAllowed` false and nobody else, the refusal names the ways out and the Owner may switch it back alone (OJ-5, OJ-6, BE `docs/agents/own-journal-switch/decisions.md:23-24`). Limit change: the Owner confirms alone with a reason when no one else holds the confirm code (AL §7.5 step 7). Two notes in C5 |
| Storage decided once, or copied per service? | **Not decided; today it is copied, and the copies differ.** AL-SHARED says every service "stores its policies through that one model", which makes Inventory the third copy and Purchasing the fourth. INV-0 G9 left exactly this to the approval-limits owner (`docs/agents/inventory/inv-0-plan.md` §2.2 G9). C4 |
| What check makes it automatic? | Five, in §4: model tests, an architecture test, a risk-check pin, an invariant query, database CHECKs |

## 2. Facts the read rests on

- **The model is pure Kotlin with no storage.** `shared/approval-model/.../ApprovalTypes.kt:8-10` ("no Spring, no
  I/O"). A policy is 1–10 bands of 1–3 steps (`PolicyChecks.kt:29`, `:139-151`); "over" is strictly greater
  (`ApprovalBands.kt:8-10`); a higher band never has fewer steps (`PolicyChecks.kt:64-71`). What a kind may do is
  `ApprovalKindRules` (`ApprovalTypes.kt:200-209`).
- **Storage exists twice, in two shapes.**
  - Accounts: `accounts-service/.../V70__al_approval_limits.sql`: proposals (`:15`), versions with `bands JSONB`, a
    `kind` column, a fingerprint and `confirmed_alone` (`:65-89`), heads (`:94`), an events table.
  - Payroll: `payroll-service/.../V42__payroll_approval_limits.sql:69-93`: two tables, bands as two arrays, no kind
    column, no heads, and a hard CHECK `confirmed_by <> proposed_by`. It has no confirm-alone path
    (`PayrollApprovalLimitService.kt:82`: "a company with one limits person keeps Standard").
  - This was a choice: AL §14 gave Payroll "its own tables", so the last step and the posting request sit in one
    transaction on its side.
- **Kinds registry:** `iam.approval_kinds` with `module`, `decide_code`, `feature_code`
  (`user-service/.../V48__approval_stand_ins.sql:9-24`; Payroll's row `V63__payroll_v2_permission_split_defaults.sql:376-378`).
  Registry names carry the module (`ACCOUNTS_JOURNAL`); the service kind is short (`JOURNAL`).
- **Fail-closed rules in force.** Feature definitely off → Standard; feature read unavailable → "the stored version
  (stricter)" (AL §5, SR-M5); waiting items keep their snapshot, "never quietly loosened" (AL §5); no deciders read at
  submit, because "a job has no person and user-service may be down" (AL §10.1); deciders unreadable → 503 (AL §2 L-8).
- **Limit changes:** propose, confirm and acknowledge-alone are T3 (AL "Step-up" table); the Owner alone only while a
  fresh count finds no other confirm holder, unreadable → 503 (AL §7.5 step 7); the banner stays until another holder
  acknowledges (AL §2.1 SR-L3). A "split to stay under a band" report is only a backlog note (AL §2.1 SR-L4).
- **Amount basis today is never negative:** journal Σ debit, payment amount, refund amount (AL §10.1, AL-D4).
- **Bills and the Owner flag today:** bills are not a limits kind (AL §1; `kind` CHECK at AL `:167`), and for the
  Owner's own bill they follow the `JOURNAL` flag (OJ-1, `own-journal-switch/decisions.md:21`).
- **Already approved by Jabran:** the touchless cap "lives in approval limits" (Purchase decision 4,
  `docs/drafts/purchase-scope.md` §7.3); every Inventory auto-post limit is 0 on day one and a company may raise it
  (INV-0 J4, `inv-0-plan.md` §5). So the two uses are his; the mechanism is the leads'.

## 3. Changes

**C1 (money). A kind must opt in; money-out kinds never do.**
- `ApprovalKindRules` gains `autoPassAllowed` (default false). `PolicyChecks` refuses `autoPassBelow > 0` for a kind
  without it (`VALIDATION`), as it refuses a relation step the kind cannot resolve (`PolicyChecks.kt:75-79`).
- True today only for `BILL` (decision 4) and Inventory's G9 kinds (J4).
- Never for `JOURNAL`, `SUPPLIER_PAYMENT`, `CUSTOMER_REFUND`, `BANK_OUT`, `PAYMENT_BATCH`, `PAYROLL_PAY_RUN`,
  `PURCHASE_REQUISITION`, `PURCHASE_ORDER`, `PURCHASE_RETURN` (D-R8; Purchase S9; my verdict M2).
- Turning it on for one more kind removes a two-person control: that is a money rule, so Jabran's (PRINCIPLES 7), and
  the list is pinned (§4).

**C2 (money). Every unknown means "no pass".**
- Feature off → Standard and 0. Feature read unavailable → the stored **bands** and **no** auto-pass. SR-M5 calls
  the stored version "stricter"; with `autoPassBelow` it can be looser, so the sentence must be amended in AL §5.
- A kind's extra condition that cannot be read (match result, receiver, buyer, enterer, bank-detail state) → the item
  waits for an approver; it is never passed and never refused.
- A raise never passes an item that is already waiting (it keeps its snapshot).

**C3 (definition). Say the arithmetic once, in the model.**
- The amount basis of every kind is a non-negative figure in company currency, named in the kind's contract. For
  Inventory it is the absolute value change; a write-down is negative and would otherwise always be "below".
- An item passes only when `basis < autoPassBelow`, strictly. Then 0 passes nothing, a zero-value item included.
- `autoPassBelow` may not be above the second band's `over`: more money never gets less approval, the rule
  `LIMITS_FEWER_STEPS` already keeps for bands.
- Stored on the immutable version row, NOT NULL DEFAULT 0 CHECK `>= 0`, inside the fingerprint, so the confirmer
  confirms the amount the proposer wrote. "No version" (Standard) is 0.

**C4 (storage). Decide it; recommended: one shared part, used inside each service.**
- A shared module on top of `approval-model` holds the reference tables (V70's shape plus `auto_pass_below`), the
  propose / confirm / decline / withdraw / acknowledge service, its endpoints, step-up rows and audit events. Each
  service runs it in its own schema.
- Not one central store in user-service: every submit would then need a cross-service read, which AL §10.1 rules out,
  and the last step could not share a transaction with the posting (AL §14).
- Payroll moves to it, or its differences are written down as decided exceptions with a date.
- If the leads prefer copies, then a conformance test compares each service's tables and endpoints to the reference,
  and Inventory and Purchasing do not hand-copy V70 or V42.
- Reason: PRINCIPLES 10 (one domain service per rule) and 11 (nothing copied, so nothing goes stale); two copies have
  already drifted on a control (confirm alone).

**C5 (two-person control on the change). Name Accounts' pattern exactly.**
- Confirm alone is the **Owner's** only, while a fresh count finds no other confirm holder; unreadable → 503. INV-0
  G9 says "the proposer confirms alone", which is wider than AL §7.5 step 7.
- T3 on propose, confirm and acknowledge-alone; each module has its own READ / UPDATE / CONFIRM codes (AL §4, §14).
  INV-0 §3.4 lists auto-post limits under `INVENTORY.VALUATION_SETTINGS.UPDATE`; with AL-SHARED that must be the limits
  codes (new Mac's fix).
- A raise of `autoPassBelow` is shown as "was / now" in the proposal and the History, like a band.
- `BILL`'s `ownerOwnAllowed` starts from the company's `JOURNAL` flag, which bills follow today (OJ-1), never from
  the Standard default true. Otherwise a company that forbade the Owner's own items would find bills allowed again.
- Each new service's deciders client is pinned to its own module's kinds and codes, with its own security review
  (AL §2.1 SR-M2, §14).
- Absolute own-work bars (own count, J5; the buyer releasing a held bill, Purchase decision 3) are not part of this
  model; their "last-resort Owner" sentence belongs in `standard-roles.md` beside rule 7.

**C6 (what was passed must be visible).**
- Each pass is recorded on the item: policy version, `autoPassBelow`, the basis amount, each condition and its
  result, the submitter; plus an audit event.
- A "Passed without approval" report per kind, person and period, as the Owner's-own report (AL §7.2).
- The split report (SR-L4) is built with AL-SHARED for auto-pass kinds: splitting under a band saves one step, but
  splitting under this amount removes every approver.
- Rule 7 in `standard-roles.md` gains one sentence naming this exception.

**C7 (item 5, carry-over and re-approval).**
- Carry-over uses up the approved value: the orders made from one request together may not exceed it. "Not above the
  approved value" per order would let one approval cover many orders.
- It is checked fresh when used (the source is still approved and unchanged).
- It never fills more steps than the source approval had; if the target's band needs more, the missing steps are
  asked.
- Say who the second person is when the request's approver also creates the order. Recommended: allowed and both
  recorded, because requester and approver are two people and the order adds no new choice (same supplier, not above
  the value).
- Re-approval on change only ever adds approval. Both are pure functions in the model, with tests.

**C8 (scope of `BILL`).** AL §1 says bills "keep today's two-person rule" (AL-D7 / D-189). A `BILL` kind changes
that sentence. Say whether bills get bands too or only Standard plus `autoPassBelow` in the first round, record it
with a D-number in AL §1 and §16, and tell Jabran in one line (decision 4 covered the cap, not bands on bills).

**C9 (names, LOW).** Registry kind `ACCOUNTS_BILL`, service kind `BILL`; the `kind` CHECK (AL `:167`) widens. Each
new kind names its `feature_code`, so "feature off" is defined per kind (`FINANCE.APPROVAL_LIMITS` for `BILL`,
`PURCHASING.PURCHASE_APPROVALS` for the Purchase kinds, Inventory's to be named). Item 3 should say "T3" for which
calls. The slice is money and rights, and it removes a safety control where a company turns it on, so it gets two
review seats.

## 4. The automatic checks (PRINCIPLES 11)

1. **Model tests** in `shared/approval-model` (beside `PolicyChecksTest`): default 0; 0 passes nothing, amount 0
   included; strictly below; a negative basis is rejected; a kind without `autoPassAllowed` is refused; above the
   second band's `over` is refused; feature unknown → no pass.
2. **Architecture test** in BE `architecture-tests/` (beside `ApprovalGateArchitectureTest`): only the shared part
   declares approval-limit tables, endpoints and the pass decision; no service has its own column or setting for an
   auto-post, touchless or approval amount; every `iam.approval_kinds` row has exactly one `ApprovalKindRules`, and
   the reverse.
3. **Risk-check pin** (`scripts/risk-check.sh`, `KNOWN_FILES`): the file that lists the `autoPassAllowed` kinds; a
   change fails until it is re-pinned in the same commit.
4. **Invariant query** per service, blocking the push (money guardrail): no posted document of a limited kind
   without a finished approval or a pass record whose basis is below that version's `autoPassBelow`. Zero rows.
5. **Database CHECKs:** NOT NULL and `>= 0` on the amount; the two-person CHECK as `V70:86-89`.

## 5. Industry practice (concepts, not copies)

| Practice | What it supports | Official page (read 2026-12-17) |
|---|---|---|
| Dynamics 365 Finance: an approval element can act by itself when a condition is met (the page's example is a small expense report approved by the system), and "submitter cannot approve" is a workflow setting that is off by default | A pass amount beside the approval steps, per document type; our default is stricter (rule 7 is always on) | Microsoft Learn, "Configure approval processes in a workflow" (updated 2026-09-01), `https://learn.microsoft.com/en-us/dynamics365/fin-ops-core/fin-ops/organization-administration/configure-approval-process-workflow` |
| Business Central: "unlimited" is its own checkbox beside the amount field, never a value of the amount; a user who is both requester and approver has their requests approved automatically | RULES §10 (unlimited is explicit; 0 is never unlimited); the hole that rule 7 and the 4.11 flag close | Microsoft Learn, "Set up approval users" (updated 2026-06-17), `https://learn.microsoft.com/en-us/dynamics365/business-central/across-how-to-set-up-approval-users` |
| SAP: a purchasing document that meets no release strategy's conditions is released without an approver; the conditions (value, document type, group) are system configuration | "No approver below X" per document type is normal practice; in SAP it is set by administrators, which fits a two-person, T3 change | SAP Help Portal, SAP ERP MM, "Release Conditions", `https://help.sap.com/docs/SAP_ERP/967e1c2a6a8c4183b7e07d28e7574445/3880b65334e6b54ce10000000a174cb4.html` |

None of the three records each pass in a report or caps the amount at a band edge in the pages read; C3 and C6 come
from our own rules (D-R8, rule 7, AL §5), not from a vendor.

## 6. Not verified

- The SAP page did not render in the fetch; its sentence was seen in the search result for that page only. Re-open
  it, or an S/4HANA page, before AL-SHARED is written into the contract.
- Whether a shared module can carry Flyway migrations for several service schemas in this build (C4): a builder
  question at plan; the conformance test is the fallback.
- App side: one limits screen for every module was not looked at (App repo not read for this job).
- How many companies have a stored `JOURNAL` flag of false today (C5's starting value for `BILL`): no data read.

Brief: unclear or missing — none.
