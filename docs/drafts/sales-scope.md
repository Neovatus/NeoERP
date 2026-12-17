# Sales scope (draft for Jabran)

Status: **draft, not decided.** Written by the old-Mac lead's drafter. The **final verdict is the new-Mac lead's**
(cross-lead rule, L-507/L-508, `docs/inbox/leads.md:5956-5971`); nothing goes to Jabran before that READY.

Progress notes:
- 2026-12-17 (1): sources read: PRINCIPLES (all), RULES, the approved Inventory scope and the INV-0 plan (J1-J5
  decided), the decided Purchase scope and its Fable verdict, the Accounts roadmap, ADR-018, ADR-021, ADR-022,
  ADR-037, ADR-010, Accounts B (receivables), document output, approval limits, the backlog, PROJECT-STATE rows
  INV-SCOPE and ROADMAP-P, `design-brief-common.md`. Code facts read on BE `origin/develop` `6eb2610c` and App
  `origin/develop` `e729997f9` with `git show` / `git grep` only, after a fetch.
- 2026-12-17 (2): official sources read for 33 law, tax and format claims (§12; 18 confirmed as drafted, 14 corrected
  before they entered the body, PK-9 found but not needed). Purchase's own §12 sources, read the same day, are reused
  by id. Catalogue, country table, connectors, slices, decisions, Not verified and Product fit written. Catalogue
  counted by script (§2.17): 189 features, 113 built now.
- Next: the new-Mac lead's cross-lead verdict (Fable if Jabran asks, else a fresh Opus), one fix round, then §7.3 to
  Jabran one question at a time.

Model: the decided Purchase scope `docs/drafts/purchase-scope.md` (structure and rules) and the approved Inventory
scope `docs/drafts/items-inventory-scope.md` (decided 2026-11-21). Neither is reopened here. In particular: **Inventory
owns the item master and the Delivery document; Sales' delivery builds on it, and the invoice line points to the
Delivery line** (INV decision 8, INV:470, INV:635); **pricing is Sales'**, supplier prices are Purchase's, the item
keeps only a base sales price and costs (INV §2.7-§2.8, INV:167-192); the Sales rows of INV §5 (INV:631-650) and
`design-brief-common.md:55`, `:58` are Sales' to place (this draft does, §9).

Short names: **BE** = `NeoERP-BackEnd` on `origin/develop` `6eb2610c` (2026-12-17); **App** = `NeoERP-App` on
`origin/develop` `e729997f9`; **WS** = this workspace. **INV** = `WS/docs/drafts/items-inventory-scope.md`. **PUR** =
`WS/docs/drafts/purchase-scope.md`. **B** = `BE/docs/api/accounts-b.md` (receivables). **DO** =
`BE/docs/api/accounts-docout.md` (document output and e-invoicing). **AL** = `BE/docs/api/accounts-approval-limits.md`.
**roadmap:N** = `WS/docs/drafts/accounts-roadmap.md` line N. **Catalogue** =
`BE/shared/entitlement-catalog/src/main/kotlin/com/neovatus/entitlement/catalog/EntitlementCatalog.kt`. **V41** =
`BE/services/org-service/src/main/resources/db/migration/V41__fe_upgrade_entitlement_rows.sql`. **V26** =
`BE/services/accounts-service/src/main/resources/db/migration/V26__b_receivables.sql`.

**Sources (PRINCIPLES 12).** Every law, tax and format statement cites an official source by its id in §12, with
URL, a short quote (or "paraphrase" for guidance pages) and the date read. Ids starting `P:` are Purchase's §12
sources (read 2026-12-17 by the Fable verdict), reused here unchanged. A statement no official source confirmed is
in §8 "Not verified", never in the body as if true. Reference systems (SAP, Dynamics 365 / Business Central,
NetSuite, Visma, Tripletex, Fortnox) give structure ideas only, never a rule (§8). Rates and dates are re-read at
plan/Define, and the country accountant gate (ERP-Q1, roadmap:228) checks statutory rows before they drive a build.

**Scope words** (one product, no versions, D-114, `.review-channel/lead-decisions.md:1066`;
`design-brief-common.md:44-51`): **Built now** = in this module's proposed slices SAL-0 to SAL-12 (§6). It is a
proposal until Jabran decides; what a customer release contains is decided in ROADMAP-P. **Later feature
(backlog)** = a named later Sales feature; it gets a backlog row with its trigger when this scope is decided. **With
X** = arrives with module X, which owns it. **Not planned** = on no roadmap; the reason says when to revisit.

## 1. What this module is and where it stands

- **Sales is its own commercial module** in the catalogue: `SALES`, "Quotes, orders, invoicing, point of sale, and
  customer records", `implemented = false`, off by default (Catalogue:32). No agreement may include it yet. INV-0 J1
  (decided 2026-12-17, `docs/agents/inventory/inv-0-plan.md:468`) sets the rule Sales follows: the module is sellable
  from its first functional slice, unbuilt features show "Coming later".
- **Six features are catalogued** (Catalogue:190-197; V41:121-126):

  | Code | Name | Default | Kind | Scope |
  |---|---|---|---|---|
  | `QUOTES_ORDERS` | Quotes & orders | on | included | company |
  | `INVOICING` | Invoicing | on | included | company |
  | `POINT_OF_SALE` | Point of sale | on | included | branch |
  | `CUSTOMER_RECORDS` | Customer records | on | included | company |
  | `PRICE_LISTS_DISCOUNTS` | Price lists and discounts | off | add-on | company |
  | `SALES_BUDGET_CONTROL` | Credit and budget checks | off | add-on | company |

  Two are misleading today: `POINT_OF_SALE` is on by default but no till exists, and `CUSTOMER_RECORDS` claims
  Accounts' data (customers are Accounts', below). §7.2 L3 fixes both.
- **Ownership is fixed by ADR-018** (accepted). Accounts B owns the customer, the sales invoice and the credit note
  (`BE/docs/adr/ADR-018-parties-and-ledger-documents.md:23`, `:25`). Sales owns the quotation, sales order, delivery
  and sales return (`ADR-018:29`). "Sales and Purchasing decide when to invoice or bill; Accounts decides whether the
  document is valid and posts it" (`ADR-018:39`). B posts revenue and tax only; Inventory posts stock value and COGS
  from its own delivery and return events (`ADR-018:40`). Sales keeps "price lists, sales rep, delivery addresses, its
  own credit policy and similar fields" in its own tables, one row per `(company_id, customer_id)` (`ADR-018:53`), and
  never copies names, tax ids or bank details (`ADR-018:55`). Price lists, discounts, credit-blocking policy,
  quotations and orders were left to Sales (`ADR-018:98`).
- **Inventory decision 8 changes the delivery part.** The stock move of a sale is Inventory's **Delivery** document;
  "Sales' delivery and POS build on it; the invoice line points to it" (INV:470); COGS at FIFO or average cost on the
  delivery date. ADR-018:29 still names the delivery as Sales'. §7.2 L1 aligns the wording, in the same single
  ADR-018 amendment as Purchase's receipt (PUR §7.2 decision 1, INV-0e).
- **What Accounts receivables (B) already does, and Sales must never duplicate** (B §1, B:366-419): the one customer
  record per company with tax identities, payment terms and an optional credit limit (C-2, B:445; column
  `credit_limit`, V26:71); sales invoices with gapless numbers, approval that posts, per-line tax codes, legal content
  frozen at approval per country (C-6, C-32, §6.4, B:1128-1163); credit notes against one posted invoice (C-16,
  B:460; PK conditions C-45, B:495); receipts with customer withholding (PK income tax and sales tax, C-21, C-46,
  B:465, B:496); settlement discounts at receipt (C-41, B:491); advance receipts with VAT (C-42, B:492); refunds by a
  second person (C-39; approval kind `CUSTOMER_REFUND`, AL:23); bad-debt write-off (C-43, B:493); allocation, ageing
  and customer statement (B §9, §11); line discounts posted net (C-11, B:455); payment references KID/OCR/FIK (C-35,
  B:485); tax-point date (C-36, B:486); the FBR fiscal hook (§6.5, B-FBR amendment B:277). **Credit limit is a
  warning in B, never a refusal; "Blocking sales is a Sales-module decision"** (C-24, B:468).
- **What B leaves out**: "invoice PDF and sending invoices or e-invoices" (document output), "recurring invoices",
  multi-currency behaviour, "interest and reminders", customer portal (B:420-426).
- **The Sales door into B is designed, not built.** B §7.19 (B:2386-2434) defines `POST
  /api/internal/accounts/receivables/sales-invoices`, `…/credit-notes`, customer reads and quick add, and
  `…/customers/{id}/open-items` "for credit check and order screens", with `sourceApproval` (C-47, C-48, B:497-498;
  §5.5, B:1043-1058). On BE `6eb2610c` the only internal controllers in accounts-service are books state, cost
  centres, events and postings (`BooksStateController.kt:24`, `CostCentresInternalController.kt:34`,
  `AccountsEventsController.kt:23`, `MachinePostingController.kt:30`, all under
  `services/accounts-service/src/main/kotlin/com/neovatus/accounts/delivery/http/internal/`). The approval origin
  `SOURCE_DOCUMENT` exists in the posting domain (`domain/journal/Posting.kt:346`). The events Sales needs exist:
  `accounts.sales_invoice.posted`, `.fiscal_changed`, `accounts.credit_note.posted`
  (`application/service/audit/AccountsDomainEventWriter.kt:30`, `:32`, `:33`). So B §7.19 is a prerequisite (§6.1).
- **The fiscal port exists with no real adapter.** `FiscalProvider` (`application/port/outbound/fiscal/FiscalProvider.kt:14`)
  has only the Noop adapter: "Always false in M5: only `NoopFiscalProvider` exists, nothing reaches FBR"
  (`FiscalRegistrationService.kt:49`). ADR-037 renames it `FiscalDocumentReporter` (ADR-037:379).
- **Roles are reserved**: Sales Manager, Salesperson; POS: Store Manager, Cashier (`BE/docs/security/standard-roles.md:297-298`),
  seeded with the module's first slice (`standard-roles.md:46-48`).
- **The old App roadmap's Sales phase** (heading "Sales v1") lists commercial customer fields, quotations, sales
  orders, invoicing through B, returns through B credit notes, operational summaries (`App/docs/master-roadmap.md:151-163`).
- **Point of sale is planned inside this scope** as a sales channel, with till slices after the core Sales slices;
  sector order decided by Jabran 2026-11-21: "2 Subscription billing" is a sector of its own after the core modules
  (`WS/PROJECT-STATE.md:65`, ROADMAP-P row).
- **Product direction:** large multi-company customers from day one, sold by module; every large-customer feature
  optional per company and off by default (`WS/docs/large-customer-roadmap.md:7`, `:11`). Sales order and delivery
  lines carry the shared dimensions "from the start" (`BE/docs/adr/ADR-021-shared-dimensions.md:78`). Budgets: Sales
  gives revenue targets and forecasts, "Revenue is reported, not blocked" (`BE/docs/adr/ADR-022-budget-control.md:260`).
- **No sales service exists.** Nothing in BE or App builds quotes, orders or prices today.

## 2. Full feature catalogue

Jabran asked for every feature a broad ERP offers in this area, each placed, nothing silently left out
(`design-brief-common.md:14-20`).

**Comparison used (structure only; no vendor document was read, so every such claim is in §8; it illustrates
completeness and never justifies a rule; our design system and UX §21-22 decide the look):** SAP S/4HANA SD
(inquiry, quotation, sales order, outline agreements, pricing condition technique with access sequences, credit
management with credit exposure and blocks, delivery with picking and goods issue, billing due list and collective
billing, returns with RMA, rebate agreements, commissions via settlement management); Dynamics 365 Supply Chain and
Business Central (sales quotes, blanket orders, sales prices and line discounts per customer / price group, trade
agreements, credit limit checks with hold, warehouse shipments, combined shipments invoicing, return orders, sales
commissions, inter-company chains); NetSuite (price levels, quantity pricing, billing schedules, subscription
billing, commissions); Nordic systems for the small end: Visma Business NXT, Tripletex, Fortnox (offers, orders,
order-to-invoice in one step, price lists, recurring invoicing, EHF sending, kassasystem links). Pakistani practice:
distributor price levels, trade schemes (free goods), sales tax invoices with FBR numbers, withholding by corporate
buyers.

Each table has a "Why" column. Where a row is placed in another module, that module owns it (§2.16 lists them).

### 2.1 Customer sales data (Sales' extension of the Accounts customer)

