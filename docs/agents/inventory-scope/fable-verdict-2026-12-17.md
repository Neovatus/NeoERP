# Inventory plan refresh: independent verdict (2026-12-17)

Seat: Fable 5.2, independent verdict (PRINCIPLES 12). Read only; no code, no Gradle; the plan is not edited.
Read: `docs/agents/inventory-scope/refresh-2026-12-17.md`, `docs/agents/inventory/inv-0-plan.md` (at `ca90ca7`),
`docs/drafts/items-inventory-scope.md` §10, `docs/agents/inv-scope/fable-settlement.md`,
`docs/drafts/fable-verdicts-2026-12-16.md` A2-A4, `docs/PRINCIPLES.md`, `docs/domain/RULES.md`,
`docs/product/mastery-and-precision.md`, `JABRAN-TODO.md` INV-PUR, `docs/drafts/purchase-scope.md` (round 3, WS
`0da7ca6`: only the Inventory interfaces).
Code heads: BE `origin/develop` `ef98c8130`, App `origin/develop` `e729997f9` (both still the remote heads today,
`git ls-remote`). Verdict words: AGREE, AMEND, DISAGREE.

## Verdict: READY AFTER FIXES

J1-J4 stand. J5 is a real question but is worded too wide. No approved scope decision (1-25) is reversed. The
fixes are wording, one wrong code fact, stale line numbers and three plan gaps.

| # | Fix | Level | When |
|---|---|---|---|
| F1 | **J5 wording.** Narrow it to counts (decision 15). For adjustments, write-downs and moves the Owner rule is already rule 7 plus the 4.11 flag (the plan's own G8). As worded, "one system-wide rule… a company with two or more eligible approvers never gets it" contradicts G8 and the built 4.11 default. See §4 | HIGH | Before Jabran |
| F2 | **Apply Q4 as amended** to the §3.4 table and the INV-PUR row (§4) | MEDIUM | Before Jabran |
| F3 | **Step-up tiers.** Auto-post limit changes are T3, not T2; every Owner's-own approval is T3. See §3 | MEDIUM | Before INV-0 Define |
| F4 | **Limit changes in a one-person company.** G9 says "proposed by one person and confirmed by another" and stops. Accounts already has the lone path (`confirmed_alone` with a reason, shown until acknowledged). Follow it whole, or put the limits in the shared approval-limit mechanism. See §3 | MEDIUM | Before INV-0 Define |
| F5 | **G13 / Q2 wrong fact.** A shared spreadsheet reader exists (`shared/xlsx-reader`, JDK only, "never poi… for input"). Item import is not blocked by a new port. OpenPDF in `PdfExportWriter.kt` is a third library in service code the plan does not list. See §1, §4 | MEDIUM | Before INV-0 Define |
| F6 | **Q3 files libraries in the wrong place.** ADR-037 D8b is the list of outside services. Barcode, label, PDF and spreadsheet are libraries: they belong in the build-rule R2 table. Only the FBR reference read is a D8b matter. See §4 | MEDIUM | Before INV-0 Define |
| F7 | **Stale line citations** in files that changed between the two heads, and the sentence "files unchanged unless the refresh names a new line" is not true. List in §1 | MEDIUM | Before INV-0 Define |
| F8 | **Purchase round 3 moved blind receiving (GR13) to Inventory's settings.** §3.6 still calls it a Purchase setting, and §3.4 has no code row for it. See §3 | MEDIUM | Before Jabran (it adds a line to J4's money-and-control settings) |
| F9 | **ADR-036 data shape before INV-1's first item migration**, not only before INV-1c. See §5 | MEDIUM | Before INV-1 Define |
| F10 | **Pakistan stock statements (Annex-H1, Annex-J):** name their facts in the INV-0e reporting contract. See §5 | MEDIUM | Before INV-0 Define |
| F11 | P1 row cites `MachinePostingService.kt:42`; the INVENTORY mapping is `:43` (the refresh file has it right) | LOW | — |
| F12 | Every `purchase-scope.md:NNN` in §3.6 moved in Purchase round 3 (§5.5 is now `:608-623`, GR13 `:226`, conflict 2 `:941-942`) | LOW | — |
| F13 | INV-0e's posting shape lists control kinds INVENTORY and GRNI only. Reserve `LANDED_COST_CLEARING` for Inventory's client, pending J3 | LOW | — |
| F14 | A counter who is not a user (outside counting team, file import S20): give the count a free-text "counted by" field as the Receipt has for a receiver, and say the person who enters or imports is "the counter" for decision 15. See §5 | LOW | — |
| F15 | J3 refresh note says "the analysis is the same" as Dynamics 365's account per cost type. It is simpler, on purpose. Say so, and resolve the account by role and charge type so a second account is data later. See §4 | LOW | — |
| F16 | Reference-system lines marked GK (SAP, licence keys, subledger transfer): cite or drop. Two sources are offered in §2 | LOW | — |
| F17 | S1 and S2 carry no version: add "t.o.m. SFS 2026:2136" (SE) and Lovdata's amendment note (NO) | LOW | — |
| F18 | §3.4 `ITEM.CREATE` cells "(non-stock and service items)" read as a per-role limit inside one code. The limit comes from the module (decision 1), not the role. Reword | LOW | — |

