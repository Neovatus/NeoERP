# BE #143 PACK-INV S2: correctness and tax-law seat

**Verdict: FIX.** There is one MEDIUM finding (M1). It is a statutory fact that freezes with 2026.6, so settle it
before the merge. The merge already waits for the FED quotes, so M1 can go with that same download request. Apart from
M1 and the FED placeholder, the PR is merge-ready. Every other finding is LOW or INFO, and none blocks the merge.

**What was read**
- BE `origin/pack/pack-inv-s2` at head `d8afc9954`. The full diff against `origin/develop`, read without Gradle.
- `docs/agents/pack-inv/s2-report.md` and `define.md`:
  - §3, §4.3, §4.6;
  - §5 S2, including the build decisions;
  - §7 rules 1–13;
  - §10.
- In the workspace:
  - `verdict-oldmac.md` and `fbr-quotes-oldmac.md`;
  - `docs/inbox/leads.md` L-650 to L-653.
- Pack-core:
  - `PackReader.kt:264-286` (`checkOverlaps`);
  - `FileKindSpec.kt`.
- The Accounts packs, for the mapped codes and their rates: `2026.1` and `2026.2` `tax-codes.csv` and
  `tax-rate-versions.csv`.
- Official pages read today (2026-12-18), listed under check 1.

---

## Checks

### 1. Nordic rates and dates

| Country | Pack | Official source read today | Result |
|---|---|---|---|
| NO | 25 / 15 (food) / 12 (transport, hotel rooms, admissions); from 2026-01-01 | Lovdata STV 2025-12-18-2752:<br>• § 1 "Fra 1. januar 2026";<br>• § 2 "beregnes med 25 pst.";<br>• § 3 "15 pst. … av næringsmidler";<br>• § 4 "12 pst." (passenger transport, hotel rooms, cinema, broadcasting, museums, amusement parks, sports events) | **Verified.** § 5 (11.11 % on wild marine resources) and § 3's water and sewage at 15 % have no class (I1) |
| SE | 25; FOOD 12 → 6 (2026-04-01 to 2027-12-31) → 12 from 2028-01-01; REDUCED_12 hotel and restaurant; REDUCED_6 | Riksdagen SkU9: "från och med den 1 april 2026 till och med den 31 december 2027", "från 12 procent till 6 procent", decided in the chamber on 25 February 2026.<br>Skatteverket:<br>• "Från och med den 1 april 2026 ska du ta ut 6 procent moms på försäljning av livsmedel";<br>• restaurant and catering "är fortsatt 12 procent";<br>• room rental 12 % | **Verified.** This closes the Define §10 row on which goods stay at 12 % |
| FI | 25.5 / 13.5 / 10 (press only) | Vero, page updated 1/1/2026:<br>• 25.5 % since 2024-09-01;<br>• "previously 14%, was lowered to 13.5%" from 2026-01-01, covering food, restaurants, books, medicines, transport, accommodation and culture;<br>• 10 % for newspapers and magazines only;<br>• no change announced for 2027 | **Verified.** The general rate is still 25.5 %. Accounts has `FI-ALV-RED` and `FI-ALV-IN-RED` version 2 at 13.5 from 2026-01-01 (`2026.2/tax-rate-versions.csv:32`, `:47`) |
| DK | 25; ZERO; EXEMPT | Nothing official read. A BDO note of 2026-01-28 says zero VAT on books from 2026-07-01 was a draft bill; a third-party page says the bill (L 125) lapsed | **Not verified** for books (I2). The 25 % rate is unchanged; the rows cite the Accounts pack, as Define §10 allows |
| IS | 24 / 11 | Skatturinn, Helstu tölur 2026: "Skattþrep virðisaukaskatts 24% 11%" | **Verified.** A temporary 11 % on fuel (1 May to 31 Aug 2026) appears only in an Althingi bill; whether it was enacted is **Not verified** (I2) |

