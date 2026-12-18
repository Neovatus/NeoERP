FIX

# BE PR #141 S1 (UNITS-REF): security, money and gate seat

Reviewer: Claude (Opus), security, money and gate seat, fresh read
Reviewed: `origin/pack/pack-inv` `93adbb1097d39096d9844a0569352b24d202e7df`
Range: `870af46d81b6e20fd0e26ea974e9ba6c4e1bbadf..93adbb1097d39096d9844a0569352b24d202e7df` (merge-base with `origin/develop`)
Spec: BE `docs/agents/pack-inv/define.md` (§4.1, §4.2, §4.7, §5 S1, §7 rules 2-13)

**Verdict: FIX.** One MEDIUM, and it is small: the Accounts parity test is the only drift guard until S3, but nothing
makes it RISK or puts it on the test floor (two gate-file lines fix it). No gate rule got weaker, the money data
matches the Define, and a bad release fails closed and is never half-loaded. Everything else is LOW or INFO and can go
to a later round or S3.

## What I ran

| Run | Result |
|---|---|
| `scripts/risk-check.sh <mb>..93adbb109` | RISK, 25 paths, rc 0 (every new file is covered: `shared/reference-pack/**`, `shared/*/src/main/resources/**`, `services/inventory-service/**`, `**/*.gradle.kts`, the gate files) |
| `scripts/risk-check.sh --scope <mb>..93adbb109` | FULL only because of the gate and build files. The graph reads clean: no unknown read, no `KNOWN_FILES` complaint, so both new edge pins match their blobs at head |
| `scripts/risk-check-test.sh` at head | **171/171 passed**, exit 0 |
| Before/after on 7 sample diffs (scratch clone; old `risk-check.sh` on the merge-base, new one on head, same sample commits) | See the table below. On every sample the new result is the same or a superset of the old one |

Before/after (`--scope` modules; the RISK/NORMAL class did not change on any sample):

| Sample change | Old (develop) | New (PR) |
|---|---|---|
| new `services/org-service/src/main/resources/db/migration/V9999__x.sql` | arch, org | arch, org, **reference-pack, inventory, accounts** |
| one byte in Accounts `packs/2026.2/units-of-measure.csv` | arch, accounts, pack-core, payroll | same **+ reference-pack, inventory** |
| new `services/inventory-service/src/main/resources/x/units.csv` | arch, inventory | arch, inventory, **reference-pack, accounts** |
| `services/org-service/src/main/kotlin/.../OrgServiceApplication.kt` | arch, api-gateway, org (NORMAL) | unchanged |
| an Accounts test file already in `KNOWN_FILES` | FULL (pin) | FULL (pin), unchanged |
| `shared/reference-pack/.../units.csv` (new only) | n/a | RISK; arch, reference-pack, inventory, accounts |
| `SharedReferenceParityDatabaseTest.kt` (new only) | n/a | **NORMAL**; arch, accounts (see M1) |

## Gate files: no rule got weaker

- `scripts/risk-check.sh`: `diff` of develop against head is exactly three added lines (`:269` one `READ_EDGES` line,
  `:492-493` two `edge` pins). No line was removed or changed. A `READ_EDGES` line can only add modules to a scope; the
  two pins only let two new, blob-pinned files through the read scan, and a later edit of either is FULL again until
  re-pinned.
- The `edge` kind is right for both pins. `ReferencePackTestSupport.kt:17` reads
  `../../services/accounts-service/src/main/resources/packs` and `ReferencePackArchitectureTest.kt:26-30` walks
  `../../services` but its result depends only on `*.csv` files whose path holds `/src/main/resources/`. Both are inside
  the new glob `services/*/src/main/resources/**`, and the reader `:shared:reference-pack` is in `settings.gradle.kts`.
  Nothing else outside the module folder is read (`src/main/kotlin` and `src/main/resources/reference-packs` are its
  own).
- `docs/risk-paths.txt:310`: `shared/reference-pack/**` added. No glob was removed.
- `scripts/verify-test-floor.txt:47, 137-138`: a new module floor (12 tests, floor 11) and two `class=` lines, both covered by
  `shared/reference-pack/**`. Nothing was lowered.
