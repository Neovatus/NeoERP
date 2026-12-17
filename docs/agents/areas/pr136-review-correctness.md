# PR #136 correctness review: AREA-1 and AREA-2 (shared-data areas foundation)

**Verdict: MERGE.** There are no HIGH or MEDIUM findings. LOW-1, LOW-2 and LOW-4 are small edits. Fold them into this branch before the merge if convenient; none of them blocks it.

- **Seat:** correctness, read only, no Gradle.
- **Head:** `a046ddee8` (fetched 2026-12-17).
- **Diff:** `origin/develop...a046ddee8` (62 files).
- **Commits:**
  - AREA-1: red `d4ceef945`, green `9a8c492ee`.
  - AREA-2: red `04cd8fd30`, green `3ae41c141`.
  - Report: `a046ddee8`.
- **Spec:**
  - `NeoERP-BackEnd/docs/agents/areas/area-1-2-define.md`, READY after the re-check (workspace `docs/agents/areas/verdict-oldmac-area-1-2.md`).
  - BE ADR-016, the v2.1 amendment (D-211).
  - `docs/agents/areas/area-1-2-report.md`.

All paths below are BE repo paths at `a046ddee8` unless marked "workspace".

---

## 1. Define tests: present, one assertion each, red evidence

### AREA-1 (tests 1-27b)

Every numbered test is present and asserts what the Define says, with one assertion each:
- `ModuleAreaDeclarationTest` 1-10, plus one extra: `anOwnerThatIsNotACatalogueModuleIsRefused`.
- `CatalogAreaTest` 11-18 and 15a.
- `AreaStartupCheckTest` 19-21.
- `AreaCodesDatabaseTest` 22-27b.

Each refusal test fails for exactly one reason. I traced each fixture through `CatalogAreas.built` and the `AreaDeclaration.init` order:
- test 7 fails only on the owner kind;
- test 8 only on the platform statement;
- test 9 only on the owner's self-statement;
- test 15a only on the management check, because its `READ` code passes and `CREATE` is refused.

**Test 20 (`AreaStartupCheckTest.anAreaEndpointStartsInItsOwnersService`, `:31`) passing on red.** It was never really a red:
- **Why it passed.** The Define (§3, "Expected red") predicted a failure "because a FINANCE-owned fixture is now INVENTORY". But the red commit itself moved the fixtures to `module-code=INVENTORY`, and INVENTORY was already in ITEMS' module list under the old "contains the service's module" rule. Any service the new rule accepts was also accepted by the old one, so this positive case cannot be red.
- **It is a real pin, not an empty test.** It starts a real context in the owner's service and asserts it is active. It would fail if the owner comparison used the wrong field or refused the owner.
- **The negative half was red.** Test 19 (`anAreaInAServiceThatIsNotItsOwnerFails`, `:70`) failed on red, which proves the rule changed.
- **Verdict on the builder's note:** accepted (INFO-1).

**AREA-1 compile reds.** The catalogue tests (1-18) and the DB tests (22-27b) were reds by compile only. The Define accepted this explicitly (§3: "a compile red, as INV-0b's").

Tests 22, 23 and 26 pass on any code today, because no ITEMS row is seeded. Their matchers are proven on planted rows instead (27, 27a, 27b), as L1 asked. See LOW-5 for the parts of test 26 that the plant does not cover.

### AREA-2 (tests 1-30)

Every numbered test is present and has one assertion. Two moved from where the Define put them:
- Tests 25 and 25b are in `AppBootstrapEntitlementsTest` (`:115`, `:122`), not in `AppBootstrapServiceTest`. The report states this, and it is fine.
- Test 20 is in `EntitlementGateTest.theAreasOfOrgsAnswerAreRead`. Its string `replace(...)` cannot pass vacuously: if the replace missed, `set.area("items")` would be null and the `Pair` assertion would fail.

**Did each AREA-2 red fail for its own reason?** No red was run past the compile step. The `ContractFakes.kt` testFixtures compile red blocked every dependent compile. Taking the tests one by one:

