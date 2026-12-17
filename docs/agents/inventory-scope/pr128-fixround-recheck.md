# PR #128 (INV-0b) fix round: re-check seat (correctness and security)

**Verdict: FIX (docs only).** The code and tests close every LOW. One edit is needed before merge: the contract and the report still say LOC-AUTHZ merges "before INV-2". The lead's decision is now "before INV-1, and LOC-AUTHZ also refuses company-built LOCATION-fit roles at runtime" (workspace `docs/backlog.md:1268`, commit `4607ecf3`). That decision landed 23 s after the green commit `ef11a98fa`, so the builder could not have seen it. No code change and no new test run are needed; a docs-only commit takes the light gate.

## How I checked

- Ran `git fetch`, then read `git diff 3b9f9359a origin/inv/inv-0b-any-of` (red `1849dca06`, green `ef11a98fa`) and the report's "Fix round" section.
- Read only. I ran no Gradle and no `risk-check-test.sh`.
- Ran `scripts/risk-check.sh 3b9f9359a..origin/inv/inv-0b-any-of` (a shell script, not Gradle).
- Line numbers below are at `origin/inv/inv-0b-any-of`. The BackEnd checkout is on that branch at `ef11a98fa` and is clean.

## 1. Each LOW: fixed?

| Finding | Fixed? | Evidence |
|---|---|---|
| corr LOW-1 / sec LOW-2 (§4.4 "open for a decision") | **Partly.** The deferral and the gate are written down, but the ordering is stale: see F-1. | `docs/api/inventory.md:248-275` |
| corr LOW-2 / sec LOW-4 (no DB case for a location-only member) | **Yes.** | `LocAuthzGateDatabaseTest.kt`. A real `@SpringBootTest` on PostgreSQL 15 with Flyway on. It covers the real `AuthzQueryRepository.findActiveMembership`, company and branch (`:103-114`), the real `AuthzService.effective`, company and branch (`:117-128`), and the V28 CHECK (`:131-141`). |
| corr LOW-3 (`init` might not run `checkAreas`) | **Yes.** | `CatalogModel.kt:121-146`. `CatalogAreas` has a private primary constructor, and its only public route is `checked(...)`. `EntitlementCatalog.kt:230-236` builds `areas` through it. `modules` (`:19`) is declared before `areas`, so the module codes are initialised when the check runs. `CatalogAreaTest.kt:59` `assertIs<CatalogAreas>` fails if someone goes back to a plain `listOf`. |
| sec LOW-1 / corr INFO-5 (an area on any endpoint, logged as module-only) | **Yes.** | `NeoErpSecurityStartupCheck.kt:116`, `:219`. `checkArea` now returns `AREA`, and these endpoints go into `areaEndpoints`, logged one line per area (`:133-136`). `moduleChecked` is still set from `endpoint.moduleCheck` (`:119`), so the machine-client check is unchanged. The new architecture allow-list is `AreaEndpointAllowListArchitectureTest`. |
| sec LOW-3 (gate wording: Location Manager exists) | **Yes, with one overclaim (F-2).** | The gate is now a test, not a promise. |

## 2. Is the red evidence believable?

The red commit `1849dca06` holds tests only: four test files, `git show --stat`.

- **Catalogue.** The red is a compile red on a new type, which is the norm for a new type. The assertion itself (`assertIs`) would fail on the old `listOf`, so it is a real pin.
- **Library.** 2 of 7 fail on the real old code, with no plants. Believable.
- **user-service (7) and architecture (2 + self-test).** These went red only with uncommitted plants. **This is acceptable**, for two reasons:
  - The tests pin behaviour that is already correct, so only a fault can turn them red.
  - The method follows the red-runs rule: a detached worktree, the plants undone by a reverse `git apply`, and no stash or checkout.
- **Did each test fail alone?** The plants were applied together in one run, not one at a time. Each failure is still tied to its own plant by its distinct symptom:
  - the gate tests fail with the LOC-AUTHZ message, from the `V9999` grant and its role version;
  - the lookup tests return the location row, from the adapter plant;
  - `AuthzService` returns `INVENTORY.FIXTURE.MOVE`, …, from the adapter plant;
  - the insert succeeds, from the dropped CHECK.

  The two `AuthzService` tests share the lookup plant, but that is the same fault they guard. No test can pass vacuously: its assertion targets its own query. The report also shows that, once the CHECK was dropped, the insert without a branch succeeded. So the CHECK test is not being masked by a foreign key today. See I-2.

## 3. Does the seed check fail on an `ITEMS.*` / `INVENTORY.*` grant to a LOCATION-fit role?

**Yes.**

- `LocAuthzGateDatabaseTest.kt:66-79` checks `role_permissions`. `:82-98` checks every `role_versions.permission_codes` entry, through `unnest` and a LEFT JOIN, so a code removed from `permissions` is still caught by its prefix.
- Both match `ITEMS.%` / `INVENTORY.%`, and also `module` / `entitlement_module` IN (`ITEMS`, `INVENTORY`).
- `r.fits = 'LOCATION'` matches `ck_roles_fits` (`V26:26`) and `V34`.
- The message names LOC-AUTHZ and §4.4 (`GATE_MESSAGE`, `:186-189`).
- The planted `INVENTORY.FIXTURE.MOVE` grant failed both tests. The `ITEMS.%` branch uses the same SQL clause.
- It runs on an empty database after the migrations, so it covers **seeded roles only**, as the lead decided. See F-2 for the docs wording.

## 4. Does the database test use the real query and the `V28` CHECK?

**Yes.**

