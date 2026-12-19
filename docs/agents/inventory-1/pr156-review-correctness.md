# PR #156 review: correctness seat

PR: NeoERP-BackEnd #156 `inv/inv-1-app-prep`, head `c470b157a`, base develop `3fb8512d2` (merge-base = base).
Seat: correctness, read-only (`git diff origin/develop...origin/inv/inv-1-app-prep`, `git show`). No checkout, no Gradle.
Sources: `docs/agents/inventory/inv-1-app-prep-report.md`, `docs/agents/inventory/inv-1-define.md:72` and §5 (`:651-666`),
`docs/api/inventory.md` §15 (`:840-850`).

## Verdict: **FIX**

One MEDIUM: the Norwegian item form cannot be fed from the fixtures. No fixture shows the tax reference of a NO
company, and the `null` `defaultSaleType` that every NO tax class has never appears (ADR-027 "Nullable is published").
The kit move, the realness of the files, the refusal codes and "no main change" all check out. The LOWs can ride along
in the same fix round.

## Findings

| ID | Sev | File:line | Problem | Fix | Test |
|---|---|---|---|---|---|
| M1 | MEDIUM | `InventoryExamplesTest.kt:129-139`, `:268-276`; `reference/index.json` `nullable`; `reference/tax-reference/200-success.json:2` (`"PK"`) | Only the PK tax reference is published (plus the no-country empty answer). NO tax classes differ in content and shape: the codes are `STANDARD/FOOD/LOW/ZERO/EXEMPT`, `nameLocal` carries `nb`, and `default_sale_type` is empty (`shared/reference-pack/.../NO/2026.6/tax-classes.csv:2-6`). That field is nullable (`TaxReferenceTypes.kt:47` `defaultSaleType: String?`) and is written as-is (`ItemReferenceController.kt:38`). The App prefills the sale type from `defaultSaleType` (Define `:73`, L7) and needs the NO tax-class picker for `create/request-nordic.json`. Right now `taxClasses[].defaultSaleType: null` is in no file and not in the index `nullable`, so the set check cannot catch it. | Add a `referenceNorway` chain (`company("NO")`) → `reference/tax-reference/200-nordic.json`. Add `{endpoint: tax-reference, field: taxClasses[].defaultSaleType}` to `reference/index.json` `nullable`. | The new chain fails on any change. `InventoryExamplesIndexTest.theFeaturesAreOneCompleteSet` then proves the explicit `null` (`ContractExamples.kt:94-128` nullable check). |
| L1 | LOW | `items/create/201-success.json:4`, `201-chisel.json`, `201-pakistan.json`, `201-nordic.json` (all `"number" : "00001"`); `items/index.json` rows | The six item chains each run in their own company but publish as the one `companyId` `…0c0001`. Four different items are number `00001`, three are "Claw hammer", and both PK and NO `countryFields` items sit in one company whose tax reference is PK. A mock data source that merges the files into one company store shows duplicate numbers and mixed countries. This is not a server fault: every file is real. | In `docs/api/fixtures/app/README.md`, state that the files of one `test` (index row) form one consistent state and that states are not merged across chains. Optionally run `items`/`itemChanges` in one company so the numbers run on. | None (doc). If the chains are merged, use the existing chain tests. |
| L2 | LOW | `ContractExamples.kt:106` (`filter { ':' !in it }`); `InventoryExamplesIndexTest.kt:9-11`; `scripts/verify-test-floor.txt:188-189` | The rows `accounts-service:ItemLineExamplesTest.invoiceLines` and `user-service:RoleLocationExamplesTest.locationRole` are "checked by that service", but no test checks that those classes exist. They are also not floor class lines. If either test is renamed or dropped, `item-lines/*` and `roles/*` go unproven with nothing red. | Add `:services:accounts-service class=com.neovatus.accounts.examples.ItemLineExamplesTest` and `:services:user-service class=com.neovatus.user.delivery.http.rbac.role.RoleLocationExamplesTest` to `verify-test-floor.txt`. | `scripts/risk-check-test.sh` / `verify.sh` floor check. |
| L3 | LOW | `InventoryExamplesTest.kt:86`; `items/create/request.json:15`, `201-success.json:28`, `read/200-success.json:28`, `list/200-success.json:29`, `create/request-without-name.json:14` | The barcode `7038010009457` is a valid GTIN-13 in the Norwegian GS1 range (`703…`) and may be a real trade product's number, published here on a "Claw hammer". It is not personal data or a secret, but fixtures should not carry real-looking identifiers. The validator only checks the check digit (`ItemService.kt:347`). | Use a restricted-circulation GTIN (prefix `20`–`29`) with a valid check digit, and regenerate the 5 files. | `InventoryExamplesTest.items`. |
| L4 | LOW | `docs/api/fixtures/app/README.md:55`, `:64-68`; `RoleLocationExamplesTest.kt:116-120`; `InventoryExamplesTest.kt:315` | The README's "Not compared" list leaves out user-service's error-body `timestamp`, which is a volatile field in `RoleLocationExamplesTest`. "One millisecond per read" describes accounts' clock, but inventory's is `Clock.fixed` (no tick). | Add the user-service `timestamp` bullet and qualify the clock sentence per service. | None (doc). |