## 1. Code facts

More than 40 citations checked with `git show` at the named heads. Eight line numbers are stale (the facts
still hold) and one fact is wrong; the rest are right.

**Right (incl. G10-G14):**

| Claim | Checked at | Result |
|---|---|---|
| G10: machine path refuses an item | `MachinePostingService.kt:253-268`, `itemAllowed = false` at `:265` | Right |
| INVENTORY source → entitlement INVENTORY | `MachinePostingService.kt:43` | Right (`:42` in P1 is PAYROLL) |
| P8: year-end item check | `YearEnd.kt:56`, `TODO(Inventory)` `:69`, `requireNoItem` `:71-72` | Right |
| 5.13a only a comment | `PostingLineValidator.kt:27` | Right |
| Posting clients config; handlers pinned to the test client | `PostingConfiguration.kt:21-33`; `MachinePostingController.kt:39`, `:61`, `:73`, `:86`; `AccountsMachineReadScopes.kt:44` | Right |
| Accounts events; feed pinned to realtime | `AccountsDomainEventWriter.kt:24-25`, `:30`, `:55-56`; `AccountsEventsController.kt:27`, `:34` | Right |
| G12: `personIdOf` accounts-only; token `name` | `Journal.kt:71-72` (used in 26 accounts files, no other service); `JwtCustomizerConfig.kt:109` | Right |
| D2′ | BE `docs/agents/ds-person-1/b3-define.md:383-385` | Right |
| G11: coverage rule, tier rule, challenge tables | `critical-actions.md:3-4`, `:13`, `:29-30`; accounts V94, org V44, user V60, hr V16, payroll V9 | Right |
| G13: POI in service packages | `XlsxExportWriter.kt:3-10`; `ExportWriter.kt:20`; `EmployeeExportService.kt:14-15` | Right |
| FBR reference cache designed, not built | `accounts-docout.md:207`, `:300` | Right |
| ORG-SEC-1 test | `OrgIsolationTest.kt:115` | Right |
| Entitlement rows | `EntitlementCatalog.kt:30`, `:179-186`, `:202` | Right |
| Released refusal; Returns type; location create | `EntitlementService.kt:528-531`, `:720`; `CreateWarehouseRequest.kt:16`; `WarehouseService.kt:40-41` | Right |
| One module per service | `Endpoints.kt:47-54` | Right |
| C line kinds | `V31__c_payables.sql:598`, `:644-648` | Right |
| Approval rules | `accounts-approval-limits.md:27-31`, `:43`, `:49`, `:132`, `:333`; `own-journal-switch/decisions.md:21-22`; `standard-roles.md:49-53`, `:300`, `:368`, `:370-375` | Right |
| Close-check extension point | `PeriodCloseCheck.kt:28-38` | Right |
| Migration heads; pack editions 2026.3-2026.5 hold no chart or role file | user V66, org V45, accounts V98; `packs/2026.5/pk-layouts/layouts.sql:104` | Right |
| G14: twelve shared components | all twelve `Neo*.kt:line` in the refresh §5.2 open on the named function | Right |
| G14: person block status; "(you)" by id; released pill; tokens unchanged; no camera or barcode library | App `building-blocks.md:992`, `:1008`; `EntitlementModels.kt:69`; empty diff `f8fcffc50..e729997f9`; no hit in `*.kts`, `gradle/*.toml` | Right |

