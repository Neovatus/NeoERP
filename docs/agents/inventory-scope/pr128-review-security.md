# BE PR #128 (INV-0b, the any-of "ITEMS" area rule) — security and rights seat

**Verdict: MERGE**

No HIGH or MEDIUM findings. The four LOW findings are follow-ups. None of them is reachable today: no main source uses
`area =` yet, and no Inventory path sends a `warehouseId`.

Reviewed: `git diff origin/develop...origin/inv/inv-0b-any-of` (3 commits: `f971c541b` red, `436913fc7` green,
`3b9f9359a` report). The branch is level with `origin/develop` (merge base `16dcd931f`, develop has nothing newer).
Sources: Define `docs/agents/inventory/inv-0-define.md` §3.2, the report `docs/agents/inventory/inv-0b-report.md`, and
the lead decision (item 4 deferred to backlog row LOC-AUTHZ). This was a read-only review. I ran no Gradle. I ran
`scripts/risk-check.sh` on the range. I did not re-run `risk-check-test.sh`.

Paths are on the PR branch unless named otherwise.

## Threat answers

| Threat | Answer | Evidence |
|---|---|---|
| Can an area endpoint pass with none of its modules on? | **No.** It passes only on an explicit `on == true` in org's company-level answer. If org gives no answer: 503. If none is on and any module is missing from the answer: 503. If all are answered and off: 403. An unknown area at run time throws an IllegalStateException (500, closed). | `EntitlementGate.kt:92-103` |
| Missing org answer | 503 `ORG_UNAVAILABLE`, never a yes. | `EntitlementGate.kt:94`, `:97-100`; `AreaEntitlementTest.noAnswerFromOrgIsUnavailable`, `.noneOnAndOneMissingIs*` |
| Branch-level switch | The area check reads `(company, null)` only. A branch "on" cannot widen it. A branch "off" does not narrow it, which is intended (RULES §3 levels 1–2; Define §3.2 item 2). | `EntitlementGate.kt:94`; `AreaEntitlementTest.theAreaIsReadAtCompanyLevelOnly`, `.aBranchOverrideOffDoesNotTurnItemsOff` |
| Stale cache | Unchanged `CachedEntitlementSource`. An answer at most 30 s old serves writes. Only reads may use an answer up to 5 min old, and only after a transport error or 5xx. A 4xx is never served stale. The area check adds no new cache path. | `EntitlementSource.kt:94-117`, `:147-148` |
| Does any existing single-module endpoint widen? | **No.** `area` defaults to `""`, which becomes `null` in `EndpointRule`. With a null area, the `else if` branch is the old call, byte for byte. The one hand-built rule (`OrgDatedPeopleFactsController.kt:70`) keeps the default null. | `Endpoints.kt` (`area: String = ""`; `EndpointRule.area` `.takeIf { it.isNotEmpty() }`); `ServiceAuthorization.kt:116-129` |
| Does any existing permission widen in user-service? | **No.** For a non-area code, `modulesSatisfying(x) == setOf(x)`, the same as the old `x in enabled`. The catalogue `init` stops an area code from ever equalling a module code, so no existing module code can turn into an any-of rule. RoleService and PermissionService pass the same non-null or nullable set as before. | `EntitlementCatalog.kt` `checkAreas` / `modulesSatisfying`; `EffectiveAccess.kt:119`, `:127-130`; `RoleService.kt:336`, `:690`, `:911-914`, `:945`; `PermissionService.kt:106` |
| Can a service declare an area that serves another module's features? | **Not through features.** Startup refuses an area that does not contain the service's own `module-code`, any feature other than `*MODULE`, `gateReads`, and `moduleCheck = false`. hr and payroll (HRMS, PAYROLL) cannot name ITEMS. **But** a FINANCE, INVENTORY, SALES or PURCHASING service may put `area = "ITEMS"` on *any* of its endpoints (see LOW-1). | `NeoErpSecurityStartupCheck.kt:161`, `:187-207`; `AreaStartupCheckTest` |
| Do the folded user-service copies stay fail-closed for unknown codes? | **Yes.** An unknown `entitlement_module` resolves to `setOf(code)`, which is not in the enabled set, so it is refused. A code without `entitlement_module` falls back to its prefix (for example `INVENTORY.*` → INVENTORY, closed). `entitledModules == null` → entitled is unchanged behaviour, not new (AccessChange only when the port is absent; preview and membership are display only). | `EffectiveAccess.kt:114-130`; `ModuleCodes.kt` `moduleForPermission`; `EntitlementRuleArchitectureTest` keeps one copy |
| 403 vs 503: does it leak modules, or turn an outage into a yes? | **No leak beyond today.** The permission check runs before org is asked (`ServiceAuthorization.kt:113` before `:116`), so only a member holding the code sees the refusal. The details carry the static catalogue module list and an off-cause only when all four share one (for example `COMPANY_SUSPENDED`), which is the same class of data as today's `moduleNotEnabled` and the bootstrap module list. A partial answer gives 503, not 403. A missing answer gives 503. Neither gives a yes. 403 with none of the four (correction 4: org returns unimplemented modules as off `NOT_AVAILABLE`) is the right answer, not an outage. | `Refusals.kt` `areaNotEnabled`; `EntitlementGate.kt:96-103`; `AreaEntitlementTest.withoutTheCodeThePersonIsRefusedBeforeOrgIsAsked` |
| Item 4 pins | **They hold, in two halves.** (a) Service logic: `AuthzServiceTest` adds six "a location-only member …" tests. With no location named, the location membership is never used. A location id the person is not a member of falls back to `findActiveMembership`, which finds nothing, so the person gets nothing. (b) The SQL behind the fake is closed. The company lookup uses `branch_id IS NULL` (`AuthzQueryRepositoryAdapter.kt:41`) and the branch lookup uses `warehouse_id IS NULL` (`:31`). V28's `CHECK (warehouse_id IS NULL OR branch_id IS NOT NULL)` (`V28__membership_location_scope.sql:23`) means a location row is never a company row. The existing `AccessChangeIntegrationTest` "branch and company lookups ignore location rows" covers this against the database (see LOW-4). | `AuthzService.kt:42-60`; `AuthzServiceTest` G2 block |
| Is the fallback reachable from a shipped Inventory path? | **No.** There is no inventory-service (`services/`: accounts, api-gateway, audit, auth, hr, org, payroll, realtime, user). The library never sends `warehouseId`: no `warehouseId` appears in `shared/neoerp-security/src/main`, and `EffectivePermissions.kt:98` sends `orgId` and the branch only. Only hr's own client sends it (`HrIamAuthzClient.kt:60-61`). That is existing behaviour, not Inventory, and LOC-AUTHZ already lists it. | grep on the PR branch |
| Risk-check | `risk-check.sh origin/develop..origin/inv/inv-0b-any-of` returns RISK, on the expected paths (shared security, entitlement-catalog, user `rbac/**`). No `KNOWN_FILES` file is touched. The three stale pins are the same on develop and on the PR (`OnboardingService.kt`, `AccessGrantRequestService.kt`, `PayrollWorkflowCandidatesRereadTest.kt`), so the PR adds no new stale pin. The new `EntitlementRuleArchitectureTest` has `READ_SCAN_ERE` hits, but `architecture-tests` is outside the scan (it always runs; `risk-check.sh:481`), so the report's "no re-pin" is correct. The report names both `risk-check-test.sh` reds as develop-side: `scope_fix1_known_files_edges_belong_to_readers` (stale pin) and `scope_reads_the_real_graph` (`architecture-tests/build.gradle.kts` graph line). Neither file is in this diff. | |

