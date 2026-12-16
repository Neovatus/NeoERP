# Purchase scope (draft for Jabran)

Progress notes:
- 2026-12-16 (1): sources read: Inventory scope and its settlement, ADR-018, Accounts C, approval limits, ADR-021 to
  ADR-024, the Org catalogue, the roadmaps and the backlog. Writing §1 to §5.
- 2026-12-16 (2): catalogue, country table, journals, slices and decisions written. Not-verified list done. Ready for
  one fresh review. Citations spot-checked against the files; catalogue counted by script (136 rows).
- 2026-12-16 (3): round 2 for review 1 (`docs/agents/purchase-scope/review-1-opus.md`, P1-P24). New facts read on
  BE `origin/develop` `086a16b79` with `git show` / `git grep` only. Settled items moved to §7.1, decisions renumbered
  (§7.2), joint answers shared with `docs/agents/inventory/inv-0-plan.md`. §10 lists every finding and where it
  changed. Catalogue recounted by script (139 rows).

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
- **How a receipt is checked across two services (settled S23, shared with the INV-0 plan §3.3).** The security
  library checks one module per service: an endpoint's `features` are "the feature codes of the service's module",
  and "an unknown code, or another module's, fails startup" (`BE/shared/neoerp-security/src/main/kotlin/com/neovatus/
  security/web/authz/Endpoints.kt:48-54`). So inventory-service cannot check `PURCHASING.GOODS_RECEIPT` (a BRANCH
  feature, Catalogue:202) on its own endpoints, and should not. Answer: each service checks only its own module.
  Stock lines are received on Inventory's Receipt (INVENTORY needed, INV decision 1, INV:867); when the Receipt
  names an order line, inventory-service calls purchasing-service's internal API (`@InternalEndpoint`, machine token,
  `Endpoints.kt:123-137`), and purchasing-service checks, fresh, PURCHASING and `GOODS_RECEIPT` at the receipt's
  branch, that the order is approved and open, and the quantity against the receipt tolerance. Non-stock and service
  lines are confirmed in purchasing-service (a receipt confirmation, SAP's service entry sheet pattern, GK), so a
  PURCHASING-only company receives them without INVENTORY. The shared library changes once (INV-0b, items only).
- **The Accounts side is already built for Purchasing.** C has a service API for Purchasing: create a bill from a
  goods receipt, a debit note from a purchase return, read suppliers and open items, quick-add a supplier for a person
  (C:291, C-27). A stock line on such a bill posts DR `GRNI` the `receivedValue` and DR or CR
  `PURCHASE_PRICE_VARIANCE` the difference (C:291). GRNI is a protected control kind; manual journals on it are refused
  once used (C:291). A bill from Purchasing waits for an Accounts approver unless the order or receipt already had two
  people (`sourceApproval`, C:292, C-28; the B mirror is `BE/docs/api/accounts-b.md:439`, C-48). Advance payments
  against a supplier's prepayment invoice exist (C:289, C-25). Withholding at payment for Pakistan exists (C:271,
  C-13). C says plainly: "Not in C: purchase orders, goods receipts and quantity matching (Purchasing owns them; C stores
  the links and clears GRNI)" (C:234-235).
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
| RQ2 | Requisition approval through the shared approval model | v1 | One model for all modules (AL §3, AL:71-117); decision 6 |
| RQ3 | Requisitions created from Inventory's reorder suggestions | v1 | INV P2 and S10 (INV:279, :296) |
| RQ4 | Requisitions from material planning (MRP) | With Manufacturing | Needs bills of material (INV P6) |
| RQ5 | Buyer workbench: group approved requisitions into orders by supplier, price and date | v1 | Without it every requisition is one order |
| RQ6 | Request for quotation to several suppliers, quote entry, side-by-side comparison, award with a reason | v1 | Pakistani practice asks for a comparative statement of quotes (GK); large customers audit awards; decision 11 |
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
| PO3 | Order approval: Standard two-person always; amount bands with `PURCHASE_APPROVALS` | v1 | Decision 6 |
| PO4 | Change orders with numbered versions and re-approval rules | v1 | The supplier and the auditor need to see what changed; decision 7 |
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
| PO21 | Drop-ship orders linked to a sales order | With Sales | INV P7 (INV:301); decision 16 |
| PO22 | Subcontracting orders: send components, receive processed goods | With Manufacturing | INV L10 (INV:260); decision 16 |
| PO23 | Special orders: buy for one sales order, through stock | With Sales | Needs sales orders and reservations (INV S6) |
| PO24 | Inter-company orders: the supplier is another company of the group | v1 marker (needs PR-9); the linked sales order With Sales | Decision 18; `ADR-018:49` |
| PO25 | Import orders: shipment with several orders, bill of lading, customs entry, letter of credit | v1 (PUR-13, off by default) | Importers in Pakistan and the Nordics; decision 17 |

### 2.4 Agreements

| # | Feature | Phase | Why |
|---|---|---|---|
| AG1 | Blanket orders: agreed quantity or value over a period, release orders against them | v1 | Standard in every compared system (GK) |
| AG2 | Price agreements: contract prices and validity, no quantity | v1 | Feeds SM3; most framework agreements are prices only |
| AG3 | Group agreements negotiated once and used by several companies of a group | v1, feature off by default, after the ADR-036 section is accepted | Decision 10; large customers from day one; crosses the company boundary, so it needs its own ADR-036 section (§4) |
| AG4 | Contract records: documents, renewal and expiry alerts | Later | With attachments; AG1 and AG2 carry dates and alerts first |
| AG5 | Supplier rebates and volume bonuses, paid after the period | Later | Common in Nordic retail chains (GK); needs a rebate accrual design |
| AG6 | Consignment agreements (supplier-owned stock in our store) | Not planned | INV L6 is Not planned (INV:256); revisit together |
| AG7 | Scheduling agreements with delivery call-offs | With Manufacturing | A production planning tool |

### 2.5 Receiving

| # | Feature | Phase | Why |
|---|---|---|---|
| GR1 | Goods receipt of stock lines against order lines on Inventory's Receipt document; partial and several receipts | v1 | INV decision 8 (INV:923); decision 1; S23 (order link checked by purchasing-service) |
| GR2 | Over- and under-delivery tolerances per company, supplier and item | v1 | Decision 9 |
| GR3 | Receipt confirmation of non-stock and service lines in purchasing-service (no stock move; works without INVENTORY) | v1 | Three-way match needs a received quantity; S23; decision 2 |
| GR4 | Receive into a Returns location and release after a check | v1 | INV S14 (INV:283): "kept apart until checked" |
| GR5 | Delivery note number, carrier, vehicle and gate inward pass number on the receipt | v1 (fields) | Pakistani gate passes (GK; INV S19 names gate passes, INV:288) |
| GR6 | Receipt correction before the bill: reverse and receive again | v1 | A wrong count must be fixable before money moves |
| GR7 | Batch, serial and expiry captured at receipt | v1, after INV-9 | INV decision 14 |
| GR8 | Quality inspection with results and sampling | Later | INV §5 places it with Manufacturing `QUALITY_CONTROL` or Purchase receiving (INV:637) |
| GR9 | Multi-step receiving: receive, inspect, put away | Later | INV P9 (INV:303); needs bins (INV L4) |
| GR10 | Receipt drafted from a supplier's despatch advice (ASN) | Later | With IX2 |
| GR11 | Phone scanning at receipt | Later | INV P10 reuses the count scanner later (INV:304) |
| GR12 | Goods in transit: ours before arrival, by Incoterms | Later | INV L9 (INV:259); needs PO16 and an in-transit receipt |
| GR13 | Blind receiving: the receiver does not see the ordered quantity | v1 (company setting, off) | Stops "receive what was ordered"; S20 |
| GR14 | Printed goods received note | With Inventory | INV P13 (INV:307), with document output |

### 2.6 Matching and bills

