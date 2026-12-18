# PR #145 PACK-INV S3: security and gate seat

**MERGE-READY-EXCEPT-SE**

I found no HIGH or MEDIUM issue. The only thing blocking the merge is the SE `INVENTORY_PROVISION` row, which waits for BAS 2026 (`seProvisionAccountAwaitsBas2026Quote` fails on purpose). The three LOW items below can go into that same SE round.

- **Scope:** `origin/develop` `d71a9b4af` ... `origin/pack/pack-inv-s3` `7f2d9c816` (7 commits, 30 files).
- **Method:** read only, through `git show origin/pack/pack-inv-s3:<path>`. No Gradle, no scripts, branch not switched.
- **Inputs:** `docs/agents/pack-inv/define.md` §4.4, §4.7, §5 S3 and §7 rules 6, 9, 11 and 12; the builder's `docs/agents/pack-inv/s3-report.md`.

## 1. Gates: nothing got weaker (proof)

| Gate | develop | S3 head | Verdict |
|---|---|---|---|
| `docs/risk-paths.txt` | `.../reference/SharedReferenceParityDatabaseTest.kt` | That line is removed with the file. It is replaced by `.../pack/PackLoaderDatabaseTest.kt`, `.../pack/ReferencePackLockstepTest.kt` and `.../pack/Pack2026_6MigrationTest.kt` (`docs/risk-paths.txt:340-343`). No other glob is touched. | Moved and added; nothing dropped |
| Risk cover of the new main code | — | `V99__…kt` is covered by `services/**/migration/**`. `Pack2026_6Inventory.kt` and `HashLockedRelease.kt` are covered by `services/accounts-service/src/main/kotlin/com/neovatus/accounts/infrastructure/persistence/**`. `packs/2026.6/**` is covered by `services/*/src/main/resources/**`. `build.gradle.kts` is covered by `**/build.gradle.kts`. `ReferencePack.kt` is covered by `shared/reference-pack/**`. | Covered |
| `scripts/verify-test-floor.txt` | The parity test class line | Three class lines replace it: loader, lockstep and the V99 migration test (`:141-143`). `min_tests` is unchanged. | Stronger: one class became three |
| Red commit `aeab1db41` | — | The deletion and both replacement tests, with their risk and floor lines, are all in this one commit (checked with `git show --stat`), so no commit is left without a drift guard. `Pack2026_6MigrationTest` became a risk path in `c639364d6`. | OK |
| `KNOWN_FILES` (`06e8a896f`) | 3 pins | The new pins equal the head blobs (`82bc989b`, `23b24394`, `41f119ce`). The kind on each is unchanged (`full`, `data`, `data`). The diffs are only the head version (98 → 99), the counts (30 → 38, 79 → 81) and comments: 6 lines added, 5 removed. | OK |
| Drift guard: semantics | Parity: tables equal the newest BASE release, minus a named exception list (2 roles, 8 units) | `PackLoaderDatabaseTest`: tables equal the release in `reference_releases`, and the recorded sha equals that release's manifest sha. A missing record fails the test (the `true` / non-empty element). `ReferencePackLockstepTest`: newest BASE release = recorded release. Together, tables = newest BASE release with **no exception list**. | Stronger |
| Count-raised tests | `BudgetRulesApiTest` 30, `PlatformChartTemplatesTest` 79, `RoleMappingApiTest` 71, `PackLoaderTest` 79 | 38, 81, 73, 81. Every one is still an exact `assertEquals` (+8 units, +2 roles). `AccountsServiceContextTest` head 98 → 99. | Not loosened |
| `DimensionRulesMigrationTest` | Migrates to the head | Migrates to `"98"` (`DimensionRulesMigrationTest.kt:60`) | **Narrowed** (LOW-1) |

## 2. Supply chain and integrity: OK

- **Named load, classpath only.** `ReferencePack.loadBaseRelease`:
  - accepts a name only if it parses as `YYYY.N` (`ReferencePack.kt:82`), which rules out path tricks;
  - reads through pack-core `ClasspathPackSource`, which refuses `..`, absolute paths and backslashes and bounds the read size (`PackSource.kt`);
  - verifies the manifest, the sha256 of every file, the columns and the module rules before it returns anything (`PackReader.kt:25-93`), so a failure at any stage throws and nothing half-loads.