**Date boundaries.**
- pack-core treats `valid_to` as inclusive (`PackReader.kt:275`: a later row overlaps when `!b.validFrom.isAfter(reachTo)`).
- The reader treats it as inclusive too (`covers`, `TaxReferenceTypes.kt`).
- SE FOOD runs:
  - 12 % to 2026-03-31;
  - 6 % from 2026-04-01 to 2027-12-31;
  - 12 % from 2028-01-01, open-ended.
- So there is no gap and no overlap, on both sides.
- Test 4 checks all four boundary days.
- Every other row is open-ended from 2026-01-01.
- The class start dates equal their mapping start dates.

### 2. PK rows against the quotes

- **Classes.** STANDARD s.3(1) p.28, THIRD_SCHEDULE s.3(2)(a) p.30, REDUCED s.3(2)(aa) p.30, ZERO s.4 p.34 and
  EXEMPT s.13(1) p.50. The quotes match `fbr-quotes-oldmac.md` word for word.
- **Purchase rows.** They cite s.7 as "not quoted", which is honest. The report flags it as difference 4.
- **Further tax.** There are ADDITIONAL `PK-ST-FURTHER` rows on STANDARD, THIRD_SCHEDULE, REDUCED and ZERO, and none on
  EXEMPT. Each quotes "a further tax at the rate of [four] percent of the value" and "In addition to … (1), (1B), (2),
  (5), (6) and section 4". This matches L-652 and L-653. The Accounts `PK-ST-FURTHER` rate is 4.0000 from 2025-07-01.
  See **M1** for the SRO.
- **Sale types.** The five texts match DI p.46 exactly ("Goods at Standard Rate (default)", "Goods at Reduced Rate",
  "Exempt Goods", "Goods at zero-rate", "3rd Schedule Goods"). `saleType()` matches ignoring case
  (`equals(ignoreCase = true)`), returns the canonical text, and refuses anything else (null). Duplicate texts that
  differ only in case are refused at load. This matches L-651 and L-652.
- **Serials.**
  - S.44 is 5 %, S.57 is 10 %, and S.56 is 18 % / 60 / PKR / KGM. These match the quotes, and the S.56 row keeps
    "18% alongwith rupees 60 per kilogram" verbatim in `source`.
  - Any other serial answers null: the test covers S.47, 999, S.44 before 2026-07-01, and NO.
  - "Rate not set" is honoured.
- **The 2026-07-01 start.** It is flagged in three places:
  - report difference 3;
  - each serial row's `notes`;
  - the test KDoc.

  The confirmation question for the checker is whether the "updated up to 30.06.2026" text already includes the Finance
  Act 2026 changes in force from 01-07-2026. If it does not, the serial rates could differ from 2026-07-01.
- **No SERVICES class.** This matches the build decision, and it is tested (`pkServicesAnswerNoneUntilTheProvincialRelease`).

### 3. Pack rules

- **Untouched.**
  - Nothing under `reference-packs/BASE/` or `services/accounts-service/src/main/resources/packs/` changed (empty
    diff-stat).
  - The BASE pin line is unchanged.
- **Columns.**
  - `TAX_CLASSES`, `TAX_CLASS_CODES`, `EXCISE_CODES` and `FISCAL_SALE_TYPES` equal Define §4.3, names and order
    (`TaxReference.kt` `KINDS`, and the CSV headers).
  - `SCHEDULE_SERIAL_RATES` is a new kind, so no §4.3 column changed. This is within rule 13 and L-651.
- **Manifests.**
  - I recomputed the SHA-256 of all 14 data files, and every one equals its manifest line.
  - Six pin lines were added. The PK line is marked as changing until the FED rows are in.
  - I did not recompute the pin values (`manifestSha256`) by hand. They rest on `aReleasedFolderMatchesItsPinnedChecksum`
    being green in the report's run.
- **Start-up.**
  - `RELEASES.txt` lists BASE and the six countries.
  - `ReferencePack.load()` reads BASE first, so country units are checked against the newest BASE.
  - It throws on any pack error.
  - The report's Inventory `ReferencePackStartup*` run is green, so start-up fails closed (S1 test 13 still guards it).