| # | Feature | Phase | Why |
|---|---|---|---|
| MT1 | Bill from a receipt: Purchasing creates the bill through C's service API | v1 | C:291 (C-27) |
| MT2 | Match a bill typed in Accounts, or received as an e-invoice, to the order and receipt | v1 | One bill, one place to enter it; decision 3 |
| MT3 | Two-way match: order to bill (services, non-stock) | v1 | Standard (GK) |
| MT4 | Three-way match: order, receipt and bill | v1 | `ADR-018:41` "Quantity matching is Purchasing's" |
| MT5 | Tolerances: unit price %, line amount, and quantity on non-stock and service lines; per company, supplier and category (stock-line quantity follows S13) | v1 | Decision 3 |
| MT6 | Match exceptions (price or amount outside tolerance): the bill posts with a payment hold until someone with the right releases it; a stock line billed above the received quantity waits as a draft instead (S13) | v1 (needs a C amendment) | Decision 3; S13 |
| MT7 | Bills typed in Accounts or received as e-invoices, matched three-way within tolerance, post without a second Accounts approver (Purchasing-created bills already do under C-28) | v1, off by default | Decision 4 |
| MT8 | The e-invoice's order reference (BT-13) used to match automatically | v1 (after 5.3) | Inbound e-invoices become draft bills with lines, dates and payment reference but no order reference (docout C-21, `accounts-docout.md:212`); the §5.2 row "order reference on bill lines" adds it. (`accounts-docout.md:205` is the mapping for invoices we send.) |
| MT9 | Price difference on a stock line corrects stock cost (on-hand share) and COGS (sold share) | v1 | INV C9 (INV:323); settled S1 |
| MT10 | Rate difference between receipt and bill goes to exchange gain or loss | v1 (with 5.9) | S15 (IAS 21) |
| MT11 | "No order, no pay" policy per company, supplier or category | v1 (setting, off) | Decision 8 |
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
| MN3 | Expected charges accrued at receipt into stock cost on the landed-cost clearing role; cleared by the charge bills | v1 | S14 (INV decision 9); the role is INV-0 J3 |
| MN4 | Period-end accrual for received-not-billed non-stock and service lines, and stock lines of companies with valuation off | v1 | Decision 2; S17 |
| MN5 | Commitments to budgets at requisition and order (ADR-022 stage 2) | v1, check points off by default | `ADR-022:259`; decision 5 |
| MN6 | Payment terms read from the Accounts supplier; early-payment discount shown on the order | v1 (read) | `ADR-018:57`; the discount is taken in C (C:288) |
| MN7 | Pakistan withholding shown on the order as an estimate | Later | Withholding is at payment (C:271); a cash-planning aid only |
| MN8 | Cash-flow forecast from open orders | Later | With Accounts D and the reporting layer |
| MN9 | Letters of credit for imports (margin, bank charges, retirement) | Later (with Accounts D) | Pakistani import practice (GK); bank side is D's |
| MN10 | GRNI: Inventory posts at receipt, C clears at the bill | v1 (C built; Inventory INV-3) | `ADR-018:41`; C:291; INV §4.2 |
| MN11 | Charges paid without a supplier bill (PK duty and taxes on the goods declaration, paid by PSID; any customs duty paid straight to the customs authority where no forwarder bills it; GK), linked to receipts or a shipment and spread like a charge bill | With Accounts D | Accounts D owns bank-out lines (AL:29-30: D adds kind `BANK_OUT`); the line debits the landed-cost clearing role of INV-0 J3; §5.1 |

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
| RP12 | Separation-of-duties conflicts, including the person who created the supplier | v1 | Decision 13 |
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
| IX1 | Peppol BIS Ordering: order and order response | Later | Decision 14; document output leaves orders to Purchasing (`accounts-docout.md:170`) |
| IX2 | Peppol despatch advice | Later | With GR10 |
| IX3 | Peppol catalogue from suppliers | Later | With SM3 import |
| IX4 | Supplier portal: the supplier sees orders, confirms, uploads invoices | Later | Decision 12 |
| IX5 | Public API and EDI for suppliers | Later | Waits for the public API platform ADR (roadmap:28) |
| IX6 | Intrastat arrivals (SE, DK, FI) | With Accounts E | INV X3 (INV:352); fields on items in v1 |
| IX7 | Pakistan input-tax register (Annex-A) | With Accounts E | `BE/docs/api/accounts-e.md:88`; backlog:277 |
| IX8 | Pakistan supplier STRN and ATL status at bill approval | With Accounts (built) | C:284 (C-20) |
| IX9 | Import of price lists, open orders and agreements (CSV or Excel, check then confirm, refusals per row) | v1 | Large customers start with thousands of prices and open orders |
| IX10 | Audit trail of every change, with before and after | v1 | Module definition of done (`App/docs/module-sequence.md:61`) |
| IX11 | Retention of purchase documents per country | v1 | Pack retention rules (INV X4) |
| IX12 | Construction reverse charge on purchases (SE, FI) | With Accounts (tax codes) | SE domestic reverse charge is in E (`accounts-e.md:69-70`); FI is GK |
| IX13 | Pakistan Annex-H1 stock statement for commercial importers: import and purchase quantities by HS code feed it | With Accounts E (report: Inventory X8, INV:357) | Purchase supplies receipts by goods declaration and HS code; filing is E's (Fable flag 8; SRO 55(I)/2025, GK for ERP-Q1) |

### 2.12 Large multi-company

| # | Feature | Phase | Why |
|---|---|---|---|
| LG1 | A central buying company buys and resells to group companies (linked inter-company) | With Sales (and INV-4b) | Decision 18 |
| LG2 | Rights per branch and stock location (`GOODS_RECEIPT` is branch-scoped) | v1 | V41:128 |
| LG3 | Approval limits per branch or cost centre | Later | AL-D10: per company only in v1 (AL:33-34) |
| LG4 | Cost-centre owner approval steps | Later | No cost-centre owners exist (AL:48, L-7) |
| LG5 | Line-manager approval steps | With HR | The step type exists; HR must register a resolver (AL:48) |
| LG6 | Volumes: keyset lists, stored totals, search | v1 | ADR-024 D3 (`WS/docs/drafts/ADR-024-data-at-scale.md:60`) |
| LG7 | Separation-of-duties rules enforced in the backend | v1 | `standard-roles.md:49-52`; S9; decision 13 |
| LG8 | Attest flow for supplier invoices without an order: the bill is routed to the cost-centre or project owner before the Accounts approval (the main purchase-to-pay control in Visma, Tripletex and Fortnox, GK) | With Accounts | Bills keep today's two-person rule (AL:30-31) and Accounts has no cost-centre owners yet (AL:48, L-7); it needs the `COST_CENTRE_OWNER` step resolver |

### 2.13 Count

| Phase | Count |
|---|---|
| v1 | 84 |
| Later | 30 |
| With another module | 22 |
| Not planned | 3 |
| **Total** | **139** |

v1 by group: SM 10, RQ 5, PO 18, AG 3, GR 8, MT 11, RT 5, MN 7, RP 10, SV 1, IX 3, LG 3.

### 2.14 Cross-module map

| Feature | Owner | Purchase provides | Depends on | Phase |
|---|---|---|---|---|
| Supplier record, tax ids, bank details, terms | Accounts C | Quick add from Purchasing (SM9) | Built (C:260-261, C:291) | Built |
| Bills, debit notes, GRNI clearing, price variance | Accounts C | Source links, `receivedValue`, match result, hold flag | C amendments (§6.1) | v1 |
| Supplier payments, advances, withholding | Accounts C | Payment request with order reference (MN1) | Built (C:269, C:271, C:289) | Built |
| Receipt document, stock move, GRNI credit | Inventory | Order line link, expected price and charges | INV-3 | v1 |
| Landed-cost spread engine and the clearing role | Inventory (INV-3); role in PACK-INV (INV-0 J3) | Expected and accrued charges (MN2, MN3) | INV-3; C's landed-cost line kind (§5.2) | v1 |
| Charges paid without a supplier bill (MN11) | Accounts D (bank-out line) | Link to receipts or shipment | D's `BANK_OUT` kind (AL:29-30) | With Accounts D |
| Reorder suggestions | Inventory (INV-7) | Turns them into requisitions or orders (RQ3) | INV-7 | v1 |
| Budget control: check, reserve, release, consume | Accounts (ADR-022 stage 2) | Check points and source references (MN5) | ADR-022 stage 2 accepted (ADR-022:7) | v1 |
| Approval model, stand-ins | Shared model and user-service | Kinds `PURCHASE_REQUISITION`, `PURCHASE_ORDER` (AL:47, L-6) | AL built | v1 |
| Order PDF and e-mail | Document output (5.1) | Order content | roadmap:139 | v1 |
| Peppol orders and despatch advice | Purchasing, on the access point | Order data | Access point (roadmap:128-129) | Later |
| Inbound e-invoices | Accounts (docout C-21) | Matching by order reference | 5.3 (roadmap:141) | v1 after 5.3 |
| Drop ship, special orders, inter-company sales side | Sales | Linked purchase order | Sales scope | With Sales |
| Subcontracting, MRP, quality inspection | Manufacturing | Subcontract order | Manufacturing scope | With Manufacturing |
| Capex orders | Accounts AC-FA | Order line to an asset | AC-FA (roadmap Phase 5b) | With fixed assets |
| Intrastat arrivals, Annex-A, Annex-H1 (IX13) | Accounts E (Annex-H1 data: Inventory X8) | Order and receipt data, goods declaration numbers | E | With Accounts E |
| Attest flow for bills without an order (LG8) | Accounts | — | Cost-centre owner resolver (AL:48) | With Accounts |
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
| PO25, MN2, MN3, MN9, MN11 | PK | Duty, sales tax at import and income tax withheld at import paid on the goods declaration by bank payment (PSID), not through a supplier bill (GK); letters of credit through the bank (GK) | Sales tax at import is claimable input tax (GK). Income tax withheld at import (s.148) **depends on the importer type**: for commercial importers it is generally a minimum tax, not fully adjustable, so it may be a cost; for others an advance tax (GK, ERP-Q1 must confirm whether any part may enter stock cost). Value-addition sales tax at import: same check (GK) | Goods declaration totals vs charges spread (charge bills and MN11 payments) and LC retirement | Landed cost per shipment | Shipment cost sheet from the declaration |
| IX6 | SE, DK, FI | None | Intra-EU acquisitions by reverse charge; Intrastat arrivals above the threshold (GK) | Intrastat arrivals vs EU acquisitions on the VAT return | Intrastat draft (Accounts E) | Draft from posted receipts and bills |
| IX6 | NO, IS | None | No Intrastat (EEA, not EU; Catalogue:37-38) | — | — | — |
| GR1, GR3, MN10 | All | None | None on the receipt | GRNI per receipt line = received not billed (`ADR-018:41`); stock receipts only | GRNI ageing (RP3, Inventory) | Draft receipt from a despatch advice later (GR10); a person confirms |
| MT1-MT6 | All | Bills on hold are not offered for payment | Tax on the bill as C decides it (C:265); the tax point of a bill posted late stays its own (`taxPointDate`, C-5, C:263) | Order = receipt = bill within tolerance; GRNI cleared by `receivedValue`; a stock line never billed above the received quantity (S13) | Match exceptions (RP7); bills awaiting receipt | Automatic match on order reference; a bill awaiting receipt becomes submittable when the receipt posts (S13) |
| MT7 | All | Posted bills become payable | — | Purchasing-created bills: C-28 as approved (two people on the order or receipt). Bills typed in Accounts or e-invoices: only three-way matches, where a receiver other than the buyer confirmed the goods or service (decision 4) | Bills posted by match | Posting of matched bills (off by default, decision 4) |
| MT8 | NO | None | Receiving e-invoices is a duty from 2030-01-01 (`accounts-docout.md:160-161`) | Inbound e-invoice to order | Received invoices not matched | Match by BT-13 order reference |
| MT8 | SE, DK, FI, IS | None | Peppol, NemHandel and Finvoice receipt (`accounts-docout.md:151-156`) | As NO | As NO | As NO |
| MT8 | PK | None | FBR Digital Invoicing is a seller duty; the buyer receives a PDF or a printed invoice (GK) | Bill vs order | As NO | Typed or imported bill matched to order |
| MT9, MT10 | All | None | None | PPV nets to zero per receipt line for FIFO and average items, returns after the bill included (S1, S16); FX difference to exchange gain or loss (S15) | Price variance (RP5) | Inventory posts the cost correction on `accounts.purchase_bill.posted` (`ADR-018:78`) |
| RT1-RT4 | All | Credit is used in the next payment or refunded (C:287, C-23) | Debit note tax as C-10 (C:268) | Returns not credited = GRNI debit per supplier | Open returns (RT4) | Debit note drafted from the return |
| RT2 | PK | As All | Input tax adjustment inside the pack's credit-note window (C:268) | As All | As All | Warn before the window closes |
| MN1 | SE, DK, FI | Advance paid by Accounts against the prepayment invoice | Input VAT on the advance at the later of payment and invoice date (C:289) | Advance deducted on the final bill (C:289) | Open advances per order | Payment request when the order is approved |
| MN1 | NO, IS | Advance as a payment on account (C:273) | No VAT on advances (C:289) | As SE | As SE | As SE |
| MN1 | PK | Advance against the prepayment invoice | Input tax at the prepayment invoice date (C:289); withholding at payment (C:271) | As SE | As SE | As SE |
| MN4 | All | None | Accrued costs in the period's accounts | Accrual = received not billed (non-stock and service; stock lines too when valuation is off, S17) at period end; reversed on day one of the next period (`BE/docs/api/accounts-a4.md:140`) | Received not billed, non-stock | Accrual journal proposed at period end; a person posts it |
| MN5 | All | None | None | Commitments + actuals ≤ budget (`ADR-022:192`) | Commitments vs budget (RP9) | Reserve on approve, release on close, consume at posting (`ADR-022:199-205`) |
| MN6 | NO, SE, DK, FI | Payment reference from the bill (KID, OCR, FIK, viite, RF; C:286) | — | — | — | Terms and reference copied to the bill |
| PK cash rule | PK | Payment channel recorded (C:293) | Purchases above the s.73 threshold paid in cash lose input tax (C:293, threshold *verify*) | Bills vs payment channel | Cash-paid purchases above the threshold | Warn on the order when the supplier is usually paid in cash |
| IX9-IX11 | All | None | Retention per country (INV X4) | — | — | Import with refusals per row |
| All others: SM2, SM5-SM12, SM14, RQ7-RQ11, PO6-PO10, PO12-PO24, AG1, AG3-AG7, GR2, GR4-GR14, MT11-MT14, RT5, RT6, MN7, MN8, RP1-RP14 (as listed), SV1, SV2, IX1-IX5, IX7, IX8, IX12, LG1-LG8 | All | None beyond the bill and payment in C | None beyond the rows above | Covered by the rows above where they post | Their own report rows (§2.9) | None in v1 beyond the rows above |

