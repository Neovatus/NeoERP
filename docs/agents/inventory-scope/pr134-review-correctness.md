# PR #134 (INV-0a, inventory-service skeleton + EV-RLS follow-ups a, b): correctness seat

**Verdict: FIX.** One HIGH: the inventory local profile file is ignored by git, so it is not in the PR. On a clean
checkout `LocalRunPortsTest` fails and the service cannot run locally. There are also three MEDIUMs: no dev DB
passwords in the tracked `.env`, the contract's valuation default differs from the code, and `platform-read-only`
differs from the contract. The skeleton is otherwise a faithful copy. EV-RLS (a) and (b) are met, D16 and D17 are
correct and minimal, and the risk-check pins match. Every fix is small and can go in this branch.

Read-only, no Gradle. BE head `6a978b47f` (`inv/inv-0a-skeleton`) against `origin/develop`
(`git diff origin/develop...6a978b47f`, 110 files). Sources: `docs/agents/inventory/inv-0-define.md` §3.0b, §3.1, §4,
§5, §9; `inv-0a-delta.md` D1–D17; `inv-0a-report.md`; `docs/api/inventory.md`; WS `docs/backlog.md:1260-1264`.
`inv/` = `services/inventory-service/src/main/kotlin/com/neovatus/inventory/`, `invT/` = its `src/test/kotlin/...`.
Every `file:line` is at the head.

## Checks

| # | Check | Result |
|---|---|---|
| 1 | Define done rows | Row 1: the tests exist and the green commit did not change any red test (`git diff 38309f521 e02ea2ca4 -- '*/src/test/**'` is empty). But the architecture run was green only because an untracked file was in the builder's tree (HIGH-1). Row 4: OK. All 8 new or re-pinned `risk-check.sh` hashes equal `git rev-parse 6a978b47f:<path>`, and no other changed file has a stale pin. Rows 2–3: honestly marked "not verified" (INFO-4). |
| 2 | Faithful copy (Define §4) | Mostly OK. `LocalDatabaseGuard` and `RuntimeRoleDataSourceGuard` are identical to payroll's apart from names. The V1 `audit_outbox` is identical to payroll V7. `inventory-db-roles.psql` is identical to realtime's rendered copy. `inventory-db-roles.sh` is realtime's script plus the narrowing. The callbacks, the Flyway locations with `db/rls-callback`, the binder, the endpoint meta-annotation, the step-up kit, `MachineClientCatalog`, gateway `routes[19]` (all three files), initdb, compose and itqan are copied correctly. `build.gradle.kts` gets step-up and the entitlement catalogue through the `api()` of `neoerp-security` (`shared/neoerp-security/build.gradle.kts:27-29`). Drift: HIGH-1 (local profile not committed), MEDIUM-3 (payroll's `platform-read-only=false` copied without payroll's platform check), LOW-3 (token contract not on the shared fixture). |
| 3a | EV-RLS (a) | Met. `RlsEventPolicies` (`shared/domain-events/.../rls/RlsEventPolicies.kt:16-91`) defines the policies and exact grants of all five tables once. `RlsEventStartupCheckTest` proves that the rendered templates match. It also proves that the role script's `GRANT … ON ALL TABLES` is found on all five tables (registry INSERT, UPDATE and DELETE; table-wide UPDATE on outbox, deliveries and inbox). Inventory checks the consumer part (`inv/infrastructure/persistence/InventoryRlsPolicies.kt:66`). `InventoryRuntimeRoleTest.aRerunOfTheRoleScriptWidensTheInboxAndRefusesStartUp` applies the real rendered role copy and gets a refusal in OFF mode. The script is narrowed too (`scripts/inventory-db-roles.sh:51-58`, `InventoryDbRolesScriptTest`). The `RlsPolicyCheck` exemption for `WITH CHECK (false)` (`shared/tenant-security/.../RlsPolicyCheck.kt:124-128`) is narrow: it opens nothing, and `USING (true)` is still refused (`InventoryRuntimeRoleTest.aWidenedCompanyPolicyRefusesStartUp`). |
| 3b | EV-RLS (b) | Decided and tested. Requeue: the event's own company. `RlsOperatorCompanyTest` (3 cases, incl. an audit naming another company → rolled back) and `InventoryOrgEventsTest.aRequeueIsAuditedUnderTheEventsOwnCompany`, which reads the row from `inventory.audit_outbox` under company B. Replay: no company. It fails closed and nothing is reset (`RlsOperatorCompanyTest`). Inventory's `replayed` refuses (`inv/configuration/events/InventoryEventsConfiguration.kt:97-102`). Recorded in `docs/modules/shared/domain-events.md` and the README. |
| 4a | D16 | Correct and minimal. Inventory is added to the legal-profiles endpoint only: the annotation `OrgDatedMachineFactsController.kt:15` and the runtime check `:20` via `LEGAL_PROFILE_CLIENTS` (`OrgMachineFactsScopes.kt:61-62`). `read(..., clients = CLIENTS)` keeps every other caller unchanged. `FactsScopePinningTest` proves that branches and history refuse inventory (403). See INFO-2 for the security seat. |
| 4b | D17 | Correct. The four org tests now name V46 and the `inventory` consumer, and their sets match V46 (`EntitlementsChangedEventTest`: inventory, payroll, realtime for entitlements; `OrgEventsV36MigrationTest`: inventory gets facts deliveries; `OrgMigrationOrderTest`: head 46; `OrgRouteRuleParityTest`: legal only). The six auth integration tests gain the inventory secret property. Nothing else lists org consumers or machine clients in a way that needs inventory: `git grep neoerp-realtime-service` leaves only accounts and IAM feeds, which inventory does not consume. |
| 5 | Reds; one assertion | The reds are mostly compile-level, plus one red caused by a missing file (LOW-7). The "one assertion per test" claim is not true for six new tests (LOW-1). The 6 skipped `OrgFirstPartyTokenContractTest` cases are older than this PR (INFO-1). |
| 6 | Docs | The service map (`architecture-and-standards.md:19`, `:37-38`), port 8090 (`inventory.md:43`, README, itqan comment) and the memory total are correct. `inventory.md` IC-2 and §2.1 differ from the code (MEDIUM-2). `AGENTS.md`, the event "why" row and the role-check wording are stale (LOW-4, LOW-5). |