- **The FED placeholder blocks a merge only through the test gate.** See L1. `TaxClassReleaseTest:190-193` requires
  rows in all four tables (I, IA, II, III), so a partial transcription still fails. The class is in
  `verify-test-floor.txt`, and the targeted run `:shared:reference-pack:test` goes red.

### 4. Test quality

- **The green commit `a9c05be96` touches no test file.** The tests are as written red.
- **Red counts.**
  - Red 1: the S2 tests were 14 `TaxClassReleaseTest` + 2 `ExciseListTest` = 16, plus 2 Accounts tests, for 18. The
    total of 52 fits 33 reference-pack tests plus 19 Accounts tests run under the filter (61 − 40 = 21 at green, with
    the two parity tests).
  - Red 2: 13 + 2 + 8 = 23.
  - So the counts are consistent. I did not re-run them (no Gradle).
- **Assertions.**
  - Every test has exactly one `assertEquals`.
  - Non-vacuity is packed into the same assertion (`true to emptyList()`, `isNotEmpty()`, `serial56 != null`), so an
    empty release cannot pass.
  - The fixture tests catch the load (`runCatching` / `loadErrors`), so they fail on their assertion.
- **The "alongwith" change (`cb7f02169`)** is one comment line in `PkTaxReleaseTest:46`. The data row and its
  assertion are unchanged (18 / 60 / PKR / KGM), and the main KDoc still quotes the statute. Nothing is hidden.

### 5. Docs

- `shared/reference-pack/README.md`, `accounts-a0.md` §6.12 and the Define S2 build decisions are accurate against the
  code and the data.
- The row counts in the report match the files: NO 10, SE 14, DK 6, FI 10, IS 8 and PK 18.
- For the stale lines, see L4.

---

## Findings

### MEDIUM

**M1. A standing SRO may exclude Third Schedule goods from further tax, but the PK THIRD_SCHEDULE ADDITIONAL row adds 4 % unconditionally.**
- **Where:**
  - `shared/reference-pack/src/main/resources/reference-packs/PK/2026.6/tax-class-codes.csv:15`;
  - `PkTaxReleaseTest.kt:22-31`;
  - `define.md` S2 build decisions ("on every class but EXEMPT").
- **Evidence:**
  - s.3(1A)'s only proviso lets the Federal Government exclude supplies by Gazette notification (L-653). L-653 searched
    the Act and the Eighth Schedule, but not the standing notification.
  - A search snippet attributed to Business Recorder (2013) says further tax "would not be applicable on the items
    falling in the Third Schedule", citing SRO 648(I)/2013 of 9 July 2013. The article page itself returned 403, so the
    words are only the snippet's.
  - An FBR SRO of 2019 (692(I)/2019, 29-06-2019) appears to amend that SRO's table. Its PDF is a scanned image, so it
    could not be read.
  - **Not verified from the primary text.** It is still strong enough that shipping the row as fact into a release
    that freezes on merge breaks the "never guess" rule. Every Third Schedule sale to an unregistered buyer would get
    a 4 % further-tax line.
  - The same SRO may also cover parts of ZERO (Fifth Schedule), which is not known.
- **Fix:** add SRO 648(I)/2013, as amended to date, to the download request that is already going to Jabran for the FED
  Act, then quote it. Then do one of these:
  - **(a) The SRO excludes the Third Schedule:**
    - drop row 15;
    - change the test expectation to `"THIRD_SCHEDULE" to emptyList()`;
    - cite the SRO in the PRIMARY row's notes.
  - **(b) It does not:** add the SRO citation to row 15's `source`, so a reader can see that the exclusion was checked.

  Either way, add the quoted SRO to `fbr-quotes-oldmac.md`. The other SRO-based exclusions stay on the backlog row.

### LOW

