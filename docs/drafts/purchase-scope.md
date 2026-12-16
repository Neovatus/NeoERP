# Purchase scope (draft for Jabran)

Progress notes:
- 2026-12-16 (1): sources read: Inventory scope and its settlement, ADR-018, Accounts C, approval limits, ADR-021 to
  ADR-024, the Org catalogue, the roadmaps and the backlog. Writing §1 to §5.
- 2026-12-16 (2): catalogue, country table, journals, slices and decisions written. Not-verified list done. Ready for
  one fresh review. Citations spot-checked against the files; catalogue counted by script (136 rows).

Status: **draft, not decided.** Asked by the lead (`docs/inbox/leads.md:4736`, `:4747`): a Purchase scope that fits
the approved Items and Inventory scope, with decisions for Jabran. Docs only; nothing built.

Model: the approved Inventory scope `docs/drafts/items-inventory-scope.md` (decided by Jabran 2026-11-21, §10) and
its settlement `docs/agents/inv-scope/fable-settlement.md`. Those decisions are **not reopened** here. In particular:
Inventory owns the Receipt document and Purchase's goods receipt builds on it (Inventory decision 8,
`items-inventory-scope.md:923`); expected and accrued landed costs belong to Purchase (Inventory decision 9,
`items-inventory-scope.md:975`); the Purchase boundary in Inventory §2.8 (`items-inventory-scope.md:185-186`) and
every "With Purchase" row in Inventory §3 and §5 are Purchase's to define (this draft does so in §9).

Short names: **BE** = `NeoERP-BackEnd` on `origin/develop` `086a16b79`; **App** = `NeoERP-App` on `origin/develop`
`f8fcffc50`; **WS** = this workspace. **INV** = `WS/docs/drafts/items-inventory-scope.md`. **C** =
`BE/docs/api/accounts-c.md`. **AL** = `BE/docs/api/accounts-approval-limits.md`. **roadmap:N** =
`WS/docs/drafts/accounts-roadmap.md` line N. **backlog:N** = `WS/docs/backlog.md` line N. **packs** =
`BE/docs/api/accounts-packs-2026-2.md`. **Catalogue** =
`BE/shared/entitlement-catalog/src/main/kotlin/com/neovatus/entitlement/catalog/EntitlementCatalog.kt`. **V41** =
`BE/services/org-service/src/main/resources/db/migration/V41__fe_upgrade_entitlement_rows.sql`.

**GK** marks a country, law or practice statement from general knowledge, not from a repo source. The country
accountant gate (ERP-Q1, roadmap:228) must check every GK line before it drives a build.

**Phase words** (as `docs/agents/design-brief-common.md` "Words for releases" defines them):
**v1** = the proposed first build round of Purchase, PUR-0 to PUR-13 (§6). It is a proposal, not a release decision;
release contents are decided in ROADMAP-P. **Later** = a named later Purchase slice. **With X** = arrives with
module X, which owns it. **Not planned** = on no roadmap; the reason says when to revisit.

## 1. What this module is and where it stands

- **Purchasing is its own commercial module** in the catalogue: `PURCHASING`, "Purchase orders, goods receipt,
  approvals, and supplier records", `implemented = false`, off by default (Catalogue:31). So no agreement may include
  it yet. It was split out of Inventory; the old `INVENTORY.PURCHASING` feature is gone (Catalogue:15; V41:11-12).
- **Four features are catalogued** (Catalogue:199-204; V41:127-130):

  | Code | Name | Default | Kind | Scope |
  |---|---|---|---|---|
  | `PURCHASE_ORDERS` | Purchase orders | on | included | company |
  | `GOODS_RECEIPT` | Goods receipt | on | included | branch |
  | `PURCHASE_APPROVALS` | Purchase approvals with budget check | off | add-on | company |
  | `SUPPLIER_PORTAL` | Supplier records and portal | on | included | company |

- **Ownership is fixed by ADR-018** (accepted). Purchasing owns the purchase request, purchase order, goods receipt and
  purchase return (`BE/docs/adr/ADR-018-parties-and-ledger-documents.md:30`). Accounts C owns the supplier, the bill,
  the debit note and the supplier payment (`ADR-018:24`, `:27-28`). Inventory owns items, stock moves and stock value
  (`ADR-018:31-33`). Purchasing keeps its own commercial fields per supplier in an extension table: lead time, buyer,
  purchasing terms, preferred items (`ADR-018:53`). It never stores names, tax ids or bank details (`ADR-018:55`,
  `:61`). Payment terms and default accounts stay on the Accounts record (`ADR-018:57`). Purchase requests, approvals
  and three-way quantity matching were left to Purchasing (`ADR-018:98`).
- **Inventory decision 8 changes the receipt part.** Inventory owns a Receipt document; bill lines point to its lines
  (`sourceLineId`); Purchase's goods receipt builds on it; INVENTORY was added beside PURCHASING as a source module
  (INV:923). ADR-018:30 still names the goods receipt as Purchasing's. Decision 1 (§7) aligns the wording.
- **The Accounts side is already built for Purchasing.** C has a service API for Purchasing: create a bill from a
  goods receipt, a debit note from a purchase return, read suppliers and open items, quick-add a supplier for a person
  (C:291, C-27). A stock line on such a bill posts DR `GRNI` the `receivedValue` and DR or CR
  `PURCHASE_PRICE_VARIANCE` the difference (C:291). GRNI is a protected control kind; manual journals on it are refused
  once used (C:291). A bill from Purchasing waits for an Accounts approver unless the order or receipt already had two
  people (`sourceApproval`, C:292, C-28; the B mirror is `BE/docs/api/accounts-b.md:439`, C-48). Advance payments
  against a supplier's prepayment invoice exist (C:289, C-25). Withholding at payment for Pakistan exists (C:271,
  C-13). C says plainly: "Not in C: purchase orders, goods receipts and quantity matching (Purchasing owns them; C stores
  the links and clears GRNI)" (C:236-237).
- **Roles are reserved**: Purchasing Manager and Buyer (`BE/docs/security/standard-roles.md:296`). They are seeded with
  the module's first slice (`standard-roles.md:46-48`).
- **The old roadmap's Purchase v1** lists commercial supplier fields, purchase requests, orders, GRNs, bills through C
  and returns through C debit notes (`App/docs/master-roadmap.md:170-182`). Module order: Inventory, Sales and the
  rest come after HR and Payroll (`App/docs/module-sequence.md:22`). Inventory's build order puts Purchase after the
  Inventory first build round (INV decision 20, INV:1046).
- **Product direction:** large multi-company customers from day one, sold by module; every large-customer feature is
  optional per company and off by default (`WS/docs/large-customer-roadmap.md:7`, `:11`). Purchase carries the shared
  dimensions and the budget contract from its first spec (`large-customer-roadmap.md:20`, `:28`, `:70`, `:82`;
  ADR-021:79 "Purchase order / goods receipt line | Purchasing | Design from the start",
  `BE/docs/adr/ADR-021-shared-dimensions.md:79`).
- **No purchasing service exists.** Nothing in BE or App builds purchase orders today.

## 2. Full feature catalogue

Jabran asked for every feature a broad ERP offers in this area, each placed in a phase, nothing silently left out.

**Comparison used (all GK, structure only; our design system and ux §21-22 decide the look):**
SAP S/4HANA MM (requisitions with release strategies, RFQ and quotations, outline agreements as contracts and
scheduling agreements, purchase orders with versions, goods receipt with tolerances, logistics invoice verification with
tolerance keys and payment block, GR/IR clearing, planned delivery costs, subcontracting, consignment, evaluated
receipt settlement); Microsoft Dynamics 365 Supply Chain and Finance (requisitions, RFQ, purchase agreements, change
management with versions, product receipts, two- and three-way invoice matching with match status and tolerances,
charges, budget control and encumbrance, vendor collaboration portal, inter-company order chains); Dynamics 365
Business Central (purchase quotes, blanket orders, orders, receipts, item charges, expected cost posting, approval
workflows, prepayment percentage, drop shipment, special orders); NetSuite (requisitions, orders, vendor bill
variances, three-way match); Odoo (RFQ, purchase agreements and calls for tender, bill control on ordered or received
quantity, landed costs). Nordic accounting systems for the small end: Visma Business NXT and Tripletex (purchase
orders, order proposals, goods receipt), Fortnox and e-conomic (supplier invoices first, simple orders). Pakistani
practice: indent or demand note, comparative statement of at least three quotes, purchase order, gate inward pass,
goods received note, quality check, bill passing, payment voucher with withholding. No vendor document was read in
this lane.

Each table has a "Why" column. Where a row is placed in another module, that module owns it (§2.13 lists the
cross-module rows).

### 2.1 Supplier purchasing data

