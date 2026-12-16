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

## 7. Re-check of round 2 (workspace `5a0638b`)

Read: PUR §1-§10 (1003 lines) and INV0 §1-§7 (475 lines) at `5a0638b`. Code read only, BE `origin/develop`
`086a16b79`.

### 7.1 New citations spot-checked

All correct:
- `Endpoints.kt:123-137` (`@InternalEndpoint`: scope and pinned client only, no module check);
- `EntitlementCatalog.kt:176-178`, `:202`;
- `V31__c_payables.sql:598` (line kinds `NORMAL`, `ADVANCE_DEDUCTION`, `GRNI`) and `:644-648` (GRNI check);
- `V48__approval_stand_ins.sql:9-21` (`iam.approval_kinds`; `kind` is up to 40 characters, so `INVENTORY_REVALUATION`
  and `PURCHASE_REQUISITION` fit);
- `MachinePostingService.kt:36-52` (no PURCHASING source module);
- `accounts-approval-limits.md:27-31`, `:43` (L-2), `:49` (L-8), `:132` (`APPROVAL_LIMIT.CONFIRM`), `:333`
  (`ownerOwnAllowed`);
- `own-journal-switch/decisions.md:21-22` (OJ-1, OJ-4 fail closed);
- `accounts-c.md:234-235`, `:263`;
- INV `:357` (X8), `:834`, `:907`, `:972`, `:1009`, `:1036`, `:1059`.

The catalogue was recounted by script: 84 / 30 / 22 / 3 = 139, as §2.13 says.

The worked numbers for a return after the bill (PUR §5.1) were recomputed and are correct: GRNI 0, PPV 0, stock 440
(40 × 11), COGS 440, AP 880. The landed-cost charge spread nets the clearing role to zero both with and without an
estimate.

### 7.2 Status of every finding