## 4. Large multi-company needs

- **One purchase order belongs to one company.** Books belong to companies (`WS/docs/domain/RULES.md:121-128`) and one
  company never posts into another's books (INV S3c-1, INV:483). So an order never has lines for two companies. This is
  settled (S6).
- **Central purchasing**, three models seen in practice (GK):
  1. **Group agreements, local orders** (decision 10): a parent negotiates once; each company orders, receives, is
     billed and pays in its own books. Feature `GROUP_PURCHASE_AGREEMENTS`, company scope, off by default, the parent's
     switch counts and a franchise opts in (RULES §8, `RULES.md:154-167`). **This is a change of the company
     boundary, not a fit inside it.** The agreement names a supplier (a party) and carries prices (values). ADR-018
     says "No sharing of parties across companies in v1" and "Two companies that deal with the same firm hold two
     independent records" (`BE/docs/adr/ADR-018-parties-and-ledger-documents.md:48`), and any cross-company view
     "needs its own audited capability" (`ADR-018:96`). The INV-0 outline of ADR-036 lets only item master data and
     the category tree cross, "never stock, cost, values, journals or parties" (INV-0 plan §3.6, item 2). So the
     agreement cannot ride on the item-catalogue ADR as drafted. It needs its own ADR-036 section, decided apart from
     the item catalogue (decision 10): what crosses (agreement header, item lines, prices, validity, and the
     supplier's normalised tax id, never the parent's supplier id); how each member resolves its own supplier record
     (by normalised tax id, the existing guard, `ADR-018:47`; no match → a person in the member creates it by quick
     add, without bank details); who sees the prices (holders of the price-read code in each member, S20); audit
     (every member read through the share table is audited, ADR-018:96). Inside today's boundary a group can still
     copy agreements company by company through the import (IX9) by a person who is a member of both companies;
     that is the fallback until the section is accepted.
  2. **Buy and resell**: a central buying company buys and resells to the others with linked inter-company documents
     (LG1). Each company posts its own documents (`ADR-018:49`). The sales side is Sales'; the stock side is INV-4b.
  3. **One order for several companies**: refused, see above.
