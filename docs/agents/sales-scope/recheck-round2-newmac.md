# Re-check of Sales round 2 (new Mac, cross-lead seat)

**Verdict: READY.** All 26 findings of `verdict-crosslead-newmac.md` (H1, M1–M13, L1–L12) are fixed in substance,
with sources. Twelve fixes remain, all LOW (F1–F12, §6). F1–F5 go in before the questions reach Jabran (the text is
given; I do not need to see them again). F6–F12 are tidy-ups for the same commit or the first Define.

Read 2026-12-17. Scope: only what WS `d0c8bf01` changed in `docs/drafts/sales-scope.md` (map in its §11) and the
renamed section "Accounts prerequisites for Purchasing, Inventory and Sales" of `docs/drafts/accounts-roadmap.md`.
Code: BE `origin/develop` `dc9a1842a` (the scope's re-check pin) and today's head `bf0d68493` (PR #120 merged; no
change in `services/` or `shared/`), `git show` / `git grep` only, no Gradle. Law: the official texts, opened again by
me today (§2). Quotes are short; the rest is paraphrase.

## 1. The 26 findings

| # | Fixed? | Where I checked | Note |
|---|---|---|---|
| H1 | Yes | §7.1 S23; IN2, IN3, IN4, IN8, IN15, SO14, QT9, RP3; §3 rows "IN1-IN4, IN15"; J6; §12 "Invoice timing"; roadmap row PACK-SAL | Every quote holds against the official text (§2). Precision points: F6, F7, F8 |
| M1 | Yes | §5.2, §6.1; roadmap section, 10 Sales rows, each with size, risk, owner | Two rows short: F9 |
| M2 | Yes | §1 "Approvals"; S25; PR7, PR18, CM2, CR1, LG3, RP6; §13 RULES §10 row | C-numbers follow the roadmap's AL-SHARED list. The leads' line beside D-209 is not written yet: F5 |
| M3 | Yes | SO5, SO20, §2.16, §5.5, §6.1 | INV §9.2 row INV-4 "reservations model" |
| M4 | Yes | RT2, §2.16, §5.1, §5.2, §6.1 | Matches BE `inv-0-define.md` §3.8. Who builds it and when: F10 |
| M5 | Yes | IN1; §6.2 "Invariants to add"; roadmap ACC-SAL-API | Invoice side typed. Credit-note side and the kit group: F10 |
| M6 | Yes | §1 "The other ADR-037 ports"; §5.7 status column; §6.1; SO12, TX1, TX2, QT2 | 0 hits re-run (§3) |
| M7 | Yes | PR2; §3 row PR2-PR12; roadmap ACC-SAL-PRICE-INCL | — |
| M8 | Yes | §7.2 L10; IC1, SO21; §4 case 1; §5.6; §9.2 | The Purchase side is not written yet: F11 |
| M9 | Yes | §7.2 L9; SO19; §5.1; roadmap ACC-DROPSHIP | Same: F11 |
| M10 | Yes | §2 "Comparison used"; J2, J3, J6, J7, J8; L6, L9, L10, L11; §12 R1–R12 | L11 is a company setting with two modes. One reference sentence is wrong: F1 |
| M11 | Yes | J1; S22; SAL-2; §5.2 gate row; §10 | Wording: F2 |
| M12 | Yes | S13, L15, IN5; §7.3 intro | B C-48 re-read (`accounts-b.md` C-48: "Jabran 2026-10-09") |
| M13 | Yes | S24; RT3, RT4, RT11, DL9; §3 PK row; §12 PK-RET1, PK-RET2 | Both texts re-read (§2) |
| L1 | Yes | whole file | `grep` finds no line cite of a WS plan file |
| L2 | Yes | §12 PK-3, PK-4, PK-5, PK-8 | All four re-read in the Act and the Rules |
| L3 | Yes | S10; §8 first list | — |
| L4 | Yes | EI8; §3 NO and DK rows; §12 NO-BL10, DK-K1, DK-F1 | Amending regulation re-read: F12 |
| L5 | Yes | §8 "Moved out of this list" | — |
| L6 | Yes | L3; J3 | — |
| L7 | Yes | DL10 | — |
| L8 | Yes | CU14; SAL-1 | — |
| L9 | Yes | SO1; DL5; CM4; §8 | — |
| L10 | Yes | §13 rows RULES §1, §7, §8; CU10, QT7 | — |
| L11 | Yes | §1 "The Sales door into B"; QT9 | Four controllers and their lines re-read (§3) |
| L12 | Yes | §10 | — |

§2.17: recounted by my own script: 192 rows; 114 / 44 / 29 / 3 / 2. Right.

## 2. Invoice-timing law, re-read today

| Country | Text opened | What it says | Scope |
|---|---|---|---|
| NO | Bokføringsforskriften, `lovdata.no/dokument/SF/forskrift/2004-12-01-1558` | § 5-2-2: "snarest mulig og senest en måned etter levering". § 5-2-3: monthly invoicing "innen femten virkedager" of the next month. § 5-2-6 (1): listed services before delivery, up to one year; for other supplies no sales document "inklusive merverdiavgift" before delivery. § 5-2-6 (2): exempt supplies, and zero-rated ones whose zero rate is documented at issue, may be invoiced in advance. § 5-2-4: services delivered continuously, at the latest one month after the ordinary VAT period ends. § 5-2-5: metered supplies, up to one year | IT-NO quotes right. The scope is stricter than the text in two places: F6 |
| SE | Mervärdesskattelagen (2023:200) 17 kap., riksdagen.se (the scope's URL) | 14 §: an invoice for a prepayment, but not for intra-EU goods (10 kap. 42 §). 16 §: construction, end of the second month. 17 §, 18 §: "senast den femtonde dagen i den månad som följer". 19 §: "Samlingsfaktura får utfärdas", keeping the 16–18 §§ deadlines. No calendar-month limit | IT-SE right; the §3 SE row right; S23 wrong on one point: F7 |
| DK | Momsloven, `retsinformation.dk/eli/lta/2024/209` (XML, status Valid); momsbekendtgørelsen `eli/lta/2023/1435` | § 52 a stk. 1: "skal der udstedes særskilt faktura herfor". § 52 b: "senest den 15. i måneden". BEK § 58 stk. 6: a collective invoice when the VAT falls due "inden for samme måned" | IT-DK right; the collective rule cites the Directive, not § 58 stk. 6: F7 |
| EU | Directive 2006/112/EC, Publications Office CELEX `02006L0112-20250414` | Art. 222: "no later than on the fifteenth day of the month following". Art. 223: Member States shall allow summary invoices for one calendar month and may allow longer | IT-EU right |
| PK | Sales Tax Act 1990 to 30.06.2026 (the scope's PDF, p.24, p.60–62) | s.23(1): "at the time of supply of goods"; second proviso "not more than one tax invoice"; third proviso, e-Bilty under s.40C (Finance Act 2025). s.2(44)(a): delivery or payment, "whichever is earlier". New in Finance Act 2026: s.23(1) covers "taxable as well as exempt supply" and an "advance receipt invoice", which the Board "may notify any person or class of persons" to issue; s.2(1AA) defines it | IT-PK1, IT-PK2 right. Two points: F8 |
| PK | Sales Tax Rules 2006 to 31.07.2026 (the scope's PDF) | r.150S(1): real-time electronic invoice "for every taxable supply and service"; r.150S(2) notes electronic; r.20(3) proviso: "prior approval of the Commissioner"; r.22(4): 180 days; r.150Q(1), r.150R(4)(e), r.150R(5) as cited | IT-PK3, PK-RET1, PK-4, PK-8 right |
| PK | STGO 01 of 2026 (2026-03-30), the scope's URL | ¶4: cancel, delete or edit within "seventy-two (72) hours"; ¶5: later with the Commissioner's prior approval | PK-RET2 right |

Reference pages opened again: Dynamics 365 "Sales order posting" (updated 2026-12-16): revenue at delivery is an
option (a checkbox), reversed by the invoice; commission posts at the invoice. Business Central "Accounts in the
general ledger": at shipment only cost, on interim accounts. See F1.

## 3. Load-bearing code lines, re-read at `dc9a1842a`

All right: `internal/accounts/receivables` 0 hits in `services/`, `shared/`; `sourceApproval` 0 hits in main code;
`buyerReference`, `orderReference`, `linkedCompanyId` 0; the seven ADR-037 ports 0 each; the four internal
controllers at the cited lines (`BooksStateController.kt:24`, `CostCentresInternalController.kt:34`,
`events/AccountsEventsController.kt:23`, `postings/MachinePostingController.kt:30`);
`ArDocumentDraftService.kt:539` (the rejected event is a comment); `AccountsDomainEventWriter.kt:30`, `:32`, `:33`;
`Posting.kt:346`; `V26:71` (`credit_limit` nullable, `>= 0`); Catalogue `:32`, `:190-197`; `accounts-b.md` C-24,
C-48; `accounts-approval-limits.md:167` (three kinds). `git diff 6eb2610c..dc9a1842a` over `services`, `shared`, B,
DO, AL, `docs/adr`, `standard-roles.md`: empty, as the scope says.

## 4. D-209 and the Inventory interfaces

- **D-209.** Cited consistently by the roadmap's numbering (C1 opt-in, C5 two-person change, C6 passes visible, C7
  re-approval). `SALES_RETURN` has no auto-pass in both the scope (§2.16) and BE `inv-0-define.md` §3.8. Three gaps,
  all on the leads' side (F5): the S25 line beside D-209 is not written; item 3a (bills: one approver, no bands in
  the first round) has no Sales counterpart; the five `SALES_*` kinds have no `feature_code` (C9). The short C-list
  inside D-209 in `lead-decisions.md` is numbered differently from the roadmap and from its own item 3a.
- **Customer return.** Original delivery cost, Returns location, Inventory's own document before the credit note,
  event `inventory.sales_return.posted`: the scope (RT2, §5.1, §5.2) matches the Define §3.8. F10.
- **Reservations.** INV-4 before SAL-3 everywhere. Right.
- **In transit.** The Define §3.7 (Q-D agreed) makes it an Inventory place kind. The scope does not contradict it
  but does not cite it (DL10, SO24). F10.

## 5. The Jabran list

| # | Real choice? | Plain, recommended first, sourced? | Settled already? | Note |
|---|---|---|---|---|
| J1 | Yes | Yes | The "when sellable" part follows INV-0 J1 | Two choices in one option: F2 |
| J2 | Yes | Yes (R5, R12; RULES §10) | No. INV §2.8 already points to "override rights under the approval-limit model", so A is the expected direction | "already settled" waits for F5 |
| J3 | Yes | Yes (R4, R6; C-24) | No | Askable |
| J4 | Yes, one line | Yes | Follows J2 = A and J3 = A | Say how it differs from Purchase: F4 |
| J6 | Yes | Yes after F1 | No (Purchase decision 2 is the cost-side mirror, named) | **Askable.** The legal dates are right; ERP-Q1 is named as the condition (SAL-8). F1 |
| J7 | Yes | Yes (R8) | No earlier answer found (backlog, roadmap, PROJECT-STATE) | Askable |
| J8 | Yes | Yes (R7 re-read, R10) | No | One rule or a default: F3 |
| J9 | Yes | Yes | No | Askable |
| J10 | One line | Yes | Follows Purchase decision 10 | Askable as a confirm |

Nothing on the list is already decided by our rules or by an earlier answer.

## 6. Fix list (all LOW)

**Before the questions reach Jabran**

- **F1 (J6).** "Business Central and Dynamics 365 do this automatically at delivery" is wrong for Business Central
  and an option in Dynamics 365. Write: "Dynamics 365 can do this automatically at delivery as an option (accrued
  revenue that the invoice reverses, R7); Business Central moves only the cost at delivery (R13). We propose a
  checked journal because Sales posts nothing on its own." Add R13 to §12:
  `learn.microsoft.com/en-us/dynamics365/business-central/design-details-accounts-in-the-general-ledger`. Add to
  option A: "The journal is prepared only where the country accountant confirms that revenue counts at delivery;
  elsewhere only the list and the marks."
- **F2 (J1).** Take the bold sentence out of option A and ask it as its own confirm after the options, so the split
  and the timing can be answered apart: "(confirm) Same rule as you decided for Inventory and Purchasing: Sales can
  be sold from SAL-2, the first step with a document a customer can use; unbuilt features show "Coming later";
  commissions, drop ship and special orders, and inter-company sales are part of Sales at no extra price, switched
  off until the company turns them on. Recommended: yes." Option B then reads "Everything in base".
- **F3 (J8).** CM2 reads "earned on invoice or on payment" as a plan setting; J8 reads as one rule. Say which. My
  suggestion: each plan chooses; the default is "when the customer pays"; A and B then differ only in the default.
- **F4 (J4).** Add: "Unlike purchase orders, where you chose one approver on every order (Purchase decision 6)."
- **F5 (leads, before J2).** Write the line beside D-209 (I do it, the old Mac agrees): no `SALES_*` kind may
  auto-pass; a price or discount inside the role's floor creates no approval item, the floor is a pricing rule and
  not an approval amount under check 2, and each such pass is recorded and reported (C6); a change to a floor, a
  hold setting, a commission plan or an active price list uses the C5 propose and confirm pattern; in the first
  round the `SALES_*` kinds get one approver and no amount bands, as item 3a does for bills (bands in the first
  round would be a new line for Jabran); each kind names its `feature_code` (C9). Renumber the short C-list in D-209
  to match the roadmap. In the scope, S25 and §2.16 then cite it.

**Same commit or first Define**

- **F6 (NO).** S23, IN2, SO14, IT-NO, PACK-SAL: the ban is on a sales document **with VAT** before delivery
  (§ 5-2-6 (1)); exempt supplies and documented zero-rated supplies (exports) may be invoiced in advance
  (§ 5-2-6 (2)). Add § 5-2-4 (continuous services: one month after the VAT period ends) and § 5-2-5 (metered, one
  year), so the IN8 / RP3 warning is per kind of supply.
- **F7 (SE, DK).** S23 says "summary invoices inside one calendar month" for SE: Swedish law has no such limit
  (17 kap. 19 §); Art. 223 lets a Member State allow longer. For DK cite momsbekendtgørelsen § 58 stk. 6 in IT-DK
  and the §3 DK row. Add SE 16 § (construction) and the 14 § exception to IT-SE.
- **F8 (PK).** SO14: an advance receipt invoice only for persons the Board has notified, in the notified format
  (s.23(1) first proviso, s.2(1AA), Finance Act 2026). The notification was not read: add it to §8 with roadmap 5.4
  PK-ADVANCE. IN3: s.23(1) now covers exempt supplies too; re-read at the SAL-5 Define. IT-PK3: the quote ends
  "and service".
- **F9 (roadmap section).** PACK-SAL is needed before SAL-3 as well (SO14). Add a row for J6 = A, as ACC-RECURRING
  is for J7: a pack role for revenue delivered and not invoiced, and the self-reversing journal drafted from Sales'
  list (mirror of `ACCRUED_PURCHASES`), before SAL-8, money and statutory. AL-SHARED row: add SAL-0 and the five
  `SALES_*` kinds.
- **F10 (Inventory).** (a) SAL-6 and §6.1: the Define only reserves the contract (INV-0e1); the return document and
  the events `inventory.sales_return.posted` and `.reversed` are built in inventory-service **with SAL-6**, on
  INV-3's documents (money, two seats). Drop "or as INV-0 names it". RT1 / RT2: a stock return line names the
  original Delivery line; quantity at most delivered less already returned. (b) ACC-SAL-API step 4 and §6.2: type
  the credit-note line too (stock return → Inventory's return line; price-only credit → the invoice line); the
  credited stock quantity never above the quantity received back. (c) DL10, SO24: goods on the way to the customer
  and consignment stock, when built, are Inventory place kinds (Define §3.7), never a Sales table or an org
  location. (d) "Kit Delivery group" is a new ask of Inventory: add a §5.2 row (with SAL-12).
- **F11 (Purchase scope).** M8 and M9 said "both scopes"; `purchase-scope.md` decisions 16 and 18 are unchanged
  (the scope's §10 lists them). Add the two lines now. Add one sentence: a drop-ship sale invoiced before the
  supplier's bill joins Purchase decision 2's month-end accrual, to cost of sales.
- **F12 (EI8).** From 2028-01-01 (FOR-2026-09-29-1933, re-read): the organisation number for every
  bookkeeping-obliged buyer; "MVA" after it only for the reverse-charge buyer of § 5-1-1 nr. 7; § 5-2-1 (4) sending
  is the rule already today "unless agreed otherwise", and from 2028 always for bookkeeping-obliged buyers.

**For me (new-Mac lead):** BE `inv-0-define.md` §3.8 cites `sales-scope.md` and the verdict by line (`:281`,
`:438`, `:629`, `:24`, `:173`); they moved in round 2. Use § anchors (RT2, §2.16, §6.2 SAL-6).

## What I did not do

No Gradle, no test run, no App check. Vendor pages R1–R6 and R8–R12 were not opened again (read by the verdict the
same day). Law ids outside invoice timing, EI8, M13 and L2 were not re-read. The Board's notification for
advance receipt invoices and the e-Bilty rule (s.40C) were not read.
