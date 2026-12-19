# PR #156 review: security / gates seat

- PR: NeoERP-BackEnd #156, branch `inv/inv-1-app-prep`, head `c470b157a`, base develop `3fb8512d2`
- Seat: security and gates, read only (`git fetch`, `git diff origin/develop...origin/inv/inv-1-app-prep`, `git show`). No checkout, no Gradle, no stack.
- Builder report read: `docs/agents/inventory/inv-1-app-prep-report.md` (on the branch).

## Verdict: **MERGE**

No HIGH or MEDIUM finding. Four LOW findings and two notes below; none blocks. S2 is cheap and worth doing in the next
inventory lane (or in this PR if a fix round happens anyway). Paths in the table are at head `c470b157a`.

## Checks

### 1. Risk-check pins

- New pin `scripts/risk-check.sh:469`
  `full|shared/contract-examples/src/testFixtures/kotlin/com/neovatus/contractexamples/ContractExamples.kt|f304d38a…`.
  `git rev-parse origin/inv/inv-1-app-prep:<that file>` = `f304d38a2bde0d3f4f01285e0201deedb07e1c26`. **The hash matches.**
- Removed pins: `full|services/accounts-service/…/support/examples/ContractExamples.kt|19976fa…` and
  `full|services/user-service/…/support/ContractExamples.kt|3963ce0…`. Both files are deleted on the branch. Their one
  replacement is the shared file. Nothing else lost a pin. The diff of `risk-check.sh` is these 3 lines only.
- What the pins protected: the read-scan kind `full` (the file reads outside its folder, and only paths that are FULL when
  they change, `docs/api/fixtures/**`, `NEVER_LIGHT_GLOBS` at `risk-check.sh:~179`). The shared kit reads the same:
  `docs/api/fixtures/app/$area` (`ContractExamples.kt:43`) found by walking up from `user.dir`. It writes only
  `build/contract-examples/$area` (`:50`). Still `full`, and any change to the file breaks the blob pin, so it is FULL
  again. **Protection kept.** The new `area` parameter is the one new input (S1).
- Accounts' step-up path is kept. The old kit's hard call `AccountsStepUpRig.answer(mvc, request, noTrace = false)`
  (old `accounts/support/examples/ContractExamples.kt:142`) is now the `send` seam (`ContractExamples.kt:261`). Accounts
  passes the same call (`accounts/support/examples/AccountsExamples.kt:11-12`) for both its `accounts` and `inventory`
  kits. user-service's old copy used `mvc.perform(...)` (old `user/support/ContractExamples.kt:130`), which is now the
  default `send`. No example lost its step-up rig.
- `docs/risk-paths.txt` is **unchanged** (no diff). The floor only gains lines (check 2). Neither the old kits nor the new
  one were risk paths. The kit's guard is the KNOWN_FILES pin, as before.

### 2. Test floor

- `scripts/verify-test-floor.txt`: +5 lines, 0 removed. `min_tests=4180` and every module minimum are unchanged.
  Added: comment `:25-26`, `:shared:contract-examples min_tests=0` (`:42`), and class lines
  `:services:inventory-service class=…InventoryExamplesTest` / `…InventoryExamplesIndexTest` (`:188-189`).
- `min_tests=0` is honest. The module has only `src/testFixtures`, no `src/test`. The line exists because a scoped
  verify fails a module without a floor line (`scripts/verify.sh:603`), and `risk-check-test.sh`
  `floor_has_a_line_for_every_project` asks for it (report, Runs).
- Changed tests are mechanical only. 11 accounts example tests and `DecideRolesExamplesTest`: `Chain(` →
  `AccountsExamples.chain(` / `ACCOUNTS.chain(`, and `ContractExamples.root/files` → `AccountsExamples.kit.root/files`.
  No assertion is removed or loosened. `ContractExamplesIndexTest`'s set checks are unchanged (diff shows the
  receiver only).
