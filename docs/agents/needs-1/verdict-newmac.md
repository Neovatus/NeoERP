# Cross-lead final verdict (new Mac): NEEDS-1 Define

**Verdict: GAPS.** 0 HIGH, 6 MEDIUM, 5 LOW, 5 INFO. The four-PR shape, the order, the rules R1–R21, J-1/J-4/J-5 and
both #138 security LOWs are carried correctly, and the code facts hold. None of the gaps opens a write or money hole
today (each fails closed or is inert while FINANCE needs nothing). They are places where the Define's own guards would
miss a case, or where a planned change does the opposite of its aim. All are edits to the Define; no question for
Jabran.

Read: BE `origin/ds/needs-1` `ed90c1e0` `docs/agents/needs-1/define.md`; code at `origin/develop` `3bd7400f`; WS
ADR-038 (Accepted, D-212), `docs/agents/adr-038/verdict-oldmac.md`, D-211/D-212/D-213, PRINCIPLES 14, RULES §3/§4,
workflow §3. Read only. No Gradle, nothing committed in BE.

Short paths as in the Define: `sec/`, `acc/`, `pay/`, `org/`, `usr/`, `cat/` (the Define's line 13-19 prefixes).

---

## Checks asked

### 1. Rules and MEDIUMs: slice, red test, done row

| Item | Slice | Red test | Done row |
|---|---|---|---|
| R1–R5, R13, R14 | 1.1 | `NeedsDeclarationTest` 1–16, `NeedsResolutionTest`, `EntitlementAreasTest` | **missing** (M1) |
| R6–R12, R20 LOW-2 | 1.2 | `NeedsRuleTest`, `NeedsOverrideTest`, `NeedsReasonGateOrderTest`, `AgreementNeedsTest`, `AgreementReleasedAddOnTest` | **missing** |
| R15–R18, R20 LOW-3 | 1.3 | `ReadOnlyModuleGateTest`, `GateReleasedCheckTest`, `ReadOnlySafe*`, `GateOperationClassArchitectureTest`, `ReadOnlyGrantRuleTest` | **missing** |
| R19, R21 | 1.4 (+1.3 `OutboundWriteTest`) | `PayrollReadOnly*`, `PayrollJobClassTest` | **missing** |
| Verdict M1–M6 | §9.1 table | named per row | **missing** |
| #138 sec LOW-2 | 1.2 (create, renew, `amendFeature`) | `AgreementReleasedAddOnTest` (3 + take-off) | **missing** |
| #138 sec LOW-3 | 1.3 | `GateReleasedCheckTest` (2) | **missing** |

Every rule and MEDIUM has a slice and a red test. There are no done rows anywhere (M1). The ADR's "whatever the HTTP
method" half of verdict M2 has no mechanism (M5).

### 2. The four-PR split

Order NEEDS-3 → 1.1 → 1.2 → 1.3 → 1.4 is right. NEEDS-3 first is pinned (D2). The Trondheim row is still missing on
develop (`scripts/seed-demo-tenants.sql:291-294`), so NEEDS-3 has not merged yet, which is correct for "before 1.1".
Half-shipped states:
- **After 1.1:** a broken need resolves `on: false` and every older reader refuses (fail closed). The library parser
  ignores unknown keys (`sec/web/entitlement/HttpEntitlementClient.kt:234`), and user-service reads only `on`
  (`usr/configuration/org/OrgModuleAccessClient.kt:108-109`). Nothing opens. The only freeze is a company with a broken
  need, which today is just Trondheim (NEEDS-3).
- **After 1.2:** only more refusals, plus the override. An override before 1.3 makes the module look OFF, not read-only:
  fail closed, dev only.
- **After 1.3, before 1.4:** a read-only payroll still processes org events, and the raw branch reader shows
  read-only branches as "Payroll off" (M3). Fail closed, but read-only does not yet work as defined (L2: extend the
  no-promotion window).
- Each PR is safe alone. None widens access.

### 3. Code facts (spot-checked at `origin/develop`, all hold)

`EntitlementGate.kt:29-31`, `:42`, `:48`, `:49`, `:89-103`, `:101`, `:109-118`; `ServiceAuthorization.kt:84`, `:120`,
`:122`, `:140`; `NeoErpSecurityProperties.kt:191-193`; `EntitlementSource.kt:116`; `Endpoints.kt:81-91`;
`Refusals.kt:48`; `EntitlementService.kt:199`, `:214`, `:245`, `:254`, `:304`, `:375`, `:386`, `:435`, `:439`,
`:529-531`, `:639-642`, `:734`; `AgreementService.kt:177`, `:184`/`:186`, `:229`, `:236`/`:238`, `:316`, `:531`/`:538`/`:541`,
`:581`/`:588`, `:639`/`:648`/`:659`, `:820`; `Agreement.kt:291-306`, `:333-345`; `AgreementUseCases.kt:194-200`;
`CompanyRepository.kt:21-38`; `AgreementAutoRenewalJob.kt:69`; `PlatformAuthorities.kt:15`;
`EntitlementController.kt:204`; `EntitlementResolution.kt:63-75`, `:243`, `:384-389`, `:404-417`, `:422-435`;
`EntitlementAreas.kt:9-15`, `:37`; `cat/EntitlementCatalog.kt:22-33`, `:106`, `:109-110`, `:128-182` (HRMS 3/16,
PAYROLL 5/15, so 31/8), `:161`, `:164-170`, `:196`, `:201`, `:283-291`; `MachinePostingService.kt:214`, `:293-294`,
`:307-313`; `RoleAccountsReadService.kt:58`, `:60`; `PayrollOrgEvents.kt:72`, `:79-100`, `:118-129`, `:247`, `:253-266`;
payroll `@Scheduled` 5 in 3 files; payroll mappings 42 GET / 39 POST / 9 PUT / 3 DELETE / 1 PATCH; `PayrollCommon.kt:28-63`
codes; `risk-paths.txt:93`, `:113`, `:147-165`, `:169`, `:290`; `risk-check.sh:477`.

Recounts:
- **Gate calls "11 + 2": holds.** `git grep -E "(gate|entitlements)\.(check|require|checkArea)\("` over all main code
  gives accounts 5, hr 2, payroll 4, and the library 2.
- **The port calls:** `requireForWrite` 23, `requireForMachineWrite` 8, `requireModuleForMachine` 8. All hold.
- **The "six read paths via `requireForWrite`":** the six sites are right, but they are **not reads**. Each one answers
  "would this write or action be allowed" for an action hint (M6).
- **Not counted:** payroll reads `EntitlementSource.effective` directly (`OrgBranchEntitlements`), outside the gate
  (M3).

### 4. §9.2 points

- **Empty read-only-safe list: agree.** PAYROLL has no export or report POST. FINANCE's exports would be dead entries.
  Ship the mechanism with a planted fixture.
- **LOW-2 skips addenda: agree, verified.** `AgreementAddendum` holds `modules` only (`org/domain/model/agreement/Agreement.kt:333-345`),
  and so does `CreateAddendumCommand` (`AgreementUseCases.kt:194-200`). The add-ons a franchise gets come from an
  agreement that the create/renew/`amendFeature` refusals already cover. See L4 on legacy rows at renewal.
- **D6, three `optional` statements: agree.** They match the machine-client edges:
  - HRMS→FINANCE: `MachineClientCatalog.kt:174`;
  - HRMS→PAYROLL: `:184`;
  - FINANCE→HRMS: `:207`.

  One of the three does not degrade to "no values" today: FINANCE→HRMS departments (L5). HRMS→FINANCE does degrade
  (`hr/application/service/employee/EmployeeViews.kt:164`: empty map).
- **D7, payroll keeps 422 `HRMS_NOT_ENABLED` for HR-live reads: agree.** It is fail closed, and per P14 the screen says
  what is needed. It depends on M3, or payroll's own-data reads at branches fail too.

### 5. D5: see the recommendation at the end

### 6. Fail closed

- **Org outage:** 503. Unknown or contradicting `state`: 503 in the library and in `onCodes`, and fail-soft in the
  bootstrap. An older org without `state` lets `on` decide. All good.
- **Machine paths:** hr's and payroll's machine reads are classed READ, and accounts' posting and jobs WRITE
  (`OutboundWriteTest`).
- **Not covered:** the payroll raw reader (M3).
- **Bank and statutory output:** POSTs are covered by the deny list. **GET** output is not (M5).
- **Audit:** the relays keep running, and the override audit sits in the write's own transaction.
- **Gaps:** feature state by operation (M2), and held-company starvation (M4).

### 7. Whole-system fit

- **Nothing is hard-coded to the four pairs.** D7 moves from `STATUTORY_INVOICING_DUTIES` (`EntitlementResolution.kt:243`)
  into `needs`. J-5 is the generic `statutory && released && applies && on`.
- **Payroll-only code by design:** test 15 is a deliberate tripwire, and the held inbox is payroll's (the ADR's
  per-module checklist).
