# PR #143 PACK-INV S2: security, money and gate seat

**FIX**

There is one MEDIUM. Fix it in the FED round, before 2026.6 freezes. Apart from that and the FED placeholder, the PR is
merge-ready.

Reviewed: `origin/develop...origin/pack/pack-inv-s2` at head `d8afc9954` (base `3589963db`), the S2 report and Define §5
S2. I read every changed code, data and gate file, plus pack-core `PackReader`. I ran the scripts in a throwaway local
clone at `d8afc9954`, so the shared checkout was not touched.

**Not reviewed:** the shared checkout is at `8829778bd`, "red 3: serial rates from the edition start; PK purchase rows
cite s.7(1)". It also has uncommitted edits to PK `MANIFEST.txt`, `schedule-serial-rates.csv`, `tax-class-codes.csv`,
the README and `PkTaxReleaseTest`. That work changes serial dates (a money item). It needs this seat's dated-lookup
check again on the final head.

## Runs

| Run | Result |
|---|---|
| `risk-check.sh 3589963db..d8afc9954` | RISK, rc 0, 35 paths |
| `risk-check.sh --scope` | FULL: gate files `docs/risk-paths.txt`, `scripts/risk-check.sh`, `scripts/verify-test-floor.txt` |
| `risk-check.sh --unmatched-globs` | every glob matches a tracked file |
| `risk-check-test.sh` | 171/171 passed, rc 0 |
| KNOWN_FILES re-pin | `git rev-parse d8afc9954:…/ReferencePackTestSupport.kt` = `7caafc3f626b…`, the same as the pin |
| READ_SCAN_ERE over every changed file | Only one hit: `ReferencePackTestSupport.kt:21` (`../../services/accounts-service/...packs`). It is unchanged from S1 and is the pinned `edge` file. The new tests and data have no hit |

## Findings

### MEDIUM-1: an empty mapping means both "no further tax by design" and "mapping missing"

**Where:**
- `shared/reference-pack/README.md:62-63`: "A profile with no rows for a class (for example EXEMPT for an unregistered
  buyer) answers none; the tax proposal (ACC-SAL-TAX) decides how it reads that."
- `ReferencePack.kt:94` uses the same "empty = none" wording.
- `PK/2026.6/tax-class-codes.csv` has no `EXEMPT,SALES,UNREGISTERED_BUYER` row. Lines 10-11 are DOMESTIC only, and
  lines 12-21 cover the other four classes.
- `TaxClassReleaseTest.kt:36` checks gaps for `TaxProfile.DOMESTIC` only.

**Scenario:** `taxClassCodes("PK", "EXEMPT", SALES, d, UNREGISTERED_BUYER)` returns `[]`. That is the same answer as a
missing, unknown or ended mapping. One example is a later PK release that ends the STANDARD UNREGISTERED_BUYER rows
(`valid_to` set). The codeProblems check does not catch this, because the key still exists. The consumer has only two
readings, and both are wrong:
- **It falls back to DOMESTIC on empty.** EXEMPT then works, but an ended or missing UNREGISTERED_BUYER row on
  STANDARD, THIRD_SCHEDULE, REDUCED or ZERO silently drops the 4 % further tax. The seller then under-collects a
  statutory tax.
- **It refuses on empty.** That is fail-closed, but every exempt sale to an unregistered buyer is blocked. That is common
  in PK retail, so builders will be pushed toward the first reading.

The pack does not let "missing" and "intentionally nothing extra" be told apart. Releases freeze at merge, so this must
be fixed now, while the cost is one row.

**Fix:**
1. Add `EXEMPT,SALES,UNREGISTERED_BUYER,,PRIMARY,PK-ST-EXEMPT,CODE_RATE,2026-01-01,…`, citing s.13(1), with no
   ADDITIONAL line. Every PK class then answers explicitly for the profile.
2. Widen the gap test to every profile per country. For each (country, profile, side) that any class of the country
   maps, every listed class needs a PRIMARY row on every date from its start. A load rule is better than a test.
3. Change the README and the KDoc to say "empty = not mapped: the consumer refuses. It never uses 0 % and never falls
   back to DOMESTIC". Put the same line in the INV-1.2 and ACC-SAL-TAX briefs.
4. Prove the fix with old FAIL / new PASS: the widened gap test fails on `d8afc9954` data.

### LOW-1: an ADDITIONAL line without a PRIMARY line is not refused

