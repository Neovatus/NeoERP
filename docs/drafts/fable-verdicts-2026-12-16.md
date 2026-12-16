# Independent verdicts on the open questions and the lead's decisions (2026-12-16)

Draft, not committed. Read only: no code or Gradle touched. Repos read at `origin/develop` after a fetch; the two
worktrees (`ds-person-b2b`, `payroll-company-rate`) read in place.

Verdict words: **AGREE** (do as the lead recommends), **AMEND** (right direction, change something), **DISAGREE**.

## Sources I fetched myself today

| Id | Source | What it says (short quote) |
|---|---|---|
| S1 | Sweden, Bokföringslag (1999:1078), https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/bokforingslag-19991078_sfs-1999-1078/ | 5 kap. 5 §: "skall det anges när rättelsen har skett och vem som har gjort den"; 5 kap. 9 § says the same for a verification; 7 kap. 2 §: "fram till och med det sjunde året efter utgången av det kalenderår då räkenskapsåret avslutades" |
| S2 | OWASP, CSV Injection, https://community.owasp.org/attacks/CSV_Injection (owasp.org redirects here) | Lists `=`, `+`, `-`, `@`, tab `0x09`, CR `0x0D`, "Line feed (`0x0A`)" and the full-width forms; "Prepend each cell field with a single quote"; no exemption for numbers |
| S3 | Apple, `NSWindow.SharingType.none`, https://developer.apple.com/documentation/appkit/nswindow/sharingtype-swift.enum/none | "A legacy constant that macOS no longer uses." and "Don't use this value to hide or omit content from being captured." |
| S4 | Pakistan, Sales Tax Act 1990, FBR consolidation to 30.06.2026, https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf (p. 60–61; FBR marks it not for court use) | s.23(1)(b): "in case of supplies by manufacturer or importer to unregistered distributor, the NIC or NTN of such unregistered distributors" (footnote 374: substituted by Finance Act 2022). s.23(1) opening, footnote 372 "substituted through Finance Act, 2026": invoice for a "taxable as well as exempt supply ... bearing a verifiable and unique FBR invoice number". s.8(1)(m): "sale invoices do not bear the NIC number or NTN" |
| S5 | Punjab Employees Social Security Institution, https://pessi.punjab.gov.pk/overview | The Ordinance "requires the employers to contribute 6% of the wages of their employees" |
| S6 | Bolagsverket's answer in the verksamt.se webinar Q&A of 5 Sep 2024, https://verksamt.se/sites/default/files/2024-09/webbinarium-fragor-och-svar-5-september-2024_0.pdf (p. 3) | "I den enskilda näringsverksamheten är ditt personnummer ditt organisationsnummer." |

**Not fetched (so not verified by me):** the Punjab text of the Provincial Employees' Social Security Ordinance 1965
(punjablaws.gov.pk/laws/187.html answered 404; a search summary of it says s.20 charges six per cent and no contribution
on wages above the government's limit); eobi.gov.pk (no answer; only newspaper reports found, which say the courts
disagree on the EOBI wage base); bolagsverket.se (bot check, not bypassed); GDPR Art. 17(3)(b) and 5(1)(e) (I rely on
the quotes already in `ds-person-standards-check.md`, read there from publications.europa.eu); Microsoft's
`SetWindowDisplayAffinity` page. Reference-system statements (SAP, Dynamics, Business Central) are general knowledge.

---

## Part A: "Needs you now"

### A1. Device checks and outside contacts (priority and timing only)