- `scripts/risk-check-test.sh`: every removed line has a replacement that only adds something: the fixture includes
  `:shared:reference-pack` (`:2499`, `:2826`), the scoped-verify floor gets a `min_tests=0` line for it (`:2827`,
  fixture only), and four `modules_are` expectations gain `:shared:reference-pack` (`:2581`, `:2584`, `:2635`,
  `:2687`). No case, `has_line` or negative check was removed. Each change is forced by the new edge: risk-check
  refuses a `READ_EDGES` reader that settings does not include (so every scope case would be FULL without the
  include). The three main-resources cases and the root-literal case (where every project runs) then list the reader.
  The brief said "two scope expectations"; it is four lines in three cases, all for the same reason.
- `architecture-tests/build.gradle.kts`: one module added to `modulesWithTests` (more classes scanned). `settings.gradle.kts`,
  Inventory's `implementation` and Accounts' `testImplementation` only add edges.

## Findings

### MEDIUM

**M1. The parity test, the only drift guard until S3, is a NORMAL path and not on the floor.**
`services/accounts-service/src/test/kotlin/com/neovatus/accounts/infrastructure/persistence/reference/SharedReferenceParityDatabaseTest.kt:14`;
`docs/risk-paths.txt:308-310`; `scripts/verify-test-floor.txt:135-138`.
Define §7 rule 11 (exception N1) replaces the lockstep test with this test until S3. It is the one thing that keeps
Accounts' `account_roles`/`units_of_measure` and the shared BASE release equal. `risk-check.sh` on a sample edit of it
says **NORMAL** (table above), and no `class=` line requires it to run.
*Scenario:* a NORMAL one-seat push adds `@Disabled`, deletes it, or loosens the expected difference set (for example
`(shared.keys - table.keys)` compared to a set that also holds a changed role). A later RISK PR that changes a role in an Accounts
migration or in a new BASE release then merges with no failing test. Inventory offers a slot role whose type or balance
Accounts' table no longer has, and nothing reports it until S3's lockstep test exists. pack-core's integrity tests are
RISK and on the floor for the same reason (`docs/risk-paths.txt:302-307`, `verify-test-floor.txt:128-133`).
*Fix (two gate-file lines in this PR):* add the test file's path to `docs/risk-paths.txt` under the PACK-INV S1 comment,
and add `:services:accounts-service class=com.neovatus.accounts.infrastructure.persistence.reference.SharedReferenceParityDatabaseTest`
to `scripts/verify-test-floor.txt`. S3 removes both lines when it deletes the test and turns on the lockstep test (put
that test on the floor too).

### LOW

**L1. The slot money rules are checked in tests only, not when the release loads.**
`shared/reference-pack/src/main/kotlin/com/neovatus/referencepack/ReferencePackLoader.kt:52-55`;
`ReferencePackReleaseTest.kt:89-111`.
`validate()` checks only that a slot's role exists. Type fit (WRITE_DOWN must be ASSET/CREDIT, INVENTORY must be
ASSET/INVENTORY, the expense slots must be EXPENSE, SALES must be INCOME) and "exactly one default per slot" are test-only.
2026.6 is frozen by the pin, so today this is safe. A later BASE release that breaks a rule would still load at
Inventory start-up if the test were skipped or weakened.
*Fix:* move the fit and one-default rules into `ReferencePackLoader.validate()` as `MODULE_RULE` errors. Start-up then
refuses such a release (§7 rule 7), and the tests become the green proof.

**L2. `needs_stock` is pinned by bytes only; no rule or test checks it.**
`shared/reference-pack/src/main/resources/reference-packs/BASE/2026.6/category-slot-roles.csv`;
`ReferencePackReleaseTest.kt:89-111`.
Define §4.2 says `needs_stock` is true for INVENTORY, COGS, ADJUSTMENT, PRICE_VARIANCE and WRITE_DOWN, and false for SALES and PURCHASES.
INV-1.2 uses it to keep the stock slots (incl. the `INVENTORY_PROVISION` write-down) off non-stock items. 2026.6 is
right and frozen. A later release could flip it, or mix values within one slot, and no test would fail.
*Fix:* in the same rule set as L1, require one `needs_stock` value per slot and the Define's values per slot.

**L3. "Classpath only, no runtime fetch" is enforced for the network, not for files.**
`ReferencePackArchitectureTest.kt:51-59`.
The import allow-list takes any `java.*`, and only `java.net`, `javax`, `java.sql` (except `Connection`) and
`java.time.Clock` are refused. So `java.io.File` or `java.nio.file.*` in main code would pass, and the reference could
be read from a working-directory path at run time. Main code does not do this today (it uses only
`ClasspathPackSource`, `ReferencePack.kt:67-71`).
*Fix:* also refuse `java.io.File*`, `java.nio.file.` and `DirectoryPackSource` in main sources (tests may keep them).