**Stale line numbers (F7).** These files changed between `086a16b79` and `ef98c8130`; the plan still has the old
lines:

| Plan cites | Now | Where in the plan |
|---|---|---|
| `accounts-c.md:264` (C-6) | `:332` | J3, §7 new-facts list |
| `accounts-c.md:291` (C-27) | `:359` | P13, J3 |
| `accounts-b.md:99`, `:124` (`itemId` on the line) | `:158`, `:183` | P13 |
| `accounts-a3.md:1236` (year-end item bucket) | `:1250` | P8 |
| `accounts-a1.md:65` (posting shape, reverse) | Points at a list-sort example at both heads. C-2 is `:158`, C-10 `:166` | §3.6 |
| `risk-paths.txt` "payroll at line 104" | `:111` | §3.2 |
| `MachinePostingService.kt:42` | `:43` | P1 (F11) |

Purchase's own verdict found the same "+68" in `accounts-c.md`
(`docs/agents/purchase-scope/verdict-fable.md:259-260`).

**Wrong fact (F5).** G13 and Q2 say spreadsheet import needs a new shared port "with Apache POI only in its
adapter". BE already has `shared/xlsx-reader` (`build.gradle.kts:9`: "Shared JDK-only XLSX sheet reader"; `:17`:
"never poi or another XLSX library for input (accounts plan P-23)"), used by accounts-service and
payroll-service (their `build.gradle.kts`). So input is shared already and POI is ruled out for it. Also missed:
`accounts-service/.../report/export/PdfExportWriter.kt:3-7` imports OpenPDF (`com.lowagie`) in the same service
package, and HR keeps its own copy of the formula guard (`EmployeeExportService.kt:209`).

**G10-G14 as gaps:** G10, G11, G12 and G14 are real at these heads and their owners are right (Accounts; the
shared step-up kit; a shared library; the App design system). G13 is real for export and PDF, wrong for import.

## 2. Outside sources and standards

| Plan id | Re-read today | Result |
|---|---|---|
| S1 NO skatteloven § 14-5 (2) b, c | lovdata.no | Both quotes are verbatim. Amendment note on the page: lov 23 juni 2020 nr. 109 |
| S2 SE IL 17 kap. 3-4 § | riksdagen.se, "t.o.m. SFS 2026:2136" | 4 § quote verbatim ("lägst 97 procent…"). 3 § content confirmed (last acquired deemed on hand); wording not compared letter by letter |
| S3 IAS 2 | ifrs.org | The quoted words are on the page. It is the Foundation's summary page; paragraph numbers are not on it |
| S5 Business Central item charges | learn.microsoft.com, updated 2026-07-23 | Quote verbatim |
| S6 Dynamics 365 landed cost | learn.microsoft.com, updated 2026-09-01 | Quote verbatim. Note: there the estimate posts with the purchase invoice, not at receipt; J3 does not claim otherwise |
| S7 Dynamics 365 role-based security | learn.microsoft.com, updated 2026-09-01 | Quote verbatim. The page says nothing about a one-person company |
| S8 Business Central counts | learn.microsoft.com, updated 2026-06-17 | Quote is a true part of the sentence. The page shows no approval step on the count journal |

All seven are official, quoted and dated. No outside claim in the plan was found wrong.