**Where:** `TaxReference.kt:92-98`. The only line rule is "empty and explicit PRIMARY are not mixed". Nothing requires an
ADDITIONAL row to be covered by a PRIMARY row on the same (class, side, profile, jurisdiction) on each of its dates. The
gap test groups by `(jurisdiction, line)` (`TaxClassReleaseTest.kt:40-44`) and checks DOMESTIC only.

**Scenario:** a later release ends or forgets the PRIMARY row of a key but keeps the ADDITIONAL row. `taxClassCodes`
then returns only `PK-ST-FURTHER`, so further tax replaces the class tax instead of adding to it. The shipped 2026.6
data is correct, because every ADDITIONAL row has a same-dated PRIMARY row.

**Fix:** add a load rule. Every date an ADDITIONAL row covers must be covered by a PRIMARY row of the same key group.
Add a fixture test (an ADDITIONAL-only key is refused) with old FAIL / new PASS.

**Consumer note:** a REDUCED PRIMARY line whose serial is "rate not set" must refuse the whole document line. It must
never post the further-tax line alone.

### LOW-2: the sale-type uniqueness check folds case differently from the match

**Where:**
- `TaxReference.kt:61` checks uniqueness with `text.lowercase()`.
- `ReferencePack.kt:125` matches with `equals(text.trim(), ignoreCase = true)`, which is JVM `equalsIgnoreCase`,
  char by char, upper then lower.

**Scenario:** some pairs differ under `lowercase()` but are equal under `equalsIgnoreCase`. Examples are Greek `σ`/`ς`,
and `İ` against `i` (`"İ".lowercase()` is two chars). Two such texts pass the load rule, and both then match one input.
`firstOrNull` picks by file order, so one input maps to two sale types. This is theoretical with today's ASCII data, but
the load rule claims a guarantee it does not give.

**Fix:** check uniqueness with the same predicate as the match: pairwise `equals(ignoreCase = true)`, or one shared
`fold()` used in both places. Or restrict sale-type text to printable ASCII. Add a fixture test.

### LOW-3: a serial amount can be negative

**Where:** `TaxReference.kt:111-120`. `rate_percent` is bounded to 0-100, but `amount` has no sign check.

**Scenario:** a typo such as `-60` loads. ACC-SAL-TAX would then compute a negative per-unit tax, which reduces the
tax due.

**Fix:** add the rule `amount.signum() <= 0 → refuse`, or `< 0` if a zero amount is meant to be legal, and add a fixture
row to `aSerialRateThatBreaksItsRulesIsRefusedAtLoad`.

### LOW-4: the light-dev-script caller scan matches a substring, so statute words trip it

**Where:** `scripts/risk-check-test.sh:1348-1353`. `git grep -F -e "$name"` with `name=gw` (from `LIGHT_GLOBS`
`scripts/gw`) over `**/src/test*/**`, `scripts/verify*`, hooks, workflows and `*-acceptance.sh`. Plain entries count
any mention as a caller.

**Scenario:** this is not a weakness. It over-matches, so no real caller is missed. The risk is what people do in
response:
- The fix here (`cb7f02169`) reworded a quoted statute phrase in a test comment. It was harmless here, because the
  release row (`schedule-serial-rates.csv`) and `TaxReferenceTypes.kt:104` keep "alongwith", and `src/main` is not
  scanned.
- The next builder may meet a statute quote in a test fixture or in `src/test/resources`, where the quote is the
  evidence. They would have to change the evidence, or be tempted to narrow the gate.
- Any test text with "gw" in a word (base64 fixtures, ids) fails the same way.

**Fix:** match the name as a token, not a substring. Use `grep -E` with
`(^|[^A-Za-z0-9_.-])(\./|scripts/)?gw([^A-Za-z0-9_.-]|$)` for plain entries, keeping "any token mention is a caller".
Add a fixture case where "alongwith" is not a caller and `./scripts/gw test` still is. This is a gate file, so it
belongs in its own RISK commit with two seats, not in this PR.

### INFO

- **I-1: the FED placeholder is a real test failure, but nothing hook-enforces it on the develop merge.**
  - `TaxClassReleaseTest.kt:190` runs in `:shared:reference-pack:test`. It is not `@Disabled`, and
    `verify-skip-allowlist.txt` is unchanged. `verify-test-floor.txt:145` makes the class run, and `verify.sh:637`
    fails on any failed test, so no `.ok`, `.scoped` or `.light` marker can be written.
  - However, `.githooks/pre-push:6-7` gates `main` and `phase/<N>` only. `develop` (D-134) is reached by a GitHub PR
    merge, and Actions are off. Before develop, the block is the PR's draft state plus the merging lead's run. The hard
    stop is the develop→main promotion, which needs a full verify on the exact SHA.
  - Keep the PR in draft and add a "do not merge" label until the FED rows are in.