## Findings

### HIGH

**HIGH-1: `services/inventory-service/src/main/resources/application-local.properties` is not in the PR.**
`.gitignore:45` ignores `**/application-local.properties`. Every other service's file is force-added (`git ls-files`
lists all nine). Inventory's file exists only in the builder's working tree
(`git ls-tree -r 6a978b47f -- services/inventory-service/src/main/resources/` has no such file, and
`git ls-files --others --ignored` lists it).
- On a clean checkout (the other Mac, the promotion full run on the exact SHA), `LocalRunPortsTest`
  (`architecture-tests/src/test/kotlin/com/neovatus/architecture/LocalRunPortsTest.kt:24-31`) fails with
  `inventory-service: script 8090, application-local.properties (no server.port)`. The report's "architecture 198/0"
  depended on the untracked file.
- `scripts/run-all-services.sh` would start inventory on Spring's default 8080, the gateway's port (the realtime bug
  fixed in `ee898725b`). It would also have no machine-client secret, because `application.properties:18` has no
  default and the comment at `:15-16` says the local profile sets it. So the service refuses to start.
- **Fix:** `git add -f services/inventory-service/src/main/resources/application-local.properties`. Its keys match
  payroll's (port 8090, datasource URL, Flyway baseline, local client secret line). Then re-run `:architecture-tests:test`
  from a clean worktree of the new head.

### MEDIUM

