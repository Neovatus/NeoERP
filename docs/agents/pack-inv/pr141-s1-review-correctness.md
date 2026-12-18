# PR #141 S1 (UNITS-REF): correctness seat review

**FIX** (one MEDIUM, three LOW; all small, docs and test only, no data or code-path change).

Read at BE `origin/pack/pack-inv` `93adbb109` (fetched 2026-12-18), diff `origin/develop...origin/pack/pack-inv`.
Commits: red `5140b286a`, green `2dc3d5561`, fixtures `2ccb4d121`, report `93adbb109`. Spec: BE
`docs/agents/pack-inv/define.md` §4.1, §4.2, §5 S1, §7; WS `docs/agents/pack-inv/verdict-oldmac.md` (Re-check, N1, N2);
BE `docs/agents/inventory/inv-1-define.md` D6. Read only, no Gradle; data compared with a Python script over the
`git show` bytes.

## Findings

### MEDIUM

**M1. The rule-11 exception is not written as N1 says, and the unit parity test does not enforce what N1 adds.**
- N1 (WS `verdict-oldmac.md:263-270`) asks for three points. Two are in: the parity test stands in until S3, and the
  lockstep test comes with S3. The third is missing: "No other BASE release may add a role or unit before S3 merges."
  It is absent from `docs/agents/pack-inv/define.md:476-482` and from `shared/reference-pack/README.md:47-48` (the
  "Adding a release" steps at `:50-55` do not say it either).
- The test does not hold the line for units either.
  - At `SharedReferenceParityDatabaseTest.kt:48-49`, the expected difference is computed from the reference itself:
    every unit whose code matches `X[A-Z0-9]{2}`.
  - So a BASE 2026.7 that adds a new X-code before S3 still passes. Only a non-X unit or a new role fails.
  - The report claims "difference exactly the 8 Rec 21 codes" (`s1-report.md:32`). That is true of the 2026.6 data,
    not of the test.
- Roles are held exactly (literal set at `:32`).
- **Fix:**
  - Add the sentence to rule 11 (`define.md:482`) and to README `:47-48`.
  - In the test, replace the derived `packaging` set with the literal eight codes
    (`setOf("XBX","XCT","XPK","XBG","XBO","XCX","XRO","XPX")`).

### LOW

**L1. Test 3 checks "never deleted" but not "never reused".**
- Define §5 S1 test 3 says "units, roles, slots: never deleted, never reused", and §7 rule 4 says "never reused with
  another meaning".
- `ReferencePackReleaseTest.kt:59-69` compares only key sets across BASE releases.
  - A later release could change a role's `allowed_types`, `normal_balance` or `control_kind` under the same code and
    still pass.
  - It is trivially green today (one release), so nothing is wrong yet.
- **Fix:** in the same `zipWithNext`, also list roles whose (`allowed_types`, `normal_balance`, `control_kind`,
  `needed_from`) changed. Units and slot rows are covered by the key check. Keep one assertion.

**L2. The README misstates the copied provenance.**
- `shared/reference-pack/README.md:24` says rows copied from Accounts "keep their 2026.2 source and evidence".
- For the 77 copied roles this is not so:
  - `source` was reworded from the product name + "structure" to "Accounts 2026.2 role structure";
  - 17 `posted_by` values were reworded to "Accounts modules".
- The report states this correctly (`s1-report.md`, "Copied provenance text"). Units and role countries do keep
  their source and evidence byte-equal (checked).
- **Fix:** say "units and role countries keep their 2026.2 source and evidence; the copied roles' `source` reads
  'Accounts 2026.2 role structure' (2026.2 named the product)".

**L3. The parity test has no class floor line.**
- `scripts/verify-test-floor.txt:135-138` pins the two reference-pack classes. Nothing pins
  `SharedReferenceParityDatabaseTest`, which is the only stand-in for lockstep until S3 (N1).
- **Fix:** add `:services:accounts-service class=com.neovatus.accounts.infrastructure.persistence.reference.SharedReferenceParityDatabaseTest`
  with a one-line reason.

### INFO

- **I1. Pins can be co-edited.** Nothing stops one PR from changing a release and its pin line together
  (`reference-pack-checksums.txt:2`, "never changed"). This is the same model as Accounts' frozen packs and
  `GoldenReleaseTest`; the RISK path (two seats) is the guard. No change asked.
- **I2. Role countries are not parity-checked.**
  - Accounts has `accounts.account_role_countries` (`packs/2026.2/schema.sql:26`, read at
    `ReferenceJdbcAdapters.kt:78`). The parity test does not compare it.
  - The Define only asks for roles and units (tests 11, 12). The 12 rows are byte-equal to 2026.2 apart from the added
    common columns (checked).
  - S3 should cover this table when Accounts switches.