| Tests | Own red reason without the fixture | Proven? |
|---|---|---|
| org 1-13 (`EntitlementAreas`, `ResolvedArea`, `resolveAreas`), 14 (`ResolvedArea`) | compile: new API | yes, a compile red of their own |
| user 21, 22, 24, 25, 23a-23i (`onCodes`, `OrgEffectiveArea`, the non-null `cells` signature) | compile: new API | yes, a compile red of their own |
| library 15-19 (`AreaEntitlementTest` `:81`, `:88`, `:95`, `:102`, `:146`/`:153`) | **assertion**: the develop gate recomputes from modules, so 15 gives 403 not 200, 16 gives 200 not 403, 17 gives 200 not 503, and 18 and 19 give the catalogue list and module cause | **not run red.** They were blocked by the fixture (and need `areaOn`/`areasMissing` from it). By reading, each one fails against the develop `EntitlementGate.checkArea` |
| user 22b (`AccessChangeServiceTest` `:413`) | **assertion**: on develop a null port reads as "entitled", so the Extra is granted | **not run red** (blocked by `AccessFixture` compile); by reading it fails on develop |
| arch 27, 28; user 29 | assertion (source scans) | 27: grep evidence on red, plus a planted copy on green. 28: `EntitlementAreas.kt` absent on red. 29: blocked by compile; the green planted caller proves the `.onCodes(` scan (test 30) |
| user 22a (`EffectiveAccessTest` `:151`), 25b (`:122`) | none: both **pass on develop code** (an empty set was already "not entitled"; the develop DTO has no `areas` field) | not reds; they pin behaviour (INFO-2) |

So the reds that are **unproven at assertion level** are library tests 15-19 and user-service test 22b (LOW-3). Test 29 is covered by the green plant.

---

## 2. AREA-1 checks

| Check | Result | Where |
|---|---|---|
| Area owner | Yes. `AreaDeclaration.owner`; the builder refuses an owner that is not a COMMERCIAL catalogue module | `shared/entitlement-catalog/.../CatalogModel.kt:148-171`, `:228-230` |
| Every module states its areas or `None` | Yes. `CatalogModule.areas: AreaUse` is required (no default); all 10 rows state one; pinned by test 1 | `CatalogModel.kt:45`; `EntitlementCatalog.kt:22-33` |
| The owner does not state its own area | Yes. INVENTORY states `None`; construction refuses a self-statement (test 9) | `CatalogModel.kt:232` |
| Modules built, never typed | Yes. Owner plus the modules that state the area, in catalogue order | `CatalogModel.kt:233` |
| `PICK` action | Yes. `PICK` is in "The standard", kept apart from `…PICK_LIST.…`, with the picker-read query rule (N4) | `docs/security/permission-actions.md:27`, `:30-32` |
| Owner-only start-up | Yes. `module != catalogArea.owner` refuses; the log line names the owner and the built modules | `shared/neoerp-security/.../NeoErpSecurityStartupCheck.kt:212-213`, `:134-136` |
| `OWNER_ONLY` area holding a manage code is refused | Yes. Any action except `READ`/`PICK` is refused unless the area is `SHARED` (test 15a) | `CatalogModel.kt:165-167`, `:173` |
| Planted rows for tests 23 and 26 | Yes. 27a plants `INVENTORY.ITEM.READ` under `INVENTORY`; 27b plants `INVENTORY.ITEM.CREATE` (ITEMS) on a LOCATION-fit role. Each runs in a rolled-back transaction | `services/user-service/src/test/.../rbac/AreaCodesDatabaseTest.kt:69-95`, `:170-174` |

---

## 3. AREA-2 checks