**L1. The FED placeholder blocks the merge only by procedure, not mechanically.**
- **Evidence:**
  - `gh pr view 143`: `isDraft: true`, `mergeStateStatus: CLEAN`.
  - GitHub Actions is off, and branch protection is not available on the plan (API 403).
  - Nothing on GitHub stops a merge once the PR leaves draft. The red test stops it only if the merging lead runs
    `:shared:reference-pack:test` on the exact SHA.
- **Fix:**
  - Keep the PR in draft.
  - Prefix the title with "BLOCKED: FED quotes".
  - Add a line at the top of the PR body naming `pkPlaceholderTheFedHeadingsAreTranscribed`.

**L2. Test 16 does not cover the serial-rate rows.**
- **Where:** `TaxClassReleaseTest.kt:173-182`. Its `sources` list holds classes, mappings, excise headings and sale
  types, but not `SCHEDULE_SERIAL_RATES`.
- **Why it matters:** the three rows do cite correctly today, but a later serial row without a citation would pass.
- **Fix:** add `serialRates` to `sources`. This needs a reader for all PK serial rows, for example a
  `scheduleSerialRateRows(country)`, or it can read the rows inside the test.

**L3. PK EXEMPT has no UNREGISTERED_BUYER row, so an exempt sale to an unregistered buyer answers "none".**
- **Where:**
  - `PK/2026.6/tax-class-codes.csv`, where rows 12-19 have no EXEMPT rows;
  - the README paragraph "A profile with no rows … answers none".
- **Why it matters:**
  - The other four PK classes repeat their PRIMARY line under UNREGISTERED_BUYER, so profile rows read as complete. On
    EXEMPT, the same reading gives "none" instead of `PK-ST-EXEMPT`.
  - Leaving the reading to ACC-SAL-TAX makes the meaning of "none" depend on the class.
- **Fix:** add `EXEMPT,SALES,UNREGISTERED_BUYER,,PRIMARY,PK-ST-EXEMPT,CODE_RATE,…`, citing s.13(1), with no ADDITIONAL
  row. Then state in the README that a profile's rows are complete (no fallback to DOMESTIC). If the team prefers a
  fallback rule instead, write that rule in the README and in the §9 ACC-SAL-TAX row.

**L4. Stale text now that UNREGISTERED_BUYER rows ship.**
- **Where:**
  - `TaxReferenceTypes.kt:12` says "2026.6 ships DOMESTIC only".
  - `define.md:191` says "`profile` values: `DOMESTIC` in 2026.6; ACC-SAL-TAX adds … `UNREGISTERED_BUYER`".
  - `define.md:204` still lists the PK SERVICES rows.

  The build-decision bullets supersede all three, but the rows were not annotated.
- **Fix:**
  - KDoc: "2026.6 ships DOMESTIC and, for PK, UNREGISTERED_BUYER".
  - In §4.3, add "(superseded by the S2 build decisions below)" at the two places.

**L5. The base of further tax on Third Schedule goods is not recorded.**
- **Where:** `PK/2026.6/tax-class-codes.csv:15`.
- **The difference:** further tax is "of the value" (s.3(1A)), while the THIRD_SCHEDULE PRIMARY line is on the retail
  price (s.3(2)(a)). The header has no base column, so ACC-SAL-TAX must know this.
- **Fix:** put "4 % of the value of supply, not the retail price (s.3(1A))" in that row's `notes`, unless M1 removes the
  row, and add it to the ACC-SAL-TAX backlog row.

### INFO

- **I1. NO classes not shipped** (`NO/2026.6/tax-classes.csv`).
  - § 5: 11.11 % on wild marine resources (`viltlevende marine ressurser`).
  - § 3: water and sewage at 15 %, which the FOOD class does not name.
  - A later release can add both as rows. Neither the Define nor this PR claims them. Record them in the backlog.
