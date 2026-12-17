# Independent verdict (Fable): Purchase scope draft, round 2

**Verdict: GAPS.** The module design is sound and the money design holds (one landed-cost role, GRNI only against a
posted receipt, PPV nets to zero, valuation off). No decision in §7.2 has to be reversed. But the draft is not ready
for Jabran as written: it predates PRINCIPLES 9 and 12 as they stand today, so it has no connector map (ADR-037), keeps
law and tax lines as "GK" in the body, carries one wrong Pakistan rule, misses Pakistan sales-tax withholding, and about
a quarter of its code citations have moved. One fix round by the lead (list in §6) closes all of it; no new review is
needed after that.

Read 2026-12-17. Draft: `docs/drafts/purchase-scope.md` at workspace `232863e4`. Code: BE `origin/develop` `ef98c813`
(the draft pins `086a16b79`, an ancestor); App `origin/develop` `e729997f9` (draft pins `f8fcffc50`). Read with
`git show` / `git diff` only. Web sources read with WebSearch and WebFetch on 2026-12-17.

**How to read the quotes.** Law text is quoted (under 15 words). Authority guidance pages and standards are
paraphrased with the section to open, not quoted. Norwegian, Swedish and Danish quotes are as returned by the fetch
tool from the official page; Pakistani quotes are from text I extracted from FBR's own PDFs. Rates and dates must be
re-read at plan/Define (PRINCIPLES 12).

Counts: **claims 27 CONFIRMED, 1 WRONG, 14 UNVERIFIABLE** (§1); **code citations: about 137 re-read, 25 moved, 2 gone,
2 mis-pointed** (§2).

## 1. Legal, tax, format and authority claims

### 1.1 Pakistan

Sources: Income Tax Ordinance 2001 amended to 30.06.2026 (ITO),
`https://download1.fbr.gov.pk/Docs/2026724177725705IncomeTaxOrdinanace2001.pdf`; Sales Tax Act 1990 updated to
30.06.2026 (STA), `https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf`; FBR
withholding rate card as per Finance Act 2026 (card),
`https://download1.fbr.gov.pk/Docs/202681113864992WithholdingTaxRatesCard2027.pdf`.

| # | Claim in the draft | Mark | Source and quote |
|---|---|---|---|
| PK1 | Income-tax withholding on purchases is taken at payment (MN7; §3 MN1 PK; C-13) | CONFIRMED | ITO s.153(1): "at the time of making the payment, deduct tax from the gross amount payable". It also covers advances ("including a payment by way of advance"), so a prepayment (MN1) is withheld too |
| PK2 | Base is gross including sales tax (C-13) | CONFIRMED | ITO, Division III reference: "gross amount payable (including sales tax, if any)" |
| PK3 | (not in the draft) yearly floors | CONFIRMED, add | ITO s.153(1)(a): "except where payment is less than seventy-five thousand Rupees in aggregate"; services: thirty thousand. Card: goods 5% ATL / 10% non-ATL for a company supplier; services and contracts have their own rates by type. Rates belong in the pack, not in Purchase |
| PK4 | s.73: purchases above the threshold paid in cash lose input tax; threshold "verify" (§3 "PK cash rule", C-29) | **WRONG in one part** | Amount confirmed, but the test is not per bill. STA s.73(1): "transaction exceeding value of fifty thousand rupees in aggregate to a single supplier" in a tax period (words added by Finance Act 2024); utility bills excluded. s.73(2): credit purchases must be "transferred within one hundred and eighty days of issuance of the tax invoice". C-29 flags "bills above the threshold"; it must sum per supplier per tax period, and the 180-day rule (a "verify" proposal in C-29) is law |
| PK5 | Input tax needs the supplier's STRN on the bill (§3 PO11 PK) | CONFIRMED, incomplete | STA s.7(2)(i): the buyer "holds a tax invoice in his name and bearing his registration number". So the invoice must carry **our** name and STRN: the order must give them to the supplier |
| PK6 | Input tax depends on the supplier's own return (GK) | CONFIRMED | STA s.8(1)(l): goods that "have not been declared by the supplier in his return" (from a date the Board notifies); s.8(1)(ca), (caa) for unpaid tax and CREST discrepancies |
| PK7 | Sales tax at import is claimable input tax (GK) | CONFIRMED | STA s.7(2)(ii): "holds bill of entry or goods declaration in his name" showing his registration number |
| PK8 | s.148 income tax at import depends on the importer type; minimum tax for commercial importers (GK) | CONFIRMED | ITO s.148(7): "shall be minimum tax on the income of the importer arising from the imports", not for an industrial undertaking importing for its own use. Card lists separate commercial-importer rates (3.5% / 6% ATL). Whether any part may enter stock cost stays an accountant question (ERP-Q1) |
| PK9 | FBR digital invoicing is the seller's duty (§3 MT8 PK, GK) | CONFIRMED | STA s.23(3): a registered person making a taxable supply is required "to issue electronic invoices" as the Board notifies |
| PK10 | The buyer receives only a PDF or printed invoice | UNVERIFIABLE | Sales Tax Rules chapter on integration not read. Check whether the buyer can read the supplier's invoice from FBR before fixing "typed or imported" as the only path |
| PK11 | Third Schedule goods carry a printed retail price (§3 SM3) | CONFIRMED | STA s.2(27): retail price "means the price fixed by the manufacturer" (or importer) |
| PK12 | Annex-H1 stock statement, SRO 55(I)/2025 (IX13) | UNVERIFIABLE | Only secondary reports found; the SRO text on fbr.gov.pk was not opened |
| PK13 | Credit-note window for input-tax adjustment (§3 RT2 PK) | UNVERIFIABLE | Not re-read (STA s.9 and Sales Tax Rules) |
| PK14 | Duty and import taxes are paid on the goods declaration by PSID (MN11, GK) | UNVERIFIABLE | Customs rules not read |
| PK15 | Retention (IX11 gives no number) | CONFIRMED, add | STA s.24: "retain the record and documents for a period of Six years", or longer while proceedings run. ITO s.174(3): "shall be maintained for six years after the end of the tax year" |
| PK16 | **Missing from the draft: sales-tax withholding by the buyer** | CONFIRMED (law), gap | STA s.3(7) and the Eleventh Schedule: a company buying from an active taxpayer withholds "1/5th of Sales Tax as shown on invoice" (1/10th from a wholesaler, dealer or distributor); from a non-active supplier "5% of gross value of supplies". C-13 has the code `PK-WHT-ST`, but §3 of the draft never names it |

