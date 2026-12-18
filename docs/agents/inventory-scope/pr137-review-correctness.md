# PR #137 (INV-1.1: categories, codes, Inventory Manager, first ITEMS area endpoints): correctness seat

**Verdict: FIX.** There are two MEDIUMs. Both are small and both fit in this branch.

- **MEDIUM-1:** V68 seeds the Inventory Manager without the baseline Org reads that every role carries. A person who
  holds only this role cannot read their own company, branches or warehouses.
- **MEDIUM-2:** the Define body still gives the producer tables, the event, the replay audit and red tests 14–15 to
  INV-1.1. INV-1.3's own section does not list them, and the inventory migration plan (V2/V3/V4) leaves INV-1.3
  without a number.

The code is otherwise correct:
- The tree is locked per company, and the cycle and depth arithmetic is right.
- The version check gives 409.
- RLS is ENABLE + FORCE, with exact grants re-granted by the afterMigrate callback.
- The facet is fresh and fails closed.
- The handlers recount to 6, which with the `area` alias gives 7 allow-list entries.
- The pending list shrinks correctly.

There are 6 LOWs.

Read only, no Gradle. BE head `23c02f88b` (`inv/inv-1`, PR #137) against `origin/develop` `7298cf7de`
(`git diff origin/develop...23c02f88b`, 41 files). Sources:
- `docs/agents/inventory/inv-1-define.md` §3 INV-1.1, §3 INV-1.3, §4, §7 and "Changes at build";
- WS `docs/agents/inventory/verdict-oldmac-inv-1.md` "Re-check" (N1–N3);
- `docs/api/inventory.md` §5, §18;
- `docs/agents/inventory/inv-1-1-report.md`.

Short paths:
- `inv/` = `services/inventory-service/src/main/kotlin/com/neovatus/inventory/`
- `invT/` = `services/inventory-service/src/test/kotlin/com/neovatus/inventory/`
- `usr/` = `services/user-service/src/`

Every `file:line` is at the head.

## Checks

| # | Check | Result |
|---|---|---|
| 1 | Done rows | **(a) Finance-only company keeps categories:** OK, `invT/delivery/ItemCategoryApiTest.kt:48`. **(b) STOCK needs INVENTORY, `read = false`:** OK on create (`:74`, `:84`; `inv/configuration/security/InventoryModuleConfig.kt:19` calls `EntitlementGate.check(…, emptyList(), read = false)`, which goes past `if (read && !gateReads)` and reads org fresh). The update path has no test (LOW-1). **(c) Role slots refused:** OK, `:120`; PUT shares the closed `FIELDS` (`inv/delivery/http/category/ItemCategoryController.kt:95`, `:187`). **(d) Every new table walled and checked at start-up:** OK, V2 `:47-60`; `InventoryRlsPolicies.kt` `COMPANY_ONLY_TABLES` and `GRANTS`; afterMigrate `v2grants`; `InventoryRlsContractTest` covers the table through the kit. **(e) Producer tables and replay audit:** moved to INV-1.3 (see check 2). **(f) Seeds match the area both ways:** OK, `AreaCodesDatabaseTest` 22–24. **(g) Inventory Manager and Auditor seeded with their codes:** OK as far as the codes go (`InventoryItemsCodesMigrationTest:106`, `:133`), but MEDIUM-1. **(h) Allow-list:** exactly six handlers plus the alias (check 2). |
| 1b | Red tests 1–19 | **Met (one assertion each):** 1–7, 9–11; 8 renamed and stricter (whole body equal, `:150`); 12 and 13 through the RLS kit (`InventoryRlsContractTest.everyCompanyTableHoldsTheWallForTwoCompanies`; `item_categories` is in `COMPANY_ONLY_TABLES`, so an unbound read raises NE001); 16 as three tests (`:106`, `:133`, `:189`); 17 (`PENDING` = 5 codes); 18 (7 entries); 19 (counts 0 critical, 4 reviewed, `CriticalActionCoverageArchitectureTest.kt:152-155`). **Moved:** 14 and 15 to INV-1.3. The Define asked for a planted-handler proof of 19 on green; the report does not mention one (INFO-3). |
| 2a | Producer move to INV-1.3 | **Safe in code.** Nothing in inventory's main code writes or reads a producer table or `inventory.category.changed`. `InventoryRlsPolicies` keeps the consumer `EVENTS` only. No start-up check expects a producer. Contract §3 says "INV-1" without a slice, so it stays true. **Not fully recorded:** only the "Changes at build" row (`inv-1-define.md:47`) says it moved; the body still says otherwise (MEDIUM-2). |
| 2b | Handler recount | **6 handlers** (`ItemCategoryController.kt:43` list, `:70` get, `:77` create, `:89` update, `:100` deactivate, `:111` reactivate) **plus the alias** at `InventoryEndpoint.kt` (`@get:AliasFor(… attribute = "area")`, keyed to `#InventoryEndpoint` by `declarationOf`, which searches upwards) = **7**. This matches `AreaEndpointAllowListArchitectureTest.kt:36-45`. The old Mac's "five may be six" is now six. Per-handler `area` is the safer choice: a meta-annotation would be one entry for every user of it. |
| 2c | Test floor revert | **The floor is still a true lower bound, but it is loose.** `:services:inventory-service min_tests=65` against 110 run; the two class lines were dropped. Losing all 41 `ItemCategoryApiTest` cases would still pass (110 − 41 = 69 ≥ 65). The reason is real: the floor file is a gate file, and editing it makes the scope whole-suite. No follow-up row tracks the raise (LOW-4). |
| 3 | Categories | **Depth.** Create: `pathToRoot(parent).size + 1 > 6` (`ItemCategoryService.kt:159`; `pathToRoot` includes the parent, so its size is the parent's depth). Move: `path.size + subtreeHeight(id) > 6` (`:196`; the height counts the node as level 1, inactive children included). Both are correct. **Cycles.** `id in pathToRoot(newParent)` (`:195`), `parentId == id` (`:192`), and the DB CHECK `ck_item_categories_parent`. Walks are capped at 50 steps, so a damaged tree cannot loop. **Concurrency.** Every write takes `pg_advisory_xact_lock` per company inside its transaction (create through `InventoryIdempotency.run` → `tx.execute`), so the checks see a stable tree. **Deactivate/reactivate.** No active child under an inactive parent: deactivate refuses active children, reactivate and move need an active parent, and create refuses an inactive parent. **Version.** Checked under the lock (`:214`) and again in the `UPDATE … AND version = :expected` (`ItemCategoryJdbcAdapter.kt:154`), giving 409 `VERSION_CONFLICT`. A no-op still needs the right version and writes nothing. **Race.** The STOCK race between the pre-read and the lock is guarded (`:87`). **RLS.** OK. **Audit.** Names only, as Define §1 item 7 and `audit-catalogue.md` say; before/after values are required only for money fields (none in 1.1). See LOW-3. **Gaps:** move tests (LOW-2). |
| 4 | Codes and seeds | **Migration numbers free.** user V68 and inventory V2 checked over every `origin/*` ref: only `origin/inv/inv-1` has them. **Area tagging.** `module = entitlement_module = 'ITEMS'` (`usr/main/resources/db/migration/V68__inventory_items_categories.sql:31`). **J4 defaults.** `:91-95` match the Define table. ITEM.READ goes to Owner, IM, FM, Accountant and Auditor; CATEGORY.* to Owner and IM; SETTINGS.READ adds IM and Auditor. The DELETE at `:100-105` touches SETTINGS.READ, but V67's holders are a subset of V68's, so it is add-only (the test at `:139` covers this). **D11.** The role is a global standard role (`company_id IS NULL`, fits COMPANY, not locked, `:47-51`), so every company has it, as with V63's Payroll Approver. `AccessGrantRules.STANDARD_ORDER` gains it. **D4.** The Auditor holds exactly the two reads (`:133`). **#136 tests.** `PENDING` has 5 codes (9 − 4); 23 holds (V68 rows carry ITEMS); 24 is two-way for the seeded codes; 26 holds (CATEGORY.* only on COMPANY-fit roles). The plants now retag a seeded row with `ON CONFLICT … DO UPDATE` and are still rolled back, which is correct. **Gap:** MEDIUM-1. |
| 5 | Neighbours | **#135.** Merged in at `c1c276021`. There is no maker/approver compare. Persons are answered with `personIdOf` (`ItemCategoryController.kt:176`, `:179`). `UUID.fromString` parses record ids only (`:192`). The architecture run at the merged head includes #135's scans. **Old Mac's `released = false`.** #137 does not touch `EntitlementCatalog.kt` or any `KNOWN_FILES` pin; `cross-company-cases.txt` is a scope row, not a pin. That change does not overlap here; the overlap is with INV-1.2 (PICK) and J1. |
| 6 | Docs | Contract §18, README, db-design §8a, critical-actions, audit-catalogue §2.4 and standard-roles match the code, except LOW-5, LOW-6 and MEDIUM-2. |

## Findings

### MEDIUM-1: Inventory Manager is seeded without the baseline Org reads

**Where:**
- `usr/main/resources/db/migration/V68__inventory_items_categories.sql:47-51` creates the role.
- `:107-112` grants only the five Inventory codes.
- No statement grants `ORG.COMPANY.READ`, `ORG.BRANCH.READ` or `ORG.WAREHOUSE.READ`.

**The rule:**
- `docs/security/standard-roles.md:79-81`: "Baseline for every role: ORG.COMPANY.READ, ORG.BRANCH.READ and
  ORG.WAREHOUSE.READ".
- V27 (`V27__standard_role_defaults.sql:249-258`) and the last new standard role, V63's Payroll Approver
  (`V63__payroll_v2_permission_split_defaults.sql:262-268`), insert them as stored grants.
- The baseline is not added at runtime. `IamRoleCodes.BASELINE_PERMISSIONS` is used only on role writes and on copy
  comparison (`RoleService.kt:848-852`).
- So a person whose only role is Inventory Manager cannot read the company, branches or warehouses they work in.

**The test pins the gap:**
- `usr/test/kotlin/com/neovatus/user/infrastructure/persistence/InventoryItemsCodesMigrationTest.kt:106-108` asserts
  the role holds exactly `newCodes + settingsRead`.
- `codesOf` (`:242-243`) does not filter the baseline.

**Fix:**
1. In V68, add V63's block after the defaults and before "4) Versions", so version 1 holds the baseline as well:
   `INSERT INTO iam.role_permissions … p.code IN ('ORG.COMPANY.READ','ORG.BRANCH.READ','ORG.WAREHOUSE.READ') WHERE
   r.code = 'IAM.INVENTORY_MANAGER' AND r.company_id IS NULL ON CONFLICT DO NOTHING`.
2. Change the test to `(newCodes + settingsRead + orgReads)` (`orgReads` already exists at `:209`).
3. Add `the Inventory Manager holds the baseline Org reads`: it fails on the current head and passes after the fix.

V68 is not on `develop` and is not on any other branch, so edit it in place. If the shared test stack has applied it,
undo it locally (draft-migration rule).

### MEDIUM-2: the Define body still gives the producer work to INV-1.1, and INV-1.3 has no migration number

The "Changes at build" row (`docs/agents/inventory/inv-1-define.md:47`) moves the following to INV-1.3:
- the producer tables;
- `inventory.category.changed`;
- the producer start-up check (EV-RLS follow-up (a), producer part);
- the company-free replay audit (EV-RLS (b));
- red tests 14 and 15.

The body was not updated:
- **INV-1.1 section:** the title (`:215`), Holds (`:218-226`, `:240-241`), Done rows (`:255-256`: "producer tables
  match the template; replay audit company-free") and red tests 14–15 (`:274-275`) still put them in INV-1.1.
- **INV-1.3 section** (`:419-445`): Holds, Red tests and Targeted runs do not mention any of the following:
  - the producer migration and template;
  - `InventoryRlsTemplateDriftTest`;
  - `InventoryRuntimeRoleTest.aMissingProducerPolicyRefusesStartUp`;
  - `ProducerReplayAuditTest`;
  - the outbox write in each category and item transaction;
  - the category backfill.
- **"Common" (`:211`)** still says "from INV-1.1, the domain event in the same transaction".
- **Migration plan:** `:36`, F12 `:164`, `:203` and §4.3 `:534` fix inventory V2 (1.1), V3 (1.2), V4 (1.4). INV-1.3
  now needs an inventory migration for the producer tables and has no number. Since INV-1.3 comes after INV-1.2, it
  takes V4 and INV-1.4's imports (`:449`) become V5.

**Why it matters:** the INV-1.3 builder reads INV-1.3's section. The two EV-RLS security follow-ups could be lost, and
the migration plan as written would clash.

**Fix (docs only, this branch):**
1. Strike the producer parts in INV-1.1 (title, Holds, Events, Done rows, tests 14–15 marked "moved to INV-1.3").
2. Add them to INV-1.3's Holds, Done rows, Red tests and Targeted runs. Add `:shared:domain-events:test` there; it is
   already listed.
3. Change "Common" to "from INV-1.3".
4. Renumber: inventory V2 (1.1), V3 (1.2), V4 (1.3), V5 (1.4), at `:36`, `:164`, `:203`, `:449` and `:534`.

### LOW-1: the update path of the INVENTORY facet has no test, and "STOCK stays STOCK" is not in the Changes table

**Untested path:**
- `ItemCategoryService.kt:81-82` checks INVENTORY only when a PUT turns a category into STOCK.
- Tests 4 and 5 cover only create.
- Add `aChangeToStockWithInventoryOffIsRefused` (403 `MODULE_NOT_ENABLED`, `moduleCode` INVENTORY).
- Add `aChangeToStockWithOrgDownIsUnavailable` (503, version unchanged). This keeps the M4 rule tested on both writes.

**Undeclared reading:**
- A category that is already STOCK can be renamed, moved or reactivated with INVENTORY off. The contract says so
  (`docs/api/inventory.md` §18.2 "A category already STOCK keeps its type…").
- Define §4.1 says the facet applies "on every write".
- Add the reading as a row in "Changes at build" for the security seat.
- Pin it with `aStockCategoryCanBeRenamedWithInventoryOff`.

### LOW-2: no test for a move

**What is tested:** `aParentThatWouldMakeACycleIsRefused` (`ItemCategoryApiTest.kt:212`) is the only PUT that
changes `parentId`.

**What is not tested:**
- a successful move;
- the subtree-height branch of the depth check (`ItemCategoryService.kt:196`);
- a move under an inactive parent.

**Fix:** add these tests:
- `aMoveUnderAnotherParentIsSaved`;
- `aMoveThatPutsTheSubtreeBelowLevelSixIsRefused` (a 3-level subtree under a level-4 parent → 422
  `CATEGORY_TOO_DEEP`);
- `aMoveUnderAnInactiveParentIsRefused`.

### LOW-3: a move's audit loses where the category was

**What is recorded:** an UPDATE row keeps `changedFields` names only (`ItemCategoryService.kt:106`;
`audit-catalogue.md` inventory rows).

**Why it falls short:** a move or a type change then cannot be traced from the audit alone. The same catalogue keeps
before and after **ids** for `hr-department` parent changes (`audit-catalogue.md:142`). The Define requires values
only for money fields, so this is not a Define miss.

**Fix:** add `before`/`after` for `parentId` and `defaultItemType` to the payload. They are ids and enums, with no
personal data. Alternatively, record "names only" as the decision in the audit-catalogue row.

### LOW-4: the test floor raise has no tracked follow-up

**Where:**
- `scripts/verify-test-floor.txt` keeps inventory at 65 with 110 tests.
- The class lines for `ItemCategoryApiTest` and `InventoryIdempotencyCleanupTest` were removed in `5a40daf90`.
- The report says "left for the next full run", but no row in `PROJECT-STATE.md` or `docs/backlog.md` carries it.

**Fix:** add a row: at the next full run, raise inventory to about 105 and put back the two class lines.

### LOW-5: contract §18.1 gets the null case of the valuation method wrong

**Where:** `docs/api/inventory.md:862` says the method is null "while the company has chosen none".

**What happens instead:**
- With no settings row, the settings read gives the country default (`InventorySettingsService.read`; Nordic FIFO;
  db-design §8a).
- `aStockDefaultTypeWithInventoryOnIsCreatedWithTheCompanysMethod` creates a NO category with FIFO and no settings
  row.

**Missing from the contract:** a STOCK category keeps the method it took when it became STOCK. A later change of the
company's method does not reach it.

**Fix:** reword to "the settings read's method (§2: the chosen one, else the country default; null when neither)".
Add that the category keeps it until its type leaves STOCK.

### LOW-6: stale role references in the contract

**Where:** `docs/api/inventory.md:383-384` still says "Inventory Manager is a reserved role (`standard-roles.md:352`
…), seeded with INV-1; its defaults above are applied then".

**Fix:** "seeded by user V68 (INV-1.1, §5 above); later slices add their defaults", pointing to `standard-roles.md`
§3 Inventory (`:284-291`) and the role table (`:101`).

### INFO

1. **Idempotent replay.** The INVENTORY facet runs before the key lookup (`ItemCategoryService.kt:65-67`). A retried
   STOCK create after INVENTORY was switched off gets 403, not the replay. This is acceptable, because it fails
   closed.
2. **Report path.** The report is `docs/agents/inventory/inv-1-1-report.md`, not `inv-1.1-report.md`.
3. **Test 19.** The Define asked for a planted unclassified handler to prove test 19 on green. The report does not
   say this was done. The count assertions at `CriticalActionCoverageArchitectureTest.kt:152-155` give the same
   protection for inventory.
4. **Red proof.** Red (90 tests, 62 failed) and the green totals were not re-run here (no Gradle), per the
   no-double-run rule.