**Unsourced industry-practice lines** (the plan marks them GK and lists them in its §6, which PRINCIPLES 12
allows, but they sit in J1-J4 as "Reference systems"):
- J1: Dynamics 365 licence configuration keys, Business Central per-company features, SAP per company code.
- J2: SAP accounting interface; Dynamics 365 subledger transfer.
- J3: SAP planned delivery costs. J4: SAP authorisations per plant and movement type.
- No Nordic ERP is named in J1-J5, although D-82 asks for Nordic practice beside SAP and Dynamics.

None of them carries a decision; each J rests on our own rules. Two official pages found today that could replace
GK lines:
- V8, Dynamics 365 "Inventory journal approval workflows" (Microsoft Learn, updated 2026-09-01): approval is
  set up per journal type (counting, adjustment, movement, transfer and others) and per journal name; with it on,
  "only approved inventory journals can be posted". It supports G9 (approval before posting) and shows that who
  approves is the company's choice (Q4). It is optional there; ours is on by default.
- SAP Help, "Planned Delivery Costs" (help.sap.com, SAP ERP): found by search; the page body did not load for
  me, so it stays not verified (§7).

## 3. Product fit

**Approved decisions.** Scope decisions 1-25 were compared with the plan one by one. None is reversed.
- Decision 15 (counter never approves own variances): loosened only through J5, which is asked. Good.
- Decision 9 (landed cost "against the charge bill's line"): J3 changes the mechanics to a clearing role; asked,
  and decision 20's lead note already sends it to the INV-0 contract. Good.
- §3.9 S2 auto-receipt: narrowed by Purchase decision 19; asked there. Good.
- Decision 21 (decoder "as a dependency choice") becomes a library behind an App port: PRINCIPLES 9 (Jabran
  2026-12-16), a refinement, not a reversal.
- `standard-roles.md:295` reserves "Location Manager gains stock moves and counts". Q4 keeps its create and
  enter codes and removes only an approve code, so it does not reverse that row.

**Conflicts found that the plan misses or decides wrongly:**

1. **J5 against rule 7 and the built 4.11 switch (F1).** `standard-roles.md:49-53`: the Owner "can approve its
   own records", audited. 4.11: `ownerOwnAllowed` is true by default (OJ-2, `own-journal-switch/decisions.md:7`);
   with it false and nobody else, the item is refused and the Owner may turn the flag back on alone (OJ-5, OJ-6,
   `:23-24`; D-39). The plan's G8 and G9 put Inventory's kinds under exactly that flag. J5 then asks about
   "stock adjustment, write-down or count variance" and recommends "only when… no other eligible approver".
   For adjustments and write-downs that is stricter than rule 7 and than G8, and "stated once in
   `standard-roles.md`" would rewrite the rule for Accounts and Purchase too (Purchase S9,
   `purchase-scope.md:707`, states rule 7 plus the flag). D-131 is a Payroll refinement for one absolute bar (own
   pay), not a replacement of rule 7 (`.review-channel/lead-decisions.md:1164-1165`).
2. **Step-up tiers (F3).** The plan proposes T2 for auto-post limit changes "as `accounts.period.reopen`". The
   nearest adopted rows are the approval-limit ones, all T3: `accounts.approval-limit.propose`, `.confirm`,
   `.acknowledge-alone` (`critical-actions.md:260-262`); the plan check says "T3 for limits, Owner-own and
   grants" (`docs/drafts/sec-1-plan-check.md:155`, `:335-336`) and lists "Owner-own use" under T3 (`:168`).
   So: auto-post limit propose and confirm T3; any Owner's-own approval of an Inventory kind T3 (as payroll's
   "T2; T3 on the Owner's own", `critical-actions.md:189`). Approve adjustment, revaluation, count and move at
   T2 match `accounts.write-off.approve` (`:293`). Blind counting, blind receiving and negative stock are control
   settings: at least T2. The valuation switch and method: at least T2; my lean is T3 (rare, restates the books,
   posts a tie-out journal). The security seat decides; tiers are only raised (L6).
