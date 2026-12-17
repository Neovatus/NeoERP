# Cross-lead final verdict (new Mac, Fable): Purchase scope, round 3 + Jabran's §7.3 decisions

**Verdict: GAPS — 1 HIGH, 9 MEDIUM, 10 LOW.** The design holds: one landed-cost role, GRNI only against a posted
receipt, one receipt check across the two services, approvals in the shared model. **No §7.3 decision rests on a wrong
fact, and none conflicts with Inventory J1–J5. No re-ask of Jabran is needed.** Two decided rules need a tightening the
lead can record and tell him (M3, M4), and one new scope question is recommended (M1). One fix round by the old Mac
closes the list; I then re-check only the changes.

Read 2026-12-17 (PRINCIPLES 12, workflow §5, L-508). Scope: `docs/drafts/purchase-scope.md` at WS `5164115`.
Code: BE `origin/develop` at the scope's pin `ef98c813` and at today's head `6eb2610cf` (7 commits later, BE #117);
App `origin/develop` `e729997f9`; `git show` / `git grep` only, no Gradle. Web: WebFetch and WebSearch, 2026-12-17.
I formed this view before opening `review-1-opus.md` and `verdict-fable.md`; what they already settled is not repeated.
Law text is quoted (short); guidance pages, standards and vendor pages are paraphrased with the page to open.

## Fix list

| # | Level | Finding | Fix |
|---|---|---|---|
| H1 | **HIGH** | §1 says "The Accounts side is already built for Purchasing". It is a contract, not code: C-27's service API, GRNI bill lines and C-28's `sourceApproval` are not built, and GRNI is not a control kind in code (§1 below) | Reword §1, MN10 ("C built"), the §2.14 rows marked "Built"; add §6.1 rows: C slice SC8's service API for PURCHASING (supplier quick add before PUR-1; bills before PUR-5; debit notes before PUR-6; `sourceApproval`), GRNI and `LANDED_COST_CLEARING` as protected control kinds (the column is `VARCHAR(16)`), agreed with the Accounts lead and INV-0's ACC-STOCK-LINES |
| M1 | MEDIUM | S13 keeps an early supplier invoice as a draft outside the books. For an importer that is the normal case, yet decision 17 builds import shipments while goods in transit (GR12) and letters of credit stay later; S13 says GR12 is later "as Inventory placed it", but INV L9 says "With Purchase". The two §8 items under it are load-bearing (§7 below) | State the pay-before-receipt path (C-15 payment on account, C-25) and the month-end list in S13; correct the L9 wording; settle the bookkeeping-timing rule per country with ERP-Q1 before PUR-5's plan; **ask Jabran one new question:** goods in transit with PUR-13? Recommend yes |
| M2 | MEDIUM | A purchase return moves stock value out with one person: Purchase registers only `PURCHASE_REQUISITION` and `PURCHASE_ORDER`; INV-0 G9 needs an approved source or an approve code on every stock-value change | Add approval kind `PURCHASE_RETURN` (Standard two-person, 4.11 flag), so Inventory's return move is covered by its source; reserve the return move in the INV-0 contract (§5 below) |
| M3 | MEDIUM | Decision 3: a held bill is released only by "someone other than the buyer". In a one-person company nobody can release it, and the default is an exact price match: a dead end (MP-2) | Record that the release follows J5's decided sentence ("an absolute own-work bar never deadlocks: last-resort Owner approval with a reason"), T3, audited, in RP12. Tell Jabran; no re-ask |
| M4 | MEDIUM | Decision 4: for a bill typed in Accounts, the typist takes the approver's place. `INVENTORY.RECEIPT.CREATE` goes to the Finance Manager and the Accountant by default ("Receive and bill"), so one person can confirm the delivery and enter the bill that posts by itself | Add to decision 4's conditions: the person who entered the bill is neither the receiver nor the buyer; otherwise the bill waits for an approver. Tell Jabran; no re-ask |
| M5 | MEDIUM | "The cap lives in approval limits as a policy of the bill kind": bills are not an approval-limits kind today, and the shared model refuses a band with no step. §8 still calls this unknown; INV-0 G9 already closed it | State both facts; one decision at the approval-limits source, shared with INV-0e (the old Mac's L-510 M1 asks the same from the other side); add the new kind and the model change to §6.1 |
| M6 | MEDIUM | RULES §10 says "`0` in the data means unlimited". Purchase adds a touchless cap, tolerances (0 %), a re-approval % (0 %) and blanket limits, and §13 does not check §10. Read through §10, a cap of 0 fails open | State once: these are NOT NULL, `>= 0`, with no "unlimited" value; 0 = none. Same rule INV-0 §8 decided for auto-post limits; put the sentence at the source (PRINCIPLES 11) |
| M7 | MEDIUM | Decisions 2, 3, 4, 6 and lead items 9, 15 rest on industry practice, and the scope cites no official page for any practice (§8 "no vendor document was read"). PRINCIPLES 12 and workflow §4 ask for the named systems with official sources | Add the rows R1–R6 of §2 below to §12, as illustration of the concept, not as a copy |
| M8 | MEDIUM | S1 (bill price difference moves into stock and COGS) is Inventory valuation built in a Purchase slice. The scope does not say which companies get it; INV decision 9 keeps PPV as a cost in Inventory's first round, so the invariant "PPV nets to zero" is wrong for a company without PURCHASING unless S1 applies to all | State that S1 applies to every company with valuation on once built (it is valuation, not a Purchasing feature), name the inventory-service change in PUR-5, and scope the invariant |
| M9 | MEDIUM | Pakistani importers between INV-3 and PUR-13: INV-0 J3's stopgap is "a bill to a customs supplier record", but C-20 refuses a PK input-tax bill without the supplier's STRN (`accounts-c.md:352`), and the evidence is the goods declaration, not an invoice (STA s.7(2)(ii)) | Add a go-live gate row: a Pakistani importer goes live only with MN11 (PUR-13 and Accounts D's bank-out line), or after the stopgap passes an end-to-end test. Accounts D is roadmap 5.6 (`accounts-roadmap.md:144`) and does not name the landed-cost bank-out line: add it |
| L1 | LOW | Every `INV:N` citation (about 60) is 3 lines low since WS `ca90ca7`; the INV-0 plan anchors moved; `C:` lines are +3 at today's BE head (§1) | Re-pin |
| L2 | LOW | DK1: the cited skat.dk page gives the return field, not "25 % of the customs value plus transport and insurance"; DK3: a newer note of 2026-05-18 exists; PK2: the words are in s.153(1) itself | Fix the three rows in §12 |
| L3 | LOW | Pakistan pack notes missing: Eleventh Schedule rows 5–13 (80 % and "whole" rows) and its exclusion clauses; row 4 now also binds associations of persons and individuals (Finance Act 2026); s.73's netting proviso; ITO s.148(7A); GR5's field is the e-Bilty of STA s.40C | Add to the §3 PK rows as pack data |
| L4 | LOW | No release map per feature (INV-0 §3.5 has one), so J1's go-live gate cannot be applied; SM, RP, SV, IX9–11 map to no feature | Add: which slice releases each of the six features; unmapped groups are module-only |
| L5 | LOW | Decision 6 carry-over: a request that names no supplier | State: no carry-over unless the approved request named the supplier |
| L6 | LOW | LG8 (attest flow) is "With Accounts" but no Accounts roadmap or backlog row exists (`grep -i attest`: none) | Add the backlog row with the cost-centre owner resolver |
| L7 | LOW | §8 stale: the A2 close checklist and the no-step band are answered in the INV-0 plan (§6 there) | Close both |
| L8 | LOW | RULES §8, arrangement 3: a franchise with its own agreement | ADR-036 section: the member's own agreement must include PURCHASING; the parent's switch never entitles it |
| L9 | LOW | `GOODS_RECEIPT` is checked "at the receipt's branch" on a machine call, but the library checks BRANCH features at "the person's trusted branch" (`Endpoints.kt:50`) | PUR-0 contract line: the internal endpoint resolves the receipt's branch itself, fresh |
| L10 | LOW | Small interface points (§5 below, rows 4–8) | One line each |

## 1. Code facts

About 95 cited lines re-read at `ef98c813`. **All BE and App citations are right at the pin.** Checked:
`EntitlementCatalog.kt:15`, `:31`, `:199-204`; `ADR-018:24`, `:27-33`, `:39-41`, `:47-49`, `:53-61`, `:65-67`,
`:76-83`, `:89-98`, `:137`; `accounts-c.md:302-303`, `:328-333`, `:335-337`, `:339`, `:352-353`, `:356-361`;
`Endpoints.kt:48-54`, `:123-137`; `V31__c_payables.sql:598`, `:644-648`; `V48__approval_stand_ins.sql:9-21`;
`MachinePostingService.kt:39-52`; `EntitlementService.kt:528-531`; `accounts-docout.md:151-156`, `:160-161`,
`:169-170`, `:174`, `:203`, `:205`, `:212`; `accounts-approval-limits.md:27-34`, `:43-49`, `:333`;
`standard-roles.md:40`, `:46-53`, `:75`, `:296`, `:368`; `ADR-022:7`, `:30`, `:122`, `:192`, `:199-205`, `:220-221`,
`:236-237`, `:259`, `:324`; `ADR-021:79`, `:101`; `ADR-037:377-378`, `:384`, `:387-389`, `:419`;
`accounts-e.md:69-70`, `:88`, `:265-268`; `accounts-a4.md:173`; `accounts-b.md:498`; packs `:250`, `:267`, `:279`,
`:283`, `:461`, `:617`, `:647`, `:669-670`, `:1107`; `account-roles.csv:29`, `:40`; `se-bas.csv:82`, `:122`;
`accounts-f-design.md:47`; App `master-roadmap.md:170-182`, `module-sequence.md:22`, `:36-43`, `:61`. WS:
`accounts-roadmap.md:139`, `:141`, `:147`, `:207`, `:228`, `:230`; `backlog.md:252`, `:287`;
`large-customer-roadmap.md:7`, `:11`; `RULES.md:56`, `:121`, `:154`; `leads.md:5220`, `:5892`.

**Wrong (H1).** "The Accounts side is already built for Purchasing" (§1), "C built" (MN10) and "Built" in §2.14:
- accounts-service has four internal controllers only: `internal/BooksStateController.kt`,
  `internal/CostCentresInternalController.kt`, `internal/events/AccountsEventsController.kt`,
  `internal/postings/MachinePostingController.kt`. `git grep` in `services/accounts-service/src/main/kotlin` finds
  **0** hits for `sourceApproval`, `receivedValue` and `payables/suppliers`.
- `application/service/payables/bill/BillRules.kt:58`: "Not here (reported): GRNI lines (SC8)".
  `delivery/http/payables/bill/BillBodies.kt:18`: "fields of slices not built yet (GRNI) are refused".
- C's own slice table, `accounts-c.md:1485` (SC8): the service API and GRNI lines, with "the `GRNI` control-kind
  row, `allowed_modules` and account reclassification deferred together to the first Purchasing/Inventory checkpoint".
- `V10__a1_journals.sql:51-53`: the control kinds are AR, AP, BANK, TAX, INVENTORY, PAYROLL, INTERCOMPANY; the column
  is `VARCHAR(16)`, too short for `LANDED_COST_CLEARING`. `account-roles.csv:29`: GRNI has control `none`.
The columns exist (`V31:598`, `:644-648`), which is all the cited lines show. The payment side is in code: C-29's
`paymentChannel` (`PaymentApprovalService.kt:327`) and the withholding code `PK-WHT-ST`
(`packs/2026.1/tax-codes.csv:17`).

**Moved.**
- `docs/drafts/items-inventory-scope.md` gained 3 lines at line 6 in WS `ca90ca7` (2026-12-17 07:51 +0100), before
  round 3 was committed. So every `INV:N` is 3 low: decision 1 is `:870` (cited `:867`), decision 6 `:910`,
  decision 8 `:926` (cited `:923`), decision 9 `:978` (cited `:975`), decision 14 `:1012`, decision 18 `:1039`,
  decision 20 `:1049`, decision 22 `:1062`; §2.8 boundary `:188-189`; I23 `:243`; L9 `:262`; S14 `:286`; S18 `:290`;
  P2 `:299`; P14 `:311`; C8 `:325`; C9 `:326`; R11 `:343`; §3.9 S2 `:397`; §5 purchase-returns row `:637`; invariant
  row `:837`. The content at the new lines says what the scope says.
- `docs/agents/inventory/inv-0-plan.md` (edited after round 3): J1 is `:486` (cited `:440`), J3 `:510` (cited
  `:465`), the final list `:661-685` (cited `:597-612`), the N3 note `:545-546` and `:679-680` (cited `:498-499`,
  `:611-612`).
- At today's BE head `6eb2610cf`, `accounts-c.md` has 3 more lines from line 34, so every `C:` line is +3 there
  (C-27 is `:362`); `accounts-approval-limits.md` is +3 after line 431 (`:333` holds). Right at the named pin.

## 2. Outside facts

Re-verified by me on 2026-12-17 from the official page or the authority's own PDF:

| Id | Result | What I read |
|---|---|---|
| NO2 | **Confirmed** | Skatteetaten page dated 2026-09-30: "Fra 1. januar 2027 skal bokføringspliktige utstede elektronisk faktura"; buyer's organisation number "fra 1. januar 2028"; "Plikten til å motta elektroniske fakturaer innføres fra 1. januar 2030"; EHF and Peppol BIS Billing, "versjon 3.0 eller nyere" |
| NO1 | Confirmed | Skatteetaten guidance (paraphrase): VAT-registered businesses work out import VAT themselves and enter it in the VAT return. Duty collection: not on the page (stays in §8) |
| NO5 | Confirmed | Bokføringsloven § 13 (lovdata.no): "fem år etter regnskapsårets slutt"; "tre år og seks måneder"; footnote "Endres ved lov 19 juni 2026 nr. 39 (i kraft 1 jan 2027)". New: § 7 is amended by the same act from 2030-01-01 |
| SE1 | Confirmed | Skatteverket guidance (paraphrase): a VAT-registered importer reports and pays import VAT to Skatteverket; fält 50 (base), 60–62 (output VAT by rate), 48 (deduction); what is paid to Tullverket is in the base |
| SE3 | Confirmed | Bokföringslagen 7 kap. 2 §: "fram till och med det sjunde året" |
| DK1 | **Partly** | skat.dk page: import VAT is reported in "Moms af varekøb i udlandet" and deducted as input VAT. The base formula (25 % of customs value plus transport and insurance) is **not on that page** (L2) |
| DK3 | Confirmed, newer source | nemhandel.dk lists a later note, `Hoeringsnotat-dokumentstrategi-18052026_WA.pdf` (2026-05-18): the move from OIOUBL to Peppol is kept. I did not open either PDF; OIOUBL 3.0 cancelled is from search results only |
| DK4 | Confirmed (guidance) | Erhvervsstyrelsen guide v3, updated 2026-11-26, ch. 6.1 (paraphrase): the system must send and receive e-invoices, e-credit notes and the relevant response documents automatically, in OIOUBL and Peppol BIS through Nemhandel. It does not name the response types; the BEK stays in §8 |
| F1 | Confirmed | Peppol BIS Billing 3.0.22 §11.3.1–11.3.2 (paraphrase): an invoice must carry the buyer reference or the order reference; the order line reference BT-132 may be used only when the header carries an order reference |
| F3 | Confirmed | BIS Invoice Response 3.2, profile 63: AB, IP, UQ, CA, RE, AP, PD |
| PK4 | **Confirmed word for word** | STA (FBR text to 30.06.2026) s.73(1): "exceeding value of fifty thousand rupees [in aggregate to a single supplier in a tax period], excluding payment against a utility bill"; footnote 737 "Words inserted by Finance Act, 2024"; s.73(2) "within one hundred and eighty days of issuance of the tax invoice". New: a proviso treats approved netting between the same two parties as payment (Finance Act 2021) |
| PK16 | Confirmed, with additions | Eleventh Schedule: row 1 Active Taxpayers "1/5 th of Sales Tax as shown on invoice"; row 2 wholesaler, dealer or distributor 1/10th; row 4 "5% of gross value of supplies" from persons other than Active Taxpayers. Row 4's agent is now "Companies, association of persons and individuals" ("added through Finance Act, 2026"). Rows 5–13 (advertisement: whole; lead, coal, waste paper, plastic waste, gypsum: 80 %) and the exclusion clauses are not in the scope (L3) |
| PK5, PK7 | Confirmed | STA s.7(2)(i) "in his name and bearing his registration number"; (ii) "holds bill of ent[ry]…" |
| PK6 | Confirmed | STA s.8(1)(l) "have not been declared by the supplier in his return" |
| PK9 | Confirmed | STA s.23(3) "to issue electronic invoices". New: a s.23 proviso requires "linkage of the tax invoice with the e-Bilty generated under section 40C" |
| PK1, PK2 | Confirmed | ITO s.153(1): "including a payment by way of advance"; "gross amount payable (including sales tax, if any)" |
| PK8 | Partly | s.148 read; sub-section (7A) makes the tax a minimum tax for **every** importer of edible oil, packaging material, paper and board, and plastics. The (7) words did not extract |

Not re-verified by me (the FBR PDF text layer is partly encoded, or the page was not opened): PK3 floors and rates,
PK11, PK15, SE2, SE4, NO3, NO4, DK2, F2. They stand on the earlier verdict's reading.

**Industry practice the scope relies on, with official pages (M7).** Concepts, not copies:

| Id | Practice | Supports | Official page (read 2026-12-17) |
|---|---|---|---|
| R1 | Two- and three-way matching with price tolerances per company, vendor and item; a line outside tolerance waits for approval | MT3–MT6, decision 3 | Microsoft Learn, Dynamics 365 Finance, "Accounts payable invoice matching overview" (updated 2026-09-01; paraphrase: an invoice line outside the price tolerance can be saved and waits until it is approved for posting or the vendor corrects it), `https://learn.microsoft.com/en-us/dynamics365/finance/accounts-payable/accounts-payable-invoice-matching` |
| R2 | An invoice above tolerance posts but is blocked for payment until released | Decision 3 (A) | SAP Library, MM Invoice Verification (paraphrase: an invoice above the upper tolerance limit can still be posted, is blocked for payment automatically, and stays blocked until someone releases it), `https://help.sap.com/saphelp_470/helpdata/en/47/60fa3d49f011d1894c0000e829fbbd/content.htm` (old release; pin an S/4HANA page at Define) |
| R3 | No invoice before the receipt | S13 | Microsoft Learn, Business Central, "Record purchases with purchase invoices" (updated 2026-11-16; paraphrase: a purchase order cannot be invoiced for goods or services not yet received; receive first, or receive and invoice together), `https://learn.microsoft.com/en-us/dynamics365/business-central/purchasing-how-record-purchases` |
| R4 | Over-receipt tolerance % on the item or vendor, with optional approval | Lead item 9, INV-0 §3.6 | Same page (paraphrase: an over-receipt code holds a tolerance %, is assigned on the item or the vendor, and may require approval) |
| R5 | Landed cost on clearing accounts; item charges raise received stock value | S14, J3 | Already in INV-0 plan §9 (S5, S6) |
| R6 | Nordic attest flow: incoming invoices are processed, then sent to managers for approval | LG8 | Visma Business NXT, "Handling of incoming invoices", `https://doc.visma.net/userdoc/businessnxt/en/Accounting/Incoming-invoices/handling_incoming_invoices.html` (seen in search results, page not opened) |

Note for decision 3: Dynamics 365 holds the invoice from **posting** (option B); SAP posts and blocks **payment**
(option A). Both exist; Jabran's choice (A) is sound and now has a source.

## 3. Product fit

- **RULES §3 (entitlement chain):** fits. `GOODS_RECEIPT` is BRANCH scope (`EntitlementCatalog.kt:202`) and S23
  checks it in purchasing-service. Two notes: L9 (branch on a machine call) and L4 (no release map).
- **RULES §7:** fits. One order per company (S6); the group agreement shares prices and a tax id, never a ledger.
- **RULES §8:** fits, with L8 for a franchise that holds its own agreement.
- **RULES §10:** not checked by the scope: M6.
- **PRINCIPLES 9–11:** fit (§2.15, §5.2). PRINCIPLES 12: M7 and L1.
- **Product promise:** MP-2 dead end in decision 3 (M3); MP-7 second person missing on returns (M2) and on typed
  touchless bills (M4).
- **Design system:** no screen in the scope; nothing to check.
- **Silent reversals:** none of a Jabran decision. One wrong attribution: S13 says goods in transit is later "as
  Inventory placed it (INV L9)"; INV L9 (`:262`) says "With Purchase". §9.1 shows the move openly, so it is a
  wording fix, but its effect on importers is M1.

## 4. Jabran's §7.3 decisions

| # | Rests on a wrong fact? | Conflict with J1–J5? | Note |
|---|---|---|---|
| 2 | No | No | `MachinePostingService.kt:39-52` has no Purchasing source: confirmed |
| 3 | No | No; J5's sentence fills its gap | M3: last-resort Owner release. Tell Jabran |
| 4 | No. "Bills Purchasing creates keep today's rule" is a contract rule, not code (H1); the cap needs a new approval kind and a model change (M5) | No. J4's default roles open M4 | M4: add "bill enterer is not the receiver or the buyer". Tell Jabran |
| 5 | No (`ADR-022:122`, `:192` confirmed; stage 2 still Proposed, `:7`) | No | — |
| 6 | No (`PURCHASE_APPROVALS` is an add-on, off: `EntitlementCatalog.kt:203`; Standard is one step: AL `:43`) | No | L5 |
| 10 | No (`ADR-018:48`, `:96` confirmed) | No. INV-0 §3.6 item 9 still says "option (b)", the round-2 letter; Jabran chose (A) in today's lettering, the same thing | New Mac fixes its own line |
| 17 | No (STA s.7(2)(ii) confirmed) | No. J3 names the same Accounts D step; the interim stopgap is M9 | — |
| 19 | No (INV §3.9 S2 at `:397` confirmed) | No; INV-0 keeps a DRAFT state | — |

**Re-ask: none.** Tell Jabran in one line each: M3 and M4. New question (not a re-ask): M1, goods in transit with
PUR-13.

## 5. Inventory↔Purchase interfaces

Consistent on both sides: the Receipt is Inventory's and the order link is checked by purchasing-service (S23, INV-0
§3.3); one code `INVENTORY.RECEIPT.CREATE`; GRNI credited by Inventory, cleared by C, aged by Inventory (R11);
three-way match is Purchasing's; `LANDED_COST_CLEARING` per receipt and charge type with C's `LANDED_COST` line
kind (J3); freight on returned units to its own expense account (N3); blind receiving and cost hiding on the Receipt
are Inventory's (J4); approval kinds with the 4.11 flag; J1's flip at PUR-1; the events `inventory.receipt.posted`,
`.reversed`, `inventory.landed_cost.spread`; the reserved Receipt-line fields; one ADR-018 amendment; the draft
receipt of decision 19.

Mismatches:

| # | Mismatch | Side to change |
|---|---|---|
| 1 | **Purchase return move.** Purchase S16 has Inventory post it; INV-0 §3.6 reserves no field, event or approval cover for it (only receipt, delivery, reversal). Purchase has no approval kind for the return (M2) | Both: Purchase adds the kind; INV-0 contract reserves the return line id, the receipt line id and an event |
| 2 | **No-step band.** INV-0 G9: the model refuses it (`PolicyChecks.kt:29`, "1–10 bands, 1–3 steps") and INV-0e decides once; Purchase §8 says unknown, and §5.2 assumes a "bill kind" that approval limits does not have (kinds: `JOURNAL`, `SUPPLIER_PAYMENT`, `CUSTOMER_REFUND`; bills "keep today's two-person rule", AL `:30-31`) (M5) | Purchase |
| 3 | **Charges paid without a bill, in between.** Decision 17 builds MN11 with PUR-13; INV-0 J3 keeps a customs-supplier bill until Accounts D, which C-20 may refuse for Pakistan (M9) | Both: a go-live gate; INV-0 J3 note |
| 4 | **S1's owner and switch** (M8): Inventory posts it, Purchase's slice builds it, neither says for which companies | Purchase; INV-0 names the consumer change |
| 5 | **Valuation off** (S17): "the bill line's kind follows the receipt line it clears" needs a flag on the receipt line and on `inventory.receipt.posted` saying whether GRNI was credited; INV-0 lists "line ids and values" only | INV-0 contract |
| 6 | **Tolerance per item or unit group:** INV-0 reserves the field on Inventory's item (INV-1); Purchase GR2 and §5.5 do not say where it lives | Purchase |
| 7 | **Blind receiving** covers Inventory's Receipt only; Purchase's own receipt confirmation of non-stock and service lines (GR3) has none | Purchase: say whether GR3 follows the same setting |
| 8 | **Line references** moved on both sides (§1); INV-0 cites `purchase-scope.md:226`, `:362`, `:526`, `:581`, `:707`, `:837`, now `:228`, `:364`, `:528`, `:583`, `:709`, `:854`; and the decision 10 option letter (§4) | Both |

## 6. Gaps for a large multi-company Nordic + Pakistan customer

Real gaps only; the earlier verdict's list (PK withholding, s.73, e-invoice matching, retention, attachments,
multi-currency gate) is applied and not repeated.

1. **Invoice before goods for importers (M1).** Sweden: "Andra affärshändelser ska bokföras så snart det kan ske"
   (bokföringslagen 5 kap. 2 §; later only "om det finns skäl" and good practice allows). Norway: "à jour … ikke
   sjeldnere enn hver fjerde måned" (bokføringsloven § 7). Under FOB or CIF terms the invoice comes weeks before the
   goods; with S13 the debt and the VAT wait outside the books and the bill cannot be paid as a bill. Business
   Central does the same (R3) and SAP does not, so the rule is defensible, but the importer path must be written and
   goods in transit placed on purpose.
2. **Second person on purchase returns (M2).** D-R8 and INV-0 G9; goods leaving to a supplier is the same risk as a
   manual goods-out.
3. **Purchasing-side Accounts API not built (H1).** For 30 companies the bill-from-receipt path is the volume path;
   it must be a named, sized Accounts slice.
4. **Pakistani importers before MN11 (M9)** and the pack rows of L3 (a buyer that is an association of persons or an
   individual now withholds too, Finance Act 2026).
5. **Invoices without an order (L6).** The Nordic attest flow is the main path for indirect spend (R6); it has no
   owner row in Accounts.
6. **Zero means unlimited (M6)** on money caps.

Not gaps: approval limits per branch (LG3, later, AL-D10), central buying with Sales (LG1), public procurement
(RQ10), supplier portal. Their placement is reasoned.

## 7. The "Not verified" list

| Item | Load-bearing? | Needed by |
|---|---|---|
| A5 (VAT on goods not delivered) and "the accounting rule for a manual accrual where control has passed" | **Yes.** S13 is in §7.1 "settled, no question" and decision 3's reason leans the other way ("blocking the bill hides a real debt and delays the VAT deduction"). Add the bookkeeping-timing rule of §6 item 1 | ERP-Q1 before PUR-5's plan; before PUR-13 for importers |
| A8 (provincial sales tax on services) | **Yes** for every Pakistani service order (PO17, MN7's net payable) | Before PUR-3's plan, as the scope says |
| PK14 (PSID) and the Annex-A import row | **Yes** for MN11 and for M9's stopgap | Before PUR-13's plan; M9's gate now |
| A2 (IAS 21, S15) | Yes, but gated | With 5.9, ERP-Q1 |
| A1 (IAS 2 in detail; S1, S18) | Low risk; S1 is "settled" on the summary page only | ERP-Q1 before PUR-5 |
| PK13 (credit-note window) | Yes for RT2 PK | Before PUR-6's plan |
| PK10 (FBR read path) | No; the default "typed or imported" is safe | Before PUR-5's plan |
| DK4 BEK, DK3 dates, NO5 2027 change | Yes for a Danish go-live and the retention table | At Define |
| Reference systems unread | No longer: R1–R6 above | — |
| No-step band; A2 close checklist | Answered in the INV-0 plan; close them (L7) | Now |
| A6, PK12, SE5, NO6/A4, A3 | No for this scope; owned by Accounts E or outside the first market group | Their slices |

Nothing in the list blocks the scope once S13's two items get a named gate (M1).

Brief: unclear or missing — none.