## 1. Kit move: behaviour-identical (with two deliberate widenings)

- **Accounts fixtures unchanged:** `git diff --name-only origin/develop...HEAD -- docs/api/fixtures/app/accounts` is empty
  (0 files). The only non-inventory fixture change is `docs/api/fixtures/app/README.md`.
- **The move:** git detects a rename, R064, from accounts' `support/examples/ContractExamples.kt` to
  `shared/contract-examples/src/testFixtures/.../ContractExamples.kt`. Companion state became instance state
  (`ContractExamples.kt:34-38`, `root` at `:40-48`, keyed by `area`). `Chain` became `inner`. The step-up send became a
  parameter (`:37`, used at `:261`). Accounts passes `AccountsStepUpRig.answer(..., noTrace = false)` in
  `AccountsExamples.kt:12`, the same call as the old kit at `:142`.
- **Accounts' volatile field:** `approval.policy.effectiveAt` moved from the old companion `VOLATILE` (`:316`) to
  `AccountsExamples.kt:17`. `account()`/`otherAccount()` moved to `AccountsExamples`.
- **Kept unchanged:** the fixed clock value `ERROR_TIMESTAMP` (`:430`), one-to-one id renaming (`bind`, `:357`),
  `nextCursor` handling (`:437`), the index-row check and the not-compared-row check in `finish()` (`:276-279`), and
  writing mismatches under `build/` (now `build/contract-examples/<area>/`).
- **Accounts test edits:** the 11 accounts example tests change imports and `Chain(` → `AccountsExamples.chain(` only
  (e.g. `JournalsExamplesTest.kt:43`, `:243`, `:277`). `ContractExamplesIndexTest` only switches to `AccountsExamples.kit`.
- **Widening 1:** `INSTANT` (`:464`) now also accepts an offset (old `:358` accepted `Z` only). It is only used for the
  error `timestamp` and volatile fields, so accounts' check is slightly laxer, which is acceptable. It is documented in the
  README (`:64`).
- **Widening 2:** user-service gains cursor handling. Its old copy had no `OPAQUE`/`cursor()` (diff of the two develop
  copies). This is harmless: no user-service file has `nextCursor`.
- **user-service:** its copy is deleted. No user-service source still references `com.neovatus.user.support.ContractExamples`
  (grep over `services/**`). `DecideRolesExamplesTest` uses `ContractExamples("accounts")` with the same `ROLES`/`PERSONS`.
  Its old `VOLATILE` entry is not needed by decide-roles (the report says it passes, 2/2).
- **Risk pins:** the two old `KNOWN_FILES` pins were removed. The new pin `f304d38a2…` equals the blob of the shared file.

## 2. Fixtures are real

- **Inventory:** every file is the answer of the real `@SpringBootTest` stack through `ItemTestSupport`
  (`InventoryExamplesTest.kt:39`, `:60-72`). The service clock is a `@Primary` fixed `Clock`
  (`InventoryExamplesTest.kt:311-316`), and `createdAt`/`updatedAt` show `2026-10-06T09:00:00Z`.
- **Fake reset:** the fakes are reset after each test (`ItemTestSupport.kt:19-28`), so the `MODULES.modulesOn` change at
  `InventoryExamplesTest.kt:99` does not leak.