- **Inter-company orders** (PO24, decision 18): when the supplier record carries `linkedCompanyId` (PR-9,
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
  create and approve, order create, approve, send and close, agreement maintenance, price maintenance, receipt
  confirmation of non-stock and service lines, release of a match hold, settings; a **price-read code** so receivers
  and requesters can work without prices (S20, the INV decision 18 pattern: the backend leaves values out, not only
  the app). A stock receipt against an order has **one** code, Inventory's `INVENTORY.RECEIPT.CREATE` on the one
  Receipt document (INV-0 plan §3.4); Purchase adds no second code for it, and its order link is checked by
  purchasing-service's internal API (S23). Branch-limited
  access follows the platform lane (INV §7). The Owner gets every code (`standard-roles.md:296`).
- **Separation of duties** (S9, decision 13). The backend already refuses "approve what you submitted" where money or
  approval is involved (`standard-roles.md:49-52`), with the Owner rule of the 4.11 switch (S9). Purchase adds the
  purchase-to-pay chain: **supplier creator**, requester, buyer, receiver, bill approver, payer and supplier-bank
  changer. The supplier creator is in the chain because a buyer with quick add (SM9 needs
  `ACCOUNTS.SUPPLIER.CREATE`, `ADR-018:90`) could create a supplier and then order from it, the classic fake-supplier
  path (GK). Two links are enforced always; the rest are company settings with a conflicts report (RP12).
- **Entitlement.** The four catalogued features map as: `PURCHASE_ORDERS` → RQ, PO, AG, MT, RT, MN; `GOODS_RECEIPT`
  (branch) → GR at that branch, checked by purchasing-service on its receipt confirmations and on the order-link
  call from Inventory's Receipt (S23); `PURCHASE_APPROVALS` (add-on) → amount bands and budget check points
  (decision 6); `SUPPLIER_PORTAL` → IX4 (decision 12). Proposed new rows, company scope, off by default as
  large-customer features are (`large-customer-roadmap.md:11`): `GROUP_PURCHASE_AGREEMENTS` (decision 10) and
  `IMPORT_SHIPMENTS` (decision 17). Their kind (included or add-on) and the timing of the PURCHASING
  `implemented` flip follow Jabran's answer to INV-0 J1, applied the same way: the module flips when its first
  functional slice (PUR-1) merges, every feature `released = false` until its slice ships. A company with PURCHASING
  and without INVENTORY buys non-stock and service items only (INV decision 1, INV:867-879) and receives them on
  Purchasing's receipt confirmation; stock items need INVENTORY.

## 5. Links to Accounts, Inventory and Budgets

### 5.1 Who posts what, and when

Purchase itself posts **no journal**. It decides when; Accounts decides whether a document is valid and posts it
(`ADR-018:39`); Inventory posts stock value (`ADR-018:40-41`). Account roles below are pack roles: `GRNI` (2450,
`accounts-packs-2026-2.md:267`; SE 2449, `se-bas.csv:82`), `PURCHASE_PRICE_VARIANCE` (4396, `:283`; SE 4968),
`SUPPLIER_ADVANCES` (1480, `:250`), `PURCHASES_DEFAULT` (4300, `:279`), `INVENTORY_ADJUSTMENT`
(`BE/services/accounts-service/src/main/resources/packs/2026.2/account-roles.csv:40`). Two roles are new and need a
pack edition: **`LANDED_COST_CLEARING`**, the one landed-cost role shared with Inventory (asked once, INV-0 plan J3;
it replaces this draft's earlier `LANDED_COST_ACCRUAL`), and `ACCRUED_PURCHASES` (decision 2; accounts exist without
a role, for example SE 2990, `se-bas.csv:122`, base 2960, `accounts-packs-2026-2.md:461`).

**Companies with stock valuation on** (the default, INV decision 6):

| Event | Who posts, journal | DR | CR | When |
|---|---|---|---|---|
| Requisition or order approved | Nothing posts; Accounts records a commitment if the check point is on | — | — | On approval (`ADR-022:200`) |
| Order changed or closed | Commitment replaced or released | — | — | On change or close (`ADR-022:200-201`) |
| Goods receipt, stock line | Inventory, IV (INV §4.2) | INVENTORY at order price × receipt-date rate | GRNI | Receipt date |
| Goods receipt, expected charges (S14) | Inventory, IV | INVENTORY (charge share) | LANDED_COST_CLEARING (per charge type and receipt) | Receipt date |
| Receipt confirmation, non-stock or service line | Nothing (decision 2) | — | — | — |
| Bill, matched stock line (billed quantity ≤ received not billed, S13) | C, PI (C:291) | GRNI `receivedValue`; PPV the unit-price difference at the receipt rate; exchange difference (S15); input VAT; non-deductible tax added to the PPV line with its own tag (S18) | AP_CONTROL | Bill posting |
| Bill, stock line billed above the received quantity | Nothing: the bill stays a draft "awaiting receipt" (S13) | — | — | Becomes submittable when the receipt posts |
| Bill posted, price difference on a FIFO or average item (S1) | Inventory, IV, on `accounts.purchase_bill.posted` (`ADR-018:78`) | INVENTORY (on-hand share), COGS (sold share) | PPV (or the reverse) | Same day as the bill |
| Bill, non-stock or service line | C, PI | The order line's account and dimensions; input VAT | AP_CONTROL | Bill posting; consumes the commitment (`ADR-022:205`) |
| Charge bill line, estimated or not (C's new landed-cost line kind, §5.2) | C, PI | LANDED_COST_CLEARING the charge net (account by role, never picked by a person); input VAT | AP_CONTROL | Bill posting |
| Charge paid without a supplier bill (MN11, With Accounts D) | D, bank-out line of the same landed-cost kind | LANDED_COST_CLEARING the charge; claimable import tax to input tax (PK, GK) | Bank | Payment date |
| Charge spread (Inventory, on the charge line's event): billed or paid minus estimated for that receipt | Inventory, IV | INVENTORY (on-hand share), COGS (sold share) | LANDED_COST_CLEARING (or the reverse when the estimate was higher) | Same day |
| Return before the bill | Inventory, IV | GRNI (received unit value) | INVENTORY | Return date |
| Return after the bill (S16), Inventory side | Inventory, IV | GRNI (received unit value × returned quantity); PPV (the S1 correction per unit × returned quantity); INVENTORY_ADJUSTMENT (the landed-cost share of the returned units, which the supplier does not refund) | INVENTORY at that receipt line's corrected unit cost (exact cost reversal, FIFO and average) | Return date |
| Return after the bill, debit note | C, PD (C-10, C:268) | AP_CONTROL | GRNI at the bill line's received unit value; PPV for the rest | Debit note date |
| Prepayment | C, PY (C:289) | SUPPLIER_ADVANCES, input VAT where due | Bank | Payment approval |
| Prepayment deducted | C, PI (C:289) | AP_CONTROL | SUPPLIER_ADVANCES, input VAT (negative base) | Final bill |
| Period end: received not billed, non-stock and service | A person posts a JV with automatic reversal (`accounts-a4.md:140`), drafted from Purchase's list (decision 2) | The order line's expense account and dimensions | ACCRUED_PURCHASES | Last day of the period; reversed on the first day of the next |

GRNI for stock lines needs no period-end accrual: Inventory already credits it at receipt.

**Worked numbers for a return after the bill (S16; FIFO, one receipt line).** Receipt 100 units at 10: DR INVENTORY
1 000 / CR GRNI 1 000. Sale of 40: DR COGS 400 / CR INVENTORY 400. Bill 100 at 11 = 1 100: DR GRNI 1 000, DR PPV
100 / CR AP 1 100. S1 correction: DR INVENTORY 60 (60 on hand × 1), DR COGS 40 / CR PPV 100. Return of 20 after the
bill: Inventory DR GRNI 200, DR PPV 20 / CR INVENTORY 220; C's debit note for 20 at 11: DR AP 220 / CR GRNI 200, CR
PPV 20. Result: GRNI 0; PPV 0; INVENTORY 440 = 40 units × 11; COGS 440 = 40 × 11; AP 880 = 80 × 11. With an
expected freight of 1 per unit accrued at receipt and still on the returned units, Inventory also credits INVENTORY
20 and debits INVENTORY_ADJUSTMENT 20. The plan step of PUR-6 repeats this with an average-cost item.

**Companies with stock valuation off** (INV decision 6; S17). The receipt still records quantity and cost (INV
decision 6, Fable's change), but no stock journal posts, so GRNI is never credited and a GRNI bill line would leave
GRNI in debit.

| Event | Who posts, journal | DR | CR | When |
|---|---|---|---|---|
| Goods receipt, stock line | Nothing posts; quantity and cost recorded | — | — | Receipt date |
| Bill, stock line | C, PI, an ordinary line (not the GRNI line kind): the item category's purchase account, else `PURCHASES_DEFAULT` | Purchase account; input VAT | AP_CONTROL | Bill posting |
| Charge bill | C, PI, an ordinary line on the charge type's account (freight in, duty) | Charge account; input VAT | AP_CONTROL | Bill posting |
| Period end: received not billed, stock lines | As the non-stock row above (decision 2) | Purchase account | ACCRUED_PURCHASES | Last day of the period, reversed next day |
| Period end: stock value change | Inventory's journal from the count valuation (INV decision 6; one of the two named exceptions of INV decision 22) | INVENTORY or stock change | the other | Period end |

S1, S14 and the landed-cost spread do not apply. The bill line's kind follows the receipt line it clears: a receipt
line that credited GRNI (posted while valuation was on) is cleared by a GRNI line, a receipt line posted while
valuation was off by an ordinary line, so a switch at a period start (INV decision 6) leaves no GRNI stranded.

### 5.2 Changes Accounts must make

| Change | Where | Why |
|---|---|---|
| Payment hold on a bill: set and released by Purchasing (with a reason and the releaser), shown in C; held bills not offered for payment and refused at payment approval | C amendment | Decision 3 |
| Order and order-line reference on bill lines from Accounts (typed or e-invoice); inbound draft bills today carry no order reference (`accounts-docout.md:212`) | C amendment, docout C-21 | MT2, MT8 |
| A stock (GRNI) bill line is refused at submit when its quantity is above the received-not-billed quantity of its receipt lines; the draft shows "awaiting receipt" and lists the missing quantity | C amendment (C-27) | S13 |
| C-27 split: unit-price difference at the receipt rate to PPV; rate difference to exchange gain or loss | C amendment, with 5.9 | S15 |
| C-21 on a GRNI line: the non-deductible tax is added to the PPV line with tag `NON_DEDUCTIBLE` (C-9 gives a GRNI line no account of its own, C:267; C-21 adds it to "the line's cost", C:285) | C-9 / C-21 wording | S18 |
| A new line kind `LANDED_COST` beside `NORMAL`, `ADVANCE_DEDUCTION`, `GRNI` (`V31__c_payables.sql:598`): linked to receipt lines or a shipment, charge type, posts to `LANDED_COST_CLEARING` by role, never picked by a person (as the GRNI check, `V31:644-648`); a C-6 exception like the GRNI one (C:264) | C amendment (C-6, C-27), built with ACC-STOCK-LINES for INV-3 | S14, INV-0 J3 |
| Valuation off: Purchasing creates ordinary bill lines for stock (not the GRNI kind), by the rule of the receipt line | C-27 wording | S17 |
| `sourceLineId` points to the Inventory Receipt line, which carries the order line | C-27 wording | INV decision 8; decision 1 |
| C-28 is unchanged for Purchasing-created bills. If decision 4 is approved: a bill typed in Accounts or an inbound e-invoice that is matched three-way within tolerance may post without an Accounts approver, below a company amount | docout C-21 wording (`accounts-docout.md:174`) and a new C rule beside C-28 | Decision 4 |
| New roles `LANDED_COST_CLEARING` (protected control kind like GRNI: PAYABLES, BANK and Inventory's machine client only; manual journals refused once used) and `ACCRUED_PURCHASES` | Pack edition (PACK-INV) | Decision 2, INV-0 J3 |
| Close checklist rows (A2): "bills awaiting receipt" (with the list for a manual accrual where control of the goods has passed, GK), "landed-cost estimates not billed for more than N days", "charges billed or paid and not spread", "open match exceptions"; for non-stock "accrual not posted" as a warning. Received-not-billed stock ageing is Inventory's GRNI row (INV §8.7, R11), not a second Purchase row | A2 amendment (INV §8.7 pattern) | Period close |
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
  in the same transaction when it carries the source reference (`ADR-022:200-205`, `:259`). Stock lines: decision 5.
- Foreign orders reserve at the order's rate; the bill consumes the posted amount; the difference is released
  (`ADR-022:236-237`). Open commitments at year end carry forward by default (`ADR-022:324`).

### 5.5 Inventory

- Purchase's goods receipt of stock lines is Inventory's Receipt with order-line links (decision 1, S23). Inventory
  posts the IV journal; Purchase keeps received, billed and returned quantities per order line from Inventory's and
  Accounts' events (ADR-019 relay, `ADR-018:78-79`), including `inventory.receipt.reversed` for GR6 (reserved in the
  INV-0 contract, INV-0 plan §3.6).
- The order link is checked by purchasing-service, not by inventory-service (S23): Inventory's Receipt calls
  purchasing-service's internal API with the company, branch, order lines, quantities and the receiving person;
  purchasing-service checks PURCHASING and `GOODS_RECEIPT` at that branch fresh, that the order is approved and open,
  and the quantity against the receipt tolerance (decision 9), and holds the quantity under the receipt line's
  idempotency key so two parallel receipts cannot both pass the tolerance. A reversed receipt releases it. Before
  Purchase exists the Receipt simply has no order link.
- The Receipt line reserves Purchase's fields from INV-0 (nullable): order-line id, expected unit cost, expected
  charges per charge type, delivery note number, carrier, vehicle, gate pass number, receiver (INV-0 plan §3.6).
- Purchase sends Inventory the expected price and charges per receipt line; Inventory values the receipt (INV §4.2).
- Purchase feeds Inventory's last purchase cost (SM14) and lead times (SM5) for reorder suggestions (INV P14).

## 6. Dependencies and slice order

### 6.1 Before the first Purchase slice

| Needed | Source | For |
|---|---|---|
| Inventory's first build round, INV-0 to INV-9, merged: items, stock ledger, Receipt document, landed-cost engine, reorder suggestions (INV-7, for RQ3), batches (INV-9, for GR7) | INV §9.2 (INV:836-858); INV decisions 14, 20 (INV:1009, :1046) | Every stock receipt; S19 |
| ADR-018 wording for the Receipt (decision 1), Jabran's explicit yes, folded into INV-0e's single ADR-018 amendment | `ADR-018:30` | GR1 |
| C amendments of §5.2 | C:291-292 | MT1-MT10 |
| ADR-022 stage 2 accepted | `ADR-022:7` | PUR-8 only |
| Document output 5.1 | roadmap:139 | PO6 |
| Inbound e-invoices 5.3 (NO first) | roadmap:141 | MT8 |
| Multi-currency 5.9 | roadmap:147 | PO12, MT10, PO25 |
| Posting core 5.13a (Inventory needs it anyway) | roadmap:151 | All stock postings |
| ADR-019 relay consumers | `ADR-018:83` | Status from bills and receipts |
| `linkedCompanyId` (PR-9) | `accounts-f-design.md:47` | PO24 only |
| ADR-036 section for group purchase agreements, accepted by Jabran apart from the item-catalogue part (decision 10) | `ADR-018:48`, `:96`; INV decision 3 | AG3 only |
| purchasing-service internal API for the order-link check, and Inventory's client pinned to it | S23; `Endpoints.kt:123-137` | GR1 |
| Approval kinds `PURCHASE_REQUISITION`, `PURCHASE_ORDER` with the 4.11 Owner flag (`ownerOwnAllowed`) | AL:47 (L-6); `accounts-approval-limits.md:333` | S9 |
| Approval kinds registered in user-service | AL:47 (L-6) | RQ2, PO3 |
| Catalogue change: `SUPPLIER_PORTAL` `released = false` until built (S21), renamed and default per decision 12; two new feature rows (kind per INV-0 J1) | Catalogue:199-204 | PUR-0 |
| Org flips `PURCHASING` to implemented when PUR-1 merges, by INV-0 J1's rule | Catalogue:31 | Agreements can include it |

### 6.2 Slices

| Slice | Holds | Risk |
|---|---|---|
| PUR-0 | Contract: purchasing-service, permission manifest and defaults, roles, events, reporting facts, entitlement mapping (incl. LG2: `GOODS_RECEIPT` per branch), approval kinds with the 4.11 Owner flag, the internal order-link API for Inventory's Receipt (S23), separation-of-duties rules (LG7); the C amendments agreed with the Accounts lead; this scope's decisions applied. Cross-cutting from here on, in every slice's definition of done: audit trail with before and after (IX10), retention per country (IX11), keyset lists and stored totals (LG6), the LG7 checks of the slice's own actions | **security** |
| PUR-1 | Supplier purchasing data, supplier item numbers, units, price lists, discounts, lead times, approved supplier list, procurement categories, imports (SM1-SM9, SM14, IX9); first functional slice, so `PURCHASING` flips to implemented here (INV-0 J1 rule) | **security** (SM9 creates suppliers in Accounts through C's service API, a rights path) |
| PUR-2 | Requisitions with approval; from reorder suggestions; buyer workbench (RQ1-RQ3, RQ5) | security (rights, approvals) |
| PUR-3 | Purchase orders, change orders, approval bands, close and cancel, output by PDF and e-mail, expediting, service orders, inter-company marker (PO1-PO14, PO16, PO17, PO24 marker; PO15 is Later) | security (approvals) |
| PUR-3b | RFQ and quote comparison (RQ6), supplier rating (SV1) | normal |
| PUR-4 | Goods receipt of stock lines on Inventory's Receipt with the order-link check (S23); tolerances; receipt confirmation of non-stock and service lines in purchasing-service; Returns location; receipt reversal; batches at receipt (INV-9 is in the first build round, so it is merged by then); blind receiving (GR1-GR7, GR13) | **money**, security (cross-service check) |
| PUR-5 | Matching: bill from receipt, matching Accounts and e-invoice bills, two- and three-way, tolerances, payment hold, matched-bill posting switch, price-difference cost correction, FX split, "no order, no pay" (MT1-MT11) | **money** |
| PUR-6 | Returns, debit notes, replacement deliveries, supplier credit tracking (RT1-RT5) | **money** |
| PUR-7 | Expected charges on orders, accrual at receipt on `LANDED_COST_CLEARING`, clearing by charge bills, spread of differences (MN2, MN3, RP10) | **money** |
| PUR-8 | Commitments: ADR-022 stage 2 check points, reserve, release, consume (MN5) | **money** |
| PUR-9 | Prepayment terms and payment requests (MN1, MN6) | **money** |
| PUR-10 | Blanket orders, price agreements, group agreements (AG1-AG3) | money (prices), **security** (AG3 crosses companies) |
| PUR-11 | Period end: received-not-billed list and accrual proposal, close checklist rows (MN4) | **money**, statutory |
| PUR-12 | Reports (RP1, RP2, RP4-RP8, RP11, RP12); prices left out by the backend for people without the price-read code (S20) | **security** (rights decide what each report shows) |
| PUR-13 | Import shipments: several orders per shipment, bill of lading and customs entry numbers, shipment cost sheet (PO25), feature off by default | **money**, statutory |
| Later | Peppol ordering and despatch advice, supplier portal, punch-out, onboarding, contracts, rebates, quality inspection, goods in transit, letters of credit, recurring orders, retention money, milestone orders, approval limits per branch | — |
| With other modules | Sales (drop ship, special orders, inter-company sales side), Manufacturing (subcontracting, MRP, scheduling agreements, quality), Fixed assets (capex), Accounts E (Intrastat, Annex-A, Annex-H1), Accounts D (charges paid without a bill), Accounts (attest flow), HR (line-manager steps), reporting (spend, commitments) | — |

Order: PUR-0 → PUR-1 → PUR-2 → PUR-3 → PUR-4 → PUR-5 → PUR-6 → PUR-7 → PUR-9 → PUR-11 → PUR-3b → PUR-10 →
PUR-12 → PUR-8 → PUR-13. Why: the purchase-to-pay chain (order, receipt, bill, return) first, because it is the
money path and everything else hangs on it; landed costs right after, because importers cannot go live on actual cost
without them (INV decision 9 note, INV:978-980); PUR-8 late because it waits for ADR-022 stage 2; PUR-13 last because it
waits for 5.9 and, for letters of credit, Accounts D. Money slices get the money guardrails: a test per finding,
invariant checks before push, the second seat on money and rights. Invariants to add: GRNI per receipt line never
debit; a GRNI bill line's quantity never above the received-not-billed quantity of its receipt lines (S13); PPV per
receipt line nets to zero for FIFO and average items, returns after the bill included (S1, S16); the
`LANDED_COST_CLEARING` balance per receipt (or shipment) equals the estimates posted at receipt not yet billed minus
the charges billed or paid not yet spread, and each of those two parts is never negative; every open commitment
points to an open source line.

Build start: Purchase is built after Inventory's first build round, INV-0 to INV-9, as approved (INV decisions 14
and 20, S19). RQ3 (reorder suggestions, INV-7) and GR7 (batches, INV-9) are therefore not waiting on anything.

## 7. Decisions for Jabran

### 7.1 Settled from our rules or the law (no question)

GK in a source cell means the law or practice point is general knowledge and goes to the country accountant
(ERP-Q1) before it drives a build; the rule itself already follows from the approved sources named beside it.

| # | Settled | Source |
|---|---|---|
| S1 | On FIFO and average items, the bill's price difference moves into stock (on-hand share) and COGS (sold share); the PPV account nets to zero per receipt line. PPV stays a real result only for standard cost, which comes with Manufacturing. | `ADR-018:78` ("Inventory adjusts valuation"); INV decision 9 ("actual-cost correction of the on-hand share come with Purchase v1", INV:976-977); IAS 2 cost of purchase (GK) |
| S2 | GRNI for stock: Inventory credits it at receipt; C clears it at the bill; Purchasing matches quantities. | `ADR-018:41`; C:291; INV decision 8 |
| S3 | Purchasing never stores supplier names, tax ids or bank details; it reads them from Accounts. | `ADR-018:55`, `:61` |
| S4 | Payment terms and default accounts come from the Accounts supplier record. An order may show agreed terms; the bill's due date decides. | `ADR-018:57` |
| S5 | Prepayments: Purchase asks; Accounts pays with C-25 (or a payment on account where no prepayment invoice exists, NO and IS); the final bill deducts it. | `ADR-018:28`; C:273, C:289 |
| S6 | One order belongs to one company; no order spans companies. | `RULES.md:121-128`; `ADR-018:49` |
| S7 | Commitment mechanics follow ADR-022 D11: reserve on approval, the order replaces the requisition, the bill consumes. | `ADR-022:199-205`, `:259` |
| S8 | Approvals use the shared approval model with kinds registered in user-service; no Purchase-only approval engine. | AL:47 (L-6), AL:71-117; `iam.approval_kinds` (`BE/services/user-service/src/main/resources/db/migration/V48__approval_stand_ins.sql:9-21`) |
| S9 | Nobody approves a record they submitted, enforced in the backend: the requester does not approve their requisition, the buyer does not approve their order. The Owner is the audited exception (D-R8) **unless** the company has set the approval kind's `ownerOwnAllowed` flag to false (own-journal switch 4.11): then the Owner's own item is refused, and the "another approver exists" read fails closed. Purchase registers `PURCHASE_REQUISITION` and `PURCHASE_ORDER` with that flag, as INV-0 does for its kinds (INV-0 plan G8). | `standard-roles.md:49-53`, `:368` (D-R8); `BE/docs/api/accounts-approval-limits.md:333` (`ownerOwnAllowed`, 4.11 OD-2); `BE/docs/agents/own-journal-switch/decisions.md:21-22` (OJ-1, OJ-4 fail closed) |
| S10 | Order lines carry the shared dimensions from the first slice. | `ADR-021:79` |
| S11 | Purchase returns and replacement deliveries are Purchase's; returns move stock through Inventory at the receipt line's corrected cost (S16). | `design-brief-common.md:56`; INV §5 (INV:634) |
| S12 | Supplier quick add from Purchasing creates the supplier in Accounts without bank details. | `ADR-018:24`, `:137` |
| S13 | **A stock bill line posts only against received quantity.** Its quantity may not exceed the received-not-billed quantity of its receipt lines. A supplier invoice that arrives before the goods (or bills more than arrived) stays a **draft bill marked "awaiting receipt"**; it becomes submittable when the receipt posts, or is discarded with a reason when the supplier corrects its invoice. A quantity difference is never price variance; only a unit-price difference goes to PPV and through S1. A bill posted later keeps its own VAT tax point. The full solution for goods owned at shipment (Incoterms) is goods in transit, GR12, Later as Inventory placed it (INV L9); until then the close row "bills awaiting receipt" lists them for a manual accrual where control has passed (GK). | INV §9.1 invariant "GRNI cleared only against a posted receipt" (INV:834) and decision 8 (b) (INV:972); C-27 needs `receivedValue` and `source_line_id` (C:291; `V31__c_payables.sql:644-648`); C-5 `taxPointDate` (C:263); review P2, P15 |
| S14 | **Expected charges and accrual at receipt.** Expected charges per order line by charge type (freight, duty, insurance, handling), with a supplier per charge when known; at receipt Inventory adds them to stock cost against the one landed-cost clearing role; charge bills (and charges paid without a bill, MN11) debit that role; Inventory spreads the difference to stock and COGS as S1. Charges with no estimate use the same role through the INV-3 path. The role itself is asked once, in INV-0 plan J3. | INV decision 9: "Purchase later adds expected charges on orders and accrued landed costs" (INV:975-977); INV decision 20 note (INV:1046) |
| S15 | **Exchange difference between receipt and bill.** C-27's `net − receivedValue` is split: the unit-price difference at the receipt-date rate goes to PPV (then S1); the difference caused by the rate between receipt and bill goes to exchange gain or loss. Needs the C-27 amendment with 5.9 (§5.2). | IAS 21: GRNI is a monetary liability, so rate changes go to profit or loss and stock stays at the transaction-date rate (GK, ERP-Q1); C:291 |
| S16 | **Return after the bill.** Inventory credits stock at the receipt line's corrected unit cost and debits GRNI (received value) and PPV (the S1 correction) for the returned quantity, and INVENTORY_ADJUSTMENT for any landed-cost share; C's debit note credits GRNI at the received unit value and PPV for the rest. GRNI and PPV then net to zero (worked numbers in §5.1). | C-10 (C:268); S1; exact cost reversal on returns (Business Central, Dynamics 365, GK) |
| S17 | **Valuation off.** Receipt posts nothing but records quantity and cost; the bill posts an ordinary line on the purchase account; received-not-billed stock lines join the decision 2 accrual; S1 and S14's spread do not apply; the bill line's kind follows the receipt line it clears (§5.1). | INV decision 6 (INV:907); INV decision 22's named exception (INV:1059) |
| S18 | **Non-deductible input tax on a stock line** goes to stock cost: C adds it to the PPV line with tag `NON_DEDUCTIBLE`, and S1 moves it to stock and COGS. | C-21 "added to the line's cost" (C:285); C-9 (C:267); IAS 2 includes non-recoverable taxes in the cost of purchase (GK) |
| S19 | **Build order.** Purchase is built after Inventory's first build round, INV-0 to INV-9; the order inside Purchase is §6.2's. | INV decision 20 (INV:1046) and decision 14 (INV:1009), approved |
| S20 | **Who sees purchase prices.** A price-read code; receivers and requesters see quantities only by default; the backend leaves prices out of responses, exports and reports. Blind receiving (GR13) is a company setting, off by default. | INV decision 18 as the Fable settlement settled it (INV:1036); large-customer features off by default (`large-customer-roadmap.md:11`) |
| S21 | `SUPPLIER_PORTAL` is not offered until IX4 is built: `released = false`, shown as "Coming later". | The released flag approved 2026-11-15 (`EntitlementService.kt:528-531`; INV-0 plan §1) |
| S22 | A Purchasing-created bill keeps C-28 as approved: it posts without an Accounts approver only when the order or receipt already had two people (`sourceApproval`, verified fresh). | C-28 (C:292), `ADR-018:67`, Jabran 2026-10-09 |
| S23 | **Receipt checks across services.** Each service checks only its own module's features. Stock lines are received on Inventory's Receipt (needs INVENTORY); its order link is checked by purchasing-service's internal API (PURCHASING, `GOODS_RECEIPT` at the branch, order status, tolerance). Non-stock and service lines are confirmed in purchasing-service, so a PURCHASING-only company needs no INVENTORY. One code for the stock receipt (`INVENTORY.RECEIPT.CREATE`). The shared security library changes once (INV-0b, items only). | `Endpoints.kt:48-54` (another module's feature code fails startup), `:123-137` (internal endpoint); INV decision 1 (INV:867); `ADR-018:65-67`, `:89-90` (documents created by other modules, fresh checks) |

### 7.2 Decisions

**Critical** = money or posting, statutory, product direction, rights, the company boundary, or approved scope.
**Non-critical** = everything else. Reference systems are GK (structure only; no vendor document was read).

Asked once in the INV-0 plan, not repeated here: **J3** (the one landed-cost clearing role, also used by Purchase's
estimates and by charges paid without a bill) and **J1** (feature kind and module flip; Purchase's two new rows and the
PURCHASING flip follow the same answer).

1. **Goods receipt document (critical: approved scope, ADR-018).**
   *Question:* Do you approve rewording ADR-018:30 so that the goods receipt of stock lines **is** Inventory's Receipt
   (with order links and Purchase's fields), non-stock and service lines are confirmed in Purchasing, and Purchasing
   owns the order and the match?
   *Recommend:* yes, written into INV-0e's single ADR-018 amendment, so ADR-018 changes once.
   *Why:* one receipt number for the user and the auditor and one place for GRNI, as INV decision 8 promised (INV:923);
   the cross-service check is S23. ADR-018 is accepted, so it needs your explicit yes.
   *Reference systems:* SAP one material document per goods receipt and service entry sheets for services; Business
   Central one posted receipt; Dynamics 365 one product receipt.

2. **Accrual of received-not-billed costs (critical: money).**
   *Question:* For non-stock and service lines (and stock lines of companies with valuation off), should Purchase list
   what was received but not billed at period end and draft one auto-reversing accrual journal that a person posts,
   instead of posting automatically at each receipt?
   *Recommend:* yes, on a new pack role `ACCRUED_PURCHASES`, never on GRNI; a company may make "accrual not posted" a
   blocking close check.
   *Why:* the monthly accounts are right either way. Posting at receipt would make Purchasing a posting machine client,
   and no PURCHASING source module exists (`MachinePostingService.kt:39-52`); Purchase posts no journal (§5.1). The
   A4 automatic reversal already exists (`accounts-a4.md:140`).
   *Reference systems:* Business Central and most Nordic systems accrue at period end; SAP posts account-assigned
   receipts at once (the alternative).

3. **Match tolerances and holds (critical: money).**
   *Question:* When a bill's unit price or line amount differs from the order beyond tolerance, should it still post
   but with a payment hold that only a person with the release right lifts, with tolerances exact by default?
   *Recommend:* yes. Tolerances for unit price (%) and line amount, and for quantity on non-stock and service lines,
   per company with overrides per supplier and category; default exact apart from C's per-currency rounding threshold
   (C:265). A held bill is released by a person, or by itself when a debit note closes the price gap. Stock-line
   quantity is not a tolerance: S13 applies. Needs a C amendment (§5.2).
   *Why:* blocking the posting hides a real liability and delays the VAT deduction; the hold stops the money, which is
   the risk.
   *Reference systems:* SAP tolerance keys and payment block; Dynamics 365 match status and invoice hold; NetSuite
   variance approval.

4. **Touchless posting of bills entered in Accounts (critical: money; changes the inbound e-invoice rule).**
   *Question:* May a bill typed in Accounts, or an inbound e-invoice, post without an Accounts approver when it matches
   order and receipt three ways within tolerance and is below an amount the company sets, with the setting off by
   default?
   *Recommend:* yes, for three-way matches only: the goods receipt or service confirmation was made by someone other
   than the buyer. Two-way matches (order and bill only) always wait for an Accounts approver. Purchasing-created
   bills keep C-28 unchanged (S22).
   *Why:* large customers process thousands of bills a month and touchless posting is the main saving; but the two
   people behind an order approved the order, not the invoice, so a third person (the receiver) must have confirmed
   delivery. It changes document output's rule "always a draft bill a person approves" (`accounts-docout.md:174`).
   *Reference systems:* Basware, Coupa and SAP touchless invoice processing; Dynamics 365 automatic posting of matched
   vendor invoices.

5. **Budget commitments on stock purchases (critical: money, budgets).**
   *In one sentence:* most companies budget costs, not stock, so for them a stock purchase's commitment should end
   when the goods arrive, not wait for a cost that never comes.
   *Question:* Should stock lines create budget commitments only when a company turns on "control stock purchases",
   against a purchase plan, with the commitment consumed at goods receipt?
   *Recommend:* yes. Commitments on non-stock, service and capex lines whenever the check point is on. A stock
   purchase plan is an ADR-022 quantity × price line (`ADR-022:122`) on the INVENTORY-role account at branch level
   (item is not on INVENTORY lines, INV decision 17); its actuals are Inventory's receipt IV lines that carry the
   order's source reference, so they consume in the posting transaction as ADR-022 asks (`ADR-022:205`). These two
   points go into ADR-022 stage 2's acceptance; the feature stays behind that gate (PUR-8) and off by default.
   *Why:* ADR-022's available amount is budget minus ledger actuals on the budgeted account (`ADR-022:192`); a plan on
   a cost account would see its commitment vanish with no actual.
   *Reference systems:* SAP and Dynamics 365 commitments on account-assigned lines; SAP Funds Management on all lines
   (public sector).

6. **Approval model and the `PURCHASE_APPROVALS` add-on (critical: rights).**
   *Question:* Should every requisition and order need one approver other than the requester or buyer as part of the
   base `PURCHASE_ORDERS` feature, with amount bands, up to three steps and budget check points only in the
   `PURCHASE_APPROVALS` add-on (Catalogue:203)?
   *Recommend:* yes. Line-manager steps once HR registers a resolver; cost-centre owner steps later (AL:48).
   *Why:* two people on every purchase is the floor (S9); bands and budget checks are what large customers buy.
   *Reference systems:* SAP release strategies; Dynamics 365 workflow; Business Central approval workflows.

7. **Re-approval of changed orders (critical: money, approvals).**
   *Question:* Should a changed order need approval again when its value goes above its approved band, rises by more
   than a company percentage (default 0 %: any increase), or its supplier, a line or an account changes, but not for
   lower quantities, dates or text?
   *Recommend:* yes; every change is a new version the supplier gets.
   *Why:* it stops "approve small, raise later".
   *Reference systems:* SAP release strategy reset on a value increase; Dynamics 365 purchase order change management;
   Business Central re-approval after reopening.

8. **"No order, no pay" (non-critical).**
   *Question:* Should a company be able to warn or refuse bills without an order, per supplier or category, with the
   setting off by default?
   *Recommend:* yes, off / warn / refuse; the maverick-spend report (RP8) always.
   *Why:* large buyers enforce it; small ones never use orders for utilities or rent.
   *Reference systems:* SAP and Coupa "no PO, no pay" policies; Dynamics 365 invoice matching policy.

9. **Receipt tolerances (critical: money).**
   *Question:* Should over-delivery be refused by default (0 %), with a percentage the company or supplier may allow,
   and should a short delivery leave the line open until a person closes it or a set number of days passes?
   *Recommend:* yes.
   *Why:* an over-delivery is a cost nobody approved.
   *Reference systems:* SAP over- and under-delivery tolerances per item and supplier; Dynamics 365 over-delivery %;
   Business Central.

10. **Group purchase agreements across companies (critical: company boundary, product direction).**
    *Question:* May a parent company's purchase agreement (the supplier's tax id, items, prices, validity) be shared
    with its owned companies, which changes today's company boundary for agreement data, through its own ADR-036
    section that you accept apart from the item catalogue?
    *Options:* (a) **no crossing in v1**: each company keeps its own agreements; a person who is a member of both
    companies copies one by import (IX9). Nothing changes in ADR-018. (b) **shared through ADR-036**: what crosses,
    how each member resolves its own supplier by normalised tax id (`ADR-018:47`), who sees prices (S20), audit of
    every member read (`ADR-018:96`); feature `GROUP_PURCHASE_AGREEMENTS`, off by default, franchise only by opt-in
    (RULES §8).
    *Trade-off:* (b) gives one negotiated price list and one place to change it for 30 companies; it relaxes
    `ADR-018:48` ("no sharing of parties across companies in v1") for a tax id and prices, and adds an RLS share policy
    to review. (a) keeps the boundary exactly, at the cost of copies that drift.
    *Recommend:* (b), built in PUR-10 only after the section is accepted; (a) is the way until then.
    *Why:* large groups buy centrally from day one (`large-customer-roadmap.md:7`); the agreement carries a tax id,
    never another company's party record, so each company's books and parties stay its own.
    *Reference systems:* SAP Central Procurement central contracts; Coupa and SAP Ariba group contracts.

11. **Requests for quotation in the first build round (non-critical).**
    *Question:* Should the first build round include a simple RFQ (quote entry, comparison, award reason), without
    auctions?
    *Recommend:* yes (PUR-3b).
    *Why:* Pakistani practice and many internal audit rules ask for a comparative statement of quotes (GK); it is
    small.
    *Reference systems:* SAP RFQ and quotation comparison; Dynamics 365 requests for quotation; Odoo calls for
    tender; Business Central purchase quotes.

12. **`SUPPLIER_PORTAL` name and default (non-critical).**
    *Question:* Should the catalogue row `SUPPLIER_PORTAL`, now "Supplier records and portal" and on by default
    (Catalogue:204), be renamed "Supplier portal" and default to off?
    *Recommend:* yes. Supplier records are Accounts' (`ADR-018:24`); Purchasing's supplier data comes with
    `PURCHASE_ORDERS`; the row stays hidden until built (S21).
    *Why:* the name promises something that belongs to another module, and a portal opens the company to outsiders,
    so a company should choose it.
    *Reference systems:* Dynamics 365 vendor collaboration switched on separately; SAP Ariba supplier network as its
    own product.

13. **Separation-of-duties settings (critical: rights).**
    *Question:* Beyond the always-enforced rules (S9), should these links be company settings that **warn** by default
    and may be set to **refuse**: the supplier creator is not the buyer who orders from that supplier; the receiver
    is not the buyer; the bill approver is not the buyer or receiver of that order?
    *Recommend:* yes, warn by default, with the conflicts report (RP12) always on. Accounts' own rules stay (bank-detail
    changes, payments by a second person, C:261, C:269).
    *Why:* buyer, receiver and approver in one person is the classic fraud path; small companies cannot always split
    it, so a warning and a report.
    *Reference systems:* SAP GRC rule sets; Dynamics 365 segregation-of-duties rules.

14. **Peppol ordering (non-critical).**
    *Question:* Should orders go out by PDF and e-mail in the first build round, with Peppol BIS Ordering and despatch
    advice later, after the access point and 5.2 and 5.3?
    *Recommend:* yes (roadmap:128-141).
    *Why:* no ordering duty for private businesses in our markets is known (GK); public bodies that require it are
    not our customers.
    *Reference systems:* Visma and Tripletex send orders by e-mail first; SAP and Dynamics 365 add EDI or Peppol
    through add-ons.

15. **Where the order price comes from (non-critical).**
    *Question:* Should the order price be taken from a valid agreement, then the supplier's price list, then the last
    price paid, else typed, with a buyer allowed to change it and any price above the agreed or listed price flagged
    to the approver, without a separate price-override approval?
    *Recommend:* yes.
    *Why:* the order approval already puts a second person on the price; the flag makes the change visible.
    *Reference systems:* SAP and Dynamics 365 price determination from agreements, then info records or trade
    agreements.

16. **Drop ship and subcontracting (non-critical).**
    *Question:* Should drop-ship orders come with Sales (linked to a sales order; no stock move; the supplier's
    delivery confirmation is the receipt) and subcontracting with Manufacturing, with the textile outside processor
    (INV L10) staying Later?
    *Recommend:* yes.
    *Why:* both need the other module's document.
    *Reference systems:* Business Central drop shipment; SAP third-party order processing and subcontracting; Dynamics
    365 direct delivery.

17. **Import shipments (critical: product direction, statutory).**
    *Question:* Should the first build round end with import shipments (PUR-13, feature `IMPORT_SHIPMENTS`, off by
    default): a shipment groups several orders, carries bill of lading and customs entry numbers, and collects
    freight, duty and customs charges for the spread, with letters of credit later with Accounts D?
    *Recommend:* yes; it waits for 5.9.
    *Why:* importers are common in both market groups; without it each container is spread by hand.
    *Reference systems:* SAP and Dynamics 365 landed cost and shipment functions; Pakistani local ERPs' import cost
    sheets.

18. **Inter-company orders (critical: money).**
    *Question:* In the first build round, should Purchase only mark an order to a sister company (supplier with
    `linkedCompanyId`, PR-9) and keep the transfer id, with VAT by the company pair and same-country pairs first,
    while the other company's sales order is created automatically only once Sales exists?
    *Recommend:* yes; until Sales exists the stock path is INV-4b.
    *Why:* each company's books stay its own (`ADR-018:49`) and it lines up with INV-4b.
    *Reference systems:* Dynamics 365 intercompany order chains; SAP intercompany stock transport orders; Business
    Central intercompany postings.

19. **Receipts from a supplier's e-invoice or despatch advice (critical: approved scope).**
    *Question:* The approved Inventory scope offers "auto-receipt from a matching supplier e-invoice or ASN" (INV §3.9
    S2, INV:394). Should that be a **draft** receipt that a person confirms, never a posted receipt without a person?
    *Recommend:* yes, a draft (GR10, Later with IX2).
    *Why:* a receipt records a physical delivery and its count; posting it from the supplier's own document would let
    the supplier decide stock and GRNI (GK practice).
    *Reference systems:* SAP inbound delivery from an ASN, goods receipt posted by a person; Dynamics 365 ASN to a
    load, received by a warehouse worker; Business Central warehouse receipts.

## 8. Not verified

- Every GK line, especially: Nordic import VAT mechanics per country; Pakistani import taxes (sales tax and income tax
  at import, goods declaration) and letters of credit; whether income tax withheld at import may ever be stock cost;
  the Pakistani input-tax cross-match with the supplier's return; IAS 21 treatment of GRNI (S15); IAS 2 cost of
  purchase incl. non-recoverable taxes (S1, S18); construction reverse charge in FI; ordering duties for public
  bodies; that PK duty is paid by PSID and how each country's customs collects duty when no forwarder bills it (MN11; the review named Swedish duty through the tax account, which this draft's §3 SE row, duty to Tullverket, does not confirm); that VAT on goods not yet
  delivered is not yet deductible (S13); how the Annex-A import row is evidenced when customs, not a supplier, is
  paid (MN11).
- The ERP comparison: vendor documents were not read.
- The volume figures in §4 are assumptions, not customer data.
- The s.73 cash threshold is marked *verify* in C (C:293).
- INV cites the catalogue at older line numbers (INV:27, `EntitlementCatalog.kt:173-178`); on `origin/develop` the
  Inventory features are at Catalogue:181-186 and Purchasing at :199-204. INV's `roadmap:N` citations also point at an
  older roadmap; current lines are used here.
- ADR-022 stage 2 is Proposed; its D-numbers may change when accepted.
- The Peppol BIS Ordering document set and versions (decision 14) were not checked.
- Whether the shared approval model allows a band with no step (for "post below a company amount without approval"); S9
  and decision 6 do not need it, decision 4's amount cap is a C rule, not an approval band.
- Whether purchasing-service's order-link hold (S23) is better as a reservation or as a check at the
  `inventory.receipt.posted` event: the PUR-4 plan decides, with the security seat.
- The reference-system claims in §7.2 (GK, structure only).
- Whether the A2 close checklist can take Purchase rows without a contract change was not checked.

## 9. Fit with the approved Inventory scope

### 9.1 Every "With Purchase" row of the Inventory scope, defined here

| Inventory row | What Inventory says | Purchase defines |
|---|---|---|
| §2.8 boundary (INV:185-186) | Supplier prices and price lists, discounts, item numbers, lead times | SM2-SM6, SM14 (v1) |
| I23 (INV:240) | Supplier item numbers | SM2 (v1) |
| I27 (INV:244) | Returnable packaging with Sales and Purchase | Later (with Sales); no Purchase row in v1 |
| L9 (INV:259) | Goods in transit by Incoterms | GR12 (Later), PO16 field (v1) |
| L10 (INV:260) | Outside processor | PO22 With Manufacturing; L10 stays Later (decision 16) |
| S10 (INV:279), P2 (INV:296) | Suggestions to purchase orders | RQ3 (v1) |
| P7 (INV:301) | Drop shipment and special orders | PO21, PO23 With Sales (decision 16) |
| P9 (INV:303) | Multi-step receiving | GR9 (Later) |
| P14 (INV:308) | Lead time from Purchase | SM5 (v1) |
| C8 (INV:322) | Expected and accrued landed costs | MN2, MN3 (v1), S14, INV-0 J3 |
| C9 (INV:323) | Late bill price corrects stock cost | MT9 (v1), S1 |
| X3 (INV:352) | Intrastat with Sales and Purchase | IX6 With Accounts E |
| §3.9 S2 automation (INV:394) | Auto-receipt from a matching e-invoice or ASN | GR10 (Later): a **draft** receipt a person confirms (decision 19) |
| §5 (INV:630) | Supplier prices, discounts, item numbers, lead times | SM2-SM6 |
| §5 (INV:631) | Requests, orders, goods receipt, three-way matching | RQ1-RQ6, PO1-PO25, GR1, MT1-MT11 |
| §5 (INV:634) | Purchase returns, credit tracking, replacements | RT1-RT5 |
| §5 (INV:635) | Landed costs | MN2, MN3 |
| §5 (INV:637) | Quality inspection | GR8 (Later) |
| §5 (INV:641) | Budget check on stock purchases | MN5, decision 5 |
| §5 (INV:645) | EDI | IX1-IX3, IX5 (Later) |
| §5 (INV:646) | Intrastat | IX6 |

### 9.2 Conflicts found

No conflict with an approved Inventory decision is left open. Each point below is resolved here or asked:

1. `ADR-018:30` still names Purchasing as the goods-receipt owner, while INV decision 8 gives the Receipt to
   Inventory. Decision 1 asks for the wording, in INV-0e's single amendment.
2. The Inventory §3.9 S2 row offers "auto-receipt from a matching supplier e-invoice or ASN". Purchase proposes a
   draft receipt that a person confirms; because that narrows an approved row, it is decision 19.
3. INV decision 1 says stock features need INVENTORY; a Purchase receipt of non-stock and service lines for a
   PURCHASING-only company therefore lives in purchasing-service, not on Inventory's Receipt (S23).
4. INV decision 20 builds Inventory's first round (INV-0 to INV-9) before Purchase; the earlier draft said "after INV-3
   at least". Corrected to the approved order (S19).
5. Roadmap L.12 says "GRNI clearing moves to Purchasing" (roadmap:207; backlog:242). Under INV decision 8 and C-27,
   Inventory posts GRNI and C clears it; Purchasing only matches quantities. The roadmap row should be reworded (§5.2).

Also noted: INV decision 9 kept PPV as a cost in Inventory's first round and moved the actual-cost correction to
Purchase; S1 does that. INV-3's landed-cost credit side is settled in the INV-0 contract (INV decision 20 note,
INV:1046); S14's accrual uses the same spread engine and the same role (INV-0 J3).