- **I3. Red holds main code.** The red commit carries main code besides tests: stubs, the Inventory bean (identical to
  green) and build wiring. This is needed to compile; the report says so.
- **I4. `allowed_types` order.** The order differs from 2026.2 for `DISCOUNT_GIVEN` and `SALES_TAX_SETTLEMENT`. This is
  set-equal; the parity test sorts it, and S3's loader should compare it as a set too.
- **I5. `CLEARING` is a legal value.** `ReferenceControlKind` has `CLEARING`, which Define F8 omits. It is correct:
  `packs/2026.2/schema.sql:18` widened the CHECK to include it. No role uses it.

## Check by check

### 1. Done rows and red tests
- **All 13 tests exist**, plus two extra ones. Each has a single assertion.
- **Each red failure is honest.**
  - The stubs at `5140b286a` return empty lists and no release, and `load()` does not throw.
  - Tests 1-8, 11, 12 and the classpath test therefore fail on their assertions.
  - Test 13 fails because the context starts.
  - Test 2b fails because it finds 0 read mismatches, not 2.
- **The arithmetic matches the report.** 12 + 1 + 2 + 17 = 32 run; 10 + 1 + 2 = 13 failed.
- **Tests 9 and 10 pass in red by design**, as guards. Both can fail: 9 on any jar beyond stdlib, annotations and
  pack-core; 10 on any unit or role CSV outside 2026.1 and 2026.2.
- **Test 13 is real.**
  - `ClasspathPackSource.read` uses `getResourceAsStream` (`PackSource.kt:27`), so the overriding loader is the path
    the bean reads.
  - The assertion walks to the root cause and checks for `SHA256_MISMATCH`.
- **The done rows are met**, except M1's "parity proven" for units, which is only partly proven.

### 2. Data
- **Units: 38.**
  - The first 30 are byte-equal to `packs/2026.2/units-of-measure.csv` in code, name, `name_local`, `sort_order`,
    source, evidence and check state.
  - The 8 additions are XBX, XCT, XPK, XBG, XBO, XCX, XRO, XPX, at sort 31-38.
- **Rec 20/21 codes: verified online 2026-12-18.**
  - Source: the Peppol code list UNECERec20, https://docs.peppol.eu/poacc/billing/3.0/codelist/UNECERec20/. Its title
    is "Recommendation 20, including Recommendation 21 codes - prefixed with X", Revision 11e.
  - XBX "Box", XCT "Carton", XPK "Package", XBG "Bag", XBO "Bottle, non-protected, cylindrical", XCX "Can,
    cylindrical", XRO "Roll", XPX "Pallet". All eight match, and the `notes` for XBO and XCX quote the list names.
  - Read through the fetch tool, not on UNECE's own Rec 21 file.
- **Roles: 81.**
  - 77 come from 2026.2, with every attribute equal; `control` `none` became `NONE`, and the reorders are listed in I4.
  - `PREPAID_COST` and `DEFERRED_INCOME` equal V85 (`V85__spreading_pack_roles.sql:14-22`: A3, ASSET/DEBIT and
    LIABILITY/CREDIT, NONE, sort 78/79).
  - `INVENTORY_PROVISION` is ASSET, CREDIT, NONE, INV, not required, sort 80, posted by "Inventory".
  - `ACCRUED_PURCHASES` is LIABILITY, CREDIT, NONE, PUR, not required, sort 81, posted by "Purchasing, Accounts".
  - `payee_tag` is NONE on all four, as Define §4.2 says.
  - `sort_order` runs 1-81 with no duplicates.
- **Role countries: 12**, equal to 2026.2.
- **Slot rows: 8**, equal to Define §4.2: one default per slot, and `needs_stock` true for INVENTORY, COGS,
  ADJUSTMENT, PRICE_VARIANCE and WRITE_DOWN.
- **IAS citations are apt:** IAS 2.9 and 2.28-2.33 (lower of cost and NRV; write-downs) and IAS 37.11(b) (accruals
  for goods received, not invoiced). They are rightly not claimed as "read".

### 3. Pack rules
- **2026.2 is untouched.** `git diff origin/develop...origin/pack/pack-inv -- services/accounts-service/src/main` is
  empty, and there is no migration.
- **The parity test is real for roles.** It compares 8 columns plus the code against a fresh migrated database, and
  any change of value, extra role or missing role fails it. For units it is real except for X-codes (M1).
- **The start-up bean fails closed.**
  - It is an eager singleton; there is no lazy-initialization setting in inventory-service.
  - `load()` throws when `RELEASES.txt` is missing, when no release is listed, when a listed folder is missing
    (pack-core raises a manifest error), on a sha256, column or rule error, and when there is no BASE release.
  - A folder that is not listed is caught at build time by test 1.
