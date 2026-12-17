# INV-0e1 + INV-0e2: one Opus read

**Verdict: FIX** (2 MEDIUM, 7 LOW; all wording, docs only, no rework of the contract's shape).

Read 2026-12-17. BE `origin/develop` `bf0d68493`; INV-0e1 #121 `origin/inv/inv-0e1-contract` `83e619894`; INV-0e2 #122
`origin/inv/inv-0e2-approvals` `c80bbc53a` (stacked; `git diff origin/develop...origin/inv/inv-0e2-approvals`, 6 files).
WS `origin/master` `7a85d5f`. No Gradle. Line numbers below are on the 0e2 head unless marked `develop`.

## Findings

### MEDIUM

**M1. The ADR-018 amendment misquotes the accepted GRNI rule and calls it unchanged.**
`docs/adr/ADR-018-parties-and-ledger-documents.md:156` quotes §1 as "the bill clears GRNI by `receivedValue`" and says it
"holds unchanged". The accepted text (`develop` `:41`) is "the bill **from Purchasing** clears GRNI by `receivedValue`".
Under scope decision 8 (b) ("Receive and bill", bill lines point to Inventory's Receipt lines, before Purchase exists)
a bill entered in Accounts C clears GRNI against an Inventory receipt line. That is a change to `:41`, and the text that
goes to Jabran hides it.
*Fix:* quote `:41` exactly and state the change: "the bill, from Purchasing or entered in Accounts C against a posted
Inventory receipt line (decision 8 (b)), clears GRNI by `receivedValue`; a bill line never clears GRNI without a posted
receipt line."

**M2. J5's last resort vs a kind flag set to false is undefined, and the system-wide text reads the loose way.**
`docs/security/standard-roles.md:54-59` and `docs/api/inventory.md:622-625` say that the counter never approves their own
count "whatever the Owner flag of the kind". They then say the Owner may approve their own count as a last resort when
nobody else can. Neither says what happens when the company has set `INVENTORY_COUNT`'s `ownerOwnAllowed = false`.
- Read literally, the last resort overrides the company's explicit "Owner may not approve own" choice.
- OJ-5 and OJ-6 (`own-journal-switch/decisions.md:23-24`) say that a false flag with nobody else is refused, with ways out.
- J5 is silent on this.

The rule lands in `standard-roles.md` now, so the wording matters.
*Fix:* add one clause in both places: "The last resort exists only while the kind's `ownerOwnAllowed` is true. With it
false, the OJ-5 refusal applies (add an approver, or the Owner switches it back on alone, OJ-6)." Or record it in
`inventory.md` §16 as open for INV-6's Define and soften the `standard-roles.md` sentence to match.

### LOW

**L1. D-196 still names AL-SHARED in the workspace sources the contract points to.**
- WS `docs/drafts/accounts-roadmap.md:242` ("D-196 item 3b") and `:256` ("D-196 (`.review-channel/lead-decisions.md`,
  L-525)").
- `docs/drafts/sales-scope.md` (`:121`, `:466`, `:745` and more).

`inventory.md:491` sends builders to that roadmap section, where they meet "D-196", which is AL-D14 in BE
(`accounts-approval-limits.md:118`). The BE side is clean: `git grep D-196` on the 0e2 head finds only the explanatory
note at `inventory.md:23`, and D-209 is used nowhere else in BE, App or WS.
*Fix (lead, WS, not these PRs):* renumber those lines to D-209.

**L2. The Define's line range for D-209 is stale.**
`docs/agents/inventory/inv-0-define.md:19`, `:677`, `:941` cite `lead-decisions.md:1235-1248`. The entry now runs to
`:1250`, because item 3b and the renumber note were added.
*Fix:* cite `:1235-1250`, or "the D-209 entry" as the contract does.

**L3. The contract cites D-209 only up to item 3a.**
`inventory.md:13` and `:725` cite "items 1–3a" / "item 3a". D-209 item 3b now decides that `SALES_RETURN` never opts
in to auto-pass. `inventory.md:426-427` and `:526-527` still treat this as "not on the list; adding it is Jabran's".
*Fix:* cite 3b in those places. It makes §9.4 firmer and changes no rule.

**L4. Why Inventory kinds start with `ownerOwnAllowed = true` is not stated.**
`inventory.md:511-514`, `:519-521` give "true under Standard" (AL `:333`, OJ-2). Two sources point the other way:
- AL-SHARED C5 (roadmap) starts `BILL` from the company's JOURNAL flag, "never from the Standard default true".
- Plan G8 notes that kinds outside Accounts' three follow the JOURNAL flag (OJ-1).

Decision 22 routes stock corrections away from manual journals. So a company with JOURNAL = false would still let the
Owner approve their own write-down.
*Fix:* add a §16 line for the INV-3/INV-5 Define: the starting value, true or seeded from JOURNAL as for `BILL`, with
the reason.

**L5. "A fresh count" is ambiguous where the subject is stock counts.**
`inventory.md:623` and the `standard-roles.md` sentence ("a fresh check") do not name OJ-4's definition. They also do
not say that another person who counted the same count is not an eligible approver (J5 question text, plan §5).
*Fix:* "a fresh deciders read at company scope (OJ-4); a person who counted is not one; unreadable → 503
`AUTHZ_UNAVAILABLE`."

**L6. The `standard-roles.md` sentence covers counts only.**
J5's recommended text (plan §5) and AL-SHARED C5 frame one system-wide sentence for absolute own-work bars: own pay
D-131, own count J5, and the buyer's held bill in Purchase decision 3.
*Fix (optional, PRINCIPLES 11):* word it as the general rule with counts as the first case, so Purchase does not add a
near-copy beside it.

**L7. One refusal code is missing from §12.11.**
`inventory.md:629-633` leaves out `OTHER_APPROVER_EXISTS` (AL §11, the OJ-6 lone switch-on refusal), though §12.1
(`:520-521`) relies on OJ-6.
*Fix:* add it to the list.

## What was checked

1. **Define items.**
   - All 14 contract items of §3.5 are present: §1–§11, §12, §13, §14.
   - The ADR-018 amendment has all five points, item 5 as Purchase decision 1 (`purchase-scope.md:781`).
   - Every §3.6 bullet is present: kinds with decide code, flag, `autoPassAllowed`, `feature_code` and slice; the
     amount; fail-closed conditions; where it lives; codes; changes; T3; visibility; the own-work bar; refusals.
   - §3.7 rules 1–5 and features, and §3.8 points 1–6 plus the approval kind, match.
   - No invented scope outside §0. IC-1–IC-6 are labelled Proposed, and IC-5/IC-6 are in §16. IC-5 (the basis is the
     sum of the absolute line changes) is the fail-closed reading of C3, which leaves the basis to "the kind's contract".
   - The J4 table matches plan §3.4 cell for cell (diffed), plus the three `APPROVAL_LIMIT` rows with AL §4's holders.
2. **Citations.** Over 40 re-checked at `develop`, all correct:
   - `ErrorResponse.kt:10-19/:22`, `accounts-a0.md:367-378`, `ServiceAuthorization.kt:32-56`;
   - `Endpoints.kt:48-54/:58-61/:123-137`, `EntitlementGate.kt:42-47`, `EntitlementCatalog.kt:30/:181/:185/:186`;
   - `V10__a1_journals.sql:47/:51-53`, `account-roles.csv:29`, `MachinePostingService.kt:43/:265`,
     `PostingConfiguration.kt:21-33`;
   - `accounts-a1.md:158/:166/:169/:172/:202`, `AccountsDomainEventWriter.kt:24-25/:30/:33/:55-56`,
     `AccountsEventsController.kt:22-43`;
   - `V48:18`, `PolicyChecks.kt:29`, `standard-roles.md:21-53/:295/:300`;
   - `critical-actions.md:29-30/:189/:260-262/:285/:293/:341`;
   - AL `:27-28/:118/:128-132/:144-155/:333/:937-967`;
   - ADR-018 `:33/:40/:41/:65/:76/:78/:88`, ADR-023 `:44/:118`, `WarehouseType.kt:3`, `AuthzController.kt:54`,
     `V98:1-4`, `b3-define.md:383-385`, `own-journal-switch/decisions.md:21-24`, RULES `:195-196`.

   The D-numbers have no ambiguity in BE (see L1 and L2 for the WS side). The C1–C9 labels match both the roadmap and
   D-209's corrected summary.
3. **Style and content.**
   - The contract follows the accounts-* contracts: a Status line, the §6.2 error body, error tables and a Not-verified
     section.
   - Permissions keep MP-7.
   - Events include `inventory.sales_return.posted`/`.reversed`, the receipt into in-transit (`placeKind`, `transitId`)
     and `inventory.transit.arrived`.
   - Idempotency follows ADR-018 `:65` and A1 C-16. The reversal key follows the decision-8 rule.
   - The step-up tiers equal the Define §5 table and their `critical-actions.md` sources.
4. **§12 against D-209.**
   - C1 opt-in is correct: Inventory's G9 kinds are named; `SALES_RETURN` and `PURCHASE_RETURN` are excluded; there is
     a `VALIDATION` refusal.
   - C2 fail-closed is correct: feature off gives Standard and 0; an unreadable feature gives the stored bands and no
     pass; an unreadable condition makes the item wait; a waiting item keeps its snapshot.
   - C3 is correct: strictly below; 0 passes nothing, zero-value included; the absolute basis; capped by the second
     band; inside the fingerprint.
   - The `INVENTORY.APPROVAL_LIMITS` feature is correct: company scope, included, off, unreleased until INV-3.
   - J5 is present, with gaps M2, L5 and L6. The `standard-roles.md` sentence sits beside rule 7.
5. **The ADR amendment.**
   - It is marked Proposed in the header note (`:9`) and in its own section (`:151`). The "Until accepted, §1–§8 stand"
     wording is correct.
   - Apart from M1, it states the changes plainly and lists Not changed and Affected documents.
6. **Not verified (§16).**
   - It is honest. It names FBR Annex-H1/J, the org answer before J1, 403 vs 404, the shared part not yet planned, the
     per-kind conditions, IC-5, IC-6, ERP-Q1 and the reserved names.
   - Nothing load-bearing is hidden in the body, apart from the default flag value (L4) and the flag interplay (M2).

## ADR-018 amendment for Jabran (3 lines)

1. Inventory gets its own Receipt and Delivery documents and posts their stock journals itself. Bills and invoices
   point to those lines (your decision 8 (b)).
2. A bill clears "received, not billed" (GRNI) only against a posted receipt line, whether the receipt stands alone or
   follows a purchase order. COGS and customer returns stay with Inventory, at the original cost.
3. Accounts can use items, from a cached copy, with Finance alone. The "goods receipt" row now means Inventory's Receipt
   for stock lines; Purchasing keeps orders, returns, the match and non-stock receipts. Nothing changes until you
   accept it.
