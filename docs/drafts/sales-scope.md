# Sales scope (draft for Jabran)

Status: **Decided.** Jabran answered J1, J1b, J2, J3, J4, J6, J7, J8, J9 and J10 on 2026-12-17, all as recommended (option A / yes). Was: **cross-lead READY** (new-Mac re-check `docs/agents/sales-scope/recheck-round2-newmac.md`, L-539; old Mac
agreed L-540). Round 3 folded its wording fixes F1-F12 (§11). §7.3 now goes to Jabran one question at a time; no
further re-check (L-540).

Progress notes:
- 2026-12-17 (1): sources read: PRINCIPLES (all), RULES, the approved Inventory scope and the INV-0 plan (J1-J5
  decided), the decided Purchase scope and its Fable verdict, the Accounts roadmap, ADR-018, ADR-021, ADR-022,
  ADR-037, ADR-010, Accounts B (receivables), document output, approval limits, the backlog, PROJECT-STATE rows
  INV-SCOPE and ROADMAP-P, `design-brief-common.md`. Code facts read on BE `origin/develop` `6eb2610c` and App
  `origin/develop` `e729997f9` with `git show` / `git grep` only, after a fetch.
- 2026-12-17 (2): official sources read for 33 law, tax and format claims (§12). Catalogue, country table,
  connectors, slices, decisions, Not verified and Product fit written. Committed `892dc8e`.
- 2026-12-17 (3): round 2 for the cross-lead verdict (H1, M1-M13, L1-L12; §11). New official sources read by the
  drafter on 2026-12-17 from the authority's own text: invoice timing (NO, SE, DK, EU, PK), Pakistan returns to
  unregistered buyers and the 72-hour correction window (§12). Sales' Accounts prerequisites moved into the one shared
  section `docs/drafts/accounts-roadmap.md` § "Accounts prerequisites for Purchasing, Inventory and Sales" (renamed).
  Cross-plan citations are now § or heading anchors (L-513). BE code facts re-checked at `origin/develop` `dc9a1842`:
  no change since `6eb2610c` in `services/`, `shared/`, B, DO, the ADRs or `standard-roles.md`. Catalogue recounted
  by script (§2.17).
- 2026-12-17 (4): round 3, wording only (F1-F12 of the re-check). Norway timing re-read in bokføringsforskriften
  §§ 5-2-2 to 5-2-6, the 2028 org-number change in FOR-2026-09-29-1933, DK momsbekendtgørelsen § 58 stk. 6, PK STA
  s.2(1AA) and s.23(1) (Finance Act 2026) and STR r.150S(1), all from the authority's own text, 2026-12-17.

Model: the decided Purchase scope `docs/drafts/purchase-scope.md` (structure and rules) and the approved Inventory
scope `docs/drafts/items-inventory-scope.md` (decided 2026-11-21). Neither is reopened here. In particular: **Inventory
owns the item master and the Delivery document; Sales' delivery builds on it, and the invoice line points to the
Delivery line** (INV decision 8; INV §4.2, §5); **pricing is Sales'**, supplier prices are Purchase's, the item keeps
only a base sales price and costs (INV §2.7, §2.8); the Sales rows of INV §5 and of `design-brief-common.md` §
"Features Jabran named for later scope drafts" are Sales' to place (this draft does, §9).

Short names: **BE** = `NeoERP-BackEnd` on `origin/develop` `6eb2610c` (re-checked unchanged at `dc9a1842`,
2026-12-17); **App** = `NeoERP-App` on `origin/develop` `e729997f9`; **WS** = this workspace. **INV** =
`WS/docs/drafts/items-inventory-scope.md`. **PUR** = `WS/docs/drafts/purchase-scope.md`. **INV-0** =
`WS/docs/agents/inventory/inv-0-plan.md`. **ACC-PRE** = `WS/docs/drafts/accounts-roadmap.md` § "Accounts
prerequisites for Purchasing, Inventory and Sales". **B** = `BE/docs/api/accounts-b.md` (receivables). **DO** =
`BE/docs/api/accounts-docout.md` (document output and e-invoicing). **AL** = `BE/docs/api/accounts-approval-limits.md`.
**roadmap X** = item X of `WS/docs/drafts/accounts-roadmap.md` §4. **Catalogue** =
`BE/shared/entitlement-catalog/src/main/kotlin/com/neovatus/entitlement/catalog/EntitlementCatalog.kt`. **V41** =
`BE/services/org-service/src/main/resources/db/migration/V41__fe_upgrade_entitlement_rows.sql`. **V26** =
`BE/services/accounts-service/src/main/resources/db/migration/V26__b_receivables.sql`. BE file:line citations are at
the pinned commit; WS plan files are cited by § or heading only.

**Sources (PRINCIPLES 12).** Every law, tax and format statement cites an official source by its id in §12, with
URL, a short quote (or "paraphrase" for guidance pages) and the date read. Ids starting `P:` are Purchase's §12
sources (read 2026-12-17 by its verdict), reused unchanged. A statement no official source confirmed is in §8 "Not
verified", never in the body as if true. Reference systems (Business Central, Dynamics 365, SAP, NetSuite) are cited
from their own documentation pages (§12 R-ids) as **concept references only**, never as a source for law. Rates and
dates are re-read at plan/Define, and the country accountant gate (ERP-Q1, roadmap G.10) checks statutory rows before
they drive a build.

**Scope words** (one product, no versions, D-114; `design-brief-common.md` § "Words for releases"): **Built now** =
in this module's proposed slices SAL-0 to SAL-12 (§6). It is a proposal until Jabran decides; what a customer release
contains is decided in ROADMAP-P. **Later feature (backlog)** = a named later Sales feature; it gets a backlog row with
its trigger when this scope is decided. **With X** = arrives with module X, which owns it. **Not planned** = on no
roadmap; the reason says when to revisit.

## 1. What this module is and where it stands

- **Sales is its own commercial module** in the catalogue: `SALES`, "Quotes, orders, invoicing, point of sale, and
  customer records", `implemented = false`, off by default (Catalogue:32). No agreement may include it yet. When it
  becomes sellable is J1b (§7.3).