- **Customer types:**
  - back-office HR + Payroll without Finance: P4 is `NEED_OFF`, with no refusal;
  - stock-only Inventory: J-1 no, so P6 only;
  - franchises: per-child check under the child's scope;
  - branches: per place.
- **Weak spots:** the branch-level payroll reader (M3), and starvation across tenants (M4).

---

## Findings

### MEDIUM

**M1. Define §2–§3: no done rows.** Workflow §3 step 1 requires done rows, and step 4 needs "every done row has
evidence". The Define has red tests and pins, but no done list.
- **Change:** add a §3.5 "Done rows" table per PR:
  - one row per R1–R21, verdict M1–M6, sec LOW-2 and LOW-3, and M2–M6 below, each naming its red test(s);
  - non-test rows: the contract doc updated (§5); the risk-paths additions (§6); the `KNOWN_FILES` re-pin if
    `ModuleFeatureCatalogTest.kt` moves; NEEDS-3 merged before 1.1; the no-promotion window recorded in
    PROJECT-STATE; the old Mac's Payroll-owner OK on 1.4; the new Mac's Accounts OK on 1.3.

**M2. `sec/web/entitlement/EntitlementGate.kt:51-76`, Define §3.3 "Gate": the feature rule is written only for a READ in a
READ_ONLY module. It does not say what a WRITE does when the module is ON at the branch but a COMPANY-scope feature is
READ_ONLY at company level.**
- **How it arises:** COMPANY features are read from the company set (`:56-61`). Example: PAYROLL ON at branch B (HRMS
  on there), READ_ONLY at company (HRMS off by override). The feature then answers `on: false, state: READ_ONLY` (D8).
