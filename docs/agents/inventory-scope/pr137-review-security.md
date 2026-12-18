# PR #137 (INV-1.1: item categories, Items codes, Inventory Manager, first ITEMS-area endpoints): security and rights seat

**Verdict: FIX.** Two MEDIUM findings, both small. Neither one opens a hole today:

- **MEDIUM-1.** The category audit keeps no values, only ids and changed field names. The house rule for comparable
  master data (hr-department, hr-position, payroll-pay-group) keeps before and after values. With the producer event
  moved to INV-1.3, nothing in INV-1.1 records what a category was before a change.
- **MEDIUM-2.** The second facet path, `PUT` that turns a category STOCK, has no test. Neither the "INVENTORY off" case
  nor the "org down" case is tested, so M4 is only half pinned for 1.1.

The area, the rights and the tenancy work are sound:

- **Area.** The six handlers each name `ITEMS`, use only `*MODULE`, and their `anyOf` codes are all on the area list.
  The allow-list has exactly 6 + 1 entries.
- **Facet.** A Finance-only company can keep categories, but STOCK needs INVENTORY through a fresh (`read = false`)
  facet that runs before any transaction.
- **Bodies.** Bodies are closed maps, so no role slot, valuation method or `companyId` gets in.
- **Seeds.** No ITEMS or INVENTORY code is on a LOCATION-, BRANCH- or SELF-fit role. Inventory Manager and Auditor both
  fit COMPANY.
- **Tenancy.** `item_categories` has RLS with FORCE, `neoerp_required_company()` and no DELETE grant, and the start-up
  check knows it. A cross-company id answers exactly like an unknown id. A parent from another company is refused like
  an unknown parent.
- **Pins.** No pin, risk path or risk-check rule changed.

Reviewed: `git diff origin/develop...23c02f88b` (PR head, `inv/inv-1`, 41 files). I also read:

- Define `inv-1-define.md` (Changes at build, §3 INV-1.1, §4, C12/C13, D1–D12);
- the old-Mac verdict `verdict-oldmac-inv-1.md` M4–M6;
- the builder report `inv-1-1-report.md`;
- the shared `Endpoints.kt` (area semantics), `ServiceAuthorization.kt:84-128` (area checked with
  `read = isRead(method)`, so writes are fresh), `EntitlementGate.kt` (`check`), `EntitlementCatalog.kt:229-253` (ITEMS
  codes), `LocationStockRule.kt`, `RoleService.kt:593` (a copy fits where its standard fits) and V26/V27 (Auditor fits
  COMPANY).

Read only, no Gradle. `inv/` means `services/inventory-service/src/main/kotlin/com/neovatus/inventory/`. Line numbers
are at `23c02f88b`.

## Findings

### MEDIUM-1: the category audit stores no values, so INV-1.1 keeps no record of what a category was before a change

- **Where:**
  - `inv/application/service/category/ItemCategoryService.kt:106`: UPDATE payload `{categoryId, changedFields}`.
  - `:181`: CREATE payload `{categoryId}`.
  - `:125` and `:145`: DEACTIVATE and REACTIVATE payload `{categoryId}`.
  - `inv/domain/model/category/ItemCategory.kt:52` ("the audit names fields, never values").
  - `docs/security/audit-catalogue.md` §2.4 inventory rows ("payloads carry ids and field names only, never a value").
- **Scenario:**
  1. An Inventory Manager renames code `RAW` to `RAW-OLD`.
  2. They move it under another parent and change its default type from STOCK to NON_STOCK. That also clears the
     server-set `defaultValuationMethod`, which `changedFields` does not even list.
  3. The audit shows only `["code","parentId","defaultItemType"]`. Nobody can tell from the trail what the code, parent
     or type was, or who set `RAW` in the first place: the CREATE row has no code.
  4. The `inventory.category.changed` event would have carried values, but it moved to INV-1.3, which backfills only
     the current state.
  5. From INV-1.2 the category drives item defaults and posting-role slots, so its history is evidence for later
     postings.
- **Why it is a security point:** category values are not sensitive (no person data, no amount; §4.3), so nothing
  argues for suppressing them. The trail exists to reconstruct who changed what. Comparable master data keeps values:
  - `audit-catalogue.md:142-143`: hr-department and hr-position, "before and after on UPDATE" of code, parent and
    defaults;
  - `:173`: payroll-pay-group, before/after.

  This pattern would also be the template INV-1.2 copies for items. M6 there needs values.