- Comparison changes in the kit:
  (a) `INSTANT` (`ContractExamples.kt:464`) now also accepts `+hh:mm`. It is used only for the error `timestamp` and
  `volatile` fields, which are never compared by value (`:332`, `:346`). No value check is weakened.
  (b) The `OPAQUE` `nextCursor` rule (`:437`) now applies in user-service too. That was accounts-only before, and no
  user-service-proved file has a `nextCursor`. Not a weakening.
- Gap: S2 (the two cross-service example classes are not floor classes).

### 3. Shared test module scope

- `git ls-tree shared/contract-examples` has only `build.gradle.kts` and
  `src/testFixtures/kotlin/com/neovatus/contractexamples/ContractExamples.kt`. **There is no `src/main`.**
- `shared/contract-examples/build.gradle.kts:24-33` uses only `testFixturesApi` / `testFixturesImplementation`
  (spring-test, jackson-databind, kotlin-stdlib, servlet-api, spring-web, spring-webmvc). It declares no `api` or
  `implementation`.
- Consumers: only `testImplementation(testFixtures(project(":shared:contract-examples")))` in
  `services/accounts-service/build.gradle.kts:85`, `services/inventory-service/build.gradle.kts:66` and
  `services/user-service/build.gradle.kts:40`. `git grep contract-examples -- '*.kts'` finds no other use.
  **It never reaches main or runtime classpaths. No new runtime dependency.**
- `settings.gradle.kts:46-47` includes it. `architecture-tests/build.gradle.kts:94` adds it to `modulesWithTestFixtures`
  (N1).

### 4. Published fixtures (89 changed files under `docs/api/fixtures/app`: 88 new under `inventory/`, `README.md` modified)

- I grepped every added line for tokens, secrets, `bearer`, `eyJ`, api keys, hosts (`localhost`, `.internal`, `.svc`,
  `http(s)://`), exceptions, stack frames (`at com.`, `Caused by`), CNIC/SSN/IBAN/account numbers, e-mail addresses and
  CNIC-shaped numbers. **Nothing found.**
- Ids: only `5e1f0000-…` test ids. `InventoryExamplesIndexTest` enforces this through `setProblems`
  (`ContractExamples.kt`, "is no test id").
- The person is "Ayesha Khan", the existing demo name already used in the accounts fixtures and tests. It is not new
  personal data.
- The one real-looking identifier is the barcode `7038010009457` (S4).
- Error bodies:
  - inventory and accounts use the shared shape (`status, error, code, message, fieldErrors, details, requestId,
    timestamp`). `requestId` is the synthetic `ex.<feature>.<file>`.
  - user-service's 422 (`roles/role-create/422-LOCATION_ROLE_STOCK_CODES.json`) uses its own shape with
    `path: "/api/rbac/roles"`, which is the public route, not an internal one. `details.codes` lists the refused codes
    the caller sent.
  - None has a class name, SQL, host or stack trace.
  - `items/list/403-MODULE_NOT_ENABLED.json` shows `details.modules` and `cause`. That is the shared refusal shape
    (`security/refusal/Refusals.kt:48`, per the report), shown to a member of that company. Not a new leak.
- Tax reference and starter sets carry public rate and schedule data only.

### 5. Tests and authorization

- `InventoryExamplesTest` runs the real inventory-service chain: security filter, area guard, step-up, error handler,
  controller, services, migrated DB.
  - The person's token is a real contract token signed in at LoA3 "now" (`InventoryExamplesTest.kt:48-49`). The real
    step-up check passes it for T1/T2.
  - What is faked is the **inputs** to the gates (`InventoryApiTestSupport`): user-service's effective permissions,
    org's modules and country, and the person's name. `README.md:159` lists these.
  - The keeper holds `ALL` (+`ITEM_IMPORT` for the import). The gates still evaluate those rights, and
    `MODULES.modulesOn = setOf("HRMS","PAYROLL")` drives the real area gate to the 403.
  - No rights check is skipped.
- `ItemLineExamplesTest` runs the real receivables harness (security, guard, step-up rig through `inventoryKit.send`).
  Only inventory-service's machine read is a fake (`FakeItemDirectory`, `README.md:160`). That fake is the input the
  rule under test reads, so nothing about rights is hidden.