**MEDIUM-1: the tracked root `.env` has no inventory DB passwords.** It has `HR_*`, `PAYROLL_*` and `REALTIME_*` DB
passwords (`833cba23f`, "local dev database passwords … random values"), but `grep -c '^INVENTORY_DB_PASSWORD='` and
`'^INVENTORY_FLYWAY_PASSWORD='` are 0. `run-all-services.sh:259-262` then warns "it will not start", and
`application.properties:43-46` has no default. `reset-local-dev.sh:69-72` runs `inventory-db-roles.sh`, which then sets
no password. Together with HIGH-1, inventory cannot run on the local stack as committed. This is also why done rows 2–3
could not be run.
**Fix:** add the two keys with random dev values, as `833cba23f` did (do not reuse another service's value). Then run
done rows 2–3 after merge, as the report says.

**MEDIUM-2: the contract's valuation default differs from the code.** `docs/api/inventory.md:33` (IC-2) says FIFO
"from the country pack elsewhere" (everywhere but PK), and `:133` says "Default from the country pack". The code gives
FIFO only for NO, SE, DK, FI and IS, `null` for every other country, and no pack is involved: the country comes from
org's legal profile (`inv/domain/model/settings/InventorySettings.kt:64-66`, `ValuationDefaultsTest`,
`InventorySettingsReadTest.aCountryWithoutADecidedRuleHasNoMethod` expects DE → null). `db-design.md` §8a and the README
already state the narrow rule. The contract is the App's source, so a German company would read the wrong documented
value. `inventory.md:159` also does not say that, on the defaults, a failed legal-profile read is the 503
`ORG_UNAVAILABLE`.
**Fix:** amend IC-2, the `valuationMethod` row and the 503 row to D12's narrow reading, so the lead can accept or change
it in one place.

**MEDIUM-3: `platform-read-only=false` without payroll's compensating check, against the contract.**
`inv/../resources/application.properties:11` copies payroll's `neoerp.security.platform-read-only=false`. Payroll is
safe because it refuses every platform session on every handler with `PayrollPlatformAccessCheck`
(`services/payroll-service/.../configuration/security/PayrollEndpoint.kt`, PC-8/O-8). Inventory did not copy that check.
The library refuses a platform person's write only when the flag is on
(`shared/neoerp-security/.../authz/ServiceAuthorization.kt:89`). Only a READ_ONLY access is refused (`:90`). So a
platform person with FULL Enter-company access may write. This contradicts `inventory.md:182`: "Platform person: writes
403 `PLATFORM_READ_ONLY`" (accounts' setting, `true`). INV-0a has no write, so nothing is exposed today, but INV-1 builds
its writes on this skeleton.
**Fix:** set `true` (as accounts, matching the contract) and add one test once a write exists, or amend the contract
with a decision. Flag it for the security seat.

### LOW

**LOW-1: "One assertion per test" (report table, test KDocs) is not true for:**
- `MachineClientCatalogTest` "inventory-service holds only …" (3);
- `FactsScopePinningTest` "inventory-service reads the legal profile only" (3 `andExpect`);
- `EntitlementsChangedEventTest` "V46 registers inventory …" (2);
- `GatewayPropertiesTest` "inventory routes to its service …" (3 per file, in a loop);
- `InventoryCrossCompanyRouteCoverageTest.theScanFindsAnUncoveredRoute` (3);
- the two refusal cases of `RlsOperatorCompanyTest` (`assertFailsWith` plus `assertEquals`).

**Fix:** split them, or correct the claim in the report.

**LOW-2: the fail-closed paths of the real org client are untested.** In every API test the fake `Countries`
(`invT/delivery/InventoryApiTestSupport.kt:105-117`) replaces `OrgCompanyCountryClient`, and `OrgCompanyCountryClientTest`
tests only `countryIn`. Untested: non-2xx → 503, 401 → token forgotten, wrong `contractVersion` → 503, transport error
→ 503 (`inv/infrastructure/client/OrgCompanyCountryClient.kt:36-52`). **Fix:** one `MockRestServiceServer` test per
path.