| Check | Result | Where |
|---|---|---|
| org computes `areas` once per company | Yes. `resolveAreas` does one `resolveForCompanyWithBranches` gather. `OrgFactsService` memoises per company (`areasByCompany`); module and feature checks use `resolveWithoutAreas` | `services/org-service/.../EntitlementService.kt:72-90`; `.../facts/OrgFactsService.kt:73-81`, `:103`; test 13 counts one pass for three sets |
| Over the company plus **active** branches only | Yes. A branch counts only through its `effective` answer; non-ACTIVE branches and a suspended or inactive company resolve off (F17); unimplemented modules never resolve on (F16). Tests 4, 5, 6 | `.../domain/model/entitlement/EntitlementAreas.kt:34-39` |
| `areas[]` is in the answers | Yes. In `EffectiveEntitlementsResponse.areas` (person endpoint and facts sets share the mapper). `checkNotNull(areas)` is safe: both callers of `toEffectiveResponse()` attach areas (`EntitlementController.kt:87` through `resolveEffective`, and `OrgFactsDtos.kt:172` through `withAreas`) | `.../dto/EntitlementDtos.kt:171-184`; `.../mapper/EntitlementHttpMapper.kt:87-96` |
| The library reads it and no longer computes it | Yes. `checkArea` reads `atCompany.area(code)`: missing gives 503 (logged), off gives 403 with org's modules and cause; no `modulesSatisfying` call is left | `shared/neoerp-security/.../EntitlementGate.kt:94-102`; `HttpEntitlementClient.kt:186-204` |
| user-service reads it and no longer computes it | Yes. Six callers moved to `onCodes`; `EffectiveAccess.isModuleEntitled(code, on: Set<String>)` is a membership test; no null path (each nullable-port caller throws `OrgUnavailableException`; `PermissionService` keeps "no company" as an explicit `enabled == null` branch) | `EffectiveAccess.kt:118-129`; `AccessChangeService.kt:1129-1130`; `AccessPreviewService.kt:207-208`; `MembershipAccessService.kt:227-228`; `PermissionService.kt:75-76`, `:107`; `OnboardingService.kt:1237`; `RoleService.kt:973` |
| `onCodes` fails closed with its own request | Yes. It does not reuse `effectiveEntitlementsOf`; every failure inside `runCatching` maps to `OrgUnavailableException`; it checks for missing `areas` and a missing catalogue area | `services/user-service/.../configuration/org/OrgModuleAccessClient.kt:73-110`; tests 23a-23i, 24 |
| The arch test proves it | Yes, for calls. `onlyTheCatalogueAndOrgsAreaResolverCallModulesSatisfying` and `orgsAreaResolverReadsTheCatalogue` replace `effectiveAccessReadsTheCatalogue`; planted copy proven on green. See LOW-6 for the limit | `architecture-tests/.../EntitlementRuleArchitectureTest.kt:73-87` |
| The outage guard | Yes. `.onCodes(` is in `CALLS` (with the dot, so `permissionCodes(` is not matched); planted case added; floor kept at `>= 12`; recount of 13 in the report; `KNOWN_FILES` re-pin of `OnboardingService.kt` matches the blob (`14a9bdd…`) | `OrgModuleOutageArchitectureTest.kt:24`, `:52`, `:100` |
| Bootstrap **omits** `areas` when org is older | Yes. `OrgEffectiveEntitlements.areas` defaults to null; the client maps `e.areas?.map`; the DTO has `@get:JsonInclude(NON_NULL)`. Both halves are tested (client: `anOlderOrgWithoutAreasLeavesBootstrapsAreasNull`; JSON: 25b) | `OrgAccessPorts.kt:61`; `OrgModuleAccessClient.kt:440`; `AppBootstrapDtos.kt:61-62` |
| `listByCompany` unchanged; `onCodes` is the new port | Yes. `listByCompany` and its client are untouched; `AppBootstrapService.kt` is untouched (still `listByCompany` for the module list); `onCodes` is declared on `OrgModuleAccessPort` | `OrgAccessPorts.kt:119` |

---

## 4. Docs

| Doc | Accurate? |
|---|---|
| `docs/api/inventory.md` §4.3 (`:202-246`) | Yes: owner, `SHARED` and its decision, the nine codes, company or active branch, owner-only start-up, catalogue order, `details` from org, 503 rows. The §4.4 K4 wording (`:287-288`) is right |
| ADR-016 step-4 bullet (`:245-247`) | Yes, matches L3 word for word ("no answer, or the area missing from org's answer: 503"). The "Built so far" line (`:275-279`) is right |
| `docs/risk-paths.txt:155-160` | Yes. The three Define §0 globs are under the PRINCIPLES 11 comment and were added in the first build commit (`d4ceef945`). The client glob names the file, with a widen-later note |
| `org-entitlements-effective.md` §2, §3.3, deploy note; `entitlements-modules.md`; `security-tiers.md:93-108`; `permission-actions.md`; `inv-0-define.md:988` | Accurate. Two stale places remain: one doc row and the in-code contract KDoc (LOW-1, LOW-2) |

---

## 5. Inventory skip-allowlist gap

**Adding the row is correct.**
- **The six skips are assumption skips.** `InventoryFirstPartyTokenContractTest` (`services/inventory-service/src/test/kotlin/com/neovatus/inventory/delivery/InventoryFirstPartyTokenContractTest.kt:44`) skips 6 of 22. I checked the builder's local `build/test-results` XML; each skip is a `FirstPartyTokenContract` assumption for a route kind inventory does not have:
  - no internal endpoint (2 cases);
  - no lifecycle-exempt path;
  - no user-not-found-exempt path;
  - no read-only-write-exempt path;
  - `selfAuthorizedDenied()` not provided.