- **I2. Not verified (Nordic): Danish books and Icelandic fuel.**
  - **DK books:** zero VAT from 2026-07-01 if the bill passed, or still 25 % if L 125 lapsed. DK 2026.6 has no BOOKS
    class. If the change was enacted, a later DK release needs a BOOKS class with a dated 25 → 0 mapping.
  - **IS fuel:** a temporary 11 % from 1 May to 31 Aug 2026, per an Althingi bill. If enacted, a dated FUEL class.
  - Both are for the person who checks the rows.
- **I3. The serial lookup is keyed by (schedule, table, serial)** (`ReferencePack.kt:128`).
  - The item stores `sro_schedule_no` and `sro_item_serial_no` (INV-1 Define). Turning the DI text (for example
    "EIGHTH SCHEDULE Table 1") into (`EIGHTH`, `1`) is ACC-SAL-TAX's job.
  - Add that to its backlog row so the key cannot drift.
- **I4. One error per row.** `TaxReference.validate` uses `when`, so it reports only the first broken rule of a row
  (`TaxReference.kt:85`, `:114`). The release is refused either way, so this is acceptable.
- **I5. The PK REDUCED purchase rows carry `ITEM_SCHEDULE_SERIAL`.**
  - The input tax is what the supplier charged at the serial rate, so this is coherent.
  - ACC-SAL-TAX should still confirm that it never computes input tax at a different rate from the supplier's invoice.

---

## Re-check

**Verdict: MERGE-READY-EXCEPT-FED-AND-SRO.** L2–L5 are fixed. M1 stays open by the coordinator's choice. One new LOW
(R1) asks for the SRO wait to be blocked the same way the FED wait is.

**What was read**
- BE `origin/pack/pack-inv-s2` at head `cea23ec48`.
- `git diff d8afc9954..cea23ec48`:
  - `ReferencePack.kt`, `TaxReference.kt`, `TaxReferenceTypes.kt`;
  - `TaxClassReleaseTest.kt`, `PkTaxReleaseTest.kt`;
  - the PK and Nordic `tax-class-codes.csv`, the README, `define.md`;
  - `s2-report.md:131`.
- I recomputed the SHA-256 of every data file, and all match their manifest lines.
- BASE is still untouched (empty diff).

| Item | Result | Evidence |
|---|---|---|
| L2: test 16 covers the serial rows | **Fixed** | New `scheduleSerialRateRows(country)` (`ReferencePack.kt`). `TaxClassReleaseTest.everyPkListRowCitesItsSectionOrSchedule` adds the serial rows, and asserts in its one assertion that some are present (`sources.any { it.first.startsWith("serial ") }`) |
| L3: the EXEMPT row | **Fixed, and stronger than asked** | `PK/2026.6/tax-class-codes.csv:20-21`: EXEMPT UNREGISTERED_BUYER has PRIMARY `PK-ST-EXEMPT` plus an explicit ADDITIONAL line with no code and `rate_rule NONE`. That row cites s.13 and says that s.3(1A) does not reach it. Profiles are now complete by rule: the load check in `TaxReference.validate` refuses a class that misses a mapped (profile, side) or ADDITIONAL line. "No tax" is an explicit `NONE` line, and an empty code must go with `NONE`. `requireTaxClassCodes` throws `TaxMappingMissingException` and never falls back to DOMESTIC. The README states this. Tests: `everyClassAnswersEveryProfileAndSideItsCountryMaps`, `noTaxByDesignIsAnExplicitNoneLine`, `aMissingMappingIsRefusedNeverDomestic`, `aClassMissingFromAMappedProfileIsRefusedAtLoad`, `aNoneLineAndAnEmptyCodeGoTogether` |
| L4: stale text | **Fixed** | `TaxReferenceTypes.kt:12-13` now reads "DOMESTIC and, for PK, UNREGISTERED_BUYER". `define.md:191` and `:204` carry "(superseded by the S2 build decisions in §5 …)" |
| L5: the further-tax base | **Fixed** | `PK/2026.6/tax-class-codes.csv:15` `notes`: "4 % of the value of supply (s.3(1A) ""of the value""), not the retail price of the PRIMARY line (s.3(2)(a))". Its `source` already quotes s.3(1A) p.28. The README says "4 % of the value of supply" |
| M1: SRO 648(I)/2013 | **Open, by choice** | Recorded only in `s2-report.md:131` ("Pending SRO quote"). The row, its notes and the tests do not say so (R1) |