- **The risk:** a builder writing "feature passes when `state` is ON or READ_ONLY" lets that WRITE through. Today the
  same write is refused (the feature is off at company, `EntitlementResolution.kt:423`).
- **Change, rule text:** "A feature passes a WRITE only when `state = ON`; READ_ONLY or OFF refuses (403
  `MODULE_READ_ONLY` when the cause is `NEEDS_MISSING`, else `FEATURE_NOT_ENABLED`). A READ passes on ON or READ_ONLY.
  This is decided by the operation, whatever the module's state at the branch."
- **Change, the feature skip:** the skip at `:49` (`if (read && !gateReads) return`) stays keyed on `read`, never on
  the operation. Otherwise a read-only-safe POST with `features` would skip its feature check, against R16.
- **Red tests:** `ReadOnlyModuleGateTest.aWriteNeedingACompanyFeatureOfAReadOnlyCompanyIsRefusedAtAnOnBranch`, and
  `ReadOnlySafePostTest.aReadOnlySafePostStillChecksItsFeatures`.

**M3. `pay/infrastructure/client/OrgBranchFactsClient.kt:128-163` (`OrgBranchEntitlements`): payroll reads the shared
`EntitlementSource` directly and uses `payroll.on` and feature `on` per branch. It is not in the §3.3 call-site table,
and `GateOperationClassArchitectureTest` (gate calls only) cannot see it.**
- **Its callers:**
  - read paths: `EnginePayRunCalculator.kt:597`, `:713` (`read = true`);
  - write paths: `:168`, `:323`, `:333`;
  - also `EmployeePayGuards.kt:55`, `PayrollApprovalLimitService.kt:99` and `CountryRulesService.kt:55`.
- **The effect:** a READ_ONLY payroll reads as "Payroll off at this branch" (`BRANCH_PAYROLL_OFF`, or the module's
  cause). Own-data reads at branches then degrade, which contradicts 1.4's `ownDataReadsAnswer200`. Fail closed, no
  hole.
- **Change:**
  - `PayrollBranchEntitlement.Switch` gains `state` (or the port gains `operation`). Read callers accept READ_ONLY;
    write callers refuse it with `MODULE_READ_ONLY`.
  - Add a row "payroll raw reader (port + 8 callers)" to the class table.
  - Extend the arch test: no service code outside the library calls `EntitlementSource.effective` except listed
    readers with a stated class.
  - Red tests: `PayrollReadOnlyHttpTest.aRunViewWithBranchSegmentsAnswers200WhileReadOnly` and
    `.aCalculateAtABranchIs403ModuleReadOnly`.

**M4. Define §3.4 "Held" against `pay/infrastructure/persistence/org/PayrollOrgEventJdbcAdapters.kt:199-200` (`... GROUP BY
company_id ORDER BY min(next_attempt_at) LIMIT :limit`) and `PayrollOrgEvents.kt:121`: held companies starve the
others.**
- **Why:** a held company keeps its oldest `next_attempt_at`, because no attempt is counted (D11). So it stays at the
  head of the due list.
- **The effect:** with `batchSize` or more read-only companies, every round picks only held companies. Every other
  tenant's org events stop being processed.
- **Change:**
  - on a hold, move that company's PENDING rows' `next_attempt_at` forward by a hold interval (e.g. the poll delay,
    capped backoff), without incrementing `attempts` or parking;
  - or exclude held companies in the due query.

  Order stays by the stored sequence (`claimNext`, unchanged).
