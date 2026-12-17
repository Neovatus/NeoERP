# Purchase scope (draft for Jabran)

Status: **Jabran decided §7.3 2026-12-17 (all eight as recommended).** The lead settles §7.2. J1/J3 follow the Inventory plan.

Progress notes:
- 2026-12-16 (1): sources read: Inventory scope and its settlement, ADR-018, Accounts C, approval limits, ADR-021 to
  ADR-024, the Org catalogue, the roadmaps and the backlog. Writing §1 to §5.
- 2026-12-16 (2): catalogue, country table, journals, slices and decisions written. Not-verified list done. Ready for
  one fresh review. Citations spot-checked against the files; catalogue counted by script (136 rows).
- 2026-12-16 (3): round 2 for review 1 (`docs/agents/purchase-scope/review-1-opus.md`, P1-P24). New facts read on
  BE `origin/develop` `086a16b79` with `git show` / `git grep` only. Settled items moved to §7.1, decisions renumbered
  (§7.2), joint answers shared with `docs/agents/inventory/inv-0-plan.md`. §10 lists every finding and where it
  changed. Catalogue recounted by script (139 rows).
- 2026-12-17 (4): round 3 for the independent verdict (Fable,
  `docs/agents/purchase-scope/verdict-fable.md`, 12 changes). Law and tax lines now cite the official sources the
  verdict read (§12) or sit in §8 "Not verified"; "GK" removed. Pakistan s.73 corrected and buyer sales-tax
  withholding added; Norway's three e-invoice dates; connector map (§2.15, ADR-037); release words per D-114 ("built
  now" / "later feature (backlog)"); code pins re-read on BE `origin/develop` `ef98c813` (all `accounts-c.md` lines
  +68 checked line by line); S16 aligned with INV-0 N3; one place per rule; decisions split into "Lead settles"
  (§7.2) and "Jabran's decisions" (§7.3); "Product fit" (§13). §11 maps each verdict change to where it landed.
  Catalogue recounted by script.

Status: **draft, not decided.** Asked by the lead (`docs/inbox/leads.md:4736`, `:4747`): a Purchase scope that fits
the approved Items and Inventory scope, with decisions for Jabran. Docs only; nothing built.

Model: the approved Inventory scope `docs/drafts/items-inventory-scope.md` (decided by Jabran 2026-11-21, §10) and
its settlement `docs/agents/inv-scope/fable-settlement.md`. Those decisions are **not reopened** here. In particular:
Inventory owns the Receipt document and Purchase's goods receipt builds on it (Inventory decision 8,
`items-inventory-scope.md:923`); expected and accrued landed costs belong to Purchase (Inventory decision 9,
`items-inventory-scope.md:975`); the Purchase boundary in Inventory §2.8 (`items-inventory-scope.md:185-186`) and
every "With Purchase" row in Inventory §3 and §5 are Purchase's to define (this draft does so in §9).

Short names: **BE** = `NeoERP-BackEnd` on `origin/develop` `ef98c813` (2026-12-17, re-read in round 3); **App** =
`NeoERP-App` on `origin/develop` `e729997f9` (cited App lines unchanged since `f8fcffc50`); **WS** = this workspace. **INV** = `WS/docs/drafts/items-inventory-scope.md`. **C** =
`BE/docs/api/accounts-c.md`. **AL** = `BE/docs/api/accounts-approval-limits.md`. **roadmap:N** =
`WS/docs/drafts/accounts-roadmap.md` line N. **backlog:N** = `WS/docs/backlog.md` line N. **packs** =
`BE/docs/api/accounts-packs-2026-2.md`. **Catalogue** =
`BE/shared/entitlement-catalog/src/main/kotlin/com/neovatus/entitlement/catalog/EntitlementCatalog.kt`. **V41** =
`BE/services/org-service/src/main/resources/db/migration/V41__fe_upgrade_entitlement_rows.sql`.

**Sources (PRINCIPLES 12).** Every law, tax, format and authority statement cites an official source by its id in
§12 (for example PK4 = Sales Tax Act s.73), with URL, a short quote or the section to open, and the date read. A
statement no official source confirmed is in §8 "Not verified" and not in the body as if true. Reference systems
(SAP, Dynamics, Business Central, Odoo, Visma and others) were not read from vendor documents: they may illustrate
structure, never justify a rule (§8). Rates and dates are re-read at plan/Define, and the country accountant gate
(ERP-Q1, roadmap:228) still checks the statutory rows before they drive a build.

**Scope words** (one product, no versions, D-114, `.review-channel/lead-decisions.md:1066`; `docs/templates/brief.md:9`):
**Built now** = in this module's proposed slices PUR-0 to PUR-13 (§6). It is a proposal until Jabran decides; what a
customer release contains is decided in ROADMAP-P. **Later feature (backlog)** = a named later Purchase feature; it
gets a backlog row with its trigger when this scope is decided. **With X** = arrives with module X, which owns it.
**Not planned** = on no roadmap; the reason says when to revisit.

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
  lines are confirmed in purchasing-service (a receipt confirmation), so a
  PURCHASING-only company receives them without INVENTORY. The shared library changes once (INV-0b, items only).
- **The Accounts side is already built for Purchasing.** C has a service API for Purchasing: create a bill from a
  goods receipt, a debit note from a purchase return, read suppliers and open items, quick-add a supplier for a person
  (C:359, C-27). A stock line on such a bill posts DR `GRNI` the `receivedValue` and DR or CR
  `PURCHASE_PRICE_VARIANCE` the difference (C:359). GRNI is a protected control kind; manual journals on it are refused
  once used (C:359). A bill from Purchasing waits for an Accounts approver unless the order or receipt already had two
  people (`sourceApproval`, C:360, C-28; the B mirror is `BE/docs/api/accounts-b.md:498`, C-48). Advance payments
  against a supplier's prepayment invoice exist (C:357, C-25). Withholding at payment for Pakistan exists (C:339,
  C-13). C says plainly: "Not in C: purchase orders, goods receipts and quantity matching (Purchasing owns them; C stores
  the links and clears GRNI)" (C:302-303).
- **Roles are reserved**: Purchasing Manager and Buyer (`BE/docs/security/standard-roles.md:296`). They are seeded with
  the module's first slice (`standard-roles.md:46-48`).
- **The old App roadmap's Purchase phase** (its heading says "Purchase v1") lists commercial supplier fields, purchase requests, orders, GRNs, bills through C
  and returns through C debit notes (`App/docs/master-roadmap.md:170-182`). Module order: Inventory, Sales and the
  rest come after HR and Payroll (`App/docs/module-sequence.md:22`). Inventory's build order puts Purchase after the
  Inventory slices INV-0 to INV-9 (INV decision 20, INV:1046).
- **Product direction:** large multi-company customers from day one, sold by module; every large-customer feature is
  optional per company and off by default (`WS/docs/large-customer-roadmap.md:7`, `:11`). Purchase carries the shared
  dimensions and the budget contract from its first spec (`large-customer-roadmap.md:20`, `:28`, `:70`, `:82`;
  ADR-021:79 "Purchase order / goods receipt line | Purchasing | Design from the start",
  `BE/docs/adr/ADR-021-shared-dimensions.md:79`).
- **No purchasing service exists.** Nothing in BE or App builds purchase orders today.

## 2. Full feature catalogue

Jabran asked for every feature a broad ERP offers in this area, each placed in a phase, nothing silently left out.