## 10. Round 2 (review 1, `docs/agents/purchase-scope/review-1-opus.md`)

| Finding | What changed | Where |
|---|---|---|
| P1 MAJOR one landed-cost role | `LANDED_COST_ACCRUAL` dropped; one role `LANDED_COST_CLEARING` shared with INV-0 J3, used by the estimate at receipt (CR), charge bills and charges paid without a bill (DR) and Inventory's spread; C gets a `LANDED_COST` bill-line kind (C-6 exception like GRNI) instead of a row C refuses; invariant restated per receipt; the role is asked once (J3), decision 5 moved to S14 | §5.1 roles and table, §5.2, §6.2 invariants, S14, §7.2 header |
| P2 MAJOR invoice before goods | Settled: a stock bill line waits as a draft "awaiting receipt" until the receipt posts (approved invariant "GRNI cleared only against a posted receipt"); "a late receipt closes the gap" removed; close row "bills awaiting receipt" | S13, decision 3, §3 MT1-MT6 row, §5.1, §5.2 |
| P3 MAJOR returns after the bill | Posting defined (Inventory DR GRNI + DR PPV / CR INVENTORY at the corrected cost; C's debit note as C-10), worked numbers, invariant "PPV per receipt line nets to zero" | §5.1 table and worked numbers, S16, S11, §6.2 invariants |
| P4 MAJOR valuation off | New §5.1 block: receipt posts nothing, ordinary bill line, accrual at period end, bill line kind follows the receipt line | §5.1, S17, decision 2, MN4, §5.2 |
| P5 MAJOR decision 4 vs C-28 | C-28 stays for Purchasing-created bills (S22); decision 4 now asks only about bills typed in Accounts and e-invoices, three-way matches only | decision 4, S22, MT7, §3 MT7 row, §5.2 |
| P6 MAJOR receipt entitlement | One answer shared with INV-0: each service checks only its own module; stock lines on Inventory's Receipt with the order link checked by purchasing-service's internal API; non-stock and service lines confirmed in purchasing-service; library changed once | §1, S23, §4 Rights and Entitlement, §5.5, GR1, GR3, PUR-4, §6.1 |
| P7 MAJOR group agreements and the boundary | Stated as a boundary change with its own ADR-036 section, options and trade-off; import copy as the in-boundary fallback; AG3 gated on the section | §4 central purchasing, decision 10, AG3, §6.1 |
| P8 MAJOR build order | "After INV-0 to INV-9, as approved" (INV decisions 14, 20); RQ3 and GR7 no longer wait; decision 20 moved to S19 | §6.1, §6.2, S19, §9.2 |
| P9 MINOR S9 Owner rule | S9 states the 4.11 `ownerOwnAllowed` flag and fail-closed read | S9, §4, §6.1 |
| P10 MINOR settled questions | Decision 6 → S15 (IAS 21); 14 → S21 plus a smaller decision 12; 15 → S9 plus a smaller decision 13; 22 → S20 | §7.1, §7.2 |
| P11 MINOR labels | Re-approval (7) and receipt tolerances (9) relabelled critical; 22 settled | §7.2 |
| P12 MINOR auto-receipt | Now decision 19 | decision 19, §9.1, §9.2 |
| P13 MINOR ADR-018 twice | Decision 1 folds into INV-0e's single amendment | decision 1, §6.1 |
| P14 MINOR two codes, supplier creator | One code on the stock receipt (`INVENTORY.RECEIPT.CREATE`); supplier creator added to the chain, RP12 and decision 13 | §4 Rights and Separation of duties, RP12, decision 13 |
| P15 MINOR excess billed quantity | Quantity differences never go to PPV; stock lines limited to received quantity | S13, MT5, MT6, §5.2 |
| P16 MINOR non-deductible tax | Added to the PPV line with tag `NON_DEDUCTIBLE`, moved to stock by S1 | S18, §5.1, §5.2 |
| P17 MINOR PK import taxes | Income tax at import marked GK and "depends on the importer type"; charges paid without a bill: MN11 row with Accounts D | §3 PK row, MN11, §2.14, §8 |
| P18 MINOR decision 7 commitment | One-sentence lead-in; plan account (INVENTORY role, branch level) and actuals (receipt IV lines with the source reference) named as input to ADR-022 stage 2 | decision 5 |
| P19 MINOR missing features | LG8 attest flow (With Accounts), IX13 Annex-H1 (With Accounts E), MN11 (With Accounts D); count 139 | §2.8, §2.11, §2.12, §2.13, §2.14 |
| P20 MINOR slices and risk | IX10, IX11, LG6, LG7 cross-cutting from PUR-0; LG2 in PUR-0; PO24 marker in PUR-3; PO15 out of PUR-3; GR7 no longer waiting; PUR-1 and PUR-12 raised to security | §6.2 |
| P21 MINOR feature kind and flip | Both follow INV-0 J1's answer; PURCHASING flips when PUR-1 merges | §4 Entitlement, §6.1, PUR-1 |
| P22 NIT citations | C quote `C:234-235`; MT8 now cites docout C-21 (`:212`, inbound drafts carry no order reference) and the §5.2 row; `:205` named as the outbound mapping | §1, MT8, §5.2 |
| P23 NIT decision 2 reason | Reason replaced: (a) would make Purchasing a posting client, with no PURCHASING source module (`MachinePostingService.kt:39-52`) | decision 2 |
| P24 NIT duplicate close row | "Receipts not billed for more than N days" removed; Inventory's GRNI row owns it | §5.2 |

New facts in this round, all on BE `origin/develop` `086a16b79`: `Endpoints.kt:48-54`, `:123-137`;
`V31__c_payables.sql:598`, `:644-648`; `V48__approval_stand_ins.sql:9-21`; `MachinePostingService.kt:39-52`;
`accounts-c.md:234-235`, `:263`, `:264`, `:267`, `:268`, `:285`, `:291`, `:292`; `accounts-docout.md:174`, `:205`,
`:212`; `accounts-approval-limits.md:29-31`, `:43`, `:47-49`, `:333`; `docs/agents/own-journal-switch/decisions.md:21-22`;
`standard-roles.md:49-53`, `:300`, `:368`; `ADR-018:47-48`, `:65-67`, `:89-90`, `:96`; `ADR-022:122`, `:192`, `:205`;
`packs/2026.2/account-roles.csv:29`, `:40`; Catalogue:30-31, :199-204.

### Final list of decisions for Jabran (Purchase)

1. Goods receipt: reword ADR-018:30 so stock receipts are Inventory's Receipt and non-stock and service lines are
   confirmed in Purchasing? Recommend yes, in INV-0e's single amendment.
2. Received-not-billed non-stock, service and valuation-off stock: accrue by a person-posted, auto-reversing journal
   from Purchase's list, on new role `ACCRUED_PURCHASES`, with dimensions on each line? Recommend yes.
3. Price or amount outside tolerance: post with a payment hold, tolerances exact by default? Recommend yes.
4. Bills typed in Accounts and e-invoices: post without an Accounts approver when matched three ways, under a
   company amount, setting off by default? Recommend yes, three-way only, and never on a supplier's first bill or
   while a bank-detail change is pending or recent; where it is on, "receiver is not the buyer" is enforced, not
   warned (independent check, Fable 2026-12-16).
5. Stock-line budget commitments only with "control stock purchases" on, consumed at receipt? Recommend yes.
6. One approver on every requisition and order in the base feature; bands and budget checks in the add-on? An order
   made from an approved requisition, same supplier and not above the approved value, carries that approval; it is
   asked again only when it rises, changes, or has no requisition (independent check, Fable 2026-12-16: otherwise the
   same spend is approved twice). Recommend yes, with that carry-over.
7. Re-approval of changed orders on any value increase, supplier, line or account change? Recommend yes.
8. "No order, no pay" as off / warn / refuse per company? Recommend yes, off by default.
9. Over-delivery refused by default, a percentage allowed by setting (per company, supplier, and item or unit group
   for weight- and length-based goods)? Recommend yes.
10. Group purchase agreements shared through their own ADR-036 section (a boundary change)? Recommend yes (option
    b), after the section is accepted; import copy until then.
11. Simple RFQ in the first build round? Recommend yes.
12. Rename `SUPPLIER_PORTAL` "Supplier portal", default off? Recommend yes.
13. Further separation-of-duties links as settings that warn by default? Recommend yes, with the conflicts report.
14. Orders by PDF and e-mail first, Peppol ordering later? Recommend yes.
15. Order price from agreement, then price list, then last price; changes flagged, no separate override approval?
    Recommend yes.
16. Drop ship with Sales, subcontracting with Manufacturing? Recommend yes.
17. Import shipments as the last slice of the first round, off by default? Recommend yes.
18. Inter-company orders marked only, sales side with Sales? Recommend yes.
19. Receipts from e-invoices or despatch advice as drafts a person confirms? Recommend yes.

Asked once in the INV-0 plan: J3 (one landed-cost clearing role) and J1 (feature kind and module flip, which
Purchase follows).

Build notes from the independent check (Fable, 2026-12-16, `docs/drafts/fable-verdicts-2026-12-16.md`): decision 10's
ADR-036 section must say a sole-proprietor supplier's tax id is a personal number in Pakistan and Sweden (personal data
crossing companies) and that franchises stay opt-in (RULES §8); decision 17's "bill to a customs supplier" stopgap is
tested end to end for PK importers; decision 19 narrows the approved Inventory wording "auto-receipt"; decision 14's
"no ordering duty" point goes to the country accountant.