- **Inventory never calls Accounts.** Its only new main code is `ReferencePackConfiguration`, and there is no Accounts
  URL or client in inventory main.
- **The rule-11 exception is incomplete** (M1).

### 4. Provenance
- **The reworded texts are accurate:** "Accounts 2026.2 role structure", "Accounts modules", "Accounts migration V85
  (SP-9)", and evidence "Accounts V85__spreading_pack_roles.sql".
- **None names the product.** `ProductNameInTextTest` is green per the report.
- **The README sentence is wrong** (L2).

### 5. Layering
- `shared/reference-pack` sits beside `shared/pack-core` and depends only on stdlib and pack-core. This is enforced by
  test 9 and by `explicitApi()`.
- Its API is read-only, and `write()` is refused.
- Accounts takes it as `testImplementation` only, as Define §5 S1 says.
- The risk path `shared/reference-pack/**` is added. The new `READ_EDGES` line and its two `KNOWN_FILES` edge pins
  are consistent with how the tests read outside the module.
- The placement is sensible.

### 6. Docs
- **Developer pages:** `shared/reference-pack/README.md` (new, but see M1 and L2), `docs/modules/inventory/README.md`
  and `docs/database/db-design.md` §8a.
- **User guide:** none, with the reason given: there is no screen, route or payload change.
- **Listed in the report:** yes (`s1-report.md`, "Docs pages").

## Re-check

**MERGE.** All four findings are closed. No new finding.

Read at BE `origin/pack/pack-inv` `2046fde08` (fetched again), diffed against my first read `93adbb109`. Fix round:
red `10beca253`, green `02bfea7c4`, docs `94014e129`, report `2046fde08`; `origin/develop` `1b0cc6103` merged at
`629f34a56`. No Gradle: the counts are the builder's.

| Finding | Status | Evidence |
|---|---|---|
| M1 rule 11 text | Closed | `docs/agents/pack-inv/define.md:483-484` adds N1's sentence: "No other BASE release may add a role or a unit before S3 merges". README `shared/reference-pack/README.md:49-51` (rule) and `:61` (step 0 of "Adding a release") |
| M1 exact codes | Closed | `SharedReferenceParityDatabaseTest.kt:50-51` asserts against `PACKAGING` = the literal eight codes (`:56`), no longer derived from the X pattern. Any other added unit, X-code or not, now fails |
| L1 never reused | Closed | `ReferencePackTestSupport.kt` `codeProblems` / `meaningChanges` compare each role's `allowed_types` (as a set), `normal_balance`, `control_kind` and `needed_from` across consecutive BASE releases. Green proof `ReferencePackReleaseTest.aRoleReusedWithAnotherMeaningInALaterReleaseIsCaught` (planted 2026.7 flips `ACCRUED_PURCHASES` to DEBIT) |
| L2 README provenance | Closed | `shared/reference-pack/README.md:23-26` now matches the data |
| L3 floor line | Closed | `scripts/verify-test-floor.txt` adds `:services:accounts-service class=…SharedReferenceParityDatabaseTest` and `:services:inventory-service class=…ReferencePackStartupTest` |

**Beyond my findings, checked:**
- **Slot rules now run at load.** They moved to `ReferencePackLoader.validate` and `SlotRules`: fit, one default per
  slot, `needs_stock`. Three planted-refusal tests cover them. They match Define §4.2 and the earlier test 6/7 logic,
  and now fail Inventory's start-up too.
- **Main code is class-path only.** The architecture rule now refuses `java.io.File`, `java.nio.file` and
  `DirectoryPackSource`, with its own test.
- **The real Inventory context holds the reference.** `InventoryStartupTest.theContextHoldsTheSharedReference` checks
  that the real Inventory context holds the bean with BASE 2026.6.
- **The parity test is a risk path** (`docs/risk-paths.txt`).

**Release data and pins are unchanged.** There is no diff under `shared/reference-pack/src/main/resources` or
`src/test/resources` since `93adbb109`.

**`KNOWN_FILES` is re-pinned** (`scripts/risk-check.sh:492-493`). Both pins equal the current blob SHAs:
`eefc37b0…` and `8d0dfc1f…`.

**The develop merge broke nothing here:**
- `git merge-tree 93adbb109 1b0cc6103` is clean.
- The merge (NEEDS-1.1, #139) touches no Accounts main code, Inventory, `src/main/resources`, settings, floor or
  risk-check file.
- `git diff 1b0cc6103 origin/pack/pack-inv` lists only this PR's own files.
- The merge's `docs/risk-paths.txt` lines (NEEDS-1.1) sit apart from this PR's lines.