- `RoleLocationExamplesTest` is a WebMvc slice.
  - The route rule `userAdminAuthorization.canCreateRole` is **stubbed to `true`**
    (`RoleLocationExamplesTest.kt:102`, `:106-111`). The stores are stubs.
  - The role service and its LOC-AUTHZ rule (`requireNoStockCodesOnLocationRole`) are real.
  - The fixture shows the 422 a caller who **may** create roles gets. It does not imply a rights refusal, so the stub
    hides no rights check the fixture shows.
  - The stub is stated in the test KDoc and in `README.md:161` ("the route rule allowed"). The coordinator accepted it
    (report, Open questions 3). Noted as S3.

## Findings

| ID | Severity | File:line | Problem | Fix | Test |
|---|---|---|---|---|---|
| S1 | LOW | `shared/contract-examples/src/testFixtures/kotlin/com/neovatus/contractexamples/ContractExamples.kt:34-50` | The new `area` constructor parameter goes into `docs/api/fixtures/app/$area` (read) and `build/contract-examples/$area` (write) unchecked. A literal `"../…"` in a caller would hit the read scan, but an area built in steps would not (D-62 puts that out of scope). The pin then vouches for reads it cannot see. | Add `init { require(Regex("^[a-z][a-z0-9-]*$").matches(area)) { "area: $area" } }` and re-pin the blob in `risk-check.sh:469`. | `InventoryExamplesIndexTest`: `assertFailsWith<IllegalArgumentException> { ContractExamples("../accounts") }` (old: no throw; new: throws). |
| S2 | LOW | `scripts/verify-test-floor.txt:188-189` | Only the inventory example classes are floor classes. The `item-lines/*` (5) and `roles/*` (1) fixtures are proved only by `accounts-service:ItemLineExamplesTest` and `user-service:RoleLocationExamplesTest`, and `InventoryExamplesIndexTest` skips class checks for cross-service rows (report, decision 3). A skipped or filtered run would leave those App fixtures unproved, with verify still green. | Add `:services:accounts-service class=com.neovatus.accounts.examples.ItemLineExamplesTest` and `:services:user-service class=com.neovatus.user.delivery.http.rbac.role.RoleLocationExamplesTest`. Optionally list them in `docs/risk-paths.txt`, as with the ACC-ITEM-CACHE floor classes (`risk-paths.txt:42-45`). | `scripts/risk-check-test.sh` (floor-format cases); verify's own floor check. |
| S3 | LOW (accepted) | `services/user-service/src/test/kotlin/com/neovatus/user/delivery/http/rbac/role/RoleLocationExamplesTest.kt:102,106-111` | The route rule `canCreateRole` is stubbed to `true`, so the fixture never shows that only role admins reach this 422. It hides no check the fixture implies, and it is documented (`README.md:161`). | None now. When user-service gets a role-write rig, move this example to a Boot test with the real `userAdminAuthorization` (report, Open questions 3). | n/a |
| S4 | LOW | `docs/api/fixtures/app/inventory/items/create/201-success.json:28` (also `request.json:15`, `request-without-name.json:14`, `list/200-success.json:29`, `read/200-success.json:28`; `InventoryExamplesTest.kt:86`) | `7038010009457` is a valid GTIN-13 (check digit 7) under a GS1 Norway prefix (`703…`). It probably names a real company's product and is shipped into the App as demo data. This is not personal data or a secret (company prefix ownership not verified). | Use a restricted-circulation GTIN (prefix `20`–`29`, valid check digit) in the test and the 5 files. Regenerate them with the kit. | Existing `InventoryExamplesTest.items` (the files are compared exactly). |
| N1 | note | `architecture-tests/build.gradle.kts:88-95` vs `:56-86` | `:shared:contract-examples` is in `modulesWithTestFixtures` but not `modulesWithTests`. The `dependsOn testFixturesClasses` and the class scan loop only over `modulesWithTests`, so the entry only satisfies `ArchitectureTestsModuleListTest`. The kit has no `@Test` methods, so nothing is missed today. | None needed. If the kit ever gains test-shaped helpers, add it to `modulesWithTests` too. | n/a |
| N2 | note | `ContractExamples.kt:437,464` | The `INSTANT` offset form and `OPAQUE` cursors now apply to every area. Both apply only to fields never compared by value (check 2). | None. | n/a |