| # | Status | Evidence |
|---|---|---|
| P1 | CLOSED | One role `LANDED_COST_CLEARING` (PUR `:465-467`, §5.1 rows, S14). New C line kind `LANDED_COST` (§5.2). The invariant is restated per receipt, and each part is never negative (§6.2). Asked once, in J3. |
| P2 | CLOSED | S13: a stock bill line waits as a draft "awaiting receipt", settled from the approved invariant (INV `:834`). "A late receipt closes the gap" is removed (decision 3). There is a close row for these bills, and goods in transit stays Later as Inventory placed it. |
| P3 | CLOSED | Return-after-bill rows and worked numbers (§5.1), S16, S11, and the PPV invariant (§6.2). |
| P4 | CLOSED | Valuation-off block (§5.1), S17; decision 2 now covers valuation-off stock lines; the bill line's kind follows the receipt line it clears. |
| P5 | CLOSED | S22 keeps C-28 as approved. Decision 4 now covers only bills typed in Accounts and e-invoices, three-way matches only, and says it changes `accounts-docout.md:174`. |
| P6 | CLOSED | S23: each service checks only its own module; stock lines go on Inventory's Receipt; purchasing-service checks the order link; non-stock and service lines are confirmed in purchasing-service. See 7.4 for what is still missing. |
| P7 | CLOSED | §4 states it is a boundary change. Decision 10 gives options (a) and (b) with the trade-off. ADR-036 item 9 lists it as its own section, and PUR-10 AG3 is gated on that section. |
| P8 | CLOSED | S19, §6.1 and §9.2: "after INV-0 to INV-9", so RQ3 and GR7 no longer wait. |
| P9 | CLOSED | S9 cites the `ownerOwnAllowed` flag and the fail-closed read. |
| P10 | CLOSED | S15 (IAS 21), S21 (released flag), S9 plus a smaller decision 13, and S20. |
| P11 | CLOSED | Decisions 7 and 9 are now critical; the old decision 22 is now S20. |
| P12 | CLOSED | Now decision 19. |
| P13 | CLOSED | Decision 1 is folded into INV-0e's single amendment, with a marked placeholder if Jabran answers later (INV0 §3.6). |
| P14 | CLOSED | One code, `INVENTORY.RECEIPT.CREATE`; the supplier creator is added to the chain, to RP12 and to decision 13. |
| P15 | CLOSED | S13: a quantity difference is never price variance (also MT5, MT6, §5.2). |
| P16 | CLOSED, with a note | S18 and the §5.2 row. Note N2: this is a schema change, not only "wording". |
| P17 | CLOSED | The PK row in §3 (`:373`) says "depends on the importer type" and is marked GK; MN11 is added (With Accounts D); §8 lists the open points. |
| P18 | CLOSED | Decision 5 has a one-sentence lead-in and names the plan account and its actuals as input to ADR-022 stage 2. |
| P19 | CLOSED | LG8 (attest flow, `:318`), IX13 (Annex-H1, `:305`), MN11 (`:261`). |
| P20 | CLOSED | §6.2: the six rows are placed, PO15 is out of PUR-3, and PUR-1 and PUR-12 are now security. |
| P21 | CLOSED | §4 and §6.1 follow INV0 J1; PURCHASING flips when PUR-1 merges. |
| P22 | CLOSED | `:82` cites `C:234-235`; MT8 cites docout `:212`. |
| P23 | CLOSED | Decision 2's new reason is correct (no PURCHASING source module, verified). |
| P24 | CLOSED | The duplicate close row is removed; Inventory's GRNI row owns it. |
| I1 | CLOSED | J3 is one question, covering estimates, charge bills and charges paid without a bill (Accounts D `BANK_OUT`, `accounts-approval-limits.md:29-30`). It names the C line kind and the invariant. |
| I2 | CLOSED | G9; `company_settings` limits all default to 0 (`:109`); approve codes for move, adjustment, revaluation and count. Raising a limit needs a second person (propose and confirm), and the deciders read fails closed. |
| I3 | CLOSED | §3.3: the library changes once (modules only); the Receipt is stock-only; the order link goes inventory-service → purchasing-service through `@InternalEndpoint`. |
| I4 | CLOSED | ADR-036 item 9 lists group purchase agreements; item 2 is not widened. |
| I5 | CLOSED | One column per role; `VALUATION_SETTINGS.UPDATE` and `CATEGORY_ACCOUNTS.UPDATE` go to the Finance Manager. |
| I6 | CLOSED | Reserved Receipt and Delivery line fields; `inventory.receipt.reversed`, `inventory.delivery.reversed` and `inventory.landed_cost.spread` events. |
| I7 | CLOSED | One amendment, with a placeholder if needed. |
| I8 | CLOSED | Valuation method default taken from the country pack; the done row names the test fixture. |

### 7.3 Settled items S13-S23

Each one is settled by an approved decision, a contract Jabran approved, the law, or our rules. None needs Jabran:

| Item | Settled by |
|---|---|
| S13 | INV invariant `:834` and decision 8 (b) |
| S14 | INV decision 9 already says "Purchase later adds expected charges on orders and accrued landed costs". The role is asked in J3. |
| S15 | IAS 21, marked GK for ERP-Q1 |
| S16 | C-10 and S1 |
| S17 | INV decision 6 |
| S18 | IAS 2 (GK) and C-21 |
| S19 | INV decisions 14 and 20 |
| S20 | INV decision 18 / Fable pattern |
| S21 | The released flag, 2026-11-15 |
| S22 | C-28 |
| S23 | INV decision 1, `Endpoints.kt` and ADR-018 §5. ADR-016 has no rule that each new internal scope needs Jabran, so the new purchasing internal scope is contract work for PUR-0 (security seat). |

One choice inside S16 is minor and acceptable: the landed-cost share of returned units goes to
`INVENTORY_ADJUSTMENT` (see N3).

### 7.4 The joint receipt answer