- **Shape changes fail:** comparison is exact JSON (`ContractExamples.kt` `match`). Missing or extra keys fail, and so does
  an index row that was not compared (`finish`).
- **Multipart:** `import-stage` is uploaded as multipart and verified through the same `verify` (`:279-308`).
- **Refusals from other services:** item-lines run over `ReceivablesApiHarness` with the real `ItemLineCheck`
  (`ItemLineExamplesTest.kt:24-46`). The role refusal runs the real `RoleService` in a WebMvc slice
  (`RoleLocationExamplesTest.kt:48-103`). Its stub stores are listed in the README inputs table.
- **No hand-written answers or secrets:** every id is `5e1f0000-…` (`setProblems`). The only person is the shared persona
  "Ayesha Khan". There are no e-mails, tokens or phone numbers. The only identifier concern is L3.

## 3. Coverage for the Items screens

- **Endpoints:** every App-facing inventory endpoint is published, except `GET /settings`, which `inventory.md` §15
  defers to INV-2. Covered:
  - items: list, read, pick, create, update, deactivate, reactivate;
  - `countryFields` for PK (`201-pakistan`, `read/200-pakistan`) and NO;
  - `nextCursor` pages for items (`list/200-page-1/2`) and categories;
  - categories, including move = `PUT /categories/{id}` with `parentId` (`move/200-success`, `422-CATEGORY_CYCLE`);
  - category-slot-roles, units, tax-reference;
  - import stage, read, confirm and discard;
  - starter sets list and apply.
- **Refusal codes, each checked against the code that throws it:**

| Code | Thrown at | Fixture |
|---|---|---|
| `INVENTORY_UNAVAILABLE` 503 | accounts `ItemLineCheck.kt:69` | `item-lines/invoice-create/503-…` |
| `DIMENSION_INVALID` 422 with `problem: ITEM_INVALID`, `reason` `UNKNOWN`/`STOCK_ITEM`/`INACTIVE`/`BLOCKED` | `ItemLineCheck.kt:118-141`, constants `:162-166`, body `:150-158` | `422-DIMENSION_INVALID-{UNKNOWN,STOCK_ITEM,INACTIVE,BLOCKED}.json` |
| `MODULE_NOT_ENABLED` 403 with `moduleCode: ITEMS`, `cause: OFF_FOR_COMPANY` | shared `Refusals.kt:133-144` (area), area `InventoryPermissions.ITEMS_AREA` | `items/list/403-MODULE_NOT_ENABLED.json` |
| `LOCATION_ROLE_STOCK_CODES` 422 with `details.codes` | `RoleService.kt:957`, `RoleRuleException.kt:218-225` (also `AccessGrantRules.kt:436`, same body) | `roles/role-create/422-…` |

- **Missing or wrong for the App:**
  - M1: the NO tax reference.
  - L1: the merged-state hazard.
- **Notes for the App (no BE change):**
  - user-service's error body has another shape: `path`, no `requestId`/`fieldErrors`, and
    `error: "Unprocessable Content"`.
  - The STOCK/INACTIVE/BLOCKED/503 item-line rows have no request file. The body is the UNKNOWN one with another `itemId`.
  - There is no `list?importId=` example. The App filters a copy if it shows "items from this import".
  - There is no `401 STEP_UP_REQUIRED` example in any area. It is the same as today's accounts handling.

## 4. No main code or behaviour change

- **No main code:** no path under `src/main`, no `.sql`, no resources (`git diff --name-only` grep is empty).
- **`settings.gradle.kts:45-47`** includes `:shared:contract-examples`. Its build file (`shared/contract-examples/build.gradle.kts`)
  is `java-test-fixtures` only, with the same Kotlin, toolchain and Boot BOM (4.0.2) as the other shared modules.
  Services take it as `testImplementation(testFixtures(...))` only (accounts `:85-87`, inventory `:66-68`, user `:40-42`).
- **`architecture-tests/build.gradle.kts:94`** adds it to `modulesWithTestFixtures`. It is rightly not in
  `modulesWithTests`, because it has no `src/test` (`ArchitectureTestsModuleListTest.kt:25-33`).