3. **Limit changes with one person (F4).** A one-person company starts with every limit at 0 and cannot raise
   one if a second person must confirm: the same MP-2 dead end as J5. Accounts solved it:
   `accounts-approval-limits.md:186-187` (`confirmed_alone` with a reason), `:323-324` (shown until another
   holder acknowledges). PRINCIPLES 11: Inventory follows that pattern whole, and INV-0e decides once whether
   the auto-post limit is a first band in `shared/approval-model` or its own setting. The plan's §6 leaves
   "whether the shared model can express it" open; it must be answered there, not in INV-5.
4. **Blind receiving (F8).** Purchase round 3 says GR13 is "a setting on Inventory's Receipt… as blind counting
   moved" (`purchase-scope.md:226`, `:362`; `verdict-fable.md:162-165`). The Inventory plan must add it to the
   money-and-control settings (`INVENTORY.VALUATION_SETTINGS.UPDATE`, Finance Manager and Owner) and correct the
   §3.6 row.

**Decided rightly by the plan:**
- **Auto-post limit `0` (RULES §10): AGREE.** RULES §10 is about agreement limits (`RULES.md:187-198`). A money
  threshold must not inherit "0 means unlimited". NOT NULL, `>= 0`, no unlimited value is right, and it does not
  wait on Z-M4-13 (1). Add one line: the App never offers "Unlimited" here and shows 0 as "every change needs
  approval".