- **Pinned bytes.** V99 then requires `releaseSha256 == reference.csv manifest_sha256` (`Pack2026_6Inventory.kt:43-45`). That line is inside the hash-locked delta, and the delta's checksum is the Flyway checksum (`V99…kt:17`). S1's `reference-pack-checksums.txt` also pins the shared release. A shadowing jar or changed bytes therefore stop V99.
- **No partial writes.** V99 runs in a single transaction (`require(!c.autoCommit)`, line 38), and the DDL is transactional, so any `check` failure after the first insert rolls everything back.
- **No new runtime risk.** `reference-pack` depends only on `pack-core` and the stdlib. Neither module uses networking, `Class.forName` or reflective access in main code (grep found only a `KClass` import in `PackRow.kt`). The new `implementation` dependency adds no runtime fetch and no reflection. `Class.forName` appears only in `Pack2026_6Test`.

## 3. Tenancy and money: OK

- **`reference_releases`.** This is platform data with no company column (`Pack2026_6Inventory.kt:49-59`).
  - Accounts has no RLS at all (isolation is app-level `CompanyTenantScope`), and Define §4.7 sets this table's grants to match the reference tables'.
  - No API path writes it, and V99 is its only writer. See INFO-1 for optional hardening.
- **Mappings stay inside one company.**
  - `companyRoles` joins `accounts a ON a.company_id = s.company_id` (`:182`).
  - `itemTag` inserts with `a.company_id = m.company_id` (`:217`).
  - The write-through matches rules on `r.company_id = a.company_id` (`:233-239`).
  - No statement can pair one company's setup, mapping or rule with another company's account.
- **Live books.**
  - Only inserts: role mappings (role and account both not currently mapped, so the partial unique indexes hold) and PACK `item` rows (skipped when any `item` row exists).
  - One in-place update: `accounts.allowed_dimensions` gains `item` on the accounts mapped to the three cost roles. Define §4.4 item 4 allows this explicitly. Test 10 proves `item` lands nowhere else.
  - No deletes and no update to mappings or rules. Posted journals are untouched.
- **Audit.** Mapping rows carry `changed_by 'system'`, `'System'` and reason `'PACK-INV 2026.6 pack role'`, and the history is append-only (supersede). PACK rows carry `source 'PACK'` and `created_at`. Nothing earlier is overwritten. Like V80 and V85, the migration writes no outbox events.
- **Locks.** `SHARE ROW EXCLUSIVE` is taken on the five tables that the checks read and the writes depend on (`:48`).

## 4. Rights side of `item`: no new path

S3 opens no path that accepts an item id. Spot-checks:

- `PostingLineCommand` (`Posting.kt:18-48`), `ExtraDimensions` (`DimensionValues.kt:116`) and `DraftLineInput` (`JournalModels.kt:50`) have no item field. The tripwire `Pack2026_6Test.noPostingLineCarriesAnItemUntilAccItemLines` pins this.
- These call `refuseUnsupported(itemAllowed = false)`: journals (`JournalBodies.kt:78`), recurring (`RecurringBodies.kt:125`), machine postings (`MachinePostingService.kt:265`), receipts and payments (`ReceiptBodies.kt:122/147`, `PaymentBodies.kt:126/210`) and write-offs (`WriteOffController.kt:98`).
- The allocation `fixedDimensions` parser has a closed key set with no `itemId` (`AllocationBodies.kt:508-518`).

The only pre-existing exception is in INFO-3.

## 5. Readable text: clean

The added lines contain no product name in shipped text. The builder's report names the App repo, which is internal and acceptable. There are no secrets and no personal data: the system actor is `'System'`, and the rest is codes, numbers and IAS citations.

## Findings

### LOW-1: the head-level invariant that rules match columns no longer runs over migrated books

- **Where:** `services/accounts-service/src/test/kotlin/com/neovatus/accounts/infrastructure/persistence/rules/DimensionRulesMigrationTest.kt:60` (migrates to `"98"`), with its checks at `:62` and `:66`.
- **What changed:**
  - Before, this test migrated existing books from V79 to the head. It asserted three things: (a) no column changed, (b) the PACK rows equal each column, and (c) the resolver result equals the column for every account.
  - Stopping at V98 was right for (a), since V99 adds `item` on purpose. But it also dropped (b) and (c) for books migrated through V99.
  - `Pack2026_6MigrationTest` checks only accounts 4390/4395/4396 (NO, DK, new NO). Test 10 checks only that `item` stays off other accounts.
