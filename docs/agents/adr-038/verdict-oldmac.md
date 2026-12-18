# Cross-lead verdict (old Mac): ADR-038 module needs

**Verdict: GAPS.** 0 HIGH, 6 MEDIUM, 12 LOW. All of them are edits to the draft. No decided row contradicts D-211, so
nothing goes back to Jabran as a RE-ASK. One question is still Jabran's (J-5), but the draft must first tell him what
"Refused" costs (M1). When M1 to M6 are in, the old Mac re-checks only those diffs. The LOWs go in without a re-check.

**What was read**
- The draft: workspace `docs/drafts/ADR-038-module-needs.md` at master `8cc68810` (437 lines).
- The code: BE `origin/develop` `2751980b` (#136 merged), the same SHA the draft names. Read only, with `git show` and `git grep`.
- The docs:
  - `docs/inbox/leads.md` L-575 to L-603;
  - `.review-channel/lead-decisions.md` D-211;
  - `docs/PRINCIPLES.md` 13 and 14;
  - `docs/agents/adr-016-v2/fable-dependency-principle.md` §2;
  - `docs/agents/feature-catalog/catalog.md`;
  - `docs/drafts/purchase-scope.md` and `docs/drafts/sales-scope.md`;
  - `items-inventory-scope.md:486`;
  - BE `docs/api/accounts-a1.md:1590-1594`, `docs/api/payroll-v2-p2.md:505-514`, `docs/api/accounts-f-design.md:47`, `docs/adr/ADR-022-budget-control.md:5-8`, `:56` and `:185`, and `docs/risk-paths.txt`.
- My earlier verdicts, for style and depth.

## The checks the lead asked for

1. **Decided rows against D-211.**
   - D1 to D4 match J-1 word for word.
   - D5 matches J-2: it names the narrowest entry, and the closure adds FINANCE (§1.3).
   - D6 matches J-2 exactly.
   - D7 is today's rule (`EntitlementResolution.kt:243`, `:404-417`), moved with no change in behaviour.
   - Nothing narrows an approved answer, except that C-3 would narrow J-1's override in practice. It is rightly sent to Jabran, but without the cost stated (M1).
2. **Sources of the proposed rows.** The code facts hold:
   - P1 `ReceivablesControllers.kt:59` is gated by `RECEIVABLES`;
   - P2 `SupplierController.kt:47` is gated by `PAYABLES`;
   - P3 `catalog.md:117` says "needs FINANCE";
   - P3 and P4 match `MachinePostingService.kt:307-311` and `accounts-a1.md:1592`;
   - P10 matches `purchase-scope.md:240` and `sales-scope.md:260`;
   - P11 matches `purchase-scope.md:521` and `:528`;
   - P12 matches `sales-scope.md:76`.

   Some need fixes:
   - P5's source is Proposed, not approved (L3).
   - P3 and P4 are read at company level, as the code reads them, and the draft says posting is "built" when it is not (L4).
   - Inter-company sales and purchases are missing (L6).
3. **One meaning of read-only.** The definition is right. Four paths could still write, or move money, once it is built:
   - the read-only-safe list (M2);
   - the gate's `read` flag (M3);
   - jobs, relays and writes going out of the module (M4);
   - area carriage (M5).
4. **The 45 released features vs `released = false`.** Both the old Mac's (5) slice and NEEDS-1 claim the change. The helpers cannot even set it (L1).
5. **The slices.**
   - NEEDS-1 as RISK with two seats: right.
   - BE before App: right.
   - NEEDS-3's report first: right.
   - Failing closed on an org outage is not written down, and neither is the user-service mechanism (L7).
   - risk-paths are not mentioned (L8).
   - The Payroll part has no owner named (L10).
6. **The Jabran questions.**
   - J-1 and J-4 each have a recommendation and a reason.
   - J-2 and J-3 are deferrals the leads can make themselves (L2).
   - J-5 lacks the effect of its recommendation (M1).
   - No money or product call is taken by the leads.
7. **Legal-duty exemptions and an ended module keeping read access.** The security and data-retention side is not stated (M6).

Wording: there is no "NeoERP" or "ERP" in any text a person reads (§1.12 checked).

---

## Findings

### MEDIUM

**M1. §1.6 legal-duty row, §6.2 C-3, §3.3 J-5: "Refused" takes away J-1's override for Payroll in every market, and the draft does not say so.**
- **Problem: duties are forced on.** The resolver forces every statutory feature on in its country: `EntitlementResolution.kt:388-389`, "A legal duty is on for its country; a company row cannot switch it off". `STATUTORY_PK`, `STATUTORY_NO`, `_SE`, `_DK`, `_FI` and `_IS` are all released (`EntitlementCatalog.kt:156-163`). So every PAYROLL company in all six markets has a duty "in effect". J-5 "Refused" therefore means HRMS can never be removed by override from any Payroll company.
- **Problem: some of those duties are not built.** Five of the six are unbuilt: `catalog.md:118` says `STATUTORY_NO` is "not authorised to build", and a word search finds no service code naming `STATUTORY_NO/SE/DK/FI/IS`. The block would come from duties the product does not perform.
- **Problem: C-3 is not "as today".** `STATUTORY_FEATURE_REQUIRED` (`EntitlementService.kt:560-568`) refuses only switching the statutory feature itself off. No module removal is refused today. So C-3 is new behaviour, yet it is listed as "Resolved … Leads".
- **Change: split the §1.6 row.**
  - (a) The dependant is a statutory feature (FBR or EHF → document output): refused, as today.
  - (b) The dependant is a module that carries a duty in effect: decided by J-5.
- **Change: C-3 status.** Mark it "open: J-5", not resolved.
- **Change: rewrite J-5 with its cost and options.**
  - A, refused: no override for Payroll in PK, NO, SE, DK, FI or IS.
  - B, allowed: the override dialog says the duty now rests with the company outside Itqan.
  - C, refused only where the duty's feature is built and released.
  - The draft's own recommendation stands, but next to that effect.
- **Change: link to L-7.** An unbuilt statutory feature that is released is a question for its own owner. Payroll's are the old Mac's.

**M2. §2.1 "Allowed": the read-only-safe list can let money or legal filings out.**
- **Problem: some "exports" are actions.** To a user, a bank file is an export. Examples:
  - `PAYROLL.PAY_BANK_FILES`, "Bank files, mark as paid" (`catalog.md:116`);
  - `FINANCE.PAYMENT_FILES`;
  - e-invoice sending;
  - A-melding and FBR submissions.

  The draft's list rule is "exports and reports that use POST", with nothing that keeps these off it.
- **Problem: the exemption must not change `read`.** `read` also picks the bounded-stale answer and `TenantOperationKind.NON_AUTHORITATIVE_READ` vs `MUTATION` (`ServiceAuthorization.kt:84`, `:140`). Export jobs insert rows (`ExportJobController.kt:66-68`, `@CriticalAction` T1).
- **Change: §2.1 "Refused" gains a sentence.** "Never read-only-safe, whatever the HTTP method: output that instructs a payment, reaches an authority or is sent to a counterparty (bank and payment files, e-invoice send, statutory submissions, mark as paid)."
- **Change: the list test.** It fails when such an endpoint is listed, and each entry is reviewed by the security seat.
- **Change: §2.2.** A read-only-safe POST changes only the module-state check, never `read`, its freshness or its operation kind.

**M3. §1.1 and §2.2: the gate's `read` flag means "fresh or bounded-stale", not "read or write". Read-only cannot key on it.**
- **Problem: what `read` says.** `EntitlementGate.check` documents `read` as "a bounded-stale answer may serve" (`EntitlementGate.kt:29-31`). Call sites use it for freshness:
  - hr's machine reads for payroll pass `read = false` (`EmployeeFactsReadService.kt:458`, `PayrollEmployeeFactsService.kt:111`);
  - accounts' approval-limits check, used inside submit paths, passes `read = true` (`ApprovalLimitsConfiguration.kt:79`);
  - `PayrollHrMachineReads.kt:92`, `PayslipsGate.kt:22`, `EmployeePayController.kt:142` and `PayRunController.kt:181` pass `read = true`.
- **Problem: the effect.** If READ_ONLY passes `read = true` and refuses `read = false`, real reads are refused and some checks in write paths pass.
- **Change: a separate operation class.** NEEDS-1 adds an explicit READ or WRITE class to the gate, separate from freshness. Human endpoints take it from the HTTP method, as `ServiceAuthorization.kt:84` does now.
- **Change: list the call sites.** §1.10 lists every `check`/`require` call site in service code with its class:
  - accounts: `AccountsEntitlementConfig.kt:40`, `:45`, `:51` and `:57`, `ApprovalLimitsConfiguration.kt:79`, `MachinePostingService.kt:214` and `:307`, `RecurringJournalJob.kt:218`;
  - hr: the two above;
  - payroll: the four above.
- **Change: a guard.** An arch test fails a new call site that does not state its class.

**M4. §2.1 "Jobs" and "Inbound writes" pause the wrong things, and say nothing about writes going out.**
- **Problem: "no write work" pauses the relays.** Taken literally, it pauses the relays of facts already committed:
  - payroll's audit and workflow outbox dispatchers (`PayrollOutboxDispatchers.kt:119`, `:203`);
  - hr's audit outbox (`HrOutboxDispatchers.kt:102`).

  That stalls the audit trail of the read-only module's own reads, exports and the override itself. Audit is a security control.
- **Problem: "held" is not defined.** Payroll's org feed is leased across companies (`PayrollOrgEvents.kt:72-80`), so "held" can only mean stored in the inbox and not processed. Retention deletes only DONE rows (`:243-259`). The draft should say so, so that no builder pauses the poll or purges held rows.
- **Problem: writes going out.** A read-only module must not write into its owners either. Accounts already checks the source module as a write for a machine posting (`MachinePostingService.kt:214`, `:307`). A reversal checks FINANCE and the source module (`accounts-a1.md:1594`). Nothing in the draft makes this a rule for the next owner endpoints: ACC-SAL-API invoices from Sales, and bills from Purchasing.
- **Change: three classes of job.**
  - (a) Business jobs pause.
  - (b) Relays of already-committed facts (audit, workflow, link and notice outboxes) and housekeeping (`PayrollCommon.kt:275`, the step-up sweep) keep running.
  - (c) Retention purges and erasure go to L-5.
- **Change: define "held".** Held = stored in the module's inbox, acked to the feed, not processed, never purged while held.
- **Change: a new "Outbound writes" row.** "Every owner endpoint that takes a machine write for a dependant checks the dependant's module state as a write (`MachinePostingService.kt:307` pattern)."
- **Change: tests.** Add this to `NeedsResolutionTest` or `ReadOnlyModuleGateTest` and to the per-module checklist in §2.4. `DeclaredCrossModuleCallsTest` (L-9) is its natural guard.

**M5. §1.8 and §2.2: a read-only area is not carried fail-closed, and NEEDS-1 does not build it.**
- **Problem: the area answer has no state.** §2.2 carries read-only as `on: false` plus `state` for modules only. `AreaEntitlement` has only `on` (`EffectiveEntitlements.kt:44-48`), and `checkArea` passes on `answer.on` (`EntitlementGate.kt:101`).
- **Problem: the old library would allow writes.** If org reports a read-only area as `on: true`, a library at develop allows every SHARED write, e.g. ITEMS create and import (`CatalogModel.kt:182`).
- **Problem: NEEDS-1 leaves areas out.** §2.4's NEEDS-1 row does not list areas, though §1.8 changes `EntitlementAreas.kt:37`. The AREA-1/2 Define C2 left "areas[] gains state" to this rule.
- **Change: §2.2 sentence.** "A read-only area is carried as for modules: `on: false`, `state: READ_ONLY`; `checkArea` passes reads and picks on that state."
- **Change: the §2.4 NEEDS-1 row** adds `EntitlementAreas.kt`, the area `state`, `checkArea`, and `ReadOnlyModuleGateTest` cases for an area.

**M6. §2.3, §2.4, §3.3 J-4 and §6.3 L-5: the security and data-protection side of read-only, and of "ended keeps read", is not stated.**
- **Problem: J-4 has no end date.** The recommendation keeps HR and Payroll personal data reachable after the contract ends, until a Super Admin acts. The draft names bookkeeping law ("not verified") but not the other side:
  - storage limitation;
  - a processor's duty to delete or return personal data at the end of the service (GDPR Art. 28(3)(g); **not verified here**, check the official text before Jabran sees it);
  - who keeps reading: every member who still holds read codes.
- **Problem: data-subject requests in the needs case.** HRMS removed by override makes Payroll read-only, but HRMS itself is off, so its data cannot be read at all (`EntitlementGate.kt:48`). A data-subject access or erasure request then cannot be met for HR data. Payroll's live HR reads are refused too (`PayrollEmployeeFactsService.kt:111`).
- **Change: J-4 text.** It names both sides and proposes a bounded window, e.g. "read-only for N months, then export and off", checked against the official sources (lead rule: decide with sources).
- **Change: L-5 becomes a named list, each item with an owner and a reviewer.**
  - data-subject access and erasure while a module is off or read-only;
  - statutory corrections: A-melding corrections, EOBI/PESSI, and FBR credit or debit notes within their windows (`sales-scope.md:309`, `:311`);
  - retention purges (`DocumentPurgeJob.kt:35`).
- **Change: §2.1 "Data".** "Nothing is deleted" gains "except a legal duty on L-5's list".

### LOW

**L1. §1.9, §4 NEEDS-1 and §6.3 L-7: `released = false` is claimed by two slices, and the helpers cannot set it.**
- **Problem: two owners.** The old Mac's (5) slice owns the change (L-588), and so does NEEDS-1 ("flips them if no earlier slice has").
- **Problem: the helpers.** `pay()` and `hr()` take no `released` parameter (`EntitlementCatalog.kt:125`, `:149`).
- **Problem: the word search.** My own word search finds 27 HRMS and PAYROLL codes that no service code names. They include `HR_GDPR` and `DOCUMENT_VAULT`, which are built, so the search is not good enough to act on.
- **Change: one owner.** (5) is the old Mac's NORMAL slice, before NEEDS-1. The catalogue is free since #136. It is widened to the HR and Payroll L-7 list, each feature checked against the code. FINANCE's go to the new Mac.
- **Change: the rule behind it** is the existing Jabran rule at `EntitlementCatalog.kt:71`.
- **Change: NEEDS-1** only pins the result in its snapshot.
- **Change: L-7.** "Payroll's are shared" becomes "Payroll's are the old Mac's" (D-211 follow-ups).
- **Change: J-3.** Its `released = false` part moves into (5).

**L2. §3.3 J-2 and J-3: these deferrals are the leads' call.**
- Change: move both to the "decided at its Define" row, as for Manufacturing and POS. Their needs go to Jabran at that Define. That leaves J-1, J-4 and J-5 for Jabran now.

**L3. §3.2 header and P5: P5's source is not an approved design.**
- **Problem.** The header says "each follows from an approved design", but ADR-022 stage 2 (D11) is Proposed (`ADR-022:6-7`).
- **Change.** Keep P5, worded "follows from what the feature is; confirmed at the `BUDGET_CONTROL` Define". It is unreleased, so nothing is sold under it.

**L4. P3, P4 and §1.6 "included" row: two corrections.**
- **Company level.** P4 is a COMPANY feature that needs PAYROLL, so it is read at company level (§1.5). Accounts already checks all payroll posting gates at company level (`MachinePostingService.kt:300-311`). So a company with Payroll on only at a branch (demo Bergen) cannot post, today or after. Add this case to L-8.
- **Not built.** Payroll posting is contracted but not built (`catalog.md:117` "Planned phase 4"; no posting code in payroll-service main). Change "Today's built behaviour" to "the contracted behaviour".
- **For Payroll's P2 Define.** Map `PAY_POSTING` off with `NEED_OFF` to `NOT_APPLICABLE` (`payroll-v2-p2.md:510`, posted when Finance comes on), never to "posting switched off".

**L5. §1.5 "no circle": define the graph's edges.**
- The edges are: a feature → its own module, yes; a module → its features, no. Otherwise P3 with P4 (`PAY_POSTING` → `FINANCE.PAYROLL_POSTING` → PAYROLL) reads as a circle.
- Add a `NeedsDeclarationTest` case pinning that P3 with P4 passes.

**L6. §3.2: inter-company Sales and Purchase are missing.**
- **Problem.** `SALES.INTERCOMPANY_SALES` (a new row, sales L3, `sales-scope.md:753`, "needs PR-9") and Purchase PO24 (`purchase-scope.md:218`) are not listed.
- **Problem.** PR-9 is `linkedCompanyId` on parties (`accounts-f-design.md:47`), not the `FINANCE.INTERCOMPANY` feature. That feature is released, and no service code names it.
- **Change.** List all three with P7, marked "FINANCE.INTERCOMPANY or none: settled at the Accounts F / PR-9 Define".

**L7. §1.10 user-service row and §2.2: the mechanism is misnamed, and failing closed on an outage is not written down.**
- **Problem: what `onCodes` is.** `onCodes` (`OrgModuleAccessClient.kt:78`) returns module and area codes. Its callers use them for what may be granted and for previews, not for the permissions a person holds at run time:
  - `RoleService.kt:973`;
  - `AccessChangeService.kt:1130`;
  - `AccessPreviewService.kt:208`;
  - `MembershipAccessService.kt:228`;
  - `PermissionService.kt:76`;
  - `OnboardingService.kt:1237`.
- **Change: the grant rule.** State it for READ_ONLY: read-class codes only.
- **Change: failing closed on an org outage.** State it in §2.2:
  - inside `onCodes` (the #133 guard scan), an unknown `state` value → `OrgUnavailableException`, 503 `ORG_UNAVAILABLE`;
  - an older org with no `state` → today's `on`;
  - the library: an unknown state → 503, never widened.
- **Change: own-data codes.** The READ/PICK allow-list misses own-data read codes, e.g. ESS payslips. List the HR and Payroll read codes at the Define.

**L8. §4 NEEDS-1: risk-paths.**
- **Already RISK:** the catalogue, org's entitlement, agreement and facts code, the library and payroll-service (`risk-paths.txt:93`, `:113`, `:147-160`).
- **Change: name in NEEDS-1** that these are added, as #136 sec L4 did:
  - the new guard tests (`NeedsDeclarationTest`, `ReadOnlyModuleGateTest`, the `EntitlementRuleArchitectureTest` extension in `architecture-tests/`, `DeclaredCrossModuleCallsTest`);
  - the read-only-safe list's file;
  - org's delivery code for the override, if it sits outside the globs.

**L9. §1.6 "before the reason gate": only true for one of the two services.**
- **Problem.** It holds for `EntitlementService` (`:530`). In `AgreementService` the reason gate runs first (`validate` `:184` and `:236`, before `requireSellableModules` `:186` and `:238`).
- **Change.** Say that the agreement-side needs checks go before `validate`.

**L10. §4 NEEDS-1: Payroll's part needs its owner.**
- **Problem.** NEEDS-1 changes payroll-service (the job and inbox sweep). Payroll is the old Mac's.
- **Change.**
  - The old Mac reviews the payroll diff as Payroll owner.
  - NEEDS-1 takes develop after #135, which changes payroll's outbox, before it touches payroll.

**L11. §1.11 and NEEDS-3: the Trondheim Detalj fix.**
- Recommend adding the HRMS company row (the group agreement already covers HRMS), not dropping PAYROLL. That keeps the franchise-payroll demo. The old Mac, as Payroll owner, agrees.

**L12. §2.1: what a read-only module shows of its missing need.**
- Add: "Data a read-only module reads live from its missing need is not shown ('no owner, no values')."
- Example: Payroll read-only with HRMS off, where HR reads are refused (`PayrollEmployeeFactsService.kt:111`).
- Payroll's screens are checked at the Define.

---

## P13: what this changes elsewhere

**Work in flight or queued that the draft touches:**
- **#135 PERSON-ID-ALL-2b** (old Mac): LOW round running. It changes payroll's outbox, which NEEDS-1's payroll sweep also touches.
- **(5) `released = false`** (old Mac, not started): NEEDS-1 claims it as well (L1).
- **The Payroll next-phase plan** (old Mac): `COST_CENTRES`, the outside-books export, and the P2 posting Define (L4).
- **The INV-1 Define** (new Mac): untouched. Areas change only in NEEDS-1 (M5).

**Options:**
- **A.** (5), widened to the HR and Payroll list, goes before NEEDS-1, and NEEDS-1 asserts the result. No double edit of the catalogue.
- **B.** NEEDS-1 does it all. That puts Payroll's catalogue rows on a new-Mac RISK lane and makes it bigger.

**Recommendation: A.**
- (5) starts after #135 merges.
- NEEDS-1 takes develop after both.
- The old Mac reviews NEEDS-1's payroll diff.
- Nothing running stops.

---

## Re-check

**Verdict: READY (cross-lead final).** All 6 MEDIUM and 12 LOW are closed, with no RE-ASK. The changes add four new LOWs.
They fold in without another re-check, but N1 to N3 must be in before §7.2 goes to Jabran.

**What was read:** workspace `docs/drafts/ADR-038-module-needs.md` at `b3bf459c`, its "Changes after verdict" table, and the
diff against `8cc68810`. Code facts are as in my first pass (BE `2751980b`). `catalog.md:119` was re-checked for `STATUTORY_NO`.

### Status of each finding

| Finding | Status | Where it is fixed |
|---|---|---|
| M1 | Closed | §1.6 split into (a), statutory feature, as today, and (b), a module with a duty, open as J-5. C-3 is "Open: J-5" and called new behaviour. J-5 gives the cost of A in all six markets, notes that five duties are unbuilt, and lists options A, B and C. §7.2 Q3 repeats it in plain words |
| M2 | Closed | §2.1 has the never-safe sentence (bank and payment files, e-invoice send, filings, mark as paid). §2.2: listing changes only the state check, not `read`, freshness or `MUTATION`. `ReadOnlySafeListTest` has a security-seat review |
| M3 | Closed | §1.1 and §2.2 add an operation class separate from `read`. §1.10 lists every call site with its class. `GateOperationClassArchitectureTest`. The payroll READ rows are confirmed at the Define (§6.1) |
| M4 | Closed | Three classes of job (relays and housekeeping keep running). "Held" means stored, acked, not processed, never purged while held, and the poll is not paused. There is an "Outbound writes" row with `OutboundWriteTest`, a per-module checklist, and C-8 and C-9 |
| M5 | Closed | §1.8 and §2.2 carry the area as `on: false` plus `state`. `checkArea` reads the state. NEEDS-1 builds `EntitlementAreas.kt`. Gate test cases cover areas |
| M6 | Closed, with N1 and N2 | §2.3 states both sides. J-4 and Q2 offer a bounded window. L-5 is a named table with owners and reviewers: access and erasure while HR is off, statutory corrections, purges, and delete-or-return |
| L1 | Closed | Slice (5) is the one owner, after #135 and before NEEDS-1, with the helper argument. NEEDS-1 only pins the result. L-7 is reassigned |
| L2 | Closed | J-2 and J-3 move to "Deferred by the leads to each Define" |
| L3 | Closed | The §3.2 header has its exception, and P5 says "Proposed, confirmed at the Define" |
| L4 | Closed | P3: "contracted, not built", with the P2 `NEED_OFF` → `NOT_APPLICABLE` mapping. P4 is read at company level, and Bergen is added to L-8 |
| L5 | Closed | §1.5 defines the edges. A test pins that P3 with P4 is not a circle (see N4 for wording) |
| L6 | Closed | P7b covers inter-company sales and PO24. PR-9 is not `FINANCE.INTERCOMPANY`, and that question is deferred to the F / PR-9 Define |
| L7 | Closed | The grant rule is stated. `onCodes` is described correctly. An unknown state gives 503 `ORG_UNAVAILABLE` in the library and in user-service. An older org's `on` decides. Own-data read codes are listed at the Define |
| L8 | Closed | The NEEDS-1 row names the paths already RISK and the additions |
| L9 | Closed | §1.6 and NEEDS-1: the agreement-side checks run before `validate` |
| L10 | Closed | The old Mac reviews the payroll diff. NEEDS-1 runs after #135 and (5) |
| L11 | Closed | §1.11 and NEEDS-3 add the HRMS company row |
| L12 | Closed | §2.1 has a "Missing-need data" row |

### The three §7.2 questions
Each has facts, options, a recommendation and a reason:
- **Q1** (Inventory without Accounts): (b), because stock-only customers exist.
- **Q2** (read access after a module ends): (c), 90 days, then export, then off.
- **Q3** (override with a duty in effect): (A). The M1 cost is shown in J-5 ("no override for any Payroll company in PK, NO, SE, DK, FI or IS") and in Q3's facts.

No lead-level item is left for Jabran, and no product or money call is taken by the leads.

### Is the GDPR use safe while unverified?
Mostly yes:
- Art. 5(1)(e) and 28(3)(g) are marked Not verified in §2.3, J-4, §6.1 and L-5.
- Q2 tells Jabran "the exact legal text is still to be checked".
- The delete-or-return item waits for J-4.

Two places still lean on the articles as if they were decided. They are N1 and N2.

### New findings (LOW)

**N1. §2.3 decides before J-4 does.**
- **Problem.** "So any read access after the end has a **fixed end date**, then a full export is handed over and the module goes off" is written as a rule. It rests partly on the unverified articles, while Q2 still offers (b), "read-only with no end".
- **Change.** Reword it as "Recommended (J-4): …". The rule is set only by Jabran's answer and the checked text.

**N2. §6.1 contradicts L-609 on when the law is checked.**
- **Problem.** §6.1 says "Check the official text before J-4 goes to Jabran", but L-609 plans to send all three questions after READY.
- **Change, pick one:**
  - (a) the new Mac fetches the official EUR-Lex text, URL and quote, before sending Q2 (lead rule: decide with sources); or
  - (b) §6.1 becomes "before the window is final", and Q2 goes as worded ("still to be checked").
- **Recommendation:** (a) if EUR-Lex loads, otherwise (b). Either way, nothing is decided on the articles.

**N3. J-5 and Q3 depend on slice (5), which needs the Payroll owner's yes.**
- **Problem.** The recommendation is "(A) together with marking the unbuilt Nordic duties as 'coming later'". Slice (5) says "the unbuilt statutory duties if their owner agrees". That owner is the old Mac.
- **The old-Mac lead should confirm it in its reply to L-609.** The basis is `catalog.md:119`, where `STATUTORY_NO` is "not authorised to build", plus the 2026-11-15 "Coming later" rule. Without that confirmation, Q3 must say that (A) blocks all six markets.
- **Side effect to state in (5):** Nordic Payroll companies then show those duties as "coming later". No data changes.

**N4. §1.10 `NeedsDeclarationTest` wording.**
- **Problem.** "(and P3 with P4 fails as a circle)" sits in a "Fails when" column, so it reads backwards.
- **Change.** Write "P3 with P4 is wrongly reported as a circle".