- **Red test:** `PayrollReadOnlyEventsTest.heldCompaniesNeverStarveOthers` (batchSize held companies plus one ON
  company; the ON company's row is DONE in the same round).

**M5. ADR §2.1 "Never read-only-safe, whatever the HTTP method" (verdict M2) has no mechanism in the Define.**
- **The gap:** a human GET is always READ (`ServiceAuthorization.kt:84`, Define §3.3). A GET that serves a bank or
  payment file, a statutory file or an e-invoice therefore passes in a read-only module. The deny list in
  `ReadOnlySafeListTest` only checks listed POSTs.
- **Today:** none of payroll's 42 GETs serves such output (grep for file/bank/statutory/export/download finds none), and
  `PAY_BANK_FILES` is unreleased. It binds Payroll P3 and the Accounts payment files later.
- **Change:**
  - `@ServiceEndpoint(neverReadOnly = true)` forces class WRITE for that handler whatever its method (it only
    tightens).
  - `ReadOnlySafeListTest.everyNeverSafeHandlerIsMarked`: any handler of any method under the deny-list codes or paths
    must carry it, with a planted GET bank-file fixture.
  - R16 gains the sentence.

**M6. Define §3.3 "Accounts' port callers" and D5: the six "reads" are write-action hints. Moving them to READ makes
their class false, the opposite of D5's aim.**
- **What each site does:**
  - `RecurringJournalReadService.kt:253-260`: "on for a write (a hint …)", which feeds `RecurringAction`;
  - `SpreadingReadService.kt:690-696`: `featureOff`, which feeds `approveAction` and `extras`;
  - `AccountRulesPageReader.kt:75-89`: whether a free-dimension column is editable;
  - `BudgetVersionReadService.kt:293`, `:317`: `write && !featureOn` and the export state;
  - `BudgetReportReadService.kt:395-404`: `exportAction`;
  - `FileJobExportService.kt:62`: inside the export POST itself.
- **The effect:** as READ in a read-only FINANCE they would answer "available", and the App would offer a write that
  then fails with 403 `MODULE_READ_ONLY`. That is a dead end (product promise). It is inert while FINANCE needs
  nothing.
- **Change:** replace D5 as in the recommendation below. The six stay write class. Export hints follow their
  endpoint's class: READ only if that POST is on the read-only-safe list.
- **Change, the test:** `FinanceFeaturesClassTest` pins "action hints use the write class". Without that pin, a hint
  could be moved to READ later and offer a write that then fails.

### LOW

**L1. Accounts catch-sets do not know `MODULE_READ_ONLY`.** Eight sites branch on `FEATURE_NOT_ENABLED` /
`MODULE_NOT_ENABLED`, and a new `MODULE_READ_ONLY` falls into their other branch:
- "an Org failure answers on": `RecurringJournalReadService.kt:259`, `SpreadingLineBlocks.kt:197`,
  `SpreadingFromBillService.kt:176`, `AccountRulesPageReader.kt:124`;
- "on": `SpreadingReadService.kt:695` answers not-off;
- UNKNOWN, so the stored version: `ApprovalLimitsConfiguration.kt:83`;
- skip, correct: `AllocationJob.kt:185`, `AllocationFlowService.kt:354`.

Every action hint would read as **on** in a read-only FINANCE. It is inert today.
- **Change:** one port hint method (see D5) that maps `MODULE_READ_ONLY` to OFF with that reason, replacing the
  duplicated sets.
- **Change, a grep test in accounts' architecture package:** a service-code comparison with `MODULE_NOT_ENABLED` must
  also name `MODULE_READ_ONLY`.

**L2. Define D3: no promotion between 1.1 and 1.3 is too short.**
- **Why:** between 1.3 and 1.4, a read-only payroll processes org events, and the raw reader (M3) shows its branches
  off.
- **Change:** "no promotion `develop` → `main` from NEEDS-1.1 until NEEDS-1.4 merges". Record it in PROJECT-STATE's
  open-work table. The BackEnd promoter is the new Mac (D-137), which accepts the hold.

**L3. Define §3.2 "Mechanism": the before/after simulation runs on a snapshot with no lock.**
- **Why:** `EntitlementService` and `AgreementService` are `@Transactional` with no row lock. Two concurrent writes
  can each pass (HRMS off at the company; PAYROLL on at a branch), leaving a broken need with no `OVERRIDE_NEEDS`
  audit. Fail closed (read-only), but the invariant breaks silently.
- **Change:** take `CompanyRepository.findByIdForUpdate` (`CompanyRepository.kt:29`) on the company before gathering.
  For a group change, lock the parent too, then each child in id order.
- **Red test:** `NeedsRuleTest.twoConcurrentWritesCannotBothBreakANeed`.

**L4. Define §3.2 "Sec LOW-2" at manual renew.**
- **Why:** #138 set 31 HR and Payroll features unreleased. Any agreement row that already covers one of them blocks
  every manual renew with `FEATURE_NOT_RELEASED`. The demo seeds cover only released add-ons; other stacks are
  unknown.
- **Change:** keep the refusal, since selling an unbuilt add-on is the money point. Name the add-on in the 409 body.
- **Change, NEEDS-3:** its report also lists agreements that cover an unreleased add-on.
- **Red test:** `AgreementReleasedAddOnTest.aRenewCarryingALegacyUnreleasedAddOnNamesIt`.

**L5. D6 FINANCE optional HRMS: no "no values" when the owner is off (§9.5 first item, verified false for one edge).**
- **Why:** hr's internal department list (`hr/application/service/org/DepartmentValueListService.kt`) checks no HRMS
  state. Accounts turns any HR failure into 503 `HR_UNAVAILABLE` (`acc/application/service/department/DepartmentReadService.kt:29-30`).
  So: HRMS switched off with rows kept means values are shown; an HR refusal means 503, not an empty list. Either way,
  "if the owner is off, the field is not offered" (P14) does not hold.
- **Change:** a plan row and a test. hr's internal list answers an empty page when HRMS is off (a READ check, as
  `requireHrms`). Or accounts maps HR's 403 `MODULE_NOT_ENABLED` to an empty page with the reason.