**LOW-3: `InventoryFirstPartyTokenContractTest` does not extend the shared `FirstPartyTokenContract`.** Accounts' test,
the source the Define names, does extend it. So the library's lifecycle, READ_ONLY-session, unannotated-handler → 500
and permission-down → 503 cases do not run for inventory. The fixture needs `humanWrite()` (`FirstPartyTokenContract.kt:117`).
Accounts gets one from a test-only controller. The report does not mention this deviation. **Fix:** extend the fixture
with a test-only write controller, or record the deviation and its reason in the report.

**LOW-4: docs say the runtime-role check is `FAIL` in `application.properties`.** `deployment-settings.md:15` and
`db-design.md:1744` say so. But `neoerp.inventory.db.runtime-role-check` is not set in any main properties file. It is
blank, so WARN under `local`/`test` and FAIL elsewhere. Only the test overlay sets FAIL
(`invT/../resources/config/application.properties`). **Fix:** reword both lines. Policy and grant problems are refused
in every mode either way.

**LOW-5: stale docs.**
- `AGENTS.md` §2.1 service boundaries (`:32-40`) has no inventory-service line.
- `inventory.md:399` (§6.2) says the consumed org events feed a "location and branch cache, module state". INV-0a
  answers SKIPPED for both and stores nothing (`inv/application/service/org/InventoryOrgEventHandler.kt:27-29`; the
  README says so).

**Fix:** one line each.