- **Scenario:** a later edit to the write-through `WHERE` clause (`Pack2026_6Inventory.kt:228-240`), for example one that drops the range-rule `NOT EXISTS`, could leave an account whose column disagrees with the resolver on some companies. No test would fail.
- **Fix:** add two assertions to the `Pack2026_6MigrationTest` world, which is a risk path and a floor class:
  1. Snapshot every account's `allowed_dimensions` before V99. Assert it is equal afterwards, except the accounts mapped to the three roles, which gain exactly `item`.
  2. Assert that the resolver (rows plus range rules) equals the column for every account of all six companies, DK's company `NOT_ALLOWED` included.

### LOW-2: the account-side mapping guard has no test

- **Where:** `Pack2026_6Inventory.kt:184-185`, the `OR m.account_id = a.id` condition.
- **Scenario:** a company whose 2960 already holds another current role must get no `ACCRUED_PURCHASES` mapping. If that condition is lost in an edit, V99 hits the partial unique index (one account, at most one current role) on a production database. Flyway then fails and Accounts does not start. This fails closed, but it would stop the deploy. Test 5 covers a renumbered account, another type and a control kind, but not an account that is already mapped.
- **Fix:** in the `Pack2026_6MigrationTest` world, map one company's 2960 to another role before V99. Assert there is no `ACCRUED_PURCHASES` mapping and the existing mapping is unchanged.

### LOW-3: companies left alone are not listed (Define §7 rule 6)

- **Where:** `Pack2026_6Inventory.kt:169-191`.
- **What the rule says:** company-owned rows change only where untouched, and "others are left alone and listed". V99 skips the renumbered, retyped, control-kind and already-mapped cases silently. The same gap applies to the item tag skipped where a company has its own `item` rule.
- **Scenario:** after the production run, nobody can tell which companies lack `INVENTORY_PROVISION`. The first sign is INV-5's `ROLE_UNMAPPED`.
- **Fix:** after each `companyRoles` call, log the count and the company ids (UUIDs, not personal data) of setups on that template that got no mapping, through the Flyway logger or stdout. Or give the listing query in the release note.

### INFO-1: `reference_releases` is writable by the app role (by design)

- **Where:** `Pack2026_6Inventory.kt:49-59`, plus the default privileges in `infra/postgres/initdb/accounts-runtime-role.psql:89`.
- **Detail:** `neoerp_accounts_app` gets SELECT, INSERT, UPDATE and DELETE on the new table. This matches Define §4.7 ("the reference tables' grants") and `account_roles`. No code path writes the table and no tenant can reach it.
- **Optional hardening:** only migrations write this table, so it could follow the V92/V94 pattern. In V99, `REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON accounts.reference_releases FROM neoerp_accounts_app` (guarded on the role existing), and re-assert it in the role template.

### INFO-2: the Flyway checksum covers the delta bytes, not the writer code

- **Where:** `V99__pack_inventory_chart_2026_6.kt:17`.
- **Detail:** this follows the V42-V48 pattern. The writer sits under the `infrastructure/persistence/**` risk glob, so any edit to it is RISK with two reviews, and rule 9 freezes applied migrations. V78 goes further and XORs a `GUARD_VERSION` into the checksum, so an edit made after V99 has run shows up as a validate error on databases that already applied it.
- **Optional:** adopt the V78 pattern now, while V99 is still unapplied.

### INFO-3: document lines store an item id that nothing checks (pre-existing, not S3)

- **Where:** `BillBodies.kt:230` and `ReceivablesBodies.kt:380` pass `itemAllowed = true`. `BillRules.kt:228` and `ArDocumentRules.kt:220` then store `itemId` on the document line with no company or existence check (`ITEM_INVALID` appears only in `WireDimensions.kt:92`).
- **Effect:** no ledger effect. The id never reaches a posting line (see the tripwire), and S3 does not change this path.
- **Scenario:** a bill line can hold another company's item id or a random UUID as inert data. The danger is ACC-ITEM-LINES: if it passes document `item_id` into postings without a check, that unchecked id reaches the ledger.
- **Fix:** add "check the item id on document lines (company and existence) before it reaches a posting" to the ACC-ITEM-LINES backlog row, next to the three dimension checks the tripwire already names.

