# Re-check of Purchase round 4 (new Mac, cross-lead seat)

**Verdict: READY.** All 20 findings of `verdict-crosslead-newmac.md` (H1, M1–M9, L1–L10) are fixed in substance, with
sources. Three wording fixes go into the lines for Jabran first (F1–F3; the text is given below, and I do not need to
see them again). F4–F7 are LOW tidy-ups the old Mac can fold in at any time.

Read 2026-12-17. Scope: only what `44f7a590` changed in `docs/drafts/purchase-scope.md` (map in §14, list in §8) and
the new section "Accounts prerequisites for Purchasing and Inventory" of `docs/drafts/accounts-roadmap.md`. Code:
BE `origin/develop` `98886f975` (still the head), `git show` / `git grep` only, no Gradle. Outside facts were read by
me earlier the same day and are not re-read, except one new check for decision 20 (ICC, below).

## 1. The 20 findings

| # | Fixed? | Where I checked | Note |
|---|---|---|---|
| H1 | Yes | purchase-scope §1 "The Accounts side for Purchasing is written as a contract, not built"; MN10; §2.14; §6.1; accounts-roadmap "Accounts prerequisites…" | Code facts re-read, all right (§2 below). Slices named once. Size and risk per slice are missing: F6 |
| M1 | Yes | §7.1 S13; §6.1 "ERP-Q1 gate: when a bill must be booked"; §12 SE6, NO7; §7.3 decision 20 | Pay-before-receipt path is in code (advances and on-account payments, §2 below). L9 wording corrected. Decision 20: F1 |
| M2 | Yes | §2.7 RT1; S9; §5.5 "Purchase returns"; §6.1; PUR-0; PUR-6 | The Inventory side is reserved: `inv-0-plan.md` §3.6 (`inventory.purchase_return.posted`, the return move, its value cover) |
| M3 | Yes | §7.3 decision 3 "Jabran: confirm" | Matches J5's decided sentence (`inv-0-plan.md` §5 J5). F2 |
| M4 | Yes | §7.3 decision 4 "Jabran: confirm" | The role fact holds: `inv-0-plan.md` §3.4, row `INVENTORY.RECEIPT.CREATE` ("Receive and bill"). F3 |
| M5 | Yes | §5.2 row "The touchless amount cap lives at the approval-limits source"; §6.1 AL-SHARED row; §8 | Both facts are stated and right (§2 below). AL-SHARED itself: `docs/agents/approval-limits/al-shared-read-newmac.md` |
| M6 | Yes | §5.2 "Zero is never 'unlimited' in Purchase"; §13 | RULES §10 now carries the sentence; "is being worded" is stale: F5 |
| M7 | Yes | §12 "Industry practice"; decision 3; S13; lead item 9; LG8; §8 "Reference systems" | R2 (old SAP release) and R6 (not opened) are flagged honestly in §8 |
| M8 | Yes | S1; §5.5 "S1's owner"; PUR-5; §6.2 invariants | Scoped to bills posted after PUR-5 |
| M9 | Yes | §6.1 "Go-live gate: Pakistani importers"; accounts-roadmap 5.6 and ACC-D-LANDED | The gate is a row in the scope only: F7 |
| L1 | Yes | whole draft except §10, §11 | `grep` finds no `INV:N`, `roadmap:N`, `backlog:N`, `leads.md:N` outside the two record sections |
| L2 | Yes | §3 DK row; §12 DK1, DK3, PK2; §8 | — |
| L3 | Yes | §3 PK rows; GR5; §12 "PK note" | — |
| L4 | Yes | §4 "Release map"; PUR-0 | — |
| L5 | Yes | §7.3 decision 6 | The sentence reads wrong: F4 |
| L6 | Yes | §14 lead list 3; L-517 says the backlog row is added | — |
| L7 | Yes | §8 "Other open points" | — |
| L8 | Yes | §7.3 decision 10 | — |
| L9 | Yes | §6.2 PUR-0 | — |
| L10 | Yes | §5.5; GR2; GR3 | `grniCredited` is in `inv-0-plan.md` §3.6 |
| §8 list | Yes | §8 "Not re-verified in round 4" | Same nine ids as my verdict: PK3, PK11, PK15, SE2, SE4, NO3, NO4, DK2, F2 |

## 2. Load-bearing code lines, re-read at `98886f975`

All right:
- `docs/api/accounts-c.md:362` (C-27), `:363` (C-28), `:1460` (test name `manualJournalOnGrniRefusedOnceUsed`),
  `:1488` (SC8); `:344` (C-15), `:355` (C-20, STRN required), `:360` (C-25). These are +3 against the scope's `C:`
  pin `ef98c813`, as §14 says.
- `services/accounts-service/.../payables/bill/BillRules.kt:58` ("Not here (reported): GRNI lines (SC8)");
  `.../delivery/http/payables/bill/BillBodies.kt:18`.
- `V10__a1_journals.sql:51-53` (`control_kind VARCHAR(16)`, CHECK of seven kinds); `V6__a0_baseline.sql:46`, `:79`;
  `V25__sb2a_engine_amendments.sql:54-59` (`subledger_only_after_use`); `packs/2026.2/account-roles.csv:29` (GRNI,
  control `none`).
- `git grep` in `services/accounts-service/src/main/kotlin`: 0 hits for `sourceApproval` and `receivedValue`; four
  internal controllers; `manualJournalOnGrniRefusedOnceUsed` has no hit in `services/`.