The design is sound:
- The library changes once.
- Each service enforces only its own module and features.
- The order link uses the ADR-018 §5 pattern.
- A PURCHASING-only company never needs INVENTORY.
- One receipt code serves both paths.
- The hold design is honestly left to the PUR-4 plan with the security seat (PUR §8).

`@InternalEndpoint` checks only the scope and the client (`Endpoints.kt:123-137`), not the entitlement. So
purchasing-service itself must do the checks listed in N1, and the text does not yet say so (MINOR).

### 7.5 New findings

**N1 (MINOR). S23 leaves four rules unstated.**
- Where: PUR S23 and `:556-566`; INV0 §3.3 `:144-154`.
- Fix: state these in PUR-0's contract and in the INV0 §3.3 text:
  - (a) purchasing-service binds the company from the call and refuses an order line of another company; add a row
    to `cross-company-cases.txt`.
  - (b) It checks that the receiving person is an active member, as ADR-018 `:90` requires ("the person still
    counts").
  - (c) When purchasing-service cannot answer, the order-linked receipt is refused and retried with the same key
    (fail closed), and nothing posts.
  - (d) A hold whose receipt never posts expires or is released (PUR-4 plan, already listed in §8).

**N2 (MINOR). S15 and S18 need a migration, not only wording.**
- Where: PUR §5.2, rows "C-27 split" and "C-21 on a GRNI line".
- Evidence: `ck_ap_document_lines_grni` fixes `price_variance = net - received_value` (`V31__c_payables.sql:644-648`).
  Adding non-deductible tax to the PPV line (S18), or splitting off an exchange difference (S15), breaks that check.
- Fix: name the new C migration in ACC-STOCK-LINES (S18) and with 5.9 (S15), and mark both rows "C amendment +
  migration".

**N3 (NIT). The account for freight on returned units.**
- Where: S16 and the §5.1 return row.
- Evidence: freight on returned units goes to `INVENTORY_ADJUSTMENT`, which is the shrinkage account. Expensing it is
  right under IAS 2 (GK), but shrinkage reports would then include freight.
- Fix: let the charge type name its expense account, with `INVENTORY_ADJUSTMENT` as the fallback.

**N4 (NIT). Blind counting sits with operational settings.**
- Where: INV0 §3.4, row `INVENTORY.SETTINGS.UPDATE`.
- Evidence: blind counting is a fraud control (INV decision 15), but the Inventory Manager can switch it off as an
  "operational" setting.
- Fix: move it under `VALUATION_SETTINGS.UPDATE` (Finance Manager), or audit the change and report it.

### 7.6 Can each final decision be answered from the text alone?

- **Purchase 1-19** (PUR `:974-1003`, full text in §7.2): yes. Each has one question, a recommendation, a reason and
  reference systems. Decision 10 sets out options (a) and (b) with the trade-off. Decision 4 now says plainly that
  C-28 is unchanged. Decision 5 is still the densest, but its one-sentence lead-in is enough.
- **INV J1-J4** (INV0 `:350-422`, list at `:468-475`): yes. J1 says it also decides Purchasing's flip and the kind
  of the new rows. J3 is a single question with its alternatives. J4 now has one column per role and states what is
  settled (G9).

### 7.7 Counts and verdicts

All 32 findings are CLOSED (P1-P24, I1-I8). New findings: 2 MINOR (N1, N2) and 2 NIT (N3, N4). None changes a
question Jabran is asked; they can be fixed in PUR-0's and INV-0's contract steps.

- `docs/drafts/purchase-scope.md`: **READY FOR JABRAN**. N1 and N2 should be fixed in the text before PUR-0, and N3
  when convenient.
- `docs/agents/inventory/inv-0-plan.md`: **READY FOR JABRAN**. N1 (its §3.3 part) and N4 should be fixed in the
  INV-0 contract.

Brief: unclear or missing: none.