- RULES §3 wording, §7, §8 and §15: consistent, as the plan says.
- The one visibility rule for value-read and price-read: matches Purchase round 3 ("one cost-hiding rule per
  document", `purchase-scope.md:1110-1125`).
- MP-7 rule "an approve code only with `INVENTORY.VALUE.READ`": right; it is what exposes Q4.

**One thing Jabran should see plainly in J4** (not a conflict): with every limit at 0, each manual issue,
internal-use issue, adjustment, write-down and count variance waits for a second person from the first day.
Dynamics 365 makes that approval optional per journal name (V8). The default is defensible (D-R8, decision 15),
but the J4 text and the INV-PUR row should say the day-one effect in one sentence.

## 4. Questions

| Item | Recommendation in the plan | Verdict | Reason |
|---|---|---|---|
| J1 | Sellable at INV-1; new rows included, off | AGREE (unchanged) | With the go-live gate from 2026-12-16 |
| J2 | 5.13a as its own flow before INV-2 | AGREE (unchanged) | Contract written against Inventory and A5; L-405 |
| J3 | One `LANDED_COST_CLEARING` role | AGREE, with a note (F15) | One role is enough for the first round and keeps GRNI clean. It is not equal to Dynamics 365, which keeps a clearing account per cost type (S6). Keep the charge type on every line (already so) and resolve the account by role **and** charge type, defaulting to the one account, so a company that wants separate freight and duty accounts gets them by data, not by a re-key. Only costs that are not recoverable go through `LANDED_COST` lines; import VAT and Pakistani tax paid at import that is claimed back never enter stock cost (§7, to ERP-Q1) |
| J4 | The §3.4 table | AGREE; **it changes** in two rows | Q4 (below) and the blind-receiving setting (F8). The Fable amendment of 2026-12-16 is applied correctly in the table |
| J5 | Owner approves own adjustment, write-down or count with a reason when nobody else can; one system rule | AMEND (F1) | It is a real question, but only for **counts**. Proposed wording: "Decision 15 bars a counter from approving their own count. When the deciders read finds no other eligible approver (as OJ-4 defines one; a person who counted is not one), may the Owner approve their own count with a written reason, at T3, audited, flagged and reported per counter, as D-131 does for own pay?" Recommend yes. State beside it: adjustments, write-downs and moves follow rule 7 and the kind's `ownerOwnAllowed` flag (G8), no question; with the flag false the count is refused with the ways out (OJ-5). The system-wide sentence for `standard-roles.md` is then: "an absolute own-work bar (own pay, own count) never deadlocks: last-resort Owner approval with a reason", which adds to rule 7 and changes nothing built. The plan's alternative ("valuation off") does not help: quantities still change and the count is still the year-end evidence |
| Q1 | Move `personIdOf` to a shared library before INV-0a | AGREE | 26 accounts files use it and no other service can. Take the look-alikes with it (`JournalApprovals.kt:552`, `SubledgerApprovals.kt:689`, `SpreadingJsonMapper.kt:235`). Home: `shared/neoerp-security` already owns the token-subject rules, so no new module is needed. Do it after the open DS-PERSON-1 lanes land, so they are not rebased under a builder |
| Q2 | One shared export/import port, POI only in its adapter | AMEND (F5) | Input exists (`shared/xlsx-reader`); Inventory's imports use it, and INV-1 is not blocked. The shared work is **export**: move `ExportWriter`, the CSV, XLSX and PDF writers and the formula guard out of accounts-service, and have HR use them. Do it under build rule R2 (`docs/drafts/build-rules-batch-plan.md:18`), before INV-8, not before INV-1 |
| Q3 | Add D8b rows for FBR reference reads, barcode and label, PDF | AMEND (F6) | FBR reference reads: yes. It is an outside service that Inventory needs without Accounts' document output; the amendment must also say which service owns the cache, because `fbr_reference_cache` is designed inside accounts-service (`accounts-docout.md:300`) and the read may need a taxpayer token (`ADR-037` D5, "reference-data read with that company's PRODUCTION token… verify"). Put it in the same single ADR-037 amendment Purchase asks for (FBR STRN and ATL status, `purchase-scope.md:391`). Barcode, label, PDF and spreadsheet are libraries: D8b is "every outside service" (`ADR-037:405`); they go in the R2 "only the adapter imports X" table, as Purchase round 3 treats them (`purchase-scope.md:393`). "Format check only until the reference source exists" for INV-1: AGREE |
| Q4 | `INVENTORY.MOVE.APPROVE` to the Finance Manager and Owner by default | AGREE, with two additions | The Location Manager cannot see the value they would approve (MP-7), and a manual or internal-use issue hides shrinkage as well as an adjustment does, so the 2026-12-16 reasoning applies to the Inventory Manager too. Add: (1) "a company may grant it to the Inventory Manager, ideally under an amount band" (the shared model has bands), and the INV-0c test that no default role holds an approve code without `INVENTORY.VALUE.READ`; (2) an issue made against an approved internal requisition (scope S18, later) is covered by its source, like a receipt against an approved order, so this default does not make Finance the store's bottleneck for ever |

## 5. Gaps for a large multi-company Nordic and Pakistan customer

Only gaps the first step can still cause or prevent.

1. **Pakistan monthly stock statements (F10).** Sales Tax Rules 2006, rule 14(1), provisos (S.R.O. 55(I)/2025):
   manufacturers give Annex-J, and "commercial importers, distributers, wholesalers" give Annex-H1, with every
   monthly return (V10). Annex-H1's columns are HS code, unit of measure, **sales tax rate**, then value and
   quantity for opening balance, purchased or imported, supplied (split: domestic taxable, exempt, zero-rated or
   export) and closing balance. Annex-J has HS code, description, unit, opening stock, produced, supplied locally,
   exported and closing stock, each in quantity and value. So Inventory must be able to give, per HS code and FBR
   unit, quantity and value of every move, and the **tax treatment of each supply**. That last fact lives on the
   invoice line, not on Inventory's Delivery. The INV-0e reporting contract names only quantity and value; add
   HS code and unit as they stood on the move date, the FBR-unit quantity, and the supply's tax treatment (read
   back through `accounts.sales_invoice.posted`). Found now it is a contract line; found in INV-8 it is a
   change to the posted move. The plan's §6 "not opened" row can be closed.