### INFO

- **I1. `onCodes` reads the company-level set only** (`OrgModuleAccessClient.kt:98`, `:108`). With "company READ_ONLY,
  branch ON", only read codes are grantable, the same company-level rule as today's branch-only modules. State it in
  the plan; optionally pin it with a test.
- **I2. An on-paper override does not make anything read-only.** Removing HRMS from an agreement with `overrideNeeds`
  leaves HRMS running as "Outside agreement" (RULES §4), so nothing turns read-only there and J-5 applies only at the
  in-use switch-off. One sentence in contract §4.
- **I3. Chains in `missing[]`.** "Nearest missing" names a configured-on but READ_ONLY entry (B), not the root (C).
  Consider listing both (nearest first). No live chain today (`PAY_POSTING` is unreleased).
- **I4. The positive cache** (`EntitlementSource` TTL) serves writes until it expires. READ_ONLY takes up to the TTL
  to bite, as OFF does today.
- **I5. Deny-list fragments are a backstop.** The real control is the security-seat line per entry. Keep both.

---

## D5 recommendation (new Mac as Accounts owner)

**Not OK as written; OK with these conditions:**
1. **Yes:** `requireModuleForMachine` gains `operation`. The 8 sites are WRITE in the four jobs and in
   `MachinePostingService.kt:293-294` (via `:214`, `:307`), and READ in `RoleAccountsReadService.kt:58`, `:60`.
2. **No move to READ** for the six `requireForWrite` sites (M6). They stay write class.
3. **One hint method:** add `FinanceFeatures.writeState(scope, featureCode): Hint` (ON / OFF(reason) / UNKNOWN).
   - It is a write-class check that maps `FEATURE_NOT_ENABLED`, `MODULE_NOT_ENABLED` and `MODULE_READ_ONLY` to OFF,
     and anything else to UNKNOWN.
   - The six hint sites and the catch sites of L1 use it.
   - Today's "an Org failure answers on" hint behaviour stays as UNKNOWN → shown, and the write decides.
4. **No `requireForRead` now:** accounts has no true read caller.
   - When one comes, add it with a closed allow-list test: no `*Job`, nothing under `posting/`, `reversal/` or
     `journal/`, no command service.
   - A READ check must never sit in a machine or job path.
5. **Export hints follow the export endpoint's class:** READ only if that POST is listed read-only-safe, with a
   security-seat line.

On these terms there is no path where a write slips through a read path. Every human write is refused first by the
endpoint's WRITE class, and the jobs and posting state WRITE explicitly.

---

## Re-check

**Verdict: GAPS.** All 6 MEDIUMs are closed as written. Two fixes open a new MEDIUM each (N1, N2), and both are small
Define edits. The 2 INFO notes (I6, I7) need no change. Checked: BE `origin/ds/needs-1` `221032a9`
`docs/agents/needs-1/define.md`, against the code at `origin/develop` `3bd7400f`. Read only.

### The six MEDIUMs

| # | Status | Evidence |
|---|---|---|
| M1 | Closed | §3.5 has done rows per PR, each naming its tests. It also has the non-test rows: NEEDS-3 first, the promotion window opened and closed, both owner OKs, contract, risk paths and `KNOWN_FILES`. Every R-row, every old and new MEDIUM, and LOW-2/LOW-3 has a row |
| M2 | Closed | §3.3 "Features by operation": a WRITE passes only `state = ON`; READ_ONLY gives 403 `MODULE_READ_ONLY` even when the branch module is ON; a READ passes ON and READ_ONLY. `:49` stays keyed on `read`. Tests `aWriteNeedingACompanyFeatureOfAReadOnlyCompanyIsRefusedAtAnOnBranch`, `aReadOfThatFeatureStillPasses`, `aReadOnlySafePostStillChecksItsFeatures` |
| M3 | Closed, but see N1 | All 11 port calls are classed, re-counted at develop: `EnginePayRunCalculator.kt:168`, `:323`, `:333`, `:597`, `:713`; `EmployeePayGuards.kt:133`, `:194`, `:202`; `PayrollApprovalLimitService.kt:111`, `:134`; `CountryRulesService.kt:128`. The port gets a required `operation`, and the arch test covers it (test 5). The line fix `:133/:194/:202` is right (`:55` is the constructor field). The "Changes after verdict" row says "10 calls"; §3.3 and §3.4 say 11, which is correct (I6) |
| M4 | Closed | D11 / §3.4: on a hold, all of the company's PENDING rows get one `next_attempt_at` = now + one poll interval, with no attempt counted and nothing parked. `claimNext` orders by `next_attempt_at, received_at, event_id` (`PayrollOrgEventJdbcAdapters.kt:61`), so equal times keep receipt order. `dueCompanies` (`:199-200`) then reaches other companies each round: starvation is bounded to one round. Test `heldCompaniesNeverStarveOthers` |
| M5 | Closed | R16 and §3.3: `neverReadOnly` forces WRITE on any method. Start-up refuses it together with `readOnlySafe`. `everyNeverSafeHandlerIsMarked` uses a planted GET bank-file fixture; `aNeverReadOnlyGetIsRefusedWhileReadOnly` |
| M6 / D5 | Closed, but see N2 | The six hints stay write class behind `FinanceFeatures.writeState` (ON / OFF(reason) / UNKNOWN; `MODULE_READ_ONLY` gives OFF). `requireModuleForMachine` takes `operation`. No `requireForRead` (`noRequireForReadExists`), and export hints follow their endpoint's class |