| # | Feature | Phase | Why |
|---|---|---|---|
| SM1 | Purchasing data per supplier, in Purchasing's extension table: buyer, lead time, order channel (e-mail, Peppol), minimum order value, delivery terms and Incoterms, purchase block, order currency | v1 | `ADR-018:53`; the supplier record itself stays in Accounts |
| SM2 | Supplier item numbers and descriptions | v1 | INV I23 (INV:240) is Purchase's; orders and e-invoices quote the supplier's number |
| SM3 | Supplier price lists: per supplier, item, unit, currency, valid from-to, quantity breaks | v1 | INV §2.8 (INV:185-186); every order needs a price source |
| SM4 | Supplier discounts: line %, quantity breaks, order discount | v1 | INV §2.8; settlement discounts at payment are Accounts' (C:288, C-24) |
| SM5 | Lead time, minimum order quantity and order multiple per supplier × item | v1 | INV P14 takes lead time from Purchase (INV:308) |
| SM6 | Purchase unit per supplier item (box of 12, pallet) with conversion to the base unit | v1 | Units are Inventory's (INV §4.8); the supplier's pack is Purchase's |
| SM7 | Approved supplier list per item or category; warn or refuse others | v1 | Large customers and food or pharma buyers control sources (GK) |
| SM8 | Procurement categories (a spend tree) and a buyer per category | v1 | Spend reports and buyer routing need it; the item category tree (INV §2.2) is reused where it fits |
| SM9 | New supplier by quick add from a Purchasing screen, created in Accounts (D-69) | v1 | `ADR-018:24`; no bank details through this path (`ADR-018:137`) |
| SM10 | Supplier onboarding workflow: request, documents, checks, approval | Later | Needs attachments and a request flow; SM9 covers the start |
| SM11 | Supplier compliance documents with expiry (ISO, halal, food safety certificates) | Later | With attachments (roadmap Phase 5 attachments slice) |
| SM12 | Supplier risk, sanctions screening and ESG data | Later | Needs an outside data source |
| SM13 | Supplier tax ids, bank details and payment terms | With Accounts (built) | `ADR-018:47`, `:57`, `:61`; C:260-261 |
| SM14 | Price history per supplier and item; last purchase cost sent to Inventory | v1 | Inventory keeps last purchase cost on the item (INV §2.7) |

### 2.2 Requisitions and sourcing

| # | Feature | Phase | Why |
|---|---|---|---|
| RQ1 | Purchase requisitions with stock, non-stock, service and free-text lines, each with account and dimensions | v1 | `ADR-018:30`; every large buyer separates asking from buying |
| RQ2 | Requisition approval through the shared approval model | v1 | One model for all modules (AL §3, AL:71-117); decision 8 |
| RQ3 | Requisitions created from Inventory's reorder suggestions | v1 | INV P2 and S10 (INV:279, :296) |
| RQ4 | Requisitions from material planning (MRP) | With Manufacturing | Needs bills of material (INV P6) |
| RQ5 | Buyer workbench: group approved requisitions into orders by supplier, price and date | v1 | Without it every requisition is one order |
| RQ6 | Request for quotation to several suppliers, quote entry, side-by-side comparison, award with a reason | v1 | Pakistani practice asks for a comparative statement of quotes (GK); large customers audit awards; decision 13 |
| RQ7 | Internal shopping catalogue for requesters | Later | A screen over SM3 price lists; after the first round |
| RQ8 | Punch-out catalogues (cXML, OCI, Peppol punch-out) | Later | Needs outside-system integration (IX5) |
| RQ9 | E-auctions and sealed electronic tenders | Not planned | No customer type in the sources needs it; revisit on a customer ask |
| RQ10 | Public procurement procedures (Pakistan PPRA rules, EU and Nordic public tender law) | Not planned | NeoERP's markets are businesses, not public buyers (GK on the laws) |
| RQ11 | Internal store requisitions (ask the store for stock) | With Inventory | INV S18 (INV:287); a stock issue, not a purchase |

### 2.3 Purchase orders

| # | Feature | Phase | Why |
|---|---|---|---|
| PO1 | Purchase orders with stock, non-stock, service and free-text lines | v1 | `ADR-018:30`; master-roadmap:179 |
| PO2 | Order number series per company, optionally per branch | v1 | Same pattern as C's series (C:274, C-16) |
| PO3 | Order approval: Standard two-person always; amount bands with `PURCHASE_APPROVALS` | v1 | Decision 8 |
| PO4 | Change orders with numbered versions and re-approval rules | v1 | The supplier and the auditor need to see what changed; decision 9 |
| PO5 | Cancel, short-close and close lines and orders; commitments released | v1 | ADR-022 `RELEASE` (`BE/docs/adr/ADR-022-budget-control.md:201`) |
| PO6 | Order PDF and e-mail to the supplier, in the supplier's language | v1 (needs 5.1) | Document output pipeline (roadmap:139); e-mail port (`BE/docs/api/accounts-docout.md:203`) |
| PO7 | Supplier confirmation: confirmed dates, quantities and prices, kept beside the ordered ones | v1 (typed); automatic with IX1 | Expediting needs the confirmed date |
| PO8 | Delivery schedule: several dates per line | v1 | Common for monthly deliveries |
| PO9 | Ship-to another branch or stock location of the same company | v1 | Locations are Org's (INV §8.5) |
| PO10 | Shared dimensions on every line | v1 | `ADR-021:79`; producer resolves defaults (`ADR-021:101`) |
| PO11 | Tax estimate per line from the item's tax class and the supplier | v1 | Tax class (INV decision 23, INV:1063-1068); the bill decides the real tax (C:265, C-7) |
| PO12 | Orders in a foreign currency | v1 fields; use waits for 5.9 | Multi-currency is roadmap 5.9 (roadmap:147) |
| PO13 | Expediting: overdue lines, reminder to the supplier | v1 | Late deliveries stop production and sales |
| PO14 | Copy an order; order templates | v1 | Fewest steps (ux §14) |
| PO15 | Recurring orders on a schedule | Later | Blanket orders (AG1) cover most cases first |
| PO16 | Delivery terms and Incoterms on the order | v1 (field) | Feeds goods in transit (GR12) and landed costs |
| PO17 | Service orders accepted by quantity or amount (service entry) | v1 | Services firms buy services, not goods |
| PO18 | Milestone and progress orders (construction, projects) | Later | With the Projects module |
| PO19 | Retention money held back on orders (construction; common in Pakistan) | Later | Needs a retention balance in C (GK on the practice) |
| PO20 | Capex orders for fixed assets | With fixed assets (AC-FA) | INV I4; ADR-022 check point `CAPEX_REQUEST` (ADR-022:220) |
| PO21 | Drop-ship orders linked to a sales order | With Sales | INV P7 (INV:301); decision 18 |
| PO22 | Subcontracting orders: send components, receive processed goods | With Manufacturing | INV L10 (INV:260); decision 18 |
| PO23 | Special orders: buy for one sales order, through stock | With Sales | Needs sales orders and reservations (INV S6) |
| PO24 | Inter-company orders: the supplier is another company of the group | v1 marker (needs PR-9); the linked sales order With Sales | Decision 21; `ADR-018:49` |
| PO25 | Import orders: shipment with several orders, bill of lading, customs entry, letter of credit | v1 (PUR-13, off by default) | Importers in Pakistan and the Nordics; decision 19 |

### 2.4 Agreements

| # | Feature | Phase | Why |
|---|---|---|---|
| AG1 | Blanket orders: agreed quantity or value over a period, release orders against them | v1 | Standard in every compared system (GK) |
| AG2 | Price agreements: contract prices and validity, no quantity | v1 | Feeds SM3; most framework agreements are prices only |
| AG3 | Group agreements negotiated once and used by several companies of a group | v1, feature off by default | Decision 12; large customers from day one |
| AG4 | Contract records: documents, renewal and expiry alerts | Later | With attachments; AG1 and AG2 carry dates and alerts first |
| AG5 | Supplier rebates and volume bonuses, paid after the period | Later | Common in Nordic retail chains (GK); needs a rebate accrual design |
| AG6 | Consignment agreements (supplier-owned stock in our store) | Not planned | INV L6 is Not planned (INV:256); revisit together |
| AG7 | Scheduling agreements with delivery call-offs | With Manufacturing | A production planning tool |

### 2.5 Receiving

| # | Feature | Phase | Why |
|---|---|---|---|
| GR1 | Goods receipt against order lines on Inventory's Receipt document; partial and several receipts | v1 | INV decision 8 (INV:923); decision 1 |
| GR2 | Over- and under-delivery tolerances per company, supplier and item | v1 | Decision 11 |
| GR3 | Receipt of non-stock and service lines (no stock move) | v1 | Three-way match needs a received quantity; decision 1, decision 2 |
| GR4 | Receive into a Returns location and release after a check | v1 | INV S14 (INV:283): "kept apart until checked" |
| GR5 | Delivery note number, carrier, vehicle and gate inward pass number on the receipt | v1 (fields) | Pakistani gate passes (GK; INV S19 names gate passes, INV:288) |
| GR6 | Receipt correction before the bill: reverse and receive again | v1 | A wrong count must be fixable before money moves |
| GR7 | Batch, serial and expiry captured at receipt | v1, after INV-9 | INV decision 14 |
| GR8 | Quality inspection with results and sampling | Later | INV §5 places it with Manufacturing `QUALITY_CONTROL` or Purchase receiving (INV:637) |
| GR9 | Multi-step receiving: receive, inspect, put away | Later | INV P9 (INV:303); needs bins (INV L4) |
| GR10 | Receipt drafted from a supplier's despatch advice (ASN) | Later | With IX2 |
| GR11 | Phone scanning at receipt | Later | INV P10 reuses the count scanner later (INV:304) |
| GR12 | Goods in transit: ours before arrival, by Incoterms | Later | INV L9 (INV:259); needs PO16 and an in-transit receipt |
| GR13 | Blind receiving: the receiver does not see the ordered quantity | v1 (company setting, off) | Stops "receive what was ordered"; decision 22 |
| GR14 | Printed goods received note | With Inventory | INV P13 (INV:307), with document output |