| # | Feature | Phase | Why |
|---|---|---|---|
| CU1 | Sales data per customer in Sales' extension table: salesperson, price list and price level, customer group, delivery terms and Incoterms, shipping method, order block, minimum order value, order channel (e-mail, Peppol) | Built now | `ADR-018:53`; the customer record itself stays in Accounts |
| CU2 | Several delivery addresses (ship-to) per customer, one default; per address a branch or store and delivery instructions | Built now | `ADR-018:53` names delivery addresses as Sales' |
| CU3 | Customer item numbers and descriptions | Built now | INV I23 (INV:243); orders and invoices quote the customer's number |
| CU4 | Customer groups (retail, wholesale, distributor, export, inter-company) used by pricing, reports and tax profile defaults | Built now | Every pricing and report row below keys on it |
| CU5 | New customer by quick add from a Sales screen, created in Accounts, no bank details | Built now (needs B §7.19) | `ADR-018:23`; B §7.19 `POST /customers` refuses `bankDetails` (B:2386-2434) |
| CU6 | Customer tax ids, payment terms, credit limit field, language, bank details | With Accounts (built) | B C-2 (B:445); V26:71 |
| CU7 | Contact persons per customer for orders, deliveries and invoices (name, role, e-mail, phone), shown on documents | Built now | Orders need an orderer and a delivery contact; person data follows the system person standard (DS-PERSON) |
| CU8 | Leads and prospects before a customer record exists | Later feature (backlog) | CRM; a quote can name a customer created by quick add meanwhile |
| CU9 | Opportunities, pipeline stages, activities, sales calls | Later feature (backlog) | CRM; ADR-022 already reads weighted open quotes and orders for forecasts (`ADR-022:260`) |
| CU10 | Customer portal: orders, deliveries, invoices, statements online | Later feature (backlog) | B leaves the portal out too (B:425-426); needs the public API platform (`design-brief-common.md:57`) |
| CU11 | Sales territories and areas | Later feature (backlog) | Customer group and salesperson cover the first need; a territory dimension is an ADR-021 change |
| CU12 | Marketing consent and communication preferences per contact | Later feature (backlog) | Needed only with campaigns by e-mail; the privacy law was not read (§8) |
| CU13 | Starter setups per business type (retail, wholesale or distributor, services, manufacturer, restaurant): customer groups, price levels, documents on or off | Built now | `design-brief-common.md:35-42`: business type pre-fills a starter setup only, no code branches on it |

### 2.2 Pricing

Pricing is Sales' (INV §2.8, INV:177-192; `ADR-018:98`). The item keeps the base sales price per company, currency,
unit and variant (INV §2.7, INV:167-175), and the tax class and PK retail price as item facts (INV:191-192).

| # | Feature | Phase | Why |
|---|---|---|---|
| PR1 | Base sales price on the item (company, currency, unit, variant) | With Inventory (INV-1) | INV §2.7 |
| PR2 | Sales price lists: per company, currency, valid from-to, prices **including or excluding VAT** per list, per item, unit and variant; one default list per currency | Built now | INV §2.8 (INV:181); retail sells with VAT included, B2B without |
| PR3 | Price lists per branch or store | Built now | `design-brief-common.md:55` ("price lists per branch/store/customer group") |
| PR4 | Price levels (customer price groups: retail, wholesale, distributor) linked to price lists | Built now | INV §2.8; Pakistani distribution sells at levels (practice, §8) |
| PR5 | Customer-specific prices (customer × item, with validity), for contract prices | Built now | INV:181 |
| PR6 | Quantity breaks (tiered prices) | Built now | INV:181 "quantity breaks" |
| PR7 | Future price changes: a new price with a start date, prepared before it applies; mass update by % or amount with rounding | Built now | INV:181 "date-limited prices"; large lists cannot be edited row by row |
| PR8 | Price rounding rules per list (endings such as ,90; whole kroner) | Built now | Retail lists need clean prices; cash rounding is a separate POS matter (§8) |
| PR9 | Line discounts (% or amount) and discount matrices (customer discount group × item discount group) | Built now | INV:182 "line, invoice and customer discounts" |
| PR10 | Order discount (whole order %, or amount spread to lines for tax) | Built now | INV:182; B posts discounts net per line (C-11, B:455), so the order discount is spread to lines before it reaches B |
| PR11 | Customer general discount % | Built now | INV:182 |
| PR12 | Offers and campaigns: a price or % off for a date range by item, category, customer group, branch or store | Built now | INV:182; Jabran named offers (`design-brief-common.md:55`); decision J9 |
| PR13 | Free goods and bonus quantity ("buy 10, get 1 free"), with the tax rule per country before build | Built now (rule per country before SAL-7, §8) | Common trade scheme; tax on free goods not verified (§8); decision J9 |
| PR14 | Near-expiry offers: markdown by days to expiry per item, category or store, or a manual markdown with a reason; FEFO pick; shelf labels | Built now (rule and back office); the till part with POS | Jabran named it (`design-brief-common.md:55`); batch and expiry from INV-9 (INV decision 14) |
| PR15 | Mix-and-match, bundles priced as a set, coupons | Later feature (backlog), with POS | Till-led; decision J9 |
| PR16 | Kits and sales bundles priced as the kit or the sum of components; selling the kit issues the components | Built now (SAL-12) | INV I2 "With Sales" (INV:222) |
| PR17 | Deposit items (bottle deposit) added as a linked charge on a beverage line | Built now (SAL-12) | INV I5 "With Sales" (INV:225); the deposit schemes were not verified (§8) |
| PR18 | Price override rights: who may change a price or discount, a floor per role (maximum discount %, minimum price, minimum margin), and approval below the floor through the shared approval model | Built now | INV:182-183 "price override rights under the approval-limit model"; decision J2 |
| PR19 | "Why this price" on every line: which list, level, offer or customer price won, and which discount applied | Built now | Product promise "what you see is what you sign" (D-120) |
| PR20 | Below-cost and minimum-margin warning on the line, shown only to holders of Inventory's value-read code | Built now | Cost is Inventory's and hidden by its value-read code (INV decision 18, PUR S20) |
| PR21 | PK Third Schedule goods: the line carries the printed retail price; sales tax follows the retail price, not the selling price | Built now (fields from the item; tax by the Accounts tax code) | INV:183-186, INV:423; B carries `retailPrice` on the line (INV:184); STA s.2(27) (P:PK11) |
| PR22 | Price list import, export and copy | Built now | Shared import flow (PRINCIPLES 10) |
| PR23 | Price lists in foreign currency | Built now (fields); use waits for 5.9 | Multi-currency is roadmap 5.9 (roadmap:147) |
| PR24 | Freight and handling charges added by rule (below a minimum order value, per shipping method) | Built now | A charge line, not a price; uses a non-stock item |
| PR25 | Volume rebates paid after the period (rebate agreements, accrual of rebates owed) | Later feature (backlog) | Needs agreements, accruals and a credit-note run; asked by large distributors (practice, §8) |
| PR26 | Group price lists shared by the companies of a group | Later feature (backlog) | Decision J10; parties and values do not cross companies today (`ADR-018:48`) |
| PR27 | Loyalty points, cashback, gift cards and vouchers for shoppers | Later feature (backlog), with POS | Jabran named it (`design-brief-common.md:58`); liability accounting not verified (§8) |

### 2.3 Quotes

| # | Feature | Phase | Why |
|---|---|---|---|
| QT1 | Quotes with stock, non-stock, service and text lines; valid-until date; numbered versions | Built now | `ADR-018:29`; master-roadmap:159 |
| QT2 | Quote PDF and e-mail in the customer's language | Built now (needs 5.1 and the docout amendment, §5.2) | Document output pipeline (roadmap:139); `MailSender` (ADR-037:384) |
| QT3 | Quote to order, whole or chosen lines | Built now | Fewest steps (UX §14) |
| QT4 | Quote approval when a price or discount is below the floor | Built now | Decision J2 |
| QT5 | Won or lost with a reason; follow-up date and reminder to the salesperson | Built now | Win rate report (RP1) |
| QT6 | Optional and alternative lines | Later feature (backlog) | Nice to have; text lines cover the first need |
| QT7 | Online acceptance by the customer (link or e-signature) | Later feature (backlog) | Needs the portal (CU10) |
| QT8 | Product configurator (CPQ, options and rules) | With Manufacturing | Needs bills of material |
| QT9 | Pro-forma invoice from a quote or order (not a tax document) | Built now | Importers and prepaying customers ask for it; it is a Sales document, never a B invoice |

### 2.4 Sales orders

| # | Feature | Phase | Why |
|---|---|---|---|
| SO1 | Sales orders with stock, non-stock, service and text lines | Built now | `ADR-018:29` |
| SO2 | Order number series per company, optionally per branch | Built now | Same pattern as B's series (C-6, B:449) |
| SO3 | Order approval on exceptions only (price below floor, credit hold) | Built now | Decision J4 |
| SO4 | Credit check at entry and at release: exposure = open items + uninvoiced deliveries + open orders, plus overdue days; hold and release by a credit controller | Built now: warning in base; hold with `SALES_BUDGET_CONTROL` | C-24 leaves blocking to Sales (B:468); open items from B §7.19; decision J3 |
| SO5 | Stock reservation per order line and available-to-promise date | Built now | INV S6, P15 "With Sales" (INV:312) |
| SO6 | Partial deliveries, back orders and delivery schedule lines | Built now | INV P15 |
| SO7 | Requested and promised dates per line | Built now | Late-order report (RP8) needs both |
| SO8 | Change orders with numbered versions; re-approval rules from the shared approval model | Built now | As PUR decision 7; §7.2 L7 |
| SO9 | Cancel or close lines and orders with a reason; reservations released | Built now | Open orders must stay true |
| SO10 | Order confirmation PDF and e-mail | Built now (needs 5.1) | Customers and auditors need what was agreed |
| SO11 | Shared dimensions on every line, copied to the invoice | Built now | `ADR-021:78`, `:85` |
| SO12 | Tax estimate per line from the item's tax class and the customer's tax profile; Accounts decides the final tax at the invoice | Built now | One tax place (§7.2 L2); B C-12 (B:456) |
| SO13 | Orders in a foreign currency | Built now (fields); use waits for 5.9 | A **go-live gate** for exporters; rates via `ExchangeRateSource` (§2.15) |
| SO14 | Prepayment required: request an advance; Accounts records it as an advance receipt (C-42) and the final invoice deducts it | Built now | B C-42 (B:492); Sales only asks and shows status |
| SO15 | Customer's order number (BT-13) and buyer reference (BT-10) on the order, carried to the invoice | Built now (needs B-REF) | B-REF amendment (B:222-276); Peppol BIS needs BT-10 or BT-13 (P:F1); public buyers require them (§3) |
| SO16 | Copy, repeat order, order templates | Built now | Fewest steps |
| SO17 | Order import from a spreadsheet | Built now | Shared import flow |
| SO18 | Blanket orders and call-offs against a framework agreement | Later feature (backlog) | Customer-specific prices with validity (PR5) cover the price part first |
| SO19 | Drop-ship orders: the supplier delivers to our customer; linked purchase order | Built now (SAL-11, after Purchase PUR-3) | PUR PO21 and decision 16 placed it "With Sales" |
| SO20 | Special orders: buy for one sales order, through stock | Built now (SAL-11) | PUR PO23 "With Sales" |
| SO21 | Inter-company sales orders: customer is a sister company (`linkedCompanyId`, PR-9); the sister's purchase order created from it | Built now (SAL-11; needs PR-9) | PUR PO24 and decision 18 left the automatic counterpart to Sales; §7.2 L10 |
| SO22 | Incoming Peppol orders; order response | Later feature (backlog) | No ordering duty found in the sources read (§8); the port covers orders (ADR-037:377) |
| SO23 | Project-linked orders and milestone billing | Later feature (backlog), with Projects | Project is a dimension today (ADR-021) |
| SO24 | Consignment stock at the customer's site | Later feature (backlog) | Needs a customer-owned location type in Inventory |

### 2.5 Delivery and shipping (the boundary with Inventory)

Inventory owns the Delivery document and the stock move; Sales owns the commercial side (which order line, how much,
to whom, how shipped). Same shape as Purchase's receipt (PUR S23).