### New findings

**N1 (MEDIUM). Define §3.4 "Payroll's own reader" and §3.3 payroll table: `EnginePayRunCalculator.kt:323` is a filter,
not a gate. Under the "WRITE sites throw `MODULE_READ_ONLY`" wording, one read-only branch blocks the whole company's
pay run.**
- **What `:323` does:** it builds `payrollOn` per branch, and `:324` keeps the employees with a paid day on a branch
  where it is on. An OFF branch's people are left out by design (franchise, plan §6.1).
- **The problem:** §3.4 says "calculate … refuse 403 `MODULE_READ_ONLY`", and that `Switch` gains `readOnly` so that
  "the WRITE sites throw". Applied at `:323`, one branch whose HRMS is off by override refuses calculation for every
  employee of the company. That freezes payroll for all the other branches (P14 / ADR §2.1: read-only holds that
  place, nothing more).
- **The wrong alternative:** counting READ_ONLY as off there would drop that branch's people from the run silently,
  with no pay and no sign. That is a money error.
- **Change, `:323`:** a READ_ONLY branch is out of this run's scope. Its employees are listed on the run's answer as
  held, with reason `MODULE_READ_ONLY` and `missing[]`: visible, never silent, and never a refusal of the whole run.
  `:194`, `:134` and `:168` (company level) keep refusing with 403.
- **Change, approval:** the run's approve step shows the held list.
- **Test:** `PayrollBranchEntitlementClassTest.aCompanyRunWithOneReadOnlyBranchCalculatesTheOthersAndListsTheHeld`.
- **Owner:** the old Mac confirms this as the Payroll owner in the 1.4 seat round.

**N2 (MEDIUM). Define §3.3 accounts bullet "move to `writeState` (hints) or to one shared `isOffRefusal(code)` helper
(jobs and flows)", and test 10 `everyModuleNotEnabledComparisonAlsoNamesModuleReadOnly`: these steer `AllocationJob`
into a write while read-only.**
- **Why:** `AllocationJob.kt:184-190` treats `FEATURE_NOT_ENABLED` / `MODULE_NOT_ENABLED` as "off". The off path
  (`:220-223`, AD-12) **advances the cursor past every due occurrence**: "nothing caught up later".
- **The effect:** if `isOffRefusal` counts `MODULE_READ_ONLY` as off, a read-only FINANCE has its business job write
  rows and lose those allocations for good when FINANCE comes back. Read-only should pause (ADR §2.1 jobs (a); R21).
  Today's code skips the company on that code (`:185-188`), which is the right outcome. The other three jobs skip on any
  refusal (`RecurringJournalJob.kt:221-225`, `SpreadingJob.kt:151-154`, `ScheduledReversalJob.kt:155-158`). This is
  inert today (FINANCE needs nothing).
- **Change, jobs:** `MODULE_READ_ONLY` is "skip this company, catch up later", never "off". `isOffRefusal` is for
  hints and flows only (`AllocationFlowService.kt:354` is a hint, fine).
- **Change, the grep test:** reword it as "a `MODULE_NOT_ENABLED` comparison must also handle `MODULE_READ_ONLY`, and
  in a `*Job` that means skip".
- **Test:** `AllocationJobReadOnlyTest.aReadOnlyFinancePausesWithoutMovingTheCursor`.

**I6 (INFO).** The "Changes after verdict" M3 row says "its 10 calls"; the code has 11, as §3.3 and §3.4 say. Fix the
row.

**I7 (INFO).** `neverReadOnly` forces WRITE but leaves `read` keyed on the method, so a GET marked `neverReadOnly` may
still be served the 30 s stale answer on an org transport failure (`EntitlementSource.kt:116`). This matches R16 and is
bounded. Optionally have `neverReadOnly` also force `read = false` (fresh answer) for money and authority output.

**To READY:** fold N1 and N2 into §3.3, §3.4 and §3.5 (one done row each, with the tests above). No other change is
needed; no question for Jabran.

---

## Re-check 2

**Verdict: GAPS.** N2 is closed. N1 is closed for the freeze and for a silent drop, but it promises a later payment
that no run type can make (N1-a, MEDIUM), so held employees would never be paid for that period. One LOW (N1-b) and
one INFO (N2-a) are noted; N1-b needs no change. The fix is a text and test change plus a backlog row; no question
for Jabran. Checked: BE `origin/ds/needs-1` `c9c072e4`, against the code at `origin/develop` `3bd7400f`. Read only.