- **It matches org.** These are the same kind of skips as org's 6 (`scripts/verify-skip-allowlist.txt:14`).
- **The gap is older than this PR.** The class arrived with INV-0a (`641f98b63`, `5b2347549`).

**Where:** in `scripts/verify-skip-allowlist.txt`, the "Shared first-party token contract" block, between `:13` (audit) and `:14` (org), keeping the block alphabetical:

```
com.neovatus.inventory.delivery.InventoryFirstPartyTokenContractTest | 6 | contract cases the inventory routes do not have (FirstPartyTokenContract assumptions)
```

- **Key format.** The key is the JUnit suite name (`verify.sh:549`, `suite.get("name")`), which is the plain class name with no `$Contract` suffix, unlike audit's.
- **Review.** The file is RISK (`docs/risk-paths.txt:282`; `risk-check.sh:123`). This PR is already FULL scope because `risk-paths.txt` and `risk-check.sh` changed, so adding the row here costs no extra review. A separate tiny commit on this branch is the cleanest; the lead decides (LOW-4).

---

## Findings

### HIGH

None.

### MEDIUM

None.

### LOW

**LOW-1. The in-code contract for `@ServiceEndpoint(area)` still states the INV-0b rule.**
- **Where:**
  - `shared/neoerp-security/src/main/kotlin/com/neovatus/security/web/authz/Endpoints.kt:58-64` still says:
    - "passes when ANY of the area's modules is on, read at company level";
    - "None on and one of them missing from org's answer: 503";
    - "an area that does not contain the service's `module-code`".
  - `.../authz/ServiceAuthorization.kt:52` and `:117` still say "any of the area's modules on, at company level".
- **Why it matters.** INV-1 builders read this KDoc first.
- **Fix.** Reword to match `EntitlementGate.kt:79-88`:
  - org's company-level `areas` answer decides (company plus active branches);
  - an answer without the area is 503;
  - the area off is 403 with org's modules and cause;
  - start-up refuses an area endpoint outside the owner's service.

**LOW-2. A stale test-table row in `docs/modules/auth-sessions/security-tiers.md:250`.**
- **What it says.** The row for `AreaEntitlementTest`/`AreaStartupCheckTest` still describes INV-0b:
  - "passes with Finance, Sales or Purchasing alone";
  - "none on and one missing from org's answer is 503";
  - "read at company level only";
  - "an area without the service's module".
- **Fix.** Rewrite it:
  - org's area answer decides: on passes with every module off; off is refused with a module on;
  - an answer without the area is 503;
  - the refusal carries org's modules and cause;
  - start-up refuses an area outside the owner's service;
  - the log line names the owner.
- **Also.** Add `ModuleAreaDeclarationTest` and `EffectiveEntitlementsAreasTest` rows if the table lists catalogue and org tests.

**LOW-3. The AREA-2 library reds and test 22b were never proven at assertion level.**
- **Which tests.** Library tests 15-19 (`AreaEntitlementTest.kt:81-106`, `:146-156`) and user-service 22b (`AccessChangeServiceTest.kt:413`). These are the behaviour change at the security core.
- **What the report shows.** Their only red was the shared-fixture compile failure. By reading, each one fails against develop code (§1 table), so this is not a correctness defect in the tests.
- **Fix (no new commit):** on `a046ddee8`, run two uncommitted plants, one at a time, and record each failing run in the report beside the existing plants:
  1. Restore the develop body of `EntitlementGate.checkArea` (`git show origin/develop:…/EntitlementGate.kt`). Run `AreaEntitlementTest`. Expect 15, 16, 17 (both), 18 and 19 to fail.
  2. Restore the null-port path in `AccessChangeService.enabledModules` (return null when there is no port, with `isEntitled` treating null as "entitled"). Run test 22b. Expect a failure.

**LOW-4. The inventory skip-allowlist row is missing.**
- **Effect.** The inventory verify run in the report was FAILED by the allowlist alone. Any inventory `verify.sh` run fails the same way until the row exists.
- **Fix.** Add the row in §5. This is a lead call, but the row is correct.

