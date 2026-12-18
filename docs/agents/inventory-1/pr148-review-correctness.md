# PR #148 (INV-1.2) review: correctness and money seat

**FIX** (small round: two MEDIUM items; neither needs a production-code change).

Head `dbf3b9452` (`origin/inv/inv-1-2`), base `origin/develop` `3b966d451`. Read only: `git show` / `git diff`. No
Gradle, no scripts. Paths below are BE paths on the PR branch unless marked WS (workspace) or App.

## Verdict basis

The code holds the lead decisions. The money facts are validated, audited with their values, and stepped up. The
migrations are clean. The two MEDIUM items are an unlisted Define row and missing pins on money-field step-up paths
that the code already handles correctly. Fix them, then MERGE. The money-field tier (T1, proposed) is the security
seat's call. From the money side, T1 is acceptable as a floor; never go lower.

## Findings

### MEDIUM

**M1. The Define's fixtures row is neither built nor listed as moved.**
- Where: `docs/agents/inventory/inv-1-define.md:440` names fixtures `docs/api/fixtures/app/inventory/items/…` "with
  their proving tests".
- What exists: nothing under `docs/api/fixtures/app/inventory/` on the branch (develop has none either).
- The gap: the report's not-built list (`docs/agents/inventory/inv-1-2-report.md:76-80`) and the "Changes at build"
  table (`inv-1-define.md:63-71`) do not mention them.
- Why it matters: `docs/api/inventory.md:791-796` (IC-4, ADR-027 Q6) says the slice that builds an endpoint publishes
  its files, and the INV-1 App slice depends on them.
- Fix: either
  - publish `items/{list,read,pick,create}` and `reference/{units,tax-reference}` fixtures, each with a proving test; or
  - add a "Changes at build" row and a report line moving them to a named slice (the INV-1 App slice's BE prep or
    INV-1.4), with the reason.

**M2. Money-field step-up: three paths have no pin.**
- The code (`Item.kt:138-143`, `InventoryStepUpRules.kt:37-44`, `:66-82`) handles all three correctly by
  `differsFrom`.
- Tests exist for: create with a price; create with a tax class; FED change; price kept.
- Missing pins:
  - (a) A PUT that **clears** the price (`baseSalesPrice` left out or null, stored 100) needs T1.
  - (b) A PUT that **drops** the country row (stored tax class or FED) needs T1. A PUT is the whole record, so
    leaving the list out removes the tax class.
  - (c) A **retail price per unit alone** needs T1.
- About (c): `ItemApiTest.aRetailPricePerUnitAsksForTheStepUp` (`ItemApiTest.kt:98-106`) also sends
  `taxClass: THIRD_SCHEDULE`, so the tax class alone would trigger the challenge. The test does not prove the retail
  price counts.
- Why it matters: under the money guardrails each path that guards an amount needs its own test.
- Fix:
  - add `anUpdateThatClearsThePriceAsksForTheStepUp`;
  - add `anUpdateThatDropsTheCountryRowAsksForTheStepUp`;
  - change the retail-price test to create the item with the tax class first (fresh token), then PUT only a changed
    `unitValues[0].retailPrice` with a stale token → 401 `STEP_UP_REQUIRED`.
- These pass on today's code. They are pins, not old-FAIL/new-PASS proofs, so state that in the fix note.

### LOW

**L1. A change to the retail price per unit has no audit-value test.**
- The values are written: `Item.kt:257` (`retailPrices` as `UNIT=amount`) and `ItemRules.changes`.
- `ItemAuditTest.kt` pins price, tax class and excise (`:55`, `:64`, `:73`), but not the retail price.
- Fix: add `aRetailPriceChangeRecordsOldAndNewValue` (`["HUR=250.00"]` → `["HUR=275.00"]`).

**L2. The scale and precision refusal has no test.**
- `ItemBodies.kt:76`, `:215` and `InventoryBodies.kt:46-50` refuse more than 4 decimals or more than 15 integer
  digits. This matches `NUMERIC(19,4)`, so Postgres never rounds silently.
- Only the negative value is pinned (`ItemApiTest.kt:275`).
- Fix: add `aPriceWithFiveDecimalsIsRefused` (`"1.23456"` → 400 `invalid`). Optionally add the same for `retailPrice`.

**L3. A sent country row without `taxClass` drops the category's default tax class.**
- Where: `ItemService.kt:101-106` copies the category's `defaultTaxClass` only when the body sends **no** country row.
- The effect: a PK create carrying `hsCode` but no `taxClass` gets no tax class.
- What the documents say:
  - The Define's rule is "tax class copied from the category at create" (`inv-1-define.md` INV-1.2 Rules).
  - `inventory.md:1033-1035` states the copy only for quick add.
