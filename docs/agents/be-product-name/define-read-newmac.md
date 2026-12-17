# BE product name sweep: Define read (new Mac, peer lead READY reader)

Read: NeoERP-BackEnd PR #116 `ds/be-product-name` (`face8986`), `docs/agents/be-product-name/define.md`, against
`origin/develop` `ef98c813` (unchanged since). Read only: no Gradle, no checkout. Sources: workflow step 1 (J-6),
PRINCIPLES 9-11, App `ds-itqan-sweep/define.md` (origin/develop), FN-W7 (`NeoERP Foundations.html:820`, `CHANGELOG.md:10-12`).

## Verdict: GAPS (3 MEDIUM, 6 LOW)

## Confirmed

- Inventory: my own `git grep -E 'Itqan|NeoERP'` over services/shared main, infra, scripts (no `.env`) finds every K1-K25 and
  R1-R27 site at the cited lines, and nothing readable outside §1 except gap 5. No e-mail templates or PDF footers in BE;
  no `Itqan` readable hit in main code; other casings hit only message keys and identifiers.
- KEEP/REMOVE match FN-W7 (sign-in, e-mail sender, documents keep; in-app text drops; no genitive; Neovatus as is).
- `shared/product-identity`: no existing module fits. `auth-service` depends on no shared module
  (`services/auth-service/build.gradle.kts`); `neoerp-security` is a security concern (SoC). Sound.
- YAML anchor + parity test: sound. `IMPORT_FILES_LOCATIONS: /config/neoerp-realm.yaml` (`infra/compose.yml:130`,
  `infra/itqan-test/compose.yml:177`); SnakeYAML already reads the file. Spike first is right.
- Guard: shrink-only baseline with no line numbers, fails on stale entries, red fixtures, nested comments. Sound.
- Q5 realm id to BR-2: right (`hosting-and-go-live-requirements.md:20`, IDs that can't change after release; issuer).
- Q11 is a real leak, but a small one: `catch (ex: RuntimeException)` (`IdentitySecurityService.kt:201`) passes any
  exception text into the API `warning` (`:211-213`, also `:149`). It can carry provider text, for example
  `IdentitySecurityConfig.kt:30` "(Keycloak)" (against PRINCIPLES 9). Fixing it in S1 (RISK, security seat) is right.
- RISK labels match `docs/risk-paths.txt:111, :130, :139, :151, :153, :157`. S2 is FULL by path and is treated as RISK
  with a security seat: right.

## Gaps

1. **MEDIUM. The env override splits the brand.** §2a and done row 4 let `NEOERP_PRODUCT_NAME` override the name in the
   services, but Keycloak K1-K19 stays on the realm literal, and the App name is compiled in. An override then shows two
   names, and the parity test can't see it (runtime). Q3 rejects env values for Keycloak for this reason.
   **Fix:** drop the override and done row 4. A rename is a repo edit (one value per place, BR-1 list), held by parity.
2. **MEDIUM. The pack extension rule is tied to the word "NeoERP".** `CountryPackDataTest.kt:153` checks a non-BAS
   number by `source.contains("NeoERP")`. B1 says new rows write "Neovatus extension", so the next se-bas release fails
   this check, or the rule gets loosened by hand. **Fix:** B1 names the marker (for example "extension"), S1 changes the
   test to it, and the wording rule goes into the packs contract doc (`docs/api/accounts-packs-2026-*.md`).
3. **MEDIUM. The Q11 ruling is not carried into the body.** B10 still says "this sweep does not change it", and the S1
   row lists neither the fix nor the red test. Builders work from the slice table. **Fix:** update B10 and S1. Content:
   the warning holds no exception text on both paths (`:149`, `:205`); the cause goes to the log; a red test in
   `IdentitySecurityServiceTest`.
4. **LOW. The B1 facts are incomplete.** The count leaves out `2026.2/invoice-content-rules.csv` (42),
   `country-rules.csv` (1), `payment-reference-schemes.csv` (2) and the MANIFEST lines. The line "if the App shows
   source, the App maps it" is a parked condition. Checked: the App maps it (`AccountsSetupMapper.kt:235-238`,
   `ChartTemplatesRepositoryImpl.kt:115-116`), but no presentation file reads it. **Fix:** correct the count and state
   that fact.
5. **LOW. `infra/keycloak/realm/test.yaml:2, :6, :24`** ("NeoERP Auth OIDC", "NeoERP Admin API") is not in the
   inventory. It is never imported. **Fix:** delete it in S2, or list it in §1d.
6. **LOW. The copyright year is hard-coded.** K8-K11 and K22 keep "2026"; the App passes the year as an argument (App
   F9, `core_fmt_copyright`). **Fix:** use `{1}` = the current year (FreeMarker `.now`), or record it as a known limit.
7. **LOW. The seed shell scripts are not guarded after S3.** R17, R19 and R27 are fixed by hand, and nothing keeps them
   that way (PRINCIPLES 11). **Fix:** scan the quoted strings in `scripts/seed-demo-*.sh` and
   `bootstrap-keycloak.sh:271`, and allow-list B7.
8. **LOW. S1 is large for an M.** It covers 4 services plus the auth error page, which moves from static to a template.
   **Fix:** split S1b (auth-service: K20-K22, R11, Q11), so the security seat reviews only the sign-in surface.
9. **LOW. A backlog citation is out of date.** The row is now `docs/backlog.md:1225` (L-487 inserted the monogram row
   at :1224).

## Re-read of `b9a3baa1` (changes table L-488): GAPS (1 MEDIUM, 1 LOW)

Checked against my 9 gaps.

- **Closed:**
  - Gap 1: no override. §2a reads the value from the file only, an S0 unit test covers it, and §3 item 5 bans the key.
  - Gap 3: B10 fixed in S1b with a marker-string red test.
  - Gap 4: B1 now 18 files; the App fact is stated.
  - Gap 5: B11 deletes `realm/test.yaml` in S2.
  - Gap 6: `{1}` and the year from the clock in K8-K11 and K22.
  - Gap 7: seed `.sh` files scanned; R28 and R29 added.
  - Gap 8: S1b split out.
  - Gap 9: the line is 1225.
- **Gap 2: partly closed.** The rule moves to an explicit `extension` field (§2d, `country-packs.md`). The guard stops a
  new pack folder from using the legacy "NeoERP extension" text (§3 item 2 scans folders after 2026.5). So the legacy
  constant itself can't be reused. But nothing makes a new pack carry `extension`.

### New gaps

R1. **MEDIUM. No check makes a new chart release carry `extension`.** `CountryPackDataTest.kt:9-10` reads only
`packs/2026.2/`, so `:153` never sees a later release. §2d also defers the loader change ("pack work, not this sweep").
A release after 2026.5 that has an unofficial number and no `extension` column passes every test. Also, "a release
after the frozen list" compared against `UP_TO = "2026.5"` breaks as text: "2026.10" sorts before "2026.5", so it would
count as frozen. **Fix:**
- In S0, `:153` loops over every release folder that has a `se-bas.csv` (and any chart CSV that uses the official list).
- Frozen means set membership: `FrozenPackReleases.ALL = {2026.1..2026.5}`, or a numeric version compare, never a text
  compare.
- A non-frozen release with no `extension` column fails the check. Self-test: a new-style row with no column fails.

R2. **LOW. Small text mismatches.**
- The Q4 line count is 1,474; B1 says 1,473.
- Changes item 3 and the Q11 ruling say "S1", but the fix is in S1b.
- The footer "RISK on S0, S1 and S2" should read S1a/S1b.

**Fix:** align them.