### Does each fix close the case?

| # | Status | Evidence |
|---|---|---|
| N1 freeze | Closed | `:323` is a filter: a READ_ONLY branch is out of scope, its people become `EXCLUDED` items with `BRANCH_PAYROLL_READ_ONLY` and `missing[]`, and the other branches calculate as normal |
| N1 silent drop | Closed | EXCLUDED items are already the run's `leftOut`. `LEFT_OUT_EMPLOYEES` is in `preconditions.approve[]` and in the approve, send-back and refusal answers (BE `docs/api/payroll-v2-p1.md:96`; P0 `:452`), and approval is "never a refusal by itself" by contract. `heldBranches[]` adds the reason. Run coverage treats EXCLUDED as not covered (`payroll-v2-p1.md:250`), so HR sees the period unpaid. Honest |
| N1 paid twice | No new path | EXCLUDED items record no consumed keys (`EnginePayRunCalculator.kt:371-377`, keys only past `:375`). The hold is worked out again at every calculation, so a recalculation after the need is back simply includes them once. An OFF_CYCLE run in that window is filtered by `:323` the same way |
| N1 "a later run pays them" | **Not true in the code** | N1-a below |
| N2 pause | Closed | `MODULE_READ_ONLY` skips the company before the off path, so the cursor (`AllocationJob.kt:219`, `:220-223`) does not move; OFF keeps AD-12. The correction to my re-check is right: `RecurringJournalJob.kt:221-225` skips on every code but `FEATURE_NOT_ENABLED`, so read-only still pauses it; `SpreadingJob.kt:151-154` and `ScheduledReversalJob.kt:155-158` skip on any refusal |
| N2 exactly once | Closed | The guards are: one live allocation run per (company, kind, rule, `run_no` = month) (`V89__allocations.sql:255-256`), one journal per allocation run (`:404`), the rule `FOR UPDATE SKIP LOCKED` and the month's latest run `FOR UPDATE` (`AllocationJob.kt:72-73`). A live month "is left alone" (`:70-71`). Catch-up runs at most `maxPerRule` per pass, over several passes |

### New findings

