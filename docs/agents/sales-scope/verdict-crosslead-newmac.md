# Cross-lead final verdict (new Mac, Fable): Sales scope

**Verdict: GAPS — 1 HIGH, 13 MEDIUM, 12 LOW.** The design holds: customers, invoices and credit notes stay in
Accounts B, the stock move stays on Inventory's Delivery, pricing is Sales', tax and sending are decided in one place.
No "already built" claim is contract-only (the HIGH of Purchase does not repeat; §1). **It is not ready for Jabran
yet:** one legal rule that shapes the invoicing slice is missing (H1), one of the ten questions is already decided by
him (M12), and one rests on incomplete facts (J6, H1). One fix round by the old Mac closes the list; I then re-check
only the changes.

Read 2026-12-17 (PRINCIPLES 12, workflow §5, L-508, L-515). Scope: `docs/drafts/sales-scope.md` at WS `892dc8e`
(unchanged at WS head `0a78c05`). Code: BE `origin/develop` at the scope's pin `6eb2610c` and at today's head
`98886f97` (docs-only commits since); App `origin/develop` `e729997f9`; `git show` / `git grep` only, no Gradle.
Web: official pages only, read 2026-12-17 by three fact-check seats (Opus); the load-bearing ones were opened again
by me (marked **re-read**). Law text is quoted short; vendor and guidance pages are paraphrased with the page to open.

## Fix list