- **Fix:**
  - CREATE: the after values (`code`, `name`, `parentId`, `defaultItemType`, `defaultValuationMethod`).
  - UPDATE: before and after of each changed field, with `defaultValuationMethod` added to the changed set when it
    moves.
  - DEACTIVATE/REACTIVATE: `code` and status before/after.
  - Update the audit-catalogue rows.
  - Red→green tests:
    - `anUpdateAuditsTheBeforeAndAfterValues` (code and parent);
    - `aTypeChangeAuditsTheValuationMethodItClears`.
  - The outbox key guard is unaffected: no sensitive key names.

### MEDIUM-2: the update path that makes a category STOCK has no fail-closed test (M4 half pinned)

- **Where:**
  - `inv/application/service/category/ItemCategoryService.kt:81-82`: `becomesStock`, then `stockMethod(scope)` before
    the transaction.
  - Tests: `ItemCategoryApiTest.kt:73-91` cover the create path only (`aStockDefaultTypeWithInventoryOffIsRefused`,
    `aStockDefaultTypeWithOrgDownIsUnavailable`).
  - No test sends `PUT …/{id}` with `defaultItemType: STOCK`.
- **Scenario:** a later refactor moves the facet into the create path only, or puts it after the `before.defaultItemType`
  shortcut. Then:
  - a Finance-only company's Owner could PUT a NON_STOCK category to STOCK;
  - the category gets a stock default (and, once INVENTORY is turned on, the valuation method) without INVENTORY;
  - an org outage could let the change through.

  Every test stays green. The verdict's M4 named "STOCK type change" with org down as untested. Category type change is
  the INV-1.1 instance of it.
- **Fix:** two tests on the existing harness, with no code change:
  - `aChangeToStockWithInventoryOffIsRefused`: a Finance-only company, PUT with STOCK → 403 `MODULE_NOT_ENABLED`,
    `moduleCode` INVENTORY, version unchanged;
  - `aChangeToStockWithOrgDownIsUnavailable`: `Entitlements.answersLeft = 1` → 503 `ORG_UNAVAILABLE`, row unchanged.

  Old FAIL is shown by deleting the `stockMethod` call in a scratch copy. Use a tests-only red commit, never a stash.

### LOW-1: `read = false` on the facet is not pinned by any test

- **Where:**
  - `inv/configuration/security/InventoryModuleConfig.kt:19` (correct today).
  - The test fake `InventoryApiTestSupport.kt:116-130` (`Entitlements.effective`) ignores `read`.
- **Scenario:** a change to `read = true` would let the bounded-stale cache answer a STOCK write shortly after INVENTORY
  is switched off. Org-down tests would not notice it if a stale answer is cached. M4 asked for `read = false` on every
  write facet.
- **Fix:** make the fake record the `read` flag per call. In `aStockDefaultTypeWithInventoryOnIs…`, assert that every
  call was `read = false`. Or add a unit test on `InventoryModuleConfig` with a recording `EntitlementSource`.

### LOW-2: an existing STOCK category stays writable and reactivatable with INVENTORY off; the rule is not written down

- **Where:**
  - `ItemCategoryService.kt:81`: the facet runs only on the change to STOCK.
  - `:129-147`: reactivate has no facet.
- **Scenario:**
  1. A company had INVENTORY and made a STOCK category.
  2. INVENTORY is switched off (Finance only).
  3. The Owner can still rename, move or reactivate that STOCK category.
- **Risk:** no stock right is reached. It is master data, the gateReads pattern ("records made while on stay usable"),
  and items can't use it until INV-1.2. However, Define §4.1 says "STOCK category default type → require … on every
  write", which reads wider than the code.
- **Fix:** pick one behaviour and pin it with a test:
  - record "transition only" in Define §4.1 and the contract §18; or
  - check the facet on every write whose resulting type is STOCK, reactivate included.

  Decide before INV-1.2, where an item inherits the type.

### LOW-3: area-missing and org-down 503s are typed for one route only

- **Where:** `ItemCategoryApiTest.kt:64-71` (`GET` list only). The library applies the area check uniformly
  (`ServiceAuthorization.kt:117-120`), so the code is right.
- **Gap:** the brief and M4 ask for a 503 on every new path. A per-handler override (for example `moduleCheck = false`
  on a new handler) is caught by start-up for area handlers. A route sweep would still pin it.