- **Six features are catalogued** (Catalogue:190-197; V41:121-126):

  | Code | Name | Default | Kind | Scope |
  |---|---|---|---|---|
  | `QUOTES_ORDERS` | Quotes & orders | on | included | company |
  | `INVOICING` | Invoicing | on | included | company |
  | `POINT_OF_SALE` | Point of sale | on | included | branch |
  | `CUSTOMER_RECORDS` | Customer records | on | included | company |
  | `PRICE_LISTS_DISCOUNTS` | Price lists and discounts | off | add-on | company |
  | `SALES_BUDGET_CONTROL` | Credit and budget checks | off | add-on | company |

  Three names mislead today: `POINT_OF_SALE` is on by default but no till exists; `CUSTOMER_RECORDS` claims Accounts'
  data (customers are Accounts', below); `SALES_BUDGET_CONTROL` says "budget", but no budget ever blocks a sale (S19).
  §7.2 L3 fixes all three.
- **Ownership is fixed by ADR-018** (accepted). Accounts B owns the customer, the sales invoice and the credit note
  (`BE/docs/adr/ADR-018-parties-and-ledger-documents.md:23`, `:25`). Sales owns the quotation, sales order, delivery
  and sales return (`ADR-018:29`). "Sales and Purchasing decide when to invoice or bill; Accounts decides whether the
  document is valid and posts it" (`ADR-018:39`). B posts revenue and tax only; Inventory posts stock value and COGS
  from its own delivery and return events (`ADR-018:40`). Sales keeps "price lists, sales rep, delivery addresses, its
  own credit policy and similar fields" in its own tables, one row per `(company_id, customer_id)` (`ADR-018:53`), and
  never copies names, tax ids or bank details (`ADR-018:55`). Price lists, discounts, credit-blocking policy,
  quotations and orders were left to Sales (`ADR-018:98`).
- **Inventory decision 8 changes the delivery part.** The stock move of a sale is Inventory's **Delivery** document;
  Sales' delivery and POS build on it; the invoice line points to it; COGS at FIFO or average cost on the delivery
  date (INV §4.2). ADR-018:29 still names the delivery as Sales'. §7.2 L1 aligns the wording, in the same single
  ADR-018 amendment as Purchase's receipt (PUR §7.2 decision 1, INV-0e).
- **What Accounts receivables (B) already does, and Sales must never duplicate** (B §1, B:366-419; every row below
  is in code, as the verdict grepped, verdict §1): the one customer record per company with tax identities, payment
  terms and an optional credit limit (C-2, B:445; column `credit_limit`, V26:71); sales invoices with gapless
  numbers, approval that posts, per-line tax codes, legal content frozen at approval per country (C-6, C-32, §6.4,
  B:1128-1163); credit notes against one posted invoice (C-16, B:460; PK conditions C-45, B:495); receipts with
  customer withholding (PK income tax and sales tax, C-21, C-46, B:465, B:496); settlement discounts at receipt (C-41,
  B:491); advance receipts with VAT (C-42, B:492); refunds by a second person (C-39; approval kind `CUSTOMER_REFUND`,
  AL:23); bad-debt write-off (C-43, B:493); allocation, ageing and customer statement (B §9, §11); line discounts
  posted net (C-11, B:455); payment references KID/OCR/FIK (C-35, B:485); tax-point date (C-36, B:486); the FBR
  fiscal hook (§6.5, B-FBR amendment B:277). **Credit limit is a warning in B, never a refusal; "Blocking sales is a
  Sales-module decision"** (C-24, B:468).
- **What B leaves out**: "invoice PDF and sending invoices or e-invoices" (document output), "recurring invoices",
  multi-currency behaviour, "interest and reminders", customer portal (B:420-426).
- **The Sales door into B is designed, not built.** B §7.19 (B:2386-2434) defines `POST
  /api/internal/accounts/receivables/sales-invoices`, `…/credit-notes`, customer reads and quick add, and
  `…/customers/{id}/open-items` "for credit check and order screens", with `sourceApproval` (C-47, C-48, B:497-498;
  §5.5, B:1043-1058). accounts-service has four internal controllers only, under
  `services/accounts-service/src/main/kotlin/com/neovatus/accounts/delivery/http/internal/`:
  `BooksStateController.kt:24`, `CostCentresInternalController.kt:34`, and, in its `events/` and `postings/`
  sub-folders, `AccountsEventsController.kt:23` and `MachinePostingController.kt:30`. `sourceApproval` has no hit in
  main code; the approval origin `SOURCE_DOCUMENT` exists (`domain/journal/Posting.kt:346`). The events Sales needs:
  `accounts.sales_invoice.posted`, `.fiscal_changed`, `accounts.credit_note.posted` exist
  (`application/service/audit/AccountsDomainEventWriter.kt:30`, `:32`, `:33`); `accounts.sales_invoice.rejected` is
  only a comment (`application/service/receivables/document/ArDocumentDraftService.kt:539`, at `dc9a1842`). All of it
  is a prerequisite in ACC-PRE (ACC-SAL-API, ACC-SOURCE-APPROVAL, B-REF).
- **The fiscal port exists with no real adapter.** `FiscalProvider` (`application/port/outbound/fiscal/FiscalProvider.kt:14`)
  has only the Noop adapter: "Always false in M5: only `NoopFiscalProvider` exists, nothing reaches FBR"
  (`FiscalRegistrationService.kt:49`). ADR-037 renames it `FiscalDocumentReporter` (ADR-037:379).
- **The other ADR-037 ports Sales would use are design only.** `MailSender`, `BusinessRegisterLookup`,
  `EInvoiceFormat`, `EInvoiceTransport`, `ExchangeRateSource`, `PosFiscalUnit` and `TaxCalculator` have no hit in
  `services/` or `shared/` (verdict §1). §5.7 marks each "design, not built" with its slice and owner.
- **Approvals: one shared definition, D-209 (AL-SHARED, both leads 2026-12-17).** Approval-limit policies exist for
  three kinds only (`JOURNAL`, `SUPPLIER_PAYMENT`, `CUSTOMER_REFUND`); a kind opts in to pass without approval, never
  by default; every pass is recorded and reported; a change to a limit is proposed by one person and confirmed by
  another (ACC-PRE § "AL-SHARED", C1, C5, C6). Sales uses it (D-209 item 3); §7.1 S25 states how.
- **Roles are reserved**: Sales Manager, Salesperson; POS: Store Manager, Cashier (`BE/docs/security/standard-roles.md:297-298`),
  seeded with the module's first slice (`standard-roles.md:46-48`).
- **The old App roadmap's Sales phase** (heading "Sales v1") lists commercial customer fields, quotations, sales
  orders, invoicing through B, returns through B credit notes, operational summaries (`App/docs/master-roadmap.md:151-163`).
- **Point of sale is planned inside this scope** as a sales channel, with till slices after the core Sales slices;
  sector order decided by Jabran 2026-11-21: "2 Subscription billing" is a sector of its own after the core modules
  (`PROJECT-STATE.md`, row ROADMAP-P).
- **Product direction:** large multi-company customers from day one, sold by module; every large-customer feature
  optional per company and off by default (`docs/large-customer-roadmap.md`, introduction). Sales order and delivery
  lines carry the shared dimensions "from the start" (`BE/docs/adr/ADR-021-shared-dimensions.md:78`). Budgets: Sales
  gives revenue targets and forecasts, "Revenue is reported, not blocked" (`BE/docs/adr/ADR-022-budget-control.md:260`).
- **No sales service exists.** Nothing in BE or App builds quotes, orders or prices today.

## 2. Full feature catalogue

Jabran asked for every feature a broad ERP offers in this area, each placed, nothing silently left out
(`design-brief-common.md` § "Scope drafts: full feature catalogue").

**Comparison used (concept references only; never a rule; our design system and UX §21-22 decide the look):**
Business Central and Dynamics 365 documentation pages read by the cross-lead verdict on 2026-12-17 (§12 R1-R12:
price and discount agreements, trade agreements, price settings, credit holds, sales-order posting, combined
shipments invoicing, recurring invoices, drop shipment, direct deliveries, inter-company, sales returns, workflows),
SAP's condition technique (learning.sap.com, R3) and NetSuite's commission eligibility (R10). SAP help pages, Visma,
Tripletex and Fortnox pages were not opened; where they are named for structure (offers, orders, order-to-invoice,
recurring invoicing, EHF sending, kassasystem links, rebate and settlement management) the claim is in §8. Pakistani
practice (distributor price levels, free-goods schemes, withholding by corporate buyers) is general knowledge, §8.

Each table has a "Why" column. Where a row is placed in another module, that module owns it (§2.16 lists them).

### 2.1 Customer sales data (Sales' extension of the Accounts customer)

| # | Feature | Phase | Why |
|---|---|---|---|
| CU1 | Sales data per customer in Sales' extension table: salesperson, price list and price level, customer group, delivery terms and Incoterms, shipping method, order block, minimum order value, order channel (e-mail, Peppol) | Built now | `ADR-018:53`; the customer record itself stays in Accounts |
| CU2 | Several delivery addresses (ship-to) per customer, one default; per address a branch or store and delivery instructions | Built now | `ADR-018:53` names delivery addresses as Sales' |
| CU3 | Customer item numbers and descriptions | Built now | INV §3.1 I23; orders and invoices quote the customer's number |
| CU4 | Customer groups (retail, wholesale, distributor, export, inter-company) used by pricing, reports and tax profile defaults | Built now | Every pricing and report row below keys on it |
| CU5 | New customer by quick add from a Sales screen, created in Accounts, no bank details | Built now (needs ACC-SAL-API step 1) | `ADR-018:23`; B §7.19 `POST /customers` refuses `bankDetails` (B:2386-2434) |
| CU6 | Customer tax ids, payment terms, credit limit field, language, bank details | With Accounts (built) | B C-2 (B:445); V26:71 |
| CU7 | Contact persons per customer for orders, deliveries and invoices (name, role, e-mail, phone), shown on documents | Built now | Orders need an orderer and a delivery contact; person data follows the system person standard (DS-PERSON) |
| CU8 | Leads and prospects before a customer record exists | Later feature (backlog) | CRM; a quote can name a customer created by quick add meanwhile |
| CU9 | Opportunities, pipeline stages, activities, sales calls | Later feature (backlog) | CRM; ADR-022 already reads weighted open quotes and orders for forecasts (`ADR-022:260`) |
| CU10 | Customer portal: orders, deliveries, invoices, statements online | Later feature (backlog) | B leaves the portal out too (B:425-426); brings outside people in, so RULES §1 applies (§13); needs the public API platform (`design-brief-common.md` § "Features Jabran named for later scope drafts") |
| CU11 | Sales territories and areas | Later feature (backlog) | Customer group and salesperson cover the first need; a territory dimension is an ADR-021 change |
| CU12 | Marketing consent and communication preferences per contact | Later feature (backlog) | Needed only with campaigns by e-mail; the privacy law was not read (§8) |
| CU13 | Starter setups per business type (retail, wholesale or distributor, services, manufacturer, restaurant): customer groups, price levels, documents on or off | Built now | `design-brief-common.md` § "Fits every business": business type pre-fills a starter setup only, no code branches on it |
| CU14 | Walk-in or one-time customer for a counter sale before POS exists (name and, in PK, the buyer data the pack asks for), without a full customer record | Built now (with Accounts' walk-in handling) | Roadmap 5.4 names walk-in handling as a must (Jabran 2026-12-04); s.23(1)(b) asks NIC or NTN only for a manufacturer's or importer's supply to an unregistered distributor (PK-3) |

### 2.2 Pricing

Pricing is Sales' (INV §2.8; `ADR-018:98`). The item keeps the base sales price per company, currency, unit and
variant (INV §2.7), and the tax class and PK retail price as item facts (INV §2.8).

| # | Feature | Phase | Why |
|---|---|---|---|
| PR1 | Base sales price on the item (company, currency, unit, variant) | With Inventory (INV-1) | INV §2.7 |
| PR2 | Sales price lists: per company, currency, valid from-to, per item, unit and variant; one default list per currency. Lists **including VAT** only once B takes a VAT-inclusive price (ACC-SAL-PRICE-INCL); until then lists are net | Built now (VAT-inclusive lists wait for ACC-SAL-PRICE-INCL) | INV §2.8; MP-5: money is computed by the server, so Sales never back-computes a net (verdict M7) |
| PR3 | Price lists per branch or store | Built now | `design-brief-common.md` § "Features Jabran named…" ("price lists per branch/store/customer group") |
| PR4 | Price levels (customer price groups: retail, wholesale, distributor) linked to price lists | Built now | INV §2.8; Pakistani distribution sells at levels (practice, §8) |
| PR5 | Customer-specific prices (customer × item, with validity), for contract prices | Built now | INV §2.8 |
| PR6 | Quantity breaks (tiered prices) | Built now | INV §2.8 "quantity breaks" |
| PR7 | Future price changes: a new price with a start date, prepared before it applies; mass update by % or amount with rounding. A change to an **active** list is proposed by one person and confirmed by another (S25) | Built now | INV §2.8 "date-limited prices"; MP-7 (a second person where money changes); Business Central keeps price lists draft until activated (R1) |
| PR8 | Price rounding rules per list (endings such as ,90; whole kroner) | Built now | Retail lists need clean prices; cash rounding is a separate POS matter (§8) |
| PR9 | Line discounts (% or amount) and discount matrices (customer discount group × item discount group) | Built now | INV §2.8 "line, invoice and customer discounts" |
| PR10 | Order discount (whole order %, or amount spread to lines for tax) | Built now | INV §2.8; B posts discounts net per line (C-11, B:455), so the order discount is spread to lines before it reaches B |
| PR11 | Customer general discount % | Built now | INV §2.8 |
| PR12 | Offers and campaigns: a price or % off for a date range by item, category, customer group, branch or store | Built now | INV §2.8; Jabran named offers (`design-brief-common.md` § "Features Jabran named…"); decision J9 |
| PR13 | Free goods and bonus quantity ("buy 10, get 1 free"), with the tax rule per country before build | Built now (gated on the tax rule before SAL-7, §8) | Common trade scheme; tax on free goods not verified (§8); decision J9 |
| PR14 | Near-expiry offers: markdown by days to expiry per item, category or store, or a manual markdown with a reason; FEFO pick; shelf labels | Built now (rule and back office); the till part with POS | Jabran named it (`design-brief-common.md` § "Features Jabran named…"); batch and expiry from INV-9 (INV decision 14) |
| PR15 | Mix-and-match, bundles priced as a set, coupons | Later feature (backlog), with POS | Till-led; decision J9 |
| PR16 | Kits and sales bundles priced as the kit or the sum of components; selling the kit issues the components | Built now (SAL-12) | INV §3.1 I2 "With Sales" |
| PR17 | Deposit items (bottle deposit) added as a linked charge on a beverage line | Built now (SAL-12) | INV §3.1 I5 "With Sales"; the deposit schemes were not verified (§8) |
| PR18 | Price override rights: who may change a price or discount, a floor per role (largest discount %, lowest price, lowest margin); below the floor the quote or order goes to approval through the shared approval model (D-209) | Built now | INV §2.8 "price override rights under the approval-limit model"; decision J2 |
| PR19 | "Why this price" on every line: which list, level, offer or customer price won, and which discount applied | Built now | Product promise "what you see is what you sign" (D-120) |
| PR20 | Below-cost and minimum-margin warning on the line, shown only to holders of Inventory's value-read code | Built now | Cost is Inventory's and hidden by its value-read code (INV decision 18, PUR S20) |
| PR21 | PK Third Schedule goods: the line carries the printed retail price; sales tax follows the retail price, not the selling price | Built now (fields from the item; tax by the Accounts tax code) | INV §2.8, §3.9; B carries `retailPrice` on the line; STA s.2(27) (P:PK11) |
| PR22 | Price list import, export and copy | Built now | Shared import flow (PRINCIPLES 10) |
| PR23 | Price lists in foreign currency | Built now (fields); use waits for 5.9 | Multi-currency is roadmap 5.9 |
| PR24 | Freight and handling charges added by rule (below a minimum order value, per shipping method) | Built now | A charge line, not a price; uses a non-stock item |
| PR25 | Volume rebates paid after the period (rebate agreements, accrual of rebates owed) | Later feature (backlog) | Needs agreements, accruals and a credit-note run; asked by large distributors (practice, §8) |
| PR26 | Group price lists shared by the companies of a group | Later feature (backlog) | Decision J10; parties and values do not cross companies today (`ADR-018:48`) |
| PR27 | Loyalty points, cashback, gift cards and vouchers for shoppers | Later feature (backlog), with POS | Jabran named it (`design-brief-common.md` § "Features Jabran named…", loyalty row); liability accounting not verified (§8) |

### 2.3 Quotes

| # | Feature | Phase | Why |
|---|---|---|---|
| QT1 | Quotes with stock, non-stock, service and text lines; valid-until date; numbered versions | Built now | `ADR-018:29`; `App/docs/master-roadmap.md:159` |
| QT2 | Quote PDF and e-mail in the customer's language | Built now (needs 5.1, ACC-DOCOUT-TYPES and ADR-037 slice 2 `MailSender`) | Document output pipeline (roadmap 5.1); §5.7 |
| QT3 | Quote to order, whole or chosen lines | Built now | Fewest steps (UX §14) |
| QT4 | Quote approval when a price or discount is below the floor | Built now | Decision J2 |
| QT5 | Won or lost with a reason; follow-up date and reminder to the salesperson | Built now | Win rate report (RP1) |
| QT6 | Optional and alternative lines | Later feature (backlog) | Nice to have; text lines cover the first need |
| QT7 | Online acceptance by the customer (link or e-signature) | Later feature (backlog) | Needs the portal (CU10); RULES §1 applies (§13) |
| QT8 | Product configurator (CPQ, options and rules) | With Manufacturing | Needs bills of material |
| QT9 | Pro-forma invoice from a quote or order: an offer of payment terms, **marked so it can never be taken for a sales document or a tax invoice** | Built now | The Norwegian prepayment path (SO14); NO allows a sales document before delivery only for listed services (bokføringsforskriften § 5-2-6, IT-NO); PK allows "not more than one tax invoice" per supply (IT-PK1) |

### 2.4 Sales orders

| # | Feature | Phase | Why |
|---|---|---|---|
| SO1 | Sales orders with stock, non-stock, service and text lines; each stock line names its ship-from stock location (B's line takes `stockLocationId`) | Built now | `ADR-018:29`; B §7.19 line shape |
| SO2 | Order number series per company, optionally per branch | Built now | Same pattern as B's series (C-6, B:449) |
| SO3 | Order approval on exceptions only (price below floor, credit hold) | Built now | Decision J4 |
| SO4 | Credit check at entry and at release: exposure = open items + uninvoiced deliveries + open orders, plus overdue days; hold and release by a credit controller | Built now: warning in base; hold with the credit add-on | C-24 leaves blocking to Sales (B:468); open items from ACC-SAL-API step 2; decision J3 |
| SO5 | Stock reservation per order line and available-to-promise date | Built now (needs INV-4) | INV §4.6 puts the reservation model in INV-4 ("Sales orders reserve with Sales"); INV §3.4 P15 |
| SO6 | Partial deliveries, back orders and delivery schedule lines | Built now | INV §3.4 P15 |
| SO7 | Requested and promised dates per line | Built now | Late-order report (RP8) needs both |
| SO8 | Change orders with numbered versions; re-approval rules from the shared approval model | Built now | As PUR decision 7; D-209 C7; §7.2 L7 |
| SO9 | Cancel or close lines and orders with a reason; reservations released | Built now | Open orders must stay true |
| SO10 | Order confirmation PDF and e-mail | Built now (needs 5.1, ACC-DOCOUT-TYPES, `MailSender`) | Customers and auditors need what was agreed |
| SO11 | Shared dimensions on every line, copied to the invoice | Built now | `ADR-021:78`, `:85` |
| SO12 | Tax proposal per line from the item's tax class and the customer's tax profile, read from Accounts (ACC-SAL-TAX); Accounts decides the final tax at the invoice | Built now (needs ACC-SAL-TAX and PACK-INV tax classes) | One tax place (§7.2 L2); B C-12 |
| SO13 | Orders in a foreign currency | Built now (fields); use waits for 5.9 | A **go-live gate** for exporters; rates via `ExchangeRateSource` (§5.7) |
| SO14 | Prepayment before delivery, per country's rule (PACK-SAL): **NO** a sales document **with VAT** only after delivery, except the listed services; for other taxable supplies the customer is asked with a pro-forma (QT9); exempt supplies and zero-rated supplies whose zero rate is documented at issue (exports) may be invoiced in advance; **PK** a payment before delivery is the time of supply; an advance receipt invoice only for persons the Board has notified, in the notified format, otherwise the tax invoice at payment (the notification is not read, §8; roadmap 5.4 PK-ADVANCE); **SE, DK** an invoice for the prepayment (SE not for intra-EU goods). Accounts records the advance (C-42) and the final invoice deducts it | Built now | IT-NO, IT-PK2, IT-PK4, IT-SE, IT-DK; B C-42 (B:492); Sales only asks and shows status |
| SO15 | Customer's order number (BT-13) and buyer reference (BT-10) on the order, carried to the invoice | Built now (needs B-REF) | B-REF amendment (B:222-276); Peppol BIS needs BT-10 or BT-13 (P:F1); public buyers require them (§3) |
| SO16 | Copy, repeat order, order templates | Built now | Fewest steps |
| SO17 | Order import from a spreadsheet | Built now | Shared import flow |
| SO18 | Blanket orders and call-offs against a framework agreement | Later feature (backlog) | Customer-specific prices with validity (PR5) cover the price part first |
| SO19 | Drop-ship orders: the supplier delivers to our customer; linked purchase order; cost of sales from the supplier bill (L9, ACC-DROPSHIP) | Built now (SAL-11, after Purchase PUR-3) | PUR §7.2 decision 16 placed it "With Sales"; verdict M9 |
| SO20 | Special orders: buy for one sales order, through stock | Built now (SAL-11; needs INV-4 reservations) | PUR §2.3 PO23 "With Sales"; INV §4.6 |
| SO21 | Inter-company sales: a linked pair with a sister company, started from either side (L10) | Built now (SAL-11; needs PR-9) | PUR §7.2 decision 18; `ADR-018:49` |
| SO22 | Incoming Peppol orders; order response | Later feature (backlog) | No ordering duty found in the sources read (§8); the port covers orders (ADR-037:377) |
| SO23 | Project-linked orders and milestone billing | Later feature (backlog), with Projects | Project is a dimension today (ADR-021) |
| SO24 | Consignment stock at the customer's site | Later feature (backlog) | When built, an Inventory place kind (BE `inv-0-define.md` §3.7), never a Sales table or an org location |

### 2.5 Delivery and shipping (the boundary with Inventory)

Inventory owns the Delivery document and the stock move; Sales owns the commercial side (which order line, how much,
to whom, how shipped). Same shape as Purchase's receipt (PUR S23); INV-0 §3.3 says "Sales' Delivery later follows the
same shape" (verdict §5).

| # | Feature | Phase | Why |
|---|---|---|---|
| DL1 | Delivery of stock lines on Inventory's Delivery document, linked to the order line; Inventory issues stock and posts COGS | Built now | INV decision 8 (INV §4.2); `ADR-018:40`; §7.1 S4 |
| DL2 | Delivery confirmation of non-stock and service lines in sales-service, so a SALES-only company delivers services without INVENTORY | Built now | Same as PUR S23 for receipts; service firms sell services |
| DL3 | Pick list per order or per wave, pack, ship; FEFO and batch or serial pick from Inventory | Built now (pick list); waves later | INV §3.4 P8 "With Sales"; batches INV-9 |
| DL4 | Delivery note and packing slip PDF | Built now (needs 5.1, ACC-DOCOUT-TYPES) | Goods travel with a document |
| DL5 | Shipping method, carrier, tracking number, weight and parcels on the delivery; for SE, DK, FI the Intrastat data the dispatch needs (commodity code, net mass, destination country, delivery terms), captured here although TX6 is Accounts E's | Built now (fields) | Feeds freight charges (PR24), customer questions and Accounts E |
| DL6 | Carrier integration: labels, booking, tracking | Later feature (backlog) | New port when built (§5.7) |
| DL7 | Proof of delivery (signature, photo) | Later feature (backlog) | Needs mobile capture |
| DL8 | Despatch advice sent by Peppol | Later feature (backlog) | Same port as orders (ADR-037:377) |
| DL9 | Delivery reversal (wrong delivery) with a reason; once the invoice is issued in PK, its correction follows the 72-hour rule (RT11) | Built now | Inventory reverses the move (`inventory.delivery.reversed`); Sales reopens the line |
| DL10 | Delivery terms (Incoterms) on the delivery: they set where **risk and costs** pass, not ownership or the revenue date; goods in transit to the customer later, as an Inventory place kind (BE `inv-0-define.md` §3.7), never a Sales table or an org location | Built now (field); goods in transit later | P:ICC1; when revenue is recognised is ERP-Q1's (§8), as Purchase decision 20 does for goods in transit |
| DL11 | PK delivery linked to the e-Bilty the invoice must be linked to when goods are transported | Built now (field); the e-Bilty rule before SAL-4's plan | STA s.23(1) third proviso (Finance Act 2025, IT-PK1); the e-Bilty rule under s.40C not read (§8) |
| DL12 | Export documents: commercial invoice, packing list, export declaration number | Built now (fields and PDF); filing With `CustomsDeclarant` (later) | Exporters in PK and the Nordics; zero rating needs export evidence (§3) |
| DL13 | Route planning and own fleet | With Fleet and delivery (sector) | ROADMAP-P sector 6 (`PROJECT-STATE.md`, row ROADMAP-P) |

### 2.6 Invoicing (the boundary with Accounts receivables)

Sales decides **when** and **what** to invoice, inside the country's invoice-timing rule (PACK-SAL, IN15); Accounts
B makes the invoice, numbers it, checks its legal content, posts it, reports it to FBR, and document output sends it
(`ADR-018:39`; B §1). Sales stores no invoice copy.

| # | Feature | Phase | Why |
|---|---|---|---|
| IN1 | Invoice from deliveries: B invoice lines point to their source lines with a source type (Inventory Delivery line, Sales service-confirmation line, Sales order line for drop ship), with item, unit, quantity, price, discount, dimensions, PK line fields | Built now (needs ACC-SAL-API) | `ADR-018:25`; B C-47 (B:497); INV decision 8; verdict M5 |
| IN2 | Invoice from the order for services and non-stock lines. Before delivery only where the country allows (PACK-SAL): in NO a sales document with VAT before delivery only for the listed services, while exempt and documented zero-rated supplies may be invoiced in advance (bokføringsforskriften § 5-2-6) | Built now | IT-NO; service firms do not deliver stock |
| IN3 | Invoice run: collective invoicing per customer and period with a proposal a person checks; the period is bounded by the pack rule per kind of supply (NO: monthly within fifteen working days of the next month, continuous services one month after the VAT period ends, metered services up to a year; SE: collective invoices keep the 16-18 §§ deadlines, no calendar-month limit; DK: one collective invoice when the VAT falls due in the same month; intra-EU by the 15th); **off for PK supplies** (taxable and, since Finance Act 2026, exempt: re-read at the SAL-5 Define), where IN4 is the path | Built now | IT-NO, IT-SE, IT-DK, IT-EU, IT-PK1 (one invoice per supply, at the time of supply, real time) |
| IN4 | "Deliver and invoice" in one screen (the PK path for taxable supplies) | Built now | INV decision 8; IT-PK1, IT-PK3 |
| IN5 | Invoice-proposal approval in Sales by a second person, which fills `sourceApproval`; otherwise an Accounts approver approves each invoice | Built now (decided, S13) | B C-48 (B:498, §5.5), Jabran 2026-10-09 |
| IN6 | Advance invoices and deductions | With Accounts (built: C-42) | Sales asks (SO14) |
| IN7 | Numbering, legal content per country, tax, posting, PDF, e-invoice sending, FBR reporting | With Accounts (B built; document output 5.1-5.4) | B §1, §6.4; DO C-9, C-14, C-16 |
| IN8 | Delivered not invoiced: list by age, a warning on **deliveries past the legal invoice date** (never a refusal), a close row, and the month-end proposal of J6 | Built now | COGS posts at delivery (INV §4.2); PACK-SAL; decision J6 |
| IN9 | Invoice plans: installments or milestones of an order | Later feature (backlog) | With Projects or on customer ask |
| IN10 | Self-billing (the customer makes our invoice) | Later feature (backlog) | Peppol BIS Self-Billing is an approved Norwegian format (P:NO2) |
| IN11 | Reminders, late-payment interest, collection | With Accounts (ACC-REMINDERS) | B leaves "interest and reminders" out (B:425) |
| IN12 | Receipts, allocation, ageing, statement, write-off, refund | With Accounts (built) | B §7.12-§7.17, §9, §11 |
| IN13 | Recurring invoices with fixed lines on a schedule | Decision J7 (recommended With Accounts, ACC-RECURRING) | B leaves recurring invoices out (B:424) |
| IN14 | Subscription billing: plans, usage, proration, upgrades, revenue spread | Later feature: the Subscription billing sector | ROADMAP-P sector 2; revenue spread uses Accounts 4.15 |
| IN15 | Invoice-timing rule per country in the packs (latest issue date after delivery, longest collective period, invoice before delivery allowed or not, separate prepayment invoice); Sales reads it for IN2, IN3, IN8 and SO14 | With Accounts (PACK-SAL) | Verdict H1; IT-NO, IT-SE, IT-DK, IT-EU, IT-PK1-IT-PK3 |

### 2.7 Returns, exchanges and credit notes

| # | Feature | Phase | Why |
|---|---|---|---|
| RT1 | Return authorisation with a reason per line, against the invoice or delivery | Built now | `ADR-018:29` (sales return is Sales'); `design-brief-common.md` § "Features Jabran named…" |
| RT2 | Return receipt into a Returns location on Inventory's customer-return document at the original Delivery cost; a stock return line names the original Delivery line, quantity at most delivered less already returned; inspection; restock or scrap | Built now (SAL-6; the INV-0 Define reserves the contract, BE `docs/agents/inventory/inv-0-define.md` §3.8; the document and the events `inventory.sales_return.posted` and `.reversed` are built in inventory-service with SAL-6, on INV-3's documents) | INV §5; Define §3.8; this scope does not define the move |
| RT3 | Credit note from the return through B (`POST …/credit-notes` against a posted invoice, lines with the return line as `sourceLineId`). PK: a credit note to an **unregistered** buyer only with the Commissioner's prior approval, shown as a state ("awaiting approval") | Built now (needs ACC-SAL-API step 4) | `ADR-018:25`, B C-16 (B:460), B:1832; PK-RET1 |
| RT4 | Price-only credit (late discount, price correction) asked in Sales with a reason and approval; PK rules as RT3 and RT9 | Built now | Same approval as overrides (J2); B owns the credit note |
| RT5 | Restocking fee on a return | Built now | `design-brief-common.md` § "Features Jabran named…" |
| RT6 | Exchange in the back office: a return and a new sale in one step, only the difference paid or refunded, VAT on both lines | Built now (back office); the till part with POS | `design-brief-common.md` § "Features Jabran named…" |
| RT7 | Refund to bank or cash (B refund, second person), or credit kept on account; PK walk-in returns are a credit kept or refunded, with the tax effect decided by ERP-Q1 (§8) | With Accounts (built: C-39) | B:489 |
| RT8 | Refund to card or wallet, store credit as a voucher | Later feature (backlog), with POS | Needs payment terminals and voucher liability (PR27) |
| RT9 | PK credit or debit note within 180 days of the supply (extendable by the Commissioner), issued electronically and reported to FBR | With Accounts (C-45; FBR in 5.4); Sales warns before the window closes | PK-8 (STR r.22(4), r.150S(2)) |
| RT10 | Warranty, repairs, service orders | Later feature (backlog) | A service-management area of its own |
| RT11 | PK: an issued electronic invoice may be cancelled, deleted or edited only within 72 hours of its generation; after that with the Commissioner's prior approval. Sales shows the state and the time left | With Accounts (5.4, PK-CANCEL) | PK-RET2 (STGO 01 of 2026) |

### 2.8 Credit control

| # | Feature | Phase | Why |
|---|---|---|---|
| CR1 | Credit limit on the Accounts customer, read by Sales: **not set** (NULL) means no limit check; **0** means no credit (prepayment only), never unlimited | With Accounts (built) | V26:71 (nullable, `>= 0`); C-24; RULES §10 |
| CR2 | Exposure check on order entry and release (SO4) with hold and release rights | Built now | Decision J3 |
| CR3 | Overdue block: hold new orders when invoices are overdue by more than a set number of days | Built now (add-on) | Same release flow |
| CR4 | Prepayment-only customers (cash before delivery) | Built now | SO14; a customer flag in Sales' table |
| CR5 | Group exposure: one counterparty across the companies of a group | Later feature (backlog) | Customers are per company (`ADR-018:48`); needs a cross-company view with its own audit (`ADR-018:96`) |
| CR6 | Credit information from a credit agency; credit insurance | Later feature (backlog) | New port when built (§5.7) |

### 2.9 Multi-currency, inter-company, recurring billing, commissions

| # | Feature | Phase | Why |
|---|---|---|---|
| MC1 | Quotes, orders and price lists in foreign currency; the invoice in the order's currency | Built now (fields); use waits for 5.9 | Roadmap 5.9; B has currency columns, single-currency checks until 5.9 (V26:11-13, V26:382) |
| MC2 | Exchange rates from a feed | With Accounts (`ExchangeRateSource`, proposed, ADR-037:419) | Rates entered or seeded until then |
| IC1 | Inter-company sale as a linked pair (L10): started from either company; the other side drafted only where that company holds the module; one link id; VAT by the company pair; same-country pairs first | Built now (SAL-11; needs PR-9) | `ADR-018:49`; INV §4.3 S3c-1; PUR §7.2 decision 18 |
| IC2 | Cross-border inter-company sales (EU reverse charge, customs) | Later feature (backlog) | INV §3.3 S3c-1x |
| IC3 | Transfer-pricing documentation | Not planned | Legal analysis per group, outside the ERP; revisit on a customer ask |
| RB1 | Recurring invoices (fixed lines, frequency, next date, end date, price change by index or %) | Decision J7 | B:424; Dynamics 365 keeps them in receivables (R8) |
| RB2 | Subscriptions, usage, proration, plan changes, MRR reports | Later feature: Subscription billing sector | ROADMAP-P sector 2 |
| CM1 | Salesperson on customer, order and line (split between several) | Built now | Commission and report basis |
| CM2 | Commission plans: % of revenue or margin, per salesperson, item group or customer group; earned on payment (default) or on invoice, chosen per plan (J8); reversed by credit notes. A change to an active plan is proposed by one person and confirmed by another (S25) | Built now (SAL-9) | Decision J8 |
| CM3 | Commission statement per salesperson per period, approved by a second person | Built now (SAL-9) | Money; two people |
| CM4 | Commission paid to employees through Payroll | With Payroll (input not yet confirmed with the Payroll owner, §8) | Payroll owns pay and its tax |
| CM5 | Commission paid to outside agents through a supplier bill | With Accounts C | C owns bills |
| CM6 | Sales targets per salesperson, team or customer group | With Accounts budgets | ADR-022 sales plans (`ADR-022:122`, `:260`) |

### 2.10 Tax on sales lines

Accounts owns tax codes, rates, legal wording and the final tax on the invoice (B §6, B:1060-1163). Sales asks
Accounts' tax-proposal read (ACC-SAL-TAX) and never holds a rate (§7.2 L2).

| # | Feature | Phase | Why |
|---|---|---|---|
| TX1 | Tax code proposed per line from item tax class × customer tax profile (domestic, EU business, export, exempt, PK registered / unregistered / ATL status) × countries × date | Built now (needs ACC-SAL-TAX, PACK-INV tax classes) | INV decision 23 (tax class); B C-12; verdict M6 |
| TX2 | EU business sale of goods: buyer VAT number checked, zero rate with "Reverse charge" wording, transport evidence kept | Built now (SE, DK, FI; needs `BusinessRegisterLookup` with the VIES adapter) | EU-1, EU-2 (the buyer's VAT number and a correct recapitulative statement are conditions of the exemption, Art. 138(1)(b) and (1a)), EU-8 (transport evidence), SE-F1, DK-F1 |
| TX3 | Services to foreign businesses (reverse charge at the buyer) | Built now | EU-3; NO-V2 for Norway |
| TX4 | Exports outside the EU or EEA, zero-rated with export evidence | Built now | NO-V1, PK-10 |
| TX5 | EU sales list data per customer and period | With Accounts (`EU_SALES_LISTS`, Catalogue:96) | EU-4, SE-EU1, DK-EU1 |
| TX6 | Intrastat dispatches (data captured on the delivery, DL5) | With Accounts E | SE, DK, FI only (Catalogue:37-38) |
| TX7 | PK sales tax 18 %, further tax 4 % on supplies to unregistered or non-active buyers, buyer ATL status shown | Built now (proposal); rates in the pack | PK-1, PK-2; ATL check is roadmap 5.4 |
| TX8 | PK FBR line fields copied from the item: HS code, FBR unit, sale type, SRO schedule and serial, retail price | Built now | INV §3.1 I17; B §6.4 (B:1128-1163) |
| TX9 | PK expected net receivable when the customer is a withholding agent (income tax s.153, sales tax s.3(7)); the real amounts are recorded at receipt in B | Built now (display only) | PK-6, PK-7; B C-21, C-46 |
| TX10 | Domestic reverse charge on sales (SE construction and others; DK momsloven §§ 59-60 rather than § 62) | With Accounts (pack codes) | Sales only proposes the code; the rules were not read for sales (§8) |
| TX11 | PK provincial sales tax on services | With Accounts (packs) | Provincial laws not read (§8, as PUR A8) |
| TX12 | EU distance sales to consumers (OSS) | Later feature (backlog) | Outside the first market group's need; rules not read (§8) |
| TX13 | Free goods, samples and deposits: tax per country | Built now with SAL-7 / SAL-12, after the rules are read | Not verified (§8) |

### 2.11 E-invoicing and outbound documents

Document output owns PDF, e-mail and e-invoice sending for invoices and credit notes (DO, approved 2026-10-10, DO §0;
B:420). Sales gives it the data and adds no transport (PRINCIPLES 10).

| # | Feature | Phase | Why |
|---|---|---|---|
| EI1 | Invoice and credit note as EHF / Peppol BIS Billing 3.0, NemHandel OIOUBL 2.1 for DK where the receiver needs it | With Accounts (5.2) | DO C-9 (DO:200), country matrix (DO §5); NO-BL10, P:NO3, P:DK3 |
| EI2 | Sales data the e-invoice needs: BT-13 order reference, BT-10 buyer reference, delivery date and address, delivery note reference, our item numbers and the customer's | Built now | DO C-14 (DO:205) takes them from B's frozen snapshot; Sales must fill them at the source (SO15, CU3) |
| EI3 | FBR Digital Invoicing in real time with the FBR number and QR on the invoice | With Accounts (5.4) | PK-3, PK-4; DO C-16 (DO:207); B-FBR (B:277) |
| EI4 | Public-sector buyers: e-invoice required (NO, SE, DK) | With Accounts (5.2); Sales captures the buyer reference | NO-B2G, SE-B2G, DK-B2G |
| EI5 | Quote, order confirmation, delivery note, pro-forma PDFs and e-mail on the same pipeline | Built now (needs ACC-DOCOUT-TYPES) | One pipeline (PRINCIPLES 10) |
| EI6 | Outgoing Peppol order responses and despatch advice | Later feature (backlog) | SO22, DL8 |
| EI7 | EU digital reporting for intra-EU business sales (ViDA): invoice within 10 days for intra-EU supplies | Later feature (backlog), With Accounts | Applies from 2030-07-01 (EU-5) |
| EI8 | Norway, from 2028-01-01: the buyer's organisation number on every invoice to a **bookkeeping-obliged** buyer, followed by "MVA" only for a VAT-registered buyer under § 5-1-1 nr. 7 (reverse charge); the sales document is sent to the buyer, today unless agreed otherwise, from 2028-01-01 always to bookkeeping-obliged buyers; e-invoice format duty from 2027-01-01 | With Accounts (ACC-DOCOUT-TYPES; B §6.4's NO row WARN → REQUIRED) | NO-BL10, NO-2028 (bokføringsforskriften § 5-1-2, § 5-2-1 (4) as amended) |

### 2.12 Point of sale (a sales channel inside this scope)

All till features are later features, built in POS slices after the core Sales slices (ROADMAP-P). What Sales builds
now must not block them: the price engine, the tax proposal and the Delivery link are the ones POS reuses (ADR-010
§3: offline behaviour is a declared capability, ADR-010:70-77).

| # | Feature | Phase | Why |
|---|---|---|---|
| PS1 | Till sale with receipt, cash and card, returns at the till | Later feature (backlog): POS slices | ROADMAP-P |
| PS2 | Shifts, float, cash-up, daily till close and reconciliation | Later feature (backlog): POS slices | `design-brief-common.md` § "Features Jabran named…" |
| PS3 | Offline selling where the country allows it, with a local journal; PK Tier-1 never offline | Later feature (backlog): POS slices | ADR-010:70-77, :130 |
| PS4 | Norway cash-register rules: product declaration by the supplier, electronic journal in the standard format | Later feature (backlog): POS slices | NO-K1 |
| PS5 | Sweden cash-register rules: certified register, receipt offered, control unit; new technical rules from 2027-01-01 | Later feature (backlog): POS slices | SE-K1 |
| PS6 | Denmark digital sales registration for listed trades (kiosks, restaurants, cafés, bars under DKK 10 m) | Later feature (backlog): POS slices | DK-K1 |
| PS7 | Pakistan Tier-1 retail outlets integrated with FBR in real time, FBR number and QR on the receipt | Later feature (backlog): POS slices | PK-5, PK-4; who reports a till sale is in §8 (was S10) |
| PS8 | Restaurant mode: tables, kitchen orders, recipes that deduct ingredients | Later feature (backlog) | ROADMAP-P |
| PS9 | Hardware: receipt printers, scanners, drawers, payment terminals | Later feature (backlog) | New ports (§5.7) |
| PS10 | Loyalty, cashback, gift cards, vouchers (PR27) | Later feature (backlog) | `design-brief-common.md` § "Features Jabran named…" |
| PS11 | Daily totals from an outside till into Accounts | With Accounts (integration posting API, roadmap 5.13b) | `ADR-021:174` |

### 2.13 Reports

| # | Feature | Phase | Why |
|---|---|---|---|
| RP1 | Open quotes, win and loss with reasons | Built now | QT5 |
| RP2 | Open orders and order backlog by promised date | Built now | SO7 |
| RP3 | Delivered not invoiced, by age, with deliveries past the legal invoice date marked | Built now | IN8; close row |
| RP4 | Sales by customer, item, category, salesperson, branch and dimension (from posted invoices and credit notes) | Built now | Fact tables at line grain (ADR-023) |
| RP5 | Gross margin by item, customer and salesperson (with COGS); shown only with the value-read code | Built now | INV §3.6 R8 needs Sales facts plus COGS |
| RP6 | Price and discount overrides and passes inside the floor, with who approved | Built now | J2; D-209 C6 (what passed without approval is visible) |
| RP7 | Credit holds, releases and exposure | Built now | J3 |
| RP8 | Fill rate, back orders, on-time delivery | Built now | SO6, SO7 |
| RP9 | Commission statement | Built now (SAL-9) | CM3 |
| RP10 | Price list and offer report (current and future prices) | Built now | PR7 |
| RP11 | Returns by reason, item and customer | Built now | RT1 |
| RP12 | Sales against budget and target | With Accounts budgets and reporting | `ADR-022:152`, `:260` |
| RP13 | Customer ageing and statement | With Accounts (built) | B §11 |
| RP14 | EU sales list, Intrastat, PK Annex-C | With Accounts E | TX5, TX6; Annex-C "auto-filled from the electronic invoices" (STR r.150R(5), PK-4) |
| RP15 | Separation-of-duties conflicts in Sales | Built now | LG3 |

### 2.14 Integrations and compliance

| # | Feature | Phase | Why |
|---|---|---|---|
| IX1 | Spreadsheet import of customer sales data, price lists and orders, with refusals per row | Built now | Shared import flow (PRINCIPLES 10) |
| IX2 | Webshop and marketplace orders in, stock and prices out | Later feature (backlog) | Through the public API platform (`design-brief-common.md` § "Features Jabran named…", public API row) |
| IX3 | Audit trail with before and after on every Sales document and price | Built now (every slice) | Mastery and precision; auditors |
| IX4 | Retention per country from the packs' one table | Built now (cross-cutting) | P:NO5, P:SE3, P:DK2, P:PK15; PUR IX11 |
| IX5 | Personal data of consumer customers: retention versus erasure requests | Built now (follows the system rule) | The privacy rules were not read for Sales (§8) |
| IX6 | Public API for orders and prices | Later feature (backlog) | Public API platform ADR first |

### 2.15 Large multi-company

| # | Feature | Phase | Why |
|---|---|---|---|
| LG1 | Rights per branch and store (`POINT_OF_SALE` is branch-scoped) | Built now | V41:123 |
| LG2 | Volumes: keyset lists, stored totals, search | Built now | ADR-024 D3 (`WS/docs/drafts/ADR-024-data-at-scale.md` § D3) |
| LG3 | Separation of duties enforced in the backend: price override approver ≠ salesperson; credit releaser ≠ salesperson; invoice-proposal approver ≠ its preparer; return approver ≠ requester; the confirmer of a floor, hold setting, commission plan or active price list ≠ its proposer | Built now | `standard-roles.md:49-53` rule 7; D-209 C5; §7.2 L8 |
| LG4 | Approval limits per branch or cost centre | Later feature (backlog) | Approval limits are per company today (AL, as PUR LG3) |
| LG5 | A central sales company selling for group companies (agent or commissionaire) | Not planned | Each company sells in its own books (RULES §7); revisit on a customer ask |
| LG6 | One customer shared by several companies | Not planned | `ADR-018:48` ("No sharing of parties across companies"); CR5 covers group exposure later |
| LG7 | Group price lists | Later feature (backlog) | Decision J10 |

### 2.16 Cross-module map

| Feature | Owner | Sales provides | Depends on | Phase |
|---|---|---|---|---|
| Customer record, tax ids, terms, credit limit, bank | Accounts B | Quick add (CU5); extension rows | ACC-SAL-API step 1 | Built (B); service API not built |
| Invoice, credit note, numbering, legal content, posting | Accounts B | Invoice proposals; lines with typed source links, references, dimensions, `sourceApproval` | ACC-SAL-API, ACC-SOURCE-APPROVAL, B-REF | Built now |
| Invoice-timing rule per country | Accounts packs | Reads it | PACK-SAL | Built now |
| Tax proposal | Accounts (`TaxCalculator`) | Asks per line | ACC-SAL-TAX, PACK-INV | Built now |
| VAT-inclusive prices on documents | Accounts B | Price list flag | ACC-SAL-PRICE-INCL | Built now |
| Receipts, withholding, advances, refunds, write-offs, ageing | Accounts B | Advance request (SO14), expected net (TX9) | Built | Built |
| PDF, e-mail, e-invoice, FBR DI | Document output (Accounts 5.1-5.4) | Snapshot data at the source; other document types | ACC-DOCOUT-TYPES; ADR-037 slice 2 | With Accounts |
| Reminders and late-payment interest | Accounts | — | ACC-REMINDERS | With Accounts |
| Recurring invoices | Accounts B (if J7 = A) | — | ACC-RECURRING | Decision J7 |
| Item master, base price, cost, tax class, PK fields | Inventory | Reads them | INV-1 | With Inventory |
| Delivery document, stock issue, COGS, returns location | Inventory | Order line link, customer, ship-to | INV-3, INV-9 | Built now |
| Reservations and available-to-promise | Inventory (INV-4) | Reserve and release per order line | INV-4 | Built now (SAL-3) |
| Customer-return document and its events | Inventory (contract reserved in the INV-0 Define, BE `inv-0-define.md` §3.8; built with SAL-6) | Return line, original Delivery line | INV-3 | Built now (SAL-6) |
| Kits explode, deposit lines | Sales with Inventory | Kit line on the order | INV I2, I5 | Built now (SAL-12) |
| Drop ship, special orders, inter-company purchase side | Purchase | Linked sales order | PUR-3; PR-9 | Built now (SAL-11) |
| Drop-ship cost of sales | Accounts C (bill line to cost of sales) | Sales order line as source | ACC-DROPSHIP | Built now (SAL-11) |
| Budgets and sales targets | Accounts budgets (ADR-022) | Weighted open quotes and orders | ADR-022 stage 1 | With Accounts |
| Commission payment | Payroll; Accounts C for agents | Approved commission statement | Payroll input (§8); C bill | With Payroll / C |
| Revenue spread for subscriptions | Accounts 4.15 | — | Roadmap 4.15 | With the sector |
| EU sales list, Intrastat, Annex-C, VAT returns | Accounts E | Invoice and delivery data | E | With Accounts E |
| Approval kinds, policies, stand-ins, owner flag | AL-SHARED (D-209 item 3b), user-service | Kinds `SALES_PRICE_OVERRIDE`, `SALES_CREDIT_RELEASE`, `SALES_INVOICE_PROPOSAL`, `SALES_RETURN`, `SALES_COMMISSION`; none auto-passes; first round the Standard two-person rule only, bands an add-on; feature `SALES.SALES_APPROVAL_LIMITS` | AL-SHARED (not built) | Built now (SAL-0) |
| Fact tables for reports | Reporting service (ADR-023) | Order, delivery and price facts | ADR-023 level 2 | Built now (facts) |
| Till, fiscal units, cash-register law | Sales POS slices | — | POS slices | Later |
| Public API, webshops | Platform (ROADMAP-P) | Order and price endpoints | Platform ADR | Later |

### 2.17 Count

Counted by script over the rows of §2.1 to §2.15 (one row = one feature id).

| Phase | Count |
|---|---|
| Built now (incl. "built now (fields)" and "built now (decided)") | 114 |
| Later feature (backlog) | 44 |
| With another module | 29 |
| Not planned | 3 |
| Decision J7 (IN13, RB1; placed by Jabran's answer) | 2 |
| **Total** | **192** (round 1: 189; added CU14, IN15, RT11) |

Built now by group: CU 8, PR 22, QT 6, SO 20, DL 9, IN 6, RT 6, CR 3, MC 1, IC 1, CM 3, TX 8, EI 2, RP 12, IX 4, LG 3.

## 3. Payments, tax, reconciliation, reports and automation per feature and country

Answers the common brief's five questions (`design-brief-common.md` § "Not only an ERP"). **Payments** are always
made and recorded by Accounts people in B; Sales only asks and shows status. Law and tax cells cite §12 by id; what
no official source confirmed is in §8. Rates live in the packs, never in Sales.

| # | Country | Payments | Tax / statutory | Reconciliation | Report | Automation |
|---|---|---|---|---|---|---|
| PR2-PR12 | All | None | Prices per list net (VAT-inclusive lists with ACC-SAL-PRICE-INCL); the invoice shows net, VAT per rate and total (B §6.4) | Invoice price vs order price vs list ("why this price", PR19) | RP6, RP10 | Price found by the company's search mode (L11) |
| PR21 | PK | None | Third Schedule goods: tax on the printed retail price, not the selling price (INV §2.8, §3.9; P:PK11) | Invoice tax vs retail price × quantity | Items without a retail price (INV R15) | Retail price copied from the item |
| SO12, TX1 | NO | None | 25 % general, 15 % food, 12 % passenger transport and others (NO-R, 2026 rates); goods out of Norway zero-rated (NO-V1); remote services to foreign recipients zero-rated (NO-V2); no EU sales list (EEA, Catalogue:37-38) | Order tax vs invoice tax (information) | — | Code from ACC-SAL-TAX |
| SO12, TX1-TX3 | SE | None | 25 %, 12 %, 6 %; food 6 % from 2026-04-01 until 2028-01-01 (SE-R); EU business goods exempt with "omvänd betalningsskyldighet" when the buyer pays (SE-F1, EU-1, EU-2); EC sales list by the 25th (SE-EU1) | EU sales on the VAT return vs EC sales list (Accounts E) | EU sales per customer | VAT number checked through `BusinessRegisterLookup` (VIES) before a zero-rated EU line |
| SO12, TX1-TX3 | DK | None | 25 % (DK-R); invoice content § 58; "omvendt betalingspligt" or "reverse charge" for **intra-EU** supplies (§ 62, DK-F1); "EU-salg uden moms" monthly by the 25th (DK-EU1) | As SE | As SE | As SE |
| SO12, TX1 | FI, IS | None | Pack rows only; FI 25.5 %, reduced 13.5 % from 2026-01-01, IS 24 % (rates seen by the verdict, not law, §8) | As NO | — | As NO |
| SO12, TX7-TX8 | PK | None | 18 % (PK-1); further tax 4 % to unregistered or non-active buyers (PK-2); invoice content s.23(1), Urdu or English, the FBR invoice number "from the time as notified by the Board" (PK-3); exports zero-rated (PK-10) | Annex-C auto-filled from the electronic invoices (PK-4, r.150R(5)) vs posted invoices | Lines missing HS, unit or SRO data | FBR line fields from the item (TX8) |
| TX9 | PK | Customer withholds at payment; Accounts records it at receipt (B C-21, C-46) | Income tax s.153 from the gross incl. sales tax; minimum tax except for a company that manufactures the goods or a listed company (s.153(3) proviso, PK-7); sales tax withheld by the buyer as agent, e.g. 1/5 from an active taxpayer, and the seller files "taking due credit" of it (PK-6) | Withheld amounts vs certificates (Accounts E / H-PK) | Expected vs actual withholding per customer | Expected net receivable on the order and invoice from the customer's agent status |
| IN1-IN4, IN15 | NO | Customer pays the invoice in B | Sales document "snarest mulig og senest en måned etter levering" (§ 5-2-2); monthly invoicing within fifteen working days of the next month (§ 5-2-3); continuous services one month after the VAT period ends (§ 5-2-4); metered services up to one year (§ 5-2-5); a sales document **with VAT** before delivery only for the listed services, exempt and documented zero-rated supplies may be invoiced in advance (§ 5-2-6) (IT-NO) | Delivered = invoiced + delivered not invoiced, per order line | RP3 with deliveries past the date for their kind of supply marked | Invoice run bounded by the pack rule |
| IN1-IN4, IN15 | SE | As NO | No general deadline; construction by the end of the second month (16 §); intra-EU goods and the listed services by the 15th of the next month (17-18 §§); collective invoices allowed keeping those deadlines, no calendar-month limit (19 §); an invoice for prepayments, not for intra-EU goods (14 §) (IT-SE) | As NO | As NO | As NO |
| IN1-IN4, IN15 | DK | As NO | An invoice for every supply and a separate invoice for a prepayment (§ 52 a); intra-EU supplies by the 15th of the next month (§ 52 b); a collective invoice when the VAT falls due in the same month (momsbekendtgørelsen § 58 stk. 6) (IT-DK) | As NO | As NO | As NO |
| IN1-IN4, IN15 | PK | As NO | A tax invoice "at the time of supply", "not more than one tax invoice" per supply (IT-PK1); time of supply = delivery or payment, whichever is earlier (IT-PK2); real-time electronic invoice for every taxable supply (IT-PK3). So no collective invoicing of taxable supplies (IN3 off) | Posted invoices vs FBR accepted | Deliveries without an invoice the same day | Deliver and invoice in one step (IN4) |
| IN8 | All | None | Revenue for delivered goods in the right period: ERP-Q1's (IFRS 15 not read, §8) | Delivered not invoiced at period end vs the J6 proposal | RP3 | Proposal per J6 |
| EI1, EI2 | NO | None | E-invoice format duty for sales to bookkeeping-obliged buyers from 2027-01-01, EHF / Peppol BIS Billing and Self-Billing 3.0, other formats by agreement until 2029-12-31; buyer's org number from 2028-01-01 (NO-BL10, P:NO2, P:NO3) | Sent vs posted invoices (DO) | Delivery status per invoice (DO) | Sent at approval by DO |
| EI1, EI4 | NO (public buyers) | None | Public buyers require e-invoices in their contracts (NO-B2G) | As NO | As NO | As NO |
| EI1, EI4 | SE | None | Public buyers: e-invoices following the European standard, unless the parties agree another (SE-B2G; EU-7); B2B voluntary (SE-B2B) | As NO | As NO | As NO |
| EI1, EI4 | DK | None | Invoices to public authorities must be received electronically (DK-B2G); NemHandel OIOUBL 2.1 (P:DK3; OIOUBL 3.0 cancelled) | As NO | As NO | As NO |
| EI3 | PK | None | FBR invoice number from the integrated system and the QR code from it (STR r.150R(4)(e), PK-4); real-time issue (r.150S(1), IT-PK3); s.23(3) electronic invoices (P:PK9) | Posted invoices vs FBR accepted (B fiscal status) | Invoices not accepted by FBR | Sent at approval by DO (backlog decision of 2026-11-05) |
| EI7 | SE, DK, FI | None | ViDA digital reporting for intra-EU business supplies, invoice within 10 days, from 2030-07-01 (EU-5) | — | — | Later |
| RT3, RT4 | NO | Refund in B | A credit note that reverses the original sales document (NO-K2) | Credit notes vs return receipts | RP11 | Credit note drafted from the return |
| RT3, RT4 | SE, DK, FI | As NO | A document amending an invoice and referring to it is treated as an invoice (EU-6) | As NO | As NO | As NO |
| RT3, RT4, RT9, RT11, DL9 | PK | As NO | Credit or debit note within 180 days of the supply, extendable by the Commissioner, issued electronically (PK-8); a credit note to an **unregistered** buyer only with the Commissioner's prior approval (PK-RET1); an issued e-invoice cancelled or edited only within 72 hours, after that with prior approval (PK-RET2); B C-45 window | Credit notes vs FBR | Returns near the 180-day limit; invoices near the 72-hour limit; credits awaiting the Commissioner | Warn before each window closes |
| SO13, MC1 | All | Customer pays in the invoice currency | VAT also shown in local currency (B §6.4: SE "VAT also in SEK", DK "in DKK") | Realised FX at allocation (B, 5.9) | Orders by currency | Rate from `ExchangeRateSource` when built |
| IC1 | All | Settlement between the two companies (Accounts D, later netting) | VAT by the company pair as INV decision 13; cross-border later (IC2) | A's receivable for B = B's payable for A, per link id (INV §3.9 S3c-1 row) | Inter-company sales | Other side drafted, a person there confirms |
| SO19 | All | Customer pays our invoice; we pay the supplier's bill | Our invoice as any sale; the supplier's bill as any purchase | Drop-ship sale vs supplier bill per sales order line | Drop-ship margin | Bill line to cost of sales (ACC-DROPSHIP) |
| CM2-CM5 | All | Employees through Payroll; agents through a C bill | Commission is pay (Payroll's tax) or a supplier service (C's tax) | Commission statement vs payroll input or bill | RP9 | Statement computed per period; a second person approves |
| PS4-PS7 | NO, SE, DK, PK | Till payments | NO-K1, SE-K1, DK-K1, PK-5 | Till close vs bank and cash | Till reports | Later (POS slices) |
| IX4 | All | None | Retention: NO vouchers 5 years after the year end (P:NO5, changes 2027-01-01); SE 7 years (P:SE3); DK 5 years (P:DK2); PK 6 years (P:PK15; r.150S(1)) | — | — | Purge only through ADR-020 jobs |
| All others: CU1-CU14, PR1, PR13-PR20, PR22-PR27, QT1-QT9, SO1-SO11, SO15-SO18, SO20-SO24, DL1-DL8, DL10-DL13, IN5-IN7, IN9-IN14, RT1, RT2, RT5-RT8, RT10, CR1-CR6, MC2, IC2, IC3, RB1, RB2, CM1, CM6, TX4-TX6, TX10-TX13, EI5, EI6, EI8, PS1-PS3, PS8-PS11, RP1-RP15, IX1-IX3, IX5, IX6, LG1-LG7 | All | None beyond the invoice and payment in B | None beyond the rows above | Covered by the rows above where they post | Their own report rows (§2.13) | None built now beyond the rows above |

## 4. Large multi-company needs

- **One order belongs to one company.** Books belong to companies (RULES §7); customers are per company
  (`ADR-018:46-48`). An order never has lines for two companies (S6).
- **Selling across the group**, three cases:
  1. **Inter-company sale** (IC1, the one rule is §7.2 L10): a linked pair found only by `linkedCompanyId` (PR-9,
     `BE/docs/api/accounts-f-design.md:47`, not built), never by company type or billing mode. It may start from
     either side, the buyer's purchase order (Purchase decision 18) or the seller's sales order; the other company's
     document is drafted only where that company holds the module (RULES §3) and a person there confirms it. Each
     company posts its own documents (`ADR-018:49`; RULES §7: no company reaches another's ledger). A franchise
     holds its own agreement (RULES §8), so a pair with a franchise needs both companies to opt in. Same-country pairs
     first; cross-border later (IC2).
  2. **Group price lists** (PR26, LG7): prices are values; the INV-0 ADR-036 outline lets only item master data and
     categories cross (PUR §4). So this needs its own ADR-036 section, like group purchase agreements (PUR decision
     10). Decision J10; until then a person who is a member of both companies copies lists by import (IX1).
  3. **One customer for several companies**: not planned (LG6); group exposure is a later report (CR5).
- **Branch and store**: `POINT_OF_SALE` is branch-scoped (V41:123); price lists may be per branch or store (PR3);
  rights per branch for delivery and till slices.
- **Volumes (assumed large tenant, to confirm):** 30 companies (the ADR-023 D14 tenant, as INV §7 and PUR §4),
  100,000 customers, 2 million order lines, 2 million delivery lines and 3 million invoice lines a year, 5 million
  price rows (lists × levels × customers × units). Consequences: price lookup by index on (company, list, item, unit,
  valid-from) with a resolved-price record per order line; keyset lists and stored totals (ADR-024); invoice runs in
  pages through B's idempotent service API (one key per invoice proposal, `ADR-018:65`); fact tables at line grain
  for reports (ADR-023).
- **Rights.** Salespeople see prices, not costs; margin and below-cost warnings need Inventory's value-read code
  (INV decision 18; PR20). Price lists are edited by holders of a price-maintain code; a change to an active list is
  confirmed by a second person and takes effect only from its start date (PR7, S25) and is audited (IX3).
- **Separation of duties** (LG3): enforced in the backend for the pairs of §7.2 L8, warn or refuse per company,
  with the conflicts report RP15 always on.
- **Starter setups** per business type (CU13): retail (store list, POS later), wholesale or distributor (price
  levels, credit check, collective invoicing where the country allows), services (no delivery, invoice from order),
  manufacturer (quotes, kits), restaurant (POS later). Nothing branches on the type.

## 5. Links to Accounts, Inventory, Purchase and budgets

### 5.1 Who posts what, and when

Sales posts **no journal** of its own (`ADR-018:39-40`). The postings that follow a sale:

| Event | Posted by | Journal |
|---|---|---|
| Delivery of stock lines (Inventory's Delivery) | Inventory | DR COGS / CR INVENTORY at FIFO or average cost, with the line's dimensions (INV §4.2) |
| Invoice approved | Accounts B | DR `AR_CONTROL` / CR revenue (net of line discounts, C-11) / CR output tax per code (C-13, B:457) |
| Advance receipt and deduction | Accounts B | C-42 (B:492) |
| Customer return received | Inventory, on its own customer-return document, before the credit note exists | Reverses COGS at the original cost into the Returns location; the move and its event are the new-Mac lead's (INV-0 Define, L-528 M4) |
| Credit note | Accounts B | Reverse of the invoice lines it credits (C-16) |
| Drop-ship supplier bill | Accounts C | Bill line to cost of sales with the sales order line's dimensions (ACC-DROPSHIP, L9) |
| Delivered not invoiced at month end | Accounts (a person posts the proposal) | Per J6 |
| Commission statement | Payroll (employees) or C (agents) | Payroll's own posting; C bill |

### 5.2 Changes other modules must make

**Accounts:** every Accounts change Sales needs is a row in the one shared list, ACC-PRE (`docs/drafts/accounts-roadmap.md`
§ "Accounts prerequisites for Purchasing, Inventory and Sales"), with size, risk and owner: ACC-SAL-API (B §7.19 in
four steps, invoice proposals as the header source, typed line sources, the rejected event), ACC-SOURCE-APPROVAL
(Sales side, B C-48), B-REF, ACC-SAL-TAX, ACC-SAL-PRICE-INCL, PACK-SAL (invoice timing), ACC-DROPSHIP,
ACC-DOCOUT-TYPES, ACC-REMINDERS, ACC-RECURRING (if J7 = A), and the shared rows PACK-INV (tax classes),
ACC-STOCK-LINES (invoice line → Delivery link) and AL-SHARED. This scope keeps no list of its own.

**Outside Accounts:**

| Change | Owner | Why |
|---|---|---|
| ADR-018:29 wording: stock lines are delivered on Inventory's Delivery; Sales owns the order, the commercial delivery and the return | Lead (INV-0e single ADR-018 amendment) | §7.2 L1 |
| Customer-return document and the events `inventory.sales_return.posted` and `.reversed`, built in inventory-service with SAL-6 on INV-3's documents (money, two seats) | Inventory (contract reserved in BE `inv-0-define.md` §3.8) | RT2 |
| Reservation model with reserve and release per order line | Inventory INV-4 | SO5, SO20 |
| Kit Delivery group: one kit invoice line invoiced through its component Delivery lines | Inventory, with SAL-12 | PR16, §6.2 invariants |
| Goods on the way to the customer and consignment stock, when built, as Inventory place kinds | Inventory (BE `inv-0-define.md` §3.7) | DL10, SO24 |
| Drop-ship cost posting (ACC-DROPSHIP) and the inter-company rule (L10) written under Purchase decisions 16 and 18 (text in §10) | Purchase scope owner (lead) | One rule in both scopes (verdict M9, M8; re-check F11) |
| ADR-037 slices with owners: `MailSender` (slice 2), `BusinessRegisterLookup` with the VIES adapter; FBR STRN/ATL as an adapter (also asked by Purchase) | ADR-037 owner | §5.7 |
| A gate row beside INV-G1 in BE `docs/operations/hosting-and-go-live-requirements.md` naming SALES | Lead | J1b (M11) |

### 5.3 Dimensions (ADR-021)

Order and delivery lines carry the shared dimensions from the first slice (`ADR-021:78`); defaults from customer,
item, branch and salesperson; copied to the invoice line unchanged (`ADR-021:85`); events carry ids, never names
(`ADR-021:163`).

### 5.4 Budgets (ADR-022)

Revenue is reported, not blocked (`ADR-022:260`). Sales gives weighted open quotes and orders as forecast input
(Q7, `ADR-022:260`) and quantity × price sales plans read sales facts (`ADR-022:122`). No Sales check point.

### 5.5 Inventory

Every "With Sales" row of the Inventory scope is placed in §9.1. Reservations and ATP need INV-4 (SO5, SO20); pick
(DL3), kits (PR16), deposits (PR17), near-expiry offers (PR14), returns through the customer-return move (RT2, owned by
the INV-0 Define), exchange (RT6), negative-stock rules per store (INV decision 11, used by POS later).

### 5.6 Purchase

Drop ship (SO19), special orders (SO20) and the inter-company pair (SO21, IC1) were placed "With Sales" by the decided
Purchase scope (PUR §7.2 decisions 16, 18). Sales builds its side in SAL-11, after PUR-3. The inter-company rule is
stated once, in §7.2 L10, and matches decision 18 (either side may start). The drop-ship cost owner is ACC-DROPSHIP
(L9), to be written into decision 16 too.

### 5.7 Connectors (PRINCIPLES 9, ADR-037)

Every outside service Sales touches sits behind an ADR-037 port (accepted 2026-12-16; D8 ports ADR-037:369-403; D8b
inventory :405-430). Default adapter: the official direct route; no vendor assumed (L-442). **ADR-037 is design: none
of these ports exists in code today** except `FiscalProvider` (Noop only) (verdict §1). Sales adds **no** port in its
built-now slices.

| Sales feature | Port (ADR-037) | Status today | Built by, before | Default adapter (direct) |
|---|---|---|---|---|
| Tax proposal (SO12, TX1) | `TaxCalculator` (internal port, ADR-037 D8 "Partly") | Design; Accounts tax codes only | ACC-SAL-TAX, Accounts lead, before SAL-3 | Accounts' own rules from the packs |
| Quote, order, delivery note e-mail (QT2, SO10, DL4) | `MailSender` (ADR-037:384) | Design, not built | ADR-037 slice 2 (D10), before SAL-2's e-mail | `SMTP` (local test mailbox first) |
| VAT-number and register checks (CU5, TX2) | `BusinessRegisterLookup` (ADR-037:387) | Design, not built | ADR-037 owner, VIES adapter before a zero-rated EU line (SAL-3 for SE, DK, FI) | VIES, Brreg, Bolagsverket, CVR |
| E-invoice out (EI1, EI4) | `EInvoiceFormat`, `EInvoiceTransport` (ADR-037:377-378) | Design (in DO contract) | Accounts 5.2 | Own Peppol access point; NemHandel for DK |
| FBR DI (EI3) | `FiscalDocumentReporter` (was `FiscalProvider`, ADR-037:379) | Built, Noop only | Accounts 5.4 | `FBR_DI` via PRAL |
| Till fiscal units (PS4-PS7) | `PosFiscalUnit` (ADR-037:388) | Design | POS slices | Per country |
| Exchange rates (SO13, MC1) | `ExchangeRateSource` (proposed, ADR-037:419) | Design | When a feed is chosen | Entered or seeded until then |
| EU sales list, VAT returns (TX5) | `TaxReturnFiler` (ADR-037:380) | Design | Accounts E | Per authority |
| Intrastat dispatches (TX6) | `TradeStatisticsReporter` (ADR-037:389) | Design | Accounts E | SE, DK, FI |
| Export declarations (DL12) | `CustomsDeclarant` (ADR-037:389) | Design | Later | Per customs authority |
| Carriers (DL6), payment terminals (PS9), credit agencies (CR6), webshops (IX2) | New ports when built; ADR-037 amendment then | — | Later features | Direct route first |
| PDFs (QT2, DL4, QT9), spreadsheets (IX1) | Our library interfaces (PRINCIPLES 9 "libraries too") | Document output's PDF path; the shared import flow | — | One path, not a Sales copy |

## 6. Dependencies and slice order

### 6.1 Before the first Sales slice

Accounts rows are named in ACC-PRE, not repeated here; this table gives the slice each one gates.

| Needed | Source | For |
|---|---|---|
| Inventory INV-0 to INV-3 merged (items, stock ledger, Delivery document); INV-4 (reservations) before SAL-3; INV-9 for batches | INV §9.2; INV §4.6; INV-0 §4 | DL1, DL3, SO5, SO20 |
| The customer-return contract reserved in the INV-0 Define; the document built with SAL-6 | BE `inv-0-define.md` §3.8 | RT2 (SAL-6) |
| ACC-SAL-API step 1 (customers) | ACC-PRE | SAL-1 |
| ACC-SAL-TAX and PACK-INV tax classes | ACC-PRE | SAL-3 |
| ACC-SAL-API step 2 (open items) | ACC-PRE | SAL-3 (credit check) |
| ACC-SAL-API step 3, ACC-SOURCE-APPROVAL (Sales side), B-REF, PACK-SAL, ACC-STOCK-LINES | ACC-PRE | SAL-5 |
| ACC-SAL-API step 4 | ACC-PRE | SAL-6 |
| ACC-SAL-PRICE-INCL | ACC-PRE | VAT-inclusive price lists (SAL-1 or later) |
| ACC-DROPSHIP | ACC-PRE | SAL-11 |
| ACC-DOCOUT-TYPES with document output 5.1; ADR-037 slice 2 `MailSender` | ACC-PRE; roadmap 5.1; ADR-037 D10 | QT2, SO10, DL4, QT9 |
| `BusinessRegisterLookup` with the VIES adapter | ADR-037 D8 | Zero-rated EU lines (SAL-3, SE, DK, FI) |
| AL-SHARED (D-209) with the `SALES_*` kinds registered with the owner flag | ACC-PRE § AL-SHARED | SAL-0 |
| ADR-018 wording for the Delivery (L1) in INV-0e's single amendment | `ADR-018:29` | DL1 |
| E-invoice send 5.2 (NO first) and FBR DI 5.4 | Roadmap 5.2, 5.4 | EI1, EI3 (a Norway and Pakistan go-live gate, not a build gate) |
| Multi-currency 5.9 | Roadmap 5.9 | SO13, MC1, PR23 (go-live gate for exporters) |
| Posting core 5.13a (Inventory needs it anyway; INV-0 J2) | INV-0 §5 (J2) | COGS from deliveries |
| ADR-019 relay consumers for `accounts.sales_invoice.posted`, `.fiscal_changed`, `.rejected`, `accounts.credit_note.posted` | `ADR-018:76-77`; `AccountsDomainEventWriter.kt:30-33` | Invoiced status, FBR status, refusals |
| `linkedCompanyId` (PR-9) | `accounts-f-design.md:47` | IC1, SO21 only |
| Catalogue changes of L3 and J1b's flip at SAL-2 | Catalogue:190-197 | SAL-0, SAL-2 |
| Purchase PUR-3 merged | PUR §6.2 | SAL-11 only |

### 6.2 Slices

| Slice | Holds | Risk |
|---|---|---|
| SAL-0 | Contract: sales-service, permission manifest and defaults, roles (Sales Manager, Salesperson), events, reporting facts, entitlement mapping, approval kinds on AL-SHARED with the owner flag (none opts in to auto-pass, S25), the internal order-link API for Inventory's Delivery (S14), separation-of-duties rules (LG3); the ACC-PRE rows agreed with the Accounts lead; this scope's decisions applied. From here on, in every slice's definition of done: audit trail (IX3), retention (IX4), keyset lists and stored totals (LG2) | **security** |
| SAL-1 | Customer sales data, delivery addresses, contacts, customer groups, customer item numbers, quick add, walk-in customer, starter setups (CU1-CU5, CU7, CU13, CU14); base price list per currency with validity, rounding, import, two-person change of an active list (PR2, PR7, PR8, PR22) | **security** (CU5 creates customers in Accounts) |
| SAL-2 | Quotes with versions, PDF, to order, won/lost, pro-forma (QT1-QT5, QT9); `SALES` flips to implemented here if J1b = yes | normal |
| SAL-3 | Orders with versions, approval on exceptions, credit check and hold, reservations and ATP, schedules, prepayment request per country, references, copy and import, tax proposal (SO1-SO17, CR2-CR4, TX1-TX3, TX7-TX9) | **money** (credit), security (approvals) |
| SAL-4 | Deliveries on Inventory's Delivery with the order-link check; service delivery confirmation; pick list; delivery note; shipping and Intrastat fields; reversal; PK e-Bilty field; export fields (DL1-DL5, DL9-DL12) | **money**, security (cross-service check) |
| SAL-5 | Invoicing through B: invoice proposals from deliveries and orders, invoice run within PACK-SAL, deliver-and-invoice, invoice-proposal approval filling `sourceApproval`, invoiced status from events, deliveries past the legal date (IN1-IN5, IN8 warning) | **money**, statutory |
| SAL-6 | Returns, credit notes, price-only credits, restocking fee, back-office exchange, PK states (RT1-RT6, RT9 and RT11 warnings, RT3 PK approval state) | **money**, statutory |
| SAL-7 | Pricing add-on: price levels, branch/store lists, customer prices, quantity breaks, discount matrices, order and customer discounts, offers, free goods (after TX13), near-expiry rules, override floors with approval, "why this price", margin warning (PR3-PR6, PR9-PR14, PR18-PR20) | **money** (prices), security (override rights) |
| SAL-8 | Period end: delivered not invoiced list, the J6 proposal, close row (IN8, RP3). **Condition:** ERP-Q1 has confirmed the revenue date per country first (§8) | **money**, statutory |
| SAL-9 | Commissions: plans (two-person change), statements, approval, hand-off to Payroll and C (CM1-CM3) | **money** |
| SAL-10 | Reports (RP1, RP2, RP4-RP8, RP10, RP11, RP15); prices and margins left out by the backend for people without the read codes | **security** |
| SAL-11 | Drop ship with ACC-DROPSHIP, special orders, inter-company pairs (SO19-SO21, IC1) | **money**, security (crosses companies) |
| SAL-12 | Kits and deposit items (PR16, PR17, TX13 rules first) | money |
| POS slices (later) | PS1-PS10, PR15, PR27, RT8 | **money**, statutory, security |
| Later features (backlog) | CRM, portal, blanket orders, Peppol orders and despatch advice, carriers, proof of delivery, rebates, group price lists, invoice plans, self-billing, credit agencies, warranty, webshops, OSS, ViDA | — |
| With other modules | Accounts (ACC-PRE rows, e-invoicing, FBR, EU lists, budgets), Payroll (commission pay), Inventory (items, Delivery, reservations, customer-return move), Purchase (drop ship side), Manufacturing (CPQ), Projects (milestones), Fleet (routes) | — |

Order: SAL-0 → SAL-1 → SAL-2 → SAL-3 → SAL-4 → SAL-5 → SAL-6 → SAL-8 → SAL-7 → SAL-10 → SAL-9 → SAL-12 → SAL-11.
Why: the order-to-cash chain (order, delivery, invoice, return) first, because it is the money path; the month-end
row right after, because COGS posts at delivery and revenue must meet it in the same period; the pricing add-on
after the chain works with base prices; commissions after reports, because they read the same facts; SAL-11 last
because it waits for Purchase. Money slices get the money guardrails: a test per finding, invariant checks before
push, two reviewers on money and rights.

Invariants to add (verdict M5), per invoice line source type:
- **Stock line**: points to exactly one posted Inventory Delivery line and never invoices more than that line's
  delivered-not-invoiced quantity. **Kit line**: one invoice line for the kit points to its kit Delivery group; the
  group's component Delivery lines are all posted and each is invoiced once, through that kit line only.
- **Service or non-stock line**: points to exactly one Sales confirmation line (or, where the country allows invoicing
  before delivery, to the order line, IN2) and never above its quantity.
- **Drop-ship line**: points to the sales order line and never above the supplier's confirmed delivered quantity.
- **Credit-note lines** are typed too: a stock return line points to Inventory's customer-return line, a price-only
  credit to the invoice line it corrects; the credited stock quantity is never above the quantity received back.
- For every order line: delivered = invoiced + delivered not invoiced; a credit note's quantity never above the
  invoiced quantity of the lines it credits; every price on an order line has a recorded source (list, level, offer,
  customer price, or manual with the right or an approval).

Build start: after Inventory INV-0 to INV-3 (INV-4 before SAL-3, INV-9 for batches) and with ACC-SAL-API step 1.
Sales and Purchase share no slice and may run side by side; the order between them is ROADMAP-P's (L13).

## 7. Decisions

### 7.1 Settled from our rules or the law (no question)

| # | Settled | Source |
|---|---|---|
| S1 | Customers are Accounts'. Sales keeps its commercial fields in its own table keyed `(company_id, customer_id)` and never copies names, tax ids or bank details. | `ADR-018:23`, `:53`, `:55`; B C-2 (B:445) |
| S2 | Invoices and credit notes are created only through B's service API; Accounts checks, numbers, posts and sends them. Sales stores no invoice copy. | `ADR-018:25`, `:39`; B §7.19 |
| S3 | B posts revenue and tax; Inventory posts COGS from its own delivery and return events. Sales posts no journal. | `ADR-018:40`; INV §4.2 |
| S4 | Stock lines are delivered on Inventory's Delivery document; the invoice line points to the Delivery line. | INV decision 8 (INV §4.2, §5); INV §9.1 invariant |
| S5 | Pricing (lists, levels, discounts, offers, override rights) is Sales'; the item keeps base price and costs. | INV §2.7, §2.8; `ADR-018:98` |
| S6 | One order belongs to one company. | RULES §7; `ADR-018:49` |
| S7 | Order and delivery lines carry the shared dimensions from the first slice, copied to the invoice. | `ADR-021:78`, `:85` |
| S8 | B's credit limit stays a warning in Accounts; any blocking is Sales' (J3). | C-24 (B:468) |
| S9 | PDF, e-mail, e-invoice and FBR reporting of invoices and credit notes are document output's; Sales adds no transport. | B:420-423; DO C-9, C-12, C-15, C-16 |
| S10 | *Moved to §8 (verdict L3):* who reports a till sale to FBR waits for the POS Define. | — |
| S11 | A customer quick-added from Sales has no bank details. | B §7.19; `ADR-018:137` (Q1) |
| S12 | Approvals use the shared approval model with kinds registered in user-service and the 4.11 owner flag; nobody approves what they submitted, the Owner is the audited exception unless the flag is off. | AL L-6 (AL:47); `standard-roles.md:49-53`; PUR S8-S9; D-209 |
| S13 | **Invoice approval is decided** (was J5): a Sales-created invoice posts without an Accounts approver only when its `sourceApproval` names two different active people, checked fresh; otherwise an Accounts approver approves it. Sales builds the invoice-proposal approval step that fills `sourceApproval` (IN5). | B C-48 (B:498), §5.5 (B:1043-1058): Jabran 2026-10-09, ADR-018 approval rule; verdict M12 |
| S14 | Each service checks only its own module's features. Inventory's Delivery calls sales-service's internal API to check the order link (SALES, order open and approved, quantity). Service lines are confirmed in sales-service. | `BE/shared/neoerp-security/src/main/kotlin/com/neovatus/security/web/authz/Endpoints.kt:48-54`, `:134`; PUR S23; INV-0 §3.3 |
| S15 | Customer withholding (PK) is recorded at receipt in B; Sales only shows the expected net. | B C-21, C-46 (B:465, :496); PK-6, PK-7 |
| S16 | A credit note refers to the invoice it corrects. | EU-6; NO-K2; B §6.4 last row |
| S17 | Foreign-currency use waits for 5.9; it is a go-live gate for exporters. | Roadmap 5.9; V26:11-13 |
| S18 | Retention follows the packs' one table per country. | P:NO5, P:SE3, P:DK2, P:PK15; PUR IX11 |
| S19 | Revenue is never blocked by a budget. | `ADR-022:260` |
| S20 | Point of sale is a channel inside Sales; till slices come after the core Sales slices. | ROADMAP-P row (`PROJECT-STATE.md`, Jabran 2026-11-21) |
| S21 | Subscription billing is its own later sector. | ROADMAP-P sector order |
| S22 | *Moved into J1b (verdict M11; re-check F2).* | — |
| S23 | **Invoice timing is law, kept as one pack rule per country and kind of supply** (PACK-SAL) and read by Sales: **NO** at the latest one month after delivery; monthly invoicing within fifteen working days; continuous services one month after the VAT period ends; metered services up to one year; no sales document **with VAT** before delivery except the listed services, while exempt and documented zero-rated supplies may be invoiced in advance. **SE** no general deadline; intra-EU supplies and the listed services by the 15th of the next month; construction by the end of the second month; collective invoices keep those deadlines with no calendar-month limit; a prepayment invoiced (not intra-EU goods). **DK** an invoice per supply, a separate one for a prepayment, intra-EU by the 15th, a collective invoice within one month of the VAT falling due. **PK** one tax invoice per supply at the time of supply (delivery or payment, whichever is earlier), real time; an advance receipt invoice only for persons the Board notifies. | IT-NO, IT-SE, IT-DK, IT-EU, IT-PK1-IT-PK4; verdict H1; re-check F6-F8 |
| S24 | **Pakistan returns and corrections:** a credit note to an unregistered buyer needs the Commissioner's prior approval; an issued e-invoice may be cancelled or edited only within 72 hours, later with prior approval; credit or debit notes within 180 days, electronic. The rules stay with Accounts (5.4, PK-CANCEL, C-45); Sales shows the states. | PK-RET1, PK-RET2, PK-8; verdict M13 |
| S25 | **Sales approvals under D-209 item 3b** (agreed L-539/L-540): the five kinds `SALES_PRICE_OVERRIDE`, `SALES_CREDIT_RELEASE`, `SALES_INVOICE_PROPOSAL`, `SALES_RETURN`, `SALES_COMMISSION` never auto-pass (C1); first round the Standard two-person rule only, amount bands an add-on (as bills in item 3a); gated by one feature `SALES.SALES_APPROVAL_LIMITS`, included, off by default, unreleased until the first Sales approval slice (C9). A price or discount inside the role's floor creates no approval item (the floor is a pricing rule, not an approval amount) and every such pass is recorded and reported (RP6, C6); a change to a floor, a credit-hold setting, a commission plan or an **active price list** is proposed by one person and confirmed by another with step-up (C5). C-numbers follow ACC-PRE § AL-SHARED. | D-209 item 3b (`.review-channel/lead-decisions.md`, D-209); ACC-PRE § AL-SHARED; verdict M2; re-check F5 |

### 7.2 Lead settles (follows from approved sources or a safe default)

| # | Question | Recommendation | Reason |
|---|---|---|---|
| L1 | Reword ADR-018:29 so the delivery of stock lines **is** Inventory's Delivery, service lines are confirmed in Sales, and Sales owns the order, the commercial delivery and the return | Yes, in INV-0e's single ADR-018 amendment beside Purchase's receipt | INV decision 8 already approved it; only wording is left |
| L2 | Where tax is decided | One place: Accounts' tax proposal (ACC-SAL-TAX, the ADR-037 internal port `TaxCalculator`) from tax class × customer profile × countries × date; Sales asks and shows, never holds a rate | PRINCIPLES 10; B C-12; not built today (verdict M6) |
| L3 | Catalogue rows | `POINT_OF_SALE` `released = false` until PS1 ships; rename `CUSTOMER_RECORDS` to "Customer sales data" and `SALES_BUDGET_CONTROL` to "Credit checks"; new rows (`COMMISSIONS`, `DROP_SHIP_SPECIAL_ORDERS`, `INTERCOMPANY_SALES`) follow J1b (included, off by default) | PUR S21 and decision 12 did the same; nothing sold under them yet; S19 (no budget blocks a sale) |
| L4 | Sales documents (quote, order confirmation, delivery note, pro-forma) | Through document output as new document types (ACC-DOCOUT-TYPES); no Sales PDF path | One pipeline (PRINCIPLES 10); ADR-037:377 |
| L5 | References | Customer order number → BT-13, buyer reference → BT-10, both on the order, frozen on the invoice | B-REF; P:F1 |
| L6 | Credit exposure formula | B open items (B §9.4) + delivered not invoiced + released open orders, in company currency | The three places money is owed or promised; Dynamics 365 uses the same three (R4) |
| L7 | Re-approval of a changed quote or order | When the change takes a price or discount below the floor again, or raises the total above an approved exception; only ever adds approval (D-209 C7, as PUR decision 7) | One rule for all modules |
| L8 | Separation-of-duties pairs | Warn by default, may be set to refuse; in the system-wide duty-pair list in `standard-roles.md`; RP15 always on; the change-confirmer pair of S25 always refuses (D-209 C5) | As PUR decision 13 |
| L9 | Drop ship: who posts the cost of the goods sold | The supplier bill line posts straight to cost of sales with the sales order line's dimensions (ACC-DROPSHIP); the sale is invoiceable from the supplier's delivery confirmation; no stock move, no GRNI. A drop-ship sale invoiced before the supplier's bill joins Purchase decision 2's month-end accrual, to cost of sales. Rejected: a pass-through receipt and delivery in a drop-ship place (Business Central / Dynamics 365 pattern, R9), because Purchase decision 16 already says "no stock move" | Keeps decision 16 as Jabran approved it; one posting owner (verdict M9) |
| L10 | Inter-company sales: the one rule (both scopes) | A linked pair found only by `linkedCompanyId`; either side may start it (the buyer's purchase order, Purchase decision 18, or the seller's sales order); the other company's document is drafted only where it holds the module, and a person there confirms; a pair with a franchise needs both companies to opt in; one link id; VAT by the company pair; same-country pairs first | PUR decision 18; RULES §3, §7, §8; `ADR-018:49`; Business Central's inter-company inbox works from either side (R11) |
| L11 | How the price is found | A **company setting** with two modes, shown on every line (PR19): **most specific wins** (default: customer price → price level list → branch or store list → default list → item base price; an offer only if lower) or **lowest price wins**; then discounts in the order line, customer, order. Recommended default: most specific wins | No single fixed order exists in the reference systems: Business Central takes the lowest price (R1); Dynamics 365 and SAP use a configured sequence with an optional best-price switch (R2, R3). A company setting with a safe default is the lead's; a single hard-coded order would be a money rule for Jabran (verdict M10) |
| L12 | Peppol orders and despatch advice | Later features; the order snapshot keeps stable line ids so it can map later | No ordering duty in the sources read (§8); PUR decision 14 |
| L13 | Sales vs Purchase build order | Side by side where they do not overlap; ROADMAP-P decides the order | They share no slice; SAL-11 waits for PUR-3 |
| L14 | Returns refunds | Bank or cash through B's refund (second person); credit kept on account; card, wallet and store credit with POS | B C-39 |
| L15 | Invoice-proposal approval step (was J5) | Sales builds it: a second person approves one proposal or a whole run; it fills `sourceApproval`; the confirmer is never the preparer | S13 (B C-48, Jabran 2026-10-09); verdict M12 |

### 7.3 Jabran's decisions

Ten questions in plain words, each with options (recommended first) and a one-line reason. J1b, J4 and J10 are
one-line confirms. J5 is gone: it was already decided (S13).

**J1. Which pricing tools come with every Sales customer, and which are sold as the extra "Price lists and discounts" add-on?**
- *Options:* **(A, recommended)** Every Sales customer gets one price list per currency with start dates, and can
  change prices and give line or order discounts within the limits of J2. The add-on (off until a customer buys it)
  adds price levels, branch and store lists, customer prices, quantity breaks, discount matrices, offers, free goods
  and near-expiry rules. **(B)** Everything in base, no add-on. **(C)** No price list in base; only the item's base
  price.
- *Why A:* the catalogue already sells pricing as an add-on (Catalogue:196); a small firm needs one list, a
  distributor needs the rest.

**J1b. (confirm) When can Sales be sold?** Same rule as you decided for Inventory and Purchasing (INV-0 J1): Sales can
be sold from SAL-2, the first step with a document a customer can use; unbuilt features show "Coming later";
commissions, drop ship and special orders, and inter-company sales are part of Sales at no extra price, switched off
until the company turns them on. **Recommended: yes.**

**J2. Who may change a price or give a discount?**
- *Options:* **(A, recommended)** A salesperson may change price and discount above a floor the company sets per role
  (largest discount %, lowest price, lowest margin); below it the quote or order goes to an approver who is not the
  salesperson; every change is logged with a reason. On day one the floor is 0 % for Salesperson, so every manual
  change below the list goes to approval until the company sets a floor (RULES §10). **(B)** Anyone may change
  anything; it is only logged. **(C)** No manual prices.
- *Why A:* price changes are where margin leaks; the floor keeps normal work fast and puts a second person only on
  exceptions. How the approval itself works is already agreed by both leads (D-209 item 3b, S25): no Sales approval
  ever passes on its own, one second person approves in the first round, and changing a floor needs two people. It
  is our own control: the nearest reference is the Dynamics 365 Commerce price-override cap with workflow approval
  (R5); Business Central has approval workflows but no floor (R12).

**J3. What happens when a customer is over their credit limit or has overdue invoices?**
- *Options:* **(A, recommended)** Every Sales customer gets a warning on the order, as Accounts warns today. With the
  "Credit checks" add-on the order is held at release and before delivery when what the customer owes and has on
  order (L6) is above the limit, or an invoice is overdue by more than the days the company sets; a credit
  controller (not the salesperson) releases it with a reason. **(B)** Warning only, always. **(C)** Refuse the order.
- *Why A:* refusing loses sales the controller would allow; a hold stops the goods, which is the real risk. Business
  Central only warns (R6); Dynamics 365 holds and releases by rule (R4).

**J4. (confirm) Does a sales order need a second person only when something is unusual?** With J2 = A and J3 = A, an
order inside the price floor and the credit limit needs no second person. This is unlike purchase orders, where you
chose one approver on every order (Purchase decision 6): a sales order spends no company money, and the invoice has
its own two-person rule (S13). **Recommended: yes.**

**J6. Goods delivered but not yet invoiced at month end: what should the system do?**
- *Facts first:* Inventory books the cost on the delivery day. The law already sets when the invoice must come:
  Norway at the latest one month after delivery (monthly invoicing fifteen working days into the next month),
  Pakistan at the time of supply (one invoice, real time), the EU countries by the 15th of the next month for EU
  sales (S23). So in Norway and Pakistan "wait for the invoice" is not lawful as a habit. When revenue counts for
  goods delivered but not invoiced is the country accountant's answer (ERP-Q1), asked before this is built. Dynamics
  365 can do this automatically at delivery as an option (accrued revenue that the invoice reverses, R7); Business
  Central moves only the cost at delivery (R13). We propose a checked journal because Sales posts nothing on its
  own.
- *Options:* **(A, recommended)** Every month end the system lists deliveries not yet invoiced and marks those past
  the legal invoice date; where the country accountant confirms that revenue counts at delivery, it also prepares
  one revenue journal that reverses itself on the first day of next month, which an accountant checks and posts;
  elsewhere only the list and the marks. The close checklist shows the row. **(B)** Block the month close until
  every delivery is invoiced (close to Pakistan's rule; hard for Nordic monthly invoicing). **(C)** Nothing until the
  invoice comes.
- *Why A:* the month shows cost and revenue together, the legal invoice date is visible, and nothing posts without a
  person, as Purchase decision 2 does for bills.

**J7. Where do simple repeating invoices (same lines every month) live?**
- *Options:* **(A, recommended)** In Accounts receivables (Finance): fixed lines, how often, next and end date, price
  change by % or index; usable without the Sales module. Full subscription billing stays the later sector.
  **(B)** In Sales (the customer then needs the Sales module).
- *Why A:* landlords, consultancies and clubs use only Accounts and need monthly invoices; the documents are
  Accounts' anyway; Dynamics 365 keeps recurring invoices in receivables too (R8).

**J8. Commissions for salespeople: build now, and when is a commission earned?**
- *Options:* **(A, recommended)** Built now: plans as % of revenue or margin; each plan chooses when commission is
  earned, and the default is **when the customer pays** (the other choice: when the invoice is made); reversed by
  credit notes; a monthly statement approved by a second person; employees paid through Payroll, agents through a
  supplier bill. **(B)** Built now, the same, but the default is when the invoice is made. **(C)** Later feature.
- *Why A:* paying on money collected needs no claw-back for bad debts, and a company that pays at invoice can still
  choose it. Dynamics 365 earns commission at the invoice (R7) and NetSuite offers "paid in full" as an option (R10),
  so the reference systems support both as a choice.

**J9. Which offers and promotions are built now?**
- *Options:* **(A, recommended)** Built now: offers by date range (price or % off by item, category, customer group,
  branch or store), free goods ("buy 10, get 1", once the tax rule per country is read), near-expiry markdowns. With
  the till (POS) later: mix-and-match, bundles as a set, coupons, loyalty and gift cards. **(B)** All offers with
  POS. **(C)** All now.
- *Why A:* distributors and back-office sales need date offers and free goods now; the rest needs a till.

**J10. (confirm) Price lists shared by the companies of a group: same route as Purchase decision 10?** A later
feature through its own ADR-036 section, off by default and opt-in for a franchise; until then a person in both
companies copies lists by import. **Recommended: yes**, one route for both sides (PRINCIPLES 11).

## 8. Not verified

Nothing here is stated in the body as true. Each item is checked at plan/Define (PRINCIPLES 12) or by the country
accountant gate (ERP-Q1, roadmap G.10) before the slice that depends on it.

**Law and tax**
- **Load-bearing:** revenue recognition for delivered-not-invoiced goods (IFRS 15 not read): the condition of SAL-8
  (J6, IN8, DL10).
- **Load-bearing:** the PK e-Bilty rule under STA s.40C (DL11); only s.23(1)'s link to it is confirmed (IT-PK1).
- **Load-bearing:** the Board's notification of who may issue an advance receipt invoice, and its format (STA
  s.2(1AA), s.23(1) proviso, IT-PK4); before SO14's PK path (roadmap 5.4 PK-ADVANCE).
- Who reports a till sale to FBR, and whether a second AR tax invoice for a Tier-1 till sale is allowed (was S10;
  ADR-037 D8a says "verify", ADR-037:442-444). The old POS chapter XIV-AA was omitted by SRO 69(I)/2025, POS and
  Digital Invoicing are one chapter now, and Finance Act 2026 changed the Tier-1 definition (verdict L3). Re-read at
  the POS Define.
- Tax on free goods and samples (PK and Nordic deemed supply rules) (PR13, TX13); deposit schemes and their VAT (PR17).
- Domestic reverse charge on sales per country (TX10).
- PK provincial sales tax on services and its withholding (TX11; as PUR A8).
- PK walk-in returns: the tax effect of a credit kept or refunded (RT7).
- NO: 2027 VAT rates unchanged is a committee majority, final vote not seen (NO-R).
- SE: "Svefaktura withdrawn" (P:SE4): the authority only recommends Peppol BIS (verdict).
- DK: the Bogføringsloven rules for registered bookkeeping systems as they touch POS; the repeal of the Peppol BEK
  346/2019 (search result only).
- FI and IS: rates seen by the verdict on vero.fi and skatturinn.is; invoice rules and e-invoicing not read (pack rows).
- OSS for EU distance sales (TX12); ViDA detail beyond the dates in EU-5.
- Loyalty points, cashback and gift cards as deferred revenue and their VAT (PR27).
- Privacy law for consumer customers and marketing consent (CU12, IX5).
- Cash rounding at the till per country (PR8).
- Interest on late payment per country (ACC-REMINDERS).

**Reference systems.** Business Central and Dynamics 365 pages R1-R12 were read by the cross-lead verdict
(paraphrased); SAP's condition technique on learning.sap.com (R3); NetSuite commission eligibility (R10). Not opened:
most help.sap.com pages, Tripletex (403), Visma, Fortnox, the Business Central commission report. Where those are
named for structure (§2 comparison), they illustrate only. Pakistani trade practice (price levels, free-goods schemes,
rebates) is general knowledge, not a source.

**Other open points**
- The Payroll input for commission pay (CM4) is not confirmed with the Payroll owner (old Mac).
- The volume figures in §4 are assumptions, not customer data.
- Whether the A2 close checklist takes a Sales row without a contract change (IN8).
- ADR-022's D-numbers may change when stage 2 is accepted.

**Moved out of this list in round 2** (now confirmed on official pages, verdict L5; §12): SE food VAT 6 % from
2026-04-01 (SE-R); SE B2B e-invoicing voluntary (SE-B2B); EU transport evidence (EU-8); PK s.153(3) proviso (PK-7);
DK BEK 97/2023 (registered systems send and receive OIOUBL and Peppol BIS, P:DK4); the "no step below the floor"
question (settled by D-209, S25).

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
| INV P15 ATP and back orders | SO5, SO6 (needs INV-4) |
| INV §4.6 reservations "with Sales" | SO5, SO20 |
| INV §5 pricing row | §2.2 |
| INV §5 near-expiry offers | PR14 |
| INV §5 quotes, orders, deliveries | §2.3-§2.5 |
| INV §5 returns and exchanges | RT1-RT8 (the move: INV-0 Define) |
| INV §5 point of sale | §2.12 |
| INV §5 EDI | SO22, DL8 |
| INV §5 Intrastat | TX6, DL5 |
| PUR PO21, PO23, PO24, decisions 16 and 18 | SO19-SO21, IC1, L9, L10 |
| PUR decision 20 (goods in transit, "risk has passed") | DL10 uses the same wording |
| `design-brief-common.md` § "Features Jabran named…" (Sales, loyalty) | PR3, PR12, PR14, RT1-RT8, PS1-PS10, PR27 |

### 9.2 Conflicts found

- ADR-018:29 names the delivery as Sales'; INV decision 8 makes it Inventory's. Settled by L1 (wording only).
- Catalogue `POINT_OF_SALE` on by default with nothing built; `CUSTOMER_RECORDS` naming Accounts' data;
  `SALES_BUDGET_CONTROL` naming budgets. L3.
- B §6.4 Norway business buyer org number is WARN; from 2028-01-01 it is required for bookkeeping-obliged buyers.
  ACC-DOCOUT-TYPES.
- Round 1 had the inter-company pair start only from the sale; Purchase decision 18 starts it from the purchase. One
  rule now, either side (L10).
- No conflict with a Jabran-approved answer remains: J5 (already decided as B C-48) is removed (S13).

## 10. For the lead (outside this module)

- D-209: record S25 (b) and (c) once beside D-209 in `.review-channel/lead-decisions.md` (Sales kinds never auto-pass;
  floor, hold, commission plan and active price list changes follow the propose/confirm pattern).
- `purchase-scope.md` and `inv-0-plan.md` cite the ACC-PRE section by its old name "… for Purchasing and Inventory";
  the section was renamed "… for Purchasing, Inventory and Sales" and says so in its first lines.
- **Done 2026-12-17 (L-543):** lead notes added to `purchase-scope.md` §7.2 under decisions 16 and 18. Text (re-check F11): under decision 16 "Cost of sales: the supplier
  bill line posts to cost of sales with the sales order line's dimensions (ACC-DROPSHIP, `sales-scope.md` §7.2 L9);
  a drop-ship sale invoiced before the bill joins decision 2's month-end accrual, to cost of sales." Under decision
  18 add "Either side may start the pair; the one rule is `sales-scope.md` §7.2 L10." Neither changes an approved
  answer.
- BE `docs/agents/inventory/inv-0-define.md` §3.8 cites this scope and the verdict by line; use § anchors (RT2,
  §2.16, §6.2 SAL-6) (re-check, new-Mac lead's item).
- Inventory: a "kit Delivery group" (one kit line invoiced through its component Delivery lines) is a new ask, with
  SAL-12 (§5.2).
- BE `docs/operations/hosting-and-go-live-requirements.md`: a gate row beside INV-G1 naming SALES (J1b).
- ADR-037: owners and slices for `MailSender` (slice 2), `BusinessRegisterLookup` with VIES, the FBR STRN/ATL lookup;
  D8a "verify" stays open until the POS Define; ADR-010:70-77 still names `FiscalProvider` for the till (now
  `PosFiscalUnit`, ADR-037:388).
- Accounts roadmap 5.3 gives the Norwegian **receiving** date as 2030-01-01, but bokføringsloven § 10 (2) covers
  receiving "tilsvarende" and is in force 2027-01-01 (2030-01-01 is part I § 7 (4)): re-read (verdict L12).
- DK: OIOUBL 3.0 cancelled (Nemhandel notice 2026-01-14), 2.1 stays, Nemhandel moves to Peppol BIS 4; registered
  bookkeeping systems must send and receive OIOUBL and Peppol BIS (BEK 97/2023 Bilag 2); books zero-rated from
  2027-07-01 (Lov 1001 of 2026-11-17). FI reduced rate 13.5 % from 2026-01-01. EU from 2030-07-01: intra-EU invoices
  within 10 days. PK STA s.73 (bank-channel rule) applies to receipts as well (verdict L12; for the packs and B).
- Sweden's cash-register rules moved from Lag 2007:592 (repealed 2012-01-01) to SFL 39 kap. (SE-K1): correct any doc
  that still cites 2007:592.

## 11. Round 2 (cross-lead verdict, `docs/agents/sales-scope/verdict-crosslead-newmac.md`, L-528)

| Finding | What changed | Where |
|---|---|---|
| H1 invoice timing | One pack rule per country (PACK-SAL) with sources IT-NO, IT-SE, IT-DK, IT-EU, IT-PK1-3; IN3 bounded and off for PK taxable supplies; IN2 and SO14 per country (NO pro-forma); IN8 and RP3 warn on deliveries past the legal date; J6 rewritten | S23; IN2, IN3, IN4, IN8, IN15, SO14, QT9, RP3; §3 rows; J6; §12; ACC-PRE PACK-SAL |
| M1 Accounts prerequisites | Rows added to ACC-PRE (section renamed): ACC-SAL-API, ACC-SOURCE-APPROVAL (Sales side), B-REF, ACC-SAL-TAX, ACC-SAL-PRICE-INCL, PACK-SAL, ACC-DROPSHIP, ACC-DOCOUT-TYPES, ACC-REMINDERS, ACC-RECURRING, each with size, risk and owner; §5.2 and §6.1 point there | §5.2, §6.1; `accounts-roadmap.md` |
| M2 approvals | D-209 cited; no Sales kind auto-passes; passes inside the floor recorded; floor, hold, commission plan and active price list changes two-person; credit limit NULL vs 0; floor 0 % | S25, PR7, PR18, CM2, CR1, LG3, RP6, §13; §8 item removed |
| M3 reservations | INV-4 before SAL-3 | SO5, SO20, §2.16, §5.5, §6.1 |
| M4 customer-return move | Cited as the new-Mac lead's INV-0 Define work, not defined here | RT2, §2.16, §5.1, §5.2, §6.1 |
| M5 line source types | Invoice proposal as header source, typed line sources, kit and drop-ship invariants | IN1, §6.2 invariants; ACC-SAL-API |
| M6 ports not built | Tax proposal ACC-SAL-TAX; `MailSender` slice 2; `BusinessRegisterLookup` VIES; §5.7 shows status, owner and slice | §1, §5.7, §6.1, SO12, TX1, TX2, QT2 |
| M7 VAT-inclusive prices | ACC-SAL-PRICE-INCL; lists are net until it exists | PR2, §3 |
| M8 inter-company direction | One rule, either side, module and franchise conditions, `linkedCompanyId` only | L10, IC1, SO21, §4, §5.6, §9.2 |
| M9 drop-ship cost | Bill line to cost of sales (ACC-DROPSHIP); pass-through rejected with reason | L9, SO19, §3, §5.1 |
| M10 reference systems | R1-R12 cited as concept references in J2, J3, J6, J7, J8, L6, L9, L10, L11; L11 a company setting with two modes | §2 comparison, §7, §8, §12 |
| M11 S22 | Now a line in J1: sellable at SAL-2, new rows included and off by default; gate row for the lead | J1, S22, SAL-2, §10 |
| M12 J5 decided | Moved to S13 and L15 | S13, L15, IN5 |
| M13 PK returns | Unregistered-buyer credit note approval (PK-RET1) and 72-hour correction window (PK-RET2) | S24, RT3, RT4, RT11, DL9, §3 |
| L1 stale cites | § and heading anchors for WS plan files; BE re-checked at `dc9a1842` | Whole file |
| L2 PK cites | PK-3, PK-4, PK-5, PK-8 corrected | §12 |
| L3 S10 | Moved to §8 | S10, §8 |
| L4 Nordic cites | NO-BL10 (bokføringsloven § 10 (2)); EI8 bookkeeping-obliged buyers, "MVA"; DK-K1 §§ 64/65; DK-F1 § 62 intra-EU only | EI8, §3, §12 |
| L5 confirmed items | Moved out of §8 with sources | §8, §12 |
| L6 add-on name | "Credit checks" | L3, J3 |
| L7 Incoterms | Risk and costs, not ownership; ERP-Q1 for revenue | DL10 |
| L8 walk-in | CU14 | CU14, SAL-1 |
| L9 interface lines | Ship-from location on SO1; Intrastat data on DL5; CM4 to §8 | SO1, DL5, CM4, §8 |
| L10 RULES §1, franchise flags | Added | §13, CU10, QT7 |
| L11 wording | Controllers' folders; pro-forma never a sales document or tax invoice | §1, QT9 |
| L12 for the lead | Listed | §10 |

### Round 3 (re-check `docs/agents/sales-scope/recheck-round2-newmac.md`, L-539, L-540)

| Fix | What changed | Where |
|---|---|---|
| F1 | Business Central moves only cost at delivery (R13); accrued revenue is a Dynamics 365 option; journal only where ERP-Q1 confirms | J6; §12 R13 |
| F2 | "When sellable" split into its own confirm | J1, J1b |
| F3 | Each plan chooses; default "when the customer pays" | J8, CM2 |
| F4 | Contrast with Purchase decision 6 | J4 |
| F5 | D-209 item 3b cited: five kinds, none auto-passes, Standard two-person first round, bands add-on, `SALES.SALES_APPROVAL_LIMITS` | S25, §2.16, J2; ACC-PRE AL-SHARED row |
| F6 | NO: the ban is on a sales document with VAT; exempt and documented zero-rated in advance; §§ 5-2-4, 5-2-5 added | S23, SO14, IN2, IN3, §3 NO row, IT-NO |
| F7 | SE: no calendar-month limit, 14 § and 16 § added; DK: § 58 stk. 6 | S23, IN3, §3 SE and DK rows, IT-SE, IT-DK, IT-EU |
| F8 | PK advance receipt invoice only for notified persons; s.23(1) covers exempt supplies; r.150S(1) "and service" | S23, SO14, IN3, IT-PK3, IT-PK4, §8 |
| F9 | ACC-PRE: PACK-SAL also before SAL-3; new ACC-SAL-UNBILLED row (J6 = A); AL-SHARED row names SAL-0 and the five kinds | `accounts-roadmap.md` |
| F10 | Customer-return document built with SAL-6 on the Define §3.8 contract; in-transit and consignment as Inventory place kinds (§3.7); credit-note line typed; kit Delivery group asked | RT2, DL10, SO24, §2.16, §5.2, §6.1, §6.2 invariants, §10; ACC-SAL-API |
| F11 | The two lines for Purchase decisions 16 and 18 written out for the lead; drop-ship accrual sentence | L9, §10 |
| F12 | EI8: "MVA" only for § 5-1-1 nr. 7 buyers; sending rule today vs 2028 | EI8, §12 NO-2028 |

## 12. Sources (PRINCIPLES 12)

Read 2026-12-17 from the official page (text extraction of the authority's PDF, or the page itself). EUR-Lex refuses
automated reads, so the EU texts were read through the Publications Office copy of the same CELEX documents. Quotes
are under 15 words; guidance pages are paraphrased. Ids `P:…` are the decided Purchase scope's §12 sources, read the
same day by its verdict. Round 2 sources marked **(r2)** were read by the drafter on 2026-12-17 from the text named.

**Invoice timing (r2, H1)**

| Id | Supports | Source and quote |
|---|---|---|
| IT-NO | NO: timing per kind of supply (IN2, IN3, SO14, QT9) | Bokføringsforskriften, `https://lovdata.no/dokument/SF/forskrift/2004-12-01-1558`: § 5-2-2 "snarest mulig og senest en måned etter levering"; § 5-2-3 "innen femten virkedager i måneden etter leveringsmåneden"; § 5-2-4 continuous services "senest en måned etter utløpet av den alminnelige skattleggingsperioden"; § 5-2-5 metered supplies up to one year; § 5-2-6 (1) listed services before delivery, otherwise no sales document "inklusive merverdiavgift" before delivery; § 5-2-6 (2) exempt and documented zero-rated supplies may be invoiced in advance |
| IT-SE | SE: prepayments; construction; intra-EU by the 15th; collective invoices (IN3, SO14) | Mervärdesskattelagen (2023:200) 17 kap., `https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/mervardesskattelag-2023200_sfs-2023-200/`: 14 § an invoice for a prepayment, not for intra-EU goods (10 kap. 42 §); 16 § construction by the end of the second month; 17-18 §§ "senast den femtonde dagen i den månad som följer"; 19 § "Samlingsfaktura får utfärdas", keeping the 16-18 §§ deadlines (no calendar-month limit) |
| IT-DK | DK: separate prepayment invoice; intra-EU by the 15th; collective invoice (SO14, IN3) | Momsloven §§ 52 a, 52 b, `https://www.retsinformation.dk/eli/lta/2024/209`: "skal der udstedes særskilt faktura herfor" (§ 52 a); "skal udstedes senest den 15. i måneden" (§ 52 b); momsbekendtgørelsen BEK 1435/2023 § 58 stk. 6, `https://www.retsinformation.dk/eli/lta/2023/1435`: a samlefaktura when the VAT "forfalder inden for samme måned" |
| IT-EU | EU: intra-Community supplies by the 15th; summary invoices (IN3) | Directive 2006/112/EC Art. 222, Art. 223, `http://publications.europa.eu/resource/celex/02006L0112-20250414`: "no later than on the fifteenth day of the month following"; Art. 223: Member States allow summary invoices for one calendar month and may allow longer |
| IT-PK1 | PK: at the time of supply; one invoice per supply; e-Bilty link (IN3, IN4, QT9, DL11) | STA s.23(1): "issue a serially numbered tax invoice at the time of supply"; second proviso: "not more than one tax invoice shall be issued for a taxable supply"; third proviso (Finance Act 2025): linkage "with the e-Bilty generated under section 40C" |
| IT-PK2 | PK: time of supply = delivery or payment, whichever is earlier (SO14) | STA s.2(44)(a): "the time at which the goods are delivered or made available"; "or the time when any payment is received … whichever is earlier" |
| IT-PK3 | PK: real-time electronic invoice for every taxable supply; notes electronic (IN3, RT9) | STR r.150S(1): "real-time verifiable electronic sales tax invoice for every taxable supply and service"; r.150S(2) debit and credit notes "issued electronically through the integrated system" |
| IT-PK4 | PK: advance receipt invoice only for notified persons; s.23(1) covers exempt supplies (SO14, IN3) | STA s.2(1AA) (Finance Act 2026): "an invoice in the format as may be notified by the Board"; s.23(1) proviso: "the Board may notify any person or class of persons who may be allowed to issue an advance receipt invoice"; s.23(1) now "taxable as well as exempt supply" |

**Pakistan returns and corrections (r2, M13)**

| Id | Supports | Source and quote |
|---|---|---|
| PK-RET1 | Credit note to an unregistered buyer needs prior approval (RT3, RT4) | STR r.20(3) proviso: "the credit note under this sub-rule shall only be issued with the prior approval of the Commissioner" (rule 20(3) covers returns by "an unregistered person") |
| PK-RET2 | E-invoice cancel or edit within 72 hours, later with approval (RT11, DL9) | FBR Sales Tax General Order 01 of 2026 (2026-03-30), `https://download1.fbr.gov.pk/Docs/2026331133557466STGO01of2026.pdf` ¶4: "within a period of seventy-two (72) hours from the time of its generation"; ¶5: later changes "subject to prior approval of the concerned Commissioner" |

**Norway**

| Id | Supports | Source and quote |
|---|---|---|
| NO-BL10 | E-invoice format duty to bookkeeping-obliged buyers, in force 2027-01-01; receiving "tilsvarende" (EI1, EI8) | Bokføringsloven § 10 (2) as amended by LOV-2026-06-19-39, `https://lovdata.no/dokument/LTI/lov/2026-06-19-39`: "skal utstedes i elektronisk fakturaformat"; in force by FOR-2026-06-19-1154 (read by the verdict, re-read); formats and other formats by agreement until 2029-12-31 in FOR-2026-09-29-1933 (P:NO2) |
| NO-K1 | Cash-register rules (PS4) | Kassasystemlova § 5, `https://lovdata.no/dokument/NL/lov/2015-06-19-58`: "Leverandøren av eit kassasystem skal levere ei produktfråsegn til skattekontoret"; kassasystemforskrifta § 2-7 (journal in the format Skattedirektoratet sets), `https://lovdata.no/dokument/SF/forskrift/2015-12-18-1616` |
| NO-K2 | Credit note reverses the sales document (RT3) | Bokføringsforskriften § 5-2-7: "skal det også utstedes en kreditnota som reverserer opprinnelig salgsdokument" |
| NO-V1 | Export of goods zero-rated (TX4) | Merverdiavgiftsloven § 6-21, `https://lovdata.no/dokument/NL/lov/2009-06-19-58`: "Omsetning av varer ut av merverdiavgiftsområdet, er fritatt for merverdiavgift." |
| NO-V2 | Remote services to foreign recipients zero-rated (TX3) | Mval § 6-22 (2): "fjernleverbare tjenester er fritatt for merverdiavgift når mottakeren er hjemmehørende utenfor" |
| NO-B2G | Public buyers require e-invoices (EI4) | FOR-2019-04-01-444 § 5, `https://lovdata.no/dokument/SF/forskrift/2019-04-01-444`: "skal i sine kontrakter stille krav om bruk av elektronisk faktura" |
| NO-R | 2026 rates 25 / 15 / 12 % | Skatteetaten, `https://www.skatteetaten.no/satser/merverdiavgift/` (paraphrase); 2027 in §8 |
| P:NO2, P:NO3, P:NO5 | E-invoice formats and dates; EHF; retention | PUR §12 |
| NO-2028 | Org number and sending from 2028-01-01 (EI8) | FOR-2026-09-29-1933, `https://lovdata.no/LTI/forskrift/2026-09-29-1933`: § 5-1-2 "Ved salg til bokføringspliktig kjøper skal kjøpers organisasjonsnummer alltid angis"; "MVA" only for a buyer under § 5-1-1 nr. 7; § 5-2-1 (4) "Salgsdokument skal oversendes bokføringspliktig kjøper", in force 2028-01-01 |

**Sweden**

| Id | Supports | Source and quote |
|---|---|---|
| SE-K1 | Cash-register rules (PS5) | Skatteförfarandelagen 39 kap. 4, 7, 8 §§, `https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/skatteforfarandelag-20111244_sfs-2011-1244/`: "ett av kassaregistret framställt kvitto tas fram och erbjudas kunden" (39:7); Skatteverket, `https://www.skatteverket.se/foretag/drivaforetag/kassaregister.html`: "tillverkardeklarerat och kopplat till en kontrollenhet eller ett kontrollsystem"; SKVFS 2021:17 from 2027-01-01. Lag 2007:592 shows "Upphävd 2012-01-01" on riksdagen.se |
| SE-F1 | Reverse-charge wording on the invoice (TX2) | ML 17 kap. 24 § p. 14: "när förvärvaren är skyldig att betala mervärdesskatten, uppgiften omvänd betalningsskyldighet" |
| SE-EU1 | EC sales list (TX5) | Skatteverket, `https://www.skatteverket.se/foretag/moms/deklareramoms/periodisksammanstallningforvarorochtjanster.4.58d555751259e4d661680001093.html`: "säljer varor eller vissa tjänster momsfritt till företag i andra EU-länder" |
| SE-B2G | Public-sector e-invoices (EI4) | Lag (2018:1277) § 4: "ska vara elektroniska fakturor som överensstämmer med den europeiska standard"; the parties may agree another standard (verdict) |
| SE-B2B | B2B e-invoicing voluntary | Confirmed by the verdict on official pages (inquiry due 2027-11-30); paraphrase |
| SE-R | Rates; food 6 % from 2026-04-01 until 2028-01-01 | ML 9 kap. 19 § (Lag 2026:118): "Skatt tas ut med 6 procent av beskattningsunderlaget för leverans … livsmedel"; start date on skatteverket.se (verdict); back to 12 % by Lag 2026:119 |
| P:SE3, P:SE4 | Retention 7 years; Svefaktura (see §8) | PUR §12 |

**Denmark**

| Id | Supports | Source and quote |
|---|---|---|
| DK-F1 | Invoice content (§ 58); reverse-charge wording for intra-EU supplies (§ 62) (TX2) | Momsbekendtgørelsen BEK 1435 of 29/11/2023, `https://www.retsinformation.dk/eli/lta/2023/1435`: "for eksempel »omvendt betalingspligt« eller »reverse charge«" (§ 62); domestic reverse charge is §§ 59-60 |
| DK-EU1 | EU sales reporting (TX5) | Skattestyrelsen, `https://skat.dk/erhverv/moms/moms-ved-handel-med-udlandet/moms-ved-handel-med-virksomheder/moms-ved-handel-med-lande-i-eu/moms-ved-salg-af-varer-og-ydelser-i-eu`: "Du skal i stedet indberette dine salg som "EU-salg uden moms"." |
| DK-B2G | E-invoices to public authorities (EI4) | BEK 206/2011 § 5, `https://www.retsinformation.dk/eli/lta/2011/206`: "Regninger til offentlige myndigheder skal sendes, så de modtages elektronisk" |
| DK-R | Rate 25 % | Den juridiske vejledning, ML § 33, `https://info.skat.dk/data.aspx?oid=1921136`: "Afgiften udgør 25 pct. af afgiftsgrundlaget." |
| DK-K1 | Digital sales registration (PS6) | Momsbekendtgørelsen § 64 (the technical rule): "Transaktionsdata i den elektroniske journal skal signeres digitalt med et OCES-certifikat"; § 65 the trades; the DKK 10 m limit from Skattestyrelsen's FAQ, `https://skat.dk/media/iomgswrz/2025-07-21-faq-erhvervsdrivende.pdf` (paraphrase) |
| P:DK2, P:DK3, P:DK4 | Retention; NemHandel; registered systems (BEK 97/2023, confirmed by the verdict) | PUR §12 |

**EU**

| Id | Supports | Source and quote |
|---|---|---|
| EU-1 | "Reverse charge" mention on the invoice | Directive 2006/112/EC Art. 226(11a), `http://publications.europa.eu/resource/celex/02006L0112-20250414`: "where the customer is liable for the payment of the VAT, the mention 'Reverse charge'" |
| EU-2 | Intra-Community supply exemption | Art. 138(1): "Member States shall exempt the supply of goods dispatched or transported"; (1)(b) and (1a) make the buyer's VAT number and a correct recapitulative statement conditions (verdict) |
| EU-3 | Reverse charge on services from non-established suppliers | Art. 196: "services are supplied by a taxable person not established within the territory" |
| EU-4 | Recapitulative statement | Art. 262: "shall submit a recapitulative statement of the following" |
| EU-5 | ViDA from 2030-07-01 | Directive (EU) 2025/516, `http://publications.europa.eu/resource/celex/32025L0516`: "They shall apply those measures from 1 July 2030." |
| EU-6 | Credit notes treated as invoices | Art. 219: "amends and refers specifically and unambiguously to the initial invoice shall be treated as an invoice" |
| EU-7 | EN 16931 | Implementing Decision (EU) 2017/1870, `http://publications.europa.eu/resource/celex/32017D1870`: "Semantic data model of the core elements of an electronic invoice" |
| EU-8 | Transport evidence for intra-EU supplies (TX2) | Implementing Regulation (EU) No 282/2011 Art. 45a (confirmed by the verdict; paraphrase: presumed transport on two non-contradictory documents) |

**Pakistan.** STA = Sales Tax Act 1990 updated to 30.06.2026,
`https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf`. ITO = Income Tax
Ordinance 2001 amended to 30.06.2026, `https://download1.fbr.gov.pk/Docs/2026724177725705IncomeTaxOrdinanace2001.pdf`.
STR = Sales Tax Rules 2006 updated to 31 July 2026, `https://download1.fbr.gov.pk/Docs/202691810951482SalesTaxRules.pdf`.

| Id | Supports | Source and quote |
|---|---|---|
| PK-1 | Standard rate 18 % (TX7) | STA s.3(1): "sales tax at the rate of [eighteen] per cent of the value" |
| PK-2 | Further tax 4 % to unregistered or non-active buyers (TX7) | STA s.3(1A): "further tax at the rate of [four] percent of the value" |
| PK-3 | Invoice content; FBR invoice number (EI3, CU14) | STA s.23(1): "bearing a verifiable and unique FBR invoice number" (Finance Act 2026), applicable "from the time as notified by the Board"; Urdu or English (Finance Act 2019); s.23(1)(b) NIC or NTN for a manufacturer's or importer's supply to an unregistered distributor; s.23(3) electronic invoices (Finance Act 2024); s.23(5)-(6) real-time integration and the e-Bilty proviso (Finance Act 2025) |
| PK-4 | FBR number and QR; Annex-C from e-invoices (EI3, RP14) | STR Chapter XIV (r.150Q-150XQ, substituted by SRO 69(I)/2025): r.150Q(1) "shall apply to all registered persons"; r.150R(4)(e): "generate the QR Code on the base of unique FBR invoice number"; r.150R(5) Annex-C auto-filled; who and from when: SRO 1852(I)/2025, `https://download1.fbr.gov.pk/SROs/2025924149054920SRO1852.pdf` |
| PK-5 | Tier-1 retailers integrate their outlets (PS7) | STA s.23(6) proviso: "all Tier-1 retailers shall integrate their retail outlets with Board's computerized system"; s.2(43A) definition (changed by Finance Act 2026, §8) |
| PK-6 | Buyer withholds part of the sales tax; seller takes credit (TX9) | STA s.3(7), Eleventh Schedule: "1/5th of Sales Tax as shown on invoice"; STR r.150ZZJ(2): "taking due credit of the sales tax deducted" |
| PK-7 | Income-tax withholding by the buyer (TX9) | ITO s.153(1): "from the gross amount payable (including sales tax, if any)"; s.153(3) minimum tax, with the proviso for a company that manufactures the goods and a listed company (verdict) |
| PK-8 | Credit notes within 180 days, electronic (RT9) | STR r.22(4): "issued within one hundred and eighty days of the relevant supply" (not STA s.9); r.150S(2) electronic notes |
| PK-10 | Exports zero-rated (TX4) | STA s.4(a): "goods exported, or the goods specified in the Fifth Schedule" |
| P:PK1-P:PK3, P:PK9, P:PK11, P:PK15, P:PK16 | Withholding at payment and floors; FBR DI seller duty; retail price; retention; buyer's sales-tax withholding | PUR §12 |

**Formats.** P:F1 (Peppol BIS Billing 3.0 BT-10 or BT-13, rule PEPPOL-EN16931-R003), P:F3 (Invoice Response), P:ICC1
(Incoterms set risk and costs, not ownership) from PUR §12.

**Reference systems (concept references only; paraphrased; read by the cross-lead verdict 2026-12-17)**

| Id | Concept | Page |
|---|---|---|
| R1 | Business Central: lowest price with the highest allowed discount wins; price lists draft until active | `https://learn.microsoft.com/en-us/dynamics365/business-central/sales-how-record-sales-price-discount-payment-agreements` |
| R2 | Dynamics 365: "find next" per trade agreement | `https://learn.microsoft.com/en-us/dynamics365/commerce/tasks/base-price-trade-agreements` |
| R3 | SAP condition technique: access sequence, first valid record, optional best price | learning.sap.com (condition technique course) |
| R4 | Dynamics 365 credit holds: block by rule, hold and release, exposure = balance, deliveries, open orders | `https://learn.microsoft.com/en-us/dynamics365/finance/accounts-receivable/cm-sales-order-credit-holds` |
| R5 | Dynamics 365 Commerce price-override cap with workflow approval | `https://learn.microsoft.com/en-us/dynamics365/commerce/price-settings` |
| R6 | Business Central credit limit warns only | `https://learn.microsoft.com/en-us/dynamics365/business-central/sales-how-register-new-customers` |
| R7 | Dynamics 365 sales-order posting: accrued revenue at the packing slip (optional), commission at the invoice | `https://learn.microsoft.com/en-us/dynamics365/finance/general-ledger/sales-order-posting` |
| R8 | Dynamics 365 recurring invoices in receivables | `https://learn.microsoft.com/en-us/dynamics365/finance/accounts-receivable/set-up-process-recurring-invoices` |
| R9 | Drop shipment (Business Central) and direct deliveries (Dynamics 365) | `https://learn.microsoft.com/en-us/dynamics365/business-central/sales-how-drop-shipment`; `https://learn.microsoft.com/en-us/dynamics365/supply-chain/sales-marketing/direct-deliveries` |
| R10 | NetSuite commission eligibility, "paid in full" option | docs.oracle.com, NetSuite help (commission eligibility) |
| R11 | Business Central inter-company inbox; combined shipments; sales returns | `https://learn.microsoft.com/en-us/dynamics365/business-central/intercompany-how-manage-intercompany-inbox`; `…/sales-how-to-combine-shipments-on-a-single-invoice`; `…/sales-how-process-sales-returns-orders` |
| R12 | Business Central approval workflows | `https://learn.microsoft.com/en-us/dynamics365/business-central/across-use-workflows` |
| R13 | Business Central: at shipment only the cost moves, on interim accounts | `https://learn.microsoft.com/en-us/dynamics365/business-central/design-details-accounts-in-the-general-ledger` (opened by the re-check 2026-12-17) |

**Code and records** (PRINCIPLES 12): BE `origin/develop` `6eb2610c` (re-checked unchanged at `dc9a1842`) and App
`origin/develop` `e729997f9`, read 2026-12-17 with `git show` / `git grep`. Decisions: D-114; D-209 (AL-SHARED);
L-442; L-507, L-508 (cross-lead verdict); L-528 (this round); INV decisions by number; INV-0 J1-J5 (INV-0 §5,
decided 2026-12-17); PUR decisions by number (decided 2026-12-17); B C-48 (Jabran 2026-10-09).

## 13. Product fit (PRINCIPLES 12)

| Checked against | Result |
|---|---|
| RULES §1 nobody signs up | CU10 (portal) and QT7 (online acceptance) bring outside people in: they get access only through an invitation by the company, never a sign-up; noted on both backlog rows |
| RULES §3 entitlement chain | Sales features follow agreement ceiling, company default, branch override (`POINT_OF_SALE`); new rows off by default; J1b's go-live rule; an inter-company draft only where the other company holds the module (L10) |
| RULES §7 books belong to companies | One order per company (S6); inter-company is a link found by `linkedCompanyId`, never by company type, consolidation or billing flags (L10); group price lists only through their own ADR-036 section (J10) |
| RULES §8 franchise | A franchise pair needs both companies to opt in (L10); group price lists reach a franchise only by opt-in (J10) |
| RULES §10 limits | Floor 0 % = nothing passes without approval (J2); a credit limit is NULL (no check) or a number, and 0 means no credit, never unlimited (CR1); the overdue days and minimum order value have no "unlimited" value either |
| PRINCIPLES 9 (connectors) | §5.7: every outside service on an ADR-037 port, each marked design or built with its owner and slice; Sales adds none built now |
| PRINCIPLES 10 (one job, one place) | Tax decided only in Accounts (L2); invoice timing in the packs (S23); one document pipeline (L4); customers only in Accounts (S1); invoices only in B (S2); approvals in AL-SHARED (S25); duty pairs system-wide (L8); Accounts prerequisites in one list (ACC-PRE) |
| PRINCIPLES 11 (decide at the source) | Delivery wording in the one ADR-018 amendment (L1); re-approval in the shared approval model (L7); inter-company stated once (L10); NO org-number rule in the pack (ACC-DOCOUT-TYPES) |
| PRINCIPLES 12 (sources) | §12 official sources with URL, quote and date; reference systems as concept references only; §8 Not verified; code at `6eb2610c` / `dc9a1842`; decisions by number |
| Product promise (D-120, `docs/product/mastery-and-precision.md`) | What you see is what you sign: "why this price" (PR19), order versions (SO8), pro-forma never a tax invoice (QT9); exact numbers (MP-5): VAT-inclusive prices computed by the server (ACC-SAL-PRICE-INCL), the line-source invariants; MP-7 a second person where money changes: active price lists, floors, holds, plans (S25); never lose work: invoice proposals and holds keep the order; no dead end: a one-person company uses the Owner rule (S12, D-209 C5) |
| Design system (`NeoERP-App/docs/design/`) | No screen is designed here; every Sales screen goes through the DS and page-anatomy rules at its slice's design step |
| Approved Inventory scope and INV-0 plan | §9.1; Delivery is Inventory's (S4, L1); reservations INV-4; customer-return move with the INV-0 Define; cost hidden by Inventory's value-read code (PR20) |
| Decided Purchase scope | Mirror rules kept: cross-service check (S14 = PUR S23), re-approval (L7 = PUR 7), duty pairs (L8 = PUR 13), Peppol ordering later (L12 = PUR 14), drop ship (L9 = PUR 16 plus the cost owner), inter-company (L10 = PUR 18, either side), group lists (J10 = PUR 10), goods in transit wording (DL10 = PUR 20) |
| Accounts B and document output | Nothing duplicated: §1 lists what B does; every change asked of Accounts is a row in ACC-PRE |
| Approved decisions | No silent reversal; J5 removed because B C-48 already decided it (S13) |