**R1 (LOW, new). The SRO wait has no mechanical guard.**
- **The gap:**
  - The FED wait fails a placeholder test. The SRO wait lives only in the report.
  - `tax-class-codes.csv:15` has no "pending SRO quote" note. `PkTaxReleaseTest.furtherTaxIsAddedForAnUnregisteredBuyerOnEveryTaxedGoodsClass`
    still asserts the THIRD_SCHEDULE line as settled.
  - If the FED quotes land first, the placeholder goes green, and 2026.6 could freeze with the open row.
- **Fix:** either:
  - add a second placeholder test, for example `pkPlaceholderSro648IsQuoted`, that fails until the THIRD_SCHEDULE
    further-tax row cites SRO 648(I)/2013 or is removed; or
  - at the least, put "pending SRO 648(I)/2013 quote" in that row's `notes` and in the PR title or body beside the FED
    block.

**Outside the re-check scope (INFO).**
- L-658 moved the serial rows to start on 2026-01-01 (`aSerialRateHoldsFromTheEditionStartAndNotBefore`). The PK
  purchase rows now quote s.7(1), p.37.
- Neither change was in my L2–L5 list, so I did not review them. The person who checks the rows should still confirm
  that the "as amended up to 30th June, 2026" serial rates held from 2026-01-01.

---

## Re-check 2

**Verdict: MERGE.** One condition: write the go-live gate row and the backlog line for SRO 648 (R2-2) before the merge
or with it. Adding I-64 before the freeze (R2-1) is recommended, but it does not block the merge.

