# PR #149 (fix/pack-inv-s3-reds) — security / gates seat review

Head reviewed: `0bd20513ac056963805fe336fa0e456e8fe5cac2`, base `origin/develop` (`e8890daf`), read-only (git diff/show).

## Verdict: MERGE

## Checks

1. **Gates.** `scripts/verify-test-floor.txt:151-155` adds three `<:module> class=<FQN>` lines in the exact form verify.sh parses
   (`scripts/verify.sh:571-592`, `<:module> class=<test class>`), same shape as neighbour line 150 (`TaxClassCodesDatabaseTest`).
   FQNs match the file paths/packages. `min_tests=4180` and every module `min_tests` line unchanged. `docs/risk-paths.txt:365-370`
   adds four plain repo-relative paths with a `#` comment, same as neighbours 362-364; all four exist on the branch
   (`git cat-file -e` OK). The diff of both gate files is additions only: nothing removed or weakened.
   `BudgetContractApiTest.kt` is not changed, so its KNOWN_FILES pin (`scripts/risk-check.sh:338`, blob `d057da55`) still holds;
   the three changed/new test files have no READ_SCAN_ERE (`scripts/risk-check.sh:298`) hit, so no new pin is needed.
2. **No production code or migration.** `git diff --name-status`: 1 report, `docs/api/accounts-budgets.md`, the units fixture,
   the two gate lists, two test files modified and one test helper added. Nothing under `src/main` or `db/migration`.
3. **Test helper** (`.../persistence/pack/Inventory2026_6Delta.kt:15`) reads only the classpath resource `packs/2026.6/inventory`
   through `Pack2026_6Inventory.read` (hash-locked, `Pack2026_6Inventory.kt:33`); no file system, env or network. It is a
   stateless object (lazy static init from immutable resources), so no test-order dependency. `applied` refuses a row that already
   had a role (`:34`); `ExpenseLines2026_5Test.kt:74` asserts the same; `withItem` is idempotent and keeps D3 order.
   The tests still compare whole rows strictly: `ExpenseLines2026_5Test.kt:56-59` pins the added-number set exactly and compares
   the full metadata map; `PakistanLayouts2026_5Test.kt:43` (account count +2) and `:49` (full `TemplateAccount` equality) unchanged in strength.
   Each test uses `BooksFixture.fresh()`.
4. **Safety controls / money-rights.** None lowered. The expected-value change is narrow: only the enumerated V99 delta (role,
   `item` OPTIONAL, added accounts), derived from the same hash-locked files V99 reads; any other drift of a published row still fails.
   The three classes become floor + RISK, which raises the bar.

## Findings

- **LOW-1** `docs/risk-paths.txt` (no line): `docs/api/fixtures/app/accounts/budgets/units-of-measure.json` is the expected value of
  `BudgetContractApiTest` (`BudgetContractApiTest.kt:13-15,84-86`) but is not a RISK path. Failure scenario: a later change edits
  the fixture together with the server answer and is graded NORMAL. Weak, because the test compares the fixture with the live
  server answer, so the fixture alone cannot make a wrong answer pass. Fix (optional, later batch): add
  `docs/api/fixtures/app/accounts/budgets/**` to risk-paths. Not a merge blocker.
- **Note** (not a finding): the helper takes its expected delta from the same files V99 applies, so it proves "only the enumerated
  delta changed", not that the delta itself is right; that is `Pack2026_6MigrationTest`'s job (already RISK, `docs/risk-paths.txt:364`).