- This is inconsistent with `itemType` and `baseUnit`, which fall back field by field (`:96-97`).
- Fix: either
  - fill a null `taxClass` on the own-country row from the category default (no step-up, as quick add); or
  - say in §19.2 that a sent row wins whole.

**L4. The INV-1.4 empty-tree rule should name the system marker.**
- Where: `inv-1-define.md:498-499` and `docs/api/inventory.md:979` say "the untouched General (version 1, no items,
  no children)".
- The gap: a user-created `GENERAL` category at version 1 would also match.
- Fix: pin the predicate as follows:
  - the only category;
  - code `GENERAL`;
  - `created_by_user_id IS NULL`;
  - version 1;
  - no items;
  - no children.

**L5. A change to a barcode's `kind` alone is silently ignored.**
- Where: `ItemRules.values` (`Item.kt:247`) audits barcodes as `barcode@unit` without `kind`. So
  `ItemService.update` (`:168-169`) sees no change and answers 200 with the stored kind.
- Fix: include the kind in the audited value (`barcode@unit/kind`), or refuse a kind-only change.

**L6. C-B "writes refused" is pinned only for READ_ONLY.**
- `GeneralCategorySeed.kt:45-49` swallows any gate refusal, which is correct.
- `GeneralCategoryTest.aReadOnlyAreaDoesNotSeed` (`:73`) covers READ_ONLY. Nothing covers org unreachable at the
  fresh write check while the read passes.
- Fix: add `anUnansweredWriteCheckDoesNotSeed` → 200, empty list, 0 rows.

**L7. The sale type is not prefilled on the server.**
- PACK-INV Define §8 says the sale type is "prefilled from the class's `default_sale_type`" (`docs/agents/pack-inv/define.md`
  §8).
- The server does not prefill it (`ItemReferenceChecks.kt:72-79`). `/tax-reference` exposes `defaultSaleType`
  (`ItemReferenceController.kt:38`), so the App can.
- Fix: one line in `inventory.md` §19.2/§19.6 saying that the prefill is App-side.

**L8. PK tax facts have no consistency check.**
- What is accepted:
  - a `THIRD_SCHEDULE` item, or an excise heading with `basis = RETAIL_PRICE` (for example I-4), with no
    `unitValues`;
  - `unitValues` on a `STANDARD` item.
- See `ItemReferenceChecks.kt:59-82`.
- This is not an INV-1.2 Define rule, but Sales tax needs the retail price for these.
- Fix: a backlog row (before ACC-SAL-TAX / Sales uses the item's tax facts): require a retail price per sales unit
  when the class is `THIRD_SCHEDULE` or the FED basis is `RETAIL_PRICE`.

## Checks done

### 1. Define rows

INV-1.2 Holds, endpoints, rules, audit, user migration and catalogue are built and tested. Evidence:
- `ItemController.kt:51-181`, `CategoryAccountsController.kt:37-70`, `ItemReferenceController.kt:27-58`;
- the tests are listed in the report's self-check and spot-read.

Not built, and honestly listed in the report (`inv-1-2-report.md:76-80`) and the Define (`inv-1-define.md:66-70`):

| Spec row | State |
|---|---|
| BE-4 `categoryPath` | `ItemController.kt:71` → `SORT_NOT_ALLOWED` |
| BE-5 `numberFixed` | not built. 5a and 5b are built (`ItemService.kt:326-327`). |
| BE-6 | not built |
| BE-11 | not built |
| `importId` (BE-3a) | not built |
| Item event (red test 32) | moved to INV-1.3. INV-1.3 carries `inventory.item.changed`. |

Built beyond the Define, matching spec BE-1/2/3: the picker's `status` and the two block flags, still with no amount
(`ItemBodies.kt:357-369`).

The only gap is the fixtures row (M1).

### C-A

Built as decided:
- `/tax-reference` takes `ITEM.READ` or `ITEM.PICK`.
- `/category-slot-roles` takes `ITEM.READ` only; the picker-only holder is refused (`UnitsEndpointTest.kt:106`).

PACK-INV §8 tests:

| Test | Location |
|---|---|
| Area missing → 503 | `:47`, `:56` |
| Country unreadable → 503 | `:65` |
| Non-PK company → empty lists | `:74` |

### C-B

| Requirement | Evidence |
|---|---|
| Seeds only from the three reads | `ItemCategoryService` `list`; `ItemService.kt:83` (list and pick) |
| Fresh area write check | `InventoryModuleConfig.itemsAreaWriteCheck` |
| Tree lock and re-check | `pg_advisory_xact_lock` (`ItemCategoryJdbcAdapter.kt:27-32`) |
| `ON CONFLICT DO NOTHING` | Backed by `uq_item_categories_code (company_id, lower(code))` from V2 |
| RLS scope | The read's scope |
| Audit | Actor `system`, reason `seed` |

Race-safety:
- Category create takes the same lock (`ItemCategoryService.kt:168`), so a user's first category cannot race the
  seed.
- Under READ COMMITTED, the second waiter's re-check sees the committed row.
- `concurrentFirstReadsMakeExactlyOneRow` (6 threads) pins it.
- The empty-tree line is under INV-1.4 (see L4).

### Currency

- The amount only, documented as company base currency (`inventory.md:1057`).
- No Accounts client in `inventory-service/src/main`.
- Backlog row filed (WS `docs/backlog.md:1370`).

### 2. Money fields

**Validation:**

| Field | Rules |
|---|---|
| Price | `fits(19,4)`, ≥ 0, string or integer JSON only (a float is 400; the tier rule fails closed on it) |
| Retail price | `fits(19,4)`, ≥ 0, unit must be on the item, PK only |
| Factor | `(18,6)`, > 0 |
| Decimals | 0–6 |

The DB checks repeat these (`V3__inventory_items.sql:93-94`, `:143`, `:162`).

**Audit:**
- Values of price, tax class, excise, retail prices and every role slot, plus defaults (`Item.kt:227-258`,
  `CategoryAccountsService.kt:122-131`).
- Tests: `ItemAuditTest` :55/:64/:73, `CategoryAccountsTest` :111/:193.

**Step-up:**

| Row | Tier |
|---|---|
| Accounts | T2 |
| Defaults, item create, item update | T0 raised to T1 |

The rule's body parse differs from the handler only in the fail-closed direction (untrimmed or float values take the
tier). Update compares by value against the stored row. The version check in the write transaction closes the
read-then-write gap. Gaps: M2.