- `PostingConfiguration.kt:25`, `:32` (`PostingClientsProperties`, `controlKinds`).
- `docs/api/accounts-approval-limits.md:29-31` (`BANK_OUT` with D; bills keep the two-person rule), `:167` (kind
  CHECK), `:333` (`ownerOwnAllowed`); `shared/approval-model/.../PolicyChecks.kt:29`;
  `user-service/.../V48__approval_stand_ins.sql:9-21`.
- S13's importer path is in code, not only in the contract: `application/port/outbound/payables/ApPaymentRepositories.kt:40`
  (`unallocatedAmount`), `:204` (`SUPPLIER_ADVANCES`), `SupplierAdvanceDeductionRepository.kt:11-13` (C-25).

## 3. The three lines for Jabran

| Line | Plain? | Recommendation sourced? | Fix |
|---|---|---|---|
| Decision 3, the Owner's last-resort release | Yes | Yes: J5 as decided (`inv-0-plan.md` §5 J5), T3 (BE `docs/security/critical-actions.md:10-11`), no dead ends (`docs/product/mastery-and-precision.md`) | F2 |
| Decision 4, the bill enterer | Yes | Yes: the default roles (`inv-0-plan.md` §3.4), rule 7 (BE `docs/security/standard-roles.md:49-53`) | F3 |
| Decision 20, goods in transit with PUR-13 | Yes | Partly: INV L9, S13 and §12 SE6, NO7 carry it; one stated fact is wrong | F1 |

**F1 (before Jabran; decision 20).** The line says goods are "shipped under terms that make them ours (Incoterms on
the order, PO16)" and "an importer often owns the goods once they are shipped". Incoterms do not decide ownership. The
ICC's own page says: "They don't cover when ownership (title) of the goods passes"
(`https://iccwbo.org/business-solutions/incoterms-rules/incoterms-2020/`, read 2026-12-17). They set where the risk
and the costs pass. When goods on the way count as our stock is an accounting rule (control of the goods), which is
already in §8 as not verified (A1, and the manual-accrual item).
- Replace the question's first sentence with: "An importer often carries the risk of the goods from the moment they
  are shipped, weeks before they arrive, and the supplier's invoice comes with the shipment."
- Replace "goods shipped under terms that make them ours (Incoterms on the order, PO16)" with "goods whose risk has
  passed to us under the order's delivery terms (PO16)", and add: "when such goods count as our stock is confirmed by
  the country accountant (ERP-Q1) before the slice is planned".
- Add the cost of (A) in one clause, as decision 17 does: PUR-13 gets larger, and Inventory adds an "on the way"
  stock place and receipt that the INV-0 contract must reserve (new Mac's side; GR12 says "needs PO16 and an
  in-transit receipt"). The GRNI invariant of S13 stays true, because the in-transit receipt is a posted receipt.
- Reword GR12 and §9.1 row L9 ("ours before arrival, by Incoterms") the same way, and add the ICC row to §12.

**F2 (before Jabran; decision 3).** Add "even when the Owner is the buyer": in a one-person company the Owner is the
buyer, and the line as written ("nobody but the buyer can release") leaves that case to be inferred. Add that "no one
else can" is read fresh and fails closed, as J5 and OJ-4 do (BE `docs/agents/own-journal-switch/decisions.md:21-22`).

**F3 (before Jabran; decision 4).** Write "the person who entered **or last changed** the bill". An inbound e-invoice
has no enterer; whoever edits its draft takes that place. Add one clause that there is no dead end: such a bill waits
for an approver under bills' two-person rule, where the Owner is the audited exception (rule 7, D-R8).

## 4. LOW tidy-ups (no re-check)

- **F4.** §7.3 decision 6: "a request that named no supplier carries none and is asked again only when it rises or
  changes" joins two rules. Write: "A request that named no supplier carries no approval to its order. A carried
  approval is asked again only when the order rises or changes (lead item 7)." The summary row for decision 6 in the
  "Decided by Jabran" table should carry "that named the supplier" too.
- **F5.** §13: the last row names `PURCHASE_REQUISITION` and `PURCHASE_ORDER` only; add `PURCHASE_RETURN`. §5.2 and
  §14 say RULES §10 "is being worded"; it is done (`docs/domain/RULES.md` §10, L-516). The PRINCIPLES 12 row should
  name both code pins (`ef98c813`, `98886f97`).
- **F6.** accounts-roadmap "Accounts prerequisites for Purchasing and Inventory": the table has no size, risk class
  or owner per slice, while every other roadmap row has them (my verdict §6 item 3 asked for "named, sized").
  ACC-PUR-API, ACC-SOURCE-APPROVAL and AL-SHARED are security and money; ACC-STOCK-LINES, ACC-CONTROL-KINDS,
  ACC-PUR-MATCH and ACC-D-LANDED are money. The sentence "INV-0 §4 files this work under ACC-STOCK-LINES and should
  point here" is stale since WS `3d3816e`.
- **F7.** The Pakistani importer gate (M9) lives only in §6.1. Add it to §14's lead list: a gate row beside INV-G1
  and INV-G2 in BE `docs/operations/hosting-and-go-live-requirements.md` when the scope is decided.

## 5. Not verified in this re-check

- The outside facts of §12 other than the ICC page (read by me earlier on 2026-12-17; unchanged by round 4).
- §10 and §11 of the scope (records of earlier rounds, untouched).
- The App citations (round 4 changed none).

Brief: unclear or missing — none.