| # | Feature | Phase | Why |
|---|---|---|---|
| DL1 | Delivery of stock lines on Inventory's Delivery document, linked to the order line; Inventory issues stock and posts COGS | Built now | INV decision 8 (INV:470); `ADR-018:40`; §7.1 S4 |
| DL2 | Delivery confirmation of non-stock and service lines in sales-service, so a SALES-only company delivers services without INVENTORY | Built now | Same as PUR S23 for receipts; service firms sell services |
| DL3 | Pick list per order or per wave, pack, ship; FEFO and batch or serial pick from Inventory | Built now (pick list); waves later | INV P8 "With Sales" (INV:305); batches INV-9 |
| DL4 | Delivery note and packing slip PDF | Built now (needs 5.1) | Goods travel with a document |
| DL5 | Shipping method, carrier, tracking number, weight and parcels typed on the delivery | Built now (fields) | Feeds freight charges (PR24) and customer questions |
| DL6 | Carrier integration: labels, booking, tracking | Later feature (backlog) | New port when built (§2.15) |
| DL7 | Proof of delivery (signature, photo) | Later feature (backlog) | Needs mobile capture |
| DL8 | Despatch advice sent by Peppol | Later feature (backlog) | Same port as orders (ADR-037:377) |
| DL9 | Delivery reversal (wrong delivery) with a reason | Built now | Inventory reverses the move; Sales reopens the line |
| DL10 | Delivery terms and Incoterms deciding when control passes; goods in transit to the customer | Built now (field); goods in transit later | The accounting rule is not verified (§8) |
| DL11 | PK delivery linked to the transport document (e-Bilty) the invoice must reference | Built now (field); the rule before SAL-4's plan | STA s.23 links the invoice to the e-Bilty under s.40C (PK-3); the e-Bilty rule itself not read (§8) |
| DL12 | Export documents: commercial invoice, packing list, export declaration number | Built now (fields and PDF); filing With `CustomsDeclarant` (later) | Exporters in PK and the Nordics; zero rating needs export evidence (§3) |
| DL13 | Route planning and own fleet | With Fleet and delivery (sector) | ROADMAP-P sector 6 (`PROJECT-STATE.md:65`) |

### 2.6 Invoicing (the boundary with Accounts receivables)

Sales decides **when** and **what** to invoice; Accounts B makes the invoice, numbers it, checks its legal content,
posts it, reports it to FBR and document output sends it (`ADR-018:39`; B §1). Sales stores no invoice copy.

| # | Feature | Phase | Why |
|---|---|---|---|
| IN1 | Invoice from deliveries: B invoice lines point to Delivery lines (`sourceLineId`), with item, unit, quantity, price, discount, dimensions, PK line fields | Built now (needs B §7.19) | `ADR-018:25`; B C-47 (B:497); INV decision 8 |
| IN2 | Invoice from the order for services and non-stock lines, and for prepaid orders | Built now | Service firms do not deliver stock |
| IN3 | Invoice run: collective invoicing per customer and period (one invoice for many deliveries), with a proposal a person checks | Built now | Wholesalers invoice weekly or monthly |
| IN4 | "Deliver and invoice" in one screen | Built now | INV decision 8 (INV:397) |
| IN5 | Invoice approval: a Sales approver approves the invoice proposal, which Accounts takes as `sourceApproval`; otherwise an Accounts approver approves each | Built now | B C-48 (B:498, §5.5); decision J5 |
| IN6 | Advance invoices and deductions | With Accounts (built: C-42) | Sales asks (SO14) |
| IN7 | Numbering, legal content per country, tax, posting, PDF, e-invoice sending, FBR reporting | With Accounts (B built; document output 5.1-5.4) | B §1, §6.4; DO C-9, C-14, C-16 |
| IN8 | Delivered not invoiced: list, close checklist row, and the month-end accrual | Built now | Inventory posts COGS at delivery (INV:470); decision J6 |
| IN9 | Invoice plans: installments or milestones of an order | Later feature (backlog) | With Projects or on customer ask |
| IN10 | Self-billing (the customer makes our invoice) | Later feature (backlog) | Peppol BIS Self-Billing is an approved Norwegian format (P:NO2) |
| IN11 | Reminders, late-payment interest, collection | With Accounts (not on the Accounts roadmap) | B leaves "interest and reminders" out (B:425); for the lead (§11) |
| IN12 | Receipts, allocation, ageing, statement, write-off, refund | With Accounts (built) | B §7.12-§7.17, §9, §11 |
| IN13 | Recurring invoices with fixed lines on a schedule | Decision J7 (recommended With Accounts) | B leaves recurring invoices out (B:424) |
| IN14 | Subscription billing: plans, usage, proration, upgrades, revenue spread | Later feature: the Subscription billing sector | ROADMAP-P sector 2 (`PROJECT-STATE.md:65`); revenue spread uses Accounts 4.15 (roadmap:121) |

### 2.7 Returns, exchanges and credit notes

