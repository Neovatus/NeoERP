# PR #148 (INV-1.2) — security and gate seat

**Verdict: FIX** (one MEDIUM: the money-field step-up misses the two PK fields that set the REDUCED rate; the rest is LOW).

- Branch `origin/inv/inv-1-2` at `dbf3b9452`, against `origin/develop` `3b966d451`. This was a read-only review: I ran no Gradle and no scripts.
- Scope: 57 files, the code and migrations included. The builder's figures (risk-check rc 0 with no re-pin; risk-check-test 171/171) are taken as reported.
- Line references are to the branch head.

## Step-up tier decision (M6): **T1**, never lower

**Decision.** The money-field raise on these three rows is **T1**:
- `inventory.item.create`
- `inventory.item.update`
- `inventory.category.defaults`

`MONEY_FIELD = TierRaise(Tier.T1)` at `InventoryStepUpRules.kt:24` stays as built. With MEDIUM-1 fixed, the fields that trigger it are:
- base sales price;
- tax class;
- excise (FED) heading;
- retail price per unit;
- PK sale type, SRO schedule number and SRO item serial.

**Why T1 and not T2 or T0** (tiers from `shared/step-up/.../Levels.kt`):
- **T1 means** a sign-in within the last 300 s, at LOA1 raised by the person's baseline. Owner, Finance Manager and Accountant are P2 or P3, so for them T1 already means a second factor (LOA2) plus freshness. Only the Inventory Manager gets password plus freshness.
- **The Accounts T2 rows don't compare.** They *define* tax or *redirect* money:
  - tax-code create, update and version (`AccountsCriticalActions.kt:59-63`, A41-A45, T2);
  - bank change requests (T2/T3);
  - the category accounts write in this PR (T2), which decides where postings land.

  An item write only *selects* an already listed tax class or heading from the shared reference (422 otherwise; `ItemReferenceChecks.kt:40-82`). It defines no rate and moves no money.
- **The Accounts T1 rows are the match.** These actions change amounts that customers or authorities see but do not redirect money:
  - journal post (`JournalController.kt:242`);
  - bill approve (`BillController.kt:180`);
  - payment submit (`PaymentController.kt:166`);
  - chart account activate and deactivate (A77, A78).

  An item price or tax fact is that kind of value.
- **Master data without money stays T0.** Customer and supplier update are T0 (A103, A104). That is why the item rows are T0 with a raise rather than T1 flat (N3).
- **Two more controls back it up:**
  - before and after values in the audit (`ItemRules.changes`, `Item.kt:227-269`; `CategoryAccountsService.kt:122-131`), checked by `ItemAuditTest`;
  - every later document that uses the price or tax class (Sales and Purchase posting) carries its own step-up.
- **T2 would be friction without a gain.** Price upkeep is routine work. T2 would ask the Inventory Manager for a second factor every 5 minutes, and the protection would be no stronger than the controls above.

**Already pinned.** Each `stale(token)` test (`ItemApiTest.kt:51-104`, `ItemAreaEndpointTest.kt:215`) expects 401 `STEP_UP_REQUIRED`, which pins "at least T1". `CriticalActionCoverageArchitectureTest` pins the row tiers against the annotations.

**Binding on later slices** (to go into the Define §4.2 and `docs/api/inventory.md` §14):

| Later write | Tier | Reason |
|---|---|---|
| INV-1.4 import **confirm** whose rows carry any money field | **T2** | A bulk money-field change. Accounts' import confirms are all T2 (`journal-import.confirm`, `ob-import.confirm`, `ap/ar-opening-import.confirm`). An import must not set prices or tax facts more cheaply than the same rows typed one by one. |
| INV-1.4 import confirm with no money field | T1 | As the Define has it. |
| INV-1.4 starter-set apply that writes default tax classes | T1 | The same as `…/categories/{id}/defaults` (N1). |
| INV-1.4 starter-set apply that writes role slots | T2 | As M5. |

## Checks that pass

