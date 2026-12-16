# Review 1: Purchase scope and INV-0 plan

Reviewer: fresh Opus seat (procure-to-pay, inventory accounting, multi-tenant security). Docs only; nothing edited
in the drafts, nothing committed.

Reviewed:
- **PUR** = `docs/drafts/purchase-scope.md` (769 lines, workspace `eb805f3`).
- **INV0** = `docs/agents/inventory/inv-0-plan.md` (337 lines, workspace `eb805f3`).

Fixed frame (not reopened): **INV** = `docs/drafts/items-inventory-scope.md` §10 decisions 1-25, the Fable settlement
`docs/agents/inv-scope/fable-settlement.md`, and `docs/domain/RULES.md`.

Code read only with `git show` / `git grep` on BE `origin/develop` `086a16b79` and App `origin/develop` `f8fcffc50`
(the heads both drafts name). **GK** marks my own general-knowledge statements; they go to the country accountant
(ERP-Q1) like the drafts' own GK lines.

## 1. Citation spot-check

Over 60 citations checked, weighted to the ones that drive decisions or risk. Nearly all are exact.

| Draft | Checked and correct | Wrong or misapplied |
|---|---|---|
| PUR | Catalogue `:15`, `:30-31`, `:199-204` (defaults and kinds as the §1 table says); V41 `:11-12`, `:127-130`, `:128` (GOODS_RECEIPT is BRANCH); ADR-018 `:24`, `:27-28`, `:30`, `:31-33`, `:41`, `:48-49`, `:53`, `:55`, `:57`, `:61`, `:78`, `:96`, `:98`, `:137`; C-7 `:265`, C-10 `:268`, C-11 `:269`, C-13 `:271`, C-15 `:273`, C-20 `:284`, C-22 `:286`, C-24 `:288`, C-25 `:289` (incl. "no tax on advances in NO/IS"), C-27 `:291`, C-28 `:292`, C-29 `:293`; AL `:33-34`, `:47`, `:48`, `:79-80`; standard-roles `:46-48`, `:49-52`, `:296`; docout `:160-161`, `:169-170`, `:174`, `:212`; ADR-022 `:7`, `:30`, `:122`, `:199-205`, `:220-221`, `:236-237`, `:259`, `:324`; packs `:250`, `:267`, `:279`, `:283`, `:461`, `:617`, `:647`, `:670`, `:1107` (code 81); `se-bas.csv:82` (2449), `:122` (2990), SE PPV 4968 (`se-bas.csv:175`); A4 `:140`; E `:69-70`, `:88`, `:265`; B `:439`; F-design `:47`; ADR-021 `:79`, `:101`; RULES `:121-128`, `:154-167`; large-customer-roadmap `:7`, `:11`; roadmap `:139`, `:147`, `:151`, `:207`; backlog `:242`; INV `:185-186`, `:240`, `:287`, `:323`, `:340`, `:458`, `:483`, `:634`, `:867`, `:888`, `:923`, `:975-978`, `:1046`, `:1063`; catalogue count 136 (84 / 30 / 19 / 3) and v1 per group recounted by script: exact | C `:236-237` is at `:234-235`; docout `:205` is the **outbound** BT-13 mapping, not inbound matching (finding P22) |
| INV0 | `Endpoints.kt:48-54` (features of the service's own module only; another module's code fails start-up); `EntitlementService.kt:528-531`, `:720`; App `EntitlementModels.kt:69`, `CompanyModulesTab.kt:1114`; `EntitlementCatalog.kt:30`, `:179-180`, `:183`; payroll `V7__payrollv2_foundation.sql:3-20`; `WarehouseService.kt:40-41`, `:36-50` (no branch status check), `:94-111`; `CreateWarehouseRequest.kt:16`, `UpdateWarehouseRequest.kt:10`, `WarehouseType.kt:3`; `MachinePostingController.kt:39`, `:61`, `:73`, `:86` (test client pinned); `MachinePostingService.kt:42`; `PostingConfiguration.kt:21-33`; `YearEnd.kt:51`, `:62-67`; `JournalPolicy.kt:37`; `money-invariants.sql:1-30` (accounts only, CONTROL_POSTED_OUTSIDE is AR/AP); `V31__c_payables.sql:616`, `:620-655` (GRNI line needs `source_line_id`, `received_value`, no account); `ApDocumentWrites.kt:118`; migration heads user V66, org V45, accounts V98; latest pack 2026.5; `risk-paths.txt:104`; `risk-check.sh:262-268`; `se-bas.csv:29`, `:158`; `account-roles.csv:14`, `:29`, `:39`, `:40`; no `tax_class` and no `linked_company_id` anywhere; ADR-036 is free | none found |

