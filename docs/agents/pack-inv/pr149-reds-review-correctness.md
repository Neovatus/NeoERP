# PR #149 (fix/pack-inv-s3-reds) review: correctness and money seat

Head `0bd20513ac056963805fe336fa0e456e8fe5cac2`, base `develop`. Read-only review from `git show origin/fix/pack-inv-s3-reds:<path>`; no Gradle run (the builder's gate is in `docs/agents/pack-inv/s3-reds-fix-report.md`).

## Verdict: MERGE

The three test changes are honest. The tests still pin every pre-2026.6 field exactly and add only the enumerated 2026.6 delta, which they read from the hash-locked delta files. V99 writes to live books only what Define §4.4 items 3 and 4 allow. 38 units is right. The `is_system` gap is real but predates this PR and does not lose money silently. It goes to a backlog row, not this PR.

## Checks

### 1. The test changes are honest, not loosened

- **`ExpenseLines2026_5Test.kt:53-61`.**
  - Before, the whole JSON row (minus `template_id` and `subtype`) was compared exactly as text pairs. It is now compared exactly as parsed maps (`:59`, `:68-70`). Nothing is dropped.
  - The set of added numbers must *equal* `Inventory2026_6Delta.added` (`:57`). That is exact equality, not `contains`.
  - The per-row subtype check (`:61`) still runs on every old row.
  - The expected row (`:73-79`) asserts each mapped row had no role before (`:75`). It then sets only `role_code`, and `allowed_dimensions` only for the item roles.
- **`PakistanLayouts2026_5Test.kt:49`.** Every field of the whole `TemplateAccount` is still compared exactly, including `isSystem`. `applied()` changes only `roleCode`, `allowedDimensions` and the derived `dimensionRules` (`Inventory2026_6Delta.kt:33-40`). It fails if a row already had a role (`:35`). The `old+2` size check (`PakistanLayouts2026_5Test.kt:42`) is unchanged.
- **`BudgetContractApiTest.kt:160`.** Unchanged: it still uses `exact("units-of-measure.json", …)`. Only the fixture grew.
- **Not circular.** The source of truth is the delta itself: `chart-mappings.csv`, `item-tag.csv` and `template-accounts.csv` under `packs/2026.6/inventory/` (Define §4.4 items 2 and 4). The helper reads them through the hash-locked reader (`Inventory2026_6Delta.kt:16`). It does not reuse V99's SQL predicates (`Pack2026_6Inventory.kt:259-263`, `:317-320`); it asserts the end state independently. The only main-code item it borrows is `RuleDimensions.ORDER` (ADR-021 D3), a fixed order and not the logic under test.

### 2. V99 on live books

`Pack2026_6Inventory.kt` touches company data in only three places:

- `account_role_mappings` INSERT (`:292-299`);
- `account_dimension_rules` PACK `item` INSERT (`:329-335`);
- `accounts.allowed_dimensions` write-through, limited to accounts with a PACK `item` rule and no COMPANY or range rule (`:345-354`).

It inserts no company `accounts` row and writes no other column. Template inserts (`:151-163`) and role updates (`:259-263`, `:317-320`) are guarded by `t.status = 'PUBLISHED'`.

One correction to the brief's wording: "PK 1490 gets only a mapping row" is true for 1490, because `INVENTORY_PROVISION` is not an item role (`item-tag.csv`). Live books also get:

- the `ACCRUED_PURCHASES` → 2960 mapping;
- the `item` write-through on accounts mapped to COGS, adjustment or PPV.

Both are exactly Define §4.4 items 3 and 4 (`define.md:240-251`). They are not a gap.

### 3. Units

- `packs/2026.2/units-of-measure.csv` has 30 rows.
- `reference-packs/BASE/2026.6/units.csv` has 38 rows: the same 30 in order, then `XBX XCT XPK XBG XBO XCX XRO XPX`.
- `units()` inserts only the missing ones (`Pack2026_6Inventory.kt:229-242`).
- The fixture has 38 codes in that order. `accounts-budgets.md:97` and `:250` match.

## Findings

### MEDIUM-1 (pre-existing; backlog, not this PR): stored `is_system=false` on role-mapped template rows

**Where.** `Pack2026_6Inventory.kt:259` and `V85__spreading_pack_roles.sql:43-51` set `role_code` but leave `is_system` false.

- Spec §6.4 derives `is_system` from the role (`ChartTemplate.kt:104`, `:133-137`). Pack loads enforce this (`PackRules.kt:81`), but stored rows are never checked again.
- The mapper reads the stored column (`ReferenceJdbcAdapters.kt:182`). New books copy it (`ChartBuilder.kt:206`).

**Failure scenario.** A new PK, DK or BASE company on the published chart reaches Review and go live.

1. Accounts 1490 (`INVENTORY_PROVISION`) and 2960 (`ACCRUED_PURCHASES`), and V85's role accounts, are offered as *optional* (`ChartBuilder.kt:105`).
2. They can be switched off at setup: `ChartBuilder.kt:178` and `GoLiveService.kt:225` check only `isSystem`. `ChartService.kt:501` passes them before go-live too.
3. Both roles have `required=false` in `account-roles.csv`, so `REQUIRED_ROLE_UNLINKED` (`GoLiveService.kt:245-255`) does not catch it.
4. The result is a current role mapping that points at an INACTIVE account.

A second, smaller effect: `defaultLike` (`ChartService.kt:292`) and SIE import (`SieMappingRules.kt:168`) may pick a role account as the model for a new account.

**Impact.** Fail-closed, not a silent misposting. A later INV-5 write-down or PUR-11 accrual would hit an inactive account and be refused. After go-live, deactivating the account is blocked by `ACCOUNT_HAS_ROLE` (`ChartService.kt:429-433`). Rights are not widened. The impact is a rule break (Spec §6.4) and a setup trap.

**Fix.** Add a backlog row, due before INV-5 or PUR-11 consume these roles: "ACC-ISSYSTEM-ROLES". It needs:

- a forward migration: `UPDATE coa_template_accounts SET is_system = true WHERE role_code IS NOT NULL AND NOT is_system` on PUBLISHED templates;
- the same fix on company `accounts` rows that have a current role mapping, are untouched, and were built from a template, plus a pre-go-live guard that refuses switching off any account with a current role mapping;
- a database test asserting `is_system = deriveIsSystem(...)` over all published template rows.

It is not fixed in this PR because it predates #145 (V85), this PR is tests and docs only, and it needs its own migration number and risk review.

### LOW-1: the helper pins the defect

`Inventory2026_6Delta.kt:32` states that the stored `is_system` is not touched, and `PakistanLayouts2026_5Test.kt:49` compares `isSystem` exactly. When MEDIUM-1 is fixed, this test turns red on purpose.

**Fix.** Mention it in the backlog row so the fixer updates `applied()` (`isSystem = deriveIsSystem(...)`) in the same commit. No action now.

### LOW-2: the App copy of the units fixture

The report notes that the App may keep a copy of `units-of-measure.json` (cross-repo). If so, the App's copy still lists 30 units.

**Fix.** The App lead checks for and updates the copy, or adds a neighbour row. This does not block the BackEnd merge.