**1. Rights** (`ItemController.kt:51-181`, `CategoryAccountsController.kt:37-67`, `ItemReferenceController.kt:27-56`)
- Every new handler has `@InventoryEndpoint` with `area = ITEMS` and the right code:
  - item reads: `ITEM.READ`;
  - picker: `ITEM.PICK`;
  - `/units` and `/tax-reference`: `ITEM.READ` or `ITEM.PICK`;
  - `/category-slot-roles`: `ITEM.READ`;
  - create: `ITEM.CREATE`; update: `ITEM.UPDATE`; deactivate and reactivate: `ITEM.DEACTIVATE`;
  - accounts: `CATEGORY_ACCOUNTS.UPDATE`; defaults: `CATEGORY.UPDATE`.
- Quick add is `POST /items`, so it needs `ITEM.CREATE`.
- **Gate operation.** `ServiceAuthorization.kt:121-131` uses READ for GET and WRITE for everything else. No new handler sets `readOnlySafe`, so READ_ONLY refuses every write with `MODULE_READ_ONLY`.
- **Order.** `ServiceAccessInterceptor`, a HandlerInterceptor, runs before `CriticalActionInterceptor`, which is AOP around the handler. So the rights and area check come before the step-up, and a caller without the right never reaches a tier rule (no oracle).
- **Company before children.**
  - Item update first calls `get(scope, id)` (`ItemService.kt:122`).
  - The deactivate and reactivate path finds the item in the scope (`:202`).
  - The category comes from `categories.find(scope, …)`, both before and inside the transaction (`:280`, `:334`).
  - The accounts and defaults writes find the category in the scope first (`CategoryAccountsService.kt:56`, `:81`, `:100`).
  - Units, tax codes and roles are reference codes, not tenant ids.
- **Picker answer** (`ItemBodies.kt:357-369`): id, number, name, active, status, the two blocks, type, base unit and unit codes. It has no price, retail price, cost, account role or barcode. Only `q`, `cursor`, `limit` (≤ 50) and `companyId` are accepted (`ItemController.kt:111-113`). Inactive items show only on an exact number.
- **Catalogue and seed.** `EntitlementCatalog` ITEMS has the ten codes, PICK with its decision line. V69 seeds the defaults as J4 lists them:
  - Owner, Inventory Manager, Finance Manager and Accountant get the item writes and PICK;
  - only Owner and Finance Manager get `CATEGORY_ACCOUNTS.UPDATE`;
  - the Auditor, `IAM.SUPER_ADMIN` and every LOCATION-, BRANCH- or SELF-fit role get none.

  V69 is the same mechanism as V68 line for line (I diffed the two): add-only, versions bumped, edited copies kept.

**2. Step-up bypass paths**
- **Quick add** copies the category's default tax class (`ItemService.kt:101-106`). That default can only be set through `…/defaults`, which takes T1. The INV-1.1 category create and PUT refuse `taxClass` (`onlyKnown`), and `ItemCategoryRepository.update` never touches `category_company_settings`. So quick add launders nothing.
- **More than one country row.** `requireOwnCountry` refuses any second row (`ItemReferenceChecks.kt:103-109`), so the rule's `rows.firstOrNull()` (`InventoryStepUpRules.kt:71`) sees the only row.
- **Parsing differences between the rule and the body** all fail closed: a float, `1e2`, a blank value, a padded code or an untrimmed unit code either raises the tier or is refused with 400 afterwards. None lowers it.
- **A PUT that leaves out `countryFields`** clears them, and the rule raises the tier against the stored value.
- **Import** is not built yet; see the T2 rule above.

**3. Seed** (`GeneralCategorySeed.kt:43-86`)
- **Refusal check.** `ItemsAreaWriteCheck` calls `checkArea(..., WRITE, read = false)`, so the answer is fresh (`InventoryModuleConfig.kt:26-27`). READ_ONLY, OFF and org being down are each a `NeoErpRefusal`, so nothing is seeded. Anything else propagates and the read fails closed.
- **Tenancy.** It runs in the caller's authorised `scope`, with the repository bound under RLS. `anotherCompanysReadNeverSeedsThisOne` covers this.
- **Race.** Under the tree advisory lock (`ItemCategoryJdbcAdapter.kt:27-32`) it checks that the tree is empty again, then inserts with `ON CONFLICT DO NOTHING`. `concurrentFirstReadsMakeExactlyOneRow` covers this.
- **Audit.** The row is audited with actor `system` (the same value as `SystemTenantScopes.SYSTEM_ACTOR`) and reason `seed`.
- **Mutation proof.** The builder showed both guards are real.