The INV-0 prerequisite table (§2) is careful and accurate. The problems below are about design and the questions, not
the facts.

## 2. Findings: Purchase scope (`docs/drafts/purchase-scope.md`)

### MAJOR

**P1 (MAJOR). Two new pack roles for one landed-cost account, and a posting row C refuses.**
- Where: PUR `:424-425`, `:432`, `:437-439`, `:457`, `:537-538`, decision 5 `:602-609`; against INV0 J3 `:305-312`.
- Evidence: PUR decision 5 creates `LANDED_COST_ACCRUAL` (Inventory credits it at receipt; the charge bill debits it).
  INV0 J3 creates `LANDED_COST_CLEARING` for the same job (the charge bill line debits it; Inventory credits it when it
  spreads). INV decision 20's note gives the credit side to the INV-0 contract. Two roles for one balance means two
  accounts, two close rows and two ageing reports for the same forwarder invoice. PUR's "charge bill without an
  accrual" row (`:439`) posts DR INVENTORY against "the charge bill's line", which C-6 refuses (`accounts-c.md:264`:
  INVENTORY not allowed on bill lines). §5.2 lists no new C bill-line kind for charge lines, although a person can't
  pick a protected control account (the GRNI precedent, `V31__c_payables.sql:620-655`). The invariant
  "LANDED_COST_ACCRUAL per receipt never debit" (`:537-538`) fails under J3: a charge bill with no estimate debits the
  account first, before Inventory spreads it. Reference practice (GK): SAP books planned delivery costs at goods
  receipt and the forwarder's invoice to **one** freight clearing account.
