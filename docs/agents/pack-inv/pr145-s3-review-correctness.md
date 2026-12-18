# PR #145 PACK-INV S3 (V99, Accounts chart delta 2026.6): correctness and money seat

**Verdict: FIX.** There is one MEDIUM finding: the "untouched account" match for existing books. Fix it in the same
round as the SE row. Apart from that, and the known SE `INVENTORY_PROVISION` placeholder, the slice is merge-ready.
V99 has not run on any shared database, so it may still change (rule 12, first bullet).

- **Reviewed:** BE `origin/pack/pack-inv-s3` at `7f2d9c816`, against `origin/develop...` (30 files).
- **How:** read only, with no Gradle and no scripts. Every claim was checked with `git show`/`git grep` at that head.
- **Inputs:** `docs/agents/pack-inv/s3-report.md`; Define §4.4, §5 S3 and §7 rules 10–13 with the N1 exception; WS
  `docs/agents/pack-inv/verdict-oldmac.md`.

## Check results

| # | Check | Result |
|---|---|---|
| 1a | Named release only | Pass. `reference.csv` names `REFERENCE,BASE,2026.6,f799e9d9…`, which equals the S1 pin (`shared/reference-pack/src/test/resources/reference-pack-checksums.txt:4`). `Pack2026_6Inventory.kt:38-43` refuses a non-BASE row, then any release whose pack-core `releaseSha256` differs. `ReferencePack.loadBaseRelease` loads exactly one BASE release through `PackReader` (verified), even when `RELEASES.txt` does not list it, and refuses a bad name. I recomputed the delta `MANIFEST.txt` hashes and all 4 match their files. |
| 1b | +2 roles, +8 units, all others equal | Pass. A table role missing from the release fails, and so does any field difference (`:92-104`). Only `ADDED_ROLES` may be new, with sort order above the old maximum, and both must exist (`:108`). Units: a table unit missing from the release fails, and so do name, local name or order differences. A new unit is inserted as UNCHECKED. INFO-1 covers the unit list. |
| 1c | Release recorded | Pass. `accounts.reference_releases` (PK module, country, release) is created and gets one row (`:51-65`). It gets the schema's default grants and has no company rows, so no RLS is needed (§4.7). |
| 1d | Idempotent, safe on live books | Partly. Flyway runs V99 once, in one transaction. The `CREATE TABLE` and the `== 1` template update fail closed on a re-run instead of writing twice. Every company write is guarded by `NOT EXISTS`. There is no chart write on live books: SE gets no account (test 6), and the only `accounts` write is `allowed_dimensions` on the mapped item-role accounts. The mapping is dated from `accounts_setups.created_at::date` as in V85. **But the match is not "untouched" (MEDIUM-1), and the lock set is narrower than the 2026.4/2026.5 precedent (LOW-1).** |
| 1e | Forward-only, rollback-aware | Code: forward only, nothing destructive. Docs: rule 12 is not written down (LOW-4). |
| 1f | Migration number | Pass. I checked every `origin/*` ref: V99 exists only on `origin/pack/pack-inv-s3`, and no branch has V100 or higher. |
| 2 | Account numbers | Pass. The table below is checked against the repo's own chart CSVs (2026.1 and 2026.2) and the Define. |
| 3 | Item dimension inert | Pass. No posting path accepts an unchecked item id. Details below. |
| 4 | Drift guard | Pass, and stricter than S1. Details below. |
| 5 | Changed tests | Honest. One small coverage loss: LOW-3. |
| 6 | Reds | Honest. One count discrepancy: INFO-3. |
| 7 | Docs | The App user-guide line is in the report's "Left" list only. It needs to reach the App lead's list (INFO-5). |

### Accounts against the chart sources in the repo

Each row gives the chart row in `packs/2026.2/*.csv` and how it was verified.

**`INVENTORY_PROVISION`**