### 2.6 Matching and bills

| # | Feature | Phase | Why |
|---|---|---|---|
| MT1 | Bill from a receipt: Purchasing creates the bill through C's service API | v1 | C:291 (C-27) |
| MT2 | Match a bill typed in Accounts, or received as an e-invoice, to the order and receipt | v1 | One bill, one place to enter it; decision 3 |
| MT3 | Two-way match: order to bill (services, non-stock) | v1 | Standard (GK) |
| MT4 | Three-way match: order, receipt and bill | v1 | `ADR-018:41` "Quantity matching is Purchasing's" |
| MT5 | Tolerances: quantity, price %, amount; per company, supplier and category | v1 | Decision 3 |
| MT6 | Match exceptions: the bill posts with a payment hold until someone with the right releases it | v1 (needs a C amendment) | Decision 3 |
| MT7 | Matched bills post without a second Accounts approver | v1, off by default | Decision 4 |
| MT8 | The e-invoice's order reference (BT-13) used to match automatically | v1 (after 5.3) | `accounts-docout.md:205` maps BT-13; inbound bills arrive as drafts (`accounts-docout.md:212`) |
| MT9 | Price difference on a stock line corrects stock cost (on-hand share) and COGS (sold share) | v1 | INV C9 (INV:323); settled S1 |
| MT10 | Rate difference between receipt and bill goes to exchange gain or loss | v1 (with 5.9) | Decision 6 |
| MT11 | "No order, no pay" policy per company, supplier or category | v1 (setting, off) | Decision 10 |
| MT12 | Four-way match (with an inspection result) | Later | Needs GR8 |
| MT13 | Evaluated receipt settlement and self-billing | Later | Self-billing is out of document output today (`accounts-docout.md:169`) |
| MT14 | Duplicate supplier invoice check | With Accounts (built) | C:262 (C-4) |

### 2.7 Returns to the supplier

Jabran named these for the Purchase draft (`docs/agents/design-brief-common.md:56`).

| # | Feature | Phase | Why |
|---|---|---|---|
| RT1 | Purchase return against a receipt or an order line, with a reason per line | v1 | `ADR-018:30`; INV §5 (INV:634) |
| RT2 | Debit note from the return, through C's service API | v1 | C:268 (C-10), C:291 |
| RT3 | Replacement delivery: return, then a new receipt on the same order line, no new bill | v1 | Jabran's list; the order line's billed quantity is unchanged |
| RT4 | Supplier credit tracking: returns not yet credited, expected credits per supplier | v1 | Jabran's list; reconciles to GRNI and the supplier statement |
| RT5 | The supplier's return authorisation number on the return | v1 (field) | Suppliers refuse returns without it (GK) |
| RT6 | Price reductions and claims without goods | With Accounts (built) | An on-account debit note (C:268) |

### 2.8 Money: prepayments, landed costs, accruals, commitments

| # | Feature | Phase | Why |
|---|---|---|---|
| MN1 | Prepayment terms on the order (percentage or amount, due when); a payment request to Accounts | v1 | C-25 (C:289); settled S5 |
| MN2 | Expected charges on order lines: freight, duty, insurance, handling, by charge type | v1 | INV decision 9 gives them to Purchase (INV:975) |
| MN3 | Expected charges accrued at receipt into stock cost; cleared by the charge bills | v1 | Decision 5 |
| MN4 | Period-end accrual for received-not-billed non-stock and service lines | v1 | Decision 2 |
| MN5 | Commitments to budgets at requisition and order (ADR-022 stage 2) | v1, check points off by default | `ADR-022:259`; decision 7 |
| MN6 | Payment terms read from the Accounts supplier; early-payment discount shown on the order | v1 (read) | `ADR-018:57`; the discount is taken in C (C:288) |
| MN7 | Pakistan withholding shown on the order as an estimate | Later | Withholding is at payment (C:271); a cash-planning aid only |
| MN8 | Cash-flow forecast from open orders | Later | With Accounts D and the reporting layer |
| MN9 | Letters of credit for imports (margin, bank charges, retirement) | Later (with Accounts D) | Pakistani import practice (GK); bank side is D's |
| MN10 | GRNI: Inventory posts at receipt, C clears at the bill | v1 (C built; Inventory INV-3) | `ADR-018:41`; C:291; INV §4.2 |

### 2.9 Reports

| # | Feature | Phase | Why |
|---|---|---|---|
| RP1 | Open orders and back orders | v1 | Daily buyer list |
| RP2 | Order status per line: ordered, confirmed, received, billed, returned | v1 | The three-way picture |
| RP3 | GRNI ageing by supplier and receipt | With Inventory | INV R11 (INV:340) |
| RP4 | Purchase register by supplier, item, category and dimension | v1 | Level 1 module report (ADR-023 D1, `BE/docs/adr/ADR-023-reporting-layer.md:26`) |
| RP5 | Price history and price variance | v1 | Buyers and controllers |
| RP6 | Supplier performance: on time, in full, returns, price kept | v1 | Feeds SV1 |
| RP7 | Match exceptions and bills on hold | v1 | Work list for MT6 |
| RP8 | Bills without an order ("maverick spend") | v1 | Policy check for MT11 |
| RP9 | Commitments against budget | With reporting (ADR-023 level 2) | `ADR-023:59` |
| RP10 | Landed cost per receipt and shipment | v1 | INV §3.9 C8 report (INV:417) |
| RP11 | Agreement use and expiry | v1 | AG1, AG2 |
| RP12 | Separation-of-duties conflicts | v1 | Decision 15 |
| RP13 | Spend analysis across modules and companies | Later | ADR-023 level 2 |
| RP14 | KPI tiles: spend, savings, order cycle time | Later | ADR-023 level 3 |

### 2.10 Supplier evaluation

| # | Feature | Phase | Why |
|---|---|---|---|
| SV1 | A rating per supplier from RP6, with company weights; shown in the RFQ comparison and the supplier picker | v1 | Uses data the module already has |
| SV2 | Periodic manual evaluations and questionnaires | Later | Needs forms and a supplier contact flow |

### 2.11 Integrations and compliance

| # | Feature | Phase | Why |
|---|---|---|---|
| IX1 | Peppol BIS Ordering: order and order response | Later | Decision 16; document output leaves orders to Purchasing (`accounts-docout.md:170`) |
| IX2 | Peppol despatch advice | Later | With GR10 |
| IX3 | Peppol catalogue from suppliers | Later | With SM3 import |
| IX4 | Supplier portal: the supplier sees orders, confirms, uploads invoices | Later | Decision 14 |
| IX5 | Public API and EDI for suppliers | Later | Waits for the public API platform ADR (roadmap:28) |
| IX6 | Intrastat arrivals (SE, DK, FI) | With Accounts E | INV X3 (INV:352); fields on items in v1 |
| IX7 | Pakistan input-tax register (Annex-A) | With Accounts E | `BE/docs/api/accounts-e.md:88`; backlog:277 |
| IX8 | Pakistan supplier STRN and ATL status at bill approval | With Accounts (built) | C:284 (C-20) |
| IX9 | Import of price lists, open orders and agreements (CSV or Excel, check then confirm, refusals per row) | v1 | Large customers start with thousands of prices and open orders |
| IX10 | Audit trail of every change, with before and after | v1 | Module definition of done (`App/docs/module-sequence.md:61`) |
| IX11 | Retention of purchase documents per country | v1 | Pack retention rules (INV X4) |
| IX12 | Construction reverse charge on purchases (SE, FI) | With Accounts (tax codes) | SE domestic reverse charge is in E (`accounts-e.md:69-70`); FI is GK |

### 2.12 Large multi-company

| # | Feature | Phase | Why |
|---|---|---|---|
| LG1 | A central buying company buys and resells to group companies (linked inter-company) | With Sales (and INV-4b) | Decision 21 |
| LG2 | Rights per branch and stock location (`GOODS_RECEIPT` is branch-scoped) | v1 | V41:128 |
| LG3 | Approval limits per branch or cost centre | Later | AL-D10: per company only in v1 (AL:33-34) |
| LG4 | Cost-centre owner approval steps | Later | No cost-centre owners exist (AL:48, L-7) |
| LG5 | Line-manager approval steps | With HR | The step type exists; HR must register a resolver (AL:48) |
| LG6 | Volumes: keyset lists, stored totals, search | v1 | ADR-024 D3 (`WS/docs/drafts/ADR-024-data-at-scale.md:60`) |
| LG7 | Separation-of-duties rules enforced in the backend | v1 | `standard-roles.md:49-52`; decision 15 |