- **I-2: the FED commit must remove the "until then its line changes with the release" comment**
  (`reference-pack-checksums.txt:10`) and the `# PLACEHOLDER` line (`PK/2026.6/MANIFEST.txt:2`). Otherwise the frozen
  file keeps text that invites re-pinning PK later. Removing the manifest line changes the manifest sha, so do it in
  the same commit as the final PK pin.
- **I-3: integrity holds.**
  - **Classpath only.** `ReferencePackConfiguration.kt:16` calls `ReferencePack.load(classLoader)`, which reads
    `ClasspathPackSource`. There is no network, file system or environment input.
  - **Every file is hashed and the load is all-or-nothing.** `PackReader.read` verifies every manifest entry by sha256
    before parsing, refuses unknown kinds, and requires `TAX_CLASSES` and `TAX_CLASS_CODES`. Errors from all stages are
    thrown, and `ReferencePack.load` maps every index entry before it constructs anything, so one bad release fails
    start-up and nothing is half-loaded.
  - **A partial PK release fails safe.** Without `fiscal-sale-types.csv` it is refused (`default_sale_type` is
    unlisted). Without `schedule-serial-rates.csv`, every serial reads "rate not set".
  - **No runtime pin.** The manifest sha guards against corruption, not against a self-consistent tampered or shadowing
    jar. The frozen pins are test-time (`ReferencePackReleaseTest`, floor class line). This is acceptable for
    build-time data.
- **I-4: 2026.2 and BASE are unchanged.** No path changed under `services/accounts-service/src/main`,
  `reference-packs/BASE` or `shared/pack-core`. The BASE pin line is byte-identical. `frozenMismatches` (now covering
  DK, FI, IS, NO, SE and PK as well) runs on the floor. `codeProblems` and `meaningChanges` were widened, not narrowed.
  It now also checks every country, every kind, and tax-class `kind`.
- **I-5: dated lookups are correct at the boundaries.**
  - pack-core `covers` and `KEY_OVERLAP` both treat `valid_to` as inclusive (`PackReader.kt` checkOverlaps), so two
    PRIMARY rows can never cover one date.
  - SE FOOD on 03-31, 04-01, 12-31 and 01-01 is tested.
  - A serial before 2026-07-01 returns null.
- **I-6: the absent cases are answered correctly.** An unknown country, class, serial or sale type, or an unlisted
  jurisdiction, each answers empty or null, never a default. A per-jurisdiction class asked without a jurisdiction
  answers empty (`ReferencePack.kt:106-107`). The PK services check is tested.
- **I-7: why optional keys don't collide.** The empty `jurisdiction` and `line` cells are dropped from the pack-core key
  (`PackReader.kt:140`). The keys stay distinct only because the jurisdiction pattern `^PK-[A-Z]{2,4}$`
  (`TaxReference.kt:88`) and the line enum are disjoint. Say so in a code comment, so that a later value set does not
  break it silently.
- **I-8: gates are not weakened.**
  - `risk-paths.txt` adds `TaxClassCodesDatabaseTest`.
  - The floor goes from 16 to 39 (40 tests) and adds four class lines.
  - The one KNOWN_FILES change is a re-pin of a reviewed file. The support diff adds no new outside read: it uses a
    temp directory and a copy of `releasesDir`.
  - No READ_EDGES change.
- **I-9: readable text and data are clean.** The added data and code have no product name. The only hosts in the data
  are `download1.fbr.gov.pk`, `lovdata.no`, `riksdagen.se`, `skatteverket.se` and `vero.fi`. There are no secrets.
  `checked_by` and `checked_on` are empty, and every row is `UNCHECKED`; the accountant check at go-live is a release
  gate.

## Re-check

**MERGE-READY-EXCEPT-FED**

Re-checked my findings at head `cea23ec48` (fix commits `aa513dc78` red, `04588a9b6` green, `55f4549d8` docs). I
read the code, data, pin and test diffs from `d8afc9954`. I took the builder's runs as reported (73 targeted tests,
only the FED placeholder failing; arch 220/0; risk-check rc 0; risk-check-test 171/171) and did not re-run them.

