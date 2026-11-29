# HR-1 plan check (L40 + L41) — 2026-11-29

Paper check for HR's first App flow: `:feature:hr` created through the registry (ADR-028 row HR-1, D-105). No code, no Gradle, no stack.
Read against: App `origin/main` `32731f8bd` (M2 merged), App `origin/phase/hrp-v2` `d91e45cdc` (PR #15), BackEnd `origin/main` `e4d60d7f`,
BackEnd `origin/phase/hrp-v2` `f1a6f944` (BE PR #15), the old briefs `.review-channel/brief-hrp-h1-{app,be}.md` + `brief-check-hrp-h1.md`,
ADR-028, D-59, D-97, D-98, D-100, D-105–D-107, D-112, `docs/domain/RULES.md`, `PRINCIPLES.md`, `docs/lessons.md` L40–L44.

## 1. Findings that change the plan (read first)

1. **No HR v2 backend exists on any branch that HR-1 could call.** BackEnd `main` still serves **v1** hr-service: migrations V1–V9,
   18 v1 controllers (`EmployeeController`, `LeaveController`, `HrMeController`, …), gateway `/api/hr/**` and `/api/payroll/**`.
   BE `phase/hrp-v2` holds only **H0** (v1 drop + foundation: hr V10/V11, payroll V6/V7, RLS kit, JDBC, outbox dispatchers; Opus + Fable
   ACCEPT, full gate 4323/0, 2026-11-22), **665 commits behind main**. The H1 BE slices (BE-1a…BE-3) were never built.
   → **HR-1 needs BE work first** (H0 to main, then BE-1a, BE-1b).
2. **The approved HR/ESS/Payroll specs are not on App `main`.** The HRP-DES updates (Jabran MERGE 2026-11-21, `f15782fa`) sit only on App
   `phase/hrp-v2`: `hr-h1.md` (+279/−…), `ess.md`, `hr-h2-h3.md`, `hr-h4.md`, `payroll-p.md`, `people-access.md` (814 insertions, 315 deletions).
   `main` never touched those six files since the merge base, so the commits carry over without conflicts.
3. **v1 HR/ESS/Payroll/Reports App code is still on App `main`** (51 files in `features/{hr,ess,payroll}` + 7 in `features/reports`, wired in
   `NeoAppDi.kt`, `NeoSmartContentArea.kt`, `NeoShellHelpers.kt`, `NeoMenuModel`, `DashboardScreen`, People link-employee, Org headcount,
   `NeoApiEndpoints` v1 `/api/hr` constants in `:core:common`). H0-App (the deletion) is only on `phase/hrp-v2`.
   **Order matters:** App `main` calls v1 `/api/hr` endpoints, so BE H0 (which deletes them and their gateway routes) may land on `main`
   only **after** the App deletion has landed, or in the same merge window.
4. **D-98 moved time and attendance core into HR H1** (hours per day, worker types, absence as time type, approval/period close, self-view,
   company settings). ADR-035 is still **Proposed**. It is not in HR-1 (see scope); it gets its own HR flow after ADR-035 is accepted.
5. **The registry contract is not yet big enough for HR** (details §5): one menu placement (`AfterHome`) only; no HR destinations beyond
   v1's single `Hr`/`Ess`/`Payroll`; `NeoFeatureNetwork` has GET/POST only; the catalogue/`generateNeoFeatureSet` handle a package inside
   `:composeApp`, not a Gradle module dependency. All are small, but they touch `:core:common` (every klib recompiles) and need a review.
6. **Process claims of the old briefs are gone** (new Mac builder, tier-2 two seats, slices merged to `phase/hrp-v2`). The old Mac runs
   HR-1 under D-100 (orchestrator, batches, one Opus review, high effort for personal data) with D-112's standing merge.

## 2. Proposed scope of HR-1

**HR-1 = "Employees and organisation"** on `:feature:hr`, the App side of old APP-1a + APP-1b (hr-h1 §1–§6, §9, §12 rows that apply),
on BE-1b's endpoints. Built in two App batches (D-100 allows batches; each ends with targeted tests, three compiles, review):

| Batch | Content | Old items |
|---|---|---|
| **HR-0** (App, no BE needed) | Port of H0-App to `main`: delete v1 `hr`, `payroll`, `ess`, `reports` features and their wiring, v1 `/api/hr` constants, i18n baselines `hr/ess/payroll/reports.txt`, `core_title_hr_operations`; employee-only "Self-service is being rebuilt" state (`NeoSelfServiceRebuilding`); People link-employee and Org headcount hidden (`HrEntryPointsHiddenTest`); the H0 review fixes (landing never picks a page that is not permitted, dashboard bounce). Plus the approved spec commits. | H0-App (`4defc8531`, `a5a495b34`, `70a4c4bfb`, `3b16af6a2`, `ab99ab509`), spec commits `c8b42d907…f15782fa5` |
| **HR-1a** | Create `:feature:hr` through the registry (§5); data layer for BE-1b (DTOs, repositories, keyset paging, `actions` → drawn/not drawn, fakes); company **HR** menu group (Employees · Organisation) when HRMS is on and HR read is held, "My team" for team-only readers, none for employee-only/payroll-only; **directory** (§4: desktop table, iPad list + side panel, phone cards; search LC-1, multi-select filters, status Active · Ended · All, App access filter, sort, capped count, chips, all page states). | A1–A4, A8 (minus Org headcount), A9 |
| **HR-1b** | **Add employee** panel without sensitive fields (quick add for department/position with `HR.ORG.MANAGE`; cost centre link rule); **record** header + Overview + Job tab (Now/Upcoming, Old → New, AGA zone / province per row, ended banner, future-change notice with Cancel, More → Copy employee code), **Change job** panel (date rules, plain past-date warning + `acknowledgePastDate`, derived `kind`, reports-to refusal); **organisation** (department tree with "n (m incl. sub-departments)", positions, add/edit, deactivate with "Move the 4 employees … first", reactivate). | A5–A7 |

**Out of HR-1** (later HR flows, same module): HR-2 Pay/Personal/Documents/Activity + `NeoApprovalCard` (needs BE-2a cipher, BE-2b);
HR-3 App access, People link back, ESS change requests, `NeoBottomTabBar`/`NeoPhoneSheet`, ESS shell (BE-3); HR-4 time and attendance
core (D-98, after ADR-035 is accepted). Org headcount on the Company page: with HR-3 (cross-area slot, §6 D4). ESS stays the
"being rebuilt" page until HR-3 (approved in H0, decision 2, Jabran 2026-11-21).

Why not smaller: the directory alone ships no write path and BE-1b serves directory, record and organisation in one slice; splitting the
App further adds a second plan refresh and a second real-stack run for the same endpoints. Why not ESS first: the ESS shell needs BE-3
(`/api/hr/me`, links, change requests) on top of BE-1b, which is the largest BE path.

## 3. Base branches and what PR #15 becomes

- **App:** cut fresh from `main` (D-95): `hr/hr-0` → PR into `main`; then `hr/hr-1` (HR-1a, HR-1b as commit batches on one branch, or two
  branches if the lead prefers smaller PRs). Old Mac worktree per batch in `NeoERP-worktrees/` (memory: fix batches in temp worktrees).
- **App PR #15 (`phase/hrp-v2`, draft, 34 commits, 748 behind main): obsolete as a base.** A merge of `main` gives 15 conflicts
  (`NeoAppDi.kt`, `NeoSmartContentArea.kt`, `DashboardScreen.kt`, `strings_core_messages.xml` × 4, `feature-imports-baseline.txt`,
  5 modify/delete, …) because M1/M2 moved `NeoDestination`, `NeoFeatureMap`, `NeoPermission`, `NeoApiEndpoints` and all strings.
  Its value is (a) the six approved specs + `docs/agents/hrp-specs` (carry over unchanged), (b) the reviewed H0-App diff (port in HR-0 as
  cherry-picks with conflicts resolved on today's paths; re-review the conflict areas only), (c) `docs/agents/hrp-h0/*` evidence.
  **Close App PR #15 as "superseded by HR-0 / HR-1"** once HR-0 is merged; delete `origin/phase/hrp-v2`, `phase/hrp-v2-h0-app`,
  `phase/hrp-v2-specs` and the stale worktree `NeoERP-worktrees/hrp-v2` (at `b91d4abfc`, behind its own remote) after that.
- **BackEnd PR #15 (`phase/hrp-v2`, draft): keep it as H0's carrier.** `main` merged into it gives 8 conflicts: `FrozenTenantBaselines.kt`,
  `TenantRepositoryArchitectureTest.kt`, `gateway-route-check-test.sh`, `run-all-services.sh`, `verify-test-floor.txt` (content) and 3
  modify/delete (`IamLinkOutboxJdbcRepository.kt`, `EmployeeLoginLinkIntegrationTest.kt`, `PayrollSelectedContextClient.kt`: keep the
  delete). Main changed those v1 files in `2bfc90c2` (claim/purge touch at most the batch limit) and `8121f3dd` (selected branch lookup
  with timeouts); the **v2 outbox claim/purge and any v2 selected-context client must carry the same rules** (check, add a test if missing).
  Then the H1 lanes branch from `main` after BE PR #15 merges.

## 4. BE prerequisites (status today)

| # | Item | Branch / status | Notes |
|---|---|---|---|
| B0 | R29b-3U (user-service employee links), AL-REST-BE (approval model) | **merged** to BE `main` (Phase 4, PR #8) | Old brief's start condition is met. user-service has `V30__employee_links.sql`. |
| B1 | **H0-BE to main** (v1 drop, foundation, RLS kit, JDBC, dispatchers, gateway v1 routes removed) | BE `phase/hrp-v2` `f1a6f944`, reviewed + gated 2026-11-22, **not on main**, 665 behind | Merge `main` in (8 conflicts), targeted runs: hr-service, payroll-service, architecture-tests, tenant-security, gateway route scripts, `risk-check-test.sh`. Merge to main **after HR-0** (finding 3). Migrations: hr V10/V11, payroll V6/V7 (main still at V9/V5: free). |
| B2 | **BE-1a**: H1-B1 contract amendment of `hrms-v2-h1.md` (new tables per slice, no backfill/quarantine; `kind` optional + derived; §6.2 `cursor`/`nextCursor` + `count`/`countCapped` cap 10,000; §6.3 `actions` without `end`/`requestJobChange`, not allowed = not drawn; delete v1 `status`/`separate`/lifecycle rows; departments validity, header flag, `employeeCountWithSubDepartments`; D-59 + addendum rows); H1-B2 U-split + U-defaults (v2 HR codes incl. `ALL_TEAMS`, `ORG.READ/MANAGE`); H1-B8 H0 LOWs (hr V12 outbox column grants, F1–F7, O1–O5) | **not started** | The contract on BE `main` (= `phase/hrp-v2`, 2-line diff) still has `page`/`size`/`totalElements`, required `kind`, v1 rows "kept unpatched". user-service next free number: **after V57** (V56/V57 reserved for budgets): pull and grep at commit. |
| B3 | **BE-1b**: hr V13 (`employees` with `user_id` + unique `(company_id,user_id)`, `employee_code_sequences`, `job_assignments`, `departments`, `positions`, `country_job_defaults`, outbox); employees API (list, record + `actions`, quick add, `/job`, job changes + cancel, team scope); organisation API; references (Org branch facts, cost-centre read); gateway `/api/hr/**` v2 routes; audit rows per write; **demo seed** `scripts/seed-demo-hr.sh` | **not started** | Cost-centre read **already exists** on main (`CostCentresInternalController`, scope `accounts.cost-centres.read`, org-service only; the catalogue comment reserves it for "HR's H1-10 slice"): BE-1b adds `neoerp-hr-service` to that scope and to the controller's caller check (catalogue pin update lands with review, D-104). |
| B4 | Not needed for HR-1 | — | BE-2a (shared field cipher), BE-2b (V14 sensitive), BE-3 (V15 change requests, `/me`, links, facts), P0. |

**Stack blockers (L44), each with an owner before BE-1b's API test:**
- HR/PAYROLL DB + Flyway passwords in the local `.env` (Jabran's step; values never printed); `scripts/hr-payroll-db-roles.sh`; restart;
  `NEOERP_CONFIRM_HR_V1_CLEAR=yes scripts/hr-v1-dev-clear.sh` (H0 lane verdict). **Jabran** (secret values).
- Migration numbers: hr V10–V13, user V58+ (after budgets), org seed change for a zone-1 Kystgruppe branch fact (seed, not a migration,
  if possible). **Lead**, pull + grep at each commit.
- Seed users: an employee-only login and a line manager with a team (Keycloak + `iam.employee_links` + `employees.user_id`); demo
  passwords stay in `docs/local-demo-data.md`, never in reports. **BE-1b builder.**
- HRMS on for the demo companies: `EntitlementCatalog` has HRMS `implemented`, `defaultEnabled = false`; `EMPLOYEE_REGISTER` included,
  released (default), default on; `seed-demo-tenants.sql` puts HRMS in the agreements of Kystgruppe Nordic and Lahore Textiles (and
  Stockholm Handel, a lapsed pilot). **Sialkot Mills has FINANCE only**: fine for HR-1 (Lahore + Kyst), but hr-h1 §3 gives Sialkot ~8
  employees and the two-employer login (HR-3) needs HRMS there: a seed change for BE-1b/BE-3. **BE-1b builder.** No release decision
  needed (nothing unreleased).
- L41: before the HR-1 flow test, pull BackEnd `main`, rebuild the local DBs from seed (Flyway order), start all services.
  **Lead / tester.** Today the stack is down (only postgres, keycloak, mailpit up); Jabran's BE checkout is on `accounts/budgets`.

## 5. Module creation via the registry (steps for HR-1a)

1. `settings.gradle.kts`: `include(":feature:hr")`; `feature/hr/build.gradle.kts` with `id("neoerp.feature")` (applies `neoerp.kmp.compose`
   → library + all four targets + module rule + tests plugin + own resources). Dependencies: `:core:common`, `:core:network`,
   `:core:resources` (shared core strings), `:designsystem`; tests `:core:testing`. The D2 rule already knows `:feature:*`.
2. **Own strings (Q8):** `feature/hr/src/commonMain/composeResources/values{,-nb,-sv,-da}/strings_hr_*.xml`; generated class
   `neoerp.feature.hr.generated.resources.Res` (from `dottedPath()`), imported as `HrRes`. Keys prefixed `hr_`. All four languages in the
   same commit (fi/is stubs only if `MissingTranslationTest` asks, as in `:core:resources`). The i18n scans already walk every leaf module
   (`NeoModules.moduleDirs`); the pseudo-locale generator applies through `NeoI18nPseudo`; risk-check maps `strings_hr_*` to unit
   `features.hr` (regex at `risk-check.sh:449`). **No new i18n baseline entries**: v1's `i18n/baseline/{hr,ess,payroll,reports}.txt` are
   deleted in HR-0, HR starts clean.
3. **Package:** keep `com.neovatus.neoerp.app.features.hr` (ADR: packages stay); ESS later in the same module (`features.ess`), since
   ADR D1 lists `:feature:hr` and `:feature:payroll` only (decide at HR-3).
4. **Registry entry:** public `object HrFeature { const val ID = "hr"; fun create(deps: NeoFeatureDeps): NeoFeature }`, graph built by
   constructors inside the feature (no Koin), `close()` forgets data; nothing kept across companies (registry drops the graph at sign-out
   and company switch). No kit services in HR-1 (Activity/`AuditWording` is HR-2; App access is HR-3).
5. **Catalogue + Gradle wiring (contract growth, root files):** `docs/operations/feature-catalog.txt` gets the HR line; the line format
   and `generateNeoFeatureSet` grow a **module path** so `:composeApp` adds `implementation(project(":feature:hr"))` only when `hr` is
   selected (ADR D4 "Root": feature names only in the generated set and the Gradle dependencies). The current "exclude the package from
   `:composeApp` sources" path stays for packages still in the root. Changing the catalogue runs the full scope (risk-check: "feature
   catalogue: generates core.feature"), expected once. `module-graph.txt` regenerated (`writeModuleGraph`), `checkModuleGraph` green.
   Leave-one-out compile of `:composeApp` without `hr` before `main` (ADR Q11 (3)).
6. **Contract growth in `:core:common` (one commit, reviewed):**
   - `NeoMenuPlacement`: a company **module group** placement (HR group: Employees · Organisation, label from the menu entry), read by
     `NeoMenuModel` beside `AfterHome`; `FakeFeatures` + `NeoMenuModelTest` rows per role (Owner, HR admin, line manager, employee-only,
     payroll-only, Enter company read-only).
   - `NeoDestination`: replace v1 `Hr`/`Ess`/`Payroll` (HR-0 removes or parks them) with `HrEmployees`, `HrOrganisation` (titles in
     `:core:resources` `strings_core_names`, since the enum lives in core); owned by the HR line in the catalogue; `NeoFeatureMap`
     maps both to `HRMS`/`EMPLOYEE_REGISTER`. The record and panels are in-feature navigation, not destinations (rig hashes
     `#hr:<cid>|…` are rig-only).
   - `NeoFeatureNetwork`: add `putJson` (department/position edit); the runtime already has `putJson`/`patchJson`/`delete`, so the
     adapter in `:core:network` is a pass-through. Confirm the thrown failure carries HTTP status + error `code` + `details` (refusal copy
     from codes, e.g. the count in "Move the 4 employees … first"); if not, add a typed failure in core.
7. **HR endpoints live in `:feature:hr`** (`HrEndpoints`, path segments), not in `:core:common`'s `NeoApiEndpoints` (a new path there
   recompiles every klib); the endpoint rule (v2 `/api/hr` paths allowed only from the contract list, `/api/payroll` refused) scans the
   HR module. `FeatureImportRuleTest` (now in `:build-rules`) keeps refusing v1 class names and paths.
8. **Size tests:** the harness (`ScreenSizes`, `FitShots`, `LayoutChecks`, `DesignShots`) is still in `:composeApp` jvmTest (moves to
   `:core:testing-ui` in M3), so HR's size tests stay in `:composeApp` under `features.hr` and reach only HR's **public** screen
   composables (ADR row HR-1). QA sizes 375×667, 667×375, 874×402, 744, 1032, 1376, 1440 (+320), default text and Larger Text, four
   languages. L43: run all `*SizeTest` + a11y baselines + `HardcodedUiTextTest` + `MissingTranslationTest` before merge.
9. **Acceptance (ADR Q9 per step):** `:composeApp:assembleDebug`, the iOS framework links, the App starts on iOS simulator, Android
   emulator and desktop with one HR screen in `en` and `nb` (a missing library resource is a run-time crash).

## 6. Old brief claims vs today's code

| Claim (old brief) | Today | Verdict |
|---|---|---|
| Branch from App `phase/hrp-v2` `d91e45cd`, worktree `hrp-h1-app` | D-95: from `main`; `phase/hrp-v2` is 748 behind | **Gone** |
| Starts after R29b-3U + AL-REST-BE merged to `phase/4` and into `phase/hrp-v2` | Both on BE `main` (Phase 4 PR #8) | **Holds (met)**; the merge into `phase/hrp-v2` is not needed for H1 |
| `NeoApprovalSteps` on the base | `designsystem/.../NeoApprovalSteps.kt` on `main` | **Holds** |
| Review tier 2, two Opus seats; builder Opus on the **new Mac** | D-81/D-100: one Opus review (high: personal data, company isolation); old Mac builds HR (D-105, D-107) | **Changed** |
| Fresh Opus brief check; flow test before review by the old Mac | This file (L40); L41 real-stack test after BE-1b on a rebuilt stack | **Holds (renamed)** |
| Evidence: `hr-h1.md` §1–§9, §12; `ess.md` etc. | Approved versions only on `phase/hrp-v2`; `main` has the October versions | **Changed**: carry them over first (HR-0) |
| BE contract read via `origin/phase/hrp-v2` | Same file on BE `main` (2-line diff); H1-B1 amendment never written | **Changed**: BE-1a writes it |
| H0 docs `docs/agents/hrp-h0/*` | Only on App/BE `phase/hrp-v2` | **Changed**: come with HR-0 / BE PR #15 |
| Shared pieces built: `NeoTabs`, `NeoDateField`, `NeoReasonGateDialog`, `NeoSidePanel`, `NeoSearchSelect`, `NeoMultiSelect`, `NeoSpotState`, `NeoOfflineStrip`, `NeoQuickAdd`, `NeoPercent`, `NeoNumericInput`, `NeoMoney` | In `:designsystem` (`NeoReasonGate.kt`); `NeoMoney`/`NeoPercent` are `core.money` types in `:core:common`; no `NeoNumericInput` file found (check the numeric field's name); no shared "Load more" (Accounts has its own in `SieImportListController`) | **Mostly holds**; builder confirms the numeric field and decides whether keyset "Load more" becomes shared (§7 D6) |
| Not built: `NeoApprovalCard`, `NeoBottomTabBar`, `NeoPhoneSheet` | Still not built | **Holds** (HR-2/HR-3, not HR-1) |
| Decided 1: v1 code gone (H0) | v1 App and BE code still on `main` | **Changed**: HR-0 + B1 |
| Decided 2: four languages, copy from spec keys, refusal copy from codes | Holds; strings now in HR's own `Res` (Q8), destination titles in core | **Holds (adjusted)** |
| Decided 3/4/5: no disabled buttons the BE refuses; shared money/number/date pieces; QA sizes | Unchanged; same size list in `docs/qa/qa-guide.md` | **Holds** |
| Decided 8 (D-59): reuse `features.hr`/`features.ess`; `FeatureImportRuleTest` refuses v1 names | Package kept inside `:feature:hr`; feature→feature now a Gradle error; rule test is in `:build-rules` | **Changed (form)** |
| Decided 9/10: contract freeze; `kind` not sent, cursor paging, `actions` not drawn | Contract still `page`/`size`, `kind` required | **Pending** BE-1a (H1-B1) |
| Four slices merged to App `phase/hrp-v2`, gate T3 | D-106/D-112: to `main`, targeted tests + compiles, no full gate | **Gone** |
| A1 endpoint rule in `NeoApiEndpoints` | `NeoApiEndpoints` is in `:core:common` and holds v1 `/api/hr` constants | **Changed**: HR paths in `:feature:hr` (§5.7); v1 constants deleted in HR-0 |
| A2 company HR group, routes `#hr:<cid>|…`, DI | Registry has `AfterHome` only; no HR destinations; Koin not allowed in features | **Changed**: registry growth §5.6; constructor graph |
| A3 data layer, keyset, `actions`, fakes | Depends on BE-1a/1b; fakes per D-85 copied from BE examples | **Holds** after BE-1a |
| A4 directory, App access filter from `user_id` + invite state | BE-1b column; IAM invite state read from user-service | **Holds** |
| A5–A7 add employee, record, organisation | Unchanged against hr-h1 §4–§6 | **Holds** |
| A8 H0 LOWs: dashboard bounce, wording, I1 landing, I4 KDoc, **Org headcount shown again** | Fixes are in H0-App (`ab99ab509`); Org headcount needs a cross-area slot | **Holds**, except Org headcount → HR-3 |
| A9 dated amendment of hr-h1 §12.1 to OD-1 | Still to do | **Holds** |
| Simulator users ayesha.khan, bilal.ahmed, ola.nordmann, erik.sand; line manager, employee-only (BE H1-B9) | Users exist in the IAM seed except the new manager/employee-only links; `seed-demo-hr.sh` does not exist yet | **Holds**, seed is BE-1b |
| "Before" steps: HR/PAYROLL DB + Flyway passwords, roles script, v1 clear | Same (H0 lane verdict); cipher keys only from HR-2 | **Holds** (§4 blockers) |
| ADR-028 §"Where steps land": steps land on the App phase branch and `phase/hrp-v2` merges them | Steps landed on `main` (D-95, D-106) | **Gone** (doc fix) |
| ADR-028 Q14 row (line 191) "HR does not wait" | Header says D-105 changed it; the Q table row still says the old text | **Stale text** (doc fix) |

## 7. Open decisions

Lead can settle (sources named):
- **D1 HR-1 scope** = HR-0 + HR-1a + HR-1b as §2 (D-105 "smallest first App flow on modules"; PRINCIPLES #5; BE-1b serves all three).
- **D2 Order and parallelism:** BE strictly first for the screens (D-97 spirit), but HR-0 runs now (no BE need) and HR-1a may start on
  fixture copies of the frozen contract once BE-1a's H1-B1 is merged (D-85), with the real-stack test only after BE-1b merges (L41).
  Recommendation: yes, it keeps the App lane busy while the BE lane finishes budgets B1–B5.
- **D3 BE PR #15 kept and merged with `main`; App PR #15 closed** after HR-0 (conflict counts §3; D-106 "take main in by merge").
- **D4 Org headcount** stays hidden until HR-3 (needs a typed `NeoSlot` into the Company page; Phase A typed slots not built).
- **D5 Entitlement mapping:** Employees and Organisation (departments and position titles) under `HRMS`/`EMPLOYEE_REGISTER` (company
  scope, included, default on); `HR_POSITIONS` (add-on "Position management") reserved for position control later (budgeted positions,
  vacancies), as in SAP SuccessFactors / Workday where job titles are core and position management is an option. RULES §3: both are
  company-scoped features, so no branch override applies to them.
- **D6 Keyset "Load more"**: a shared `:designsystem` piece if Accounts' pattern fits LC-10, else HR-local (screen-standard: shared
  components first).
- **D7 Registry growth** (§5.5–5.7) lands as one reviewed commit at the start of HR-1a; Gradle/catalogue changes are gate-adjacent: list
  them in the merge report (D-104).
- **D8 HR destination titles** in `:core:resources` (the enum is core); every other HR string in `HrRes` (Q8).

Jabran only:
- **J1 (blocker, not a decision):** the HR/PAYROLL DB and Flyway passwords in the local `.env` before BE H0 runs on the stack.
- **J2 (not for HR-1, noted):** ADR-035 acceptance before HR-4 (time and attendance core, D-98).
- Nothing else in HR-1 needs Jabran: no money rule, no release (HRMS/`EMPLOYEE_REGISTER` are released), product scope is the approved
  hr-h1 cut; standing merge per D-112.

## 8. L41 rules check for HR-1's scope

- **RULES §3 entitlement chain:** HR menu and routes follow the company's resolved HRMS + `EMPLOYEE_REGISTER`; both company-scoped, so
  branch overrides don't filter the directory. `HR_TIME` (branch-scoped) is HR-4.
- **§8 franchise:** Sialkot Mills is its own company and employer; every HR read is one company (`companyId` on every call, ADR-026 D4).
- **§10 limits:** no employee limit exists in agreements (org-service, specs: none found), so quick add has no cap check.
- **§13 Enter company:** read-only entry draws no write action (directory, record, organisation read-only; erik.sand step); BE double-logs.
- **Personal data (GDPR art. 5 minimisation):** HR-1 shows work contact and job facts only; national ids, DOB, bank, private contact wait
  for HR-2 with the shared cipher. Managers see their team only (`scope: TEAM`).
- **Country facts shown, not enforced:** NO AGA zone and PK province (Punjab/Sindh → PESSI/SESSI) per job row come from Org branch facts
  (display only); probation and fixed-term end dates are shown on Overview (D-59 OQ-12) with **no** length check in HR-1 (country packs
  only after their "Not verified" items close, D-98; contract §9 "to verify").
- **Ended employments** stay readable (Ended filter) and read-only; retention and erasure rules are H4 / go-live list.

## 9. Size estimate and proposed order

| Step | Repo | Size | After |
|---|---|---|---|
| 1. Carry the six approved specs + `docs/agents/hrp-specs` to App `main`; ADR-028 doc fixes (Q14 row, "where steps land") | App, workspace | XS (Haiku/Sonnet) | now |
| 2. **HR-0**: H0-App port (≈130 files, mostly deletions; 15 conflict sites) | App | M (Sonnet high; Opus review) | 1 |
| 3. **B1**: `main` into BE `phase/hrp-v2` (8 conflicts + carry `2bfc90c2`/`8121f3dd` rules), targeted runs, merge BE PR #15 | BE | S–M (Opus) | 2 merged (finding 3); BE lane after budgets B5 |
| 4. **BE-1a** (contract H1-B1, U-split/U-defaults, hr V12 grants + H0 LOWs) | BE | M (Opus high) | 3 |
| 5. **BE-1b** (hr V13, employees + org API, cost-centre scope, gateway, audit, seed) | BE | L, ≈40–60 files (Opus high) | 4 |
| 6. **HR-1a** (module + registry growth + data layer + menu + directory) | App | M–L, ≈40–50 files (Opus) | 4 merged (fixtures) or 5 merged |
| 7. **HR-1b** (add employee, record + job + change job, organisation) | App | L, ≈40 files (Opus) | 6 |
| 8. L41 real-stack flow test (old brief APP-1a steps 1–4 and APP-1b steps 1–9, updated for the module menu), fixes, merge | App + BE stack | S–M | 5 and 7 merged |

Total: two BE lanes + one BE merge, three App batches. The BE path (steps 3–5) is the critical path; steps 1–2 can run in the App lane now.

Brief: unclear or missing — none (the task named all sources; the inbox files `docs/inbox/hr-payroll-lead*.md` are October-era and add
nothing current).

## Lead decisions (old-Mac lead, 2026-11-29, D-112 period)
- **Scope accepted:** HR-0 (App: H0 deletion + the six specs onto main) → BE H0 merge (after HR-0) → BE-1a → BE-1b → App HR-1a (`:feature:hr` via the registry, menu group, data layer, directory) → HR-1b (add employee, record + Job tab + Change job, organisation). ESS, sensitive data, time core: later flows.
- **D1 (fixtures first?): no.** D-97 holds: HR-1a's build starts when BE-1b is merged; its plan and the registry growth commit may be prepared earlier.
- **D2–D8:** the planner's proposals are taken as written above (headcount hidden until HR-3; Employees + Organisation under the Employee register feature, Position management reserved; HR endpoints and strings in the HR module; Load more shared).
- **Order in the lanes:** App: brand loader → HR-0 → Accounts App part 1 → HR-1a/b (after BE-1b). BackEnd: budgets → hardening → HR (H0 merge, BE-1a, BE-1b) → B17 / A1, unless the App lane runs dry first, then HR BE moves before hardening.
- **J1** (Jabran): the HR/Payroll DB and Flyway passwords in the local `.env`, needed only when BE H0 first runs on the stack; asked at that point.