2. **Group catalogue shape before INV-1 (F9).** Decision 3 says "model a catalogue plus per-company settings
   from v1". The plan has Jabran accept ADR-036 "before INV-1c" (P4), and §4's INV-1 row does not depend on it.
   But INV-1 creates the item tables, and an applied migration is frozen. ADR-036 items 2, 3 and 5 (what crosses,
   who owns a shared row, how the RLS policy lets a member read it) must be accepted before INV-1's first item
   migration, or INV-1's Define must prove its tables already hold that split.
3. **Location scope before location roles work (G2).** The shared libraries have no location notion (no hit for
   `warehouse`, `stockLocation`, `locationId` in `shared/tenant-security` or `shared/neoerp-security`). J4
   promises "per location" for the Stock Clerk and Location Manager. Until INV-0b's choice is built, it is not
   known whether a location-level membership reaches an Inventory endpoint company-wide or not at all (§6). A
   customer with many warehouses needs this to fail closed.
4. **Norway count documentation (F14).** Bokføringsforskriften § 6-1 (V9): stock is counted at year end; the
   documentation shows kind, quantity with unit, value per item and total, and how the value was calculated;
   both the accounting and the tax value; it is dated and shows who counted; paper sheets are numbered before
   the count. G12 covers "who" for users only. An outside counting team (S20) is not a user. The rest belongs to
   INV-6 and report R10, which the scope already has.
5. **A receipt with no order and no bill has no stated cost source.** Decision 8 (b) lets a Stock Clerk post a
   Receipt first; decision 18 hides values from that clerk; the scope values a receipt "at the order or bill
   price" (`items-inventory-scope.md` §4.2). Before Purchase there is no order. The INV-0e contract should name
   the rule (expected cost from the item; a person without the value code never types a cost; zero only when
   marked on purpose, as decision 10 case 2). Otherwise INV-3 invents it.
6. **Importers.** Bills are base-currency only until 5.9 (P7: `ApDocumentWrites.kt:118`). The plan says this
   blocks no slice, which is true, but an importer cannot go live on Inventory before 5.9 and landed cost. Add
   it as a go-live gate row beside J1's gate (`NeoERP-BackEnd/docs/operations/hosting-and-go-live-requirements.md`).

Not gaps: `accounts.period.locked` is not consumed, rightly ("Lock needs CLOSED", `accounts-a2.md:97`).
Deliveries posted before their invoice follow the standard order (delivery, then invoice); name the
"delivered, not invoiced" close row beside GRNI ageing.

## 6. The "Not verified" list: what carries a J decision

| Not verified in the plan | Load-bearing? | How to verify |
|---|---|---|
| SAP lines (J2, J3, J4); Dynamics licence keys and Business Central switches (J1); subledger transfer (J2) | No. Each J rests on our rules | Cite or drop (F16) |
| How Dynamics 365 treats a one-person company (J5) | No. J5 rests on rule 7, D-131 and OJ-5 | — |
| PK duty paid by PSID; the customs-supplier stopgap (J3) | **Partly.** J3's question itself names "Pakistani duty paid on the goods declaration". The role does not depend on the payment route, so J3 can be answered. The stopgap touches input-tax evidence | Before INV-3's Define: read the Sales Tax Act 1990 section on input-tax evidence for imports in FBR's consolidated Act, and ask ERP-Q1 which taxes on the goods declaration are cost |
| Location-level memberships for a service other than Org (G2) | **Yes, for J4's "per location" columns** | In INV-0b, before INV-0c seeds a location role: trace the permission read `shared/neoerp-security` uses, from `UserOwnerLookupJdbcAdapter.kt:30` (`warehouse_id`), and add a test where a location-level member calls an Inventory endpoint. It must not answer company-wide |
| Step-up tiers are analogies; plan check §4.2 not re-read | **Yes, for the INV-0 contract** (not a J). One analogy is wrong (F3) | Done here against `critical-actions.md:260-262`, `:293` and `sec-1-plan-check.md:155`, `:165-168`, `:335-336` |
| Whether the shared approval model can express "post below an amount without a step" | **Yes, for G9**, which J4 calls settled | Read `shared/approval-model/.../PolicyChecks.kt` and `ApprovalBands.kt`: may a first band have no step? Decide F4 from the answer |
| PK Annex-J and Annex-H1 not opened | No J. Carries INV-2 and INV-8 data | Opened here (V10); §5 gap 1 |
| PK income tax and weighted average; Swedish K3 and the 97 % rule | No J (decisions 5 and 16 are approved, with ERP-Q1) | ERP-Q1 |
| VAT-group fact per company pair (P14) | No J; INV-4b | INV-4b Define |
| DS-PERSON-1 block approved?; BE #116; period close end to end; WS line numbers | No | Each slice's Define |