### 2.13 Count

| Phase | Count |
|---|---|
| v1 | 84 |
| Later | 30 |
| With another module | 19 |
| Not planned | 3 |
| **Total** | **136** |

v1 by group: SM 10, RQ 5, PO 18, AG 3, GR 8, MT 11, RT 5, MN 7, RP 10, SV 1, IX 3, LG 3.

### 2.14 Cross-module map

| Feature | Owner | Purchase provides | Depends on | Phase |
|---|---|---|---|---|
| Supplier record, tax ids, bank details, terms | Accounts C | Quick add from Purchasing (SM9) | Built (C:260-261, C:291) | Built |
| Bills, debit notes, GRNI clearing, price variance | Accounts C | Source links, `receivedValue`, match result, hold flag | C amendments (§6.1) | v1 |
| Supplier payments, advances, withholding | Accounts C | Payment request with order reference (MN1) | Built (C:269, C:271, C:289) | Built |
| Receipt document, stock move, GRNI credit | Inventory | Order line link, expected price and charges | INV-3 | v1 |
| Landed-cost spread engine | Inventory (INV-3) | Expected and accrued charges (MN2, MN3) | INV-3 | v1 |
| Reorder suggestions | Inventory (INV-7) | Turns them into requisitions or orders (RQ3) | INV-7 | v1 |
| Budget control: check, reserve, release, consume | Accounts (ADR-022 stage 2) | Check points and source references (MN5) | ADR-022 stage 2 accepted (ADR-022:7) | v1 |
| Approval model, stand-ins | Shared model and user-service | Kinds `PURCHASE_REQUISITION`, `PURCHASE_ORDER` (AL:47, L-6) | AL built | v1 |
| Order PDF and e-mail | Document output (5.1) | Order content | roadmap:139 | v1 |
| Peppol orders and despatch advice | Purchasing, on the access point | Order data | Access point (roadmap:128-129) | Later |
| Inbound e-invoices | Accounts (docout C-21) | Matching by order reference | 5.3 (roadmap:141) | v1 after 5.3 |
| Drop ship, special orders, inter-company sales side | Sales | Linked purchase order | Sales scope | With Sales |
| Subcontracting, MRP, quality inspection | Manufacturing | Subcontract order | Manufacturing scope | With Manufacturing |
| Capex orders | Accounts AC-FA | Order line to an asset | AC-FA (roadmap Phase 5b) | With fixed assets |
| Intrastat arrivals, Annex-A | Accounts E | Order and receipt data | E | With Accounts E |
| Spend and commitment reports across modules | Reporting service (ADR-023) | Fact tables at order-line grain | ADR-023 level 2 | With reporting |
| Line-manager steps | HR | — | HR resolver | With HR |

## 3. Payments, tax, reconciliation, reports and automation per feature and country

Answers the common brief's five questions (`docs/agents/design-brief-common.md:22-29`). **Payments** are always made
by Accounts people in C (`ADR-018:28`); Purchase only asks and shows status. Country rows split a feature. Cells
marked GK need ERP-Q1. The last row lists the features where all five answers are "none".

| # | Country | Payments | Tax / statutory | Reconciliation | Report | Automation |
|---|---|---|---|---|---|---|
| SM1, SM13 | All | None in Purchase; payee data only in C (`ADR-018:61`) | Supplier tax ids in C | Extension rows follow `accounts.supplier.changed` (`ADR-018:81`) | Suppliers without purchasing data | Purchasing data defaults from the category |
| SM3, SM4, AG2 | All | None | Prices net of VAT; PK prices of Third Schedule goods also carry the printed retail price (INV §2.8) | Bill price vs agreed price (MT5) | Price variance (RP5) | Price picked from the agreement, else the list, else the last price |
| RQ1-RQ6, PO1-PO5 | All | None | None until the bill | Commitment = open order value (MN5) | Open orders (RP1) | Requisition from reorder suggestions; order from an approved requisition with a preferred supplier and price |
| PO11 | NO, SE, DK, FI, IS | None | VAT estimate per line from the item's tax class; foreign services by reverse charge (packs NO, SE, DK, FI, IS codes, `accounts-packs-2026-2.md:617`, `:647`, `:669`, `:1107`) | Order tax vs bill tax (information only) | — | Tax code proposed from tax class and supplier |
| PO11 | PK | None | Sales tax on goods, standard rate from the pack; input tax claim needs the supplier's STRN on the bill (C:284) and, in practice, the supplier's own return (GK) | Claimed input tax vs supplier's reported sales (Annex-A, IX7, GK) | — | As above |
| PO25, MN2, MN3 | NO | Duty to customs through the forwarder; import VAT not paid at the border | Import VAT self-assessed in the VAT return, codes 81 and 83 (`accounts-packs-2026-2.md:1107`; GK on the 2017 rule) | Charges accrued at receipt vs charge bills | Landed cost per receipt (RP10) | Charges spread by value, quantity or weight (INV-3 engine) |
| PO25, MN2, MN3 | SE | Duty to Tullverket; import VAT to Skatteverket on the return (GK) | Import VAT boxes 50, 60, 48 (`accounts-e.md:265`) | As NO | As NO | As NO |
| PO25, MN2, MN3 | DK, FI | Duty to customs; import VAT on the return for registered businesses (GK) | DK-MOMS-IMPORT reverse charge (`accounts-packs-2026-2.md:617`); FI-ALV-IMPORT, AVL 86 a § (`:647`) | As NO | As NO | As NO |
| PO25, MN2, MN3 | IS | Duty and VAT paid at customs | IS-VSK-IMPORT-PAID, VAT paid at customs deducted as input (`accounts-packs-2026-2.md:670`) | As NO | As NO | As NO |
| PO25, MN2, MN3, MN9 | PK | Duty, sales tax at import and income tax withheld at import paid on the goods declaration; letters of credit through the bank (GK) | Sales tax at import is claimable input tax; income tax at import is a tax credit, not stock cost (GK, ERP-Q1) | Goods declaration totals vs charge bills and LC retirement | Landed cost per shipment | Shipment cost sheet from the declaration |
| IX6 | SE, DK, FI | None | Intra-EU acquisitions by reverse charge; Intrastat arrivals above the threshold (GK) | Intrastat arrivals vs EU acquisitions on the VAT return | Intrastat draft (Accounts E) | Draft from posted receipts and bills |
| IX6 | NO, IS | None | No Intrastat (EEA, not EU; Catalogue:37-38) | — | — | — |
| GR1, GR3, MN10 | All | None | None on the receipt | GRNI per receipt line = received not billed (`ADR-018:41`); stock receipts only | GRNI ageing (RP3, Inventory) | Draft receipt from a despatch advice later (GR10); a person confirms |
| MT1-MT6 | All | Bills on hold are not offered for payment | Tax on the bill as C decides it (C:265) | Order = receipt = bill within tolerance; GRNI cleared by `receivedValue` | Match exceptions (RP7) | Automatic match on order reference; automatic release when a late receipt closes the gap |
| MT7 | All | Posted bills become payable | — | Two people still behind each posted bill: the order's approver and its creator (C-28) | Bills posted by match | Posting of matched bills (off by default, decision 4) |
| MT8 | NO | None | Receiving e-invoices is a duty from 2030-01-01 (`accounts-docout.md:160-161`) | Inbound e-invoice to order | Received invoices not matched | Match by BT-13 order reference |
| MT8 | SE, DK, FI, IS | None | Peppol, NemHandel and Finvoice receipt (`accounts-docout.md:151-156`) | As NO | As NO | As NO |
| MT8 | PK | None | FBR Digital Invoicing is a seller duty; the buyer receives a PDF or a printed invoice (GK) | Bill vs order | As NO | Typed or imported bill matched to order |
| MT9, MT10 | All | None | None | PPV nets to zero for FIFO and average items (S1); FX difference to exchange gain or loss (decision 6) | Price variance (RP5) | Inventory posts the cost correction on `accounts.purchase_bill.posted` (`ADR-018:78`) |
| RT1-RT4 | All | Credit is used in the next payment or refunded (C:287, C-23) | Debit note tax as C-10 (C:268) | Returns not credited = GRNI debit per supplier | Open returns (RT4) | Debit note drafted from the return |
| RT2 | PK | As All | Input tax adjustment inside the pack's credit-note window (C:268) | As All | As All | Warn before the window closes |
| MN1 | SE, DK, FI | Advance paid by Accounts against the prepayment invoice | Input VAT on the advance at the later of payment and invoice date (C:289) | Advance deducted on the final bill (C:289) | Open advances per order | Payment request when the order is approved |
| MN1 | NO, IS | Advance as a payment on account (C:273) | No VAT on advances (C:289) | As SE | As SE | As SE |
| MN1 | PK | Advance against the prepayment invoice | Input tax at the prepayment invoice date (C:289); withholding at payment (C:271) | As SE | As SE | As SE |
| MN4 | All | None | Accrued costs in the period's accounts | Accrual = received not billed (non-stock) at period end; reversed on day one of the next period (`BE/docs/api/accounts-a4.md:140`) | Received not billed, non-stock | Accrual journal proposed at period end; a person posts it |
| MN5 | All | None | None | Commitments + actuals ≤ budget (`ADR-022:192`) | Commitments vs budget (RP9) | Reserve on approve, release on close, consume at posting (`ADR-022:199-205`) |
| MN6 | NO, SE, DK, FI | Payment reference from the bill (KID, OCR, FIK, viite, RF; C:286) | — | — | — | Terms and reference copied to the bill |
| PK cash rule | PK | Payment channel recorded (C:293) | Purchases above the s.73 threshold paid in cash lose input tax (C:293, threshold *verify*) | Bills vs payment channel | Cash-paid purchases above the threshold | Warn on the order when the supplier is usually paid in cash |
| IX9-IX11 | All | None | Retention per country (INV X4) | — | — | Import with refusals per row |
| All others: SM2, SM5-SM12, SM14, RQ7-RQ11, PO6-PO10, PO12-PO24, AG1, AG3-AG7, GR2, GR4-GR14, MT11-MT14, RT5, RT6, MN7, MN8, RP1-RP14 (as listed), SV1, SV2, IX1-IX5, IX7, IX8, IX12, LG1-LG7 | All | None beyond the bill and payment in C | None beyond the rows above | Covered by the rows above where they post | Their own report rows (§2.9) | None in v1 beyond the rows above |