- **Test floor:** `:shared:contract-examples min_tests=0`, and the two inventory example classes must run
  (`verify-test-floor.txt:42`, `:188-189`). No floor was lowered. For the cross-service classes, see L2.
- **Runs (as reported, not re-run here):**
  - accounts whole: 4236 tests, 0 failed;
  - inventory whole: 382 tests, 0 failed;
  - architecture-tests: 238 tests, 0 failed;
  - `risk-check-test.sh`: 171/171.

## Re-check (head `3eeb7b965`, 4 commits on `c470b157a`)

### Verdict: **MERGE**

Read-only: `git diff c470b157a origin/inv/inv-1-app-prep`. I did not run Gradle; the runs are from the report's fix-round
rows (`inv-1-app-prep-report.md:97-100`).

| ID | Status | Evidence |
|---|---|---|
| M1 | Fixed | `reference/tax-reference/200-nordic.json` has `countryCode: "NO"`, the codes STANDARD/FOOD/LOW/ZERO/EXEMPT, `nb` names and `defaultSaleType: null` on every class (it matches `NO/2026.6/tax-classes.csv`). `InventoryExamplesTest.kt:198-204` makes a NO company shown as `OTHER_COMPANY` (`…0c0002`), proves the reference in its own chain (`:201`) and moves the Nordic item there (`:204`). `reference/index.json` adds `otherCompanyId`, the row, and the `nullable` row `taxClasses[].defaultSaleType`. `items/index.json` adds `otherCompanyId`, and the two `nordicItem` rows now use `…0c0002`. `setProblems` checks that `otherCompanyId` is `OTHER_COMPANY`. |
| L1 | Fixed | `docs/api/fixtures/app/README.md` adds the "One test, one state" paragraph: each test is a fresh company, numbers restart, do not merge across tests. It also says the Norwegian state is the other company. |
| L2 | Fixed | The two classes are floor class lines (`scripts/verify-test-floor.txt:191-192`). In `ContractExamples.kt`, `setProblems` (`:120`) now reports a `<service>:<Class>.<method>` row whose class or method is missing. `crossServiceTestExists` (`:137-147`) walks five parents from `docs/api/fixtures/app/<area>` up to the repo and looks under `services/<service>/src/test/kotlin`. It is wired into `InventoryExamplesIndexTest.theFeaturesAreOneCompleteSet`, so a rename or drop turns that test red. `aCrossServiceTestMustExist` proves both the positive and the negative cases. |
| L3 | Fixed | The barcode is `2000010001231` (`InventoryExamplesTest.kt:88`; 5 files regenerated). Its check digit is valid: weighted sum 19, so the check digit is 1. The prefix `20` is GS1 restricted circulation. No `7038010` is left in `docs/` or `services/`. |
| L4 | Fixed | In the README, the clock sentence is now per service (accounts' clock ticks 1 ms; inventory's is `Clock.fixed`), and the "Not compared" list gains user-service's error-body `timestamp`. |

### The builder's two additions

- **Risk paths:** `docs/risk-paths.txt:48-49` adds `ItemLineExamplesTest.kt` and `RoleLocationExamplesTest.kt`, which
  `risk-check-test.sh` `floor_classes_are_risk_paths` requires of floor classes. This is consistent with the floor lines.
- **`../` test strings replaced:** `be2e54e92` swaps the `../accounts-service:…` / `../accounts` / `/tmp` cases for
  `Accounts-Service:…`, `inventory/x`, `a b` and `inventory.`, to keep the scope read-scan clear.
  - No coverage is lost. `AREA = [a-z0-9-]+` (`ContractExamples.kt:486`, enforced at `:42`) and `CROSS_SERVICE_TEST`
    (`:489`) still refuse `.` and `/`, which the new cases exercise.

### Regression check

- **Still clean:** there is still no `src/main` change and no accounts fixture change. The `KNOWN_FILES` pin `f5e25bf7…`
  equals the new blob.
- **Areas still valid:** the existing areas `accounts` and `inventory` match `AREA`.
- **Accounts unaffected:** accounts' `ContractExamplesIndexTest` does not call `setProblems`.
- **New S1 guard:** a security-seat item; it fails only on a bad area name. No regression found.