**Pack 2026.6:**
- `excise_code` VARCHAR(20) matches PACK-INV §8's "FED shape". PK codes such as `I-4` and `I-55C` fit.
- PK tax classes are STANDARD / THIRD_SCHEDULE / REDUCED / ZERO / EXEMPT. They are checked per company country, and
  the kept code stays valid (PACK-INV §7 rule 5).
- Slot offers match `BASE/2026.6/category-slot-roles.csv` (8 rows; WRITE_DOWN → `INVENTORY_PROVISION`, needs stock).

### 3. Migrations

| Check | Result |
|---|---|
| inventory V3 and user V69 numbers | Exist only on `origin/inv/inv-1-2`, across every `origin/*` ref |
| Applied migrations | None edited. The only other migration-dir change is the repeatable `afterMigrate` callback (V3 grant block, guarded by `to_regclass`). |
| Forward-only | Yes (V3: `ADD COLUMN` plus new tables; backfill of `category_company_settings` under the migration flag) |
| RLS | ENABLE plus FORCE plus `company_isolation` plus `owner_migration` on all 8 V3 tables (`:176-262`), static statements |
| Grants | Exact: no DELETE on kept records |
| Contract test | `InventoryRlsContractTest` lists the 14 tables |

Unique keys:
- `(company_id, lower(number))`;
- `(company_id, barcode)`;
- the PKs on units, country rows and unit values;
- the partial unique indexes for one purchase default and one sales default.

V69 is add-only, the V68 pattern:
- PICK and the three item codes go to Owner, Inventory Manager, Finance Manager and Accountant.
- `CATEGORY_ACCOUNTS.UPDATE` goes to Owner and Finance Manager only.
- Edited copies are kept.

### 4. Seed concurrency

Covered under C-B above. The empty-tree predicate is in L4.

### 5. Fail-closed

| Case | Evidence |
|---|---|
| STOCK with org down → 503 | `ItemAreaEndpointTest` :46 |
| Stock slot with org down → 503, version unchanged | `CategoryAccountsTest` :47 |
| Country unreadable → 503 on item write, defaults write and tax-reference | `ItemAreaEndpointTest` :184; `CategoryAccountsTest` :183; `UnitsEndpointTest` :65 |
| Picker or units with area missing → 503 | `ItemPickerTest`; `UnitsEndpointTest` :23 |
| Every item route with area missing | `ItemApiTest.kt:493` |

A company with no country gives 422 `COUNTRY_NOT_ALLOWED`, never a guessed country.

### 6. Reds

Red `eab2fb02e` touches tests only. None of its test files imports an INV-1.2 main class: every import resolves at
red, so the 144 failures were runtime ones (404s, setup failures on missing tables, NPEs), not compile errors.

Red → green test edits are limited to:
- `ItemAuditTest` `"50"` → `"50.00"` (declared in the Define table);
- two architecture pins: repository count 164, and the gate row `itemsAreaWriteCheck` = WRITE.

The two pass-both-ways guards are declared, with a mutation run.

I did not re-run the counts (read-only brief).

### 7. Docs