## 4. Large multi-company needs

- **One purchase order belongs to one company.** Books belong to companies (`WS/docs/domain/RULES.md:121-128`) and one
  company never posts into another's books (INV S3c-1, INV:483). So an order never has lines for two companies. This is
  settled (S6).
- **Central purchasing**, three models seen in practice (GK):
  1. **Group agreements, local orders** (recommended, decision 12): a parent negotiates once; each company orders,
     receives, is billed and pays in its own books. Feature `GROUP_PURCHASE_AGREEMENTS`, company scope, off by default,
     the parent's switch counts and a franchise opts in (RULES §8, `RULES.md:154-167`). The agreement crosses the
     company boundary as data, not as books, so it goes into the cross-company scope ADR that Inventory writes in INV-0
     (INV decision 3, INV:888-900).
  2. **Buy and resell**: a central buying company buys and resells to the others with linked inter-company documents
     (LG1). Each company posts its own documents (`ADR-018:49`). The sales side is Sales'; the stock side is INV-4b.
  3. **One order for several companies**: refused, see above.
- **Inter-company orders** (PO24, decision 21): when the supplier record carries `linkedCompanyId` (PR-9,
  `BE/docs/api/accounts-f-design.md:47`, not built), the order is marked inter-company; VAT follows the company pair as
  INV decision 13 says. Creating the other company's sales order automatically comes With Sales.
- **Volumes (assumed large tenant, to confirm):** 30 companies (the ADR-023 D14 tenant, INV §7), 50,000 suppliers,
  500,000 order lines, 1 million receipt lines and 600,000 bill lines a year, 2 million price list rows. Consequences:
  keyset paging and capped counts on orders, receipts, requisitions and price lists (ADR-024 D3,
  `ADR-024-data-at-scale.md:60`); trigram search on order number, supplier and item (Stage 1, `:85`); stored totals
  per order line (ordered, received, billed, returned), never summed on read (`:17`); UUID v7 on order and receipt
  lines (`:81`); the price lookup reads one indexed row per supplier, item, unit and date; load test on a generated
  large tenant before the first large customer (G.12, roadmap:230).
- **Rights.** Reserved roles Purchasing Manager and Buyer (`standard-roles.md:296`). Codes are decided in the contract
  step, one per action (`App/docs/module-sequence.md:36-43`). Proposed principles: separate codes for requisition
  create and approve, order create, approve, send and close, agreement maintenance, price maintenance, receipt against
  an order, release of a match hold, settings; a **price-read code** so receivers and requesters can work without
  prices (decision 22, the INV decision 18 pattern: the backend leaves values out, not only the app). Branch-limited
  access follows the platform lane (INV §7). The Owner gets every code (`standard-roles.md:296`).
- **Separation of duties** (decision 15). The backend already refuses "approve what you submitted" where money or
  approval is involved (`standard-roles.md:49-52`). Purchase adds the purchase-to-pay chain: requester, buyer,
  receiver, bill approver, payer and supplier-bank changer. Two links are enforced always; the rest are company
  settings with a conflicts report (RP12).
- **Entitlement.** The four catalogued features map as: `PURCHASE_ORDERS` → RQ, PO, AG, MT, RT, MN; `GOODS_RECEIPT`
  (branch) → GR at that branch; `PURCHASE_APPROVALS` (add-on) → amount bands and budget check points (decision 8);
  `SUPPLIER_PORTAL` → IX4 (decision 14). Proposed new rows, company scope, off by default as large-customer features
  are (`large-customer-roadmap.md:11`): `GROUP_PURCHASE_AGREEMENTS` (decision 12) and `IMPORT_SHIPMENTS` (decision 19).
  A company with PURCHASING and without INVENTORY buys non-stock and service items only (INV decision 1,
  INV:867-879); stock items need INVENTORY.

## 5. Links to Accounts, Inventory and Budgets

### 5.1 Who posts what, and when

Purchase itself posts **no journal**. It decides when; Accounts decides whether a document is valid and posts it
(`ADR-018:39`); Inventory posts stock value (`ADR-018:40-41`). Account roles below are pack roles: `GRNI` (2450,
`accounts-packs-2026-2.md:267`; SE 2449, `se-bas.csv:82`), `PURCHASE_PRICE_VARIANCE` (4396, `:283`; SE 4968),
`SUPPLIER_ADVANCES` (1480, `:250`), `PURCHASES_DEFAULT` (4300, `:279`). Two roles are new and need a pack edition:
`LANDED_COST_ACCRUAL` (decision 5) and `ACCRUED_PURCHASES` (decision 2; accounts exist without a role, for example SE
2990, `se-bas.csv:122`, base 2960, `accounts-packs-2026-2.md:461`).

| Event | Who posts, journal | DR | CR | When |
|---|---|---|---|---|
| Requisition or order approved | Nothing posts; Accounts records a commitment if the check point is on | — | — | On approval (`ADR-022:200`) |
| Order changed or closed | Commitment replaced or released | — | — | On change or close (`ADR-022:200-201`) |
| Goods receipt, stock line | Inventory, IV (INV §4.2) | INVENTORY at order price × receipt-date rate | GRNI | Receipt date |
| Goods receipt, expected charges (decision 5) | Inventory, IV | INVENTORY (charge share) | LANDED_COST_ACCRUAL (per charge type) | Receipt date |
| Goods receipt, non-stock or service line | Nothing (decision 2) | — | — | — |
| Bill, matched stock line | C, PI (C:291) | GRNI `receivedValue`; PPV the price difference; exchange difference (decision 6); input VAT | AP_CONTROL | Bill posting |
| Bill posted, price difference on a FIFO or average item (S1) | Inventory, IV, on `accounts.purchase_bill.posted` (`ADR-018:78`) | INVENTORY (on-hand share), COGS (sold share) | PPV (or the reverse) | Same day as the bill |
| Bill, non-stock or service line | C, PI | The order line's account and dimensions; input VAT | AP_CONTROL | Bill posting; consumes the commitment (`ADR-022:205`) |
| Charge bill for an accrued charge (decision 5) | C, PI | LANDED_COST_ACCRUAL the accrued amount; the difference as for PPV | AP_CONTROL | Bill posting |
| Charge difference (decision 5) | Inventory, IV | INVENTORY / COGS shares | the difference account (or the reverse) | Same day |
| Charge bill without an accrual | INV-3 path (INV:458-460) | INVENTORY on hand, COGS sold | the charge bill's line | Bill posting |
| Return before the bill | Inventory, IV | GRNI | INVENTORY | Return date |
| Return after the bill, with debit note | Inventory, IV; then C, debit note (C:268) | GRNI (Inventory); AP_CONTROL (C) | INVENTORY (Inventory); GRNI at the received unit value and PPV for the rest (C) | Return date; debit note date |
| Prepayment | C, PY (C:289) | SUPPLIER_ADVANCES, input VAT where due | Bank | Payment approval |
| Prepayment deducted | C, PI (C:289) | AP_CONTROL | SUPPLIER_ADVANCES, input VAT (negative base) | Final bill |
| Period end: received not billed, non-stock | A person posts a JV with automatic reversal (`accounts-a4.md:140`), drafted from Purchase's list (decision 2) | The order line's expense account and dimensions | ACCRUED_PURCHASES | Last day of the period; reversed on the first day of the next |

GRNI for stock lines needs no period-end accrual: Inventory already credits it at receipt.