- Spring wires `AuthzQueryRepository`, which is the adapter at `AuthzQueryRepositoryAdapter.kt:31` (`…AndWarehouseIdIsNull…`) and `:41` (`…BranchIdIsNull…`).
- The membership is saved through `MembershipRepository` with `warehouseId`, and given the standard `IAM.WAREHOUSE_MANAGER` role.
- The CHECK test is a raw insert with `branch_id NULL` and a `warehouse_id`.
- `@Testcontainers(disabledWithoutDocker = true)` would skip the test without Docker, but `verify.sh` fails a skip that is not on the allow-list (`scripts/verify.sh:50-51`, `:570`). The report shows 0 skipped. This is the same pattern as `AccessChangeIntegrationTest`.

## 5. Is the ITEMS allow-list narrow?

**Yes.**

- `allowed` is `emptySet()` (`AreaEndpointAllowListArchitectureTest.kt:29`).
- Keys are per file and per function.
- `ServiceEndpoint` targets functions and annotation classes only (`Endpoints.kt:76`), so no class-wide key exists.
- The failure message says "item master and categories, never stock".
- There is a stale-entry test.
- The matcher's self-test pins the direct form, the custom annotation, a multi-line constant, `EndpointRule`, and the alias form, and it excludes `val` / `var` / `.area` / `==`.
- I ran a cross-check grep: no service main code names an area today.
- Two narrow gaps are listed under I-1.

## 6. Is `inventory.md` §4.4 accurate?

**Not fully.** See F-1 and F-2. The rest is accurate:

- the gate text, the test names, and the "What holds today" list;
- the `AuthzService.kt:40-60` fallback;
- that no `warehouseId` is sent for Inventory.

## 7. Risk-check

`risk-check.sh` on the range gives **RISK**, on the expected paths: `architecture-tests/**`, `shared/entitlement-catalog/**` and `shared/neoerp-security/**`. None of the ten changed files is named in `scripts/risk-check.sh`, so there are no new `KNOWN_FILES` pins.

- `File("..")` in the architecture test matches `READ_SCAN_ERE`, but `architecture-tests` is outside the read scan, so no re-pin is needed.
- The report names both known `risk-check-test.sh` reds: `scope_fix1_known_files_edges_belong_to_readers` (the `OnboardingService.kt` stale pin) and `scope_reads_the_real_graph` (`architecture-tests/build.gradle.kts`). Neither file is in this diff. I did not re-run it.

## 8. Is anything widened?

**No.**

- `CatalogAreas` delegates the `List` and keeps list equality, so `area()` and `modulesSatisfying` are unchanged.
- The startup change moves area endpoints from the `MODULE_ONLY` list to the `AREA` list. That is logging and classification only. The refusals are unchanged, and `check(problems.isEmpty())` runs before either list is set.
- No main code in user-service, services or the library changes behaviour.
- No migration is added.

## Findings

### F-1 (LOW, blocks merge as a docs item): the stale "before INV-2" ordering

Item 6 of the brief asks for "before INV-1", and this is the same kind of slip LOW-1 was raised for.

**Where:**

- `docs/api/inventory.md:250`: "It merges before INV-2, …".
- `docs/api/inventory.md:267-268`: "Not covered … after INV-1. The role editor does not refuse that yet". It does not say that LOC-AUTHZ must add that refusal in `RoleService`.
- `docs/api/inventory.md:335-336`: "Stock Clerk and the Location Manager's stock rights are seeded with INV-2, after INV-0b's G2 test". This is stale: the test that matters is now LOC-AUTHZ's.
- `docs/agents/inventory/inv-0b-report.md:167`, `:175`: "merges before INV-2".
- `docs/agents/inventory/inv-0b-report.md:209`: "belongs to LOC-AUTHZ or INV-1's review".

**Fix:**

- Say LOC-AUTHZ **MUST merge before INV-1** (the slice that first creates `ITEMS.*` / `INVENTORY.*` codes).
- Say LOC-AUTHZ also refuses a company's own LOCATION-fit role taking item codes, in `RoleService` (or by validating the location first).
- Point `:336` at LOC-AUTHZ.
- Match the wording of workspace `docs/backlog.md:1268`.

### F-2 (LOW): §4.4 says the gate covers "its company copies"

**Where:** `docs/api/inventory.md:261`, and the test KDoc at `LocAuthzGateDatabaseTest.kt:33`.

The check runs on an empty database after the migrations, so there are no company copies to check. A future migration that grants a stock code only to copies (`company_id IS NOT NULL AND based_on_role_id = …`, the pattern `V34:36-37` uses) would pass.

**Fix:** say "seeded roles (the standard Location Manager and any later seed); copies and company-built roles are LOC-AUTHZ's runtime refusal". This can go in the same docs commit as F-1.

### INFO

- **I-1.** The allow-list matcher has two narrow gaps. The second is a guard rail only; reviewers remain the backstop.
  - It does not catch a positional `EndpointRule(codes, true, emptyList(), false, false, "ITEMS")` (`Endpoints.kt:158-166`, `area` is the sixth parameter) (`AreaEndpointAllowListArchitectureTest.kt:105`).
  - Keys are by function name, so an overload of the same name in the same file shares an entry (`:91`).

  Hand-built rules also bypass the startup area checks. Only `OrgDatedPeopleFactsController.kt:70` builds one today, with no area.
- **I-2.** The V28 CHECK test asserts only `DataIntegrityViolationException` (`LocAuthzGateDatabaseTest.kt:134`). If a foreign key on `org_id` or `user_id` were added later, the test would pass for the wrong reason. Asserting that the cause names `ck_user_memberships_location` would keep it honest.
- **I-3.** The planted-fault diffs are not kept anywhere, so the user-service and architecture reds cannot be reproduced from git. A future fix round could attach the plant patch under `docs/agents/inventory/` (as data, not applied). This does not block merge.