Also seen in the STA and not in the draft (not judged, rule text not read): a "digital transport document" from the
Cargo Tracking System (s.2(9B)). GR5 should reserve a field for its number; the rule goes to ERP-Q1.

### 1.2 Norway

| # | Claim | Mark | Source |
|---|---|---|---|
| NO1 | Import VAT is self-assessed in the VAT return, not paid at the border (§3 PO25 NO, GK) | CONFIRMED | Skatteetaten, "Calculating and reporting VAT on goods imports", `https://www.skatteetaten.no/en/business-and-organisation/vat-and-duties/vat/foreign/import/calculating-and-reporting-vat-on-goods-imports/` (paraphrase: VAT-registered businesses calculate import VAT themselves and enter it in the VAT return). How duty is collected (forwarder or customs credit) was not confirmed |
| NO2 | Receiving e-invoices is a duty from 2030-01-01 (§3 MT8 NO) | CONFIRMED, incomplete | Skatteetaten, regulations fixed 2026-09-29, page dated 2026-09-30, `https://www.skatteetaten.no/en/rettskilder/type/uttalelser/uttalelser/forskrifter-til-lovendringer-om-digital-bokforing-og-e-fakturering/` (paraphrase: issue e-invoices from 2027-01-01; buyer's organisation number on the sales document from 2028-01-01; duty to receive and electronic bookkeeping from 2030-01-01; approved formats EHF Billing and Peppol BIS Billing 3.0 or later, plus the self-billing variants). The draft has only the 2030 date. Suppliers will send EHF from 2027 to every buyer that can receive |
| NO3 | EHF Billing 3.0 is Peppol BIS Billing 3.0 with Norwegian rules | CONFIRMED | DFØ, EHF Billing 3.0 v3.0.3, updated 2026-12-02, `https://anskaffelser.dev/postaward/g3/spec/current/billing-3.0/norway/` (paraphrase: EHF is implemented by implementing Peppol BIS Billing 3.0; a national rule requires the text "Foretaksregisteret" for limited companies) |
| NO4 | Invoice content | CONFIRMED | Bokføringsforskriften § 5-1-1, `https://lovdata.no/dokument/SF/forskrift/2004-12-01-1558`: number and date, the parties, "ytelsens art og omfang", time and place of delivery, price and due date, VAT; § 5-5-1: the buyer's voucher is the seller's sales document |
| NO5 | Retention (IX11 gives no number) | CONFIRMED, add | Bokføringsloven § 13, `https://lovdata.no/dokument/NL/lov/2004-11-19-73`: vouchers "skal oppbevares i Norge i fem år etter regnskapsårets slutt"; agreements ("avtaler som gjelder virksomheten, med unntak av avtaler av mindre betydning") and correspondence "tre år og seks måneder etter regnskapsårets slutt". So orders and agreements have a shorter legal period than bills and receipts. § 13 changes on 2027-01-01 (lov 19 juni 2026 nr. 39): re-read before build |
| NO6 | Reverse charge on services bought abroad (§3 PO11, pack codes) | UNVERIFIABLE | Skatteetaten page returned 404; not re-read |

### 1.3 Sweden

| # | Claim | Mark | Source |
|---|---|---|---|
| SE1 | Import VAT to Skatteverket in boxes 50, 60 and 48 (§3 PO25 SE) | CONFIRMED | Skatteverket, "Köpa varor från länder utanför EU", `https://www.skatteverket.se/foretag/moms/kopavarorochtjanster/inkopfranlanderutanforeu/kopavarorfranlanderutanforeuimport.4.361dc8c15312eff6fd37208.html` (paraphrase: a VAT-registered importer reports and pays import VAT to Skatteverket; base in field 50, output VAT in 60–62 by rate, deduction in 48; what is paid to Tullverket is part of the base). Fields 61 and 62 (12% and 6%) are missing from the draft's row |
| SE2 | Construction reverse charge (IX12) | CONFIRMED | Skatteverket, "Omvänd betalningsskyldighet inom byggsektorn", `https://www.skatteverket.se/foretag/moms/sarskildamomsregler/byggverksamhet/omvandbetalningsskyldighetinombyggsektorn.4.47eb30f51122b1aaad28000258292.html` (paraphrase: the buyer reports the VAT; applies to most construction services sold to construction businesses) |
| SE3 | Retention | CONFIRMED, add | Bokföringslagen 7 kap. 2 §, `https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/bokforingslag-19991078_sfs-1999-1078/`: "fram till och med det sjunde året efter utgången av det kalenderår" |
| SE4 | Svefaktura is not a target format (docout C-9, used by MT8) | CONFIRMED | SFTI, "Avförda meddelanden", `https://sfti.se/sfti/standarder/avfordameddelandenochhandledningar/avfordameddelanden.52834.html` (paraphrase: Svefaktura 1.0 withdrawn 2021-04-01, replaced by Peppol BIS Billing 3). Old agreements may still send it outside Peppol; inbound needs a "format not supported" path, not silence |
| SE5 | Intrastat arrivals above a threshold (IX6) | UNVERIFIABLE | SCB not read |

### 1.4 Denmark

| # | Claim | Mark | Source |
|---|---|---|---|
| DK1 | Import VAT on the VAT return, deductible (§3 PO25 DK) | CONFIRMED | Skattestyrelsen, "VAT and non-EU purchases", `https://skat.dk/en-us/businesses/vat/vat-on-international-trade/vat-on-sales-to-businesses/trading-with-non-eu-countries/buying-goods-and-services-in-countries-outside-the-eu` (paraphrase: import VAT is 25% of the customs value plus transport and insurance, entered as VAT on purchases abroad; Box A is for EU goods only) |
| DK2 | Retention | CONFIRMED, add | Bogføringsloven § 12 (LOV nr 700/2022), `https://www.retsinformation.dk/eli/lta/2022/700/pdf` (quote as shown in the search result for the law text, page itself not opened): "i 5 år fra udgangen af det regnskabsår, materialet vedrører". Erhvervsstyrelsen guide, updated 2026-03-05, `https://erhvervsstyrelsen.dk/vejledning-bogfoeringsloven` (paraphrase: purchase and sales vouchers are stored digitally; a PDF is not an e-invoice) |
| DK3 | NemHandel and OIOUBL 2.1 beside Peppol BIS (§3 MT8, docout) | CONFIRMED | Nemhandel, document strategy note of 2026-03-05, `https://nemhandel.dk/sites/default/files/2026-03/Dokumentstrategi_h%C3%B8ringsnotat_ERST_040326_alirodocs-a_WA.pdf` (paraphrase: OIOUBL 3.0 is cancelled; OIOUBL 2.1 stays until the move to Nemhandel BIS 4 in 2028–2029). It is a consultation note: dates can move |
| DK4 | (not in the draft) a registered bookkeeping system must **receive** e-invoices and answer them | CONFIRMED at guidance level | Erhvervsstyrelsen, guide for providers, v3, updated 2026-11-26, `https://erhvervsstyrelsen.dk/vejledning-vejledning-til-udbydere-af-digitale-standard-bogfoeringssystemer` ch. 6.1 (paraphrase: automatic sending and receiving in OIOUBL and Peppol BIS through Nemhandel; response documents carry the customer's acceptance or refusal; new requirements from 2027-03-01 and 2028-01-01). BEK nr 97/2023 bilag 2 itself was not opened: read it before build |

### 1.5 Formats

| # | Claim | Mark | Source |
|---|---|---|---|
| F1 | The e-invoice order reference BT-13 drives the automatic match (MT8) | CONFIRMED, incomplete | Peppol BIS Billing 3.0 (v3.0.22), `https://docs.peppol.eu/poacc/billing/3.0/syntax/ubl-invoice/tree/` and `.../bis/` §11.3 (paraphrase: an invoice must carry the buyer reference BT-10 **or** the order reference BT-13; the line can carry the order line id BT-132; header can carry contract BT-12, despatch advice BT-16, receiving advice BT-15). Many invoices will arrive with BT-10 only, and a line match needs BT-132. The draft uses BT-13 alone |
| F2 | Peppol BIS Ordering, despatch advice, catalogue, punch-out exist (§8 "not checked") | CONFIRMED | OpenPeppol, "Peppol BIS version 3" release page, `https://docs.peppol.eu/poacc/upgrade-3/` (paraphrase: Order 3.7, Order Response 3.3, Order Agreement 3.2, Order Change 3.2, Order Cancellation 3.0, Catalogue 3.5, Despatch Advice 3.5, Punch Out 3.3, Invoice Response 3.1). The page I read is the 2026-Q2 development release; pin the production release at Define |
| F3 | (not in the draft) Invoice Response | CONFIRMED | Same site, profile 63 v3.2, `https://docs.peppol.eu/poacc/upgrade-3/profiles/63-invoiceresponse/` (paraphrase: the buyer tells the seller the invoice status: AB, IP, UQ, CA, RE, AP, PD). This is the official channel for a match exception (decision 3) |

### 1.6 Accounting standards and the rest

| # | Claim | Mark | Source |
|---|---|---|---|
| A1 | IAS 2: cost of purchase includes freight, duty and non-recoverable taxes (S1, S14, S18) | UNVERIFIABLE in detail | `https://www.ifrs.org/issued-standards/list-of-standards/ias-2-inventories/` shows only the summary (all costs of purchase and costs to bring stock to its location). The standard text needs an IFRS account |
| A2 | IAS 21: GRNI is monetary, rate differences go to profit or loss (S15) | UNVERIFIABLE | The free page does not state it. ERP-Q1 |
| A3 | Finland and Iceland rows (import VAT, FI construction reverse charge) | UNVERIFIABLE | Not re-read; outside the first market group |
| A4 | Reverse charge on services from abroad, SE and DK | UNVERIFIABLE | Not re-read |
| A5 | "VAT on goods not yet delivered is not deductible" (S13, §8) | UNVERIFIABLE | Not re-read per country |
| A6 | "No ordering duty for private businesses" (decision 14) | UNVERIFIABLE for SE, DK, PK | The Norwegian rules read (NO2) put the duty on invoices only |
| A7 | Reference-system behaviour (SAP, Dynamics, Business Central, Odoo, Visma and others) | UNVERIFIABLE | No vendor document read; the draft says so. Under PRINCIPLES 12 these may illustrate, never justify |
| A8 | PK provincial sales tax on services (service orders, PO17) | UNVERIFIABLE, gap | Not in the draft; STA s.3(7) excludes provincially taxed services, so the buyer-side rule sits in provincial law, which was not read |

## 2. Code facts on `origin/develop`

All cited files were compared between the draft's pin and today (`git diff --stat 086a16b79 origin/develop`). Only
four cited files changed. The quoted content still exists in every case; the line numbers do not.

| Citation | Status | Now |
|---|---|---|
| Every `accounts-c.md` line (`C:234-235`, `:260`–`:293`; 23 distinct lines, used about 60 times) | **STALE: moved +68** | A 68-line amendment was inserted at line 13 (2026-12-16, person ids). `C:234-235` → `302-303`; C-5 `263` → `331`; C-7 `265` → `333`; C-13 `271` → `339`; C-20 `284` → `352`; C-25 `289` → `357`; C-27 `291` → `359`; C-28 `292` → `360`; C-29 `293` → `361` |
| `accounts-b.md:439` (C-48) | **STALE** | `:498` |
| `accounts-a4.md:140` (C-18 auto-reverse) | **STALE** | `:173` |
| `backlog:242` (GRNI to Purchasing) | **STALE: gone** | Line 242 is an App connectivity item. The GRNI owner row is `docs/backlog.md:252` |
| `backlog:277` (Annex-A) | **STALE: gone** | Line 277 is a demo-data decision. The tax-return decision is `docs/backlog.md:287` |
| `standard-roles.md:296` for "the Owner gets every code" (§4 Rights) | Mis-pointed | `:296` is the reserved Purchasing roles row (right for §1). The Owner rule is `standard-roles.md:40` and `:75` |
| `roadmap:128-129` as the source for "the access point" (§2.14, decision 14) | Superseded | Those lines are the vendor choices D-121/D-123/D-125. L-442 and ADR-037 replaced them: own access point, direct route |
| `accounts-docout.md:212` (C-21) and `:203` (C-12) | Lines correct, content superseded in part | Both still name a vendor adapter and webhook (D-123, D-124). ADR-037 D8 is the current design |
| `accounts-packs-2026-2.md:1107` for foreign-services reverse charge (§3 PO11) | Weak | `:1107` is the NO VAT account list (it does carry codes 81 and 83 for import). It is not a source for SE, DK, FI or IS services |
| `accounts-approval-limits.md` (`:29-34`, `:43`, `:47-49`, `:333`) | OK | File changed only after line 780 |
| `EntitlementCatalog.kt:15`, `:30-31`, `:37-38`, `:181-186`, `:199-204`; `V41:11-12`, `:127-130` | OK | Unchanged |
| `Endpoints.kt:48-54`, `:123-137`; `V31__c_payables.sql:598`, `:644-648`; `V48__approval_stand_ins.sql:9-21`; `MachinePostingService.kt:39-52`; `EntitlementService.kt:528-531` | OK | Unchanged |
| ADR-018 (`:24`–`:137`), ADR-021 `:79`, `:101`, ADR-022 (`:7`–`:324`), ADR-023 `:26`, `:59` | OK | Unchanged |
| `account-roles.csv:29`, `:40`; `se-bas.csv:82`, `:122`; packs `:250`, `:267`, `:279`, `:283`, `:461`, `:617`, `:647`, `:669-670` | OK | Unchanged |
| `accounts-e.md:69-70`, `:88`, `:265`; `accounts-f-design.md:47`; `own-journal-switch/decisions.md:21-22`; `standard-roles.md:46-53`, `:368` | OK | Unchanged |
| Workspace: `roadmap:28`, `:139`, `:141`, `:147`, `:151`, `:207`, `:228`, `:230`; INV lines; `large-customer-roadmap.md:7`, `:11`; `RULES.md` §7, §8 | OK | `RULES.md` §7 is lines 121–127, §8 from 150 |

One content conflict found while checking: S16 and the §5.1 return row send the landed-cost share of returned units
to `INVENTORY_ADJUSTMENT`. The INV-0 plan's final list (J3 note) took review N3: that freight goes to its own
expense account, not the shrinkage account (`docs/agents/inventory/inv-0-plan.md`, final list, item 4 note). The two
files now disagree.

## 3. PRINCIPLES 9–12 and ADR-037

**Principle 9 and ADR-037 (connectors): not met.** The draft never names ADR-037 or a connector, and it still
describes Peppol as "on the access point" with the vendor-choice lines as its source. Every outside service Purchase
touches already has a port in ADR-037 D8, so the fix is a table, not a design:

| Purchase feature | Port (ADR-037 D8) | Note |
|---|---|---|
| Order e-mail (PO6), reminders (PO13) | `MailSender` | Cited through docout C-12 only |
| Peppol order, order response, despatch advice, catalogue (IX1–IX3, GR10) | `EInvoiceFormat` (generic over document type; D8 already names "purchase-scope IX1–IX3") and `EInvoiceTransport` per network | Direct route; no vendor |
| Inbound e-invoice match and Invoice Response (MT8, F3) | `EInvoiceTransport.fetchInbound`, owned by document output | Purchase adds no transport |
| Exchange rates (PO12, MT10) | `ExchangeRateSource` | |
| Customs entries and payments (PO25, MN11) | `CustomsDeclarant` | |
| Intrastat (IX6) | `TradeStatisticsReporter` | |
| Supplier register and VAT-id checks (SM9, SM10) | `BusinessRegisterLookup` | D8 lists NO, SE, DK, FI, IS and VIES. **FBR STRN and ATL status (IX8) is missing there**: add it in ADR-037, not in Purchase |
| Sanctions and risk data (SM12), punch-out (RQ8) | New ports when built | Say so in the row |
| Order PDF (PO6), spreadsheet import (IX9) | Our own library interfaces (principle 9 "libraries too") | One shared import and PDF path, not a Purchase copy |

**Principle 10 (one job, no duplicated knowledge): four places to fix.**
1. *A second amount rule beside approval limits.* Decision 4's "below a company amount, no Accounts approver" is
   written as a C rule. Who may pass what amount is the approval-limits model's knowledge (AL). Put the cap in AL
   as a policy of the bill kind, or record in AL why it cannot be; do not grow a second threshold in C. The draft
   itself lists this as not checked (§8).
2. *Re-approval on change* (decision 7) and *carry-over from an approved requisition* (decision 6) are general
   approval behaviour that Sales orders and journals will need too. Define them once in the shared approval model.
3. *Separation-of-duties links* (decision 13): Inventory's J4 solved the same kind of question with default roles.
   One system-wide list of conflicting duty pairs (in `standard-roles.md`), with Purchase contributing its pairs,
   not a Purchase-only settings screen.
4. *Who hides cost on the one Receipt.* Purchase adds a price-read code (S20); Inventory has a value-read code (INV
   decision 18). The stock receipt is Inventory's document and shows Purchase's expected unit cost. State the one
   rule that hides it. Blind receiving (GR13) is a setting on Inventory's Receipt, so it lives with Inventory's
   settings (review N4 moved blind counting the same way).
Also reuse, not copy: the number series (PO2 "same pattern as C's") and the import flow (IX9).
Landed cost, GRNI, approvals engine and the receipt entitlement check are each in one place: good.

**Principle 11 (decide at the source): three points.**
- *Release words.* The draft uses "v1" on about 110 lines, following `design-brief-common.md` "Words for
  releases" (2026-11-21). D-114 replaced that: scope is "built now" or "later feature (backlog)". Fix the words in
  the draft **and** in `design-brief-common.md`, or the next scope repeats it.
- *Retention.* IX11 should point to one retention table per country in the packs (numbers in §1: NO 5 years and
  3 years 6 months, SE 7, DK 5, PK 6), used by every module.
- *Order facts the law needs* (our tax ids on the order, PK5 and NO2) belong in the document-output snapshot rule,
  for sales and purchase documents alike.

**Principle 12 (facts from sources): not met as the rule now reads.** The draft marks law and practice lines "GK"
and keeps them in the body of §3. The rule (widened 2026-12-17, L-500) wants an official source or a move to "Not
verified". §1 above supplies sources for 27 lines; the 14 unverifiable ones go to §8 of the draft and out of the
§3 cells. Reference-system claims stay in "Not verified" and leave the "Why" columns. Code pins must be refreshed
(§2). The volume figures are already marked as assumptions: fine.

**Product fit.** No conflict found with `RULES.md` §3, §7, §8 (one order per company; franchise opts in), with
ADR-018 as amended by INV decision 8, or with the approved Inventory scope, apart from the N3 account above.

## 4. The open decisions (§7.2)

"Jabran" = product, money or approved scope. "Lead" = follows from approved sources or is a safe default the lead
can record.

| # | Decision | Recommend | One-line reason | Whose |
|---|---|---|---|---|
| 1 | ADR-018 wording: stock receipt is Inventory's Receipt | Yes | Jabran already approved it as INV decision 8 ("this changes ADR-018"); only wording is left | Lead |
| 2 | Period-end accrual on `ACCRUED_PURCHASES`, person-posted | Yes, lines carry dimensions | Books are right either way; no new posting client | **Jabran** |
| 3 | Out-of-tolerance bill posts with a payment hold | Yes; the releaser is not the order's buyer | The liability and VAT are real; the hold stops the money. Later feature: tell the supplier by Invoice Response (F3) | **Jabran** |
| 4 | Touchless posting of matched bills | Yes, three-way only, off by default, with the earlier Fable conditions; add: e-invoices only when the sender's network id matches the supplier's tax id and the invoice's bank account equals the approved one | Those two checks stop a forged invoice from riding a real order. The cap belongs in approval limits (§3) | **Jabran** |
| 5 | Stock-line commitments only with "control stock purchases" | Yes | Matches how ADR-022 measures available budget; stays behind stage 2 | **Jabran** |
| 6 | One approver in the base feature; bands and budget in the add-on | Yes, with the requisition carry-over | Two people on every purchase is the floor; what is sold as an add-on is a product call | **Jabran** |
| 7 | Re-approval of changed orders | Yes; also when prepayment terms, currency or ship-to company address change | Stops "approve small, raise later"; follows from S9 | Lead |
| 8 | "No order, no pay" off / warn / refuse | Yes, off by default | A setting with a safe default | Lead |
| 9 | Over-delivery refused by default | Yes, with per-unit-group tolerance for weight and length goods | A setting with a safe default | Lead |
| 10 | Group purchase agreements through an ADR-036 section | Yes (b), after the section is accepted | It moves the company boundary and carries a personal number for sole proprietors | **Jabran** |
| 11 | Simple RFQ built now | Yes, late in the order (PUR-3b) | Small; auditors ask for the comparison | Lead |
| 12 | `SUPPLIER_PORTAL` renamed, default off | Yes | Nothing was sold under it; the name claims Accounts' data | Lead |
| 13 | Extra separation-of-duties links warn by default | Yes, defined system-wide (§3) | Small companies cannot split roles; the report shows it | Lead |
| 14 | PDF and e-mail first, Peppol ordering later | Yes, but build the order snapshot to map to Peppol Order now (stable order-line ids for BT-132) | No ordering duty in the Norwegian rules read; the port already covers orders | Lead |
| 15 | Price from agreement, list, last price; flag, no extra approval | Yes | The order approval already sees the price | Lead |
| 16 | Drop ship with Sales, subcontracting with Manufacturing | Yes | Matches the approved Inventory placement | Lead |
| 17 | Import shipments built now, off by default | Yes, **and decide MN11 with it** | Pakistan is in the first market group and its import taxes are paid on the goods declaration, not on a supplier bill; PUR-13 without MN11 leaves PK importers on a workaround | **Jabran** |
| 18 | Inter-company orders: marker only | Yes | Same line as approved INV-4b | Lead |
| 19 | Receipt from an e-invoice or despatch advice is a draft | Yes | A supplier's document must not post our stock; it narrows approved Inventory wording, so it needs his yes | **Jabran** |

Jabran's: **2, 3, 4, 5, 6, 10, 17, 19** (plus J1 and J3, asked in the INV-0 plan). The lead can settle the other
eleven and record them.

## 5. Gaps for a large Nordic or Pakistan buyer

Already in the draft and placed right: three-way match (MT4), blanket orders (AG1), purchase approvals and budget
check (PO3, MN5, gated on ADR-022 stage 2), landed cost (MN2, MN3), supplier portal (later feature), inter-company
marker (PO24), requisitions, RFQ, returns, prepayments, import shipments.

| Gap | Place | Reason |
|---|---|---|
| Pakistan sales-tax withholding by the buyer (PK16) and the ATL status of the supplier at order time | **Should be in scope** | Law (Eleventh Schedule). The payment side exists in C; the order must show the expected net payable and warn on a non-active supplier, whose rates double |
| s.73 test per supplier per tax period, and the 180-day rule (PK4) | **Should be in scope** (C-29 and E, with a warning on the order) | The current per-bill wording is wrong against the Act |
| Our legal name and tax ids on every order (PK STRN and NTN; NO organisation number), and the text "quote order number and line on the invoice" | **Should be in scope** (PO6) | PK input tax and the Norwegian 2028 rule both depend on what the supplier prints (PK5, NO2) |
| Line-level e-invoice matching: BT-132 order line, BT-12 contract, BT-16 despatch advice; a path for invoices with only BT-10 | **Should be in scope** with MT8 | BT-13 alone matches the header, not lines (F1) |
| A buyer reference per requester or cost centre, printed on orders and used to route invoices without an order | **Should be in scope** (small field) | BT-10 is the alternative the standard allows; it feeds the attest flow (LG8) |
| Norway inbound e-invoices before 2030 | **Should be in scope** for the Norway launch (already docout C-27); correct the reason | Suppliers must send EHF from 2027-01-01 to buyers that can receive (NO2) |
| Invoice Response and OIOUBL response documents to the supplier | **Should be in scope for a Danish go-live**, owned by document output; Purchase supplies status and reason | A Danish registered system must answer received e-invoices (DK4, read the BEK first) |
| Charges paid without a supplier bill (MN11) | **Should be in scope with PUR-13** for Pakistan | See decision 17 |
| Multi-currency | Later feature in Accounts (5.9), but a **go-live gate** for any importing customer | Orders carry the fields; nothing foreign can be received or billed before 5.9 |
| Attachments on requisitions, quotes, orders and agreements | **Should be in scope as soon as the attachments slice exists**; name the dependency | Auditors ask for the quote behind an award; Norwegian law keeps agreements 3 years 6 months (NO5) |
| Retention periods per country with numbers | **Should be in scope** (source-level table, §3) | IX11 has no numbers |
| Pakistan provincial sales tax on services for service orders (A8) | **Should be in scope** as a §3 row once read | Service buyers in Sindh and Punjab withhold provincial tax; not verified |
| Goods in transit by Incoterms (GR12) | Later feature, keep; the close row covers it | Year-end cut-off for importers is handled by the manual accrual list until then |
| Quality inspection at receipt (GR8) | Later feature, keep | The Returns location (GR4) covers quarantine first |
| Retention money, milestone orders (PO18, PO19) | Later feature, keep | Construction only |
| Supplier rebates (AG5) | Later feature, keep | Needs an accrual design |
| Contract orders for recurring services without receipts (rent, subscriptions) | Later feature (PO15) | Two-way match and the attest flow cover them first |
| Self-billing (MT13) | Later feature, keep | Norway lists EHF self-billing as an approved format (NO2), so it has an official route when built |
| Supplier portal (IX4) | Later feature, keep | Peppol order response gives suppliers a standard channel first |
| Inter-company sales side, drop ship | Later feature with Sales, keep | Needs the Sales document |

## 6. Changes the draft must take

1. **Sources (principle 12).** Replace "GK" on every law and tax line with the sources in §1, or move the line to
   "Not verified". Fix the Pakistan s.73 row (per supplier per tax period; 180 days) and tell the Accounts lead about
   C-29.
2. **Add Pakistan sales-tax withholding** (Eleventh Schedule) to §3 and to the order's expected net payable; add
   the ATL warning at order time.
3. **Norway dates.** §3 MT8 NO: issue 2027-01-01, buyer's organisation number 2028-01-01, receive 2030-01-01;
   formats EHF and Peppol BIS Billing 3.0.
4. **Connector table (principle 9, ADR-037).** Add the table from §3 of this verdict; remove "access point (roadmap:128-129)";
   ask for FBR STRN and ATL status to be added to `BusinessRegisterLookup` in ADR-037.
5. **Release words (D-114).** Replace "v1" by "built now" and "Later" by "later feature (backlog)", here and in
   `docs/agents/design-brief-common.md`.
6. **Refresh code pins** to BE `ef98c813`: every `accounts-c.md` line +68, `accounts-b.md:498`,
   `accounts-a4.md:173`, `backlog:252` and `:287`, `standard-roles.md:40` for the Owner rule.
7. **Align with INV-0 on N3:** landed-cost share of returned units goes to the charge type's expense account, with
   `INVENTORY_ADJUSTMENT` only as fallback (S16, §5.1).
8. **One place for each rule (principle 10):** touchless cap in approval limits; re-approval and carry-over in the
   shared approval model; duty pairs system-wide; one rule for hiding cost on the Receipt; blind receiving with
   Inventory's settings.
9. **E-invoice matching:** BT-132, BT-12, BT-16 and the BT-10-only path in MT8; Invoice Response as a later feature
   (in scope for Denmark, owner document output).
10. **Order content:** our legal name and tax ids and the "quote our order number and line" text in PO6; a buyer
    reference field.
11. **Decision 17:** ask MN11 together with import shipments. **Decision 4:** add the two identity checks.
12. **Decision list:** mark 2, 3, 4, 5, 6, 10, 17, 19 as Jabran's; record the lead's answers for the other eleven
    in §7.1.

Brief: unclear or missing — none.