**4. Tenancy**
- **RLS.** All eight V3 tables have ENABLE and FORCE, with `company_isolation` on `(SELECT neoerp_required_company())` and `owner_migration`, all as static statements (`V3__inventory_items.sql:176-262`). The text is the same as V2's, so the "static SQL" fix is genuine.
- **Grants and runtime check.**
  - The grants are exact: kept tables get no DELETE; the replaced lists get DELETE.
  - The `afterMigrate` V3 block matches V2's.
  - `InventoryRlsPolicies` lists every V3 table in `COMPANY_ONLY_TABLES` with its grants, so the runtime role check covers them.
  - The contract test and the migration test list the new tables.
- **Foreign keys.** Every key carries `company_id`, including `item_company_settings → item_categories`.
- **User V69** creates no table (it only writes catalogue and role rows), so it needs no RLS.
- **SQL.** Every adapter statement names `company_id = :c` and uses bound parameters; the cursor values are bound too.
- **Number and barcode clashes** are looked up within the company only, so they give no oracle across companies.

**5. Gates**
- `scripts/` is unchanged and no `KNOWN_FILES` entry was touched.
- The only changed files with scan hits are in `architecture-tests`, which the scan leaves aside and which always runs (`risk-check.sh:914`).
- The ratchets moved only upward and with reasons: 163 → 164 repositories; 0 → 4 critical and 4 → 6 reviewed Inventory handlers; 12 allow-list entries; a WRITE entry in the gate-operation table.
- No test or architecture pin was weakened. `TenantRlsArchitectureTest` is unchanged.
- `AreaCodesDatabaseTest` PENDING shrank to `ITEM.IMPORT`, which is correct.

**6. Audit and logs**
- Item create records the values. Item update records `{field, before, after}`, with the price, tax class, FED and retail prices as values. The category ACCOUNTS and DEFAULTS rows record each slot and the tax class before and after.
- No person names are in the payloads; the actor is the subject.
- The new main code adds no log statements.

**7. Readable text**
- No product name appears in the refusal messages, V69's labels and descriptions, or the audit labels.

## Findings

### MEDIUM-1 — The step-up misses the PK fields that set the REDUCED sales-tax rate

- **Where:**
  - `InventoryStepUpRules.kt:66-82` (`MoneyFactsOfBody.read`);
  - `Item.kt:131-154` (`ItemMoneyFacts`, `differsFrom`, `anySet`, `of`).