| # | Feature | Phase | Why |
|---|---|---|---|
| RT1 | Return authorisation with a reason per line, against the invoice or delivery | Built now | `ADR-018:29` (sales return is Sales'); `design-brief-common.md:55` |
| RT2 | Return receipt into a Returns location through Inventory at the original cost; inspection; restock or scrap | Built now | INV:636 (returns location first, return moves at original cost) |
| RT3 | Credit note from the return through B (`POST …/credit-notes` against a posted invoice, lines with the return line as `sourceLineId`) | Built now (needs B §7.19) | `ADR-018:25`, B C-16 (B:460), B:1832 |
| RT4 | Price-only credit (late discount, price correction) asked in Sales with a reason and approval | Built now | Same approval as overrides (J2); B owns the credit note |
| RT5 | Restocking fee on a return | Built now | `design-brief-common.md:55` |
| RT6 | Exchange in the back office: a return and a new sale in one step, only the difference paid or refunded, VAT on both lines | Built now (back office); the till part with POS | `design-brief-common.md:55` |
| RT7 | Refund to bank or cash (B refund, second person), or credit kept on account | With Accounts (built: C-39) | B:489 |
| RT8 | Refund to card or wallet, store credit as a voucher | Later feature (backlog), with POS | Needs payment terminals and voucher liability (PR27) |
| RT9 | PK credit note inside the tax window, reported to FBR electronically | With Accounts (C-45 built in design; FBR in 5.4) | STR 22(4) 180 days, 150S(2) electronic notes (PK-8); Sales warns before the window closes |
| RT10 | Warranty, repairs, service orders | Later feature (backlog) | A service-management area of its own |

### 2.8 Credit control

| # | Feature | Phase | Why |
|---|---|---|---|
| CR1 | Credit limit on the Accounts customer, read by Sales | With Accounts (built) | V26:71; C-24 |
| CR2 | Exposure check on order entry and release (SO4) with hold and release rights | Built now | Decision J3 |
| CR3 | Overdue block: hold new orders when invoices are overdue by more than a set number of days | Built now (add-on) | Same release flow |
| CR4 | Prepayment-only customers (cash before delivery) | Built now | SO14; a customer flag in Sales' table |
| CR5 | Group exposure: one counterparty across the companies of a group | Later feature (backlog) | Customers are per company (`ADR-018:48`); needs a cross-company view with its own audit (`ADR-018:96`) |
| CR6 | Credit information from a credit agency; credit insurance | Later feature (backlog) | New port when built (§2.15) |

### 2.9 Multi-currency, inter-company, recurring billing, commissions

| # | Feature | Phase | Why |
|---|---|---|---|
| MC1 | Quotes, orders and price lists in foreign currency; the invoice in the order's currency | Built now (fields); use waits for 5.9 | roadmap:147; B has currency columns, single-currency checks until 5.9 (V26:11-13, V26:382) |
| MC2 | Exchange rates from a feed | With Accounts (`ExchangeRateSource`, proposed, ADR-037:419) | Rates entered or seeded until then |
| IC1 | Inter-company sale with the sister's purchase created from it, one link id, VAT by the company pair, same-country pairs first | Built now (SAL-11; needs PR-9) | `ADR-018:49`; INV S3c-1 (INV:486); PUR decision 18 |
| IC2 | Cross-border inter-company sales (EU reverse charge, customs) | Later feature (backlog) | INV S3c-1x |
| IC3 | Transfer-pricing documentation | Not planned | Legal analysis per group, outside the ERP; revisit on a customer ask |
| RB1 | Recurring invoices (fixed lines, frequency, next date, end date, price change by index or %) | Decision J7 | B:424 |
| RB2 | Subscriptions, usage, proration, plan changes, MRR reports | Later feature: Subscription billing sector | ROADMAP-P sector 2 |
| CM1 | Salesperson on customer, order and line (split between several) | Built now | Commission and report basis |
| CM2 | Commission plans: % of revenue or margin, per salesperson, item group or customer group; earned on invoice or on payment; reversed by credit notes | Built now (SAL-9) | Decision J8 |
| CM3 | Commission statement per salesperson per period, approved by a second person | Built now (SAL-9) | Money; two people |
| CM4 | Commission paid to employees through Payroll as a pay element | With Payroll | Payroll owns pay and its tax |
| CM5 | Commission paid to outside agents through a supplier bill | With Accounts C | C owns bills |
| CM6 | Sales targets per salesperson, team or customer group | With Accounts budgets | ADR-022 sales plans (`ADR-022:122`, `:260`) |

### 2.10 Tax on sales lines

Accounts owns tax codes, rates, legal wording and the final tax on the invoice (B §6, B:1060-1163). Sales proposes the
code from the item's tax class and the customer's tax profile and never holds a rate (§7.2 L2).

| # | Feature | Phase | Why |
|---|---|---|---|
| TX1 | Tax code proposed per line from item tax class × customer tax profile (domestic, EU business, export, exempt, PK registered / unregistered / ATL status) × country | Built now | INV decision 23 (tax class); B C-12 |
| TX2 | EU business sale of goods: buyer VAT number checked, zero rate with "Reverse charge" wording, transport evidence kept | Built now (SE, DK, FI) | EU-1, EU-2, SE-F1, DK-F1; the evidence rule is not verified (§8) |
| TX3 | Services to foreign businesses (reverse charge at the buyer) | Built now | EU-3; NO-V2 for Norway |
| TX4 | Exports outside the EU or EEA, zero-rated with export evidence | Built now | NO-V1, PK-10; EU evidence rules §8 |
| TX5 | EU sales list data per customer and period | With Accounts (`EU_SALES_LISTS`, Catalogue:96) | EU-4, SE-EU1, DK-EU1 |
| TX6 | Intrastat dispatches | With Accounts E | SE, DK, FI only (Catalogue:37-38) |
| TX7 | PK sales tax 18 %, further tax 4 % on supplies to unregistered or non-active buyers, buyer ATL status shown | Built now (proposal); rates in the pack | PK-1, PK-2; ATL check is roadmap 5.4 (roadmap:142) |
| TX8 | PK FBR line fields copied from the item: HS code, FBR unit, sale type, SRO schedule and serial, retail price | Built now | INV I17 (INV:237); B §6.4 (B:1128-1163) |
| TX9 | PK expected net receivable when the customer is a withholding agent (income tax s.153, sales tax s.3(7)); the real amounts are recorded at receipt in B | Built now (display only) | PK-6, PK-7; B C-21, C-46 |
| TX10 | Domestic reverse charge on sales (SE construction and others) | With Accounts (pack codes) | Sales only proposes the code; the rules were not read for sales (§8) |
| TX11 | PK provincial sales tax on services | With Accounts (packs) | Provincial laws not read (§8, as PUR A8) |
| TX12 | EU distance sales to consumers (OSS) | Later feature (backlog) | Outside the first market group's need; rules not read (§8) |
| TX13 | Free goods, samples and deposits: tax per country | Built now with SAL-7 / SAL-12, after the rules are read | Not verified (§8) |

### 2.11 E-invoicing and outbound documents

Document output owns PDF, e-mail and e-invoice sending for invoices and credit notes (DO, approved 2026-10-10, DO:79-84;
B:420). Sales gives it the data and adds no transport (PRINCIPLES 10).

| # | Feature | Phase | Why |
|---|---|---|---|
| EI1 | Invoice and credit note as EHF / Peppol BIS Billing 3.0, NemHandel OIOUBL 2.1 for DK where the receiver needs it | With Accounts (5.2) | DO C-9 (DO:200), country matrix (DO:352-366); P:NO2, P:NO3, P:DK3 |
| EI2 | Sales data the e-invoice needs: BT-13 order reference, BT-10 buyer reference, delivery date and address, delivery note reference, our item numbers and the customer's | Built now | DO C-14 (DO:205) takes them from B's frozen snapshot; Sales must fill them at the source (SO15, CU3) |
| EI3 | FBR Digital Invoicing in real time with the FBR number and QR on the invoice | With Accounts (5.4) | PK-3, PK-4; DO C-16 (DO:207); B-FBR (B:277) |
| EI4 | Public-sector buyers: e-invoice required (NO, SE, DK) | With Accounts (5.2); Sales captures the buyer reference | NO-B2G, SE-B2G, DK-B2G |
| EI5 | Quote, order confirmation, delivery note, pro-forma PDFs and e-mail on the same pipeline | Built now (needs a docout amendment: other document types) | One pipeline (PRINCIPLES 10); §5.2 |
| EI6 | Outgoing Peppol order responses and despatch advice | Later feature (backlog) | SO22, DL8 |
| EI7 | EU digital reporting for intra-EU business sales (ViDA) | Later feature (backlog), With Accounts | Applies from 2030-07-01 (EU-5) |
| EI8 | Norway: the buyer's organisation number on the invoice to business buyers | With Accounts (B §6.4 has "org.nr for business buyers (WARN)") | From 2028-01-01 (P:NO2); WARN must become REQUIRED by then (for the lead, §11) |

### 2.12 Point of sale (a sales channel inside this scope)

All till features are later features, built in POS slices after the core Sales slices (ROADMAP-P row,
`PROJECT-STATE.md:65`). What Sales builds now must not block them: the price engine, the tax proposal and the
Delivery link are the ones POS reuses (ADR-010 §3: offline behaviour is a declared capability, ADR-010:70-77).

| # | Feature | Phase | Why |
|---|---|---|---|
| PS1 | Till sale with receipt, cash and card, returns at the till | Later feature (backlog): POS slices | ROADMAP-P |
| PS2 | Shifts, float, cash-up, daily till close and reconciliation | Later feature (backlog): POS slices | `design-brief-common.md:55` |
| PS3 | Offline selling where the country allows it, with a local journal; PK Tier-1 never offline | Later feature (backlog): POS slices | ADR-010:70-77, :130 |
| PS4 | Norway cash-register rules: product declaration by the supplier, electronic journal in the standard format | Later feature (backlog): POS slices | NO-K1 |
| PS5 | Sweden cash-register rules: certified register, receipt offered, control unit; new technical rules from 2027-01-01 | Later feature (backlog): POS slices | SE-K1 |
| PS6 | Denmark digital sales registration for listed trades (kiosks, restaurants, cafés, bars under DKK 10 m) | Later feature (backlog): POS slices | DK-K1 |
| PS7 | Pakistan Tier-1 retail outlets integrated with FBR in real time, FBR number and QR on the receipt | Later feature (backlog): POS slices | PK-5, PK-4; ADR-037 D8a (one reporter per sale, ADR-037:431-445) |
| PS8 | Restaurant mode: tables, kitchen orders, recipes that deduct ingredients | Later feature (backlog) | ROADMAP-P |
| PS9 | Hardware: receipt printers, scanners, drawers, payment terminals | Later feature (backlog) | New ports (§2.15) |
| PS10 | Loyalty, cashback, gift cards, vouchers (PR27) | Later feature (backlog) | `design-brief-common.md:58` |
| PS11 | Daily totals from an outside till into Accounts | With Accounts (integration posting API, roadmap 5.13b) | `ADR-021:174`; roadmap:152 |

### 2.13 Reports

| # | Feature | Phase | Why |
|---|---|---|---|
| RP1 | Open quotes, win and loss with reasons | Built now | QT5 |
| RP2 | Open orders and order backlog by promised date | Built now | SO7 |
| RP3 | Delivered not invoiced, by age | Built now | IN8; close row |
| RP4 | Sales by customer, item, category, salesperson, branch and dimension (from posted invoices and credit notes) | Built now | Fact tables at line grain (ADR-023) |
| RP5 | Gross margin by item, customer and salesperson (with COGS); shown only with the value-read code | Built now | INV R8 needs Sales facts plus COGS |
| RP6 | Price and discount overrides, with who approved | Built now | J2 audit |
| RP7 | Credit holds, releases and exposure | Built now | J3 |
| RP8 | Fill rate, back orders, on-time delivery | Built now | SO6, SO7 |
| RP9 | Commission statement | Built now (SAL-9) | CM3 |
| RP10 | Price list and offer report (current and future prices) | Built now | PR7 |
| RP11 | Returns by reason, item and customer | Built now | RT1 |
| RP12 | Sales against budget and target | With Accounts budgets and reporting | `ADR-022:152`, `:260` |
| RP13 | Customer ageing and statement | With Accounts (built) | B §11 |
| RP14 | EU sales list, Intrastat, PK Annex-C | With Accounts E | TX5, TX6; Annex-C from posted invoices |
| RP15 | Separation-of-duties conflicts in Sales | Built now | LG3 |

### 2.14 Integrations and compliance

| # | Feature | Phase | Why |
|---|---|---|---|
| IX1 | Spreadsheet import of customer sales data, price lists and orders, with refusals per row | Built now | Shared import flow (PRINCIPLES 10) |
| IX2 | Webshop and marketplace orders in, stock and prices out | Later feature (backlog) | Through the public API platform (`design-brief-common.md:57`) |
| IX3 | Audit trail with before and after on every Sales document and price | Built now (every slice) | Mastery and precision; auditors |
| IX4 | Retention per country from the packs' one table | Built now (cross-cutting) | P:NO5, P:SE3, P:DK2, P:PK15; PUR IX11 |
| IX5 | Personal data of consumer customers: retention versus erasure requests | Built now (follows the system rule) | The privacy rules were not read for Sales (§8) |
| IX6 | Public API for orders and prices | Later feature (backlog) | Public API platform ADR first (`design-brief-common.md:57`) |

### 2.15 Large multi-company

| # | Feature | Phase | Why |
|---|---|---|---|
| LG1 | Rights per branch and store (`POINT_OF_SALE` is branch-scoped) | Built now | V41:123 |
| LG2 | Volumes: keyset lists, stored totals, search | Built now | ADR-024 D3 (`WS/docs/drafts/ADR-024-data-at-scale.md:60`) |
| LG3 | Separation of duties enforced in the backend: price override approver ≠ salesperson; credit releaser ≠ salesperson; invoice-proposal approver ≠ its preparer; return approver ≠ requester | Built now | `standard-roles.md:49-53` rule 7; §7.2 L8 |
| LG4 | Approval limits per branch or cost centre | Later feature (backlog) | Approval limits are per company today (AL, as PUR LG3) |
| LG5 | A central sales company selling for group companies (agent or commissionaire) | Not planned | Each company sells in its own books (`RULES.md:121-128`); revisit on a customer ask |
| LG6 | One customer shared by several companies | Not planned | `ADR-018:48` ("No sharing of parties across companies"); CR5 covers group exposure later |
| LG7 | Group price lists | Later feature (backlog) | Decision J10 |

### 2.16 Cross-module map

| Feature | Owner | Sales provides | Depends on | Phase |
|---|---|---|---|---|
| Customer record, tax ids, terms, credit limit, bank | Accounts B | Quick add (CU5); extension rows | B §7.19 built | Built (B), service API not built |
| Invoice, credit note, numbering, legal content, posting | Accounts B | Lines with source links, references, dimensions, `sourceApproval` | B §7.19, B-REF | Built now |
| Receipts, withholding, advances, refunds, write-offs, ageing | Accounts B | Advance request (SO14), expected net (TX9) | Built | Built |
| PDF, e-mail, e-invoice, FBR DI | Document output (Accounts 5.1-5.4) | Snapshot data at the source; other document types | DO; docout amendment | With Accounts |
| Reminders and late-payment interest | Accounts | — | No roadmap row (§11) | With Accounts |
| Recurring invoices | Accounts B (if J7 = A) | — | B amendment | Decision J7 |
| Item master, base price, cost, tax class, PK fields | Inventory | Reads them | INV-1 | With Inventory |
| Delivery document, reservation, stock issue, COGS, returns location | Inventory | Order line link, customer, ship-to | INV-3, INV-9 | Built now |
| Kits explode, deposit lines | Sales with Inventory | Kit line on the order | INV I2, I5 | Built now (SAL-12) |
| Drop ship, special orders, inter-company purchase side | Purchase | Linked sales order | PUR-3; PR-9 | Built now (SAL-11) |
| Budgets and sales targets | Accounts budgets (ADR-022) | Weighted open quotes and orders | ADR-022 stage 1 | With Accounts |
| Commission payment | Payroll; Accounts C for agents | Approved commission statement | Payroll pay element; C bill | With Payroll / C |
| Revenue spread for subscriptions | Accounts 4.15 | — | roadmap:121 | With the sector |
| EU sales list, Intrastat, Annex-C, VAT returns | Accounts E | Invoice data | E | With Accounts E |
| Approval model, stand-ins, owner flag | Shared approval model (AL), user-service | Kinds `SALES_PRICE_OVERRIDE`, `SALES_CREDIT_RELEASE`, `SALES_INVOICE_PROPOSAL`, `SALES_RETURN`, `SALES_COMMISSION` | AL built | Built now |
| Fact tables for reports | Reporting service (ADR-023) | Order, delivery and price facts | ADR-023 level 2 | Built now (facts) |
| Till, fiscal units, cash-register law | Sales POS slices | — | POS slices | Later |
| Public API, webshops | Platform (ROADMAP-P) | Order and price endpoints | Platform ADR | Later |

### 2.17 Count

Counted by script over the rows of §2.1 to §2.15 (one row = one feature id).

| Phase | Count |
|---|---|
| Built now (incl. "built now (fields)") | 113 |
| Later feature (backlog) | 44 |
| With another module | 27 |
| Not planned | 3 |
| Decision J7 (IN13, RB1; placed by Jabran's answer) | 2 |
| **Total** | **189** |

Built now by group: CU 7, PR 22, QT 6, SO 20, DL 9, IN 6, RT 6, CR 3, MC 1, IC 1, CM 3, TX 8, EI 2, RP 12, IX 4,
LG 3 (script, 2026-12-17). Decisions: settled 22 (§7.1), lead 14 (§7.2), Jabran 10 (§7.3).

## 3. Payments, tax, reconciliation, reports and automation per feature and country

Answers the common brief's five questions (`design-brief-common.md:22-30`). **Payments** are always made and
recorded by Accounts people in B; Sales only asks and shows status. Law and tax cells cite §12 by id; what no
official source confirmed is in §8. Rates live in the packs, never in Sales.

| # | Country | Payments | Tax / statutory | Reconciliation | Report | Automation |
|---|---|---|---|---|---|---|
| PR2-PR12 | All | None | Prices per list with or without VAT; the invoice shows net, VAT per rate and total (B §6.4) | Invoice price vs order price vs list ("why this price", PR19) | RP6, RP10 | Price picked by the fixed order of L11 |
| PR21 | PK | None | Third Schedule goods: tax on the printed retail price, not the selling price (INV:183-186; P:PK11) | Invoice tax vs retail price × quantity (INV:423) | Items without a retail price (INV R15) | Retail price copied from the item |
| SO12, TX1 | NO | None | 25 % general, 15 % food, 12 % passenger transport and others (NO-R); goods out of Norway zero-rated (NO-V1); remote services to foreign recipients zero-rated (NO-V2); no EU sales list (EEA, Catalogue:37-38) | Order tax vs invoice tax (information) | — | Code proposed from tax class and customer profile |
| SO12, TX1-TX3 | SE | None | 25 %, 12 %, 6 %; food temporarily 6 % until 2028-01-01 (SE-R); EU business goods exempt with "omvänd betalningsskyldighet" when the buyer pays (SE-F1, EU-1, EU-2); EC sales list by the 25th (SE-EU1) | EU sales on the VAT return vs EC sales list (Accounts E) | EU sales per customer | VAT number checked through `BusinessRegisterLookup` (VIES) before a zero-rated EU line |
| SO12, TX1-TX3 | DK | None | 25 % (DK-R); invoice content § 58, "omvendt betalingspligt" or "reverse charge" for EU supplies (§ 62, DK-F1); "EU-salg uden moms" monthly by the 25th (DK-EU1) | As SE | As SE | As SE |
| SO12, TX1 | FI, IS | None | Pack rows only; laws not re-read (§8) | As NO | — | As NO |
| SO12, TX7-TX8 | PK | None | 18 % (PK-1); further tax 4 % to unregistered or non-active buyers (PK-2); invoice content s.23(1) with the unique FBR invoice number, Urdu or English (PK-3); exports zero-rated (PK-10) | Annex-C lines vs posted invoices (Accounts E) | Lines missing HS, unit or SRO data | FBR line fields from the item (TX8) |
| TX9 | PK | Customer withholds at payment; Accounts records it at receipt (B C-21, C-46) | Income tax s.153 from the gross incl. sales tax (PK-7); sales tax withheld by the buyer as agent, e.g. 1/5 from an active taxpayer, and the seller files "taking due credit" of it (PK-6) | Withheld amounts vs certificates (Accounts E / H-PK) | Expected vs actual withholding per customer | Expected net receivable on the order and invoice from the customer's agent status |
| IN1-IN5 | All | Customer pays the invoice in B | Tax as B decides at approval (C-12); tax point = supply date (C-36) | Each stock invoice line points to exactly one posted Delivery line (INV:837); delivered = invoiced + delivered-not-invoiced | RP3 | Invoice run proposal; a person approves (J5) |
| IN8 | All | None | Revenue for delivered goods in the right period: rule not verified (IFRS 15, §8) | Delivered not invoiced at period end vs accrual journal | RP3 | Accrual proposal (J6) |
| EI1, EI2 | NO | None | Sellers issue e-invoices from 2027-01-01; EHF / Peppol BIS Billing and Self-Billing 3.0; buyer's org number from 2028-01-01 (P:NO2, P:NO3) | Sent vs posted invoices (DO) | Delivery status per invoice (DO) | Sent at approval by DO |
| EI1, EI4 | NO (public buyers) | None | Public buyers require e-invoices in their contracts (NO-B2G) | As NO | As NO | As NO |
| EI1, EI4 | SE | None | Public buyers: e-invoices following the European standard (SE-B2G; EU-7); Svefaktura withdrawn (P:SE4); B2B voluntary (§8) | As NO | As NO | As NO |
| EI1, EI4 | DK | None | Invoices to public authorities must be received electronically (DK-B2G); NemHandel OIOUBL 2.1 (P:DK3) | As NO | As NO | As NO |
| EI3 | PK | None | FBR invoice number from the integrated system, QR code from it (STR 150R, PK-4); real-time sharing (150S); s.23(3) electronic invoices (P:PK9) | Posted invoices vs FBR accepted (B fiscal status) | Invoices not accepted by FBR | Sent at approval by DO (backlog:286 decision) |
| EI7 | SE, DK, FI | None | ViDA digital reporting for intra-EU business supplies from 2030-07-01 (EU-5) | — | — | Later |
| RT3, RT4 | NO | Refund in B | A credit note that reverses the original sales document (NO-K2) | Credit notes vs return receipts | RP11 | Credit note drafted from the return |
| RT3, RT4 | SE, DK, FI | As NO | A document amending an invoice and referring to it is treated as an invoice (EU-6) | As NO | As NO | As NO |
| RT3, RT9 | PK | As NO | Credit or debit note within 180 days of the supply, extendable by the Commissioner; issued electronically (PK-8); B C-45 window | Credit notes vs FBR | Returns near the 180-day limit | Warn before the window closes |
| SO13, MC1 | All | Customer pays in the invoice currency | VAT also shown in local currency (B §6.4: SE "VAT also in SEK", DK "in DKK") | Realised FX at allocation (B, 5.9) | Orders by currency | Rate from `ExchangeRateSource` when built |
| IC1 | All | Settlement between the two companies (Accounts D, later netting) | VAT by the company pair as INV decision 13; cross-border later (IC2) | A's receivable for B = B's payable for A, per link id (INV:400) | Inter-company sales | Sister's purchase drafted from the sale |
| CM2-CM5 | All | Employees through Payroll; agents through a C bill | Commission is pay (Payroll's tax) or a supplier service (C's tax) | Commission statement vs payroll element or bill | RP9 | Statement computed per period; a second person approves |
| PS4-PS7 | NO, SE, DK, PK | Till payments | NO-K1, SE-K1, DK-K1, PK-5 | Till close vs bank and cash | Till reports | Later (POS slices) |
| IX4 | All | None | Retention: NO vouchers 5 years after the year end (P:NO5, changes 2027-01-01); SE 7 years (P:SE3); DK 5 years (P:DK2); PK 6 years (P:PK15) | — | — | Purge only through ADR-020 jobs |
| All others: CU1-CU13, PR1, PR13-PR20, PR22-PR27, QT1-QT9, SO1-SO11, SO14-SO24, DL1-DL13, IN6, IN7, IN9-IN14, RT1, RT2, RT5-RT8, RT10, CR1-CR6, MC2, IC2, IC3, RB1, RB2, CM1, CM6, TX4-TX6, TX10-TX13, EI5, EI6, EI8, PS1-PS3, PS8-PS11, RP1-RP15, IX1-IX3, IX5, IX6, LG1-LG7 | All | None beyond the invoice and payment in B | None beyond the rows above | Covered by the rows above where they post | Their own report rows (§2.13) | None built now beyond the rows above |

## 4. Large multi-company needs

- **One order belongs to one company.** Books belong to companies (`WS/docs/domain/RULES.md:121-128`); customers are
  per company (`ADR-018:46-48`). An order never has lines for two companies (S6).
- **Selling across the group**, three cases:
  1. **Inter-company sale** (IC1): the customer is a sister company with `linkedCompanyId` (PR-9,
     `BE/docs/api/accounts-f-design.md:47`, not built). Sales marks the order, keeps one link id, and (with Purchase)
     drafts the sister's purchase order; each company posts its own documents (`ADR-018:49`). Same-country pairs
     first; cross-border later (IC2).
  2. **Group price lists** (PR26, LG7): a parent sets prices once for its companies. Prices are values; INV-0's
     ADR-036 outline lets only item master data and categories cross (PUR §4, quoting INV-0 plan §3.6 item 2). So
     this needs its own ADR-036 section, like group purchase agreements (PUR decision 10). Decision J10; until then a
     person who is a member of both companies copies lists by import (IX1).
  3. **One customer for several companies**: not planned (LG6); group exposure is a later report (CR5).
- **Branch and store**: `POINT_OF_SALE` is branch-scoped (V41:123); price lists may be per branch or store (PR3);
  rights per branch for delivery and till slices.
- **Volumes (assumed large tenant, to confirm):** 30 companies (the ADR-023 D14 tenant, as INV §7 and PUR §4),
  100,000 customers, 2 million order lines, 2 million delivery lines and 3 million invoice lines a year, 5 million
  price rows (lists × levels × customers × units). Consequences: price lookup by index on (company, list, item, unit,
  valid-from) with a resolved-price cache per order line; keyset lists and stored totals (ADR-024); invoice runs in
  pages through B's idempotent service API (one key per invoice, `ADR-018:65`); fact tables at line grain for
  reports (ADR-023).
- **Rights.** Salespeople see prices, not costs; margin and below-cost warnings need Inventory's value-read code
  (INV decision 18; PR20). Price lists are edited by holders of a price-maintain code; a price change takes effect
  only from its start date (PR7) and is audited (IX3).
- **Separation of duties** (LG3): enforced in the backend for the pairs of §7.2 L8, warn or refuse per company,
  with the conflicts report RP15 always on.
- **Starter setups** per business type (CU13): retail (VAT-inclusive store list, POS later), wholesale or
  distributor (price levels, credit check, collective invoicing), services (no delivery, invoice from order),
  manufacturer (quotes, kits), restaurant (POS later). Nothing branches on the type.

## 5. Links to Accounts, Inventory, Purchase and budgets

### 5.1 Who posts what, and when

Sales posts **no journal** of its own (`ADR-018:39-40`). The postings that follow a sale:

| Event | Posted by | Journal |
|---|---|---|
| Delivery of stock lines (Inventory's Delivery) | Inventory | DR COGS / CR INVENTORY at FIFO or average cost, with the line's dimensions (INV:470) |
| Invoice approved | Accounts B | DR `AR_CONTROL` / CR revenue (net of line discounts, C-11) / CR output tax per code (C-13, B:457) |
| Advance receipt and deduction | Accounts B | C-42 (B:492) |
| Return receipt | Inventory | DR INVENTORY (returns location) / CR COGS at the original cost (INV:636) |
| Credit note | Accounts B | Reverse of the invoice lines it credits (C-16) |
| Delivered not invoiced at month end | Accounts (a person posts the proposal) | DR accrued receivables / CR revenue, reversing next month (if J6 = A) |
| Commission statement | Payroll (employees) or C (agents) | Payroll's own posting; C bill |

### 5.2 Changes other modules must make

| Change | Owner | Why |
|---|---|---|
| Build B §7.19 (service API for Sales: invoices, credit notes, customer reads, quick add, open items) | Accounts | Not built on `6eb2610c` (§1); every invoicing row needs it |
| Build the B-REF amendment (`buyerReference` BT-10, `orderReference` BT-13) | Accounts | B:222-276 is "design only"; SO15, EI2 |
| Invoice line → Inventory Delivery line link, INVENTORY as a source module beside SALES (ACC-STOCK-LINES) | Accounts with INV-3 | INV-0 plan P13 (`inv-0-plan.md:130`); INV:834-837 |
| ADR-018:29 wording: stock lines are delivered on Inventory's Delivery; Sales owns the order, the commercial delivery and the return | Lead (INV-0e single ADR-018 amendment) | §7.2 L1 |
| Document output generic over document type: quote, order confirmation, delivery note, pro-forma | Accounts (DO) | EI5; ADR-037 already makes `EInvoiceFormat` generic over document type (ADR-037:377) |
| Norway: business buyer's org number REQUIRED (not WARN) from 2028-01-01 in the NO content rules | Accounts packs | B §6.4 row "org.nr for business buyers (WARN)"; P:NO2 |
| Recurring invoices in B (if J7 = A) | Accounts | B:424 |
| Reminders and late-payment interest: a roadmap row | Accounts lead | B:425; not on the Accounts roadmap (§11) |
| Approval kinds `SALES_*` registered in user-service with the 4.11 owner flag | user-service | AL L-6 (AL:47); as PUR S8-S9 |
| FBR STRN and ATL status as a `BusinessRegisterLookup` adapter | ADR-037 amendment | Already asked by Purchase (PUR §2.15); Sales needs it for TX7 |

### 5.3 Dimensions (ADR-021)

Order and delivery lines carry the shared dimensions from the first slice (`ADR-021:78`); defaults from customer,
item, branch and salesperson; copied to the invoice line unchanged (`ADR-021:85`); events carry ids, never names
(`ADR-021:163`).

### 5.4 Budgets (ADR-022)

Revenue is reported, not blocked (`ADR-022:260`). Sales gives weighted open quotes and orders as forecast input
(Q7, `ADR-022:260`) and quantity × price sales plans read sales facts (`ADR-022:122`). No Sales check point.

### 5.5 Inventory

Every "With Sales" row of the Inventory scope is placed in §9.1. Reservations (SO5), ATP (SO5), pick (DL3), kits
(PR16), deposits (PR17), near-expiry offers (PR14), returns at original cost (RT2), exchange (RT6), negative-stock
rules per store (INV decision 11, used by POS later).

### 5.6 Purchase

Drop ship (SO19), special orders (SO20) and the inter-company counterpart (SO21, IC1) were placed "With Sales" by the
decided Purchase scope (PUR decisions 16, 18). Sales builds its side in SAL-11, after PUR-3.

### 5.7 Connectors (PRINCIPLES 9, ADR-037)

Every outside service Sales touches sits behind an ADR-037 port (accepted 2026-12-16; D8 ports ADR-037:369-403;
D8b inventory :405-430). Default adapter: the official direct route; no vendor assumed (L-442,
`docs/inbox/leads.md:5220`). Sales adds **no** port in its built-now slices.

| Sales feature | Port (ADR-037) | Default adapter (direct) | Note |
|---|---|---|---|
| Quote, order, delivery note e-mail (QT2, SO10, DL4) | `MailSender` (ADR-037:384) | `SMTP` | Through document output |
| E-invoice out (EI1, EI4) | `EInvoiceFormat`, `EInvoiceTransport` (ADR-037:377-378) | Own Peppol access point; NemHandel for DK | Owned by document output |
| FBR DI (EI3) | `FiscalDocumentReporter` (was `FiscalProvider`, ADR-037:379) | `FBR_DI` via PRAL | Accounts; one reporter per sale (D8a) |
| Till fiscal units (PS4-PS7) | `PosFiscalUnit` (ADR-037:388) | Per country | POS slices; D8a forbids double reporting a till sale through DI (ADR-037:431-445) |
| VAT-number and register checks (CU5, TX2) | `BusinessRegisterLookup` (ADR-037:387) | VIES, Brreg, Bolagsverket, CVR | FBR STRN/ATL missing from the port (§5.2) |
| Exchange rates (SO13, MC1) | `ExchangeRateSource` (proposed, ADR-037:419) | When a feed is chosen | Entered or seeded until then |
| EU sales list, VAT returns (TX5) | `TaxReturnFiler` (ADR-037:380) | Per authority | Accounts E |
| Intrastat dispatches (TX6) | `TradeStatisticsReporter` (ADR-037:389) | SE, DK, FI | Accounts E |
| Export declarations (DL12) | `CustomsDeclarant` (ADR-037:389) | Per customs authority | Later |
| Carriers (DL6), payment terminals (PS9), credit agencies (CR6), webshops (IX2) | New ports when built; ADR-037 amendment then | Direct route first | Later features |
| PDFs (QT2, DL4, QT9), spreadsheets (IX1) | Our library interfaces (PRINCIPLES 9 "libraries too") | Document output's PDF path; the shared import flow | One path, not a Sales copy |

## 6. Dependencies and slice order

### 6.1 Before the first Sales slice

| Needed | Source | For |
|---|---|---|
| Inventory slices INV-0 to INV-3 merged (items, stock ledger, Delivery document); INV-9 for batches | INV §9.2; INV-0 plan §4 | DL1, DL3 |
| B §7.19 built (service API for Sales) | B:2386-2434; not in code (§1) | IN1-IN5, RT3, CU5, SO4 |
| B-REF built | B:222-276 | SO15, EI2 |
| ACC-STOCK-LINES (invoice line → Delivery line) | `inv-0-plan.md:130`, :462 | IN1 |
| ADR-018 wording for the Delivery (L1) in INV-0e's single amendment | `ADR-018:29` | DL1 |
| Document output 5.1 and its amendment for Sales document types | roadmap:139; §5.2 | QT2, SO10, DL4, QT9 |
| E-invoice send 5.2 (NO first) and FBR DI 5.4 | roadmap:140, :142 | EI1, EI3 (a Norway and Pakistan go-live gate, not a build gate) |
| Multi-currency 5.9 | roadmap:147 | SO13, MC1, PR23 (go-live gate for exporters) |
| Posting core 5.13a (Inventory needs it anyway; INV-0 J2) | `inv-0-plan.md:469` | COGS from deliveries |
| ADR-019 relay consumers for `accounts.sales_invoice.posted`, `.fiscal_changed`, `accounts.credit_note.posted` | `ADR-018:76-77`; `AccountsDomainEventWriter.kt:30-33` | Invoiced status, FBR status |
| `linkedCompanyId` (PR-9) | `accounts-f-design.md:47` | IC1, SO21 only |
| Approval kinds registered with the owner flag | AL L-6 | J2-J5 |
| Catalogue changes of L3 | Catalogue:190-197 | SAL-0 |
| Org flips `SALES` to implemented at SAL-1, by INV-0 J1's rule | Catalogue:32; `inv-0-plan.md:468` | Agreements can include it |
| Purchase PUR-3 merged | PUR §6.2 | SAL-11 only |

### 6.2 Slices

| Slice | Holds | Risk |
|---|---|---|
| SAL-0 | Contract: sales-service, permission manifest and defaults, roles (Sales Manager, Salesperson), events, reporting facts, entitlement mapping, approval kinds with the owner flag, the internal order-link API for Inventory's Delivery (S14), separation-of-duties rules (LG3), the B, DO and ADR-018 changes agreed with the Accounts lead; this scope's decisions applied. From here on, in every slice's definition of done: audit trail (IX3), retention (IX4), keyset lists and stored totals (LG2) | **security** |
| SAL-1 | Customer sales data, delivery addresses, contacts, customer groups, customer item numbers, quick add, starter setups (CU1-CU5, CU7, CU13); base price list per currency with validity, VAT incl./excl., rounding, import (PR2, PR7, PR8, PR22); `SALES` flips to implemented | **security** (CU5 creates customers in Accounts) |
| SAL-2 | Quotes with versions, PDF, to order, won/lost, pro-forma (QT1-QT5, QT9) | normal |
| SAL-3 | Orders with versions, approval on exceptions, credit check and hold, reservations and ATP, schedules, prepayment request, references, copy and import, tax proposal (SO1-SO17, CR2-CR4, TX1, TX7-TX9) | **money** (credit), security (approvals) |
| SAL-4 | Deliveries on Inventory's Delivery with the order-link check; service delivery confirmation; pick list; delivery note; shipping fields; reversal; PK e-Bilty field; export fields (DL1-DL5, DL9-DL12) | **money**, security (cross-service check) |
| SAL-5 | Invoicing through B: from deliveries and orders, invoice run, deliver-and-invoice, invoice-proposal approval, invoiced status from events (IN1-IN5) | **money** |
| SAL-6 | Returns, credit notes, price-only credits, restocking fee, back-office exchange (RT1-RT6, RT9 warning) | **money** |
| SAL-7 | Pricing add-on: price levels, branch/store lists, customer prices, quantity breaks, discount matrices, order and customer discounts, offers, free goods, near-expiry rules, override floors with approval, "why this price", margin warning (PR3-PR6, PR9-PR14, PR18-PR20) | **money** (prices), security (override rights) |
| SAL-8 | Period end: delivered not invoiced list, accrual proposal, close row (IN8, RP3) | **money**, statutory |
| SAL-9 | Commissions: plans, statements, approval, hand-off to Payroll and C (CM1-CM3) | **money** |
| SAL-10 | Reports (RP1, RP2, RP4-RP8, RP10, RP11, RP15); prices and margins left out by the backend for people without the read codes | **security** |
| SAL-11 | Drop ship, special orders, inter-company sales (SO19-SO21, IC1) | **money**, security (crosses companies) |
| SAL-12 | Kits and deposit items (PR16, PR17, TX13 rules first) | money |
| POS slices (later) | PS1-PS10, PR15, PR27, RT8 | **money**, statutory, security |
| Later features (backlog) | CRM, portal, blanket orders, Peppol orders and despatch advice, carriers, proof of delivery, rebates, group price lists, invoice plans, self-billing, credit agencies, warranty, webshops, OSS, ViDA | — |
| With other modules | Accounts (recurring invoices if J7 = A, reminders, e-invoicing, FBR, EU lists, budgets), Payroll (commission pay), Inventory (items, Delivery), Purchase (drop ship side), Manufacturing (CPQ), Projects (milestones), Fleet (routes) | — |

Order: SAL-0 → SAL-1 → SAL-2 → SAL-3 → SAL-4 → SAL-5 → SAL-6 → SAL-8 → SAL-7 → SAL-10 → SAL-9 → SAL-12 → SAL-11.
Why: the order-to-cash chain (order, delivery, invoice, return) first, because it is the money path; the month-end
accrual right after, because COGS posts at delivery and revenue must meet it in the same period; the pricing add-on
after the chain works with base prices; commissions after reports, because they read the same facts; SAL-11 last
because it waits for Purchase. Money slices get the money guardrails: a test per finding, invariant checks before
push, two reviewers on money and rights. Invariants to add: each stock invoice line points to exactly one posted
Delivery line and never invoices more than was delivered and not yet invoiced; delivered = invoiced + delivered not
invoiced, per order line; a credit note's quantity never above the invoiced quantity of the lines it credits; every
price on an order line has a recorded source (list, level, offer, customer price or manual with the right).

Build start: after Inventory INV-0 to INV-3 (and INV-9 for batches) and with Accounts' B §7.19 and B-REF built.
Sales and Purchase share no slice and may run side by side; the order between them is ROADMAP-P's (L13).

## 7. Decisions

### 7.1 Settled from our rules or the law (no question)

| # | Settled | Source |
|---|---|---|
| S1 | Customers are Accounts'. Sales keeps its commercial fields in its own table keyed `(company_id, customer_id)` and never copies names, tax ids or bank details. | `ADR-018:23`, `:53`, `:55`; B C-2 (B:445) |
| S2 | Invoices and credit notes are created only through B's service API; Accounts checks, numbers, posts and sends them. Sales stores no invoice copy. | `ADR-018:25`, `:39`; B §7.19 |
| S3 | B posts revenue and tax; Inventory posts COGS from its own delivery and return events. Sales posts no journal. | `ADR-018:40`; INV:470 |
| S4 | Stock lines are delivered on Inventory's Delivery document; the invoice line points to the Delivery line. | INV decision 8 (INV:470, :635); INV:837 invariant |
| S5 | Pricing (lists, levels, discounts, offers, override rights) is Sales'; the item keeps base price and costs. | INV §2.7-§2.8 (INV:167-192); `ADR-018:98` |
| S6 | One order belongs to one company. | `RULES.md:121-128`; `ADR-018:49` |
| S7 | Order and delivery lines carry the shared dimensions from the first slice, copied to the invoice. | `ADR-021:78`, `:85` |
| S8 | B's credit limit stays a warning in Accounts; any blocking is Sales' (J3). | C-24 (B:468) |
| S9 | PDF, e-mail, e-invoice and FBR reporting of invoices and credit notes are document output's; Sales adds no transport. | B:420-423; DO C-9, C-12, C-15, C-16 |
| S10 | A till sale is reported to FBR by the POS route only, never again through DI. | ADR-037 D8a (ADR-037:431-445) |
| S11 | A customer quick-added from Sales has no bank details. | B §7.19; `ADR-018:137` (Q1) |
| S12 | Approvals use the shared approval model with kinds registered in user-service and the 4.11 owner flag; nobody approves what they submitted, the Owner is the audited exception unless the flag is off. | AL L-6 (AL:47); `standard-roles.md:49-53`; PUR S8-S9 |
| S13 | A Sales-created invoice posts without an Accounts approver only when its `sourceApproval` names two different active people, checked fresh. | B C-48 (B:498), §5.5 (B:1043-1058) |
| S14 | Each service checks only its own module's features. Inventory's Delivery calls sales-service's internal API to check the order link (SALES, order open and approved, quantity). Service lines are confirmed in sales-service. | `BE/shared/neoerp-security/src/main/kotlin/com/neovatus/security/web/authz/Endpoints.kt:48-54`, `:134`; PUR S23 |
| S15 | Customer withholding (PK) is recorded at receipt in B; Sales only shows the expected net. | B C-21, C-46 (B:465, :496); PK-6, PK-7 |
| S16 | A credit note refers to the invoice it corrects. | EU-6; NO-K2; B §6.4 last row |
| S17 | Foreign-currency use waits for 5.9; it is a go-live gate for exporters. | roadmap:147; V26:11-13 |
| S18 | Retention follows the packs' one table per country. | P:NO5, P:SE3, P:DK2, P:PK15; PUR IX11 |
| S19 | Revenue is never blocked by a budget. | `ADR-022:260` |
| S20 | Point of sale is a channel inside Sales; till slices come after the core Sales slices. | ROADMAP-P row (`PROJECT-STATE.md:65`, Jabran 2026-11-21) |
| S21 | Subscription billing is its own later sector. | ROADMAP-P sector order (`PROJECT-STATE.md:65`) |
| S22 | Sales becomes sellable from its first functional slice; unbuilt features show "Coming later". | INV-0 J1 (`inv-0-plan.md:468`) |

### 7.2 Lead settles (follows from approved sources or a safe default)

| # | Question | Recommendation | Reason |
|---|---|---|---|
| L1 | Reword ADR-018:29 so the delivery of stock lines **is** Inventory's Delivery, service lines are confirmed in Sales, and Sales owns the order, the commercial delivery and the return | Yes, in INV-0e's single ADR-018 amendment beside Purchase's receipt | INV decision 8 already approved it; only wording is left |
| L2 | Where tax is decided | One place: Accounts' tax determination (`TaxCalculator`, ADR-037 internal port) from tax class × customer profile × country; Sales asks and shows, never holds a rate | PRINCIPLES 10; B C-12 |
| L3 | Catalogue rows | `POINT_OF_SALE` `released = false` until PS1 ships; rename `CUSTOMER_RECORDS` to "Customer sales data" (Accounts owns the record); new rows (e.g. `COMMISSIONS`, `DROP_SHIP`) follow INV-0 J1's kind rule | PUR S21 and decision 12 did the same; nothing sold under them yet |
| L4 | Sales documents (quote, order confirmation, delivery note, pro-forma) | Through document output as new document types; no Sales PDF path | One pipeline (PRINCIPLES 10); ADR-037:377 |
| L5 | References | Customer order number → BT-13, buyer reference → BT-10, both on the order, frozen on the invoice | B-REF; P:F1 |
| L6 | Credit exposure formula | B open items (B §9.4) + delivered not invoiced + released open orders, in company currency | The three places money is owed or promised |
| L7 | Re-approval of a changed quote or order | When the change takes a price or discount below the floor again, or raises the total above an approved exception; defined once in the shared approval model (as PUR decision 7) | One rule for all modules |
| L8 | Separation-of-duties pairs | Warn by default, may be set to refuse; in the system-wide duty-pair list in `standard-roles.md`; RP15 always on | As PUR decision 13 |
| L9 | Drop ship and special orders | Built in SAL-11 with Purchase: drop ship has no stock move; the supplier's delivery confirmation is the delivery | PUR decision 16 |
| L10 | Inter-company sales | Link only, one link id, VAT by the company pair, same-country first; the sister's purchase order drafted, a person in that company confirms | PUR decision 18; `ADR-018:49` |
| L11 | Price search order | Fixed and shown on the line: customer price → offer (if lower) → price level list → branch or store list → default list → item base price; discounts then in order line, customer, order | A fixed order is explainable (PR19) |
| L12 | Peppol orders and despatch advice | Later features; the order snapshot keeps stable line ids so it can map later | No ordering duty in the sources read (§8); PUR decision 14 |
| L13 | Sales vs Purchase build order | Side by side where they do not overlap; ROADMAP-P decides the order | They share no slice; SAL-11 waits for PUR-3 |
| L14 | Returns refunds | Bank or cash through B's refund (second person); credit kept on account; card, wallet and store credit with POS | B C-39 |

### 7.3 Jabran's decisions

Each: a plain question, options with the recommended one first, and the reason. They touch money, control or what
the product sells, so they are Jabran's.

**J1. What is in base Sales, and what is in the "Price lists and discounts" add-on?**
- *Options:* **(A, recommended)** Base: one price list per currency with start dates, prices with or without VAT, and
  manual line and order discounts within the limits of J2. Add-on (`PRICE_LISTS_DISCOUNTS`, off by default):
  price levels, branch and store lists, customer prices, quantity breaks, discount matrices, offers, free goods,
  near-expiry rules. **(B)** Everything in base. **(C)** No price list in base; only the item's base price.
- *Why A:* the catalogue already sells pricing as an add-on (Catalogue:196); a small firm needs one list, a
  distributor needs the rest.

**J2. Who may change a price or give a discount?**
- *Options:* **(A, recommended)** A salesperson may change price and discount above a floor the company sets per role
  (largest discount %, lowest price, lowest margin); below it the quote or order goes to an approver who is not the
  salesperson; every change is logged with a reason. Day one: floor 0 % discount for Salesperson, so every manual
  change below the list goes to approval until the company sets a floor. **(B)** Anyone may change anything; only
  logged. **(C)** No manual prices.
- *Why A:* price changes are where margin leaks; the floor keeps normal work fast and puts a second person only on
  exceptions.

**J3. What happens when a customer is over their credit limit or overdue?**
- *Options:* **(A, recommended)** Base: a warning on the order (as Accounts warns today). With the "Credit and budget
  checks" add-on: the order is held at release and before delivery when exposure (L6) is above the limit or an
  invoice is overdue more than N days; a credit controller (not the salesperson) releases it with a reason.
  **(B)** Warning only, always. **(C)** Refuse the order.
- *Why A:* refusing loses sales the controller would allow; a hold stops the goods, which is the risk; the add-on
  exists for it (Catalogue:197).

**J4. Which sales orders need approval?**
- *Options:* **(A, recommended)** Only exceptions: a price below the floor (J2) or a credit hold (J3). An order inside
  the rules needs no second person. **(B)** Every order needs a second person (as Purchase).
- *Why A:* a sales order spends no company money; the invoice is the money document and has its own control (J5).

**J5. How are invoices made by Sales approved?**
- *Options:* **(A, recommended)** A Sales approver (not the person who prepared it) approves the invoice proposal
  (one invoice or a whole run); Accounts takes that as the two-person approval (`sourceApproval`) and posts at once.
  Without it, each invoice waits for an Accounts approver (today's rule). **(B)** Every Sales invoice waits for an
  Accounts approver.
- *Why A:* large customers make thousands of invoices a month; B already accepts a two-person approval from the
  source module and re-checks both people (C-48).

**J6. Goods delivered but not invoiced at month end**
- *Options:* **(A, recommended)** At month end the system lists them and prepares one journal for the revenue that
  reverses on day one of next month; an accountant checks and posts it; the close checklist shows the row.
  **(B)** Invoice everything before close (the close is blocked until done). **(C)** Nothing until the invoice.
- *Why A:* COGS posts at delivery, so without it the month shows cost without revenue; A mirrors Purchase decision 2
  and adds no automatic posting. The revenue rule itself goes to ERP-Q1 (§8).

**J7. Where do simple recurring invoices live?**
- *Options:* **(A, recommended)** In Accounts receivables (FINANCE): fixed lines, frequency, next and end date, price
  change by % or index; usable without the Sales module. Full subscription billing stays the later sector.
  **(B)** In Sales (needs the SALES module).
- *Why A:* landlords, consultancies and clubs use only Accounts and need monthly invoices; the documents are B's
  anyway (B:424 lists recurring invoices as missing from B).

**J8. Commissions for salespeople**
- *Options:* **(A, recommended)** Built now: plans as % of revenue or margin; earned when the customer pays; reversed
  by credit notes; a monthly statement approved by a second person; employees paid through Payroll, agents through a
  supplier bill. **(B)** Earned at invoice. **(C)** Later feature.
- *Why A:* paying on cash collected needs no claw-back for bad debts; Payroll and C already own payment.

**J9. Which offers are built now?**
- *Options:* **(A, recommended)** Built now: offers by date range (price or % off by item, category, customer group,
  branch or store), free goods ("buy 10, get 1"), near-expiry markdowns. With POS later: mix-and-match, bundles as a
  set, coupons, loyalty and gift cards. **(B)** All offers with POS. **(C)** All now.
- *Why A:* distributors and back-office sales need date offers and free goods now; the rest needs a till.

**J10. Price lists shared by the companies of a group**
- *Options:* **(A, recommended)** A later feature through its own ADR-036 section, off by default and opt-in for a
  franchise, the same route as group purchase agreements (Purchase decision 10); until then a person in both
  companies copies lists by import. **(B)** Build it now. **(C)** Never.
- *Why A:* prices are values, which do not cross companies today (`ADR-018:48`); one route for both sides.

## 8. Not verified

Nothing here is stated in the body as true. Each item is checked at plan/Define (PRINCIPLES 12) or by the country
accountant gate (ERP-Q1) before the slice that depends on it.

**Law and tax**
- Revenue recognition for delivered-not-invoiced goods and for delivery terms (IFRS 15; control transfer by
  Incoterms) (IN8, DL10, J6). IFRS 15 was not read.
- Tax on free goods and samples (PK and Nordic deemed supply rules) (PR13, TX13); deposit schemes and their VAT (PR17).
- EU evidence of transport for zero-rated intra-EU supplies and of export (TX2, TX4); Implementing Regulation rules not read.
- Domestic reverse charge on sales per country (TX10); SE B2B e-invoicing being voluntary (DO matrix marks it *verify*).
- PK provincial sales tax on services and its withholding (TX11; as PUR A8).
- PK e-Bilty / digital transport document rule under STA s.40C (DL11); only s.23's link to it was read (PK-3).
- PK s.153(3): which sellers' withholding is minimum tax and which adjustable (manufacturer or listed company
  exception) (PK-7: the PDF text mixed with footnotes; check the official page before coding TX9).
- PK: whether a second AR tax invoice for a Tier-1 till sale is allowed (ADR-037 D8a "verify", ADR-037:442-444).
- SE: the start date of the temporary 6 % food rate (SE-R; end date 2028-01-01 confirmed).
- NO: Regjeringen's page that 2027 rates stay unchanged was seen only in a search result (NO-R).
- DK: the Bogføringsloven rules for registered bookkeeping systems for POS (seen only in search results; DK-K1 rests
  on momsbekendtgørelsen § 64); the repeal of the Peppol BEK 346/2019 (search result only; DK-B2G).
- FI and IS rates, invoice rules and e-invoicing (pack rows only).
- OSS for EU distance sales (TX12); ViDA details beyond the 2030-07-01 date (EI7).
- Loyalty points, cashback and gift cards as deferred revenue and their VAT (PR27; `design-brief-common.md:58`).
- Privacy law for consumer customers and marketing consent (CU12, IX5).
- Cash rounding at the till per country (PR8).

**Reference systems.** SAP S/4HANA SD, Dynamics 365 and Business Central, NetSuite, Visma Business NXT, Tripletex,
Fortnox: no vendor document was read. They illustrate structure (§2 comparison) and never justify a rule. Pakistani
trade practice (price levels, free-goods schemes, rebates) is likewise from general knowledge, not a source.

**Other open points**
- The volume figures in §4 are assumptions, not customer data.
- Whether the shared approval model can express "no step below the floor" (J2) without the no-step band that
  Purchase and Inventory also need (`inv-0-plan.md:148`, G9): decided once in INV-0e, not here.
- Whether the A2 close checklist takes a Sales row without a contract change (IN8).
- ADR-022's D-numbers may change when stage 2 is accepted.

## 9. Fit with the approved Inventory scope and the decided Purchase scope

### 9.1 Every "With Sales" row, placed here

| Row | Where it landed |
|---|---|
| INV I2 kits | PR16, SAL-12 |
| INV I5 deposit items | PR17, SAL-12 |
| INV I22 substitutes | Later feature with SO5 (offered when out of stock) |
| INV I23 customer item numbers | CU3 |
| INV I27 returnable packaging | Later feature (backlog), with PR17 |
| INV P7 drop ship and special orders | SO19, SO20 |
| INV P8 pick, pack, ship | DL3 |
| INV P15 ATP and back orders | SO5, SO6 |
| INV §5 pricing row (INV:631) | §2.2 |
| INV §5 near-expiry offers (INV:632) | PR14 |
| INV §5 quotes, orders, deliveries (INV:635) | §2.3-§2.5 |
| INV §5 returns and exchanges (INV:636) | RT1-RT8 |
| INV §5 point of sale (INV:646) | §2.12 |
| INV §5 EDI (INV:648) | SO22, DL8 |
| INV §5 Intrastat (INV:649) | TX6 |
| PUR PO21, PO23, PO24, decisions 16 and 18 | SO19-SO21, IC1, L9, L10 |
| `design-brief-common.md:55`, `:58` | PR3, PR12, PR14, RT1-RT8, PS1-PS10, PR27 |

### 9.2 Conflicts found

- ADR-018:29 names the delivery as Sales'; INV decision 8 makes it Inventory's. Settled by L1 (wording only).
- Catalogue `POINT_OF_SALE` on by default with nothing built, and `CUSTOMER_RECORDS` naming Accounts' data. L3.
- B §6.4 Norway business buyer org number is WARN; from 2028-01-01 it is a legal requirement (P:NO2). §5.2.
- No conflict with a Jabran-approved answer was found (`check-approved-decisions`).

## 10. For the lead (outside this module)

- Accounts roadmap: no row for reminders and late-payment interest (B:425) and none for B §7.19 / B-REF builds;
  recurring invoices if J7 = A.
- Document output: other document types (quote, order confirmation, delivery note, pro-forma); NO org number
  REQUIRED from 2028.
- ADR-037: FBR STRN/ATL lookup adapter (also asked by Purchase); new ports for carriers, payment terminals and
  credit agencies when built.
- ADR-010:70-77 still names `FiscalProvider` for the till; ADR-037 renamed it `PosFiscalUnit` (ADR-037:388).
- Sweden's cash-register rules moved from Lag 2007:592 (repealed 2012-01-01) to SFL 39 kap. (SE-K1): any doc that
  still cites 2007:592 should be corrected.

## 11. (reserved for the cross-lead verdict's change list)

## 12. Sources (PRINCIPLES 12)

Read 2026-12-17 from the official page (text extraction of the authority's PDF, or the page itself). EUR-Lex refuses
automated reads, so the EU texts were read through the Publications Office copy of the same CELEX documents.
Quotes are under 15 words; guidance pages are paraphrased. Ids `P:…` are the decided Purchase scope's §12
(`docs/drafts/purchase-scope.md:1054-1123`), read the same day by its Fable verdict.

**Norway**

| Id | Supports | Source and quote |
|---|---|---|
| NO-K1 | Cash-register rules (PS4) | Kassasystemlova § 5, `https://lovdata.no/dokument/NL/lov/2015-06-19-58`: "Leverandøren av eit kassasystem skal levere ei produktfråsegn til skattekontoret"; kassasystemforskrifta § 2-7 (journal in the "standardisert form fastsett av Skattedirektoratet"), `https://lovdata.no/dokument/SF/forskrift/2015-12-18-1616` (changed by FOR-2026-02-03-129: declarations filed electronically); Skatteetaten format notice, `https://www.skatteetaten.no/en/rettskilder/type/kunngjoringer/standard-format-for-eksport-av-elektronisk-journal/` |
| NO-K2 | Credit note reverses the sales document (RT3) | Bokføringsforskriften § 5-2-7, `https://lovdata.no/dokument/SF/forskrift/2004-12-01-1558`: "skal det også utstedes en kreditnota som reverserer opprinnelig salgsdokument" |
| NO-V1 | Export of goods zero-rated (TX4) | Merverdiavgiftsloven § 6-21, `https://lovdata.no/dokument/NL/lov/2009-06-19-58`: "Omsetning av varer ut av merverdiavgiftsområdet, er fritatt for merverdiavgift." |
| NO-V2 | Remote services to foreign recipients zero-rated (TX3) | Mval § 6-22 (2), same URL: "fjernleverbare tjenester er fritatt for merverdiavgift når mottakeren er hjemmehørende utenfor" |
| NO-B2G | Public buyers require e-invoices (EI4) | FOR-2019-04-01-444 § 5, `https://lovdata.no/dokument/SF/forskrift/2019-04-01-444`: "skal i sine kontrakter stille krav om bruk av elektronisk faktura" |
| NO-R | Rates 25 / 15 / 12 % | Skatteetaten, `https://www.skatteetaten.no/satser/merverdiavgift/` (paraphrase: general 25 %, food 15 %, passenger transport and others 12 %) |
| P:NO2, P:NO3, P:NO5 | E-invoice dates and formats; EHF; retention | PUR §12 (also FOR-2026-09-29-1933, `https://lovdata.no/dokument/LTI/forskrift/2026-09-29-1933`, opened 2026-12-17: approved standards from 2027-01-01, org number from 2028-01-01) |

**Sweden**

| Id | Supports | Source and quote |
|---|---|---|
| SE-K1 | Cash-register rules (PS5) | Skatteförfarandelagen 39 kap. 4-8 §§, `https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/skatteforfarandelag-20111244_sfs-2011-1244/`: "ett av kassaregistret framställt kvitto tas fram och erbjudas kunden" (39:7); Skatteverket, `https://www.skatteverket.se/foretag/drivaforetag/kassaregister.html`: "tillverkardeklarerat och kopplat till en kontrollenhet eller ett kontrollsystem"; SKVFS 2021:17 applies from 2027-01-01 (same page). Lag 2007:592 repealed 2012-01-01 |
| SE-F1 | Reverse-charge wording on the invoice (TX2) | Mervärdesskattelagen (2023:200) 17 kap. 24 § p. 14, `https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/mervardesskattelag-2023200_sfs-2023-200/`: "när förvärvaren är skyldig att betala mervärdesskatten, uppgiften omvänd betalningsskyldighet" |
| SE-EU1 | EC sales list (TX5) | Skatteverket, `https://www.skatteverket.se/foretag/moms/deklareramoms/periodisksammanstallningforvarorochtjanster.4.58d555751259e4d661680001093.html`: "säljer varor eller vissa tjänster momsfritt till företag i andra EU-länder" (due the 25th; SFL 35 kap.) |
| SE-B2G | Public-sector e-invoices (EI4) | Lag (2018:1277) § 4, `https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/lag-20181277-om-elektroniska-fakturor-till-foljd_sfs-2018-1277/`: "ska vara elektroniska fakturor som överensstämmer med den europeiska standard" |
| SE-R | Rates; food temporarily 6 % | ML 9 kap. 19 § (Lag 2026:118), same ML URL: "Skatt tas ut med 6 procent av beskattningsunderlaget för leverans … livsmedel"; back to 12 % on 2028-01-01 (Lag 2026:119) |
| P:SE3, P:SE4 | Retention 7 years; Svefaktura withdrawn | PUR §12 |

**Denmark**

| Id | Supports | Source and quote |
|---|---|---|
| DK-F1 | Invoice content and reverse-charge wording (TX2) | Momsbekendtgørelsen BEK 1435 of 29/11/2023 §§ 58, 62, `https://www.retsinformation.dk/eli/lta/2023/1435`: "for eksempel »omvendt betalingspligt« eller »reverse charge«" (§ 62) |
| DK-EU1 | EU sales reporting (TX5) | Skattestyrelsen, `https://skat.dk/erhverv/moms/moms-ved-handel-med-udlandet/moms-ved-handel-med-virksomheder/moms-ved-handel-med-lande-i-eu/moms-ved-salg-af-varer-og-ydelser-i-eu`: "Du skal i stedet indberette dine salg som "EU-salg uden moms"." |
| DK-B2G | E-invoices to public authorities (EI4) | BEK 206/2011 § 5, `https://www.retsinformation.dk/eli/lta/2011/206`: "Regninger til offentlige myndigheder skal sendes, så de modtages elektronisk"; OIOUBL BEK 354/2010, `https://www.retsinformation.dk/eli/lta/2010/354` |
| DK-R | Rate 25 % | Den juridiske vejledning, ML § 33, `https://info.skat.dk/data.aspx?oid=1921136`: "Afgiften udgør 25 pct. af afgiftsgrundlaget." |
| DK-K1 | Digital sales registration for listed trades (PS6) | Momsbekendtgørelsen § 64 (BEK 1435/2023, above): "Transaktionsdata i den elektroniske journal skal signeres digitalt med et OCES-certifikat"; Skattestyrelsen FAQ, `https://skat.dk/media/iomgswrz/2025-07-21-faq-erhvervsdrivende.pdf` (paraphrase: kiosks, grocers, restaurants, cafés, bars under DKK 10 m, from 2024-01-01) |
| P:DK2, P:DK3, P:DK4 | Retention; NemHandel; registered systems | PUR §12 |

**EU**

| Id | Supports | Source and quote |
|---|---|---|
| EU-1 | "Reverse charge" mention on the invoice | Directive 2006/112/EC Art. 226(11a), `http://publications.europa.eu/resource/celex/02006L0112-20250414`: "where the customer is liable for the payment of the VAT, the mention 'Reverse charge'" |
| EU-2 | Intra-Community supply exemption | Art. 138(1), same: "Member States shall exempt the supply of goods dispatched or transported" |
| EU-3 | Reverse charge on services from non-established suppliers | Art. 196, same: "services are supplied by a taxable person not established within the territory" |
| EU-4 | Recapitulative statement | Art. 262, same: "shall submit a recapitulative statement of the following" |
| EU-5 | ViDA digital reporting from 2030-07-01 | Directive (EU) 2025/516, `http://publications.europa.eu/resource/celex/32025L0516`: "They shall apply those measures from 1 July 2030." |
| EU-6 | Credit notes treated as invoices | Directive 2006/112/EC Art. 219: "amends and refers specifically and unambiguously to the initial invoice shall be treated as an invoice" |
| EU-7 | EN 16931 | Implementing Decision (EU) 2017/1870, `http://publications.europa.eu/resource/celex/32017D1870`: "Semantic data model of the core elements of an electronic invoice" |

**Pakistan.** STA = Sales Tax Act 1990 updated to 30.06.2026,
`https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf`. ITO = Income Tax
Ordinance 2001 amended to 30.06.2026, `https://download1.fbr.gov.pk/Docs/2026724177725705IncomeTaxOrdinanace2001.pdf`.
STR = Sales Tax Rules 2006 updated to 31 July 2026, `https://download1.fbr.gov.pk/Docs/202691810951482SalesTaxRules.pdf`.

| Id | Supports | Source and quote |
|---|---|---|
| PK-1 | Standard rate 18 % (TX7) | STA s.3(1): "sales tax at the rate of [eighteen] per cent of the value" |
| PK-2 | Further tax 4 % to unregistered or non-active buyers (TX7) | STA s.3(1A): "further tax at the rate of [four] percent of the value" |
| PK-3 | Invoice content; FBR invoice number; e-Bilty link (EI3, DL11) | STA s.23 (Finance Act 2026): "bearing a verifiable and unique FBR invoice number"; Urdu or English; s.23(3) electronic invoices; s.23(5)-(6) real-time integration |
| PK-4 | FBR number and QR from it; real time (EI3) | STR Chapter XIV (r.150Q-150XQ, substituted by SRO 69(I)/2025), r.150R(4): "generate the QR Code on the base of unique FBR invoice number"; r.150R(13) fields; r.150S real time |
| PK-5 | Tier-1 retailers integrate their outlets (PS7) | STA s.2(43A); s.23(6) proviso; STR r.150Q: "all Tier-1 retailers shall integrate their retail outlets with Board's computerized system" |
| PK-6 | Buyer withholds part of the sales tax; seller takes credit (TX9) | STA s.3(7), Eleventh Schedule: "1/5th of Sales Tax as shown on invoice"; STR r.150ZZJ(2): return filed "taking due credit of the sales tax deducted" |
| PK-7 | Income-tax withholding by the buyer (TX9) | ITO s.153(1), (3): "shall be [minimum] tax" (exceptions in §8) |
| PK-8 | Credit notes within 180 days, electronic (RT9) | STR r.22(4): "issued within one hundred and eighty days of the relevant supply"; r.150S(2) electronic notes; STA s.9 |
| PK-10 | Exports zero-rated (TX4) | STA s.4(a): "goods exported, or the goods specified in the Fifth Schedule" |
| P:PK1-P:PK3, P:PK9, P:PK11, P:PK15, P:PK16 | Withholding at payment and floors; FBR DI seller duty; retail price; retention; buyer's sales-tax withholding | PUR §12 |

**Formats.** P:F1 (Peppol BIS Billing 3.0 BT-10, BT-13), P:F3 (Invoice Response) from PUR §12.

**Code and records** (PRINCIPLES 12): code at BE `origin/develop` `6eb2610c` and App `origin/develop` `e729997f9`, read
2026-12-17 with `git show` / `git grep`. Decisions: D-114 (`.review-channel/lead-decisions.md:1066`); L-442
(`docs/inbox/leads.md:5220`); L-507, L-508 cross-lead verdict (`docs/inbox/leads.md:5956-5971`); INV decisions by
number; INV-0 J1-J5 (`docs/agents/inventory/inv-0-plan.md:468-472`, decided 2026-12-17); PUR decisions by number
(decided 2026-12-17).

## 13. Product fit (PRINCIPLES 12)

| Checked against | Result |
|---|---|
| RULES §3 entitlement chain | Sales features follow agreement ceiling, company default, branch override (`POINT_OF_SALE`); new rows off by default; J1 (INV-0) go-live rule |
| RULES §7 books belong to companies (`RULES.md:121-128`) | One order per company (S6); inter-company is a link (L10); group price lists only through their own ADR-036 section (J10) |
| RULES §8 franchise | Group price lists reach a franchise only by opt-in (J10) |
| PRINCIPLES 9 (connectors) | §5.7: every outside service on an ADR-037 port; Sales adds none built now |
| PRINCIPLES 10 (one job, one place) | Tax decided only in Accounts (L2); one document pipeline (L4); customers only in Accounts (S1); invoices only in B (S2); approvals in the shared model (S12); duty pairs system-wide (L8) |
| PRINCIPLES 11 (decide at the source) | Delivery wording in the one ADR-018 amendment (L1); re-approval rule in the shared approval model (L7); NO org-number rule in the pack, not in Sales (§5.2) |
| PRINCIPLES 12 (sources) | §12 official sources with URL, quote and date; §8 Not verified; code at `6eb2610c`; decisions by number |
| Product promise (D-120, `docs/product/mastery-and-precision.md`) | What you see is what you sign: "why this price" (PR19), order versions (SO8); exact numbers: delivered = invoiced + not invoiced invariant, month-end accrual (J6); never lose work: invoice proposals and holds keep the order; minimum effort: deliver-and-invoice (IN4), invoice runs (IN3) |
| Design system (`NeoERP-App/docs/design/`) | No screen is designed here; every Sales screen goes through the DS and page-anatomy rules at its slice's design step |
| Approved Inventory scope and INV-0 plan | §9.1; Delivery is Inventory's (S4, L1); cost hidden by Inventory's value-read code (PR20) |
| Decided Purchase scope | Mirror rules kept: cross-service check (S14 = PUR S23), re-approval (L7 = PUR 7), duty pairs (L8 = PUR 13), Peppol ordering later (L12 = PUR 14), drop ship and inter-company (L9, L10 = PUR 16, 18), group lists (J10 = PUR 10) |
| Accounts B and document output | Nothing duplicated: §1 lists what B does; §5.2 lists every change asked of Accounts |