**L4. Fail-closed is proven on a hand-built context only.**
`services/inventory-service/src/main/kotlin/com/neovatus/inventory/configuration/reference/ReferencePackConfiguration.kt:13-16`;
`ReferencePackStartupTest.kt:14-33`.
The start-up test builds a context from `ReferencePackConfiguration` alone. Nothing asserts that the real Inventory
context holds the `ReferencePack` bean. Nothing in S1 injects the bean yet, so a later `@Profile`, `@Lazy` or package
move would silently drop the start-up check until INV-1.2 injects it. The test is also not a floor class. The path is
RISK (`services/inventory-service/**`).
*Fix:* in an existing full-context Inventory test, assert `context.getBean(ReferencePack::class.java).baseRelease == "2026.6"`.
Add `:services:inventory-service class=...ReferencePackStartupTest` to the floor.

### INFO

- **I1. Scope cost of the new edge.** `scripts/risk-check.sh:269`. Any change to any service's main resources (every
  migration, every `application*.properties`) now also runs `:shared:reference-pack` and its dependents
  `:services:inventory-service` and `:services:accounts-service` (Accounts' Postgres suite). That is safe (a superset),
  but costly. The two tests only depend on `*.csv` paths, so the glob could be `services/*/src/main/resources/**/*.csv`
  and stay complete (the glob match is case-insensitive, so it covers more than the test's `extension == "csv"`). This
  is optional; only narrow it with a fixture case that proves the CSV path still pulls the reader.
- **I2. No runtime pin.** At start-up only pack-core's self-consistency runs (`MANIFEST.txt` sha256 against the files).
  A release whose manifest was re-hashed loads, as `aChangedByteInAPinnedReleaseIsCaughtEvenWithItsManifestUpdated`
  shows. Only the test-time pin (`reference-pack-checksums.txt`) catches it. Another jar on the class path with the same
  `reference-packs/...` names would shadow the release. This is the same level as Accounts' packs and acceptable for
  dev. A later hardening could compile the pinned release sha256 into main and compare at load.
- **I3. The pin file is append-only by review, not by machine.** `shared/reference-pack/src/test/resources/reference-pack-checksums.txt:1-4`.
  A PR that edits release bytes and the pin line together passes the tests. It is RISK (two seats), which is the
  designed guard (§7 rule 2). Test 1 keeps `BASE/2026.6` listed forever.
- **I4. Test 10 sees CSV file names only.** `ReferencePackArchitectureTest.kt:24-37`. It does not see unit or role rows
  seeded in a SQL migration (as V85 did), in JSON, or in a resources folder named `build` (pruned by `onEnter`). This
  matches the Define's wording ("no new `units`/`roles` CSV").
- **I5. 2026.2 untouched.** `git diff <mb>..head -- services/accounts-service/src/main` is empty. The existing pin
  `PackLoaderTest.kt:184` (2026.2 sha `f6dee669…`) and V12's Flyway checksum still guard the frozen folder. The
  Accounts resources are RISK (`services/*/src/main/resources/**`). `theThirtyUnitsOf2026_2AreUnchanged` compares the
  shared units with the frozen file in addition.

## Money check (no finding beyond L1, L2)

- `INVENTORY_PROVISION`: ASSET, CREDIT, `NONE`, `needed_from` INV, not required. It is offered only in WRITE_DOWN (the
  default there), matching Define §4.2 and test 8.
- `ACCRUED_PURCHASES`: LIABILITY, CREDIT, `NONE`, PUR, not required, and **in no slot**, as the Define says. If someone
  offered it in PURCHASES, test 6 would refuse it (EXPENSE only).
- The slot table equals Define §4.2 row for row: 8 rows, one default per slot, `needs_stock` true for the five stock
  slots.
- Parity: the test compares both directions (extra table rows fail through `shared.filterKeys{in table} == table`). The
  allowed difference is exactly the two roles and the eight `X..` units. An Accounts migration or a reference change
  pulls `:services:accounts-service` (its own module, or a dependent of `reference-pack`), so the test runs. The only
  gap is M1.
- Fail closed: `ReferencePack` reads every listed release and parses every row in its constructor. Any pack-core or
  rule error throws, and the Inventory bean is an eager singleton (no lazy setting in inventory-service). A broken
  release stops start-up and is never half-loaded. `ReferencePackLoader.write` throws, so nothing is written through
  pack-core.

## Supply chain, text, data

- Loaded only from the class path (`ClasspathPackSource`, safe names, bounded reads). No `java.net`. No URL in the
  module (`git grep` for `http`). The Peppol list appears only as evidence text.
- No product name in the release files or README (`git grep -i` for the product and company names: none).
  `ProductNameInTextTest` scans `shared/*/src/main/resources` CSVs, and they are not in its frozen skip-list.
- No secrets and no personal data: `checked_by`/`checked_on` are empty, and the rows hold codes, names and law
  citations only (Define §4.7).

## Re-check

**MERGE**

Reviewed: `origin/pack/pack-inv` `2046fde088f759b4541ea78654f4d2cd7c343797` (develop `1b0cc6103` merged in at
`629f34a56`). The fix round is `629f34a56..2046fde08`. I re-checked my own findings only.

| Finding | Status | Evidence |
|---|---|---|
| M1 parity test not RISK, not on the floor | **Fixed** | `docs/risk-paths.txt` lists the test's full path, with a note that S3 removes it. `scripts/verify-test-floor.txt` has `:services:accounts-service class=...SharedReferenceParityDatabaseTest`. `risk-check.sh 1b0cc6103..2046fde08` lists it as RISK. The test also now names the eight package codes exactly (`PACKAGING`), not a pattern, so any other unit added before S3 fails it. That is stricter than before |
| L1 slot rules test-only | **Fixed** | `ReferencePackLoader.validate` + `SlotRules.fits` refuse a role that does not fit its slot, a slot with no role, and a slot with zero or two defaults, all as MODULE_RULE. So a bad release stops start-up. The red-then-green proofs are `aWriteDownSlotOfferingAnExpenseRoleIsRefusedAtLoad` and `aSlotWithTwoDefaultsIsRefusedAtLoad`, which assert the exact `file:line column` |
| L2 `needs_stock` unchecked | **Fixed** | `SlotRules.needsStock`: true for every slot except SALES and PURCHASES, checked per row at load. Proof: `aStockSlotWithoutNeedsStockIsRefusedAtLoad` |
| L3 file reads allowed in main | **Fixed** | `forbidden()` and `QUALIFIED` now refuse `java.io.File*`, `java.nio.file.*` and `DirectoryPackSource`, both as imports and as qualified names. Proof: `theSourceRuleRefusesFileReadsInMainCode` (7 bad samples, 3 fine). The real main sources still pass, since `theModuleDependsOnlyOnPackCoreAndTheStdlib` uses the same rule |
| L4 fail-closed only on a hand-built context | **Fixed** | `InventoryStartupTest.theContextHoldsTheSharedReference` asserts that the real Inventory context holds the `ReferencePack` bean with BASE 2026.6. The floor now has `:services:inventory-service class=...ReferencePackStartupTest` |

**Gate files after the #139 merge.** I diffed develop `1b0cc6103` against head:
- `scripts/risk-check.sh` adds exactly the one `READ_EDGES` line and the two `edge` pins. No develop line is removed or
  changed, so every develop `KNOWN_FILES` pin survives the merge as it was.
- The two re-pinned blobs equal the files at head: `ReferencePackArchitectureTest.kt` `eefc37b0…` and
  `ReferencePackTestSupport.kt` `8d0dfc1f…` (`git rev-parse HEAD:<path>`).
- The new test-support code reads only its own release folder, a temp folder (the planted copies) and Accounts'
  `packs` folder, so `edge` is still the right kind.
- `docs/risk-paths.txt`, `verify-test-floor.txt` (floor raised 11 to 16 for 17 tests; four `class=` lines) and the
  build files only add lines.
- `risk-check-test.sh` is the same as on `93adbb109`.

So the re-pin is honest and weakens nothing.

**Runs at `2046fde08`** (my own, in a scratch clone):

| Run | Result |
|---|---|
| `risk-check.sh 1b0cc6103..2046fde08` | RISK; the parity test is listed |
| `risk-check.sh --scope` | FULL (gate and build files); the graph reads clean, with no `KNOWN_FILES` or unknown-read complaint |
| `risk-check.sh --unmatched-globs` | every glob matches, exit 0 |
| `risk-check-test.sh` | **171/171 passed**, exit 0 |

**INFO (new, no action):** the "no role" and "no default" checks run only when the slot file has rows
(`if (slots.isNotEmpty())`). A BASE release with a header-only `category-slot-roles.csv` would load and offer no slot
role. That fails safe, because nothing can be picked, so it is not a money risk. I1 and I2 stay as written; the
builder recorded them as not done.