### INFO-4: the next lockstep release must change `recorded()`

- **Where:** `PackLoaderDatabaseTest.kt:46-51`.
- **Detail:** the query takes `.single()` over the BASE rows. Once a later migration records BASE 2026.7, both drift guards fail until `recorded()` picks the newest row. Compare as `ReleaseName`, not as text, because "2026.10" sorts before "2026.9" as a string. This fails closed and weakens nothing today.

### INFO-5: the wording "No chart write on live books"

- **Where:** `docs/api/accounts-packs-2026-2.md:1357`, `packs/2026.6/inventory/notes.md:8` and the KDoc at `Pack2026_6Inventory.kt:15`.
- **Detail:** the sentence sits next to the item write-through, which does update `accounts.allowed_dimensions` on live books, as Define §4.4 item 4 allows. "No new account on live books" says what is meant. If `notes.md` is changed in the SE round, the manifest must be re-hashed in that round too.

### INFO-6: what "untouched" covers

The guard checks the number, ACTIVE status, an allowed type, control kind `NONE` and that nothing is mapped. It does not compare the account name, so a renamed account of the same type still gets the mapping. This matches Define §4.4 item 3 and V85, and is noted only for the money reviewers. Companies are also matched by template **code** (any version), where V85 matched the exact `chart_template_id`. The guards above bound this.

## Re-check 1

**MERGE**, with one merge step: `docs/risk-paths.txt` conflicts with develop (see below).

- **Scope:** the fix round `7f2d9c816..1ac001150` (7 commits, 17 files). Read only, no Gradle.
- **Merge check:** `git merge-tree` against develop `88c6db292`, which includes #143.

### Earlier findings

| Finding | Status | Evidence |
|---|---|---|
| LOW-1: whole-chart dimension check after V99 | **Closed** | `DimensionRulesMigrationTest` checks V80 at V98 as before, then migrates to the head. It asserts that V99 changed at least one column, that a column changes only on an account mapped to `COGS`, `INVENTORY_ADJUSTMENT` or `PURCHASE_PRICE_VARIANCE`, and only by adding `item`. It then re-runs `assertResolvedEqualsColumn` over every account of every company. Accounts the tag should have reached but missed are still caught by test 8 in `Pack2026_6MigrationTest`. |
| LOW-2: account that already holds a role | **Closed** | The `NO_MAPPED` world moves `DEFERRED_INCOME` onto 2960 before V99. `anAccountTheCompanyAddedOrMappedElsewhereGetsNoRole` asserts there is no `ACCRUED_PURCHASES` mapping and that 2960 keeps `DEFERRED_INCOME`. It also covers a company-added 2960 (`template_ref` NULL) through `NO_ADDED`. |
| LOW-3: companies left alone are listed | **Closed** | `Pack2026_6Inventory.leftAlone` gives two kinds of line: `<role> <chart> <company>` for each setup on a mapped chart with no current mapping of the role, and `item <company> <account>` where the company's own rule kept the tag off. V99 logs a count, then one line per entry (`V99…kt:21-26`). Only ids are logged, no personal data. `v99ListsTheCompaniesItLeftAlone` pins the exact set, so its logic is in a risk-path test. The query only reads and runs inside V99's transaction. |
| INFO-5: wording | Closed | Now "No new account on live books" (`notes.md`, `Pack2026_6Inventory.kt` KDoc). |
| INFO-1 to INFO-4, INFO-6 | Open, as before | Optional. None of them blocks the merge. |

### New in the fix round

**Wider lock: no new risk.**
- The lock now adds `accounts_setups`, `accounts` and `coa_template_accounts` in `SHARE ROW EXCLUSIVE` mode. Reads still run; only writes wait.
- All tables are locked in one statement, at the start of the transaction.
- It matches the 2026.4 and 2026.5 migrations. It closes the gap between the checks and the writes for the new template-ref and subtype guard and for the 1469 insert.
- At deploy, the worst case is that V99 waits on a long write transaction, or deadlocks and aborts. Either way the transaction rolls back whole and Flyway retries on the next start.