| Chart | Account | Chart row | Verified against |
|---|---|---|---|
| BASE | 1490 | "Provision for obsolete inventory", ASSET, subtype INVENTORY_PROVISION, CREDIT, control none | IAS 2.9 and 2.28–2.33. This is NeoERP numbering, with no national standard number. |
| PK | 1490 | Same row | SECP presentation, NeoERP numbering. No statutory number exists. |
| DK | 1490 | "Nedskrivning af ukurante varer" | Erhvervsstyrelsen standardkontoplan, *closest* mapping (nedskrivninger primo), as the chart row states. |
| FI | 1490 | "Vaihto-omaisuuden epäkuranttiusvaraus" | Finland has no mandated number. |
| IS | 1490 | "Niðurfærsla úreltra birgða" | Iceland has no mandated number. |
| NO | **1498** | "Nedskrivning for ukurans", with the note "NeoERP extension inside the NS 4102 group", SAF-T std ref 1460 | **1498 is not an NS 4102 standard account.** It is our extension. The SAF-T grouping is 1460. The NS 4102 text itself is not in the repo: **unverifiable** beyond the chart row. |
| SE | — | Placeholder, failing by design | BAS 2026 has not been read. |

**`ACCRUED_PURCHASES`**

| Chart | Account | Chart row | Verified against |
|---|---|---|---|
| BASE, PK, DK, FI, IS | 2960 | "Accrued expenses", LIABILITY, ACCRUAL, control none | IAS 37.11(b) fits: goods received, not yet invoiced. DK is a *closest* mapping to 8040 "Øvrig anden gæld". |
| NO | 2960 | "Påløpt kostnad" | SAF-T 1.30 standard account 2960 (repo chart row). |
| SE | **2990** | "Övriga upplupna kostnader och förutbetalda intäkter", ACCRUAL | BAS 2026 v1.1 as quoted in the repo row. This is correct: SE 2960 is "Upplupna räntekostnader" (accrued interest), so 2960 would be wrong for SE. The BAS PDF itself is unread and the evidence is UNCHECKED, so this is **unverifiable against BAS** until the SE read. |

All rows equal Define §4.4 item 2. Every target account is a free posting account of an allowed type (`templateRole` requires
exactly one hit). That is proven for the PUBLISHED versions by tests 3 and 7.

### Item 3: the item dimension is inert

- `PostingValidator.kt:699-707` has no ITEM branch, and `PreparedLine` (`:120-132`) has no item field.
- `ExtraDimensions` (`DimensionValues.kt:116-123`) has no item.
- `BudgetDimensions.kt:77` refuses `itemId` as NOT_AVAILABLE, whatever `allowed` says.
- `SpreadingChecks.SET_DIMENSIONS` leaves ITEM out.
- No SIE path reads item.
- `refuseUnsupported(itemAllowed = false)` runs on the journal, recurring, machine, receipt, payment and write-off
  bodies.
- `itemAllowed = true` appears only on the AR/AP document bodies. Those store their own `item_id`, and their posting
  lines are built without an item. That behaviour is unchanged by S3, because no code tests `item` against
  `allowed_dimensions`.

Conclusion: no posting path accepts an unchecked item id. Test 11 is a fair tripwire, but it has a gap (LOW-2). The
write-through follows the resolver's order (`DimensionRuleResolver.kt:24-45`): own rule, then range, then chart. Headers
are skipped, and a non-digit number is in no range.

### Item 4: the drift guard

- **S1 parity test:** table ⊆ latest release with equal values, and the difference is exactly 2 roles and 8 units.
- **New pair:**
  - `PackLoaderDatabaseTest` checks the *full* equality of roles and units with the **recorded** release, and checks
    that the recorded checksum equals that release's checksum. Without a recorded row, it fails.
  - `ReferencePackLockstepTest` checks that the newest BASE release in `RELEASES.txt` equals the recorded release.
    Any later BASE release fails it until an Accounts migration loads that release.
- **Strictness:** the pair is at least as strict as the S1 test, and stricter on equality.
- **Gate lines:** both tests took the S1 test's `docs/risk-paths.txt` and floor lines in the red commit `aeab1db41`, so
  no commit is left without a guard.
- **Remaining gaps:** see INFO-2 and LOW-5.

## Findings

### MEDIUM-1: existing books get the role on an account that is not the template's account

- **Where:** `Pack2026_6Inventory.kt:169-191` (the join at `:182`).
- **Problem:** a company account qualifies on number, ACTIVE, `control_kind = 'NONE'`, not a header, an allowed type,
  and not currently mapped. There is no origin check. That lets two kinds of account through:
  - an account the company **added itself** with that number. `ChartService.kt:228-252` copies type, subtype and
    control from a sibling and sets `templateRef = null`;
  - an account brought in by SIE import.

  **Example:** a company renumbers the template's 2960 and adds its own 2960 "Accrued bonuses" (LIABILITY, control
  NONE). It gets `ACCRUED_PURCHASES` on that account, back-dated to its setup date. INV-5 and PUR period-end accruals
  would then post to it.