## Findings

### LOW-1: an area can be put on any endpoint of a member module's service, and it is logged as "module-only"

- **Where:** `shared/neoerp-security/.../web/NeoErpSecurityStartupCheck.kt:161`, `:187-207` (startup accepts the
  area once the service's module is in it), `:207` → `:108`/`:123` (the endpoint is counted as `MODULE_ONLY` and logged
  as "module-only endpoints (module FINANCE, no feature)").
- **Scenario:** a later accounts-service change puts `area = "ITEMS"` on a non-item endpoint, for example a journal or
  bank endpoint, perhaps by copying an annotation. It starts cleanly. A Sales-only company whose member holds the code
  then reaches a FINANCE endpoint with FINANCE off. The startup log calls it a FINANCE module-only endpoint, so a
  reader of the log cannot see the widening. The same holds for an inventory stock endpoint wrongly marked ITEMS
  (passes with Finance alone). Not reachable today: `git grep 'area *='` finds no use in `services/*/src/main`.
- **Fix:** (1) Keep area endpoints in their own startup list and log line: "area endpoints (area ITEMS = any of
  FINANCE, INVENTORY, SALES, PURCHASING): …". (2) Add an `:architecture-tests` pin listing the allowed area endpoints
  per service, for example only item-master and category controllers, so a new `area =` is a reviewed diff. This fits
  INV-1, where the first real use lands.

### LOW-2: `docs/api/inventory.md` §4.4 still says "open for a decision"

- **Where:** `docs/api/inventory.md:247` ("INV-0b records its fail-closed test here … when it merges") and `:250`
  ("the library half is not built; open for a decision").