All of these are present and consistent with the code:
- `inventory.md` §4.3, §14, §18.4–18.6, §19;
- `audit-catalogue.md` (seed, ACCOUNTS, DEFAULTS, item rows);
- `critical-actions.md` (4 rows, 2 reviewed);
- `standard-roles.md`;
- `db-design.md` §8a;
- the module README.

User guide: "none: no App screen in BE" is acceptable.

Gaps: fixtures (M1); the sale-type prefill wording (L7).

## Re-check 1

**MERGE.** Head `98276872c`, read from `dbf3b9452`. The fix round has three commits:
- red `ec17a2613`: tests only;
- green `4e5e2e4da`: code, plus one comment-only test edit (`ItemAreaEndpointTest.kt:230`);
- docs `38fcbb0f5`.

Read only. I did not re-run the builder's counts.

### My findings

| # | State | Evidence |
|---|---|---|
| M1 fixtures | **Closed by move. The move is acceptable.** | See "The fixtures move" below. |
| M2 step-up pins | **Closed** | `ItemApiTest`: `anUpdateThatClearsThePriceAsksForTheStepUp` (price sent as `null`, stored 100); `anUpdateThatDropsTheCountryRowAsksForTheStepUp` (empty list over STANDARD + I-4). `aRetailPricePerUnitAsksForTheStepUp` now creates the item with the tax class first, then PUTs only 250 → 275 with a stale token, so the retail price alone is proven. |
| L1 retail-price audit | Closed | `ItemAuditTest.aRetailPriceChangeRecordsOldAndNewValue` |
| L2 scale | Closed | `aPriceWithFiveDecimalsIsRefused`, `aRetailPriceWithFiveDecimalsIsRefused` |
| L3 row without tax class | Closed | `ItemService.kt` create: the category default fills a null `taxClass` on the own-country row (org asked, so a 503 when org is down). Contract §19.2 updated. Test: `aSentRowWithoutATaxClassTakesTheCategoryDefault`. |
| L4 empty-tree marker | Closed | Define INV-1.4 and `inventory.md` §18.6 now say: only category, `GENERAL`, `created_by_user_id IS NULL`, version 1, no items, no children. |
| L5 barcode kind | Closed | `Item.kt` values `barcode@unit/KIND`. Test: `aBarcodeKindChangeIsSaved`. |
| L6 seed with org down | Closed | `GeneralCategoryTest.anUnansweredWriteCheckDoesNotSeed` |
| L7 sale-type prefill | Closed | §19.2 says the App prefills from `defaultSaleType` |
| L8 PK consistency | **Drafted, not filed** | The report (`inv-1-2-report.md:115-118`) holds the backlog row "for the lead to file". It is not yet in WS `docs/backlog.md`. Lead action; does not block the merge. |

### The fixtures move

**Where it is recorded:**
- `inv-1-define.md:72` ("Changes at build"): the fixtures move to the BE prep of the INV-1 App slice, with the reason
  that inventory-service has no contract-examples kit yet.
- `inventory.md` §15: has the matching row.

**Why it is acceptable:**
- The reason matches the INV-0a settings precedent.
- The files are named: `items/{list,read,pick,create}` and `reference/{units,tax-reference}`, each with a proving
  test.

**LOW:** Define §5's "INV-1 App slice" row (about `:617`) does not mention the BE prep fixtures yet. Add them there so
the App slice's brief picks them up.

### New code from the security seat's round, checked for correctness

**Money facts now include the PK sale type, SRO schedule and SRO serial.**
- `differsFrom` trims texts and compares the sale type without case. The handler parses the same way (it trims, an
  empty value becomes null, and the sale type is matched without case), so the rule and the handler agree.
- Tests: create with only an SRO serial; update changing only the serial, only the schedule or only the sale type;
  update keeping the serial.

**Version check.**
- The tier rules now raise when the body's `version` is not the stored one. `versionOf` accepts only whole JSON
  numbers, so any other form falls into the tier (fail closed).
- This closes the read-then-write gap at the tier itself. The transaction still checks the version too.

**Category move.**
- A move takes T1 when the two categories' role slots differ. A category that is not found also takes T1.
- A body without `categoryId` takes T1; the handler then answers 400.
- Tests cover both a move with the same roles (no step-up) and a move with different roles (T1).

**Seed refusal memory.**
- A refused write check is remembered for 30 seconds, per instance, capped at 10 000 companies.
- It can only hold back a seed, never allow one.
- The worst case is up to 30 seconds' delay before General appears after a company turns writable. That is
  acceptable.
- The seed's audit row now carries the request id of the read that caused it.

**Cross-company and tests.**
- New cross-company cases (category accounts and defaults, an item write naming another company's category, the list
  filter) answer like an unknown id.
- No assertion was weakened between red and green.

### Open item (not this PR)

The builder's 3 failing accounts tests also fail on develop `3b966d451`, per the coordinator's note. They are outside
INV-1.2's diff: no accounts file changed.