| Finding | Status | Evidence |
|---|---|---|
| M1 | **Closed** | See below |
| LOW-1 | **Closed** | `TaxReference.kt:103-107` |
| LOW-2 | **Closed** | `SaleTypeText.same` |
| LOW-3 | **Closed** | `TaxReference.kt:143` |
| LOW-4 | **Deferred, accepted** | Backlog line in the report |

### M1: closed

- **A new value marks "no tax by design".** `TaxRateRule.NONE` was added. The load rule at `TaxReference.kt:91` makes
  "empty `tax_code`" and "rate rule NONE" go together both ways.
- **PK EXEMPT is now explicit.** For an unregistered buyer it answers PRIMARY `PK-ST-EXEMPT` plus an ADDITIONAL line
  with NONE.
- **The other countries had the same ambiguity, and it is fixed.** Every empty-code row is now NONE: NO, SE, DK, FI and
  IS purchase rows for ZERO and EXEMPT, and the PK purchase rows. The Nordic countries ship only DOMESTIC, so they
  have no profile holes.
- **A load rule closes the holes** (`TaxReference.kt:108-125`). For each (profile, side) a release maps, every class
  needs a PRIMARY line on every date from its start to its end. It also needs an ADDITIONAL line where any class has
  one. An empty answer can therefore only mean "not mapped".
- **Refusal is built in.** `requireTaxClassCodes` (`ReferencePack.kt:116`) throws `TaxMappingMissingException`, and the
  README and KDoc say "never 0 %, never DOMESTIC".
- **Tests and pins.**
  - The tests are `everyClassAnswersEveryProfileAndSideItsCountryMaps`, `noTaxByDesignIsAnExplicitNoneLine`,
    `aMissingMappingIsRefusedNeverDomestic`, `aClassMissingFromAMappedProfileIsRefusedAtLoad` and
    `aNoneLineAndAnEmptyCodeGoTogether`.
  - The Accounts code-existence test skips NONE rows (`row.taxCode?.let`), which is correct.
  - The BASE pin line is unchanged. The six country pins were re-pinned before the freeze, which is allowed.

### LOWs

- **LOW-1: closed.** `TaxReference.kt:103-107` refuses an ADDITIONAL line that has no PRIMARY line of its key on any of
  its dates. The fixture test is `anAdditionalLineWithoutAPrimaryIsRefusedAtLoad`.
- **LOW-2: closed.** `SaleTypeText.same` (trim, then `equals(ignoreCase = true)`) is used both for the pairwise
  uniqueness check at load and by `saleType()` (`ReferencePack.kt:145`). The fixture "Goods İ" against "Goods i" is
  refused.
- **LOW-3: closed.** `TaxReference.kt:143` refuses an amount of zero or less. Fixture row `-60` is refused
  (`PkTaxReleaseTest.kt:103,124`).
- **LOW-4: deferred, accepted.** The `gw` substring scan is left unchanged; it is a backlog line in the report, as I
  recommended, to go in its own RISK gate commit.

### New INFO

- **R-1: classes mapped per jurisdiction are skipped by the M1 load rule.** None ship in 2026.6. When PK SERVICES
  arrives, add the same rule per jurisdiction at load, not only in the release tests. Until then such a class answers
  empty, and the consumer refuses (fail-closed).
- **R-2: the serial rows moved to 2026-01-01** (`5da1358aa`, L-658). This rests on two points: no Finance Act 2026
  footnote on serials 44, 56 and 57, and no claimed commencement date. Dates before 2026-01-01 still answer "rate not
  set". The correctness seat should confirm that no amendment between January and June 2026 changed these serials,
  because a wrong start date here back-dates a rate.
- **R-3: SRO 648(I)/2013, on further tax for Third Schedule goods, is pending.** The correctness seat raised it, and it
  waits for the same download approval as the FED rows. Treat it as a second merge blocker beside the FED placeholder.