**Comparison used (structure only; no vendor document was read, so every claim below is in §8 "Not verified"; it
illustrates the catalogue's completeness and never justifies a rule; our design system and ux §21-22 decide the look):**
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
goods received note, quality check, bill passing, payment voucher with withholding.

Each table has a "Why" column. Where a row is placed in another module, that module owns it (§2.13 lists the
cross-module rows).

### 2.1 Supplier purchasing data

| # | Feature | Phase | Why |
|---|---|---|---|
| SM1 | Purchasing data per supplier, in Purchasing's extension table: buyer, lead time, order channel (e-mail, Peppol), minimum order value, delivery terms and Incoterms, purchase block, order currency | Built now | `ADR-018:53`; the supplier record itself stays in Accounts |
| SM2 | Supplier item numbers and descriptions | Built now | INV I23 (INV:240) is Purchase's; orders and e-invoices quote the supplier's number |
| SM3 | Supplier price lists: per supplier, item, unit, currency, valid from-to, quantity breaks | Built now | INV §2.8 (INV:185-186); every order needs a price source |
| SM4 | Supplier discounts: line %, quantity breaks, order discount | Built now | INV §2.8; settlement discounts at payment are Accounts' (C:356, C-24) |
| SM5 | Lead time, minimum order quantity and order multiple per supplier × item | Built now | INV P14 takes lead time from Purchase (INV:308) |
| SM6 | Purchase unit per supplier item (box of 12, pallet) with conversion to the base unit | Built now | Units are Inventory's (INV §4.8); the supplier's pack is Purchase's |
| SM7 | Approved supplier list per item or category; warn or refuse others | Built now | Large customers control sources from day one (`large-customer-roadmap.md:7`) |
| SM8 | Procurement categories (a spend tree) and a buyer per category | Built now | Spend reports and buyer routing need it; the item category tree (INV §2.2) is reused where it fits |
| SM9 | New supplier by quick add from a Purchasing screen, created in Accounts (D-69) | Built now | `ADR-018:24`; no bank details through this path (`ADR-018:137`) |
| SM10 | Supplier onboarding workflow: request, documents, checks, approval | Later feature (backlog) | Needs attachments and a request flow; SM9 covers the start |
| SM11 | Supplier compliance documents with expiry (ISO, halal, food safety certificates) | Later feature (backlog) | With attachments (roadmap Phase 5 attachments slice) |
| SM12 | Supplier risk, sanctions screening and ESG data | Later feature (backlog) | Needs an outside data source |
| SM13 | Supplier tax ids, bank details and payment terms | With Accounts (built) | `ADR-018:47`, `:57`, `:61`; C:328-329 |
| SM14 | Price history per supplier and item; last purchase cost sent to Inventory | Built now | Inventory keeps last purchase cost on the item (INV §2.7) |

### 2.2 Requisitions and sourcing

| # | Feature | Phase | Why |
|---|---|---|---|
| RQ1 | Purchase requisitions with stock, non-stock, service and free-text lines, each with account and dimensions | Built now | `ADR-018:30`; every large buyer separates asking from buying |
| RQ2 | Requisition approval through the shared approval model | Built now | One model for all modules (AL §3, AL:71-117); decision 6 |
| RQ3 | Requisitions created from Inventory's reorder suggestions | Built now | INV P2 and S10 (INV:279, :296) |
| RQ4 | Requisitions from material planning (MRP) | With Manufacturing | Needs bills of material (INV P6) |
| RQ5 | Buyer workbench: group approved requisitions into orders by supplier, price and date | Built now | Without it every requisition is one order |
| RQ6 | Request for quotation to several suppliers, quote entry, side-by-side comparison, award with a reason | Built now | Large customers audit awards; the Pakistani comparative-statement practice is not verified (§8); decision 11 |
| RQ7 | Internal shopping catalogue for requesters | Later feature (backlog) | A screen over SM3 price lists; after the first round |
| RQ8 | Punch-out catalogues (cXML, OCI, Peppol punch-out) | Later feature (backlog) | Needs outside-system integration (IX5) |
| RQ9 | E-auctions and sealed electronic tenders | Not planned | No customer type in the sources needs it; revisit on a customer ask |
| RQ10 | Public procurement procedures (Pakistan PPRA rules, EU and Nordic public tender law) | Not planned | Our customers are businesses, not public buyers (`large-customer-roadmap.md:7`); the procurement laws were not read (§8) |
| RQ11 | Internal store requisitions (ask the store for stock) | With Inventory | INV S18 (INV:287); a stock issue, not a purchase |

### 2.3 Purchase orders

| # | Feature | Phase | Why |
|---|---|---|---|
| PO1 | Purchase orders with stock, non-stock, service and free-text lines | Built now | `ADR-018:30`; master-roadmap:179 |
| PO2 | Order number series per company, optionally per branch | Built now | Same pattern as C's series (C:342, C-16) |
| PO3 | Order approval: Standard two-person always; amount bands with `PURCHASE_APPROVALS` | Built now | Decision 6 |
| PO4 | Change orders with numbered versions and re-approval rules | Built now | The supplier and the auditor need to see what changed; decision 7 |
| PO5 | Cancel, short-close and close lines and orders; commitments released | Built now | ADR-022 `RELEASE` (`BE/docs/adr/ADR-022-budget-control.md:201`) |
| PO6 | Order PDF and e-mail to the supplier, in the supplier's language. Every order carries our legal name and tax ids (PK NTN and STRN; NO organisation number; VAT number where registered) and the text "quote our order number and line on your invoice" | Built now (needs 5.1) | Document output pipeline (roadmap:139); port `MailSender` (ADR-037 D8, `ADR-037:384`; docout C-12, `accounts-docout.md:203`). PK input tax needs an invoice "in his name and bearing his registration number" (§12 PK5); Norway requires the buyer's organisation number on sales documents from 2028-01-01 (§12 NO2). The rule "our legal name and tax ids on every outgoing document" belongs in document output's snapshot rule, for sales and purchase documents alike (for the lead, §11) |
| PO7 | Supplier confirmation: confirmed dates, quantities and prices, kept beside the ordered ones | Built now (typed); automatic with IX1 (later feature) | Expediting needs the confirmed date |
| PO8 | Delivery schedule: several dates per line | Built now | Common for monthly deliveries |
| PO9 | Ship-to another branch or stock location of the same company | Built now | Locations are Org's (INV §8.5) |
| PO10 | Shared dimensions on every line | Built now | `ADR-021:79`; producer resolves defaults (`ADR-021:101`) |
| PO11 | Tax estimate per line from the item's tax class and the supplier | Built now | Tax class (INV decision 23, INV:1063-1068); the bill decides the real tax (C:333, C-7) |
| PO12 | Orders in a foreign currency | Built now (fields); use waits for 5.9 | Multi-currency is roadmap 5.9 (roadmap:147); a **go-live gate** for any importing customer: nothing foreign can be received or billed before 5.9; rates through `ExchangeRateSource` (§2.15) |
| PO13 | Expediting: overdue lines, reminder to the supplier | Built now | Late deliveries stop production and sales |
| PO14 | Copy an order; order templates | Built now | Fewest steps (ux §14) |
| PO15 | Recurring orders on a schedule | Later feature (backlog) | Blanket orders (AG1) cover most cases first |
| PO16 | Delivery terms and Incoterms on the order | Built now (field) | Feeds goods in transit (GR12) and landed costs |
| PO17 | Service orders accepted by quantity or amount (service entry) | Built now | Services firms buy services, not goods |
| PO18 | Milestone and progress orders (construction, projects) | Later feature (backlog) | With the Projects module |
| PO19 | Retention money held back on orders (construction; common in Pakistan) | Later feature (backlog) | Needs a retention balance in C; the practice is not verified (§8) |
| PO20 | Capex orders for fixed assets | With fixed assets (AC-FA) | INV I4; ADR-022 check point `CAPEX_REQUEST` (ADR-022:220) |
| PO21 | Drop-ship orders linked to a sales order | With Sales | INV P7 (INV:301); decision 16 |
| PO22 | Subcontracting orders: send components, receive processed goods | With Manufacturing | INV L10 (INV:260); decision 16 |
| PO23 | Special orders: buy for one sales order, through stock | With Sales | Needs sales orders and reservations (INV S6) |
| PO24 | Inter-company orders: the supplier is another company of the group | Built now: marker (needs PR-9); the linked sales order With Sales | Decision 18; `ADR-018:49` |
| PO25 | Import orders: shipment with several orders, bill of lading, customs entry, letter of credit | Built now (PUR-13, off by default) | Importers in Pakistan and the Nordics; decision 17; MN11 asked with it |
| PO26 | Buyer reference per requester or cost centre, printed on orders and used to route invoices that carry no order number | Built now (field) | Peppol BIS allows BT-10 instead of an order reference (§12 F1); it feeds the attest flow (LG8) |

### 2.4 Agreements

| # | Feature | Phase | Why |
|---|---|---|---|
| AG1 | Blanket orders: agreed quantity or value over a period, release orders against them | Built now | Repeated buying from one supplier needs one approved commitment, not one approval per order |
| AG2 | Price agreements: contract prices and validity, no quantity | Built now | Feeds SM3; most framework agreements are prices only |
| AG3 | Group agreements negotiated once and used by several companies of a group | Built now, feature off by default, after the ADR-036 section is accepted | Decision 10; large customers from day one; crosses the company boundary, so it needs its own ADR-036 section (§4) |
| AG4 | Contract records: documents, renewal and expiry alerts | Later feature (backlog) | With attachments; AG1 and AG2 carry dates and alerts first |
| AG5 | Supplier rebates and volume bonuses, paid after the period | Later feature (backlog) | Needs a rebate accrual design; retail practice not verified (§8) |
| AG6 | Consignment agreements (supplier-owned stock in our store) | Not planned | INV L6 is Not planned (INV:256); revisit together |
| AG7 | Scheduling agreements with delivery call-offs | With Manufacturing | A production planning tool |

### 2.5 Receiving

| # | Feature | Phase | Why |
|---|---|---|---|
| GR1 | Goods receipt of stock lines against order lines on Inventory's Receipt document; partial and several receipts | Built now | INV decision 8 (INV:923); decision 1; S23 (order link checked by purchasing-service) |
| GR2 | Over- and under-delivery tolerances per company, supplier and item | Built now | Decision 9 |
| GR3 | Receipt confirmation of non-stock and service lines in purchasing-service (no stock move; works without INVENTORY) | Built now | Three-way match needs a received quantity; S23; decision 2 |
| GR4 | Receive into a Returns location and release after a check | Built now | INV S14 (INV:283): "kept apart until checked" |
| GR5 | Delivery note number, carrier, vehicle and gate inward pass number on the receipt | Built now (fields) | INV S19 names gate passes (INV:288); a reserved field for the Cargo Tracking System "digital transport document" number (STA s.2(9B), PK note in §12; the rule itself is in §8) |
| GR6 | Receipt correction before the bill: reverse and receive again | Built now | A wrong count must be fixable before money moves |
| GR7 | Batch, serial and expiry captured at receipt | Built now, after INV-9 | INV decision 14 |
| GR8 | Quality inspection with results and sampling | Later feature (backlog) | INV §5 places it with Manufacturing `QUALITY_CONTROL` or Purchase receiving (INV:637) |
| GR9 | Multi-step receiving: receive, inspect, put away | Later feature (backlog) | INV P9 (INV:303); needs bins (INV L4) |
| GR10 | Receipt drafted from a supplier's despatch advice (ASN) | Later feature (backlog) | With IX2 |
| GR11 | Phone scanning at receipt | Later feature (backlog) | INV P10 reuses the count scanner later (INV:304) |
| GR12 | Goods in transit: ours before arrival, by Incoterms | Later feature (backlog) | INV L9 (INV:259); needs PO16 and an in-transit receipt |
| GR13 | Blind receiving: the receiver does not see the ordered quantity | With Inventory (a setting on Inventory's Receipt, off by default) | Stops "receive what was ordered"; the Receipt is Inventory's document, so its settings live with Inventory's, as blind counting moved (INV-0 J4, review N4); Purchase only supplies the ordered quantity |
| GR14 | Printed goods received note | With Inventory | INV P13 (INV:307), with document output |

### 2.6 Matching and bills

| # | Feature | Phase | Why |
|---|---|---|---|
| MT1 | Bill from a receipt: Purchasing creates the bill through C's service API | Built now | C:359 (C-27) |
| MT2 | Match a bill typed in Accounts, or received as an e-invoice, to the order and receipt | Built now | One bill, one place to enter it; decision 3 |
| MT3 | Two-way match: order to bill (services, non-stock) | Built now | Lines with no stock receipt still need a check against the order |
| MT4 | Three-way match: order, receipt and bill | Built now | `ADR-018:41` "Quantity matching is Purchasing's" |
| MT5 | Tolerances: unit price %, line amount, and quantity on non-stock and service lines; per company, supplier and category (stock-line quantity follows S13) | Built now | Decision 3 |
| MT6 | Match exceptions (price or amount outside tolerance): the bill posts with a payment hold until someone with the right releases it; a stock line billed above the received quantity waits as a draft instead (S13) | Built now (needs a C amendment) | Decision 3; S13 |
| MT7 | Bills typed in Accounts or received as e-invoices, matched three-way within tolerance, post without a second Accounts approver (Purchasing-created bills already do under C-28) | Built now, off by default | Decision 4 |
| MT8 | Automatic match of an inbound e-invoice: order reference BT-13 (header), order line BT-132 (line match), contract BT-12 (agreement), despatch advice BT-16 (receipt); an invoice with only the buyer reference BT-10 is routed by PO26 to the requester or cost centre and matched to that person's open order lines as a proposal a person confirms; a Svefaktura or other unsupported format gets a "format not supported" answer, not silence | Built now (after 5.3) | Peppol BIS Billing 3.0 requires BT-10 **or** BT-13 and allows BT-132, BT-12, BT-16 (§12 F1), so many invoices arrive with BT-10 only; Svefaktura is withdrawn (§12 SE4). Inbound e-invoices become draft bills with lines, dates and payment reference but no order reference (docout C-21, `accounts-docout.md:212`); the §5.2 row "order reference on bill lines" adds it. (`accounts-docout.md:205` is the mapping for invoices we send.) Transport is `EInvoiceTransport.fetchInbound`, owned by document output (§2.15) |
| MT9 | Price difference on a stock line corrects stock cost (on-hand share) and COGS (sold share) | Built now | INV C9 (INV:323); settled S1 |
| MT10 | Rate difference between receipt and bill goes to exchange gain or loss | Built now (with 5.9) | S15 (IAS 21 reading not verified, §8) |
| MT11 | "No order, no pay" policy per company, supplier or category | Built now (setting, off) | Decision 8 |
| MT12 | Four-way match (with an inspection result) | Later feature (backlog) | Needs GR8 |
| MT13 | Evaluated receipt settlement and self-billing | Later feature (backlog) | Self-billing is out of document output today (`accounts-docout.md:169`) |
| MT14 | Duplicate supplier invoice check | With Accounts (built) | C:330 (C-4) |
| MT15 | Invoice Response to the supplier (Peppol BIS Invoice Response; OIOUBL response documents in Denmark): accepted, under query, rejected, paid, with the reason from a match exception | With Accounts (document output owns it; Purchase supplies status and reason). Later feature, but **in scope for a Danish go-live** | The official channel for a match exception (§12 F3); a Danish registered bookkeeping system must receive and answer e-invoices (§12 DK4; BEK not opened, §8) |

### 2.7 Returns to the supplier

Jabran named these for the Purchase draft (`docs/agents/design-brief-common.md:56`).

| # | Feature | Phase | Why |
|---|---|---|---|
| RT1 | Purchase return against a receipt or an order line, with a reason per line | Built now | `ADR-018:30`; INV §5 (INV:634) |
| RT2 | Debit note from the return, through C's service API | Built now | C:336 (C-10), C:359 |
| RT3 | Replacement delivery: return, then a new receipt on the same order line, no new bill | Built now | Jabran's list; the order line's billed quantity is unchanged |
| RT4 | Supplier credit tracking: returns not yet credited, expected credits per supplier | Built now | Jabran's list; reconciles to GRNI and the supplier statement |
| RT5 | The supplier's return authorisation number on the return | Built now (field) | Links the supplier's credit note to our return (RT4) |
| RT6 | Price reductions and claims without goods | With Accounts (built) | An on-account debit note (C:336) |

### 2.8 Money: prepayments, landed costs, accruals, commitments

| # | Feature | Phase | Why |
|---|---|---|---|
| MN1 | Prepayment terms on the order (percentage or amount, due when); a payment request to Accounts | Built now | C-25 (C:357); settled S5 |
| MN2 | Expected charges on order lines: freight, duty, insurance, handling, by charge type | Built now | INV decision 9 gives them to Purchase (INV:975) |
| MN3 | Expected charges accrued at receipt into stock cost on the landed-cost clearing role; cleared by the charge bills | Built now | S14 (INV decision 9); the role is INV-0 J3 |
| MN4 | Period-end accrual for received-not-billed non-stock and service lines, and stock lines of companies with valuation off | Built now | Decision 2; S17 |
| MN5 | Commitments to budgets at requisition and order (ADR-022 stage 2) | Built now, check points off by default | `ADR-022:259`; decision 5 |
| MN6 | Payment terms read from the Accounts supplier; early-payment discount shown on the order | Built now (read) | `ADR-018:57`; the discount is taken in C (C:356) |
| MN7 | Pakistan withholding on the order: expected net payable after income-tax withholding (ITO s.153) and buyer sales-tax withholding (STA s.3(7), Eleventh Schedule); a warning when the supplier is not an active taxpayer (ATL), whose rates are higher | Built now | Law (§12 PK1-PK3, PK16); withholding itself is taken at payment in C (C-13, C:339, codes `PK-WHT-153-*`, `PK-WHT-ST`) |
| MN8 | Cash-flow forecast from open orders | Later feature (backlog) | With Accounts D and the reporting layer |
| MN9 | Letters of credit for imports (margin, bank charges, retirement) | Later feature (backlog), with Accounts D | Import payment practice not verified (§8); bank side is D's |
| MN10 | GRNI: Inventory posts at receipt, C clears at the bill | Built now (C built; Inventory INV-3) | `ADR-018:41`; C:359; INV §4.2 |
| MN11 | Charges paid without a supplier bill (PK duty and taxes on the goods declaration; any customs duty paid straight to the customs authority where no forwarder bills it), linked to receipts or a shipment and spread like a charge bill | With Accounts D; asked with PUR-13 (decision 17) | Accounts D owns bank-out lines (AL:29-30: D adds kind `BANK_OUT`); the line debits the landed-cost clearing role of INV-0 J3; §5.1. Import sales tax is claimable on the goods declaration (STA s.7(2)(ii), §12 PK7); payment by PSID is not verified (§8) |

### 2.9 Reports

| # | Feature | Phase | Why |
|---|---|---|---|
| RP1 | Open orders and back orders | Built now | Daily buyer list |
| RP2 | Order status per line: ordered, confirmed, received, billed, returned | Built now | The three-way picture |
| RP3 | GRNI ageing by supplier and receipt | With Inventory | INV R11 (INV:340) |
| RP4 | Purchase register by supplier, item, category and dimension | Built now | Level 1 module report (ADR-023 D1, `BE/docs/adr/ADR-023-reporting-layer.md:26`) |
| RP5 | Price history and price variance | Built now | Buyers and controllers |
| RP6 | Supplier performance: on time, in full, returns, price kept | Built now | Feeds SV1 |
| RP7 | Match exceptions and bills on hold | Built now | Work list for MT6 |
| RP8 | Bills without an order ("maverick spend") | Built now | Policy check for MT11 |
| RP9 | Commitments against budget | With reporting (ADR-023 level 2) | `ADR-023:59` |
| RP10 | Landed cost per receipt and shipment | Built now | INV §3.9 C8 report (INV:417) |
| RP11 | Agreement use and expiry | Built now | AG1, AG2 |
| RP12 | Separation-of-duties conflicts, including the person who created the supplier | Built now | Decision 13 |
| RP13 | Spend analysis across modules and companies | Later feature (backlog) | ADR-023 level 2 |
| RP14 | KPI tiles: spend, savings, order cycle time | Later feature (backlog) | ADR-023 level 3 |

### 2.10 Supplier evaluation

| # | Feature | Phase | Why |
|---|---|---|---|
| SV1 | A rating per supplier from RP6, with company weights; shown in the RFQ comparison and the supplier picker | Built now | Uses data the module already has |
| SV2 | Periodic manual evaluations and questionnaires | Later feature (backlog) | Needs forms and a supplier contact flow |

### 2.11 Integrations and compliance

| # | Feature | Phase | Why |
|---|---|---|---|
| IX1 | Peppol BIS Ordering: order and order response | Later feature (backlog) | Decision 14; document output leaves orders to Purchasing (`accounts-docout.md:170`); ports `EInvoiceFormat` and `EInvoiceTransport` (§2.15); the order snapshot built now maps to Peppol Order (§12 F2) |
| IX2 | Peppol despatch advice | Later feature (backlog) | With GR10 |
| IX3 | Peppol catalogue from suppliers | Later feature (backlog) | With SM3 import |
| IX4 | Supplier portal: the supplier sees orders, confirms, uploads invoices | Later feature (backlog) | Decision 12 |
| IX5 | Public API and EDI for suppliers | Later feature (backlog) | Waits for the public API platform ADR (roadmap:28) |
| IX6 | Intrastat arrivals (SE, DK, FI) | With Accounts E | INV X3 (INV:352); fields on items built now (Inventory) |
| IX7 | Pakistan input-tax register (Annex-A) | With Accounts E | `BE/docs/api/accounts-e.md:88`; backlog:287 (tax-return flow decision) |
| IX8 | Pakistan supplier STRN and ATL status at bill approval | With Accounts (built) | C:352 (C-20); a live check needs FBR in `BusinessRegisterLookup` (ADR-037 amendment, for the lead, §2.15) |
| IX9 | Import of price lists, open orders and agreements (CSV or Excel, check then confirm, refusals per row) | Built now | Large customers start with thousands of prices and open orders |
| IX10 | Audit trail of every change, with before and after | Built now | Module definition of done (`App/docs/module-sequence.md:61`) |
| IX11 | Retention of purchase documents per country | Built now | One retention table per country in the packs, used by every module (§5.2): NO vouchers 5 years and agreements 3 years 6 months, SE 7, DK 5, PK 6 (§12 NO5, SE3, DK2, PK15) |
| IX12 | Construction reverse charge on purchases (SE, FI) | With Accounts (tax codes) | SE domestic reverse charge is in E (`accounts-e.md:69-70`; Skatteverket, §12 SE2); FI not verified (§8) |
| IX13 | Pakistan Annex-H1 stock statement for commercial importers: import and purchase quantities by HS code feed it | With Accounts E (report: Inventory X8, INV:357) | Purchase supplies receipts by goods declaration and HS code; filing is E's (Fable flag 8). SRO 55(I)/2025 was not opened: §8 |

### 2.12 Large multi-company

| # | Feature | Phase | Why |
|---|---|---|---|
| LG1 | A central buying company buys and resells to group companies (linked inter-company) | With Sales (and INV-4b) | Decision 18 |
| LG2 | Rights per branch and stock location (`GOODS_RECEIPT` is branch-scoped) | Built now | V41:128 |
| LG3 | Approval limits per branch or cost centre | Later feature (backlog) | AL-D10: approval limits are per company only (AL:33-34) |
| LG4 | Cost-centre owner approval steps | Later feature (backlog) | No cost-centre owners exist (AL:48, L-7) |
| LG5 | Line-manager approval steps | With HR | The step type exists; HR must register a resolver (AL:48) |
| LG6 | Volumes: keyset lists, stored totals, search | Built now | ADR-024 D3 (`WS/docs/drafts/ADR-024-data-at-scale.md:60`) |
| LG7 | Separation-of-duties rules enforced in the backend | Built now | `standard-roles.md:49-52`; S9; decision 13 |
| LG8 | Attest flow for supplier invoices without an order: the bill is routed to the cost-centre or project owner before the Accounts approval (Nordic practice, not verified, §8) | With Accounts | Bills keep today's two-person rule (AL:30-31) and Accounts has no cost-centre owners yet (AL:48, L-7); it needs the `COST_CENTRE_OWNER` step resolver |

### 2.13 Count

| Phase | Count |
|---|---|
| Built now | 85 |
| Later feature (backlog) | 29 |
| With another module | 24 |
| Not planned | 3 |
| **Total** | **141** |

Built now by group: SM 10, RQ 5, PO 19, AG 3, GR 7, MT 11, RT 5, MN 8, RP 10, SV 1, IX 3, LG 3 (counted by script in
round 3: PO26 and MT15 added, MN7 moved to built now, GR13 moved to Inventory).

### 2.14 Cross-module map

| Feature | Owner | Purchase provides | Depends on | Phase |
|---|---|---|---|---|
| Supplier record, tax ids, bank details, terms | Accounts C | Quick add from Purchasing (SM9) | Built (C:328-329, C:359) | Built |
| Bills, debit notes, GRNI clearing, price variance | Accounts C | Source links, `receivedValue`, match result, hold flag | C amendments (§6.1) | Built now |
| Supplier payments, advances, withholding | Accounts C | Payment request with order reference (MN1) | Built (C:337, C:339, C:357) | Built |
| Receipt document, stock move, GRNI credit | Inventory | Order line link, expected price and charges | INV-3 | Built now |
| Landed-cost spread engine and the clearing role | Inventory (INV-3); role in PACK-INV (INV-0 J3) | Expected and accrued charges (MN2, MN3) | INV-3; C's landed-cost line kind (§5.2) | Built now |
| Charges paid without a supplier bill (MN11) | Accounts D (bank-out line) | Link to receipts or shipment | D's `BANK_OUT` kind (AL:29-30) | With Accounts D |
| Reorder suggestions | Inventory (INV-7) | Turns them into requisitions or orders (RQ3) | INV-7 | Built now |
| Budget control: check, reserve, release, consume | Accounts (ADR-022 stage 2) | Check points and source references (MN5) | ADR-022 stage 2 accepted (ADR-022:7) | Built now |
| Approval model, stand-ins, re-approval on change, carry-over from an approved requisition | Shared approval model (AL §3) and user-service | Kinds `PURCHASE_REQUISITION`, `PURCHASE_ORDER` (AL:47, L-6); its change and carry-over cases (decisions 6, 7) | AL built; the two general rules added to AL once (§5.2) | Built now |
| Touchless amount cap for matched bills (decision 4) | Approval limits (AL), as a policy of the bill kind | Match result (three-way, within tolerance) | AL amendment (§5.2) | Built now, if decision 4 is yes |
| Blind receiving, who sees cost on the Receipt | Inventory (Receipt settings; value-read code, INV decision 18) | Expected unit cost and ordered quantity on the Receipt line | INV-0 J4 | With Inventory |
| Order PDF and e-mail | Document output (5.1) | Order content | roadmap:139 | Built now |
| Peppol orders, order responses, despatch advice, catalogue | Purchasing, through the ports `EInvoiceFormat` and `EInvoiceTransport` (ADR-037 D8, direct route) | Order snapshot, mapped to Peppol Order | ADR-037 slices; 5.2, 5.3 | Later feature (backlog) |
| Inbound e-invoices | Accounts (docout C-21) | Matching by BT-13, BT-132, BT-12, BT-16, and the BT-10 route (MT8, PO26) | 5.3 (roadmap:141) | Built now, after 5.3 |
| Invoice Response to suppliers (MT15) | Document output (Accounts) | Match status and reason | 5.3 | With Accounts; in scope for a Danish go-live |
| Retention per country | Packs (Accounts), one table for every module | Document kinds and dates | Pack edition (§5.2) | Built now (cross-cutting) |
| Drop ship, special orders, inter-company sales side | Sales | Linked purchase order | Sales scope | With Sales |
| Subcontracting, MRP, quality inspection | Manufacturing | Subcontract order | Manufacturing scope | With Manufacturing |
| Capex orders | Accounts AC-FA | Order line to an asset | AC-FA (roadmap Phase 5b) | With fixed assets |
| Intrastat arrivals, Annex-A, Annex-H1 (IX13) | Accounts E (Annex-H1 data: Inventory X8) | Order and receipt data, goods declaration numbers | E | With Accounts E |
| Attest flow for bills without an order (LG8) | Accounts | — | Cost-centre owner resolver (AL:48) | With Accounts |
| Spend and commitment reports across modules | Reporting service (ADR-023) | Fact tables at order-line grain | ADR-023 level 2 | With reporting |
| Line-manager steps | HR | — | HR resolver | With HR |

### 2.15 Connectors (PRINCIPLES 9, ADR-037)

Every outside service Purchase touches sits behind a port of ADR-037 (accepted 2026-12-16; D8 ports,
`BE/docs/adr/ADR-037-integration-ports-and-connectors.md:369-403`; D8b inventory `:405-430`). The default adapter is the
**official direct route** (our own access point, the authority's own API); no vendor is assumed (L-442, Jabran
2026-12-16, `docs/inbox/leads.md:5220`). Purchase adds **no** port of its own and no transport.

| Purchase feature | Port (ADR-037) | Default adapter (direct) | Note |
|---|---|---|---|
| Order e-mail (PO6), reminders (PO13) | `MailSender` (`ADR-037:384`) | `SMTP` | Via document output (docout C-12); docout C-12 still names a vendor adapter (D-123), superseded by ADR-037 (for the lead, §11) |
| Peppol order, order response, despatch advice, catalogue (IX1-IX3, GR10) | `EInvoiceFormat` (generic over document type; it names "purchase-scope IX1–IX3", `ADR-037:377`) and `EInvoiceTransport` per network (`:378`) | Our own Peppol access point; NemHandel for DK | Later feature; the order snapshot is built now to map to Peppol Order |
| Inbound e-invoice match (MT8) and Invoice Response (MT15) | `EInvoiceTransport.fetchInbound` (`:378`), owned by document output | Same | Purchase reads the draft bill; it adds no transport |
| Exchange rates (PO12, MT10) | `ExchangeRateSource` (proposed, D8b `:419`) | Created when a feed is chosen | Rates entered or seeded until then |
| Customs entries and payments (PO25, MN11) | `CustomsDeclarant` (`:389`) | Per country customs (PK PSID on the goods declaration) | Not built; PUR-13 records numbers typed by a person until it is |
| Intrastat (IX6) | `TradeStatisticsReporter` (`:389`) | SE, DK, FI only | With Accounts E |
| Supplier register and VAT-id checks (SM9, SM10), FBR STRN and ATL status (IX8, MN7) | `BusinessRegisterLookup` (`:387`) | One adapter per register: Brreg, Bolagsverket, CVR, YTJ, IS, VIES | **FBR STRN and ATL status are missing from the port's list**: an ADR-037 amendment, for the lead (§11), not a Purchase port |
| Sanctions and risk data (SM12), punch-out (RQ8) | New ports when built | Decided then, direct route first | Later features |
| Order PDF (PO6), spreadsheet import (IX9) | Our own library interfaces (PRINCIPLES 9 "libraries too") | Document output's PDF path; one shared import flow | One shared path, not a Purchase copy (PRINCIPLES 10) |

## 3. Payments, tax, reconciliation, reports and automation per feature and country

Answers the common brief's five questions (`docs/agents/design-brief-common.md:22-29`). **Payments** are always made
by Accounts people in C (`ADR-018:28`); Purchase only asks and shows status. Country rows split a feature. Law
and tax cells cite §12 by id; what no official source confirmed is in §8, not in a cell. The last row lists the
features where all five answers are "none".

| # | Country | Payments | Tax / statutory | Reconciliation | Report | Automation |
|---|---|---|---|---|---|---|
| SM1, SM13 | All | None in Purchase; payee data only in C (`ADR-018:61`) | Supplier tax ids in C | Extension rows follow `accounts.supplier.changed` (`ADR-018:81`) | Suppliers without purchasing data | Purchasing data defaults from the category |
| SM3, SM4, AG2 | All | None | Prices net of VAT; PK prices of Third Schedule goods also carry the printed retail price (INV §2.8; STA s.2(27), §12 PK11) | Bill price vs agreed price (MT5) | Price variance (RP5) | Price picked from the agreement, else the list, else the last price |
| RQ1-RQ6, PO1-PO5 | All | None | None until the bill | Commitment = open order value (MN5) | Open orders (RP1) | Requisition from reorder suggestions; order from an approved requisition with a preferred supplier and price |
| PO11 | NO, SE, DK, FI, IS | None | VAT estimate per line from the item's tax class; services bought abroad use the packs' reverse-charge codes (NO import codes 81 and 83, `accounts-packs-2026-2.md:1107`; DK, FI, IS `:617`, `:647`, `:669`); the reverse-charge law per country was not re-read (§8) | Order tax vs bill tax (information only) | — | Tax code proposed from tax class and supplier |
| PO11 | PK | None | Sales tax on goods, standard rate from the pack. Input tax needs an invoice in **our** name with **our** STRN (STA s.7(2)(i), §12 PK5: the order prints them, PO6) and the supplier's STRN (C-20, C:352); it is refused for goods the supplier did not declare in its return (STA s.8(1)(l), §12 PK6) | Claimed input tax vs supplier's reported sales (Annex-A, IX7) | — | As above |
| PO1-PO3, MN7 | PK | Accounts withholds at payment: income tax (ITO s.153, base gross including sales tax, §12 PK1-PK2; yearly floors Rs 75,000 goods and Rs 30,000 services, PK3) and **sales tax withheld by the buyer** (STA s.3(7) and Eleventh Schedule, §12 PK16: 1/5 of the invoice's sales tax from an active taxpayer, 1/10 from a wholesaler, dealer or distributor, 5% of gross value from a non-active supplier); codes `PK-WHT-153-*` and `PK-WHT-ST` exist in C-13 (C:339) | Rates and floors live in the pack, never in Purchase | Withheld amounts vs payment (C-13) | Expected withholding on open orders | The order shows the expected net payable; a warning when the supplier is not on the ATL (rates are higher); ATL status read from C-20's snapshot until FBR is a `BusinessRegisterLookup` adapter (§2.15) |
| PO17 | PK | As All | Provincial sales tax on services (Sindh, Punjab and others) withheld by service buyers: provincial law not read (§8, verdict A8); STA s.3(7) excludes provincially taxed services | — | — | Row completed once the provincial laws are read (before PUR-3's plan) |
| PO25, MN2, MN3 | NO | Import VAT not paid at the border (§12 NO1); how duty is collected (forwarder or customs credit) is not verified (§8) | Import VAT calculated by the VAT-registered business and entered in the VAT return (Skatteetaten, §12 NO1), codes 81 and 83 (`accounts-packs-2026-2.md:1107`) | Charges accrued at receipt vs charge bills | Landed cost per receipt (RP10) | Charges spread by value, quantity or weight (INV-3 engine) |
| PO25, MN2, MN3 | SE | Import VAT reported and paid to Skatteverket; what is paid to Tullverket is part of the base (§12 SE1) | Import VAT boxes 50 (base), 60-62 (output VAT by rate 25 %, 12 %, 6 %), 48 (deduction) (§12 SE1; `accounts-e.md:265` maps SE-MOMS-IMPORT to 50, 60, 48; boxes 61 and 62 exist with no rule in the pack, `:267-268`: import at 12 % and 6 % needs codes, for the lead) | As NO | As NO | As NO |
| PO25, MN2, MN3 | DK | Duty to customs (collection not verified, §8); import VAT on the VAT return | Import VAT is 25 % of the customs value plus transport and insurance, entered as VAT on purchases abroad (Skattestyrelsen, §12 DK1); DK-MOMS-IMPORT (`accounts-packs-2026-2.md:617`) | As NO | As NO | As NO |
| PO25, MN2, MN3 | FI | Not verified (§8) | FI-ALV-IMPORT, AVL 86 a § (pack row, `accounts-packs-2026-2.md:647`); the law was not re-read (§8, verdict A3) | As NO | As NO | As NO |
| PO25, MN2, MN3 | IS | Duty and VAT paid at customs | IS-VSK-IMPORT-PAID, VAT paid at customs deducted as input (pack row, `accounts-packs-2026-2.md:670`; the law was not re-read, §8) | As NO | As NO | As NO |
| PO25, MN2, MN3, MN9, MN11 | PK | Duty, sales tax and income tax at import are paid on the goods declaration, not through a supplier bill (MN11); payment by PSID and letters of credit are not verified (§8) | Sales tax at import is claimable input tax on a goods declaration in our name with our registration number (STA s.7(2)(ii), §12 PK7). Income tax at import (ITO s.148) is a minimum tax for commercial importers, not for an industrial undertaking importing for its own use (s.148(7), §12 PK8); whether any part may enter stock cost is an accountant question (ERP-Q1, §8). Value-addition sales tax at import: not verified (§8) | Goods declaration totals vs charges spread (charge bills and MN11 payments) and LC retirement | Landed cost per shipment | Shipment cost sheet from the declaration |
| IX6 | SE, DK, FI | None | Intra-EU acquisitions by reverse charge and Intrastat arrivals above a threshold: not verified (§8; SCB and the Danish and Finnish authorities not read) | Intrastat arrivals vs EU acquisitions on the VAT return | Intrastat draft (Accounts E) | Draft from posted receipts and bills |
| IX6 | NO, IS | None | No Intrastat (EEA, not EU; Catalogue:37-38) | — | — | — |
| GR1, GR3, MN10 | All | None | None on the receipt | GRNI per receipt line = received not billed (`ADR-018:41`); stock receipts only | GRNI ageing (RP3, Inventory) | Draft receipt from a despatch advice later (GR10); a person confirms |
| MT1-MT6 | All | Bills on hold are not offered for payment | Tax on the bill as C decides it (C:333); the tax point of a bill posted late stays its own (`taxPointDate`, C-5, C:331) | Order = receipt = bill within tolerance; GRNI cleared by `receivedValue`; a stock line never billed above the received quantity (S13) | Match exceptions (RP7); bills awaiting receipt | Automatic match on order reference; a bill awaiting receipt becomes submittable when the receipt posts (S13) |
| MT7 | All | Posted bills become payable | — | Purchasing-created bills: C-28 as approved (two people on the order or receipt). Bills typed in Accounts or e-invoices: only three-way matches, where a receiver other than the buyer confirmed the goods or service (decision 4) | Bills posted by match | Posting of matched bills (off by default, decision 4) |
| MT8 | NO | None | Sellers issue e-invoices from **2027-01-01**; the buyer's organisation number on the sales document from **2028-01-01**; the duty to receive and electronic bookkeeping from **2030-01-01**; formats EHF Billing and Peppol BIS Billing 3.0 or later, plus the self-billing variants (Skatteetaten, §12 NO2; EHF = Peppol BIS with Norwegian rules, §12 NO3). So suppliers send EHF from 2027 to every buyer that can receive: inbound is in scope for the Norway launch (docout C-27, `accounts-docout.md:160-161`), not only from 2030 | Inbound e-invoice to order | Received invoices not matched | Match by BT-13, BT-132, BT-12, BT-16; BT-10 route (MT8, PO26) |
| MT8 | SE, FI, IS | None | Peppol and Finvoice receipt (`accounts-docout.md:151-156`); Svefaktura is withdrawn (SFTI, §12 SE4): inbound answers "format not supported" | As NO | As NO | As NO |
| MT8 | DK | None | NemHandel with OIOUBL 2.1 beside Peppol BIS (§12 DK3; OIOUBL 3.0 cancelled; the move to Nemhandel BIS 4 in 2028–2029 is a consultation note, dates can move). A registered bookkeeping system must receive e-invoices and send response documents (§12 DK4, guidance level; BEK nr 97/2023 bilag 2 not opened, §8): MT15 is in scope for a Danish go-live | As NO | As NO | As NO |
| MT8 | PK | None | FBR Digital Invoicing is the seller's duty: a registered person is required "to issue electronic invoices" (STA s.23(3), §12 PK9). Whether the buyer can read the supplier's invoice from FBR is not verified (§8, PK10) | Bill vs order | As NO | Typed or imported bill matched to order; an FBR read path is checked before PUR-5's plan |
| MT9, MT10 | All | None | None | PPV nets to zero per receipt line for FIFO and average items, returns after the bill included (S1, S16); FX difference to exchange gain or loss (S15) | Price variance (RP5) | Inventory posts the cost correction on `accounts.purchase_bill.posted` (`ADR-018:78`) |
| RT1-RT4 | All | Credit is used in the next payment or refunded (C:355, C-23) | Debit note tax as C-10 (C:336) | Returns not credited = GRNI debit per supplier | Open returns (RT4) | Debit note drafted from the return |
| RT2 | PK | As All | Input tax adjustment inside the pack's credit-note window (C:336); the window in STA s.9 and the Sales Tax Rules was not re-read (§8, PK13) | As All | As All | Warn before the window closes |
| MN1 | SE, DK, FI | Advance paid by Accounts against the prepayment invoice | Input VAT on the advance at the later of payment and invoice date (C:357) | Advance deducted on the final bill (C:357) | Open advances per order | Payment request when the order is approved |
| MN1 | NO, IS | Advance as a payment on account (C:341) | No VAT on advances (C:357) | As SE | As SE | As SE |
| MN1 | PK | Advance against the prepayment invoice | Input tax at the prepayment invoice date (C:357); withholding at payment (C:339) | As SE | As SE | As SE |
| MN4 | All | None | Accrued costs in the period's accounts | Accrual = received not billed (non-stock and service; stock lines too when valuation is off, S17) at period end; reversed on day one of the next period (`BE/docs/api/accounts-a4.md:173`) | Received not billed, non-stock | Accrual journal proposed at period end; a person posts it |
| MN5 | All | None | None | Commitments + actuals ≤ budget (`ADR-022:192`) | Commitments vs budget (RP9) | Reserve on approve, release on close, consume at posting (`ADR-022:199-205`) |
| MN6 | NO, SE, DK, FI | Payment reference from the bill (KID, OCR, FIK, viite, RF; C:354) | — | — | — | Terms and reference copied to the bill |
| PK s.73 | PK | Payment channel recorded (C-29, C:361) | Input tax is lost when purchases from **one supplier in one tax period** exceed Rs 50,000 **in aggregate** and are not paid through a bank (utility bills excluded), and when a credit purchase is not paid through a bank within **180 days** of the tax invoice: STA s.73(1), (2) (§12 PK4; the aggregate words were added by Finance Act 2024). C-29 tests per bill and marks the threshold and the 180-day rule "verify"; both are law (for the lead: C-29 amendment, §11) | Per supplier per tax period: non-bank payments vs the Rs 50,000 aggregate; credit purchases unpaid through a bank vs 180 days | Suppliers near or above the aggregate this period; credit bills nearing 180 days | Warn on the order when the supplier's non-bank payments this period would pass the aggregate, or the supplier is usually paid in cash |
| IX9-IX11 | All | None | Retention from the packs' one table per country (IX11): NO vouchers 5 years after the year end and agreements 3 years 6 months (Bokføringsloven § 13, §12 NO5; § 13 changes on 2027-01-01, re-read before build); SE 7 years (§12 SE3); DK 5 years (§12 DK2); PK 6 years (STA s.24, ITO s.174(3), §12 PK15) | — | — | Import with refusals per row |
| All others: SM2, SM5-SM12, SM14, RQ7-RQ11, PO6-PO10, PO12-PO24, AG1, AG3-AG7, GR2, GR4-GR14, MT11-MT14, RT5, RT6, MN8, RP1-RP14 (as listed), SV1, SV2, IX1-IX5, IX7, IX8, IX12, LG1-LG8, PO26, MT15 | All | None beyond the bill and payment in C | None beyond the rows above | Covered by the rows above where they post | Their own report rows (§2.9) | None built now beyond the rows above |

## 4. Large multi-company needs

- **One purchase order belongs to one company.** Books belong to companies (`WS/docs/domain/RULES.md:121-128`) and one
  company never posts into another's books (INV S3c-1, INV:483). So an order never has lines for two companies. This is
  settled (S6).
- **Central purchasing**, three models:
  1. **Group agreements, local orders** (decision 10): a parent negotiates once; each company orders, receives, is
     billed and pays in its own books. Feature `GROUP_PURCHASE_AGREEMENTS`, company scope, off by default, the parent's
     switch counts and a franchise opts in (RULES §8, `RULES.md:154-167`). **This is a change of the company
     boundary, not a fit inside it.** The agreement names a supplier (a party) and carries prices (values). ADR-018
     says (quoted as written) "No sharing of parties across companies in v1" and "Two companies that deal with the same firm hold two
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
  the app). **One rule per document for hiding cost:** Purchase's price-read code governs Purchase's own documents
  (requisitions, orders, agreements, price lists, Purchase reports); on Inventory's Receipt, every cost field,
  including Purchase's expected unit cost and charges, is hidden by Inventory's value-read code alone (INV decision
  18, INV:1036), never by a second Purchase code. A stock receipt against an order has **one** code, Inventory's `INVENTORY.RECEIPT.CREATE` on the one
  Receipt document (INV-0 plan §3.4); Purchase adds no second code for it, and its order link is checked by
  purchasing-service's internal API (S23). Branch-limited
  access follows the platform lane (INV §7). The Owner gets every code (`standard-roles.md:40`, `:75`).
- **Separation of duties** (S9, decision 13). The backend already refuses "approve what you submitted" where money or
  approval is involved (`standard-roles.md:49-52`), with the Owner rule of the 4.11 switch (S9). Purchase adds the
  purchase-to-pay chain: **supplier creator**, requester, buyer, receiver, bill approver, payer and supplier-bank
  changer. The supplier creator is in the chain because a buyer with quick add (SM9 needs
  `ACCOUNTS.SUPPLIER.CREATE`, `ADR-018:90`) could create a supplier and then order from it, the classic fake-supplier
  path. Two links are enforced always; the rest are company settings with a conflicts report (RP12). The pairs are
  not a Purchase-only list: they are Purchase's contribution to **one system-wide list of conflicting duty pairs** in
  `standard-roles.md` (the way INV-0 J4 settled Inventory's with default roles), read by one conflicts report
  (decision 13, PRINCIPLES 10).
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
(`BE/services/accounts-service/src/main/resources/packs/2026.2/account-roles.csv:40`; for returns only as the fallback of S16). Two roles are new and need a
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
| Bill, matched stock line (billed quantity ≤ received not billed, S13) | C, PI (C:359) | GRNI `receivedValue`; PPV the unit-price difference at the receipt rate; exchange difference (S15); input VAT; non-deductible tax added to the PPV line with its own tag (S18) | AP_CONTROL | Bill posting |
| Bill, stock line billed above the received quantity | Nothing: the bill stays a draft "awaiting receipt" (S13) | — | — | Becomes submittable when the receipt posts |
| Bill posted, price difference on a FIFO or average item (S1) | Inventory, IV, on `accounts.purchase_bill.posted` (`ADR-018:78`) | INVENTORY (on-hand share), COGS (sold share) | PPV (or the reverse) | Same day as the bill |
| Bill, non-stock or service line | C, PI | The order line's account and dimensions; input VAT | AP_CONTROL | Bill posting; consumes the commitment (`ADR-022:205`) |
| Charge bill line, estimated or not (C's new landed-cost line kind, §5.2) | C, PI | LANDED_COST_CLEARING the charge net (account by role, never picked by a person); input VAT | AP_CONTROL | Bill posting |
| Charge paid without a supplier bill (MN11, With Accounts D) | D, bank-out line of the same landed-cost kind | LANDED_COST_CLEARING the charge; claimable import tax to input tax (PK: STA s.7(2)(ii), §12 PK7) | Bank | Payment date |
| Charge spread (Inventory, on the charge line's event): billed or paid minus estimated for that receipt | Inventory, IV | INVENTORY (on-hand share), COGS (sold share) | LANDED_COST_CLEARING (or the reverse when the estimate was higher) | Same day |
| Return before the bill | Inventory, IV | GRNI (received unit value) | INVENTORY | Return date |
| Return after the bill (S16), Inventory side | Inventory, IV | GRNI (received unit value × returned quantity); PPV (the S1 correction per unit × returned quantity); the **charge type's expense account** for the landed-cost share of the returned units, which the supplier does not refund (`INVENTORY_ADJUSTMENT` only when the charge type has no expense account; INV-0 J3 note, review N3) | INVENTORY at that receipt line's corrected unit cost (exact cost reversal, FIFO and average) | Return date |
| Return after the bill, debit note | C, PD (C-10, C:336) | AP_CONTROL | GRNI at the bill line's received unit value; PPV for the rest | Debit note date |
| Prepayment | C, PY (C:357) | SUPPLIER_ADVANCES, input VAT where due | Bank | Payment approval |
| Prepayment deducted | C, PI (C:357) | AP_CONTROL | SUPPLIER_ADVANCES, input VAT (negative base) | Final bill |
| Period end: received not billed, non-stock and service | A person posts a JV with automatic reversal (`accounts-a4.md:173`), drafted from Purchase's list (decision 2) | The order line's expense account and dimensions | ACCRUED_PURCHASES | Last day of the period; reversed on the first day of the next |

GRNI for stock lines needs no period-end accrual: Inventory already credits it at receipt.

**Worked numbers for a return after the bill (S16; FIFO, one receipt line).** Receipt 100 units at 10: DR INVENTORY
1 000 / CR GRNI 1 000. Sale of 40: DR COGS 400 / CR INVENTORY 400. Bill 100 at 11 = 1 100: DR GRNI 1 000, DR PPV
100 / CR AP 1 100. S1 correction: DR INVENTORY 60 (60 on hand × 1), DR COGS 40 / CR PPV 100. Return of 20 after the
bill: Inventory DR GRNI 200, DR PPV 20 / CR INVENTORY 220; C's debit note for 20 at 11: DR AP 220 / CR GRNI 200, CR
PPV 20. Result: GRNI 0; PPV 0; INVENTORY 440 = 40 units × 11; COGS 440 = 40 × 11; AP 880 = 80 × 11. With an
expected freight of 1 per unit accrued at receipt and still on the returned units, Inventory also credits INVENTORY
20 and debits the freight charge type's expense account 20 (not the shrinkage account; INV-0 J3 note, review N3). The plan step of PUR-6 repeats this with an average-cost item.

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
| C-21 on a GRNI line: the non-deductible tax is added to the PPV line with tag `NON_DEDUCTIBLE` (C-9 gives a GRNI line no account of its own, C:335; C-21 adds it to "the line's cost", C:353) | C-9 / C-21 wording | S18 |
| A new line kind `LANDED_COST` beside `NORMAL`, `ADVANCE_DEDUCTION`, `GRNI` (`V31__c_payables.sql:598`): linked to receipt lines or a shipment, charge type, posts to `LANDED_COST_CLEARING` by role, never picked by a person (as the GRNI check, `V31:644-648`); a C-6 exception like the GRNI one (C:332) | C amendment (C-6, C-27), built with ACC-STOCK-LINES for INV-3 | S14, INV-0 J3 |
| Valuation off: Purchasing creates ordinary bill lines for stock (not the GRNI kind), by the rule of the receipt line | C-27 wording | S17 |
| `sourceLineId` points to the Inventory Receipt line, which carries the order line | C-27 wording | INV decision 8; decision 1 |
| C-28 is unchanged for Purchasing-created bills. If decision 4 is approved: a bill typed in Accounts or an inbound e-invoice that is matched three-way within tolerance may post without an Accounts approver. C only reads the match result; **the amount cap is not a C rule** | docout C-21 wording (`accounts-docout.md:174`); C reads the AL policy | Decision 4 |
| The touchless amount cap lives in approval limits, as a policy of the bill kind ("no Accounts approver below X when the match is three-way within tolerance"). If AL cannot express a band with no step, AL records why and the smallest change that lets it; no second threshold grows in C | AL amendment (Accounts lead) | Decision 4; PRINCIPLES 10 |
| Two general approval rules defined once in the shared approval model, for every kind (purchase orders now, sales orders and journals later): **re-approval on change** (value above the approved band or up by more than a company %, supplier, line, account, prepayment terms, currency or ship-to company address) and **carry-over** (a document made from an approved one, same counterparty and not above the approved value, carries that approval) | AL §3 amendment (AL:71-117) | Decisions 6, 7; PRINCIPLES 10 |
| One retention table per country in the packs, used by every module: NO vouchers 5 years, agreements and correspondence 3 years 6 months (re-read: § 13 changes 2027-01-01); SE 7; DK 5; PK 6 (§12) | Pack edition (Accounts lead) | IX11; PRINCIPLES 11 |
| C-29: the s.73 test sums non-bank payments **per supplier per tax period** against Rs 50,000 (utility bills excluded), and the 180-day bank rule for credit purchases is law, not a proposal (§12 PK4) | C-29 amendment (Accounts lead) | PK s.73 row of §3 |
| New roles `LANDED_COST_CLEARING` (protected control kind like GRNI: PAYABLES, BANK and Inventory's machine client only; manual journals refused once used) and `ACCRUED_PURCHASES` | Pack edition (PACK-INV) | Decision 2, INV-0 J3 |
| Close checklist rows (A2): "bills awaiting receipt" (with the list for a manual accrual where control of the goods has passed; the accounting rule is not verified, §8), "landed-cost estimates not billed for more than N days", "charges billed or paid and not spread", "open match exceptions"; for non-stock "accrual not posted" as a warning. Received-not-billed stock ageing is Inventory's GRNI row (INV §8.7, R11), not a second Purchase row | A2 amendment (INV §8.7 pattern) | Period close |
| Roadmap L.12 reworded: GRNI stays Inventory-posted and C-cleared; Purchasing does quantity matching | roadmap:207; backlog:252 (GRNI owner row) | §9.2 |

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
| Inventory's slices INV-0 to INV-9 merged: items, stock ledger, Receipt document, landed-cost engine, reorder suggestions (INV-7, for RQ3), batches (INV-9, for GR7) | INV §9.2 (INV:836-858); INV decisions 14, 20 (INV:1009, :1046) | Every stock receipt; S19 |
| ADR-018 wording for the Receipt (decision 1), Jabran's explicit yes, folded into INV-0e's single ADR-018 amendment | `ADR-018:30` | GR1 |
| C amendments of §5.2 | C:359-360 | MT1-MT10 |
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
| AL amendments: the touchless cap as a policy of the bill kind; re-approval on change and carry-over defined once in the shared approval model (§5.2) | AL §3 (AL:71-117) | Decisions 4, 6, 7 |
| ADR-037 amendment: FBR STRN and ATL status as a `BusinessRegisterLookup` adapter (§2.15) | `ADR-037:387` | IX8, MN7 live checks (until then the C-20 snapshot) |
| Attachments slice (requisitions, quotes, orders, agreements) | roadmap Phase 5 attachments slice | Quote behind an award (RQ6), agreements (AG1, AG2; NO keeps agreements 3 years 6 months, §12 NO5); each slice adds attachments as soon as the attachments slice exists |
| Multi-currency 5.9 as a **go-live gate** for any importing customer | roadmap:147 | PO12, PO25, MT10 |

### 6.2 Slices

| Slice | Holds | Risk |
|---|---|---|
| PUR-0 | Contract: purchasing-service, permission manifest and defaults, roles, events, reporting facts, entitlement mapping (incl. LG2: `GOODS_RECEIPT` per branch), approval kinds with the 4.11 Owner flag, the internal order-link API for Inventory's Receipt (S23), separation-of-duties rules (LG7); the C amendments agreed with the Accounts lead; this scope's decisions applied. Cross-cutting from here on, in every slice's definition of done: audit trail with before and after (IX10), retention per country (IX11), keyset lists and stored totals (LG6), the LG7 checks of the slice's own actions | **security** |
| PUR-1 | Supplier purchasing data, supplier item numbers, units, price lists, discounts, lead times, approved supplier list, procurement categories, imports (SM1-SM9, SM14, IX9); first functional slice, so `PURCHASING` flips to implemented here (INV-0 J1 rule) | **security** (SM9 creates suppliers in Accounts through C's service API, a rights path) |
| PUR-2 | Requisitions with approval; from reorder suggestions; buyer workbench (RQ1-RQ3, RQ5) | security (rights, approvals) |
| PUR-3 | Purchase orders, change orders, approval bands, close and cancel, output by PDF and e-mail, expediting, service orders, inter-company marker, buyer reference, expected net payable with PK withholding (PO1-PO14, PO16, PO17, PO24 marker, PO26, MN7; PO15 is a later feature) | security (approvals) |
| PUR-3b | RFQ and quote comparison (RQ6), supplier rating (SV1) | normal |
| PUR-4 | Goods receipt of stock lines on Inventory's Receipt with the order-link check (S23); tolerances; receipt confirmation of non-stock and service lines in purchasing-service; Returns location; receipt reversal; batches at receipt (INV-9 is built before Purchase, so it is merged by then); the ordered quantity for Inventory's blind-receiving setting (GR1-GR7; GR13 is Inventory's) | **money**, security (cross-service check) |
| PUR-5 | Matching: bill from receipt, matching Accounts and e-invoice bills, two- and three-way, tolerances, payment hold, matched-bill posting switch, price-difference cost correction, FX split, "no order, no pay" (MT1-MT11) | **money** |
| PUR-6 | Returns, debit notes, replacement deliveries, supplier credit tracking (RT1-RT5) | **money** |
| PUR-7 | Expected charges on orders, accrual at receipt on `LANDED_COST_CLEARING`, clearing by charge bills, spread of differences (MN2, MN3, RP10) | **money** |
| PUR-8 | Commitments: ADR-022 stage 2 check points, reserve, release, consume (MN5) | **money** |
| PUR-9 | Prepayment terms and payment requests (MN1, MN6) | **money** |
| PUR-10 | Blanket orders, price agreements, group agreements (AG1-AG3) | money (prices), **security** (AG3 crosses companies) |
| PUR-11 | Period end: received-not-billed list and accrual proposal, close checklist rows (MN4) | **money**, statutory |
| PUR-12 | Reports (RP1, RP2, RP4-RP8, RP11, RP12); prices left out by the backend for people without the price-read code (S20) | **security** (rights decide what each report shows) |
| PUR-13 | Import shipments: several orders per shipment, bill of lading and customs entry numbers, shipment cost sheet (PO25), feature off by default; with decision 17's answer, charges paid without a supplier bill (MN11) on Accounts D's bank-out line | **money**, statutory |
| Later features (backlog) | Peppol ordering and despatch advice, supplier portal, punch-out, onboarding, contracts, rebates, quality inspection, goods in transit, letters of credit, recurring orders, retention money, milestone orders, approval limits per branch | — |
| With other modules | Sales (drop ship, special orders, inter-company sales side), Manufacturing (subcontracting, MRP, scheduling agreements, quality), Fixed assets (capex), Accounts E (Intrastat, Annex-A, Annex-H1), Accounts D (charges paid without a bill), Accounts (attest flow), HR (line-manager steps), reporting (spend, commitments) | — |

Order: PUR-0 → PUR-1 → PUR-2 → PUR-3 → PUR-4 → PUR-5 → PUR-6 → PUR-7 → PUR-9 → PUR-11 → PUR-3b → PUR-10 →
PUR-12 → PUR-8 → PUR-13. Why: the purchase-to-pay chain (order, receipt, bill, return) first, because it is the
money path and everything else hangs on it; landed costs right after, because importers cannot go live on actual cost
without them (INV decision 9 note, INV:978-980); PUR-8 late because it waits for ADR-022 stage 2; PUR-13 last because it
waits for 5.9 and, for charges paid without a bill (MN11) and letters of credit, Accounts D. Money slices get the money guardrails: a test per finding,
invariant checks before push, the second seat on money and rights. Invariants to add: GRNI per receipt line never
debit; a GRNI bill line's quantity never above the received-not-billed quantity of its receipt lines (S13); PPV per
receipt line nets to zero for FIFO and average items, returns after the bill included (S1, S16); the
`LANDED_COST_CLEARING` balance per receipt (or shipment) equals the estimates posted at receipt not yet billed minus
the charges billed or paid not yet spread, and each of those two parts is never negative; every open commitment
points to an open source line.

Build start: Purchase is built after Inventory's slices INV-0 to INV-9, as approved (INV decisions 14
and 20, S19). RQ3 (reorder suggestions, INV-7) and GR7 (batches, INV-9) are therefore not waiting on anything.

## 7. Decisions

### 7.1 Settled from our rules or the law (no question)

Each rule follows from the approved sources named beside it. Where a rule also rests on an outside standard that was
not read in full (IAS 2, IAS 21), that part is in §8 and the country accountant (ERP-Q1) confirms it before the slice
that builds it.

| # | Settled | Source |
|---|---|---|
| S1 | On FIFO and average items, the bill's price difference moves into stock (on-hand share) and COGS (sold share); the PPV account nets to zero per receipt line. PPV stays a real result only for standard cost, which comes with Manufacturing. | `ADR-018:78` ("Inventory adjusts valuation"); INV decision 9 ("actual-cost correction of the on-hand share come with Purchase v1", INV:976-977); IAS 2 summary page: all costs of purchase (§12 A1; the standard text is in §8) |
| S2 | GRNI for stock: Inventory credits it at receipt; C clears it at the bill; Purchasing matches quantities. | `ADR-018:41`; C:359; INV decision 8 |
| S3 | Purchasing never stores supplier names, tax ids or bank details; it reads them from Accounts. | `ADR-018:55`, `:61` |
| S4 | Payment terms and default accounts come from the Accounts supplier record. An order may show agreed terms; the bill's due date decides. | `ADR-018:57` |
| S5 | Prepayments: Purchase asks; Accounts pays with C-25 (or a payment on account where no prepayment invoice exists, NO and IS); the final bill deducts it. | `ADR-018:28`; C:341, C:357 |
| S6 | One order belongs to one company; no order spans companies. | `RULES.md:121-128`; `ADR-018:49` |
| S7 | Commitment mechanics follow ADR-022 D11: reserve on approval, the order replaces the requisition, the bill consumes. | `ADR-022:199-205`, `:259` |
| S8 | Approvals use the shared approval model with kinds registered in user-service; no Purchase-only approval engine. | AL:47 (L-6), AL:71-117; `iam.approval_kinds` (`BE/services/user-service/src/main/resources/db/migration/V48__approval_stand_ins.sql:9-21`) |
| S9 | Nobody approves a record they submitted, enforced in the backend: the requester does not approve their requisition, the buyer does not approve their order. The Owner is the audited exception (D-R8) **unless** the company has set the approval kind's `ownerOwnAllowed` flag to false (own-journal switch 4.11): then the Owner's own item is refused, and the "another approver exists" read fails closed. Purchase registers `PURCHASE_REQUISITION` and `PURCHASE_ORDER` with that flag, as INV-0 does for its kinds (INV-0 plan G8). | `standard-roles.md:49-53`, `:368` (D-R8); `BE/docs/api/accounts-approval-limits.md:333` (`ownerOwnAllowed`, 4.11 OD-2); `BE/docs/agents/own-journal-switch/decisions.md:21-22` (OJ-1, OJ-4 fail closed) |
| S10 | Order lines carry the shared dimensions from the first slice. | `ADR-021:79` |
| S11 | Purchase returns and replacement deliveries are Purchase's; returns move stock through Inventory at the receipt line's corrected cost (S16). | `design-brief-common.md:56`; INV §5 (INV:634) |
| S12 | Supplier quick add from Purchasing creates the supplier in Accounts without bank details. | `ADR-018:24`, `:137` |
| S13 | **A stock bill line posts only against received quantity.** Its quantity may not exceed the received-not-billed quantity of its receipt lines. A supplier invoice that arrives before the goods (or bills more than arrived) stays a **draft bill marked "awaiting receipt"**; it becomes submittable when the receipt posts, or is discarded with a reason when the supplier corrects its invoice. A quantity difference is never price variance; only a unit-price difference goes to PPV and through S1. A bill posted later keeps its own VAT tax point. The full solution for goods owned at shipment (Incoterms) is goods in transit, GR12, a later feature as Inventory placed it (INV L9); until then the close row "bills awaiting receipt" lists them for a manual accrual where control has passed (the accounting rule is in §8). | INV §9.1 invariant "GRNI cleared only against a posted receipt" (INV:834) and decision 8 (b) (INV:972); C-27 needs `receivedValue` and `source_line_id` (C:359; `V31__c_payables.sql:644-648`); C-5 `taxPointDate` (C:331); review P2, P15 |
| S14 | **Expected charges and accrual at receipt.** Expected charges per order line by charge type (freight, duty, insurance, handling), with a supplier per charge when known; at receipt Inventory adds them to stock cost against the one landed-cost clearing role; charge bills (and charges paid without a bill, MN11) debit that role; Inventory spreads the difference to stock and COGS as S1. Charges with no estimate use the same role through the INV-3 path. The role itself is asked once, in INV-0 plan J3. | INV decision 9: "Purchase later adds expected charges on orders and accrued landed costs" (INV:975-977); INV decision 20 note (INV:1046) |
| S15 | **Exchange difference between receipt and bill.** C-27's `net − receivedValue` is split: the unit-price difference at the receipt-date rate goes to PPV (then S1); the difference caused by the rate between receipt and bill goes to exchange gain or loss. Needs the C-27 amendment with 5.9 (§5.2). | C:359; the IAS 21 reading (GRNI is monetary, rate changes to profit or loss, stock at the transaction-date rate) is **not verified** (§8, verdict A2): ERP-Q1 confirms it before the C-27 split is built with 5.9 |
| S16 | **Return after the bill.** Inventory credits stock at the receipt line's corrected unit cost and debits GRNI (received value) and PPV (the S1 correction) for the returned quantity, and the charge type's expense account for any landed-cost share (`INVENTORY_ADJUSTMENT` only as the fallback when the charge type has none); C's debit note credits GRNI at the received unit value and PPV for the rest. GRNI and PPV then net to zero (worked numbers in §5.1). | C-10 (C:336); S1; INV-0 plan J3 note taking review N3 (`docs/agents/inventory/inv-0-plan.md:498-499`, `:611-612`: freight on returned units to its own expense account, not shrinkage) |
| S17 | **Valuation off.** Receipt posts nothing but records quantity and cost; the bill posts an ordinary line on the purchase account; received-not-billed stock lines join the decision 2 accrual; S1 and S14's spread do not apply; the bill line's kind follows the receipt line it clears (§5.1). | INV decision 6 (INV:907); INV decision 22's named exception (INV:1059) |
| S18 | **Non-deductible input tax on a stock line** goes to stock cost: C adds it to the PPV line with tag `NON_DEDUCTIBLE`, and S1 moves it to stock and COGS. | C-21 "added to the line's cost" (C:353); C-9 (C:335); IAS 2 cost of purchase includes non-recoverable taxes (§12 A1 summary; detail in §8) |
| S19 | **Build order.** Purchase is built after Inventory's slices INV-0 to INV-9; the order inside Purchase is §6.2's. | INV decision 20 (INV:1046) and decision 14 (INV:1009), approved |
| S20 | **Who sees purchase prices.** A price-read code; receivers and requesters see quantities only by default; the backend leaves prices out of responses, exports and reports. This code governs Purchase's own documents; on Inventory's Receipt, cost fields (including Purchase's expected unit cost) are hidden by Inventory's value-read code alone, and blind receiving (GR13) is a setting on Inventory's Receipt, off by default (§4 Rights; PRINCIPLES 10). | INV decision 18 as the Fable settlement settled it (INV:1036); large-customer features off by default (`large-customer-roadmap.md:11`) |
| S21 | `SUPPLIER_PORTAL` is not offered until IX4 is built: `released = false`, shown as "Coming later". | The released flag approved 2026-11-15 (`EntitlementService.kt:528-531`; INV-0 plan §1) |
| S22 | A Purchasing-created bill keeps C-28 as approved: it posts without an Accounts approver only when the order or receipt already had two people (`sourceApproval`, verified fresh). | C-28 (C:360), `ADR-018:67`, Jabran 2026-10-09 |
| S23 | **Receipt checks across services.** Each service checks only its own module's features. Stock lines are received on Inventory's Receipt (needs INVENTORY); its order link is checked by purchasing-service's internal API (PURCHASING, `GOODS_RECEIPT` at the branch, order status, tolerance). Non-stock and service lines are confirmed in purchasing-service, so a PURCHASING-only company needs no INVENTORY. One code for the stock receipt (`INVENTORY.RECEIPT.CREATE`). The shared security library changes once (INV-0b, items only). | `Endpoints.kt:48-54` (another module's feature code fails startup), `:123-137` (internal endpoint); INV decision 1 (INV:867); `ADR-018:65-67`, `:89-90` (documents created by other modules, fresh checks) |

### 7.2 Lead settles (follows from approved sources or a safe default)

The independent verdict (`docs/agents/purchase-scope/verdict-fable.md` §4) placed these eleven with the lead. Each row
gives the verdict's recommendation and a one-line reason; the lead records the answer here and in its inbox. Numbers
are kept from round 2 so earlier reviews still match.

| # | Question | Recommendation | Reason |
|---|---|---|---|
| 1 | Reword ADR-018:30 so the goods receipt of stock lines **is** Inventory's Receipt (with order links and Purchase's fields), non-stock and service lines are confirmed in Purchasing, and Purchasing owns the order and the match | Yes, written into INV-0e's single ADR-018 amendment, so ADR-018 changes once | Jabran already approved it as INV decision 8 ("this changes ADR-018", INV:923); only the wording is left (S23 is the cross-service check) |
| 7 | Re-approval of changed orders | Yes: again when the value goes above its approved band or rises by more than a company % (default 0 %), or the supplier, a line, an account, the prepayment terms, the currency or the ship-to company address changes; not for lower quantities, dates or text. Every change is a new version the supplier gets. Defined once in the shared approval model (§5.2), not in Purchase | Stops "approve small, raise later"; follows from S9 |
| 8 | "No order, no pay" per company, supplier or category | Yes: off / warn / refuse, off by default; the maverick-spend report (RP8) always | A setting with a safe default |
| 9 | Receipt tolerances | Yes: over-delivery refused by default (0 %), a % allowed per company, supplier, and item or unit group for weight- and length-based goods; a short delivery leaves the line open until a person closes it or a set number of days passes | A setting with a safe default; an over-delivery is a cost nobody approved |
| 11 | A simple RFQ (quote entry, comparison, award reason, no auctions) built now | Yes, late in the order (PUR-3b) | Small; auditors ask for the comparison behind an award |
| 12 | Rename `SUPPLIER_PORTAL` ("Supplier records and portal", on by default, Catalogue:204) to "Supplier portal", default off, hidden until built (S21) | Yes | Nothing was sold under it, and the name claims Accounts' data (supplier records are Accounts', `ADR-018:24`) |
| 13 | Separation-of-duties links beyond S9 (supplier creator ≠ buyer of that supplier; receiver ≠ buyer; bill approver ≠ buyer or receiver of that order) | Warn by default, may be set to refuse; defined in the **system-wide** duty-pair list in `standard-roles.md` (§4), the conflicts report RP12 always on; Accounts' own rules stay (bank-detail changes C:329, payments by a second person C:337) | Small companies cannot split roles; the report shows it |
| 14 | Orders by PDF and e-mail built now; Peppol BIS Ordering and despatch advice as later features | Yes, and the order snapshot is built now to map to Peppol Order (stable order-line ids, so suppliers can quote BT-132) | No ordering duty in the Norwegian rules read (§12 NO2; SE, DK and PK not verified, §8); the port already covers orders (`ADR-037:377`) |
| 15 | Order price from a valid agreement, then the supplier's price list, then the last price, else typed; the buyer may change it; a price above the agreed or listed one is flagged to the approver, no separate override approval | Yes | The order approval already puts a second person on the price |
| 16 | Drop ship with Sales (linked to a sales order, no stock move, the supplier's delivery confirmation is the receipt); subcontracting with Manufacturing; the textile outside processor (INV L10) stays a later feature | Yes | Matches the approved Inventory placement; both need the other module's document |
| 18 | Inter-company orders: Purchase only marks an order to a sister company (supplier with `linkedCompanyId`, PR-9) and keeps the transfer id, VAT by the company pair, same-country pairs first; the other company's sales order is created automatically only with Sales | Yes; until Sales exists the stock path is INV-4b | Same line as approved INV-4b; each company's books stay its own (`ADR-018:49`) |

### 7.3 Jabran's decisions

**Decided by Jabran 2026-12-17 (chat, asked one by one with the recommendation first): all eight as recommended.**

| # | Decision |
|---|---|
| 2 | Received-not-billed at month end: the system prepares one journal that reverses itself next month; a person posts it. |
| 3 | A bill priced above its order is recorded but held from payment until someone other than the buyer releases it. |
| 4 | Touchless booking of matched bills, strictly limited: the company turns it on; the receiver is not the buyer; never a supplier's first bill or the first after a bank-detail change; the e-invoice sender and bank account match; the amount cap lives in approval limits. |
| 5 | Stock purchases use budget only when the company turns on "control stock purchases". |
| 6 | Base: one approver on every request and order. Add-on: amount bands and budget checks. An order made from an approved request carries that approval. |
| 10 | A parent may share one supplier agreement with its companies through its own ADR-036 section, off by default and opt-in for franchises. Until then, companies copy it by import. |
| 17 | Import shipments and customs payments without a supplier bill (Pakistan importers) are built together with Purchase, off by default; MN11 is asked with it. |
| 19 | An inbound e-invoice or delivery notice creates only a draft receipt that a person confirms. |

J1 and J3 (shared with INV-0) stay with the Inventory plan, as one row each; they are not repeated here.

These touch money, the law, product direction or an approved scope, so they are Jabran's (verdict §4). Each has a
plain question, the options with the recommended one first, and the reason. Two more are asked once in the INV-0 plan
and **not repeated here**: **J1** (when a module can be sold and the kind of its new features; Purchase's
`GROUP_PURCHASE_AGREEMENTS`, `IMPORT_SHIPMENTS` and the PURCHASING switch follow the same answer) and **J3** (one
account for freight, duty and other charges until they are spread into stock, now including the round-3 change that
freight on returned goods goes to its own expense account): `docs/agents/inventory/inv-0-plan.md` J1 (`:440`), J3
(`:465`) and its final list (`:597-612`), as refreshed 2026-12-17 (`ca90ca70`).

**Decision 2. Costs received but not yet billed at month end**
- *Question:* Services and non-stock goods sometimes arrive before the supplier's bill. How should the month's
  accounts show that cost?
- *Options:* **(A, recommended)** At month end the system lists what arrived without a bill and prepares one journal
  that reverses itself on the first day of the next month; an accountant checks and posts it; every line keeps its
  cost centre and project. **(B)** The system posts the cost automatically at each delivery. **(C)** Nothing until the
  bill comes.
- *Why A:* the month is right either way, and A needs no new automatic posting into the books (Purchase posts no
  journal, §5.1; `MachinePostingService.kt:39-52` has no Purchasing source). A company may make "accrual not posted" a
  blocking close check.

**Decision 3. A bill with a higher price than the order**
- *Question:* When a supplier bills more per unit (or more in total) than the order allows, what happens?
- *Options:* **(A, recommended)** The bill is recorded, so the debt and the VAT are right, but it is **not paid** until
  someone with the release right lets it go; that person is not the order's buyer. Prices must match exactly unless
  the company sets a tolerance. **(B)** The bill cannot be recorded until the difference is fixed.
- *Why A:* blocking the bill hides a real debt and delays the VAT deduction; the hold stops the money, which is the
  risk. Later feature: tell the supplier through an electronic Invoice Response (MT15, §12 F3). A bill for more goods
  than arrived is not this case: it waits as a draft until the goods arrive (S13).

**Decision 4. Booking a matched bill without an accountant's approval**
- *Question:* When a bill typed in Accounts or received as an e-invoice agrees with the order and the delivery, may it
  be booked without an accountant approving it?
- *Options:* **(A, recommended)** Yes, only if the company turns it on (off by default) and only when: order, delivery
  and bill agree within tolerance, and someone other than the buyer confirmed the delivery; never on a supplier's
  first bill or while a bank-detail change is pending or recent; for e-invoices, only when the sender's network id
  matches the supplier's tax id and the bank account on the invoice equals the approved one; and below an amount the
  company sets in its **approval limits** (§5.2). Where it is on, "receiver is not the buyer" is enforced, not only
  warned. Bills Purchasing creates itself keep today's rule (S22). **(B)** No: every bill typed or received waits for
  an accountant.
- *Why A:* large customers get thousands of bills a month and this is the main saving; the identity checks stop a
  forged invoice from riding a real order; the amount cap lives in one place, approval limits. It changes document
  output's rule "always a draft bill a person approves" (`accounts-docout.md:174`).

**Decision 5. Budgets and stock purchases**
- *Question:* Most companies budget costs, not stock. Should buying stock use up budget?
- *Options:* **(A, recommended)** Only when the company turns on "control stock purchases" against a purchase plan;
  then the budget is used when the goods arrive. Non-stock, service and asset purchases always count when the budget
  check is on. **(B)** Every stock purchase always counts against a budget.
- *Why A:* matches how ADR-022 measures what is left (budget minus actuals on the budgeted account, `ADR-022:192`); a
  plan on a cost account would see stock commitments vanish with no actual. The plan is a quantity × price line on the
  stock account at branch level (`ADR-022:122`); both points go into ADR-022 stage 2's acceptance, and the feature
  stays behind that gate (PUR-8), off by default.

**Decision 6. Who approves purchases, and what the paid add-on adds**
- *Question:* How many people must approve a purchase request or order, and what is sold as the "Purchase approvals"
  add-on?
- *Options:* **(A, recommended)** Every request and order needs one approver other than the person who made it, in the
  base feature. Amount bands, up to three steps and budget checks come with the add-on `PURCHASE_APPROVALS`
  (Catalogue:203). An order made from an approved request (same supplier, not above the approved value) carries that
  approval and is asked again only when it rises or changes; this carry-over is defined once in the shared approval
  model (§5.2). **(B)** Bands and steps in the base feature too, no add-on. **(C)** No approval in the base feature.
- *Why A:* two people on every purchase is the floor (S9); without the carry-over the same spend is approved twice;
  what is sold as an add-on is a product call. Line-manager steps come when HR registers its resolver, cost-centre
  owner steps later (AL:48).

**Decision 10. One purchase agreement for a whole group of companies**
- *Question:* May a parent company share its negotiated supplier agreement (the supplier's tax id, items, prices,
  dates) with the companies it owns? Today nothing about a supplier crosses from one company to another.
- *Options:* **(A, recommended)** Yes, through its own section of ADR-036 that you accept separately from the shared
  item catalogue: what crosses, how each company finds its own supplier record by tax id (`ADR-018:47`), who sees
  prices (S20), every read audited (`ADR-018:96`); feature `GROUP_PURCHASE_AGREEMENTS`, off by default; a franchise
  only if it opts in (RULES §8). Built in PUR-10 after the section is accepted; until then a person who belongs to both
  companies copies an agreement by import (IX9). **(B)** No sharing: each company keeps its own agreements and copies
  by import.
- *Why A:* large groups buy centrally from day one (`large-customer-roadmap.md:7`); one price list for 30 companies
  instead of copies that drift; each company's books and supplier records stay its own. It does move the company
  boundary (`ADR-018:48`) and adds a shared-data policy to review. The section must say that a sole trader's tax id is
  a personal number in Pakistan and Sweden (personal data crossing companies).

**Decision 17. Import shipments, and customs charges paid without a supplier bill**
- *Question:* Should this module handle import shipments (one shipment for several orders, with bill of lading and
  customs entry numbers, and its freight, duty and customs costs spread into the goods), and should it, at the same
  time, record duty and taxes paid straight to customs, with no supplier bill (in Pakistan they are paid on the goods
  declaration)?
- *Options:* **(A, recommended)** Both, built together in PUR-13, off by default: shipments in Purchase, and customs
  payments on Accounts D's bank-out line, linked to the shipment and spread like a charge bill (MN11). PUR-13 then
  waits for multi-currency (5.9) and for D's bank-out line. **(B)** Shipments now, customs payments later: until then a
  Pakistani importer enters each customs payment as a bill to a "customs" supplier record (this stopgap must be
  tested end to end). **(C)** Both later.
- *Why A:* Pakistan is in the first market group, and its import taxes are paid on the goods declaration, not on a
  supplier bill; import sales tax is claimable on that declaration (STA s.7(2)(ii), §12 PK7). Shipments without MN11
  leave Pakistani importers on a workaround. Letters of credit stay later, with Accounts D.

**Decision 19. Deliveries announced by the supplier's own documents**
- *Question:* The approved Inventory scope offers "auto-receipt from a matching supplier e-invoice or ASN" (INV §3.9
  S2, INV:394). When a supplier's e-invoice or delivery notice arrives, may it book the goods into stock by itself?
- *Options:* **(A, recommended)** No: it prepares a **draft** receipt that a person counts and confirms (GR10, a later
  feature with IX2). **(B)** Yes: it posts the receipt by itself, as the approved Inventory wording allows.
- *Why A:* a receipt records a physical delivery and its count; a supplier's own document must not decide our stock
  and what we owe. It narrows approved Inventory wording, so it needs your yes.

## 8. Not verified

Nothing in this list is stated in the body as true. Each item is checked by the reader at plan/Define (PRINCIPLES 12)
or by the country accountant gate (ERP-Q1) before the slice that depends on it.

**Law and tax statements no official source confirmed** (the verdict's UNVERIFIABLE list, §1 of
`docs/agents/purchase-scope/verdict-fable.md`):
- PK10: whether a buyer can read the supplier's FBR digital invoice from FBR (the integration chapter of the Sales Tax
  Rules was not read); until checked, MT8 PK is "typed or imported".
- PK12: the Annex-H1 stock statement under SRO 55(I)/2025 (IX13): only secondary reports found; the SRO on fbr.gov.pk
  was not opened.
- PK13: the credit-note window for input-tax adjustment (STA s.9 and the Sales Tax Rules not re-read; RT2 PK).
- PK14: that duty and import taxes are paid on the goods declaration by PSID (customs rules not read; MN11).
- PK: the Cargo Tracking System "digital transport document" (STA s.2(9B) seen, the rule itself not read; GR5 field).
- PK: value-addition sales tax at import; letters of credit practice; whether any part of income tax at import may
  enter stock cost (ITO s.148 read; the costing question is ERP-Q1's); the comparative statement of quotes (RQ6) and
  retention money on orders (PO19) as Pakistani practice.
- A8: Pakistan provincial sales tax on services and its withholding by service buyers (provincial laws of Sindh,
  Punjab and others not read; §3 PO17 PK row).
- NO1 (part): how Norwegian duty is collected (forwarder or customs credit).
- NO6 and A4: reverse charge on services bought abroad (NO page returned 404; SE and DK not re-read).
- SE5: Intrastat arrivals and their threshold (SCB not read); intra-EU acquisitions by reverse charge for SE, DK, FI.
- DK1 (part): how Danish duty is collected; DK4: BEK nr 97/2023 bilag 2 itself (the receive-and-answer duty is
  confirmed at guidance level only; read the BEK before build).
- A1: IAS 2 in detail (only the IFRS summary page was read; S1, S18). A2: IAS 21, GRNI as a monetary item with rate
  differences to profit or loss (S15; ERP-Q1 before the C-27 split).
- A3: Finland and Iceland import VAT and the Finnish construction reverse charge (pack rows only; outside the first
  market group).
- A5: that VAT on goods not yet delivered is not deductible (S13), per country.
- A6: "no ordering duty for private businesses" for SE, DK and PK (decision 14); the Norwegian rules read put the duty
  on invoices only. Ordering duties for public bodies and public procurement laws (RQ10).
- The accounting rule for a manual accrual where control of goods has passed before receipt (S13, close row).
- How the Annex-A import row is evidenced when customs, not a supplier, is paid (MN11); the review named Swedish duty
  through the tax account, which §12 SE1 does not settle.

**Sources the verdict did not open directly** (quoted from a search result or a secondary path; re-open at Define):
- DK2: Bogføringsloven § 12 quote taken from the search result for the law text; the retsinformation page itself was
  not opened.
- DK3: the Nemhandel document strategy is a consultation note; its dates can move.
- F2: the OpenPeppol page read is the 2026-Q2 development release; pin the production release at Define.
- PK3: the withholding rates are from FBR's rate card, not the Finance Act text; rates belong in the pack.
- NO5: Bokføringsloven § 13 changes on 2027-01-01 (lov 19 juni 2026 nr. 39): re-read before build.

**Reference systems.** SAP S/4HANA, Dynamics 365, Business Central, NetSuite, Odoo, Visma, Tripletex, Fortnox,
e-conomic, Basware, Coupa and the Pakistani local ERPs (§2 comparison, the attest flow LG8, rebates AG5, the service
entry pattern, exact cost reversal on returns): no vendor document was read (verdict A7). They illustrate structure
only and never justify a rule; round 3 removed them from the "Why" cells and the decisions.

**Other open points.**
- The volume figures in §4 are assumptions, not customer data.
- INV cites the catalogue at older line numbers (INV:27, `EntitlementCatalog.kt:173-178`); on `origin/develop` the
  Inventory features are at Catalogue:181-186 and Purchasing at :199-204. INV's `roadmap:N` citations also point at an
  older roadmap; current lines are used here.
- ADR-022 stage 2 is Proposed; its D-numbers may change when accepted.
- The Peppol BIS Ordering document set and versions (decision 14): the list is in §12 F2, the production release is
  not pinned.
- Whether approval limits can express a band with no step (the touchless cap of decision 4, §5.2). If not, AL records
  why and the smallest change; the cap is not moved into C.
- Whether purchasing-service's order-link hold (S23) is better as a reservation or as a check at the
  `inventory.receipt.posted` event: the PUR-4 plan decides, with the security seat.
- Whether the A2 close checklist can take Purchase rows without a contract change was not checked.

## 9. Fit with the approved Inventory scope

### 9.1 Every "With Purchase" row of the Inventory scope, defined here

| Inventory row | What Inventory says | Purchase defines |
|---|---|---|
| §2.8 boundary (INV:185-186) | Supplier prices and price lists, discounts, item numbers, lead times | SM2-SM6, SM14 (built now) |
| I23 (INV:240) | Supplier item numbers | SM2 (built now) |
| I27 (INV:244) | Returnable packaging with Sales and Purchase | Later feature (backlog), with Sales; no Purchase row built now |
| L9 (INV:259) | Goods in transit by Incoterms | GR12 (later feature), PO16 field (built now) |
| L10 (INV:260) | Outside processor | PO22 With Manufacturing; L10 stays a later feature (decision 16) |
| S10 (INV:279), P2 (INV:296) | Suggestions to purchase orders | RQ3 (built now) |
| P7 (INV:301) | Drop shipment and special orders | PO21, PO23 With Sales (decision 16) |
| P9 (INV:303) | Multi-step receiving | GR9 (later feature) |
| P14 (INV:308) | Lead time from Purchase | SM5 (built now) |
| C8 (INV:322) | Expected and accrued landed costs | MN2, MN3 (built now), S14, INV-0 J3 |
| C9 (INV:323) | Late bill price corrects stock cost | MT9 (built now), S1 |
| X3 (INV:352) | Intrastat with Sales and Purchase | IX6 With Accounts E |
| §3.9 S2 automation (INV:394) | Auto-receipt from a matching e-invoice or ASN | GR10 (later feature): a **draft** receipt a person confirms (decision 19) |
| §5 (INV:630) | Supplier prices, discounts, item numbers, lead times | SM2-SM6 |
| §5 (INV:631) | Requests, orders, goods receipt, three-way matching | RQ1-RQ6, PO1-PO25, GR1, MT1-MT11 |
| §5 (INV:634) | Purchase returns, credit tracking, replacements | RT1-RT5 |
| §5 (INV:635) | Landed costs | MN2, MN3 |
| §5 (INV:637) | Quality inspection | GR8 (later feature) |
| §5 (INV:641) | Budget check on stock purchases | MN5, decision 5 |
| §5 (INV:645) | EDI | IX1-IX3, IX5 (later feature) |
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
5. Roadmap L.12 says "GRNI clearing moves to Purchasing" (roadmap:207; backlog:252). Under INV decision 8 and C-27,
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

### Final list of decisions (round 2)

Superseded in round 3 by §7.2 (lead settles) and §7.3 (Jabran's decisions). The build notes of the 2026-12-16
independent check (`docs/drafts/fable-verdicts-2026-12-16.md`) are now inside decisions 4, 6, 10, 17 and 19 and in §8
(A6, decision 14).

## 11. Round 3 (Fable verdict, `docs/agents/purchase-scope/verdict-fable.md`)

Read 2026-12-17. Code re-read on BE `origin/develop` `ef98c813` (2026-12-17) and App `origin/develop` `e729997f9`
with `git show` / `git diff` only: every `accounts-c.md` line +68 (an amendment was inserted at line 13), checked line
by line (C-2 `:328` to C-29 `:361`, the "Not in C" quote `:302-303`); `accounts-b.md:498` (C-48); `accounts-a4.md:173`
(C-18); `standard-roles.md:40`, `:75` (Owner); `accounts-e.md:265`, `:267-268`; ADR-037 `:369-403`, `:377`, `:378`,
`:384`, `:387`, `:389`, `:419`; workspace `backlog.md:252`, `:287`. The other cited files did not change between
`086a16b79` and `ef98c813` (`git diff --stat`; `accounts-approval-limits.md` changed only after line 777).

| # | Verdict change (§6) | What changed | Where |
|---|---|---|---|
| 1 | Sources (principle 12); s.73 fix; tell the Accounts lead about C-29 | "GK" removed from the body; every law and tax cell cites §12 or moved to §8; s.73 is per supplier per tax period, Rs 50,000 aggregate, 180-day bank rule is law; C-29 amendment listed for the lead | Header "Sources", §2 Why cells, §3, §5.1, §5.2, §7.1, §8, §12, lead list below |
| 2 | Pakistan sales-tax withholding; ATL warning | Buyer withholding under STA s.3(7) and the Eleventh Schedule beside ITO s.153; MN7 moved to built now as the expected net payable with an ATL warning | §2.8 MN7, §3 "PO1-PO3, MN7 / PK" row, §6.2 PUR-3 |
| 3 | Norway dates | Issue 2027-01-01, buyer's organisation number 2028-01-01, receive 2030-01-01; EHF and Peppol BIS Billing 3.0; inbound reason corrected | §3 MT8 NO, PO6 |
| 4 | Connector table; drop the access-point pointer; FBR in `BusinessRegisterLookup` | New connector map with ports, direct-route adapters and ADR-037 lines; "access point (roadmap:128-129)" removed; FBR STRN and ATL listed as an ADR-037 amendment for the lead | §2.15, §2.14, IX1, IX8, decision 14, lead list below |
| 5 | Release words (D-114) | "v1" → "built now", "Later" → "later feature (backlog)" in the body (quotes from ADR-018 and INV left as written); the same fix in `docs/agents/design-brief-common.md` "Words for releases" | Header "Scope words", §2, §9.1, `design-brief-common.md:16-17`, `:44-52` |
| 6 | Refresh code pins to `ef98c813` | 25 moved, 2 gone, 2 mis-pointed fixed (list above); docout C-12 and C-21 still name a vendor adapter, flagged | Header short names, every C: cite, MN4, §5.1, §4 Rights, §5.2, IX7, §2.15 |
| 7 | Align with INV-0 N3 | Landed-cost share of returned units to the charge type's expense account, `INVENTORY_ADJUSTMENT` only as fallback | S16, §5.1 roles, return row and worked numbers |
| 8 | One place per rule | Touchless cap in approval limits; re-approval and carry-over in the shared approval model; duty pairs system-wide in `standard-roles.md`; one rule for hiding cost (Purchase's price code on Purchase documents, Inventory's value code on the Receipt); blind receiving with Inventory's settings (GR13 moved) | §5.2, §2.14, §4 Rights and Separation of duties, GR13, §6.1, §6.2, decisions 4, 6, 7, 13 |
| 9 | E-invoice matching; Invoice Response | MT8 matches on BT-13, BT-132, BT-12, BT-16 and routes BT-10-only invoices; Svefaktura answered "not supported"; MT15 Invoice Response with document output, in scope for a Danish go-live | MT8, MT15, §3 MT8 rows, §2.14 |
| 10 | Order content; buyer reference | Our legal name and tax ids and "quote our order number and line" on every order; PO26 buyer reference | PO6, PO26, §6.2 PUR-3 |
| 11 | Decision 17 with MN11; decision 4 identity checks | Decision 17 asks shipments and customs payments together; decision 4 adds the network-id and bank-account checks | §7.3 decisions 4 and 17, MN11, PO25, PUR-13 |
| 12 | Decision list split | Jabran's: 2, 3, 4, 5, 6, 10, 17, 19 (plain questions, options, recommendation first), J1 and J3 by reference; lead settles 1, 7, 8, 9, 11-16, 18 with recommendation and reason | §7.2, §7.3 |
| — | Gaps of verdict §5 not in the numbered list | Multi-currency as a go-live gate; attachments dependency; retention table per country; PK provincial sales tax on services (row reserved, law in §8) | PO12, §6.1, IX11, §5.2, §3 PO17 PK |
| — | Sections asked for | "Sources" (§12), "Not verified" with the verdict's unverifiable list and the sources not opened directly (§8), "Product fit" (§13) | §8, §12, §13 |

Catalogue recounted by script: 141 rows (85 built now, 29 later features, 24 with another module, 3 not planned).

**For the lead (code-repo and other-owner changes this draft does not make):**
1. **ADR-037 amendment** (BE `docs/adr/ADR-037-integration-ports-and-connectors.md:387`): add FBR STRN and ATL status
   lookups as a `BusinessRegisterLookup` adapter (direct route, FBR's own service), so IX8 and MN7 can check live.
2. **C-29 amendment** (BE `docs/api/accounts-c.md:361`): s.73 sums non-bank payments per supplier per tax period
   against Rs 50,000 (utility bills excluded); the 180-day bank rule is law (STA s.73(1), (2)); drop "verify".
3. **Document output** (BE `docs/api/accounts-docout.md:203` C-12, `:212` C-21): vendor adapter wording (D-123, D-124)
   superseded by ADR-037 D8; and one snapshot rule "our legal name and tax ids on every outgoing document", for sales
   and purchase documents.
4. **AL amendments** (BE `docs/api/accounts-approval-limits.md` §3): touchless cap as a policy of the bill kind;
   re-approval on change and carry-over as general rules.
5. **Packs**: one retention table per country; SE import VAT at 12 % and 6 % (boxes 61, 62; `accounts-e.md:267-268`).
6. **`standard-roles.md`**: one system-wide list of conflicting duty pairs.

## 12. Sources (PRINCIPLES 12)

Read on 2026-12-17 by the independent verdict (Fable), from the official page or the authority's own PDF; Pakistani
quotes are from text extracted from FBR's PDFs, Nordic quotes as returned from the official page. Guidance pages and
standards are paraphrased with the section to open. Quotes are under 15 words. Rates and dates are re-read at
plan/Define.

**Pakistan.** ITO = Income Tax Ordinance 2001, amended to 30.06.2026,
`https://download1.fbr.gov.pk/Docs/2026724177725705IncomeTaxOrdinanace2001.pdf`. STA = Sales Tax Act 1990, updated to
30.06.2026, `https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf`. Card = FBR
withholding rate card as per Finance Act 2026,
`https://download1.fbr.gov.pk/Docs/202681113864992WithholdingTaxRatesCard2027.pdf`.

| Id | What it supports | Source and quote |
|---|---|---|
| PK1 | Income-tax withholding at payment, advances included (MN1, MN7) | ITO s.153(1): "at the time of making the payment, deduct tax from the gross amount payable"; also "including a payment by way of advance" |
| PK2 | Base gross including sales tax (C-13) | ITO Division III: "gross amount payable (including sales tax, if any)" |
| PK3 | Yearly floors and rates | ITO s.153(1)(a): "except where payment is less than seventy-five thousand Rupees in aggregate"; services thirty thousand. Card: goods 5 % ATL / 10 % non-ATL for a company supplier. Rates belong in the pack |
| PK4 | s.73 cash test and the 180-day rule | STA s.73(1): "exceeding value of fifty thousand rupees in aggregate to a single supplier" (words added by Finance Act 2024; utility bills excluded); s.73(2): "transferred within one hundred and eighty days of issuance of the tax invoice" |
| PK5 | Our name and STRN on the supplier's invoice (PO6, PO11) | STA s.7(2)(i): "holds a tax invoice in his name and bearing his registration number" |
| PK6 | Input tax depends on the supplier's return | STA s.8(1)(l): "have not been declared by the supplier in his return" (from a date the Board notifies); s.8(1)(ca), (caa) |
| PK7 | Import sales tax is input tax (MN11) | STA s.7(2)(ii): "holds bill of entry or goods declaration in his name" |
| PK8 | Income tax at import as minimum tax for commercial importers | ITO s.148(7): "shall be minimum tax on the income of the importer arising from the imports"; not for an industrial undertaking importing for its own use. Card: commercial importers 3.5 % / 6 % ATL |
| PK9 | FBR digital invoicing is the seller's duty | STA s.23(3): required "to issue electronic invoices" as the Board notifies |
| PK11 | Printed retail price on Third Schedule goods | STA s.2(27): retail price "means the price fixed by the manufacturer" (or importer) |
| PK15 | Retention 6 years | STA s.24: "retain the record and documents for a period of Six years"; ITO s.174(3): "shall be maintained for six years after the end of the tax year" |
| PK16 | Buyer's sales-tax withholding (MN7) | STA s.3(7) and the Eleventh Schedule: a company buying from an active taxpayer withholds "1/5th of Sales Tax as shown on invoice" (1/10th from a wholesaler, dealer or distributor); from a non-active supplier "5% of gross value of supplies" |
| PK note | Cargo Tracking System document (GR5 field only) | STA s.2(9B) defines a "digital transport document"; the rule is in §8 |

**Norway.**

| Id | What it supports | Source |
|---|---|---|
| NO1 | Import VAT self-assessed in the VAT return (PO25) | Skatteetaten, "Calculating and reporting VAT on goods imports", `https://www.skatteetaten.no/en/business-and-organisation/vat-and-duties/vat/foreign/import/calculating-and-reporting-vat-on-goods-imports/` (paraphrase: VAT-registered businesses calculate import VAT themselves and enter it in the VAT return) |
| NO2 | E-invoice dates and formats (MT8, PO6) | Skatteetaten, regulations fixed 2026-09-29, page dated 2026-09-30, `https://www.skatteetaten.no/en/rettskilder/type/uttalelser/uttalelser/forskrifter-til-lovendringer-om-digital-bokforing-og-e-fakturering/` (paraphrase: issue e-invoices from 2027-01-01; buyer's organisation number on the sales document from 2028-01-01; duty to receive and electronic bookkeeping from 2030-01-01; EHF Billing and Peppol BIS Billing 3.0 or later, plus self-billing variants) |
| NO3 | EHF is Peppol BIS with Norwegian rules | DFØ, EHF Billing 3.0 v3.0.3, updated 2026-12-02, `https://anskaffelser.dev/postaward/g3/spec/current/billing-3.0/norway/` (paraphrase; national rule: "Foretaksregisteret" for limited companies) |
| NO4 | Invoice content; the buyer's voucher is the seller's sales document | Bokføringsforskriften § 5-1-1 and § 5-5-1, `https://lovdata.no/dokument/SF/forskrift/2004-12-01-1558`: "ytelsens art og omfang" among the required content |
| NO5 | Retention (IX11) | Bokføringsloven § 13, `https://lovdata.no/dokument/NL/lov/2004-11-19-73`: vouchers "skal oppbevares i Norge i fem år etter regnskapsårets slutt"; agreements and correspondence "tre år og seks måneder etter regnskapsårets slutt". Changes 2027-01-01 (lov 19 juni 2026 nr. 39) |

**Sweden.**

| Id | What it supports | Source |
|---|---|---|
| SE1 | Import VAT to Skatteverket, fields 50, 60-62, 48 (PO25) | Skatteverket, "Köpa varor från länder utanför EU", `https://www.skatteverket.se/foretag/moms/kopavarorochtjanster/inkopfranlanderutanforeu/kopavarorfranlanderutanforeuimport.4.361dc8c15312eff6fd37208.html` (paraphrase) |
| SE2 | Construction reverse charge (IX12) | Skatteverket, "Omvänd betalningsskyldighet inom byggsektorn", `https://www.skatteverket.se/foretag/moms/sarskildamomsregler/byggverksamhet/omvandbetalningsskyldighetinombyggsektorn.4.47eb30f51122b1aaad28000258292.html` (paraphrase) |
| SE3 | Retention 7 years | Bokföringslagen 7 kap. 2 §, `https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/bokforingslag-19991078_sfs-1999-1078/`: "fram till och med det sjunde året efter utgången av det kalenderår" |
| SE4 | Svefaktura withdrawn (MT8) | SFTI, "Avförda meddelanden", `https://sfti.se/sfti/standarder/avfordameddelandenochhandledningar/avfordameddelanden.52834.html` (paraphrase: withdrawn 2021-04-01, replaced by Peppol BIS Billing 3) |

**Denmark.**

| Id | What it supports | Source |
|---|---|---|
| DK1 | Import VAT on the VAT return (PO25) | Skattestyrelsen, "VAT and non-EU purchases", `https://skat.dk/en-us/businesses/vat/vat-on-international-trade/vat-on-sales-to-businesses/trading-with-non-eu-countries/buying-goods-and-services-in-countries-outside-the-eu` (paraphrase) |
| DK2 | Retention 5 years | Bogføringsloven § 12 (LOV nr 700/2022), `https://www.retsinformation.dk/eli/lta/2022/700/pdf`: "i 5 år fra udgangen af det regnskabsår, materialet vedrører" (from the search result, §8); Erhvervsstyrelsen guide updated 2026-03-05, `https://erhvervsstyrelsen.dk/vejledning-bogfoeringsloven` |
| DK3 | NemHandel and OIOUBL 2.1 (MT8) | Nemhandel document strategy note of 2026-03-05, `https://nemhandel.dk/sites/default/files/2026-03/Dokumentstrategi_h%C3%B8ringsnotat_ERST_040326_alirodocs-a_WA.pdf` (paraphrase; consultation note) |
| DK4 | A registered system must receive and answer e-invoices (MT15) | Erhvervsstyrelsen, guide for providers v3, updated 2026-11-26, `https://erhvervsstyrelsen.dk/vejledning-vejledning-til-udbydere-af-digitale-standard-bogfoeringssystemer` ch. 6.1 (paraphrase) |

**Formats and standards.**

| Id | What it supports | Source |
|---|---|---|
| F1 | BT-10 or BT-13; BT-132, BT-12, BT-16, BT-15 (MT8, PO26) | Peppol BIS Billing 3.0 (v3.0.22), `https://docs.peppol.eu/poacc/billing/3.0/syntax/ubl-invoice/tree/` and `https://docs.peppol.eu/poacc/billing/3.0/bis/` §11.3 (paraphrase) |
| F2 | Peppol BIS Order, Order Response, Despatch Advice, Catalogue, Punch Out (IX1-IX3, RQ8) | OpenPeppol, "Peppol BIS version 3", `https://docs.peppol.eu/poacc/upgrade-3/` (2026-Q2 development release; pin production at Define) |
| F3 | Invoice Response (MT15, decision 3) | `https://docs.peppol.eu/poacc/upgrade-3/profiles/63-invoiceresponse/` (profile 63 v3.2; status codes AB, IP, UQ, CA, RE, AP, PD) |
| A1 | IAS 2 summary: all costs of purchase (S1, S18) | `https://www.ifrs.org/issued-standards/list-of-standards/ias-2-inventories/` (summary only; detail in §8) |

**Decisions and records cited.** D-114 one product, no versions (`.review-channel/lead-decisions.md:1066`); L-442 no
vendors, official routes (`docs/inbox/leads.md:5220`); ADR-037 accepted 2026-12-16 (L-451, L-453, L-455); L-500
PRINCIPLES 12 widened (`docs/inbox/leads.md:5892`); INV decisions by number (`docs/drafts/items-inventory-scope.md`
§10); INV-0 J1, J3, J4 and review N3 (`docs/agents/inventory/inv-0-plan.md`).

## 13. Product fit (PRINCIPLES 12)

Checked in round 3 against our own product. No conflict is left open; the one found (S16 against INV-0 N3) is fixed.

| Checked against | Result |
|---|---|
| `docs/domain/RULES.md` §3 entitlement chain (`:56`) | Purchase features follow the chain: agreement ceiling, company default, branch override (`GOODS_RECEIPT` is branch-scoped); new rows off by default; J1's go-live gate applies |
| RULES §7 books belong to companies (`:121-127`) | One order per company (S6); group agreements cross only through their own ADR-036 section (decision 10); inter-company is a marker (decision 18) |
| RULES §8 franchise (`:154`) | `GROUP_PURCHASE_AGREEMENTS` reaches a franchise only by opt-in (decision 10) |
| PRINCIPLES 9 (connectors) | §2.15: every outside service on an ADR-037 port, direct route first; FBR lookup as an ADR-037 amendment |
| PRINCIPLES 10 (one job, one place) | Touchless cap in AL; re-approval and carry-over in the shared approval model; duty pairs system-wide; one cost-hiding rule per document; blind receiving with Inventory; one import and PDF path; landed cost, GRNI, approvals engine and the receipt check each in one place |
| PRINCIPLES 11 (decide at the source) | Release words fixed in `design-brief-common.md`; retention as one pack table; "our tax ids on every document" as a document-output rule (lead list, §11) |
| PRINCIPLES 12 (sources) | §12 sources, §8 not verified, code pins at `ef98c813`, decisions by number |
| Product promise, Mastery and precision (D-120, `docs/product/mastery-and-precision.md`) | Exact numbers: PPV nets to zero, GRNI only against a posted receipt, invariants in §6.2; never lose work: a bill awaiting receipt stays a draft (S13); what you see is what you sign: order versions (decision 7), our tax ids on the order (PO6); minimum effort: price from agreement (decision 15), carry-over of approvals (decision 6) |
| Design system (`NeoERP-App/docs/design/`) | No screen is designed in this scope; every Purchase screen goes through the DS and page-anatomy rules at its slice's design step. Copy and import reuse the shared import flow (IX9) |
| Approved Inventory scope and INV-0 plan | §9; the Receipt is Inventory's (decision 1); landed-cost role J3 including N3; blind receiving and cost hiding with Inventory (J4, INV decision 18) |
| Accounts (C, D, E, document output) | §5.2 lists every change; C-28 unchanged for Purchasing-created bills (S22); C-29, docout and pack items on the lead list (§11) |
| Approval limits and the shared approval model | Kinds `PURCHASE_REQUISITION`, `PURCHASE_ORDER` with the 4.11 Owner flag (S8, S9); AL amendments for the cap, re-approval and carry-over (§5.2) |