**LOW-6: the test floor does not list the EV-RLS proofs.** `verify-test-floor.txt:97-103` floors five inventory classes,
but not `InventoryOrgEventsTest` (proof (b) on inventory's tables), `RlsEventStartupCheckTest`, `RlsOperatorCompanyTest`
or `InventoryDbRolesScriptTest`. The backlog calls (a) "a DONE row … not optional". **Fix:** add the four class lines.

**LOW-7: the reds do not show the EV-RLS (a) behaviour failing.**
- The inventory, `domain-events` and org reds are compile-level.
- `InventoryDbRolesScriptTest` was red because `scripts/inventory-db-roles.sh` did not exist, not because a re-run
  widened the inbox.
- `RlsOperatorCompanyTest` pins behaviour that #125 already built. It would pass at red if it compiled, which is fine
  for "decide and test".

No test shows the old behaviour failing for (a): running realtime's script unnarrowed on a migrated database grants
UPDATE on the inbox. **Fix (optional, report only):** run the realtime-style script on a migrated database once and
quote the result as the old FAIL.

### INFO

- **INFO-1: the 6 skipped `OrgFirstPartyTokenContractTest` cases were skipped before this PR.** They are `assumeTrue`
  skips in the shared fixture (`shared/neoerp-security/src/testFixtures/.../FirstPartyTokenContract.kt:214`, `:239`,
  `:248`, `:288`, `:316`, `:327`, `:343`, `:369`) for optional hooks org does not provide: company-bound requests and
  the lifecycle-exempt, user-not-found-exempt and read-only-write-exempt paths, among others. Neither the org test nor
  the fixture changes in this diff; the fixture last changed in `c3e6c0445` on develop.
- **INFO-2 (for the security seat): the legal-profile answer carries more than the country.** `OrgLegalProfileV1` also
  carries the company's `profile`, `employerRegistrations` and `displayName` (`OrgDatedFactsDtos.kt:18`), so inventory
  now receives data it does not need. D16's reason (`/facts/resolve` answers the raw country) holds. A narrower answer
  would be an org change.
- **INFO-3: the cross-company refusal is 403, not the Define's 404.** 403 `PERMISSION_DENIED` is the library default
  (`notMemberAsNotFound = false`), matches `inventory.md` §2.1, and done row 2 allows it.
- **INFO-4: what done rows 2–3 leave unproven.**
  - Row 2:
    - real routing through the gateway (`GatewayPropertiesTest` checks the configuration only;
      `gateway-route-check.sh` was not run);
    - org's real answer for INVENTORY (`implemented = false`) giving cause `NOT_AVAILABLE` (org's generic
      `EntitlementResolverTest` only; inventory's module-off test uses `FakeModuleSource` and does not assert the cause);
    - user-service's V67 grant, the real auth token and the legal-profile call, and the org feed poll end to end.

    The company-B refusal is covered on the real security chain (`InventorySettingsReadTest.companyAsTokenWithCompanyBsIdIsRefused`).
  - Row 3 is covered on Testcontainers with the same rendered role copy: `InventoryMigrationTest` (NE001 on
    `company_settings`), `InventoryOrgEventsTest` (unbound inbox count 0) and `InventoryRlsContractTest.verifyAll`
    (all five tables). What is unproven is the local stack setup, which HIGH-1 and MEDIUM-1 currently block.
- **INFO-5: INV-1 will need a backfill of org facts.** The org handler marks both events DONE. When INV-1 starts
  keeping org facts, every earlier event is already DONE, so INV-1 needs a backfill or a first read.
- **INFO-6: the itqan note is correct.** The first itqan deploy after merge needs `--reset` (delta §3). The itqan block
  sets `SERVER_PORT` and the secret from the environment, so it does not depend on HIGH-1.

## Fix-round re-check (head `dff08afc4`; red `5b2347549`, #133 merge `6fb0db6ab`, green `bda9f9229`)

**Verdict: MERGE.** Every HIGH and MEDIUM from both seats is fixed. Every LOW is fixed except LOW-7 (optional, report
only) and security LOW-1, which goes to the backlog. The #133 merge lost nothing and every pin matches the head.
Read-only, no Gradle; `.env` checked only by stat, deleted-line count and key names.

| Finding | Result |
|---|---|
| C HIGH-1 / S MEDIUM-1: local profile | **Fixed.** `services/inventory-service/src/main/resources/application-local.properties` is tracked at `dff08afc4` (force-added; `.gitignore:45` still matches it, as for the other nine). Its keys match payroll's: `server.port=8090`, datasource URL, Flyway baseline 0, issuer, platform URL, no docker-compose. It has no password key. The one secret line is exactly `${INVENTORY_SERVICE_CLIENT_SECRET:neoerp-inventory-service-secret}` (checked by `grep -c` = 1, the same form as payroll's), and production refuses that default (`LocalSecretDefaults`). `LocalRunPortsTest` will now find 8090. The report shows a red on a clean worktree of `5b2347549` and 1/0 on a fresh worktree of `bda9f9229` (not re-run here, no Gradle). |
| C MEDIUM-1: dev DB passwords | **Fixed.** `git diff --stat 6a978b47f dff08afc4 -- .env`: 3 insertions, 0 deleted lines (`grep -c '^-[^-]'` = 0). New key names: `INVENTORY_DB_PASSWORD`, `INVENTORY_FLYWAY_PASSWORD`; the third added line is a comment. They are in the root `.env`, as HR, payroll and realtime. The names match what reads them: `application.properties:38`, `:40`, `run-all-services.sh` (`${upper}_DB_PASSWORD` / `_FLYWAY_PASSWORD`), `scripts/inventory-db-roles.sh:59-60` and `infra/postgres/initdb/02-service-db-roles.sh:49-50`. No value read. |
| C MEDIUM-2: FIFO | **Fixed in the contract; code unchanged (correct).** `inventory.md:33` (IC-2), `:133` and the 503 row `:159` now say: FIFO for NO, SE, DK, FI, IS; `null` for PK and every other country; 503 when the legal profile cannot be read on the defaults. The citation holds. WS `docs/drafts/items-inventory-scope.md` §10 item 5 (`:903-906` area): "Approved by Jabran 2026-11-21 … **FIFO is the default in every Nordic country** … PK keeps the choice under IAS 2". §4.9 (`:589-590`) repeats it. Neither names a default for other countries, so `null` (D12) is the reading that guesses nothing. INFO: §4.9 marks IS "not checked (GK)", but IS is still a Nordic country under the approved sentence. |
| C MEDIUM-3: platform writes | **Fixed.** `application.properties:13` `neoerp.security.platform-read-only=true`, as accounts and `inventory.md:182`. Proven by `InventoryFirstPartyTokenContractTest.aPlatformPersonInAFullSessionMayNotWrite`: a FULL Enter-company session holding the code on a test-only guarded POST gets 403 `PLATFORM_READ_ONLY`. That test was red with `(200, null)`. Not copying payroll's platform check is right, because the contract allows platform reads in a session. |
| C LOW-1: one assertion | **Fixed.** The six tests are split (MachineClientCatalog, FactsScopePinning, EntitlementsChanged V46, GatewayProperties, route scan, RlsOperatorCompany). |
| C LOW-2: org client paths | **Fixed.** `OrgCompanyCountryClientHttpTest` covers six cases on a local HTTP server: org 500, another contract version, no token and org unreachable each give 503; a 401 drops the cached token. These are coverage only (they pass on the old code), which is right for a LOW. |
| C LOW-3: shared token contract | **Fixed.** The test now extends `FirstPartyTokenContract` at tier 2. A test-only `ContractController` (`/api/inventory/contract/write` under `@InventoryEndpoint`, plus an unguarded GET) and the permission, module and lifecycle controls are wired. The 6 skips are the fixture's optional hooks inventory lacks (no internal endpoint, no exempt paths), the same as org's. The controller lives in test sources and is imported only by this class, so the route scan of `src/main` is unaffected. |
| C LOW-4, LOW-5: docs | **Fixed.** `deployment-settings.md:15` and `db-design.md:1744-1745` now give the blank → WARN/FAIL wording. `AGENTS.md` has an inventory line. `inventory.md:399` says the events are only acknowledged and INV-1 needs a first read or backfill (my INFO-5). The README has a platform row. |
| C LOW-6: floor | **Fixed.** `verify-test-floor.txt` adds `InventoryOrgEventsTest`, `RlsEventStartupCheckTest`, `RlsOperatorCompanyTest` and `InventoryDbRolesScriptTest`. Inventory `min_tests` is 65 (69 ran). |
| C LOW-7: red shape for EV-RLS (a) | **Skipped; acceptable.** It asked for one optional report line: run the old, unnarrowed (realtime-style) role script on a migrated database, show that it grants UPDATE on the inbox, and quote that as the "old FAIL" for backlog (a). No code or test change was asked. Skipping it is fine because the behaviour is already proven: `InventoryRuntimeRoleTest.aRerunOfTheRoleScriptWidensTheInboxAndRefusesStartUp` applies the real rendered role copy, and the check refuses in OFF mode. `RlsEventStartupCheckTest` lists the widened grant on all five tables, and `InventoryDbRolesScriptTest` proves the narrowed script leaves the inbox alone. The old-FAIL rule is for HIGH/MEDIUM fixes, and (a) is a backlog done row with direct proofs. It does not need to be done now. |
| S LOW-1: legal profile over-shares | Left as is; it goes to the backlog (coordinator). Not blocking. |
| S LOW-2: NO FORCE on the inbox | **Fixed.** `InventoryRuntimeRoleTest.anInboxWithoutForcedRowLevelSecurityRefusesStartUp` expects "inventory.domain_event_inbox does not force row-level security". |
| #133 merge | **Clean.** `6fb0db6ab` has parents `5b2347549` and `20ff5e4b7`. Every file #133 changed is byte-equal at the head, except `scripts/risk-check.sh`, whose only differences from #133 are INV-0a's own lines (READ_EDGES wording and the 8 INV-0a pins). #133's `OnboardingService.kt` pin `ab1355b4c…` equals the blob at the head. Every pinned file changed in this PR equals its pin (8/8 OK, incl. `GatewayPropertiesTest` → `18d6c195a…`). The report's `risk-check-test.sh` 171/171 was not re-run here (no Gradle; script not run). |

No new findings. After merge, done rows 2 and 3 (real stack: gateway 403 `MODULE_NOT_ENABLED`/`NOT_AVAILABLE`, `psql`
as the app role) remain for the lead, as the report says. The local stack setup is no longer blocked.