- **Fix:** add a sweep like `everyCategoryRouteRefusesAnotherCompanysId`. It sets `MODULES.areasMissing += "ITEMS"`
  (and `answersLeft = 0`), sends the six routes, and expects six 503 `ORG_UNAVAILABLE` with no row change.

### INFO

- **I1. Area widening: none found.**
  - The ITEMS endpoints are the six category handlers. Their `anyOf` codes are `ITEM.READ` and
    `CATEGORY.CREATE/UPDATE/DEACTIVATE`, all in `EntitlementCatalog.kt:245-252`.
  - `features` is `*MODULE` only (`InventoryEndpoint.kt:29-38`).
  - The allow-list (`AreaEndpointAllowListArchitectureTest.kt`) names exactly the six handlers plus the alias.
  - No settings, stock, approval or feature endpoint names the area.
  - A Finance-only company reaches category master data only. STOCK is refused (403 `INVENTORY`) and the valuation
    method is never written by a person (C12).
- **I2. Category reads show `defaultValuationMethod` to `ITEM.READ` holders.** A custom role with `ITEM.READ` but not
  `SETTINGS.READ` learns the company's method (FIFO/MOVING_AVERAGE) from any STOCK category. This is low sensitivity and
  every standard `ITEM.READ` holder also has `SETTINGS.READ`. Note it in the Items spec; no change needed.
- **I3. Manage codes stay owner-only.**
  - `CATEGORY.*` go to Owner and Inventory Manager only (V68 `:93-95`). `ITEM.READ` goes to Owner, Inventory Manager,
    Finance Manager, Accountant and Auditor.
  - SUPER_ADMIN and all other roles hold none: V68 `:100-105` deletes extras on standard roles.
  - Copies follow only when unedited, and a copy fits where its standard fits (`RoleService.kt:593`).
  - Auditor and Inventory Manager fit COMPANY.
  - The head guard `InventoryItemsCodesMigrationTest` "no location, branch or self role holds an Items or Inventory
    code" and `LocationStockRule` (ITEMS and INVENTORY prefixes) hold.
- **I4. Tenancy.**
  - V2 `:47-60`: ENABLE + FORCE, `company_isolation` on `neoerp_required_company()`, `owner_migration`, and SELECT,
    INSERT and UPDATE only. The afterMigrate callback re-grants exactly those.
  - `InventoryRlsPolicies.kt:41-93` lists the table for the start-up check.
  - The composite FK `(company_id, parent_id)` stops cross-company parents at the database too.
  - The unique code index is per company, so `CATEGORY_CODE_TAKEN` speaks only of the caller's company.
  - A bad UUID in the path gives the same 404 as an unknown id.
  - Idempotency keys and locks include `companyId` and the subject.
  - The cleanup job is a named system job on its own table only.
  - A company the caller has no membership in gives 403 `PERMISSION_DENIED` on all six routes, per convention.
- **I5. Step-up.** I agree with "not critical" for the four category writes (`InventoryNotCritical.kt`). They carry no
  amount, tax class or posting role in 1.1. `defaultValuationMethod` is copied from the company setting, not chosen.
  INV-1.2's money-field and accounts rows are still to come.
- **I6. Account-role slots are not writable in 1.1.**
  - V2 has no slot columns.
  - `FIELDS` excludes them, and create and PUT share the closed-map check (`ItemCategoryController.kt:83, 95, 126-132,
    187`).
  - There is no `/accounts` route and no `CATEGORY_ACCOUNTS.UPDATE` seed.
  - So M5's starter-set bypass cannot happen yet.
- **I7. Deviations.**
  - Moving the producer to INV-1.3 leaves no unaudited write path. Each of the four writes appends its audit row in
    the same transaction as the change (`:106`, `:125`, `:145`, `:181`). A no-change PUT writes nothing.
  - Idempotency-key rows are unaudited, as in payroll.
  - The test-floor revert touches no rule: `scripts/verify-test-floor.txt` is not in the diff.
- **I8. Pins.**
  - The diff touches no `scripts/` file and not `docs/risk-paths.txt`.
  - None of the 201 `KNOWN_FILES` paths is among the 41 changed files, so no re-pin is needed.
  - The new paths are covered by the `services/inventory-service/**`, `services/**/migration/**` and
    `configuration/security/**` globs.
  - I ran both scripts at the head:
    - `scripts/risk-check-test.sh`: **all 171 cases passed**;
    - `scripts/risk-check.sh <merge-base>..23c02f88b` exits 0 and lists the changed paths as risk paths (FULL, two
      seats).
  - No rule is weakened.