- **The fact:** PACK-INV decides that PK REDUCED (Eighth Schedule) has `rate_rule = ITEM_SCHEDULE_SERIAL`: the rate comes from the item's own `sro_schedule_no` and `sro_item_serial_no` (`docs/agents/pack-inv/define.md:205-212`, `:550`). This PR stores those fields (`ItemBodies.kt:189-190`), but the money-field rule reads only the price, tax class, excise code and retail prices.
- **Scenario:**
  1. A PK item is on `REDUCED` with a serial at 10 %.
  2. A holder of `ITEM.UPDATE` with a stale or stolen session sends a PUT that keeps the tax class and changes `sroItemSerialNo` to a 1 % serial (or clears it, which gives "rate not set").
  3. The tier rule sees no money change, so the write goes through at T0.
  4. Once ACC-SAL-TAX resolves the rate, every invoice line for that item is taxed at the new rate. This bypasses the tax-class step-up M6 exists for.

  `saleType` is the PK sale classification reported to FBR on every line (it is the tax class's `defaultSaleType`), so it is a tax fact the authority sees as well.
- **Fix:**
  1. Add `saleType`, `sroScheduleNo` and `sroItemSerialNo` to `ItemMoneyFacts`, `ItemMoneyFacts.of` and `MoneyFactsOfBody.read`, compared as text the same way as `taxClass`.
  2. Their audit before and after values are already kept (`ItemRules.values`).
  3. Add two red-then-green tests: an update that changes only `sroItemSerialNo` answers 401 `STEP_UP_REQUIRED`; an update that keeps it needs no step-up.
  4. Add these fields to the money-field list in the Define §4.2, `docs/api/inventory.md` §14 and §19, and `critical-actions.md`.

### LOW-1 — The tier rule compares against a stored value that may already be stale

- **Where:**
  - `InventoryStepUpRules.kt:40-43`, with the write at `ItemService.kt:136-138`;
  - `InventoryStepUpRules.kt:58-61`, with the write at `CategoryAccountsService.kt:99-101`.
- **Scenario:**
  1. A stale-session caller sends a PUT with the price as it is now, using version v+1, while a fresh-session user's price change to version v+1 is in flight.
  2. The rule reads price P at version v and says no step-up.
  3. The legitimate write commits as v+1.
  4. The stale write then passes the version check and puts P back without a step-up.

  The impact is small: the caller can only restore the value the rule read.
- **Fix:** In both rules, read the stored version along with the facts and raise the tier when it is not the body's `version` (fail closed). `ItemService.moneyFacts` can return the version too.

### LOW-2 — Moving an item to another category is not stepped up

- **Where:** `ItemService.kt:123`, `:146`; `InventoryStepUpRules.kt:37-44`.
- **Scenario:** The category's account roles decide where the item's postings land, and those roles are T2 at category level. A holder of `ITEM.UPDATE` (the Inventory Manager, who does not hold `CATEGORY_ACCOUNTS.UPDATE`) can move an item into a category with other roles at T0. Postings would then go to another set of accounts that Finance approved. Nothing posts in INV-1.2, so there is no impact today.
- **Fix:** Pick one of these.
  - **(a) Now, recommended:** raise the update to the money-field tier when `categoryId` changes and the stored slots of the two categories differ.
  - **(b) Before any slice that posts with the category roles (INV-2 or INV-3):** add a backlog row that blocks a category move after the item's first move. That is Business Central's posting-group practice.

### LOW-3 — Cross-company child ids: the code is right but untested

- **Where:** `ItemApiTest.kt:468-489` tests only another company in `companyId`, and `ItemAreaEndpointTest.kt:80` tests only an item id.
- **Scenario:** A later change that skips the scope on `categories.find` would not fail any test. The FK and RLS still hold, but the "no oracle" property would not be pinned.
- **Fix:** Add tests that check each case gives the same answer as a random UUID:
  - B's `categoryId` in A's create, quick add and update gives 422 `unknownReference(categoryId)`;
  - `PUT …/categories/{B's id}/accounts` and `…/defaults` under A give 404 `CATEGORY_NOT_FOUND`;
  - `GET /items?categoryId={B's id}` under A gives an empty list.

### LOW-4 — Every read of an empty tree in a READ_ONLY company makes a fresh call to org

- **Where:** `GeneralCategorySeed.kt:43-49`, reached from the picker (`ItemController.kt:121`), the item list and the category list.
- **Scenario:** While a company's tree is empty and its ITEMS area is READ_ONLY, every picker keystroke by any `ITEM.PICK` holder costs one uncached call to org-service.
- **Fix (optional):** Keep the refusal per company for a short time (30–60 s). Do not keep an allow: it would only suppress a write, so it cannot weaken anything. Or seed only from the category and item lists and not from the picker.

### LOW-5 — The seed's audit row has no request id

- **Where:** `GeneralCategorySeed.kt:73-83`.
- **Fix:** Pass the read's `requestId` (the call is available as `InventoryCurrentCall`) into `seedIfEmpty`. The row can then be traced to the read that caused it. The actor stays `system`.

### LOW-6 — Texts still say the tier is "proposed"

- **Where:**
  - `InventoryStepUpRules.kt:23`;
  - `CriticalActionInventory.kt:249`;
  - `docs/security/critical-actions.md:429`;
  - `docs/api/inventory.md:772`, `:783`, `:967`, `:1006`;
  - `ItemAreaEndpointTest.kt:215`;
  - `docs/agents/inventory/inv-1-define.md:69` and §4.2 `:570-571`.
- **Fix:** State that T1 is decided by the security seat on PR #148 (2026-12-18), with the field list from MEDIUM-1. Add the import confirm T2 rule above to the Define §4.2 and `inventory.md` §14.

## Fix-round checklist

| # | Item | Proof |
|---|---|---|
| M1 | SRO schedule, SRO serial and sale type join the money facts | A red test, then green: a PUT that changes only `sroItemSerialNo` answers 401, and a PUT that keeps it answers 200 |
| L1 | The version is checked in both tier rules | A unit test: when the stored version differs from the body's, the tier is raised |
| L2 | A category move with different slots is raised, or a backlog row is added | A test, or the backlog row |
| L3 | Foreign `categoryId` tests | Three tests as listed |
| L4 / L5 | Optional | — |
| L6 | The wording says "T1 decided" and the import confirm T2 rule is written down | Docs diff |

## Re-check 1

**MERGE.**

- Head `98276872c`, checked against `dbf3b9452`: red `ec17a2613`, green `4e5e2e4da`, docs `38fcbb0f5`.
- This was a read-only review of the code, tests and docs. I ran no Gradle and no scripts. The builder's figures (risk-check rc 0 with no re-pin; 171/171) are taken as reported.

| Finding | Status | Evidence |
|---|---|---|
| M1: SRO and sale type | **Closed** | `ItemMoneyFacts` now holds `saleType`, `sroScheduleNo` and `sroItemSerialNo` in `differsFrom`, `anySet` and `of` (`Item.kt`). `MoneyFactsOfBody.read` reads all three and fails closed on a value that is not a string.<br><br>The comparison now trims, and the sale type ignores case. That matches the body (it trims, and a blank value is null) and the stored sale type, which stays as kept when the case is the only difference (`ItemReferenceChecks.checkCountryRow`). No route lowers the tier.<br><br>Five tests prove it: an update changing only the SRO serial, only the SRO schedule, or only the sale type asks for step-up; an update keeping the serial does not; a create with only a serial asks for step-up. |
| T1 written as decided; T2 import confirm | **Closed** | `MONEY_FIELD = TierRaise(Tier.T1)` is marked "decided … never lower" (`InventoryStepUpRules.kt:23-24`), and `CriticalActionInventory.kt` says the same.<br><br>The Define §4.2 table says T1 is decided, with my reasons. In INV-1.4 the import confirm is **T2** when any row carries a money field and T1 otherwise; the starter-set rows say T1 for tax classes and T2 for slots. `docs/api/inventory.md` §14 and §19 and `critical-actions.md:429` match.<br><br>The one "proposed" left is in the §14 heading, the general text for later planned writes, which is fine. |
| L1: version race | **Closed** | Both rules now compare the body's `version` with the stored one and raise the tier when they differ (`versionOf` accepts only whole numbers, so a different type also raises). Covered by `aStaleCallerNamingAnotherVersionAsksForTheStepUp` and `…OnTheDefaults…`. |
| L2: category move | **Closed (option a)** | `moveChangesAccountRoles` raises the tier when the two categories' slots differ, and also when either category is not found or `categoryId` is unreadable (fail closed). Covered by tests for a move with other roles (raised) and with the same roles (not raised). |
| L3: cross-company child ids | **Closed** | `anotherCompanysCategoryOnAnItemWriteAnswersAsAnUnknownId`: create, quick add and update each give the same 422 body as a random id. `theListFilterWithAnotherCompanysCategoryIsEmpty`. `anotherCompanysCategoryAccountsAndDefaultsAreNotFound`. |
| L4: seed asks org on every read | **Closed** | Only a refusal is remembered: 30 s per company, at most 10,000 companies, with expired entries removed first. An allow is never cached, and an allow clears the entry. Remembering a refusal can only hold back a write, so the fresh-check property still holds. Covered by `aRefusedSeedIsNotAskedAgainAtOnce` and `anUnansweredWriteCheckDoesNotSeed`. |
| L5: seed request id | **Closed** | The read's `requestId` goes from all three read handlers into the audit row (blank or over 100 characters gives null); the actor stays `system`. Covered by `theSeedAuditCarriesTheReadsRequestId`. |
| L6: "proposed" wording | **Closed** | Code, tests and docs say T1 is decided (see the T1 row above). |

**Other fix-round changes, checked:**
- **A sent own-country row with no tax class now takes the category's default tax class** (correctness L3, `ItemService.kt` create). This sets no money fact without step-up beyond what quick add already does. The category default can only be set through `…/defaults`, which takes T1.
- **The barcode kind is now part of the audited value.**
- **The INV-1.4 empty-tree test now requires `created_by_user_id IS NULL`.** That stops a person's own `GENERAL` category from counting as an empty tree.

Nothing was weakened: no gate, pin or ratchet changed in the fix round.