**N1-a (MEDIUM). Define §3.4 "A read-only branch in a company pay run" ("so a later run, after the need is on again,
pays them in full") and test `aHeldEmployeeIsPaidByALaterRunWhenOnAgain`: once the period's REGULAR run is approved,
no run type can pay a held employee's period salary.**
- **Why:**
  - A REGULAR run is limited to one live run per period (`pay/application/service/run/PayRunService.kt:183`), and the
    next REGULAR pays the next period only.
  - An OFF_CYCLE run pays one-off inputs only, never recurring pay, absences or the PK EOBI/SS lines
    (`pay/domain/engine/PayrollPipeline.kt:57-63`; `PkPayrollProvider.kt:227`, `:342`).
  - A CORRECTION run may name only the target's INCLUDED employees (`PayRunService.kt:191-192`), and its target must
    be PAID (`:188`), a state the build cannot reach until P3's mark-as-paid ships (`PAY_BANK_FILES` unreleased).
- **The effect:** an employee held whole by `BRANCH_PAYROLL_READ_ONLY` in an approved run has no path to that
  period's pay. Paying them through manual one-offs would get tax and statutory wrong (FULL_IN_MONTH, no EOBI).
- **How far it reaches today:** this cannot happen in practice yet. J-5 = A refuses the override in PK while
  `STATUTORY_PK` is on, and no other country can run payroll (the Nordic packs are unbuilt). It is reachable only
  through a legacy broken row, which NEEDS-3 clears. The Define still must not promise a pay path that does not
  exist.
- **Change, minimal, enough for READY:**
  1. Reword the sentence: "No consumed keys are recorded for them, so the same run, recalculated after the need is on
     again and before approval, includes them. Once the run is approved they stay unpaid for that period until the
     Payroll P3 correction path below exists; the approver is told (`leftOut`, `heldBranches`)."
  2. Replace the test with `.aHeldEmployeeIsIncludedWhenTheRunIsRecalculatedAfterTheNeedIsBack`.
  3. Add a Payroll backlog row (old Mac, bound to P3 mark-as-paid): a CORRECTION may also name the target's EXCLUDED
     items with code `BRANCH_PAYROLL_READ_ONLY` (widen `PayRunService.kt:192` to included ∪ those). The paid lines
     are none, so the correction pays the full period with its statutory lines. Add a tripwire: when a second payroll
     country's pack becomes READY, or the override becomes reachable in PK, that row must be built first.
- **Alternative:** build item 3 now in NEEDS-1.4. That is a money-path change for the Payroll owner and widens
  1.4's RISK review.

**N1-b (LOW). The approve step should re-read branch states, not show the held list from calculation time.**
- **Why:** the approve preconditions are "computed fresh" (P0 `:452`), but `heldBranches[]` is fixed when the run is
  calculated. A branch whose need came back before approval still shows as held. More importantly, a branch that
  became READ_ONLY after calculation still has INCLUDED people. Approving pays them, which is a write at a read-only
  place, and the approve gate checks the module only at the approver's scope.
- **Change:** at approve, read the state (WRITE class) of every branch with an INCLUDED item or a held item. Any
  change since calculation gives 409 `RUN_STALE` (the existing stale refusal), so the run is recalculated first.
- **Test:** `PayrollBranchEntitlementClassTest.approveIsStaleWhenABranchTurnedReadOnlyAfterCalculate`, and the
  reverse case.

**N2-a (INFO).** If FINANCE turns read-only during an allocation pass (after the company check at `:181`), the
occurrence's `prepare` refusal is recorded as COULD_NOT_RUN with `MODULE_READ_ONLY` (`AllocationJob.kt:263-272`). That
uses up one of `maxAttempts`. Optionally treat `MODULE_READ_ONLY` there as `stop` (like UNAVAILABLE, `:264`, `:271`),
so no attempt is counted. A one-pass race only.

**To READY:** N1-a's three edits (sentence, test name, backlog row with tripwire), and N1-b's stale check. N2 needs
nothing.

---

## Re-check 3

**Verdict: READY (cross-lead final).** N1-a and N1-b are closed. Two LOWs and one INFO are carried below. Fix the
LOWs in the Define or the 1.4 plan before 1.4's red commit; neither blocks the start of 1.1. Checked: BE
`origin/ds/needs-1` `c88cbff0`, against the code at `origin/develop` `3bd7400f`; WS backlog `f1bf023f`. Read only.

### Status

| # | Status | Evidence |
|---|---|---|
| N1-a claim | Closed | §3.4 now says held employees are included only if the run is recalculated before approval, and once approved they stay unpaid for that period. It gives the three reasons with correct lines: `PayRunService.kt:183`, `:188`, `:191-192`; `PayrollPipeline.kt:57-63`. The tests are renamed |
| N1-a acknowledgement | Closed | `heldUnpaidAcknowledged` joins the approve body beside `uncheckedFlagsReason` (`PayrollHttp.kt:240-255`; its allowed-keys set `:246` needs the new key). 422 `HELD_NOT_ACKNOWLEDGED` follows the `FLAGS_NOT_CHECKED` pattern (`PayrollRefusals.kt:439-441`, checked at `PayRunApprovals.kt:262`). It is stored per step like the flags reason (`:322`), so each step of a multi-step approval acknowledges for itself. Test `approveWithHeldEmployeesNeedsTheAcknowledgement` |
| N1-a pay path | Closed as a gate | §8 row (old Mac, bound to P3) with a tripwire (a second payroll country READY, or the override reachable in PK). The go-live row P-40 is on `ds/needs-1` (`docs/operations/hosting-and-go-live-requirements.md:66`), and the WS backlog row is at `f1bf023f` |
| N1-b fresh states | Closed | Approve already re-runs `calculator.prepare` before its transaction (`PayRunApprovals.kt:236-252`, `hrFactsRead` → `runStale`). The branch-state read goes there: a change gives 409 `RUN_STALE` `BRANCH_STATE_CHANGED` (`PayrollRefusals.kt:460`). Both directions are tested |

### Carried

**R3-L1 (LOW). Define §3.4 "Migrations: none" (and §6 "NEEDS-1 plans none") contradicts "the acknowledgement is
stored on the approval step".**
- **Why:** `RunApprovalStep` (`pay/application/port/outbound/run/PayrollRunPorts.kt:469-480`) has no field for it.
  Storing it per step means a new column on payroll's approval steps, which is a RISK migration on approval data.
- **Change, either:**
  - (a) Name the migration: the next free payroll number, V47 today (V46 is the head on every `origin/*` ref
    checked), re-checked over all refs at build time. One additive `held_unpaid_acknowledged BOOLEAN NOT NULL DEFAULT
    false` column. Update §3.4, §6 and the 1.4 done rows.
  - (b) Keep it in the audit event and run history only, with no column.
- **Recommended: (a).** It is the same evidence the flags reason keeps.

**R3-L2 (LOW). §3.4 "every branch with an INCLUDED or a held item" can be read as the item's `branch_id` (one per
item).**
- **Why:** the hold is "any paid day on a READ_ONLY branch" over the employee's **segments**
  (`EnginePayRunCalculator.kt:323-324`). An INCLUDED employee with a few days on a branch that turned read-only after
  calculation would be missed by a `branch_id` check, and paid for days at a read-only place.
- **Change:** "the segment branches of the run's employees (the set `:323` keys `payrollOn` on), read in `prepare`'s
  fresh HR read".
- **Test:** extend `approveIsStaleWhenABranchTurnedReadOnlyAfterCalculate` with an employee whose second segment is
  on that branch.

**R3-I1 (INFO).** P-39 (`ds/needs-3`) and P-40 (`ds/needs-1`) are both added at line 66 of the go-live page. Whoever
merges second takes `develop` and keeps both rows in order.

The new Mac's D5 OK as Accounts owner stands on the terms in "D5 recommendation" above, as taken into the Define
(D5, §3.3 accounts).