- **Scenario:** after the merge, the contract does not show the lead's decision. An INV-1 or INV-2 builder reading
  §4.4 may take it as still open, or miss that LOC-AUTHZ must merge first.
- **Fix:** replace the status with: "Deferred 2026-12-17 to backlog row **LOC-AUTHZ** (option A proposed, L-570). It
  must merge before INV-2, before any library location target, and before any stock code is put on a LOCATION-fit
  role. INV-0b's fail-closed pins: user-service `AuthzServiceTest` 'a location-only member …' (six tests)." This can
  go in this PR or in the lead's docs commit.

### LOW-3: "no location role exists" is not literally true, so the gate needs a narrower wording

- **Where:** `services/user-service/src/main/resources/db/migration/V34__location_manager_fits_location.sql:39-42`
  sets the standard `IAM.WAREHOUSE_MANAGER` ("Location Manager") and its company copies to `fits = 'LOCATION'`. Location
  memberships can be created today (V28). The gate text is in workspace `docs/backlog.md:1268` (LOC-AUTHZ, "no location
  role is seeded") and in `docs/api/inventory.md:247`.
- **Scenario:** today the role carries ORG and IAM codes only (V27), so nothing Inventory-related is exposed. Read
  literally, though, the gate is already "broken". Worse, a later slice could add `INVENTORY.*` codes to the existing
  Location Manager (no new role "seeded"), or a company could build a custom LOCATION-fit role with item codes after
  INV-1, and the gate would not catch it. Both stay fail-closed while nothing sends `warehouseId`. The real exposure
  starts when INV-2 or the library starts naming locations.
- **Fix:** reword the gate in LOC-AUTHZ and §4.4 to say "until LOC-AUTHZ merges: no ITEMS or INVENTORY code on any
  LOCATION-fit role (standard, copy or seeded), and no service or library path sends `warehouseId` for Inventory".
  INV-1's migration review should check that its role grants do not touch `IAM.WAREHOUSE_MANAGER`.

### LOW-4: the six G2 pins are unit tests over a fake, and the database half has no location-only case

- **Where:** `services/user-service/src/test/.../authz/AuthzServiceTest.kt`, in the G2 block `LocationOnlyFixture`,
  where `findActiveMembership` returns `null` for every input.
- **Scenario:** the pins prove `AuthzService`'s logic. The claim "the real query never returns a location row here"
  rests on the derived queries at `AuthzQueryRepositoryAdapter.kt:31` and `:41` and on V28's CHECK. Today these hold,
  and `AccessChangeIntegrationTest` "branch and company lookups ignore location rows" (`:246-258`) covers them with a
  company membership present. Nothing covers a person whose *only* row is a location row. A later change to the
  repository method, for example dropping `WarehouseIdIsNull` in a rename, would leave the six pins green.
- **Fix:** add one database-level case next to `:246`: only a location membership exists →
  `findActiveMembership(user, org, null)` and `findActiveMembership(user, org, branchId)` are both `null`. This can go
  in LOC-AUTHZ, which re-pins this area anyway.

### INFO

- **I-1: catalogue tagging carries the stock / non-stock line.** In user-service, a code with
  `entitlement_module = 'ITEMS'` becomes grantable with any of the four modules. INV-1's migration must keep every
  stock code on `INVENTORY` ("stock needs Inventory itself", `EntitlementCatalog.kt` KDoc on `areas`). The library
  module check on INVENTORY endpoints is the second line of defence. Add this to INV-1's review checklist.
- **I-2: the ADR-016 amendment is still "Proposed (INV-0b), awaiting Jabran"** (`ADR-016…md:201`) and merges together
  with the code that uses it. The lead should keep it on JABRAN-TODO. It is not a blocker, because no endpoint uses
  `area` until INV-1.
- **I-3: the area refusal's `cause`** is the shared off-cause, or null when the causes differ. This is the builder's
  choice (report, "Builder choices"). It is security-neutral: no per-module state is exposed beyond what members
  already see.
- **I-4: the startup check is stricter than the Define.** It also refuses an area on a `moduleCheck = false` endpoint,
  which is good. Without that check, the area would be ignored there.

## Not checked

- I did not re-run tests or `risk-check-test.sh`. I relied on the report's counts: 2528 tests, 0 failed, and 2 known
  reds.
- I did not read the AreaEntitlementTest and AreaStartupCheckTest bodies line by line. I checked their names and
  fixtures against the done rows: `AreaControllers.kt` uses service module FINANCE with `area = "ITEMS"` and covers the
  unknown-area, feature and moduleCheck=false fixtures.