**LOW-5. Test 26's BRANCH-fit and `role_versions` halves are not proven on a planted row.**
- **Where.** `AreaCodesDatabaseTest.kt:120-139` checks `role_permissions` for BRANCH- and LOCATION-fit roles, and `role_versions.permission_codes`. Test 27b (`:79-95`) plants only the LOCATION `role_permissions` case.
- **Why it matters.** A typo in the `role_versions` query, or in the `'BRANCH'` literal, would pass silently until INV-1 seeds rows.
- **Fix.** Add a 27c that plants a `role_versions` row whose `permission_codes` holds `INVENTORY.ITEM.CREATE` for a BRANCH-fit role, in the same rolled-back transaction. Or record it as an INV-1 row.

**LOW-6. The N1 arch test catches only calls to `modulesSatisfying(`.**
- **Where.** `EntitlementRuleArchitectureTest.kt:36`, `:73-80`.
- **The gap.** A library or user-service recompute written as `EntitlementCatalog.area(code)?.modules.any { it in on }` (or the same over `EntitlementCatalog.areas`) would pass the test. The Define's test 27 is satisfied as written; the done row "Nobody but the catalogue and org computes an area" is only as strong as this pattern.
- **Fix.** Add a second pattern in this PR or as a backlog row: `\.modules\b` read from `EntitlementCatalog.area(`/`.areas` in `shared/neoerp-security` and `services/user-service` main code. Allow-list the start-up log line (`NeoErpSecurityStartupCheck.kt:134-136`), and add a matcher self-test case.

**LOW-7. The report's security-seat scope is narrower than Define §0.**
- **Where.** `docs/agents/areas/area-1-2-report.md:7-9`.
- **What it leaves out:**
  - `services/user-service/src/test/.../architecture/OrgModuleOutageArchitectureTest.kt` (the guard and its floor, which §0 names explicitly);
  - `architecture-tests/**`;
  - `EntitlementService.kt`;
  - the bootstrap DTO and mapper (`AppBootstrapDtos.kt`, `AppBootstrapHttpMapper.kt`), which carry `areas` now that `AppBootstrapService.kt` itself is untouched.
- **Fix.** Name them in the security seat's brief, or in the report line.

### INFO

- **INFO-1. Test 20 (AREA-1) is the positive half of the owner rule.** It could not be red, because the old rule accepted a superset of services. It is a real pin; test 19 carries the red. The Define's red prediction (§3 "Expected red") was wrong; nothing to fix in code.
- **INFO-2. Tests 22a (`EffectiveAccessTest.kt:151`) and 25b (`AppBootstrapEntitlementsTest.kt:122`) also pass on develop code.**
  - **22a.** L4's real proof is the non-null signature (a compile change) plus 22b.
  - **25b.** It is not vacuous on green: `areas.orEmpty()` in the mapper would make it fail.
- **INFO-3. Two INV-0b tests were removed from `CatalogAreaTest`, not kept.** They are `anAreaWithAnUnknownModuleIsRefused` and `anAreaWithNoModuleIsRefused`.
  - **Why.** Both are moot now that modules are built: the owner always exists, and statements are checked.
  - **Coverage.** It moved to `ModuleAreaDeclarationTest.anOwnerThatIsNotACatalogueModuleIsRefused` and `aStatementOfAnUnknownAreaIsRefused`.
  - **The gap.** The Define said "INV-0b's 16 tests kept", and the report does not mention the removals.
- **INFO-4. The "Finance/Sales/Purchasing alone" tests now exercise the fake.**
  - **Which tests.** `AreaEntitlementTest.kt:53-75`.
  - **Why.** `FakeModuleSource` now computes the area from the modules (`ContractFakes.kt:139-145`), so these tests check the fake, not the library.
  - **Where the real proof lives.** The "any of the four" rule is now proven in org's `EffectiveEntitlementsAreasTest` 1-2.
  - **Fix.** None needed; a one-line KDoc would avoid confusion.
- **INFO-5. Two paths treat a missing `on` field differently; both fail closed.**
  - **The library:** `HttpEntitlementClient.AreaBody.on` defaults to `false` (`:224`), so an area entry without `on` reads as off (403).
  - **user-service:** `EffectiveAreaPayload.on` has no default, so the body does not parse (503 in `onCodes`, null in bootstrap).
- **INFO-6. The person endpoint now does two gathers per read.**
  - **Where.** `EntitlementService.kt:73`: one for the asked (company, branch) and one company-with-branches pass for areas.
  - **Scope.** The facts path keeps one area pass per company.
  - **Status.** Already listed under "Not verified" (cost for companies with many branches).

---

## Not checked here

- No Gradle run (read only). The test counts, the Testcontainers run and the planted proofs are as the report states.
- Security of `onCodes` token handling: the security seat's.