**What was read**
- BE `origin/pack/pack-inv-s2` at head `53466dd99`:
  - the delta `cea23ec48..53466dd99`, limited to the pack-inv paths (the rest is the `origin/develop` merge of #142);
  - `PK/2026.6/excise-codes.csv` (34 rows), `MANIFEST.txt` and `tax-class-codes.csv` row 15;
  - `TaxReference.kt`, `TaxReferenceTypes.kt`, `PkTaxReleaseTest.kt`, `TaxClassReleaseTest.kt`;
  - `reference-pack-checksums.txt`;
  - `s2-report.md` (FED rows, SRO 648 decision).
- In the workspace:
  - `fed-first-schedule-extract.md`;
  - the official FED Act PDF, read myself with PDFKit for pp 70–87. Its SHA-256 `d43c2ce8…` equals the
    `reference-sources/fbr/README.md` line;
  - the SRO 1222/1223(I)/2021 PDF.
- No Gradle was run.

### 1. FED rows

**Spot check against the PDF.** I checked all 34 rows, more than the 10 asked for: column (3), the description, the
basis and the unit, and I read the column (4) rate from each row's `source`.

| Row | PDF | Pack | OK |
|---|---|---|---|
| I-3 | p70: 2106.9010, "Fifty per cent ad val." | AD_VALOREM | yes |
| I-4, I-5, I-6 | p70: 2201.1020 / 2202.1010 / "Respective headings", "[Twenty] per cent of retail price" | RETAIL_PRICE | yes |
| I-7 | p71: 24.01, "[Three hundred and ninety rupees] per kilogram" | SPECIFIC KGM | yes |
| I-7a | p71: "Respective heading", "Rupees [ten] thousand per kg" (FA 2026 changed the figure only) | SPECIFIC KGM, 2026-01-01 | yes |
| I-8a, I-8c, I-8d | p71–72: "Rupees sixteen thousand five hundred per kg" ×2, "Rupees one thousand and two hundred per kg" | SPECIFIC KGM; 8a from 2026-07-01 (its whole column (4) was substituted by FA 2026) | yes |
| I-12, I-13 | p72: 24.02 "Sixty [five] percent of retail price"; 25.23 "[four] rupees per kilogram" | RETAIL_PRICE; SPECIFIC KGM | yes |
| I-41 | p74: 3302.1010, "Fifty per cent ad valorem" | AD_VALOREM | yes |
| I-55, I-55C, I-55D, I-56 | p74–76: 87.03 with bands (a)–(d) and the "[2027]" EV expression from FA 2026; 8704.2190/8704.3190 at 30 % and 10 %; filter rod "Rupees [eighty thousand] per kg" | AD_VALOREM ×3 (55 from 2026-07-01); SPECIFIC KGM | yes |
| I-59 to I-63 | p77–78: 20 % of retail price; "Rupees two thousand per fan"; 20 % ad val.; 5 % ad val.; 5 % ad val. on four headings (63 substituted by FA 2026) | RETAIL_PRICE; SPECIFIC H87; AD_VALOREM ×3; 59 and 63 from 2026-07-01 | yes |
| I-65 | p78: 2710.1942 / .1240 / .1250, "Rs. 80 per liter" ×3, with the Form-L proviso; Second Schedule S.5 (p87) lists the same three goods (FA 2026) | SPECIFIC LTR, `sales_tax_mode` true, from 2026-07-01, proviso in the notes | yes |
| IA-1 | p80: Table 1A (FA 2026), 87.03, 8704.2190, 8704.3190, "86% ad val" / "92% ad val." | AD_VALOREM, from 2026-07-01 | yes |
| II-1 to II-15 (10 rows) | p81–85: 16 % of the charges (II-1, 2, 2a, 4, 8, 13, 14, 15); II-6 "[nineteen and half] per cent of charges" with the provincial exclusion in column (2); II-11 "Ten per cent of the charges" | AD_VALOREM, mode not set | yes |
| Table II Note | p85: S.Nos. 1, 2, 2A, 5, 8, 11, 13 are not levied where the province levies sales tax | In the notes of II-1, 2, 2a, 8, 11 and 13 (II-5 is left out) | yes |
| III-2 | p86: "Rupees fifteen per kg" | SPECIFIC KGM | yes |

**Completeness.** I counted every live serial in the PDF:
- Table I: 36 live serials. 22 ship and 14 are left out.
- Table 1A: 1, which ships.
- Table II: 13. 10 ship and 3 are left out.
- Table III: 1, which ships.

Nothing is missing and nothing is invented. I recomputed the SHA-256 of all 15 data files, and every one equals its
manifest line.

**Sales tax mode.**
- `true` only for I-65. This is right: the Second Schedule on p87 lists only S.5, which is I-65's three goods.
- Every other goods row says `false`.
- Services are not set (null). The load refuses a service with a mode and goods without one.
- This fits s.7(1), where services come in only by Board notification.

**FA 2026 start dates.**
- The rule is applied consistently: a row whose held column carries an FA 2026 footnote starts 2026-07-01, with the
  notes saying it is a pack choice. That covers I-8a, I-55, I-59, I-63, I-65 and IA-1.
- I-7a starts 2026-01-01 because only the figure changed, and figures are not held here.

**Omissions.**

| Left out | Reason | Justified? |
|---|---|---|
| I-8, I-8b, II-5 | "whichever is higher" or two charging methods; `ExciseBasis` has no such value | **Yes** |
| I-9, I-10 | per thousand cigarettes | **Yes for now.** No BASE unit, and Define rule 11/N1 forbids a new BASE unit before S3. Cigarettes are the largest FED item, so this needs a backlog line (R2-3) |
| I-31 to I-37 | per MMBTu, per hundred m³, per hundred metric tonnes | **Yes** (no BASE unit; N1) |
| II-3 | per ticket, by route, class and IATA area | **Yes** (several sub-rates and per-ticket amounts) |
| II-6A | 75 paisa per call, on top of S.6 | **Yes** |
| I-55A, I-55B | column (3) on p75 is split from its rows | **Acceptable.** Read in serial order, 55A = "Respective Heading" and 55B = 87.03, but leaving them out is the cautious reading |
| **I-64** | "per DOC (head)" is given as not a BASE unit | **Not justified** (R2-1). "Rs.10 Per DOC" is a charge per piece, exactly like I-60 "per fan", which ships as H87 |

### 2. SRO 648 decision

- **The note is accurate.**
  - Row 15's `source` says "SRO 648(I)/2013 exclusion Table not verified (known to exist; amended by SRO 1223(I)/2021,
    rows 14 steel and 15 edible oil)".
  - The SRO 1223(I)/2021 PDF confirms this. It was issued under the proviso to s.3(1A), it amends SRO 648(I)/2013 of
    9 July 2013, and it adds "14. Supplies by steel sector" and "15. Supplies by edible oil sector" after S. No. 13.
  - The `notes` say "the SRO 648(I)/2013 exclusions are a go-live gate".