- **R-4: I-2 is still open.** It is due in the FED commit: `reference-pack-checksums.txt:10` ("until then its line
  changes") and the PK manifest `PLACEHOLDER` line are still present.

## Re-check 2

**MERGE**

Re-checked at head `53466dd99`, read only: no Gradle and no scripts were run. I took the builder's runs as reported
(targeted 77/0, arch 220/0, risk-check rc 0, risk-check-test 171/171).

Scope: the PR's own changes, `07dfec806`, `ab6c2478e`, `b67cf6a5e`, `8d339e765` and `53466dd99`. The merge
`3ddfdf5dd` brings in develop at `d71a9b4af` (#142, reviewed elsewhere). Against that develop the PR's gate changes are
exactly the ones reviewed above.

### 1. The excise data cannot give a silent 0 % or a default

- **There are no rates in the excise data.** `EXCISE_CODES` has no rate column: the headings carry code, table, basis,
  unit and sales tax mode only. The data cannot produce a 0 % or a default rate. The rate wording appears only inside
  `source` as quoted evidence.
- **The sales tax mode is three-valued and checked both ways.** `ReferenceExciseCode.salesTaxMode` is now `Boolean?`
  (`TaxReferenceTypes.kt:91`), and an empty cell reads as null, never false (`TaxReference.kt:260`). The load rules at
  `TaxReference.kt:135-138` work both ways:
  - A Table II service that has a value is refused.
  - A goods row (I, IA, III) without a value is refused.

  Kotlin's nullable type makes every consumer handle "not set". Tests: `aServiceWithASalesTaxModeOrGoodsWithoutOneAreRefusedAtLoad`
  (old FAIL / new PASS in the red commit) and `onlyTheSecondScheduleGoodsAreInSalesTaxModeAndServicesAreNotSet`.
- **The shipped data matches.** There are 34 rows, all `UNCHECKED`, with no `checked_by`. The 10 Table II rows are
  empty. The 24 goods rows are `true` or `false`, each citing FED Act s.7(1) and the Second Schedule. Only I-65 is
  `true`.
- **SPECIFIC rows name BASE units** (KGM, H87, LTR). This is enforced at load.
- **Six headings start on 2026-07-01** (I-8a, I-55, I-59, I-63, I-65, IA-1), and before that date they are not listed.
  That is fail-closed.
- **Serials that could not be read unambiguously are left out**, not guessed. `fedRowsThatCouldNotBeReadUnambiguouslyAreNotListed`
  pins 17 of them.

### 2. The manifest covers the new file, and the pins match

- I recomputed sha256 over the file bytes at `53466dd99`. All five files listed in the PK manifest match their manifest
  hashes, `excise-codes.csv` included (`26cc70af…`).
- The `MANIFEST.txt` sha (`a59231ac…`) equals the second value on the new PK pin line.
- The BASE, DK, FI, IS, NO and SE pin lines are unchanged in this delta.
- The release sha (the first value) is pack-core's computation. It is guarded by `frozenMismatches`, which runs on the
  floor; I did not recompute it.

### 3. Removing the placeholders dropped no guard

- **The FED placeholder became a stronger test.** `pkPlaceholderTheFedHeadingsAreTranscribed` was replaced by
  `pkFedHeadingsAreTranscribedFromTheFirstSchedule`, which asserts the same "all four tables present" plus 10 rows
  pinned to their headings, basis and unit.
- **The SRO 648 placeholder became a pin.** `thirdScheduleFurtherTaxStaysAdditionalAndNamesTheUnverifiedSro648Table`
  keeps row 15 as ADDITIONAL `PK-ST-FURTHER` and requires the "not verified" SRO note in its source. Further tax
  therefore cannot be dropped silently. The full SRO Table is a go-live gate.
- **I-2 is closed.** The "until then its line changes" comment (checksums) and the manifest `PLACEHOLDER` line are both
  gone, and the PK pin is now a normal frozen line.
- **The gate files are unchanged by the delta:**
  - `scripts/risk-check.sh`, `verify-test-floor.txt`, `verify-skip-allowlist.txt` and `docs/risk-paths.txt` match the
    first review once develop's changes are set aside.
  - The KNOWN_FILES pin for `ReferencePackTestSupport.kt` still equals its blob (`7caafc3f…`).
  - No changed reference-pack file has a READ_SCAN_ERE hit.
  - No `gw` appears in the test.
  - The shared changes contain no product name.
- **The reference-pack floor (39) still holds.** The test count only rose, and the four `class=` lines remain.

### INFO for consumers (not blocking)

- **R2-1: a goods item not tied to an excise heading must not be read as "no FED"** (INV-1.2, ACC-EXCISE). The 17
  left-out serials (for example cigarettes I-9 and I-10, and I-31 to I-37) cannot be chosen yet. Such goods must be
  refused or flagged, never quietly charged no duty. Add this to the consumer brief beside the `requireTaxClassCodes`
  line.
- **R2-2: a null sales tax mode means "ask the Board notification"** (services). It must never be read as false.
- **R2-3: still open from earlier rounds** (correctness seat): the serial start dates (R-2) and the I-65 Second Schedule
  reading. LOW-4 (the `gw` substring scan) stays on the backlog.