| # | Level | Finding | Fix |
|---|---|---|---|
| H1 | **HIGH** | **No invoice-timing law anywhere in the scope**, yet IN3 (collective invoicing "weekly or monthly"), IN2 (invoice "for prepaid orders"), IN8 and J6 are written for all countries. The law differs per country (§2 "Invoice timing"): **Pakistan** wants the tax invoice at the time of supply, one per supply, real-time, linked to the e-Bilty; **Norway** wants it at the latest one month after delivery and bans a VAT invoice before delivery; **EU / SE / DK** set the 15th of the next month for intra-EU supplies and limit summary invoices to one calendar month | Add one pack rule per country, owned by Accounts (L2's place): latest issue date after delivery, longest collective period, invoice before delivery allowed or not. IN3: off for PK taxable supplies (IN4 "deliver and invoice" is the PK path); bounded by the pack rule elsewhere. IN2 / SO14: in NO the prepayment is asked with the pro-forma (QT9), never an invoice. IN8 / RP3: add "deliveries past the legal invoice date" as a refusal-free warning and a close row. Rewrite J6 with these facts (§4). Add the sources to §12 |
| M1 | MEDIUM | The Accounts work Sales needs sits in Sales' own §5.2 and §6.1. L-514 / L-515 / L-517 decided: one list, in `accounts-roadmap.md` § "Accounts prerequisites for Purchasing and Inventory" | Add the Sales rows there (rename the section "… Purchasing, Inventory and Sales"), each with size, risk and owner as the section now has: **ACC-SAL-API** (B §7.19 in steps: customer reads and quick add before SAL-1; open items before SAL-3; invoices before SAL-5; credit notes before SAL-6), **ACC-SOURCE-APPROVAL** (the B side of C-48; `sourceApproval` has 0 hits in code), **B-REF**, the tax proposal (M6), prices including VAT (M7), line source types (M5), document output types, a reminders-and-interest row, recurring invoices if J7 = A. §5.2 and §6.1 then point there |
| M2 | MEDIUM | Approvals. §2.16 says "AL built"; policies exist for three kinds only and the shared storage was decided today (**D-196**, AL-SHARED). §8 still lists "no step below the floor" as open. J2's floor (a % per role) and J3's hold settings are thresholds kept in Sales' own settings; D-196's amount is in company currency and "no service keeps an amount in its own settings" | Cite D-196. State: (a) no `SALES_*` kind opts in to `autoPassBelow` (D-196 C1; turning it on is Jabran's); (b) "inside the floor" creates no approval item, it is a pricing rule, and every such pass is recorded and reported like D-196 C6 (RP6 does this); (c) a change to a floor, a hold setting, a commission plan or an **active price list** follows the D-196 C5 change pattern (one proposes, another confirms, step-up), because loosening it removes the control. The leads record (b) and (c) once beside D-196; not a Jabran question. Add to §13: RULES §10, "floor 0 % = nothing passes without approval"; a credit limit is NULL (not set) or a number, and 0 means no credit, never unlimited |
| M3 | MEDIUM | SO5 (reservations, available-to-promise) and SO20 (special orders) need Inventory's reservation model. The Inventory scope puts it in **INV-4** ("Sales orders reserve with Sales", INV §4.6). §6.1 names INV-0 to INV-3 and INV-9 only | Add INV-4 (reservation model and a reserve / release call per order line) to §6.1 and §2.16, before SAL-3 |
| M4 | MEDIUM | RT2 returns goods "through Inventory at the original cost". The INV-0 contract reserves a purchase-return move (added for Purchase S16) but **no customer-return move or event** (INV-0 plan §3.6 events table: receipt, delivery, purchase return, the two reversals) | Name it in §5.2: a goods-in from the customer with its own document type, the original Delivery line id, the Returns location, and `inventory.sales_return.posted`. Say which event reverses COGS: Inventory's own return document, before the credit note exists (ADR-018 "from its own delivery and return events"). I add the move to INV-0 when you post |
| M5 | MEDIUM | B §7.19 was written when the delivery was Sales': one header source (`sourceDocumentType: "DELIVERY"`, key `SALES_DELIVERY:…`) and an untyped `sourceLineId`. Now an invoice may cover many Deliveries (IN3), its stock lines point to **Inventory's** Delivery lines, its service lines to Sales' confirmation lines (DL2), and drop-ship lines to neither. The invariant "each stock invoice line points to exactly one posted Delivery line" (§6.2) has no rule for kit lines (PR16: one invoice line, several component Delivery lines) or drop-ship lines | In ACC-SAL-API: the header source is Sales' invoice proposal (its id makes the idempotency key); each line carries a source type beside `sourceLineId`. In §6.2: word the invariant for the three line kinds and say how a kit line maps |
| M6 | MEDIUM | L2, TX1 and SO12 rest on "Accounts' tax determination (`TaxCalculator`)". It does not exist: B §7.19 takes a `taxCodeId` the caller chose, C-12 defaults only the PK second code, ADR-037 lists `TaxCalculator` as "Partly (Accounts tax codes)", and tax classes are "Not started" (INV-0 plan §2.1 P9, PACK-INV). §5.7 also names `BusinessRegisterLookup` (VIES, for TX2) and `MailSender` (QT2, SO10) in the present tense; ADR-037 is "Docs only: nothing is built" and no port has a hit in `services/` or `shared/` | Add to ACC-SAL-API a tax-proposal read (item tax class, customer tax profile, countries, date → code, second code, rate). Add to §6.1: PACK-INV tax classes before SAL-3; the ADR-037 slices for `MailSender` (slice 2) and `BusinessRegisterLookup` with the VIES adapter, each with its owner. Mark §5.7 "ADR-037 design, not built" |
| M7 | MEDIUM | PR2 sells from price lists **including VAT** (built now, SAL-1). B lines take a net `unitPrice` and compute the tax; nothing in B takes a gross price. Sales would back-compute the net, so the shelf price and the invoice total can differ by rounding (MP-5: money is computed by the server only) | Decide it at the source: a "prices include tax" flag on the B document, in ACC-SAL-API; or state that VAT-inclusive lists wait for it |
| M8 | MEDIUM | Inter-company direction differs. Purchase decision 18 and Purchase §4: the buying company's order marks the pair and "the other company's **sales order** is created automatically only with Sales". Sales IC1, SO21, L10: the sale drafts the sister's **purchase order** | Cover both starts in SAL-11, or record one between the leads. Add: nothing is drafted when the sister company lacks the other module (RULES §3; a franchise may hold its own agreement, §8); a franchise pair needs both companies to opt in (RULES §7: no company reaches another's ledger); the pair is found by `linkedCompanyId`, never by `company_type` |
| M9 | MEDIUM | Drop ship (SO19, L9 = Purchase decision 16) has "no stock move". Then Inventory posts no COGS (S3) and nobody posts the cost of the goods sold; neither scope says who does | Leads pick once, in both scopes: the supplier bill line posts straight to cost of sales with the order line's dimensions and the sale is billable from the supplier's confirmation (SAP's documented pattern), or a pass-through receipt and delivery in a drop-ship place (Business Central and Dynamics 365 pattern), which keeps GRNI, COGS and the invariants unchanged |
| M10 | MEDIUM | "No vendor document was read" (§8), but D-82 asks each proposal to name its reference systems, and the Purchase verdict (M7) asked for official pages. Where the pages differ from the draft: L11, J6, J8, J2 (§2 "Industry practice") | Cite the pages in J2, J3, J6, J7, J8, L9, L10, L11. **L11:** a hard-coded search order matches no reference system (Business Central: lowest price wins; SAP and Dynamics 365: a set sequence with an optional lowest-price switch). Make it a company setting with those two modes (default: most specific wins, an offer only if lower); a single fixed order is a money rule and would be Jabran's |
| M11 | MEDIUM | S22 calls "sellable from the first slice" settled by INV-0 J1. J1 named Inventory and Purchasing only, and its own text says the kind of a new row "is a pricing call, which is yours". SAL-1 (customer data and one price list) has no document a customer can use. L3 adds rows (`COMMISSIONS`, `DROP_SHIP`) without a kind | One line inside J1: "Sales follows the Inventory rule (J1); it becomes sellable at <slice>; new rows <list> are included, off by default". Recommend the flip at the first slice with a document (SAL-2). Add a gate row beside INV-G1 in BE `hosting-and-go-live-requirements.md` naming SALES |
| M12 | MEDIUM | **J5 is already decided.** B C-48 ("Jabran 2026-10-09, ADR-018 approval rule") is option A word for word, and the scope's own S13 lists it as settled. Asking again risks two answers | Move J5 to §7.2: "Sales builds the invoice-proposal approval step that fills `sourceApproval`". Nine questions remain (§4) |
| M13 | MEDIUM | Pakistan returns and corrections: RT3, RT4, RT9 and DL9 know only the 180-day window. Two more rules are in force: a credit note to an **unregistered** buyer needs the Commissioner's prior approval (STR r.20(3) proviso, PDF p.42); an issued e-invoice may be cancelled or edited only within 72 hours, after that with prior approval (STGO 01 of 2026, `download1.fbr.gov.pk/Docs/2026331133557466STGO01of2026.pdf`); both re-read by me | Add both to the §3 PK rows and to RT3 / RT4 / DL9 as states Sales shows (the rule stays with Accounts 5.4, PK-CANCEL). Returns from walk-in buyers in PK are a credit kept or refunded, with the tax effect decided by ERP-Q1 |
| L1 | LOW | Stale line cites: `roadmap:228` (ERP-Q1 is G.10, now line 293); `inv-0-plan.md:468-472`, `:130`, `:148`, `:462`, `:469` (J1–J5 are in §5; P13 in §2.1; G9 in §2.2) | § and heading anchors across plan files (L-513). Note BE head `98886f97` |
| L2 | LOW | Pakistan citations: the "all Tier-1 retailers shall integrate" words are the **STA s.23(6) proviso**, not r.150Q (r.150Q(1) says the chapter applies to all registered persons); the QR rule is r.150R(4)(e); s.23(3) is Finance Act 2024, s.23(5)–(6) and the e-Bilty proviso Finance Act 2025, only the FBR-number wording of s.23(1) is 2026 and it applies "from the time as notified by the Board"; the 180 days are in r.22(4) only, not STA s.9; who must integrate and from when is SRO 1852(I)/2025 | Correct PK-3, PK-4, PK-5, PK-8 in §12 |
| L3 | LOW | S10 is "settled" on ADR-037 D8a, which says "verify". The old Tier-1 POS chapter (XIV-AA) was omitted by SRO 69(I)/2025; POS and Digital Invoicing are now one chapter, and Finance Act 2026 changed the Tier-1 definition | Move S10 to §8 until the POS Define re-reads Chapter XIV; tell the ADR-037 owner |
| L4 | LOW | Nordic citations: the Norwegian duty is **bokføringsloven § 10 (2)** (LOV-2026-06-19-39, in force 2027-01-01 by FOR-2026-06-19-1154); FOR-2026-09-29-1933 only sets the formats. It covers sales to bookkeeping-obliged buyers, not consumers; until 2029-12-31 the parties may agree another electronic format. EI8: the org number is for bookkeeping-obliged buyers, followed by "MVA" when VAT-registered. DK-K1: § 64 is the technical rule, § 65 the trades; the DKK 10 m limit is from skat.dk. DK-F1 § 62 is for intra-EU supplies (domestic reverse charge is §§ 59–60) | Correct P:NO2 use, EI8, DK-K1, DK-F1 |
| L5 | LOW | §8 items now confirmed on official pages: SE food VAT 6 % from 2026-04-01; SE B2B e-invoicing voluntary; EU transport evidence (Implementing Regulation 282/2011 Art. 45a); PK s.153(3) proviso (not minimum tax for a company that manufactures the goods or a listed company); DK BEK 97/2023. Still open: NO 2027 rates (committee majority only), "Svefaktura withdrawn" (P:SE4; the authority only recommends Peppol BIS), repeal of Lag 2007:592 | Move the confirmed ones out of §8 with their sources |
| L6 | LOW | `SALES_BUDGET_CONTROL` is named "Credit and budget checks", but S19 says no budget ever blocks a sale | L3: rename to "Credit checks" |
| L7 | LOW | DL10: "Incoterms deciding when control passes". Same wording error as Purchase F1 (L-523): Incoterms set where risk passes, not ownership or revenue | Reword; name ERP-Q1 for the revenue date |
| L8 | LOW | No row for a walk-in or one-time customer (a counter sale before POS exists; unregistered buyers in Pakistan). Accounts roadmap 5.4 names "walk-in handling" as a must (Jabran 2026-12-04) | Place it (CU or SO row) and link 5.4 |
| L9 | LOW | Smaller interface lines: the order line needs the ship-from stock location (B's line takes `stockLocationId`); Intrastat data (commodity code, net mass, destination, delivery terms) must be captured on the delivery even though TX6 is Accounts E's; CM4 names a Payroll pay element nobody checked with the Payroll owner | One sentence each; CM4 to §8 until the old Mac's Payroll confirms the input |
| L10 | LOW | RULES §1 (nobody signs up) is not in §13: CU10 (portal) and QT7 (online acceptance) bring outside people in. §13's §7 row does not name the three franchise flags | Add both lines to §13 and to the backlog rows |
| L11 | LOW | Wording: §1 says the four internal controllers are "all under …/internal/" (two sit in `events/` and `postings/`); QT9 should say a pro-forma must not look like a sales document or tax invoice (NO § 5-2-6; PK "not more than one tax invoice") | Reword |
| L12 | LOW | For the lead, outside Sales (add to §10): accounts-roadmap 5.3 gives the Norwegian **receiving** date as 2030-01-01, but the new § 10 (2) covers receiving too and is in force 2027-01-01 (2030-01-01 is part I § 7 (4)): re-read. DK: OIOUBL 3.0 was cancelled (Nemhandel notice 2026-01-14), 2.1 stays, Nemhandel moves to Peppol BIS 4; registered bookkeeping systems must send and receive OIOUBL and Peppol BIS (BEK 97/2023 Bilag 2); books are zero-rated from 2027-07-01 (Lov 1001 of 2026-11-17). FI reduced rate 13.5 % from 2026-01-01. EU from 2030-07-01: invoice within 10 days for intra-EU supplies (EI7 row). PK STA s.73 (bank-channel rule) for receipts | List them |

## 1. Code facts

Checked with `git show 6eb2610c:<path>`; all hold unless marked.

| Scope claim | Result |
|---|---|
| Catalogue:32 `SALES`, `implemented = false`; :37-38 EEA note; :96 `EU_SALES_LISTS`; :190-197 six Sales features | Holds |
| V41:121-126 six Sales rows; :123 `POINT_OF_SALE` BRANCH | Holds |
| V26:11-13 currency note; :71 `credit_limit`; :382 single-currency CHECK | Holds |
| Four internal controllers only (`BooksStateController.kt:24`, `MachinePostingController.kt:30`, cost centres, events) | Holds. `git grep "internal/accounts/receivables"` in `services/`: 0 hits, so B §7.19 is **not built**, as the scope says. Two of the four sit in sub-folders (L11) |
| `Posting.kt:346` `ApprovalOrigin { ACCOUNTS, SOURCE_DOCUMENT, RECEIPT }` | Holds. `sourceApproval`: 0 hits in main code, as the scope says |
| `AccountsDomainEventWriter.kt:30`, `:32`, `:33` (posted, fiscal changed, credit note posted) | Holds. `accounts.sales_invoice.rejected` (B §5.5) is only a comment in `ArDocumentDraftService.kt:539`; Sales needs it and §6.1 does not list it (M1) |
| `FiscalProvider.kt:14`; `FiscalRegistrationService.kt:49` "Always false in M5" | Holds |
| `Endpoints.kt:48-54`, `:134` | Holds |
| `standard-roles.md:46-48`, `:49-53`, `:297-298` | Holds |
| ADR-018 `:23`, `:25`, `:29`, `:39`, `:40`, `:48`, `:49`, `:53`, `:55`, `:65`, `:96`, `:98`, `:137` | Holds |
| B `:420-426`, C-2 `:445`, C-11 `:455`, C-16 `:460`, C-21 `:465`, C-24 `:468`, C-35/36 `:485-486`, C-39 `:489`, C-41–43 `:491-493`, C-45–48 `:495-498`, §5.5 `:1043-1058`, §7.19 `:2386-2434`, B-REF `:222`, B-FBR `:277` | Holds |
| AL `:23` (`CUSTOMER_REFUND`), `:47` (L-6) | Holds |
| ADR-037 `:377-389`, `:419`, `:431-445`; ADR-021 `:78`, `:85`; ADR-022 `:122`, `:260`; `accounts-f-design.md:47` | Holds |
| App `docs/master-roadmap.md:151-163` at `e729997f9` | Holds |
| `roadmap:121`, `:139`, `:140`, `:142`, `:147`, `:152` | Holds |
| `roadmap:228` (ERP-Q1) | **Moved**: line 228 is now the prerequisites table header; ERP-Q1 is G.10, line 293 (L1) |
| `inv-0-plan.md:468-472` (J1–J5), `:130`, `:148`, `:462`, `:469` | **Moved** after today's rounds: J1–J5 are in §5 (the decided line is 531) (L1) |
| INV `:222`, `:225`, `:243`, `:305`, `:312`, `:470`, `:486`, `:631`, `:632`, `:635`, `:636`, `:646`, `:650`, `:837` | Holds |

**"Built" claims against code.** Every "With Accounts (built)" row was grepped in main code: refunds (`ar_refunds`, 21
files), advances (`CUSTOMER_ADVANCES`, 25), write-off (39), settlement discount (25), payment references (23), tax
point date (20), PK credit-note window (`creditNoteTaxWindowDays`), `retail_price` on lines (11),
`CREDIT_LIMIT_EXCEEDED`, `PK-ST-WHT-BY-CUST`, `CUSTOMER_REFUND` (22), `source_line_id` (21), statement and write-off
controllers. All are code. None is contract-only. Not in code, and the scope says so: B §7.19, `sourceApproval`,
B-REF (`buyerReference`, `orderReference`: 0), `linkedCompanyId` (0). Not in code, and the scope reads as if they
were there (M2, M6): the ADR-037 ports (`MailSender`, `BusinessRegisterLookup`, `EInvoiceFormat`,
`EInvoiceTransport`, `ExchangeRateSource`, `PosFiscalUnit`, `TaxCalculator`: 0 hits each) and approval policies for
any Sales kind.

## 2. Outside facts

Read 2026-12-17. **re-read** = opened by me as well as the fact-check seat.

### Invoice timing (missing from the scope; H1)

| Country | Rule | Source |
|---|---|---|
| NO | Sales document as soon as possible, at the latest one month after delivery: "snarest mulig og senest en måned etter levering" (§ 5-2-2). Monthly invoicing: within fifteen working days of the next month (§ 5-2-3). Invoicing before delivery only for the listed services, up to one year (§ 5-2-6) | Bokføringsforskriften, `https://lovdata.no/dokument/SF/forskrift/2004-12-01-1558` (**re-read**) |
| SE | No general deadline; intra-EU goods and listed services by the 15th of the next month ("senast den femtonde dagen i den månad som följer"); advance payments must be invoiced; collective invoices allowed inside those limits | Mervärdesskattelagen (2023:200) 17 kap. 14–19 §§, riksdagen.se (URL as the scope's SE-F1) |
| DK | Intra-EU supplies by the 15th of the next month (momsloven § 52 b); a separate invoice for a prepayment (§ 52 a); a collective invoice only when the VAT falls due in the same month (momsbekendtgørelsen § 58 stk. 6) | retsinformation.dk, lov `eli/lta/2024/209`; BEK `eli/lta/2023/1435` |
| EU | Art. 222: by the 15th of the month after the chargeable event for intra-Community supplies; Art. 223: summary invoices for one calendar month. From 2030-07-01: 10 days (Directive (EU) 2025/516) | Publications Office, CELEX 02006L0112-20250414; 32025L0516 |
| PK | "issue a serially numbered tax invoice at the time of supply of goods"; "not more than one tax invoice shall be issued for a taxable supply"; invoice linked to the e-Bilty when goods are transported; time of supply is delivery or payment, whichever is earlier (s.2(44)) | STA s.23(1) and provisos, PDF p.60–61, the scope's STA URL (**re-read** in the PDF) |
| PK | A real-time electronic invoice for every taxable supply (r.150S(1)); "provisions of this Chapter shall apply to all registered persons" (r.150Q(1)); Annex-C "shall be auto-filled from the electronic invoices" (r.150R(5)) | STR Chapter XIV, PDF p.105–106, the scope's STR URL (**re-read**); dates per class of person in SRO 1852(I)/2025, `download1.fbr.gov.pk/SROs/2025924149054920SRO1852.pdf` (all registered persons by 2025-12-31) |

### The scope's own claims

| Id | Result | Note |
|---|---|---|
| NO-K2 (credit note), NO-V1, NO-V2, NO-B2G, NO-K1 | Confirmed | NO-K2 **re-read**. NO-K1: the regulation does not name the format; Skattedirektoratet sets it |
| P:NO2 as used in §3, EI8 | Partly | Duty: bokføringsloven § 10 (2), "skal utstedes i elektronisk fakturaformat", sales to other bookkeeping-obliged parties; receiving "tilsvarende" (`lovdata.no/dokument/LTI/lov/2026-06-19-39`, **re-read**); in force 2027-01-01 (`lovdata.no/dokument/LTI/forskrift/2026-06-19-1154`, **re-read**). Org number: "skal kjøpers organisasjonsnummer alltid angis", § 5-1-2, in force 2028-01-01 (**re-read**). L4 |
| NO-R | Partly | 2026 rates confirmed on skatteetaten.no; 2027 unchanged is a committee majority (Innst. 3 S (2026–2027)), final vote not seen |
| SE-F1, SE-EU1, SE-R | Confirmed | Food 6 % from 2026-04-01 (skatteverket.se), back to 12 % on 2028-01-01 |
| SE-B2G | Partly | § 4 confirmed, but the parties may agree another standard; B2B is voluntary (inquiry due 2027-11-30) |
| SE-K1 | Partly | SFL 39 kap. 4, 7, 8 §§ and SKVFS 2021:17 from 2027-01-01 confirmed; the repeal of Lag 2007:592 not opened |
| DK-F1, DK-R, DK-EU1, DK-B2G | Confirmed | BEK 1435/2023 still in force as far as retsinformation shows; § 62 is intra-EU only. OIOUBL 2.1 is still the Nemhandel format (3.0 cancelled) |
| DK-K1 | Partly | § 64 technical, § 65 trades; DKK 10 m on skat.dk (L4) |
| EU-1 to EU-7 | Confirmed | Art. 138(1)(b) and (1a): the buyer's VAT number and a correct recapitulative statement are conditions of the exemption, so the TX2 check is load-bearing. Art. 45a (transport evidence) exists (L5) |
| PK-1, PK-2, PK-6, PK-7, PK-10 | Confirmed | Further tax covers unregistered **or** non-active buyers. s.153: "from the gross amount payable (including sales tax, if any)" |
| PK-3, PK-4, PK-5, PK-8 | Partly | Right in substance, wrong in rule numbers and years (L2); s.9 has no 180 days; r.22(4) has |
| Annex-C (asked in my brief; the scope only names it) | Confirmed | STR r.18(3) and r.150R(5); form substituted by SRO 578(I)/2025 |
| PK walk-in CNIC rule | No value-threshold rule found in the current s.23(1)(b); NIC or NTN is required only for a manufacturer's or importer's supply to an unregistered distributor | Supports L8; roadmap 5.4 holds the pack rule |
| P:F1 (BT-10 or BT-13) | Confirmed | Peppol rule PEPPOL-EN16931-R003, docs.peppol.eu (**re-read**) |
| FI, IS | Rates only | FI 25.5 %, reduced 13.5 % from 2026-01-01 (vero.fi); FI buyer's right to an e-invoice (act 241/2019 § 4); IS 24 % (skatturinn.is) |

### Industry practice (official vendor pages; paraphrased)

| Topic | What the pages say | Against the draft |
|---|---|---|
| Price search (L11) | Business Central: the lowest price with the highest allowed line discount wins (`learn.microsoft.com/en-us/dynamics365/business-central/sales-how-record-sales-price-discount-payment-agreements`, **re-read**). Dynamics 365: a "find next" switch per trade agreement (`…/dynamics365/commerce/tasks/base-price-trade-agreements`). SAP: a configured access sequence, first valid record, optional best-price exclusion (learning.sap.com, condition technique) | **Differs** (M10) |
| Override floor (J2) | Only the Dynamics 365 Commerce call-centre cap with workflow approval is close (`…/dynamics365/commerce/price-settings`); Business Central has approval workflows but no floor (`…/business-central/across-use-workflows`) | Our own control; say so |
| Credit hold (J3) | Business Central warns only (`…/business-central/sales-how-register-new-customers`); Dynamics 365 blocks by rule, holds and releases, exposure = balance, deliveries, open orders (`…/dynamics365/finance/accounts-receivable/cm-sales-order-credit-holds`) | Matches |
| Delivered, not invoiced (J6) | Dynamics 365: cost to a deferred account at the packing slip and, as an option, accrued revenue against "receivable, not invoiced", both reversed automatically by the invoice (`…/dynamics365/finance/general-ledger/sales-order-posting`, **re-read**). Business Central: only cost, on interim accounts (`…/business-central/design-details-accounts-in-the-general-ledger`). SAP: event-based revenue recognition at goods issue | **Differs**: no page shows a hand-checked month-end revenue journal; the option exists, it is just not the documented norm. Say why (Inventory posts COGS at delivery, INV decision 8; no automatic posting from Sales) |
| Commission (J8) | Dynamics 365 posts it at the invoice (same page, **re-read**); NetSuite offers "paid in full" as an option (docs.oracle.com NetSuite help, commission eligibility); SAP sends it to HR or payables | **Differs** on the default; option B covers it |
| Invoice run (IN3), recurring invoices in receivables (J7), drop ship (L9), inter-company (L10), returns at original cost (RT2) | Documented in Business Central and Dynamics 365 (`…/sales-how-to-combine-shipments-on-a-single-invoice`, `…/accounts-receivable/set-up-process-recurring-invoices`, `…/sales-how-drop-shipment`, `…/supply-chain/sales-marketing/direct-deliveries`, `…/intercompany-how-manage-intercompany-inbox`, `…/sales-how-process-sales-returns-orders`) | Match, with M8 and M9 |
| Second approver for a sales invoice (J5) | Optional everywhere | Our rule is stricter by Jabran's decision (C-48); no change |

Not opened: most help.sap.com pages (script-rendered), Tripletex help (403), the Business Central commission report.

## 3. Product fit

- **RULES §3:** holds. M11 (when Sales may be in an agreement) and M8 (the sister company's entitlement) are the gaps.
- **RULES §7:** one order per company holds. IC1 must not key on `company_type`, `consolidates_into_parent` or
  `billing_mode`; a franchise pair needs both sides to opt in (M8, L10).
- **RULES §8:** J10 is right to make group price lists opt-in for a franchise.
- **RULES §10** (as edited today, `907c435`): J2's day-one floor of 0 % fits "0 = nothing without approval". Not
  stated for the credit limit, the overdue days or the minimum order value (M2).
- **RULES §1:** not checked in §13 (L10).
- **PRINCIPLES 9:** the port map is right; it reads as built and is not (M6).
- **PRINCIPLES 10 / 11:** tax in one place and one document pipeline are right. Three things are decided locally
  that belong at a source: the Accounts prerequisites (M1), the approval mechanics (M2, D-196), the invoice-timing
  rule (H1, in the packs).
- **Product promise:** MP-5 exact numbers (M7); MP-7 a second person where money changes: a mass price-list change
  has none (M2 c); MP-2 no dead end: checked for J2, J3 and J5 in a one-person company, and the Owner rule of S12
  covers them.
- **Approved decisions:** no silent reversal found. J5 would re-ask a decided rule (M12). S22 stretches J1 (M11).
- **Design system:** nothing to check; no screen is drawn.

## 4. Decisions for Jabran

| # | Real decision for him? | Note |
|---|---|---|
| J1 base vs add-on | Yes | Add the M11 line (when Sales is sellable, the kind of the new rows) |
| J2 price changes | Yes | Add: who may change a floor or an active price list, and how (M2 c) is the leads'; say that the floor is our own control, with the nearest reference (M10) |
| J3 credit hold | Yes | Sourced (Dynamics 365, Business Central). Rename the add-on (L6) |
| J4 order approval | Yes, but it follows from J2 = A and J3 = A | Ask it as one line after those two |
| J5 invoice approval | **No. Already decided** (C-48, Jabran 2026-10-09; S13) | To §7.2 (M12) |
| J6 delivered, not invoiced | Yes, **after a rewrite** | Today it rests on incomplete facts. Add: the legal invoice dates (H1), so option C is not lawful as a habit in NO or PK and option B is close to PK law; that the reference systems automate this (M10); that the revenue date itself is ERP-Q1's. Keep A as the recommendation, per country |
| J7 recurring invoices | Yes | Sourced (Dynamics 365 keeps them in receivables) |
| J8 commissions | Yes | Say that "earned at invoice" is the documented default and "on payment" the option (M10) |
| J9 offers built now | Yes | Free goods stay gated on the tax rule (§8) |
| J10 group price lists | One line only | Purchase decision 10 (decided by Jabran today) set the route; PRINCIPLES 11. Ask "same as Purchase decision 10?" |

Moved the other way: **L11** becomes a company setting, or it is his (M10); **S22** becomes a line in J1 (M11).
After the fixes: nine questions, J4 and J10 as one-liners.

## 5. Interfaces

| With | Mismatch | Fix |
|---|---|---|
| Inventory | Reservations need INV-4, not listed | M3 |
| Inventory | No customer-return move or event in the INV-0 contract | M4 (I add it) |
| Inventory | Kit line against the one-Delivery-line invariant | M5 |
| Inventory | Order-link check (S14) | Matches INV-0 plan §3.3 ("Sales' Delivery later follows the same shape") |
| Inventory | Delivery reversal (DL9) | Matches `inventory.delivery.reversed` |
| Accounts B | One header source and untyped line source | M5 |
| Accounts B | No tax-proposal call; tax classes not started | M6 |
| Accounts B | No gross-price input | M7 |
| Accounts B | `accounts.sales_invoice.rejected` not consumed | M1 |
| Accounts (roadmap) | Sales' prerequisites not in the one shared section | M1 |
| Approval limits (D-196) | "AL built"; floors and settings outside the model | M2 |
| Purchase | Inter-company direction | M8 |
| Purchase | Drop-ship cost posting has no owner | M9 |
| Purchase | Special orders need reservations | M3 |
| Purchase | Goods in transit: Purchase decision 20 (Jabran, yes) uses "risk has passed" | L7 |
| Document output | Other document types; e-mail port not built | M1, M6 |
| Payroll | Commission pay element not confirmed | L9 |

## 6. Gaps for a large Nordic and Pakistan customer

Only what a source supports:

1. Invoice timing per country (H1).
2. Pakistan returns to unregistered buyers and the 72-hour correction window (M13).
3. Walk-in or one-time customers before POS (L8; Accounts roadmap 5.4).
4. A second person on mass price changes (M2 c; MP-7; Business Central keeps price lists Draft until activated).
5. Cost of drop-shipped goods (M9).
6. Norway from 2028: sales documents must be sent to a bookkeeping-obliged buyer (bokføringsforskriften § 5-2-1 (4),
   read by the fact-check seat, not by me): one line for document output.

Not gaps: blanket orders, rebates, group exposure, carriers and the portal are placed as later features with reasons.

## 7. "Not verified" list

- **Load-bearing:** revenue date for delivered goods (J6, SAL-8): keep the ERP-Q1 gate, and name it as a condition of
  SAL-8 in §6.2. The e-Bilty rule (s.40C) is load-bearing for the SAL-4 and SAL-5 plans in Pakistan; the s.23 proviso
  that links it to the invoice is confirmed. "No vendor document was read" is load-bearing under D-82 (M10).
- **Now confirmed, move out:** L5.
- **Should move in:** S10 (L3); the Payroll input for commissions (L9).
- **Not load-bearing for the scope:** NO 2027 rates, FI and IS detail, OSS, loyalty accounting, cash rounding, the
  volume figures.

## What I did not do

No Gradle, no test run, no App screen check. Most SAP pages could not be opened. I did not re-read Purchase's `P:`
sources beyond P:NO2 and P:F1.