- **The test pins it.** `TaxClassReleaseTest.thirdScheduleFurtherTaxStaysAdditionalAndNamesTheUnverifiedSro648Table`
  asserts that the THIRD_SCHEDULE UNREGISTERED_BUYER ADDITIONAL line is exactly `PK-ST-FURTHER` and that its `source`
  contains `SRO_648_NOTE`. The PK pin then freezes the bytes. Dropping or editing the line fails both.
- **My M1** is closed by the coordinator's decision. The risk is accepted, with a go-live gate.
  - The 2013 press snippet (my M1) says the SRO's Table covers Third Schedule items.
  - So the gate is what protects customers, and it is not written yet (R2-2).

### 3. Pins

- The PK manifest has its PLACEHOLDER line removed, and `excise-codes.csv` and `tax-class-codes.csv` are re-hashed.
  Both match the bytes.
- The PK pin line is `5419c009…` / `a59231ac…`, with no "changes until" comment. The other five pin lines and data are
  unchanged since `cea23ec48`, and BASE is untouched.
- The pin values rest on the report's green run at `8d339e765`. Head differs from it only in `s2-report.md`.

### Findings

**R2-1 (LOW). I-64 (Day Old Chick, "Rs.10 Per DOC", p78) is left out for a reason that does not hold.**
- **Where:** `PkTaxReleaseTest.fedRowsThatCouldNotBeReadUnambiguouslyAreNotListed` and `s2-report.md` ("per DOC (head)").
- **Why it does not hold:** a charge per chick is per piece, so H87, the same unit I-60 uses for "per fan".
- **Fix before the freeze (preferred):**
  - add `I-64,Respective Heading,Day Old Chick (DOC),I,SPECIFIC,H87,false,2026-01-01,…`, citing p78 (FA 2025, so it
    starts 2026-01-01);
  - drop it from the left-out list and re-hash;
  - re-pin PK.
- **Otherwise:** a backlog line for the next PK release.

**R2-2 (LOW, merge condition). The two SRO 648 records are not written yet.**
- The SRO 648 decision relies on a go-live gate row in `docs/operations/hosting-and-go-live-requirements.md` and a line
  in `docs/backlog.md`.
- Neither text exists on `origin/develop` or on the branch (grep for "SRO 648" finds nothing there).
- **Fix:** write both (the texts are in `s2-report.md` "SRO 648 decision") before #143 merges or in the same merge.
  Consider adding to the gate row that a 2013 press report (Business Recorder) places Third Schedule items in the
  SRO's Table. That makes row 15 the first thing to re-check.

**R2-3 (INFO). Backlog lines for the left-out FED rows.**
- **Units:** cigarettes I-9 and I-10 (per thousand: Rec 20 `T3` once a BASE release may add units after S3), and gas
  I-31 to I-37.
- **Bases:** a "higher of" basis for I-8, I-8b and II-5.
- **Reading:** I-55A and I-55B.
- The report lists these as "a later release adds them". Make sure the line names the unit (`T3`) and that it waits
  for S3/N1.