| Item | Lead recommendation | Verdict | Reason | Source |
|---|---|---|---|---|
| PAY-PK | Now (long lead time) | AGREE, first | Production payroll stays parallel-only until sign-off; S11 waits on round 1. It also decides two open points below (PESSI base, EOBI base), so the company-rate build should not run ahead of round 1 | S5 |
| P1 | Now (long lead time) | AGREE, first | Vendor onboarding takes weeks and blocks the first Phase 5 item. Send Inexchange/Maventa and Storecove the same day | — |
| (not in the lead's "now" list) K1, K3, BR-1, P3 | Later sections | AMEND: start now too | Same reasoning as PAY-PK and P1: all four are outside-party lead times (FBR sandbox company, PK tax lawyer, trademark search for "Itqan", SES production access). BR-1 is the costliest to learn late: the name is already in the UI, logo and icons. K3's lawyer can take the PK half of LAW-WHO and PK-CNIC in the same engagement | — |
| ACC-DEVICE + A-VO + HR-DEV + DS-F2-DEV | Separate rows, "when ready" | AMEND: one device round | Do all four in one sitting on the promoted build, after the leftovers merge and the full run passes. One stack restart, one findings list. Testing earlier means testing a build that changes under you | — |
| N1 | Next time the iPad simulator is booted | AGREE, low | One switch; costs nothing to wait | — |
| N3 | Switch the new-Mac lead to High effort | DISAGREE: close or re-confirm | The row is from 2026-11-22 and "not re-checked since". Your later rule (D-44, same date) says both leads run default effort and use high only for security reviews. The row and the rule conflict; one of them is stale | — |
| N12 | Danish native check | AMEND: batch it | Fold N12, Z-E3-14 (sort words), DS-C9 (b) and DS-S6a into one nb/sv/da word list and send it once (it is the same job as C2). Four separate asks to a native speaker waste their time | — |

### A2. INV-PUR: Inventory J1–J4

| Item | Lead recommendation | Verdict | Reason | Source |
|---|---|---|---|---|
| J1 Inventory in agreements at INV-1; the new rows "included", off by default (Purchasing follows) | Yes | AGREE, with one gate row | Demo companies and tests need the module from INV-1, and "Coming later" hides the unbuilt parts. Add a go-live gate: no real agreement may include a module whose base features are not released. Included-versus-add-on is a pricing call that stays free to change until the first sale; say that in the answer so nobody treats it as final | plan §5 J1 |
| J2 Posting core 5.13a as its own Accounts flow after INV-1, before INV-2 | Yes | AGREE | INV-2 cannot post without it. Condition: the Define step writes the contract against both first users (Inventory and A5/Payroll), even though only one is wired first; otherwise it gets reshaped by the second user | plan §5 J2 |
| J3 One `LANDED_COST_CLEARING` role | Yes | AGREE | One balance, one ageing, GRNI keeps its single meaning. Take review note N3 with it (freight on returned units should not land in the shrinkage account) | plan §5 J3; review N3 |
| J4 Permission table and default roles | Yes | AMEND | Two changes before you approve. (1) Review N4: blind counting is a fraud control, so it moves from operational settings to the Finance Manager's settings. (2) The Inventory Manager holds the stock and, by default, also approves adjustments and count variances. Custody and write-off approval in one role is the classic gap; the "not your own document" rule does not close it when the creator reports to the approver. Default `ADJUSTMENT.APPROVE` and `COUNT.APPROVE` to the Finance Manager (and Owner); a company can grant them to the Inventory Manager, ideally under an amount limit | plan §3.4; review N4 |

### A3. INV-PUR: Purchase 1–19

| # | Lead recommendation | Verdict | Reason |
|---|---|---|---|
| 1 Receipt wording in ADR-018 | Yes, in the single amendment | AGREE | One receipt number, one place for GRNI |
| 2 Period-end accrual on `ACCRUED_PURCHASES`, person-posted | Yes | AGREE | Books are right either way; avoids a new posting client. Make the list carry dimensions so a large company's accrual is not one lump |
| 3 Post with a payment hold; exact tolerances by default | Yes | AGREE | Hiding a real liability is worse than holding the payment |
| 4 Touchless posting | Yes, three-way only | AGREE, with two conditions | Three-way only is right. Add: never touchless for a supplier's first bill or while a bank-detail change is pending or recent; and where touchless is on, "receiver is not the buyer" is enforced, not the warn default of decision 13 |
| 5 Stock-line commitments only with "control stock purchases" | Yes | AGREE | Matches how ADR-022 measures available budget |
| 6 One approver on every requisition and order in the base feature | Yes | AMEND | As written, the same spend is approved twice (requisition, then order). An order made from an approved requisition, same supplier and not above the approved value, should carry that approval; ask again only when it rises, changes, or has no requisition. Otherwise small companies approve everything twice and large ones buy the add-on just to escape it |
| 7 Re-approval on any increase, supplier, line or account change | Yes | AGREE | Stops "approve small, raise later"; the percentage is a setting |
| 8 "No order, no pay" off / warn / refuse | Yes, off by default | AGREE | — |
| 9 Over-delivery refused by default | Yes | AGREE | Note for the build: weight- and length-based goods (PK textiles, bulk) need the tolerance per item or unit group too, not only per company or supplier |
| 10 Group purchase agreements | Yes (b), only after its ADR-036 section is accepted | AGREE | The lead's limit is the right one: this crosses the company boundary. The section must also say that a sole-proprietor supplier's tax id is a personal number in Pakistan and Sweden (S6), so it is personal data crossing companies; and franchise stays opt-in (RULES §8) |
| 11 Simple RFQ in the first round | Yes | AGREE | Small; keep it late (PUR-3b) so it never blocks the order-to-bill core |
| 12 Rename `SUPPLIER_PORTAL`, default off | Yes | AGREE | — |
| 13 Further separation-of-duties links as warn-by-default settings | Yes | AGREE | With the exception written into decision 4 |
| 14 PDF and e-mail first, Peppol ordering later | Yes | AGREE | The "no ordering duty for private businesses" point is general knowledge; I did not check a source. It goes to the country accountant, as the draft says |
| 15 Price source order; flag, no separate override approval | Yes | AGREE | The order approval already covers the price |
| 16 Drop ship with Sales, subcontracting with Manufacturing | Yes | AGREE | — |
| 17 Import shipments as the last slice, off by default | Yes | AGREE | For PK importers duty is normally paid to customs with no supplier bill, so the "bill to a customs supplier record" stopgap must be tested end to end in that slice |
| 18 Inter-company orders marked only | Yes | AGREE | — |
| 19 Receipts from e-invoice or ASN as drafts | Yes | AGREE | A supplier's own document must never post stock. Note it narrows the approved Inventory wording "auto-receipt" |

Timing: answer all 23 in one sitting soon. Nothing builds on them before the leftovers finish, but J2 moves the
roadmap and the answers unlock Define work, which is allowed prep.

### A4. Design and rule rows

| Item | Lead recommendation | Verdict | Reason | Source |
|---|---|---|---|---|
| Z-M1-11 (2) Spreading tick | Yes | AGREE | One rule for an Owner approving their own money step; an info line is weaker than the tick every other money step asks for | `zm1-decision-11.md` S13 |
| Z-M1-11 (1) Close gate lists checks as text; links on the period panel only | (reversible note) | AGREE | One extra step, and the gate stays free of buttons, which is the rule that keeps gates safe | `zm1-decision-11.md` NH-4 |
| Z-M4-13 (1) 0 limit | Invalid; fix RULES.md | AGREE | `RULES.md:192` says "`0` in the data means unlimited" while the server uses null. Two meanings for 0 is how a company ends up unlimited by a typo. Fix the wording, and keep the explicit `Unlimited | Number(n)` value | `RULES.md:192-193`; `zm4-decision-13.md` Q3 |
| Z-M4-13 (2) Dismiss reason | Required | AGREE | Dismissing an update that removes permissions means choosing to keep wider access than the standard role. That choice needs a recorded reason, enforced by the server | `zm4-decision-13.md` Q5 |
| Z-M4-13 (3) D4 changes | (review) | AGREE | "Sign out everywhere" with no choice matches what the server already does; the Unlimited switch and the Move-anyway tick are sound | `zm4-decision-13.md` Q2, Q3, Q7 |
| Z-E3-14 (1) Sort chip wording | Keep shared wording | AGREE | Per-column words multiply every string by four languages for little gain. Send the nb/sv/da words with the batched native check | `ze3-decision-14.md` Q1 |
| Z-E3-14 (2)–(6) | (reversible notes) | AGREE | All follow CO-A6 and CO-I5. For (6): do not add a Submitted column to Bills Waiting unless a user asks | `ze3-decision-14.md` |
| Z-E2-15 (1) HR pill | Keep your one-pill CO-E2 | AGREE | "No pill for the normal state" is what keeps a 5,000-row directory readable; "Changes {date}" already implies active | `ze2-decision-15.md` item 6 |
| Z-E2-15 (2) Five labels | Small tag | AGREE | They classify, they are not states. All five, including "Restricted" (it is already drawn in the Info tone, `NeoFeatureScreens.kt:372-374`) | `ze2-decision-15.md` item 3 |
| Z-E2-15 (3), (4) | (reversible notes) | AGREE | Shared toolbar, no look decision involved | `ze2-decision-15.md` items 11, 12 |
| Z-B2-16 (1) Phone app bar | Keep | AGREE, with one push | Wrap-then-grow is the only option that keeps your "never cut a number" rule. But the decision file found that names and file names grow the bar too (every record head defaults to "is a number"). Do the 3-line cap for names with the Z work, not as a LOW backlog row. Do not hide search | `zb2-decision-16.md` call 1 |
| Z-B2-16 (2) Sticky tabs (OC-5) | A small step after the design round | AMEND (timing) | Right that it is not part of B2. But give it a fixed place: before the first new-module App screens (Inventory records will have tabs). Built after, every new record page gets adopted twice | `zb2-decision-16.md` call 2 |
| DS-C9 (a) KPI tiles | Two across, accept | AGREE | The one-per-row fallback for long amounts is already in | `decisions-while-away.md` #4 |
| DS-C9 (b) | Native check | — | Goes into the batched native check | — |

### A5. Personal data and law

| Item | Lead recommendation | Verdict | Reason | Source |
|---|---|---|---|---|
| RISK-REVEAL | Accept, limits written into the privacy docs | AGREE | I checked whether macOS has a supported capture block, expecting to amend this. It does not: Apple calls the old window flag legacy and says not to use it to hide content. So the limits are real platform limits, and the mitigations (no copy, safe-window rule, 30 s, server audit per view) are the right ones. Add two lines to the acceptance: a date to re-check it (each major OS release), and the Windows capture block as a row if a Windows build ships | S3 |
| PICK-ID | Mask all but the last 4 | AMEND | Three changes. (1) Mask on the server: if the picker's response still carries the full number, the mask is cosmetic and the app holds every customer's ID in memory without the audited reveal. (2) Mask only personal numbers, not company registration numbers, which are public and are what makes the second line useful. (3) "Last 4" is wrong for Sweden: a sole trader's organisation number is the personal number, and its last four digits are the private part; the pattern must come from the country (Pakistan CNIC: last 4 is fine). Also log a row to check the same field on lists and exports; the picker is only one of its surfaces | S6; `decisions-while-away.md` #5 |
| PK-CNIC | Confirm; 3 DI points to a tax adviser | AGREE on the rule, AMEND the adviser list | I read s.23(1)(b) and s.8(1)(m) in FBR's text: the reading is right (manufacturer or importer to an unregistered distributor; no threshold). But the same section was changed by Finance Act 2026 and the draft does not mention it: an invoice for a taxable *or exempt* supply, and an advance-receipt invoice, must carry a "verifiable and unique FBR invoice number" from a date the Board notifies; Finance Act 2025 added the e-Bilty link for transported goods. Add both as points 4 and 5 for the adviser, because they change what 5.4 must build (exempt supplies and advances go through the adapter too) | S4 |
| LAW-WHO (1) Staff shown as "Neovatus" | Name staff to the auditor only, in an authorised extract | AMEND | The law asks "who made it" of the company's own records, and the company, not only its auditor, answers for its books. Do not wait for the lawyer to fix the cheap part: store a stable staff reference with the act at write time and show it to the customer ("Neovatus · ref 4821"). Then two staff are told apart, the record stands on its own, and the name can be released on request whichever way the lawyer answers | S1 |
| LAW-WHO (2) Retention | Longest retention, then anonymise | AMEND | Keep the rule; fix the clock. The seven years run from the end of the financial year the record belongs to, not from the day the person left. So a name may be anonymised only when the last financial year in which that person has entries, in any company they belonged to, has passed its retention. Non-bookkeeping audit events (roles, entitlements) need their own written basis and period; that is still open | S1; standards check 2b |
| LAW-WHO (3) Person reference | Add it | AGREE | It is also needed in the product, not only for auditors: see Part B rows 1 and 4 | S1 |

---

## Part B: the lead's decisions of 2026-12-16

| # | Decision | Verdict | Reason | Fix if any |
|---|---|---|---|---|
| 1 | DS-PERSON-1 person display | AGREE, one gap | One model, one text function, "(you)" by id, never an id or e-mail as a name: all sound, and the kinds map cleanly to what the server knows. Gap: with ids and e-mails gone, two people with the same name are identical on every audit and history row. That is common in a large Pakistani company, and it weakens the "who" the trail exists for | Show a short stable person reference (or employee number) when two different ids on a page share a name; always carry it in exports. Minor: check "Neovatus" as the actor word still reads right once customers know the product as Itqan |
| 2 | B2 Q1: separate platform route and scope; staff named only there | AGREE | Own scope, pinned client, staff-only answer, fails closed, and the tenant tests assert the platform route is never asked. This is least privilege done properly | None. The open point stays open: platform readers see company people as "Unknown person", against RULES §5 "who agreed to this" |
| 3 | Stand-in panel: "You can still decide while away." | AGREE | Telling a reader that they are an "Unknown person" is wrong on its face. The match is by id; the session name is display only, so nothing trusts a name | None |
| 4 | CSV: names not ids; formula guard; no number exemption | AGREE on the guard, AMEND on "never ids" | The guard now matches OWASP's list, full-width forms included, and fields with separators are quoted. No number exemption is right here: the only caller is the audit export, which has no amounts. If a money export ever uses this function, negative amounts will come out as text with a visible apostrophe; decide then, do not add an exemption now. But "never ids" contradicts the lead's own LAW-WHO answer to add a person reference | Add a person-reference column (not the internal UUID). Delete or fix `toHtmlReport`: it has no caller and writes `title`, `subtitle` and `companyName` into HTML unescaped |
| 5a | B2b: former member named again on their own company's reads | AGREE | The Swedish text is plain, and the name survives the soft delete, so no migration. The boundary (accepted membership of that company only) is correct. The correctness seat's real-database test (M1) is right to block the merge | Gate text: use the retention clock from LAW-WHO (2) |
| 5b | LOW-1: count REVOKED staff as STAFF; write-time actor kind to the backlog | AMEND | As a stopgap it fails toward privacy, and the case is rare, so accept it for now. But note what it does: it hides a member's name on their own company's later acts, which is the exact gap B2b exists to close. Deciding "staff or member" at read time from a person's assignments is wrong in both directions, and every event written before the fix stays ambiguous for good | Make "record the actor kind (and the staff reference) at write time" a release-gate row with an owner, not an open backlog row. It is the same change as LAW-WHO (1) |
| 6a | Leftovers before new modules | AGREE, one query | Right order. Query: the Payroll company-rate flow is three backend and three App RISK slices with two migrations, and by its own Define (J1) it unlocks no regular run today. It is new work, not a leftover | Keep its Define; build it after the practitioner's round 1 (PAY-PK), which may change the confirmable keys and the PESSI base |
| 6b | One full run per app, split across the Macs, after all leftovers merge | AMEND | Fine on cost. Risk: many RISK merges (names, rights, payroll) land with no whole run between them, so a failure is harder to place | Record the merge order and SHAs so the run can be bisected; each RISK slice still needs its own neighbour set and risk check green before merge; say in `leads.md` that this run stands in for the daily develop runs of those days |
| 6c | That run also counts as the pre-promotion run | AGREE, one condition | `workflow.md:34` asks for one full run per repo before promotion, which this is | Only if the exact SHAs tested are the ones promoted. Any merge after the run voids it |
| 7 J3 | Blocker `STATUTORY_RATE_UNCONFIRMED` on a READY release | AGREE, widen it | Fail-closed is right. But the hole it closes is wider than the confirmable keys: the resolver reads every loaded release, so *any* key a READY edition leaves out falls back to an older UNCHECKED row | State the rule once: a non-PARALLEL run never uses an UNCHECKED row of any release, for any key. The J3 blocker is then one case of it |
| 7 L1 | Confirmable keys: PESSI rate and base; EOBI employer, employee, base | AGREE | Newspaper reports say the high courts disagree on the EOBI base, which supports letting the company confirm from its own notice. I could not reach eobi.gov.pk, so this stays unverified |  Put the EOBI base question in the practitioner pack |
| 7 L2 | One set per scheme | AGREE | A rate without its base is not a usable confirmation | None |
| 7 L3 | DRAFT is App-only | AGREE | Same as approval limits | None |
| 7 L4 | No notification upload; reference, issuer, date, quote, optional URL | AMEND | A PESSI demand is a paper letter. The second person cannot check a typed quote against a document they cannot see, so the four-eyes step proves less than it appears to | Fine to skip now (parallel-only). Make the upload a gate row for the first READY PK edition, not an open backlog row |
| 7 L5 | Corrections use the rows in force at their own calculation | AGREE | Same as pack rows; past approved runs stay frozen | None |
| 7 L6 | Log the figures in audit | AGREE | Public figures, not pay | None |
| 7 L7 | PESSI fixed base versus actual wage: backlog; "below-minimum-wage pay is the only case" | AMEND | PESSI's own page says 6 % "of the wages" of employees. With the minimum wage equal to the Rs 40,000 base, a full-month full-time worker comes out the same, so the lead is right for that case. Part-time staff and months with unpaid absence are not below-minimum-wage cases and can differ | Put it on the practitioner's question list now and make it a condition of the first READY PK edition |
| 7 L8 | Fix the "next free migration" line | AGREE | — | None |

---

## Top 5 things Jabran should decide differently or soon

1. **Start the outside contacts this week, and add four to the lead's two.** PAY-PK and P1 as recommended, plus K1
   (company for the FBR sandbox), K3 (PK tax lawyer, who can also take PK-CNIC and the PK half of LAW-WHO), BR-1
   (trademark search for the name) and P3 (SES access). All are waiting time that nothing in the build can shorten.
2. **Record "who" at write time, now.** One change settles three rows: the actor kind and a stable staff reference
   stored with each act (LAW-WHO 1, Part B 5b), and a person reference shown when names collide and in exports
   (Part B 1 and 4). Every day without it adds events that can never be fixed. Make it a release gate, not backlog.
3. **PICK-ID: do not approve "last 4" as written.** Mask on the server, only personal numbers, with the pattern per
   country (in Sweden the last four digits are the private part).
4. **J4 and Purchase 6 before you say "yes to all".** Move adjustment and count-variance approval off the Inventory
   Manager by default (and blind counting to the Finance Manager); let an order from an approved requisition carry
   that approval instead of asking twice.
5. **Hold the Payroll company-rate build until the practitioner's round 1.** It unlocks no real run today, and the
   practitioner may change its inputs (PESSI wage base, EOBI base, which keys a company confirms). Also add the two
   Finance Act 2026 points to the PK-CNIC adviser list before 5.4 is scoped.