### 5.2 Changes Accounts must make

| Change | Where | Why |
|---|---|---|
| Payment hold on a bill: set and released by Purchasing (with a reason and the releaser), shown in C; held bills not offered for payment and refused at payment approval | C amendment | Decision 3 |
| Order and order-line reference on bill lines from Accounts (typed or e-invoice), so Purchasing can match | C amendment | MT2, MT8 |
| C-27 split: price difference at the receipt rate to PPV; rate difference to exchange gain or loss | C amendment, with 5.9 | Decision 6 |
| `sourceLineId` points to the Inventory Receipt line, which carries the order line | C-27 wording | INV decision 8; decision 1 |
| A matched bill may post through `sourceApproval` when the company allows it; inbound e-invoices may then skip the draft step | C-28 and docout C-21 wording | Decision 4 |
| New roles `LANDED_COST_ACCRUAL` (protected control kind, like GRNI) and `ACCRUED_PURCHASES` | Pack edition | Decisions 2, 5 |
| Close checklist rows (A2): "receipts not billed for more than N days", "charges accrued and not billed", "open match exceptions"; for non-stock "accrual not posted" as a warning | A2 amendment (INV §8.7 pattern) | Period close |
| Roadmap L.12 reworded: GRNI stays Inventory-posted and C-cleared; Purchasing does quantity matching | roadmap:207; backlog:242 | §9.2 |

### 5.3 Dimensions (ADR-021)

- Order and requisition lines carry `DimensionSetV1` from the first slice (`ADR-021:79`). Purchasing resolves
  defaults (requester's department, the item's defaults, the order header) and sends explicit values (`ADR-021:101`).
- The values flow unchanged to the receipt, the bill line and the commitment. A person may change them on the order;
  the bill keeps the order's values unless an Accounts person changes them before posting.
- Item goes on PPV and COGS lines only, not on GRNI or INVENTORY (INV decision 17).

### 5.4 Budgets (ADR-022)

- ADR-022 stage 2 is still **Proposed** and must be accepted before any module builds a budget check (`ADR-022:7`,
  `:30`). Purchase is its first consumer (`ADR-022:259`). This is a gate on PUR-8.
- Check points used: `PURCHASE_REQUISITION`, `PURCHASE_ORDER`, `PURCHASE_BILL` for bills without an order
  (`ADR-022:220`). All default to `OFF` (`ADR-022:221`).
- Flow: reserve on requisition approval; the order **replaces** the requisition's commitment; the bill posting consumes
  in the same transaction when it carries the source reference (`ADR-022:200-205`, `:259`). Stock lines: decision 7.
- Foreign orders reserve at the order's rate; the bill consumes the posted amount; the difference is released
  (`ADR-022:236-237`). Open commitments at year end carry forward by default (`ADR-022:324`).

### 5.5 Inventory

- Purchase's goods receipt is Inventory's Receipt with order-line links (decision 1). Inventory posts the IV journal;
  Purchase keeps received, billed and returned quantities per order line from Inventory's and Accounts' events
  (ADR-019 relay, `ADR-018:78-79`).
- Purchase sends Inventory the expected price and charges per receipt line; Inventory values the receipt (INV §4.2).
- Purchase feeds Inventory's last purchase cost (SM14) and lead times (SM5) for reorder suggestions (INV P14).

## 6. Dependencies and slice order

### 6.1 Before the first Purchase slice

| Needed | Source | For |
|---|---|---|
| Inventory INV-0 to INV-3: items, stock ledger, Receipt document, landed-cost engine | INV §9.2 (INV:836-856); INV decision 20 | Every stock receipt |
| ADR-018 wording for the Receipt (decision 1), Jabran's explicit yes | `ADR-018:30` | GR1 |
| C amendments of §5.2 | C:291-292 | MT1-MT10 |
| ADR-022 stage 2 accepted | `ADR-022:7` | PUR-8 only |
| Document output 5.1 | roadmap:139 | PO6 |
| Inbound e-invoices 5.3 (NO first) | roadmap:141 | MT8 |
| Multi-currency 5.9 | roadmap:147 | PO12, MT10, PO25 |
| Posting core 5.13a (Inventory needs it anyway) | roadmap:151 | All stock postings |
| ADR-019 relay consumers | `ADR-018:83` | Status from bills and receipts |
| `linkedCompanyId` (PR-9) | `accounts-f-design.md:47` | PO24 only |
| Cross-company scope ADR (written in INV-0) extended to purchase agreements | INV decision 3 | AG3 only |
| Approval kinds registered in user-service | AL:47 (L-6) | RQ2, PO3 |
| Catalogue change: `SUPPLIER_PORTAL` hidden until built; two new feature rows | Catalogue:199-204; decision 14 | PUR-0 |
| Org flips `PURCHASING` to implemented | Catalogue:31 | Agreements can include it |

### 6.2 Slices

| Slice | Holds | Risk |
|---|---|---|
| PUR-0 | Contract: purchasing-service, permission manifest and defaults, roles, events, reporting facts, entitlement mapping, approval kinds; the ADR-018 wording; the C amendments agreed with the Accounts lead; this scope's decisions applied | **security** |
| PUR-1 | Supplier purchasing data, supplier item numbers, units, price lists, discounts, lead times, approved supplier list, procurement categories, imports (SM1-SM9, SM14, IX9) | normal |
| PUR-2 | Requisitions with approval; from reorder suggestions; buyer workbench (RQ1-RQ3, RQ5) | security (rights, approvals) |
| PUR-3 | Purchase orders, change orders, approval bands, close and cancel, output by PDF and e-mail, expediting, service orders (PO1-PO17) | security (approvals) |
| PUR-3b | RFQ and quote comparison (RQ6), supplier rating (SV1) | normal |
| PUR-4 | Goods receipt on Inventory's Receipt; tolerances; non-stock and service receipts; Returns location; blind receiving (GR1-GR7, GR13) | **money** |
| PUR-5 | Matching: bill from receipt, matching Accounts and e-invoice bills, two- and three-way, tolerances, payment hold, matched-bill posting switch, price-difference cost correction, FX split, "no order, no pay" (MT1-MT11) | **money** |
| PUR-6 | Returns, debit notes, replacement deliveries, supplier credit tracking (RT1-RT5) | **money** |
| PUR-7 | Expected charges on orders, accrual at receipt, clearing by charge bills (MN2, MN3, RP10) | **money** |
| PUR-8 | Commitments: ADR-022 stage 2 check points, reserve, release, consume (MN5) | **money** |
| PUR-9 | Prepayment terms and payment requests (MN1, MN6) | **money** |
| PUR-10 | Blanket orders, price agreements, group agreements (AG1-AG3) | money (prices), **security** (AG3 crosses companies) |
| PUR-11 | Period end: received-not-billed list and accrual proposal, close checklist rows (MN4) | **money**, statutory |
| PUR-12 | Reports (RP1, RP2, RP4-RP8, RP11, RP12) | normal |
| PUR-13 | Import shipments: several orders per shipment, bill of lading and customs entry numbers, shipment cost sheet (PO25), feature off by default | **money**, statutory |
| Later | Peppol ordering and despatch advice, supplier portal, punch-out, onboarding, contracts, rebates, quality inspection, goods in transit, letters of credit, recurring orders, retention money, milestone orders, approval limits per branch | — |
| With other modules | Sales (drop ship, special orders, inter-company sales side), Manufacturing (subcontracting, MRP, scheduling agreements, quality), Fixed assets (capex), Accounts E (Intrastat, Annex-A), HR (line-manager steps), reporting (spend, commitments) | — |

Order: PUR-0 → PUR-1 → PUR-2 → PUR-3 → PUR-4 → PUR-5 → PUR-6 → PUR-7 → PUR-9 → PUR-11 → PUR-3b → PUR-10 →
PUR-12 → PUR-8 → PUR-13. Why: the purchase-to-pay chain (order, receipt, bill, return) first, because it is the
money path and everything else hangs on it; landed costs right after, because importers cannot go live on actual cost
without them (INV decision 9 note, INV:978-980); PUR-8 late because it waits for ADR-022 stage 2; PUR-13 last because it
waits for 5.9 and, for letters of credit, Accounts D. Money slices get the money guardrails: a test per finding,
invariant checks before push, the second seat on money and rights. Invariants to add: GRNI per receipt line never
debit; a bill line matched to a receipt line never above the received quantity plus tolerance; LANDED_COST_ACCRUAL per
receipt never debit; every open commitment points to an open source line.

## 7. Decisions for Jabran

### 7.1 Settled from our rules or the law (no question)