- **Rule broken:**
  - Define §4.4 item 3 says "the company's chart holds the **template's** account".
  - The brief says "only where their account is untouched".
  - The repo's own precedents for live books are stricter: `Pack2026_3Writer.kt:176` requires
    `a.template_ref IS NOT NULL`, and `Pack2026_5.kt:108` requires `template_ref` plus subtype.
  - The docs repeat the claim: `chart-and-used-for.md:41` says "where the account is untouched".
- **Fix:**
  - Add `AND a.template_ref = t.code || '@' || t.version || ':' || a.number` to the join. That is the 2026.5 form,
    where `t` is the company's own `chart_template_id` row. Also add `AND a.subtype = <the PUBLISHED template row's subtype>`,
    which is INVENTORY_PROVISION or ACCRUAL.
  - Add one red-then-green case to `aCompanyThatChangedTheAccountIsLeftAlone`: a company with a user-added 2960
    (`template_ref` NULL) gets no `ACCRUED_PURCHASES` mapping.

### LOW-1: lock set narrower than the precedent for live-book writes

- **Where:** `Pack2026_6Inventory.kt:48`.
- **Problem:** V99 reads and writes `accounts.accounts` and reads `accounts_setups`, `coa_templates` and
  `coa_template_accounts`, but it does not lock them. `Pack2026_4.kt:38`, `Pack2026_5.kt:40` and `Pack2026_5Pk.kt:15-16`
  all lock `accounts_setups` and `accounts`. Because of the gap, a concurrent create-books or account edit during a
  rolling deploy can do either of these:
  - read the pre-V99 template, so a new company gets no role or item tag;
  - change an account between V99's check and its insert.
- **Fix:** add `accounts.accounts_setups`, `accounts.accounts` and `accounts.coa_template_accounts` to the `LOCK TABLE`.
  Use SHARE ROW EXCLUSIVE, as `Pack2026_5`.

### LOW-2: test 11's tripwire misses the engine's own line type

- **Where:** `Pack2026_6Test.kt:29-34`.
- **Problem:** the tripwire watches `PostingLineCommand`, `DraftLineInput` and `ExtraDimensions`. It does not watch
  `PostingValidator.PreparedLine` (`PostingValidator.kt:120`), which is the type step 6 actually checks.
- **Fix:** add `com.neovatus.accounts.application.service.posting.PreparedLine` to the list.

### LOW-3: the resolver-equals-column invariant is no longer checked after V99 on existing books

- **Where:** `DimensionRulesMigrationTest.kt:60-66`.
- **Assessment:** moving the migration target to V98 is honest. The test is about V80, and V99 adds `item` on purpose.
- **What it loses:** the only check over *every* existing account that the resolver output equals `allowed_dimensions`
  at the head. V99 writes the column directly through SQL, not through the resolver. `Pack2026_6MigrationTest` checks
  only named accounts.
- **Fix:** keep the V98 assertions, then run `BooksFixture.migrate(db.jdbcUrl, null)` and call
  `assertResolvedEqualsColumn(db, companies)` again.

### LOW-4: rollback (rule 12) is not written down

- **Where:** `docs/api/accounts-packs-2026-2.md:1342-1358` and `packs/2026.6/inventory/notes.md`.
- **Problem:** neither file states rule 12. Rule 12 says: revert the PR before V99 reaches any shared database; after
  that, go forward only (supersede the mappings with `superseded_at`; remove PACK `item` rows only where no line uses
  them; the role rows stay).
- **Fix:** add one paragraph to the V99 section. `notes.md` is hash-locked, but it is still editable now because V99 is
  unreleased.

### LOW-5: role countries are outside both V99's equality check and the drift guard

- **Where:** `Pack2026_6Inventory.kt:84-109` and `PackLoaderDatabaseTest.kt`.
- **Problem:** Accounts keeps `account_role_countries` (12 rows, from `Pack2026Writer.kt:30`), and the shared BASE 2026.6
  has `account-role-countries.csv` with 12 rows. Neither V99 nor the loader test compares them. This is not a regression,
  because the S1 test did not compare them either.
- **Risk:** a later BASE release that changes role countries would pass both checks once its Accounts migration records
  it.
- **Fix:** compare `(role_code, country)` in V99 and in `PackLoaderDatabaseTest`, or state in the Define that role
  countries stay Accounts-owned.

### LOW-6: NO companies on the retired NO 2026.1 chart get no provision mapping

- **Where:** `chart-mappings.csv:7` and `Pack2026_6Inventory.kt:182`.
- **Problem:** NO 2026.1 held the provision at **1490** (`packs/2026.1/no-ns4102.csv`), and no migration renumbers it to
  1498. Those books get nothing. This fails closed: INV-5 refuses with `ROLE_UNMAPPED`.
- **Fix:** after the MEDIUM-1 fix, match by the company's own template-version row with subtype `INVENTORY_PROVISION`
  instead of the CSV number. Otherwise, list it as a known gap in the V99 docs.

### INFO

1. **Units.** V99 inserts *any* unit the pinned release adds. It does not check the named eight
   (`Pack2026_6Inventory.kt:117-143`). The pinned checksum and `BudgetRulesApiTest` (38) bound the set, so this is
   acceptable. A `check(added == PACKAGING)` would restore the S1 test's explicit list cheaply.
2. **`recorded()` and a second BASE row.** `PackLoaderDatabaseTest.recorded()` uses `.single()` on the BASE rows
   (`:50`). The migration that loads BASE 2026.7 will make both guards fail closed until it picks the highest release.
   That is acceptable, but note it in the README.
3. **Red run count.**
   - The four named classes hold 14 tests. The report says "31 run, 12 failed".
   - The 12 failures match exactly the expected set: tests 1–5 and 7–10, SE, the loader test and the lockstep test.
     Tests 6 and 11 passed, and the report discloses that.
   - The red stubs (`TODO()` and a no-op V99) follow the S1 "tests over stubs" precedent. Each failure is an assertion,
     through `runCatching`.
   - The builder should correct or explain the 31.
4. **No version bumps and no audit rows.** V99 does not bump `dimension_rules_version` or `accounts.version`, and it
   writes no audit-outbox rows. This follows the V80 and V85 precedents. The mapping rows record `changed_by = 'system'`
   and a reason.
5. **App.** The "Used for" user-guide line (two roles) exists only in `s3-report.md` "Left". The new-Mac lead should put
   it on the App lead's list or in PROJECT-STATE. App knock-on: `allowedDimensions` now contains `item` on COGS,
   adjustment and PPV accounts in the chart and template payloads.
6. **Money invariants.** Workflow step 8 runs them on the stack, which applies V99 to a shared database. Run them only
   after the SE row is in V99's final bytes. Otherwise rule 12 makes the SE change a new migration.
7. **Counts.** The count changes are all exactly +2 roles or +8 units, with comment lines naming V99:
   - `RoleMappingApiTest` 71→73;
   - `PlatformChartTemplatesTest` 79→81;
   - `PackLoaderTest` 79→81 (twice);
   - `BudgetRulesApiTest` 30→38.

   The `KNOWN_FILES` re-pins in `risk-check.sh` cover only those head and count lines.

## Before merge

1. Fix MEDIUM-1 with its regression test, proven old FAIL and new PASS.
2. Fix LOW-1 to LOW-4 in the same round, or move them to a fix-lane row. LOW-5 and LOW-6 need either a decision or a
   docs line.
3. Do the SE BAS 2026 read, add the SE row and V85-shape template account, re-hash the manifest, and drop the
   placeholder.
4. Run the money invariants on the stack at the merge, after step 3.

## Re-check 1

**MERGE.** The fix round closes MEDIUM-1 and LOW-1 to LOW-5, and LOW-6 is acceptable as documented. The SE provision on
1469 is right. What remains is small:

- R1-1 is a textual conflict with develop (#143), resolved in the merge commit.
- R1-2 and R1-3 are docs-only LOWs. The lead can do them at the merge, so no re-review is needed.

The targeted run must be repeated on the merge result (workflow step 8). Then run the money invariants on the stack.

- **Reviewed:** BE `origin/pack/pack-inv-s3` at `1ac001150`, against `7f2d9c816` (7 commits, 17 files).
- **How:** read only, with no Gradle. I recomputed the 5 delta files' hashes and all match `MANIFEST.txt`. Merge
  simulated with `git merge-tree` against `origin/develop` `88c6db292`.

### 1. MEDIUM-1: closed

- **Fix:** `Pack2026_6Inventory.kt:297` now also requires both of these:
  - `a.template_ref = t.code || '@' || t.version || ':' || a.number`, which is the company's own chart version, in the
    2026.5 form;
  - `a.subtype = ?`, the published row's subtype, which `templateRole` returns.
- **Effect:** an account the company added or imported (`template_ref` NULL) can no longer qualify.
- **Regression test:** `Pack2026_6MigrationTest.anAccountTheCompanyAddedOrMappedElsewhereGetsNoRole`. The NO_ADDED
  company renumbers the template's 2960 and adds its own 2960 "Accrued bonuses" with no `template_ref`. The report
  shows red mapped it (`(2960, 2026-10-06)`) and green maps nothing. The same test covers the already-mapped guard
  (NO_MAPPED keeps `DEFERRED_INCOME`).
- **Still green:** tests 4 and 5 (NO 1498, DK 1490; PK, FI and IS left alone), so the `template_ref` format matches
  what create-books writes.
- **Docs:** they now say "the chart's own and untouched", in `chart-and-used-for.md` and the API § V99.

### 2. LOWs

| Finding | Status | Evidence |
|---|---|---|
| LOW-1 locks | Fixed | `:52` adds `accounts_setups`, `accounts` and `coa_template_accounts` in SHARE ROW EXCLUSIVE, as 2026.5. |
| LOW-2 tripwire | Fixed | `PreparedLine` added to `Pack2026_6Test`. |
| LOW-3 whole-chart check | Fixed, stronger than asked | `DimensionRulesMigrationTest` keeps the V98 checks, then migrates to the head. It asserts that the only column changes are `+item` on the accounts mapped to the three cost roles (at least one must change), and that the resolver equals the column on every account. |
| LOW-4 rollback | Fixed | A rule-12 paragraph is in API § V99 and in `notes.md`, which was re-hashed. |
| LOW-5 role countries | Fixed | V99 `roleCountries` (`:126-135`) checks set equality, and `PackLoaderDatabaseTest` compares the set too. |
| LOW-6 NO 2026.1 books | Left, explained: **acceptable** | They fail closed (`ROLE_UNMAPPED`). V99 logs them (`leftAlone`, ids only). Their 1490 has `template_ref NO@2026.1:1490`, is an ASSET with control NONE, and can be mapped in one step in the role editor. 2026.1 is retired, and only dev books can sit on it (dev: no legacy constraints). A versioned mapping row would have no source. |

Also new, and a good addition: `leftAlone` plus logging in V99 meet Define §7 rule 6's "listed". Its test,
`v99ListsTheCompaniesItLeftAlone`, was red and then green.

### 3. SE `INVENTORY_PROVISION` = 1469: the right account

- **BAS source:** WS `docs/reference-sources/bas/README.md` quotes BAS 2026 p 5, group 14: "1469 Förändring av lager
  av handelsvaror". The same quote lists 1466 "Nedskrivning av varor VMB" (VMB only) and 1490 "Övriga
  lagertillgångar" (other inventory, not a provision).
  - I could not render the PDF here (no `pdftoppm`), so I checked the README excerpt and the recorded SHA-256, not the
    page itself.
- **Define rule:** Define §4.4 item 2 says that if BAS lists 1469, 1469 is used as a BAS account with its BAS name and
  BAS as the source. BAS lists it, so this follows the rule.
- **Swedish practice:** a 14x9 "förändring av lager" account is where inventory write-downs (inkurans) are credited
  against the stock.
- **The added row:**
  - It is copied from BASE 1490: ASSET, INVENTORY_PROVISION, CREDIT, control NONE, `branch`.
  - It sits under SE header 14; V99 refuses the copy if the header is missing.
  - It gets its own BAS names and source, KTYP T, and the SRU columns empty with a `none:` source.
  - The balance-sheet layout already maps it: `BS_NORDIC_SE` maps `ASSET INVENTORY_PROVISION` to `CURRENT_ASSETS`
    (`V13__a3_year_end.sql:300`).
  - Tests: test 3 asserts SE 1469. `aNewSeCompanyGetsTheProvisionOn1469AndNo1490` proves that new SE books map it and
    have no 1490.
  - The count changes are honest: SE 274→275 (×2), posting accounts 207→208, and the `PlatformChartTemplatesTest`
    re-pin.
- **Scope note (INFO):** 1469 is BAS's account for *trade goods*. Write-downs of raw materials (1419) and finished goods
  (1459) will also land on 1469 through the one role. That is acceptable for now. A per-category write-down account is
  an INV-5 / ACC-ITEM-LINES question.

**Missing SRU code: not a merge blocker, but a statutory gap that needs a record.**

- **What happens now:** with no SRU, `SiePreflight.kt:101-110` warns `SIE_SRU_MISSING` and names 1469 as soon as it has
  a balance. It warns; it does not block. So the INK2R SRU file would leave out 1469's credit balance, and the
  inventory field (the 1460 interval is 7243) would be reported *gross* of the write-down.
- **Why it can wait:** no SE customer is live, and existing SE books do not get 1469.
- **R1-3 (LOW):** add the record. See R1-3 below.

### 4. P-41: correct

The P-41 row in `hosting-and-go-live-requirements.md:68`:

- carries the S2 report's "SRO 648 decision" gate text, which the builder handed to the coordinator;
- matches WS `docs/backlog.md:1358`. SRO 692(I)/2019 is the amendment the S2 correctness review found.
  SRO 1223(I)/2021 rows 14 and 15 are in WS `docs/reference-sources/fbr/`;
- uses a number that is unique on every `origin/*` ref (only this branch has P-41);
- names the gate "Before any PK customer goes live", status Open.

**INFO:** the S2 text also said that today row 15 charges 4 % further tax with no exclusion. One clause saying so would
make the row self-explanatory.

### 5. Against #143 (S2, merged at `88c6db292`)

| # | Severity | Finding | Fix |
|---|---|---|---|
| R1-1 | Merge chore | `docs/risk-paths.txt` has a textual conflict. develop keeps the S1 parity line and adds S2's `TaxClassCodesDatabaseTest` line; S3 replaces the parity line with its three test lines. | In the merge commit: drop `SharedReferenceParityDatabaseTest`, and keep S2's `TaxClassCodesDatabaseTest` and S3's `PackLoaderDatabaseTest`, `ReferencePackLockstepTest` and `Pack2026_6MigrationTest`. |
| R1-2 | LOW (docs) | `shared/reference-pack/README.md:63` still says "0. Before S3 merges, a new BASE release adds no role and no unit". That is the closed rule-11 exception, a leftover S3 did not update. | Replace it with: "A BASE release that adds or changes a role or a unit ships in the same PR as the Accounts migration that loads it by name (rule 11)." |
| R1-3 | LOW | The SE 1469 SRU codes are only in `s3-report.md` "Left". There is no gate row and no backlog line. | Add a row to `hosting-and-go-live-requirements.md` (e.g. SE launch: "1469 INK2R/NE SRU codes quoted from the BAS SRU kopplingstabell before an SE company files INK2 with a 1469 balance; until then the SIE preflight warns `SIE_SRU_MISSING`"). Or add the codes now from the interval table if the lead reads it. |

**No semantic conflict.** I checked these points:

- S2 does not touch the BASE folder. BASE 2026.6 is still pinned `f799e9d9…`, as V99's `reference.csv` names.
- S2 adds only country releases (DK, FI, IS, NO, PK, SE 2026.6) to `RELEASES.txt`. The lockstep test, `loadBaseRelease`
  and `PackLoaderDatabaseTest` read BASE only.
- `TaxClassCodesDatabaseTest` reads tax packs, which V99 does not touch.
- `verify-test-floor.txt`, `risk-check.sh` and `ReferencePack.kt` auto-merge. The merged floor file holds both sets of
  `class=` lines and no parity line.

### INFO

- **Existing SE books.** "Existing SE books get `INVENTORY_PROVISION` once they add 1469" (API § V99, `notes.md`)
  reads as automatic. In fact the company adds 1469 through `POST /accounts` with a `likeAccountId` from group 14, then
  maps the role in Used for. The copied subtype and control come from the account they choose to copy, and must be
  control NONE for the role. One sentence saying this would help the App lead's user-guide line.
- **The `leftAlone` log.** It exists only in the Flyway start-up log. Keep a copy of the stack's V99 log lines with the
  merge record.