## Not checked by this seat

- Correctness of each fixture against the API contract `docs/api/inventory.md` §15. The correctness seat checks it.
- I did not rerun any test. The builder's runs in the report are taken as stated:
  - inventory-service whole: 382/0 failed
  - accounts-service whole: 4236/0 failed
  - architecture-tests: 238/0 failed
  - risk-check-test: 171/171 passed

## Re-check (head `3eeb7b965`, fix round 1: `f06d3dd29`, `be2e54e92`, `82c64637b`, `3eeb7b965`)

### Verdict: **MERGE**

Read-only again: `git fetch`, `git diff c470b157a origin/inv/inv-1-app-prep`, `git show`. No Gradle. I take the builder's
fix-round runs as stated in the report.

| ID | Status | Evidence |
|---|---|---|
| S1 | **Closed** | **Check:** `ContractExamples.kt` adds `init { require(AREA.matches(area)) }`, with `AREA = Regex("[a-z0-9-]+")`. Kotlin `matches` is a whole-string match, so any `/`, `\`, `.`, upper case or empty area is refused before `root`/`out` are built (both are lazy). **Test:** `InventoryExamplesIndexTest.anAreaThatIsNoPlainNameIsRefused` refuses `inventory/items`, `inventory/x`, `Inventory`, `""`, `inventory\x`, `a b`, `inventory.` and accepts `starter-sets-2`. **Re-pin:** made in the same commit `f06d3dd29` (`scripts/risk-check.sh:469` → `f5e25bf7…`). `git rev-parse origin/inv/inv-1-app-prep:<kit>` = `f5e25bf7d1174fd3e255cdc99f7e4de01579b9c6`, so **the hash matches head**. `risk-check.sh` diff: that one line only. |
| S2 | **Closed** | `scripts/verify-test-floor.txt` +3 lines (1 comment + `:services:accounts-service class=com.neovatus.accounts.examples.ItemLineExamplesTest` + `:services:user-service class=com.neovatus.user.delivery.http.rbac.role.RoleLocationExamplesTest`). Nothing removed. |
| S3 | Accepted (unchanged) | — |
| S4 | **Closed** | The barcode is now `2000010001231`: prefix `20`, the GS1 in-house range, and check digit 1 is valid. It is in the test (`InventoryExamplesTest.kt:88`) and 5 fixtures. The old `7038010009457` is left only in the report's history text. |
| Addition 1 | OK | `docs/risk-paths.txt` +4 lines (2 comment lines + the 2 test paths), 0 removed. |
| Addition 2 | OK, no weakening | Commit `be2e54e92` removed the literal `"../accounts"`, `"/tmp"` and `"../accounts-service:…"` cases from `InventoryExamplesIndexTest`, so the file has no read-scan hit and needs no pin. `READ_SCAN_ERE`, `ROOT_FOLDERS` and every other KNOWN_FILES row are unchanged. `.` and `/` are still refused by the regex, and the `inventory.` and `inventory/x` cases test that. A literal `..` case can't be added without becoming a scan hit, so its absence is accepted. |
| New kit read (`crossServiceTestExists`) | OK | It walks up from `root` with `parentFile` and reads `services/<svc>/src/test/kotlin/**/<Class>.kt`. The `full` kind stays honest, because `src/**` is never light, so it is FULL when changed. `service`, `cls` and `method` are fixed to `[a-z0-9-]` / `[A-Za-z0-9_]` by `CROSS_SERVICE_TEST` (whole match) before they go into a path or a regex, so neither path traversal nor regex injection is possible. |
| New NO fixtures | OK | `reference/tax-reference/200-nordic.json`: Norwegian VAT class names (`en`/`nb`) only, with empty excise codes and sale types. The `items/*-nordic` files now show `OTHER_COMPANY` (a test id). A grep for tokens, secrets, hosts, `@`, exceptions and passwords over every changed fixture line finds nothing. No personal or real data. |

No new findings.