| # | Settled | Source |
|---|---|---|
| S1 | On FIFO and average items, the bill's price difference moves into stock (on-hand share) and COGS (sold share); the PPV account nets to zero. PPV stays a real result only for standard cost, which comes with Manufacturing. | `ADR-018:78` ("Inventory adjusts valuation"); INV decision 9 ("actual-cost correction of the on-hand share come with Purchase v1", INV:976-977); IAS 2 cost of purchase (GK) |
| S2 | GRNI for stock: Inventory credits it at receipt; C clears it at the bill; Purchasing matches quantities. | `ADR-018:41`; C:291; INV decision 8 |
| S3 | Purchasing never stores supplier names, tax ids or bank details; it reads them from Accounts. | `ADR-018:55`, `:61` |
| S4 | Payment terms and default accounts come from the Accounts supplier record. An order may show agreed terms; the bill's due date decides. | `ADR-018:57` |
| S5 | Prepayments: Purchase asks; Accounts pays with C-25 (or a payment on account where no prepayment invoice exists, NO and IS); the final bill deducts it. | `ADR-018:28`; C:273, C:289 |
| S6 | One order belongs to one company; no order spans companies. | `RULES.md:121-128`; `ADR-018:49` |
| S7 | Commitment mechanics follow ADR-022 D11: reserve on approval, the order replaces the requisition, the bill consumes. | `ADR-022:199-205`, `:259` |
| S8 | Approvals use the shared approval model with kinds registered in user-service; no Purchase-only approval engine. | AL:47 (L-6), AL:71-117 |
| S9 | Nobody approves a record they submitted; the Owner may, logged. | `standard-roles.md:49-52` |
| S10 | Order lines carry the shared dimensions from the first slice. | `ADR-021:79` |
| S11 | Purchase returns and replacement deliveries are Purchase's; returns move stock through Inventory at the receipt's cost. | `design-brief-common.md:56`; INV §5 (INV:634) |
| S12 | Supplier quick add from Purchasing creates the supplier in Accounts without bank details. | `ADR-018:24`, `:137` |

### 7.2 Decisions

**Critical** = money or posting, statutory, product direction, rights, or approved scope. **Non-critical** =
everything else.

1. **The goods receipt document (critical: approved scope, ADR-018).** INV decision 8 gave the Receipt to Inventory;
   `ADR-018:30` still says Purchasing owns the goods receipt. **Recommend:** one document. Purchase's goods receipt
   **is** Inventory's Receipt, with order-line links and Purchase's fields (delivery note, carrier, gate pass).
   Non-stock and service lines are received on the same Receipt with no stock move, reachable with PURCHASING alone,
   as items are (INV decision 1). Purchasing owns the order and the match; Inventory owns the Receipt. Update
   ADR-018:30 to say so. Why: one receipt number for the user and the auditor, one place for GRNI, and the same shape
   INV decision 8 promised ("Purchase's goods receipt ... build[s] on the same documents", INV:923). The alternative, a
   Purchase receipt that creates an Inventory Receipt underneath, gives two documents for one delivery. Reference
   systems (GK): SAP (one material document per goods receipt), Business Central (one posted receipt), D365 (one
   product receipt). Needs Jabran's explicit yes, because ADR-018 is accepted.

2. **Received-not-billed for non-stock and service lines (critical: money).** Options: (a) post at receipt, DR
   expense / CR an accrual account, like SAP for account-assigned orders (GK); (b) post nothing at receipt; at period
   end Purchase lists received-not-billed lines and proposes one auto-reversing accrual journal that a person posts
   (A4 automatic reversal, `accounts-a4.md:140`), like Business Central and most Nordic systems (GK).
   **Recommend (b)**, on a new `ACCRUED_PURCHASES` role, never on GRNI. Why: the monthly accounts are right either
   way; (b) needs no new machine poster in Accounts (ADR-018 lets only Inventory post GRNI, `ADR-018:33`); manual
   journals on GRNI are refused once used (C:291), so GRNI cannot carry the accrual. A company can make the missing
   accrual a blocking close check.

3. **Match tolerances and exceptions (critical: money).** **Recommend:** tolerances for quantity, unit price (%) and
   line amount, per company with overrides per supplier and category. **Default exact**: zero, apart from C's
   per-currency rounding threshold (C:265). A bill outside tolerance **still posts** (the liability and the input VAT
   are real once the supplier invoices) but carries a **payment hold** until a person with the release right accepts
   it, or a late receipt or a debit note closes the gap (then it releases itself). Needs a C amendment (§5.2). Why:
   blocking the posting hides a real liability and delays the VAT deduction; a payment hold stops the money, which is
   the risk. Reference systems (GK): SAP (tolerance keys, invoice posted with payment block), D365 (match status and
   hold), NetSuite (variance approval).

4. **Matched bills without a second Accounts approver (critical: money, approved scope).** C-28 already lets a bill
   from Purchasing post without an Accounts approver when the order or receipt had two people (C:292). Document
   output says inbound e-invoices always become a draft bill a person approves (`accounts-docout.md:174`).
   **Recommend:** a company setting, **off by default**: a bill matched within tolerance to an order approved by two
   people posts through `sourceApproval`, up to an amount the company sets; an inbound e-invoice may then post the same
   way. Everything else waits for an Accounts approver. Why: large customers process thousands of bills a month and
   touchless posting of matched bills is the main saving (GK: Basware, Coupa, SAP); two people still stand behind
   each posted bill. It changes the docout rule, so Jabran decides.

5. **Expected and accrued landed costs (critical: money).** **Recommend:** expected charges on order lines by charge
   type (freight, duty, insurance, handling), with a supplier per charge when known. At receipt, Inventory adds them to
   the stock cost: DR INVENTORY / CR `LANDED_COST_ACCRUAL` (a new protected role, like GRNI). The charge bill clears
   the accrual; any difference goes to stock and COGS as S1. Charges with no estimate use the INV-3 path unchanged.
   Why: FIFO layers and margins are right from the day of receipt, not from the day the forwarder bills, which for
   imports is weeks later. Reference systems (GK): SAP planned delivery costs to a freight clearing account, D365
   estimated charges, Odoo landed costs; Business Central assigns item charges only at invoice, which is the INV-3
   path.

6. **Exchange difference between receipt and bill (critical: money).** C-27 posts the whole of `net − receivedValue`
   to PPV (C:291). With foreign orders that mixes price and exchange rate. **Recommend:** split it. The price
   difference at the receipt-date rate goes to PPV (then S1 moves it to stock and COGS); the difference caused by the
   rate between receipt and bill goes to exchange gain or loss. Why: GRNI is a foreign-currency liability from the
   receipt; IAS 21 puts rate changes on monetary items in profit or loss, not in stock cost (GK, ERP-Q1). Needs a C-27
   amendment with 5.9.

7. **Commitments on stock lines (critical: money, budgets).** A stock line's actual lands on INVENTORY (a balance
   sheet account) at receipt, not on an expense at the bill. **Recommend:** commitments on non-stock, service and
   capex lines whenever the check point is on; on stock lines only when the company turns on "control stock
   purchases", then against the purchase plan (ADR-022 quantity × price lines, `ADR-022:122`). A stock-line commitment
   is consumed at **goods receipt**, by the source reference on Inventory's IV journal line, so it is consumed in the
   posting transaction as ADR-022 asks (`ADR-022:205`). Why: most companies budget expenses, not stock; those that plan
   purchases need the commitment to end when the stock arrives. Reference systems (GK): SAP and D365 commitments on
   account-assigned lines; Funds Management on all lines (public sector).

8. **Approval model and the `PURCHASE_APPROVALS` add-on (critical: rights).** The add-on is "Purchase approvals with
   budget check", off by default (Catalogue:203). **Recommend:** every requisition and order has the Standard
   approval (one approver who is not the requester or buyer) in `PURCHASE_ORDERS`. The add-on unlocks amount bands with
   up to three steps (the AL model, AL:79-80) and the budget check points. Line-manager steps once HR registers a
   resolver; cost-centre owner steps later (AL:48). Why: two people on every purchase is the floor (S9); bands and
   budget checks are what large customers buy. Reference systems (GK): SAP release strategies, D365 workflow, BC
   approval workflows.

9. **When a change order needs approval again (non-critical).** **Recommend:** re-approval when the order's value goes
   above its approved band, rises by more than a company percentage (default 0 %: any increase), or a supplier, a new
   line or an account changes; no re-approval for lower quantities, dates or text. Every change is a new version the
   supplier gets. Why: stops "approve small, raise later".

10. **"No order, no pay" (non-critical).** **Recommend:** a company setting per supplier or category: off (default),
    warn, or refuse bills without an order; the maverick spend report (RP8) always. Why: large buyers enforce it; small
    ones never use orders for utilities or rent.

11. **Receipt tolerances (non-critical).** **Recommend:** over-delivery refused by default (0 %), a company or supplier
    percentage allowed; a short delivery leaves the line open until a person closes it or the delivery date plus N days
    passes (company setting). Why: an over-delivery is a cost nobody approved.

12. **Group purchase agreements (critical: product direction, company boundary).** **Recommend:** agreements owned by
    a parent company and used by its owned companies, feature `GROUP_PURCHASE_AGREEMENTS`, off by default, in the
    first build round (PUR-10). Each company orders, receives, is billed and pays in its own books (S6). The cross-company
    scope ADR from INV-0 covers it; a franchise opts in (RULES §8). Why: large groups buy centrally from day one
    (`large-customer-roadmap.md:7`). Reference systems (GK): SAP central contracts, D365 purchase agreements shared
    across legal entities.