- Fix: one role (J3's name is fine), used both ways: estimate at receipt CR, unestimated charges DR first by the bill
  and spread by Inventory. Add the C-6 / C-27 amendment for a "landed-cost charge line" (linked to receipt lines,
  account picked by role) to §5.2. Restate the invariant as "the clearing balance per receipt equals the estimates not
  yet billed minus the charges billed but not yet spread". Put PUR decision 5 and INV0 J3 to Jabran as **one**
  question.

**P2 (MAJOR). A supplier invoice that arrives before the goods has no posting path, but decision 3 assumes one.**
- Where: decision 3 `:584-591` ("a late receipt ... closes the gap"); `:357`; invariants `:536-537`.
- Evidence: a GRNI bill line needs a receipt line and `received_value` (`V31__c_payables.sql:620-655`, C-27
  `accounts-c.md:291`). The approved scope's invariant is "GRNI cleared only against a posted receipt" (INV §9.1).
  So a stock bill line cannot post before the receipt, yet decision 3 says a bill for more than was received posts with
  a payment hold and releases itself when the late receipt arrives. That is the SAP pattern of invoice before goods
  receipt (GR/IR in debit), which our invariants forbid. It is common for importers: the supplier's invoice and
  shipping documents, often through a letter of credit, arrive weeks before the container (GK).
- Fix: add a numbered decision with the options in plain words: (a) a stock bill line waits as a draft (or a
  non-posted "awaiting receipt" state) until the receipt exists; (b) post the excess to GRNI as a debit, and change
  the invariant to "per order line" (SAP style); (c) goods in transit (GR12) moved into v1 for imports, so the goods
  are received at shipment by Incoterms. Recommend one; (a) keeps the approved invariants. Remove "a late receipt
  closes the gap" from decision 3 until it is decided.

**P3 (MAJOR). The price-variance account stops netting to zero when goods are returned after the bill.**
- Where: §5.1 row `:441`; S1 `:546`; S11 `:556`.
- Evidence: S1 moves the bill's price difference out of PPV into stock (on hand) and COGS (sold). On a return after
  the bill, C-10 credits GRNI at the **received** unit value and credits PPV "for the rest" (`accounts-c.md:268`).
  The §5.1 row has Inventory post only DR GRNI / CR INVENTORY. After the S1 correction the layer's cost is the bill
  price, so either Inventory credits stock at the received value and leaves the S1 correction stranded in stock, or it
  credits at the corrected cost and GRNI no longer nets. Either way PPV keeps C's credit, so S1's "PPV nets to zero"
  is false for every return after a bill. S11's "at the receipt's cost" does not say which cost (received or corrected).
- Fix: define the return-after-bill posting: Inventory DR GRNI (received value) and DR PPV (the S1 correction on the
  returned quantity) / CR INVENTORY (corrected layer cost). Then C's PPV credit is offset. Add the worked numbers
  (receipt 100 at 10, bill at 11, 40 sold, return 20) to the plan step, and an invariant "PPV per receipt line nets
  to zero for FIFO and average items".

**P4 (MAJOR). Companies with stock valuation off are missing from the posting table.**
- Where: §5.1 `:418-446`; decision 2 `:575-582`.
- Evidence: INV decision 6 (approved) lets a company turn valuation off: no IV journals, purchases stay costs, one
  period-end "stock value change" journal. Under that setting the goods receipt posts nothing, so there is no GRNI
  credit, and a C-27 bill line (DR GRNI `receivedValue`) would leave GRNI in debit. §5.1 has no row for this case.
  Decision 2 accrues received-not-billed only for **non-stock** lines, so a valuation-off company's stock received in
  March and billed in April is missing from March's costs and liabilities. This is the small-company setup the
  approved scope built the switch for.
- Fix: add a §5.1 block for valuation off. Receipt: nothing posts. Bill: an ordinary expense line on
  `PURCHASES_DEFAULT` (not the GRNI line kind). Period end: received-not-billed stock lines join the decision 2
  accrual. S1 and decision 5 do not apply. State that the receipt still records quantity and cost (INV decision 6
  change).

**P5 (MAJOR). Decision 4 is unclear against C-28, which is already approved, and the touchless path lacks a check.**
- Where: decision 4 `:593-600`; §5.2 `:456`; MT7 `:210`; §3 `:358`.
- Evidence: C-28 (Jabran 2026-10-09, `accounts-c.md:292`; ADR-018 `:67`) already lets a **Purchasing-created** bill
  post with no Accounts approver when the order or receipt had two people. It has no switch and no amount cap.
  Decision 4 recommends "a company setting, off by default ... up to an amount the company sets". Jabran cannot tell
  whether this (i) narrows C-28 for MT1 bills, which reopens an approved rule, or (ii) extends the C-28 path only to
  bills typed in Accounts and to e-invoices (MT2, MT8). On security: under (ii) an inbound e-invoice matched two-way
  (MT3, services) to an open order would post and become payable with nobody on the Accounts side and no receipt. The
  two people "behind" it approved the order, not the invoice.
- Fix: say plainly that C-28 stays as it is for bills Purchasing creates from a receipt. Ask only about bills typed
  in Accounts and e-invoices. Recommend touchless posting only for **three-way** matches (a receipt, or a service
  confirmation by someone other than the buyer), within tolerance, below the company's amount.

**P6 (MAJOR). Inventory's Receipt cannot check PURCHASING's entitlement, which decision 1 and §4 rely on.**
- Where: decision 1 `:564-573` (non-stock and service lines on Inventory's Receipt, "reachable with PURCHASING
  alone"); §4 entitlement `:409-414`; LG2 `:295`; GR3 `:187`.
- Evidence: `@ServiceEndpoint` checks the service's single `module-code`, and "another module's" feature code fails
  start-up (`shared/neoerp-security/.../authz/Endpoints.kt:48-54`). INV0's fix adds `anyModule` for item endpoints
  only, keeps "features ... of the service's own module", and keeps stock endpoints on INVENTORY alone (INV0
  `:130-134`). So inventory-service can enforce neither `PURCHASING.GOODS_RECEIPT` (a BRANCH feature,
  `EntitlementCatalog.kt:202`, V41 `:128`) nor a PURCHASING-only company receiving a service line. The approved rule
  "stock features need INVENTORY" (INV decision 1) also makes a "Receipt" for a company without INVENTORY a new rule,
  not a restatement.
- Fix: decide where non-stock and service receipts live, and say it in decision 1. Either (a) purchasing-service
  holds a small "service confirmation" (SAP calls it a service entry sheet, GK) and only stock lines use Inventory's
  Receipt; or (b) INV-0b's library change also lets an endpoint name features of another module, with a security
  review. Tell the INV-0 lead before INV-0b is built (see I3).

**P7 (MAJOR). Group purchase agreements cross the company boundary with suppliers and prices, which the planned
ADR excludes.**
- Where: decision 12 `:648-653`; §4 `:381-385`; AG3 `:175`; §6.1 `:504`.
- Evidence: PUR says "the cross-company scope ADR from INV-0 covers it". INV0's outline for that ADR (ADR-036) says
  what may cross is "item master data and category tree only; never stock, cost, values, journals or parties" (INV0
  `:224`). A group agreement names a supplier, which is a party, and carries prices, which are values. ADR-018 says no
  sharing of parties across companies in v1 (`ADR-018:48`) and that any cross-company view needs its own audited
  capability (`:96`). Each company has its own supplier record for the same firm, so the agreement must map to each
  company's supplier, for example by normalised tax id.
- Fix: state in decision 12 that the agreement needs its own section in ADR-036 (what crosses, how each member
  company's supplier is resolved, who sees the prices, audit). Gate PUR-10 AG3 on that section, not on the
  item-catalogue ADR as drafted.

**P8 (MAJOR). The build order loosens approved INV decision 20 without saying so.**
- Where: decision 20 `:696-698`; §6.1 `:494`; RQ3 `:129`; GR7 `:191`.
- Evidence: INV decision 20 (approved) is "build Inventory INV-0 to INV-8 first ..., then Purchase v1 and Sales v1",
  and decision 14 puts INV-9 inside that round (INV `:1046-1049`, `:147`). PUR says "after Inventory INV-0 to INV-3
  at least", which lets Purchase start earlier. Two v1 rows also need later Inventory slices: RQ3 needs reorder
  suggestions (INV-7) and GR7 needs batches (INV-9).
- Fix: write "after Inventory's first build round (INV-0 to INV-9), as approved". If an earlier start after INV-3 is
  wanted, ask it openly as a change to INV decision 20, and mark RQ3 and GR7 as waiting for INV-7 and INV-9.

### MINOR

**P9 (MINOR). S9 states the old Owner rule.**
- Where: S9 `:554`; decision 8 `:631`.
- Evidence: the own-journal switch 4.11 (merged 2026-11-28, `PROJECT-STATE.md:35`) says the Owner may not decide
  their own items while another approver exists. INV0 G8 applies it (`:76`). PUR S9 says "the Owner may, logged".
- Fix: S9 cites 4.11, as INV0 G8 does.

**P10 (MINOR). Some questions are already settled by approved decisions or standards.**
- Where: decisions 6 `:611-616`, 14 `:659-662`, 15 `:664-670`, 22 `:706-709`.
- Evidence and fix:
  - **Decision 6:** IAS 21 already settles it: GRNI is a monetary liability, so rate changes go to profit or loss
    and stock stays at the transaction-date rate (GK). Move it to §7.1, marked for the accountant (ERP-Q1).
  - **Decision 14:** "not shown as available until built" is already settled by the released flag Jabran approved
    on 2026-11-15 (INV0 `:19-25`; `EntitlementService.kt:528-531`). Only the rename and the default are open.
  - **Decision 15:** its "always enforced" half is S9 / standard-roles rule 7. Only the warn-or-refuse settings
    remain for Jabran.
  - **Decision 22:** follows INV decision 18 as the Fable settlement settled it (a value code, and the backend
    leaves the values out), plus the rule that large-customer features are off by default
    (`large-customer-roadmap.md:11`). Settle it in §7.1.

**P11 (MINOR). Labels wrong by the draft's own definition.**
- Where: `:561-562`.
- Evidence: "Critical" includes money and rights. Decision 9 (re-approval of changed orders) is about approvals and
  money; decision 11 (over-delivery tolerance) is money; decision 22 (who sees prices) is rights. All three are
  labelled non-critical.
- Fix: relabel them critical, or settle 22 (P10).

**P12 (MINOR). A change to an approved scope row is left in §9.2 rather than asked.**
- Where: `:761-763`.
- Evidence: INV §3.9 S2 (approved) offers "auto-receipt from a matching e-invoice or ASN". PUR turns it into a draft
  receipt only and asks Jabran only "if he meant" otherwise. Jabran reads §7, not §9.2.
- Fix: make it a numbered decision. The reason is sound: a receipt records a physical delivery (GK practice).

**P13 (MINOR). ADR-018 would be amended twice.**
- Where: decision 1 `:564-573`; §6.1 `:495`.
- Evidence: INV0 writes the ADR-018 amendment in INV-0e (INV0 `:235-239`) and leaves `ADR-018:30` ("goods receipt:
  Purchasing") as it is. PUR decision 1 then needs a second amendment of the same table.
- Fix: ask decision 1 now and fold its text into INV-0e's single amendment (see I7).

**P14 (MINOR). There are two codes for one receipt, and a gap in the separation of duties.**
- Where: §4 rights `:399-404`; decision 15 `:664-670`.
- Evidence:
  - PUR proposes its own code for "receipt against an order". INV0 has `INVENTORY.RECEIPT.CREATE` for the same
    Receipt document (INV0 `:164`). Decision 15's "receiver is not the buyer" needs one receiver identity on one
    document.
  - The chain leaves out who **creates the supplier**. A buyer with quick add (SM9 needs `ACCOUNTS.SUPPLIER.CREATE`,
    `ADR-018:90`) can create a supplier and then order from it. This is the classic fake-supplier path (GK).
- Fix: one code on Inventory's Receipt, with an order-link check in the contract. Add "supplier creator" to the
  chain and to RP12.

**P15 (MINOR). Billing more than was received flows into stock cost.**
- Where: `:536-537`; decision 3 `:584-591`; S1 `:546`.
- Evidence: C-27 posts `net − receivedValue` to PPV (`accounts-c.md:291`), and S1 then moves PPV into stock and COGS.
  So a bill for 105 units when 100 were received, accepted within a quantity tolerance, puts 5 units that nobody
  received into stock cost.
- Fix: a quantity difference is never price variance. Excess billed quantity stays on hold (or is debited back);
  only a unit-price difference goes through S1.

**P16 (MINOR). Non-deductible input VAT on stock lines is not placed.**
- Where: §5.1 `:434-435`.
- Evidence: C-21 adds non-deductible tax to the line's cost account (`accounts-c.md:285`), but a GRNI line has no
  account (C-9 `:267`; `V31` check). The text does not say whether the tax lands in PPV and then in stock through S1,
  or somewhere else. IAS 2 includes non-recoverable taxes in the cost of purchase (GK).
- Fix: state the rule: non-deductible tax on a stock line goes to stock cost, through the S1 correction, with its own
  journal tag.

**P17 (MINOR). Pakistani import taxes and charges without a supplier bill.**
- Where: `:353`; §8 `:713-715`.
- Evidence:
  - "Income tax at import is a tax credit, not stock cost" is stated as fact. For commercial importers the s.148
    withholding is a minimum tax, not fully adjustable (GK). The value-addition sales tax at import also needs the
    same check (GK).
  - Duty and taxes are paid on the goods declaration by bank payment (PSID), not through a supplier bill (GK), so
    neither the decision 5 accrual nor J3's clearing has a C bill to clear it.
- Fix: mark the sentence GK and "depends on the importer type". Add a row for charges paid without a supplier bill (a
  bank or tax-account payment linked to the shipment), owned with Accounts D.

**P18 (MINOR). Decision 7's stock-line commitment cannot meet a budget actual.**
- Where: `:618-625`.
- Evidence: ADR-022 stage 2 consumes when a **bill** carrying the source reference posts (`ADR-022:205`). Its
  available amount is budget minus ledger actuals on the budgeted account (`:192`). Decision 7 consumes at the goods
  receipt's IV journal, which posts to INVENTORY. So a "purchase plan" budget on a cost account sees its commitment
  vanish with no actual. The stage 2 text does not cover machine journals.
- Fix: name the account the stock purchase plan lives on and which postings count as its actuals, as an input to the
  ADR-022 stage 2 acceptance. It stays behind that gate and off by default.

**P19 (MINOR). Features a large Nordic or Pakistani customer expects are missing.**
- Where: §2.12 `:296-298`; §2.11.
- Evidence and fix:
  - **Nordic attest flow** for supplier invoices without an order: routing to the cost-centre or project owner
    before the Accounts approval. It is the main P2P control in Visma, Tripletex and Fortnox (GK). AL keeps bills on
    the two-person rule (`accounts-approval-limits.md:30-31`) and LG4 is "Later". Add a row (With Accounts, or v1)
    so it is not silently left out.
  - **Pakistan Annex-H1 stock statement** for commercial importers (Fable flag 8): it needs import and purchase data
    from Purchase. Add a cross-module row.
  - **Charges paid without a supplier bill:** see P17.

**P20 (MINOR). Slice coverage and risk labels.**
- Where: §6.2 `:511-529`.
- Evidence:
  - Six v1 rows have no slice: PO24, IX10, IX11, LG2, LG6, LG7. Cross-cutting is fine, but it should be said.
  - "PO1-PO17" in PUR-3 includes PO15, which is Later.
  - GR7 in PUR-4 needs INV-9 (see P8).
  - PUR-1 creates suppliers in Accounts (SM9) and PUR-12 hides prices by right (decision 22). Under the workflow risk
    switch both touch permissions, but both are marked "normal".
- Fix: assign or mark the six rows, correct the range, and raise PUR-1 and PUR-12 to security.

**P21 (MINOR). The kind of the new features and the timing of the PURCHASING flip are not asked.**
- Where: `:409-412`; `:507`.
- Evidence: INV0 J1 asks Jabran whether its new rows are included or add-ons (a pricing call) and when INVENTORY
  becomes something an agreement can include. PUR adds `GROUP_PURCHASE_AGREEMENTS` and `IMPORT_SHIPMENTS` with no
  kind, and lists the PURCHASING flip with no timing.
- Fix: ask both questions, or state that they follow Jabran's answer to J1.

### NIT

**P22 (NIT). Two citations.**
- Where: `:66-67`; MT8 `:211`.
- Evidence: the C quote is at `accounts-c.md:234-235`, not `:236-237`. `accounts-docout.md:205` is the mapping for
  invoices we send. Inbound draft bills do not capture BT-13 (`:212`); the §5.2 row is the real dependency.
- Fix: correct both citations.

**P23 (NIT). Decision 2 gives the wrong reason against option (a).**
- Where: `:579-581`.
- Evidence: option (a) would post to an accrual account, not GRNI. The real cost of (a) is that Purchasing becomes a
  posting machine client. No PURCHASING source module exists (`MachinePostingService.kt:39-51`), and §5.1 says
  Purchase posts no journal.
- Fix: replace the reason.

**P24 (NIT). One close row is a duplicate.**
- Where: `:458`.
- Evidence: "Receipts not billed for more than N days" repeats INV §8.7's "GRNI older than N days".
- Fix: use one row with one owner.

## 3. Findings: INV-0 plan (`docs/agents/inventory/inv-0-plan.md`)

### MAJOR

**I1 (MAJOR). J3 fixes a landed-cost role that the Purchase scope contradicts, and it misses charges with no bill.**
- Where: J3 `:305-312`; PACK-INV `:52`.
- Evidence: see P1. J3 asks Jabran for `LANDED_COST_CLEARING` now, while the Purchase draft, written the same day,
  proposes `LANDED_COST_ACCRUAL` for the same account. Asked apart, Jabran could approve two roles. J3 also assumes
  every charge arrives as a C bill. Pakistani duty paid on the goods declaration, and Swedish duty through the tax
  account, do not (GK, P17).
- Fix: one question shared with PUR decision 5: one clearing role, used by the estimate at receipt and by charge
  bills. Add the "charge paid by bank or tax account, linked to receipts" path as a named later step with Accounts D,
  so the role's description covers it.

**I2 (MAJOR). J4's table and the settings defaults let one person change stock value.**
- Where: code table `:155-170`; `company_settings` defaults `:109`; J4 `:313-319`.
- Evidence:
  - `INVENTORY.REVALUATION.CREATE` (write-down, revaluation) has no approve code, so one Accountant or Inventory
    Manager posts a stock value change alone.
  - `INVENTORY.MOVE.CREATE` (manual goods out, internal use, which posts to an expense) is given to Stock Clerk and
    Location Manager with no approval.
  - The settings defaults set the **count** auto-post limit to 0 (Fable), but give no default for the adjustment
    approval limit that INV §4.5 requires ("approval above a company value limit").
  - Decision 22 refuses manual journals on stock accounts and routes every correction through these documents. Manual
    journals need two people (standard-roles D-R8, `standard-roles.md:368`; rule 7). So as drafted, stock is the one
    place where one person can move value. That is the shrinkage-hiding path Fable closed for counts.
- Fix: add `INVENTORY.REVALUATION.APPROVE` (or route write-downs and revaluations through the adjustment approval).
  Put adjustment, write-down and manual goods-out approval limits in `company_settings`, each defaulting to 0, with
  the counter rule and the 4.11 Owner rule. This is settled by D-R8 and the Fable reasoning, so it needs no new
  decision; J4 then shows the corrected table.

**I3 (MAJOR). INV-0b's library change does not serve the Receipt that Purchase will use.**
- Where: §3.3 `:130-137`; G1 `:69`.
- Evidence: see P6. The plan builds `anyModule` for item endpoints only and keeps features of the service's own
  module. The Purchase scope expects the Receipt to be reached with PURCHASING alone for service lines, and its
  `GOODS_RECEIPT` feature is a PURCHASING BRANCH feature (`EntitlementCatalog.kt:202`). If INV-0b ships as planned,
  the shared library (a risk path) is changed twice.
- Fix: before INV-0b is built, the INV-0 lead and the Purchase drafter settle P6's choice. If option (b) wins, INV-0b
  also covers "a feature of another module" with the same fresh entitlement read and a security-seat review.

### MINOR

**I4 (MINOR). The ADR-036 outline excludes what the Purchase scope needs.**
- Where: `:221-233`, item 2.
- Evidence: "never ... values ... or parties" blocks group purchase agreements (P7).
- Fix: list "group purchase agreements (Purchase decision 12)" under item 9's open questions, so the ADR decides it
  instead of excluding it silently.

**I5 (MINOR). J4's table cannot be approved as written.**
- Where: `:155-170`.
- Evidence:
  - `INVENTORY.SETTINGS.UPDATE` for the Inventory Manager covers money settings: valuation method, the valuation
    switch, negative stock and the auto-post limit.
  - `INVENTORY.CATEGORY.*` sets the category default posting accounts (INV decision 2) with no Finance right.
  - The "Finance Manager / Accountant" column merges two roles that standard-roles keeps apart (Accountant drafts,
    Finance Manager approves, `standard-roles.md:300`). Cells such as "— / ✓" can be read per code or per role.
- Fix: split the money settings and the category account mapping into codes that Finance Manager holds by default,
  and give each role its own column.

**I6 (MINOR). The contract should reserve Purchase's receipt fields and reversal events now.**
- Where: §3.6 events `:199-214`.
- Evidence: the Purchase scope needs on each Receipt line an order-line id, expected unit cost and charges, delivery
  note, gate pass and receiver (PUR `:189`, `:485`). It also needs receipt reversal before the bill (GR6). The events
  table has `inventory.receipt.posted` but no reversed event, which C needs to refuse a bill on a reversed receipt
  line.
- Fix: name these fields (nullable) and `inventory.receipt.reversed` / `inventory.delivery.reversed` in the INV-0
  contract, so INV-3 is not reworked when Purchase lands.

**I7 (MINOR). The ADR-018 amendment should carry Purchase decision 1.**
- Where: `:235-239`.
- Evidence: see P13.
- Fix: if Jabran answers PUR decision 1 before INV-0e, write one amendment covering both.

### NIT

**I8 (NIT). Defaults and one test.**
- Where: `:109`; `:113`.
- Evidence and fix:
  - The default "method FIFO" is right for the Nordics (INV decision 5). For Pakistan the choice is kept under IAS 2,
    so take the default from the country pack.
  - The settings read with `*MODULE` can only be proven "module on" with a test fixture until J1 flips INVENTORY.
    Say so in the done row.

## 4. Plain English

Most questions can be decided from the text: each has options, a recommendation, a reason and reference systems.
Three cannot be decided as written:
- **PUR decision 4:** it is unclear whether it changes C-28 (P5).
- **INV0 J3:** it competes with PUR decision 5 (I1).
- **INV0 J4:** the merged role column (I5).

PUR decision 7 is dense. One sentence on "stock purchases are not budgeted as costs, so the commitment ends when the
goods arrive" before the mechanism would help.

## 5. Counts

| File | MAJOR | MINOR | NIT |
|---|---|---|---|
| `docs/drafts/purchase-scope.md` | 8 (P1-P8) | 13 (P9-P21) | 3 (P22-P24) |
| `docs/agents/inventory/inv-0-plan.md` | 3 (I1-I3) | 4 (I4-I7) | 1 (I8) |

## 6. Verdicts

- `docs/drafts/purchase-scope.md`: **FIX FIRST.** P1-P8 change postings, approvals, the company boundary or approved
  scope. Each fix is a text change. The catalogue, country table and citations are good.
- `docs/agents/inventory/inv-0-plan.md`: **FIX FIRST.** The prerequisite re-check is accurate and ready. J3 must be
  merged with PUR decision 5 (I1), J4's table needs the approval codes and limits (I2, I5), and INV-0b's scope needs
  the Purchase receipt answer (I3) before J1-J4 go to Jabran.

Brief: unclear or missing: none.