**Role-country check: no new risk.**
- `roleCountries` only reads `account_role_countries` and checks it equals the release. On any drift, V99 stops (fail closed).
- `PackLoaderDatabaseTest` now compares role countries too, which makes the drift guard stronger.

**Stricter mapping guard.**
- `companyRoles` now requires `a.template_ref = <the company's own chart code@version>:<number>` and `a.subtype` = the published row's subtype.
- Company-added, imported or reshaped accounts can no longer get the role; they are listed instead.
- Company scope is unchanged (`a.company_id = s.company_id`).

**SE 1469 goes through the template only.**
- `templateAccounts` inserts only into `accounts.coa_template_accounts`, on the **PUBLISHED SE** template. The row is copied from the PUBLISHED BASE 1490: role NULL, standard account NULL, empty SRU, its own SIE type and source, `UNCHECKED`.
- The insert requires the parent header to exist in SE and the number to be free, and stops V99 unless exactly one row is inserted.
- No migration and no code path puts a template insert into company charts: the only trigger is V80's `AFTER INSERT ON accounts.accounts`.
- Existing SE books get no new account. They appear on the left-alone list and get the mapping once they add 1469.
- New SE books get 1469 mapped and no 1490 (`aNewSeCompanyGetsTheProvisionOn1469AndNo1490`). This follows V85's NO 1749 precedent.
- `template-accounts.csv` is a fifth file in the delta, so the delta's checksum, and with it V99's Flyway checksum, covers it. `theDeltaManifestIsHashLocked` covers it as well.

**Item tripwire.** `PreparedLine` (`PostingValidator.kt:121`) was added to the list of types that must have no item field. That makes the tripwire stronger.

### Gates in the fix round

Nothing was weakened:
- `docs/risk-paths.txt` and `scripts/verify-test-floor.txt` are unchanged in the fix round.
- `risk-check.sh`: one re-pin. `PlatformChartTemplatesTest` stays `data`, and its blob `d1a0fe48` equals the head blob. Its only change is SE 274 → 275 plus a comment.
- `CreateBooksTest`: exact counts raised (274 → 275, 207 → 208), since V99 adds SE 1469.
- The failing placeholder `seProvisionAccountAwaitsBas2026Quote` is replaced by a real assertion that includes SE.
- Product name, secrets and personal data: none in shipped text. The new row P-41 in `hosting-and-go-live-requirements.md` is internal ops text.

### Merge step (required): resolve `docs/risk-paths.txt` against develop

`git merge-tree` against develop `88c6db292` shows a conflict in `docs/risk-paths.txt` only. `verify-test-floor.txt`, `risk-check.sh`, `README.md` and `ReferencePack.kt` merge cleanly, and the merged floor keeps all S2 and S3 class lines (`:141-150`).

The merged `ReferencePack.load` reads BASE first. `loadBaseRelease` still loads BASE alone, and `baseRelease` stays 2026.6, so the lockstep holds.

The resolution must:
1. **drop** the `SharedReferenceParityDatabaseTest` line, since the file is gone (otherwise `risk-check.sh --unmatched-globs` exits 1);
2. **keep** S2's `services/accounts-service/src/test/kotlin/com/neovatus/accounts/infrastructure/persistence/reference/TaxClassCodesDatabaseTest.kt`;
3. **keep** S3's `.../pack/PackLoaderDatabaseTest.kt`, `.../pack/ReferencePackLockstepTest.kt` and `.../pack/Pack2026_6MigrationTest.kt`.

Then, on the merged head:
- run `risk-check.sh` (rc 0), `--unmatched-globs` (rc 0) and `risk-check-test.sh`;
- run the targeted Accounts `*Pack*`, `*TaxClassCodes*` and `*DimensionRule*` tests and the `:shared:reference-pack` tests. Both #143 and S3 change `ReferencePack.kt`, and S2's `TaxClassCodesDatabaseTest` now runs on a database with V99.

### Re-check INFO

The new head-level checks for LOW-1 live in `DimensionRulesMigrationTest`, which is neither a risk path nor a floor class. The left-alone and guard tests do sit in the gated `Pack2026_6MigrationTest`. Optional: add `DimensionRulesMigrationTest` to `docs/risk-paths.txt`, with a floor class line if it must always run (a floor class must be a risk path), or move the head assertion into the gated test.