## 7. Sources and not verified (this verdict)

**Outside, read 2026-12-17:**

| Id | Source | Used for |
|---|---|---|
| V1 | Norway, skatteloven § 14-5, https://lovdata.no/lov/1999-03-26-14/§14-5 | S1 re-read |
| V2 | Sweden, inkomstskattelag (1999:1229) 17 kap., riksdagen.se (URL as plan S2), "t.o.m. SFS 2026:2136" | S2 re-read |
| V3 | IFRS Foundation, IAS 2 page (URL as plan S3) | S3 re-read |
| V4-V7 | Microsoft Learn pages of plan S5-S8 (same URLs; updated 2026-07-23, 2026-09-01, 2026-09-01, 2026-06-17) | S5-S8 re-read |
| V8 | Microsoft Learn, "Inventory journal approval workflows" (updated 2026-09-01), https://learn.microsoft.com/en-us/dynamics365/supply-chain/inventory/inventory-journal-workflow | Q4, G9, §3 |
| V9 | Norway, forskrift om bokføring § 6-1, https://lovdata.no/forskrift/2004-12-01-1558/§6-1 : "Varelager skal telles ved regnskapsårets slutt."; "det skal fremgå hvem som har foretatt opptellingen" | §5 gap 4 |
| V10 | Pakistan, FBR, Sales Tax Rules 2006, "Updated up to 31st July, 2026" (FBR marks it not for court use), https://download1.fbr.gov.pk/Docs/202691810951482SalesTaxRules.pdf : rule 14(1) provisos ("shall furnish, in Annex - H1 of the monthly return, details of such goods purchased or imported and goods supplied"), footnote 90, Annex-H1 (footnote 391) and Annex-J (footnote 393), all citing S.R.O. 55(I)/2025 of 24 January 2025 | §5 gap 1 |

**Code:** BE `ef98c8130`, App `e729997f9`, `file:line` in each row above. **Records:** scope decisions 1-25; rule 7
and D-R8 (`standard-roles.md:49-53`, `:368`); OJ-2, OJ-4, OJ-5, OJ-6 (`own-journal-switch/decisions.md:7`,
`:22-24`); D-131, D-115, D-129 (`.review-channel/lead-decisions.md`); AL-D11 (`accounts-approval-limits.md:186-187`);
Fable verdicts 2026-12-16 A2-A4; Purchase round 3 and its verdict (`docs/agents/purchase-scope/verdict-fable.md`).

**Not verified by me:**
- The S.R.O. 55(I)/2025 notification itself (FBR's PDF is a scan); its content is read through V10.
- SAP Help "Planned Delivery Costs" (page body did not load); the search summary says one clearing account per
  cost type, which would match S6. Not used as support.
- IAS 2 paragraph 11 (recoverable taxes are not a cost of purchase): from memory; the IFRS page read today shows
  only "all costs of purchase". The J3 note on recoverable taxes rests on it, so it goes to ERP-Q1.
- The Pakistani Sales Tax Act section on input-tax evidence for imports: not opened.
- Whether a first approval band may have no step (`shared/approval-model`): not traced.
- How a location-level membership resolves in a service other than Org: not traced past the JDBC adapter.
- IL 17 kap. 3 § wording letter by letter.
- No Nordic ERP vendor page was read.