13. **RFQ in the first build round (non-critical).** **Recommend:** yes, a simple RFQ with quote entry, comparison and
    award reason (PUR-3b); no auctions. Why: Pakistani practice and many internal audit rules ask for a comparative
    statement of quotes (GK); it is small.

14. **`SUPPLIER_PORTAL` in the catalogue (non-critical).** It is named "Supplier records and portal" and is on by
    default (Catalogue:204), but supplier records are Accounts' (`ADR-018:24`) and no portal exists. **Recommend:**
    rename it "Supplier portal", default off, not shown as available until IX4 is built (the INV decision 14 pattern
    for `BATCH_SERIAL`); Purchasing's supplier data comes with `PURCHASE_ORDERS`. A catalogue change in PUR-0.

15. **Separation of duties (critical: rights).** **Recommend:** always enforced in the backend: the requester does not
    approve their requisition; the buyer does not approve their order. Company settings (default **warn**, may be
    **refuse**): the receiver is not the buyer; the bill approver is not the buyer or receiver of that order. Accounts'
    own rules stay (bank-detail changes, payments by a second person, C:261, C:269). A conflicts report (RP12) lists
    people who hold conflicting codes. Why: buyer plus receiver plus approver in one person is the classic fraud path;
    small companies cannot always split it, so a warning and a report. Reference systems (GK): SAP GRC rule sets, D365
    segregation of duties rules.

16. **Peppol ordering (non-critical).** **Recommend:** order PDF and e-mail in the first build round (PO6); Peppol BIS
    Ordering and despatch advice Later, after the access point and 5.2 and 5.3 (roadmap:128-141). Why: no ordering duty
    for private businesses in our markets is known (GK); some Nordic public bodies require e-ordering, but they are
    not our customers.

17. **Where the order price comes from, and changing it (non-critical).** **Recommend:** the price is taken in this
    order: a valid agreement (AG1, AG2), then the supplier's price list with quantity breaks (SM3), then the last price
    paid (SM14), else typed. A buyer may change it with the code to maintain orders; a price above the agreed or listed
    price is flagged on the order and in the approval step, so the approver sees it. No separate price-override approval.
    Why: the order approval already puts a second person on the price; the flag makes the change visible. Reference
    systems (GK): SAP and D365 price determination from agreements, then info records or trade agreements.

18. **Drop ship and subcontracting (non-critical).** **Recommend:** drop ship With Sales: the order links to a sales
    order; no stock move; the bill line posts to COGS through the item's account; the supplier's delivery confirmation
    is the receipt. Subcontracting With Manufacturing; the textile outside processor (INV L10) stays Later as Inventory
    placed it. Why: both need the other module's document.

19. **Import shipments (critical: product direction, statutory).** **Recommend:** in the first build round as its last
    slice (PUR-13), feature `IMPORT_SHIPMENTS` off by default: a shipment groups several orders, carries bill of lading
    and customs entry numbers, and collects freight, duty and customs charges for the spread. Letters of credit later
    with Accounts D (MN9). Why: importers are common in both market groups; without it each container is spread by hand.
    It waits for 5.9. Reference systems (GK): SAP and D365 landed cost and shipment modules, Pakistani local ERPs'
    import cost sheets.

20. **Build order (critical: approved scope).** **Recommend:** PUR-0 → PUR-1 → PUR-2 → PUR-3 → PUR-4 → PUR-5 → PUR-6
    → PUR-7 → PUR-9 → PUR-11 → PUR-3b → PUR-10 → PUR-12 → PUR-8 → PUR-13 (§6.2), after Inventory INV-0 to INV-3 at
    least. Why: the order-receipt-bill-return chain first; PUR-8 waits for ADR-022 stage 2; PUR-13 for 5.9.

21. **Inter-company orders (critical: money).** **Recommend:** in the first round Purchase marks an order to a sister
    company (supplier with `linkedCompanyId`, PR-9) and keeps the transfer id; VAT follows the company pair (INV
    decision 13); same-country pairs first. Creating the other company's sales order automatically comes With Sales;
    until then the stock path is INV-4b. Why: it keeps each company's books its own (`ADR-018:49`) and lines up with
    INV-4b.

22. **Who sees purchase prices, and blind receiving (non-critical).** **Recommend:** a price-read code; receivers and
    requesters see quantities only by default; the backend leaves prices out of responses, exports and reports (INV
    decision 18 pattern). Blind receiving (GR13) is a company setting, off by default. Why: large customers hide prices
    from the floor (GK).

## 8. Not verified

- Every GK line, especially: Nordic import VAT mechanics per country; Pakistani import taxes (sales tax and income tax
  at import, goods declaration) and letters of credit; whether income tax withheld at import may ever be stock cost;
  the Pakistani input-tax cross-match with the supplier's return; IAS 21 treatment of GRNI (decision 6); IAS 2 cost of
  purchase (S1); construction reverse charge in FI; ordering duties for public bodies.
- The ERP comparison: vendor documents were not read.
- The volume figures in §4 are assumptions, not customer data.
- The s.73 cash threshold is marked *verify* in C (C:293).
- INV cites the catalogue at older line numbers (INV:27, `EntitlementCatalog.kt:173-178`); on `origin/develop` the
  Inventory features are at Catalogue:181-186 and Purchasing at :199-204. INV's `roadmap:N` citations also point at an
  older roadmap; current lines are used here.
- ADR-022 stage 2 is Proposed; its D-numbers may change when accepted.
- The Peppol BIS Ordering document set and versions (decision 16) were not checked.
- Whether the A2 close checklist can take Purchase rows without a contract change was not checked.

## 9. Fit with the approved Inventory scope

### 9.1 Every "With Purchase" row of the Inventory scope, defined here

| Inventory row | What Inventory says | Purchase defines |
|---|---|---|
| §2.8 boundary (INV:185-186) | Supplier prices and price lists, discounts, item numbers, lead times | SM2-SM6, SM14 (v1) |
| I23 (INV:240) | Supplier item numbers | SM2 (v1) |
| I27 (INV:244) | Returnable packaging with Sales and Purchase | Later (with Sales); no Purchase row in v1 |
| L9 (INV:259) | Goods in transit by Incoterms | GR12 (Later), PO16 field (v1) |
| L10 (INV:260) | Outside processor | PO22 With Manufacturing; L10 stays Later (decision 18) |
| S10 (INV:279), P2 (INV:296) | Suggestions to purchase orders | RQ3 (v1) |
| P7 (INV:301) | Drop shipment and special orders | PO21, PO23 With Sales (decision 18) |
| P9 (INV:303) | Multi-step receiving | GR9 (Later) |
| P14 (INV:308) | Lead time from Purchase | SM5 (v1) |
| C8 (INV:322) | Expected and accrued landed costs | MN2, MN3 (v1), decision 5 |
| C9 (INV:323) | Late bill price corrects stock cost | MT9 (v1), S1 |
| X3 (INV:352) | Intrastat with Sales and Purchase | IX6 With Accounts E |
| §3.9 S2 automation (INV:394) | Auto-receipt from a matching e-invoice or ASN | GR10 (Later): a **draft** receipt a person confirms |
| §5 (INV:630) | Supplier prices, discounts, item numbers, lead times | SM2-SM6 |
| §5 (INV:631) | Requests, orders, goods receipt, three-way matching | RQ1-RQ6, PO1-PO25, GR1, MT1-MT11 |
| §5 (INV:634) | Purchase returns, credit tracking, replacements | RT1-RT5 |
| §5 (INV:635) | Landed costs | MN2, MN3 |
| §5 (INV:637) | Quality inspection | GR8 (Later) |
| §5 (INV:641) | Budget check on stock purchases | MN5, decision 7 |
| §5 (INV:645) | EDI | IX1-IX3, IX5 (Later) |
| §5 (INV:646) | Intrastat | IX6 |

### 9.2 Conflicts found

No conflict with an approved Inventory decision. Three points need wording, none reopens a decision:

1. `ADR-018:30` still names Purchasing as the goods-receipt owner, while INV decision 8 gives the Receipt to
   Inventory. Decision 1 aligns it.
2. The Inventory §3.9 S2 row offers "auto-receipt from a matching supplier e-invoice or ASN". A receipt records a
   physical delivery, so Purchase makes it a draft receipt that a person confirms (GR10). If Jabran meant a posted
   receipt with no person, that needs a decision.
3. Roadmap L.12 says "GRNI clearing moves to Purchasing" (roadmap:207; backlog:242). Under INV decision 8 and C-27,
   Inventory posts GRNI and C clears it; Purchasing only matches quantities. The roadmap row should be reworded (§5.2).

Also noted: INV decision 9 kept PPV as a cost in Inventory's first round and moved the actual-cost correction to
Purchase; S1 does that. INV-3's landed-cost credit side is settled in the INV-0 contract (INV decision 20 note,
INV:1046); decision 5's accrual must use the same spread engine.
