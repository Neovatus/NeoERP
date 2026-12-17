# PR #134 (INV-0a, inventory-service skeleton): security and isolation seat

**Verdict: FIX.** One MEDIUM finding, and it is not a security hole: the service's `application-local.properties` is not
committed (gitignored, and not force-added the way every other service's file is). `LocalRunPortsTest` therefore fails
on any clean checkout, the other Mac included, and the local run starts inventory without its port or local profile.
The fix is one `git add -f`. The isolation work itself is sound:

- RLS covers all five tables, with FORCE on each and `company_id` first.
- The runtime role cannot bypass RLS and owns nothing.
- The start-up check refuses on a policy, FORCE or grant drift in every mode, the inbox included.
- A requeue binds the event's own company; a replay fails closed.
- The one endpoint is authenticated and module-gated, and its cross-company case is covered.
- D16 admits inventory to exactly one endpoint. It over-shares fields (LOW).
- Another company answering 403 matches the system's convention.

Reviewed: `git diff origin/develop...6a978b47f` (the PR head, `inv/inv-0a-skeleton`, 110 files). I also read:

- Define `inv-0-define.md` §3.1, §4 and §5, `inv-0a-delta.md` and `inv-0a-report.md`;
- ADR-016 (§D2 line 31 and the 2026-12-17 v2 amendment), workspace `docs/drafts/ADR-026-row-level-security.md` (M2–M9) and AGENTS.md;
- the shared `RlsPolicyCheck`, `DatabaseRoleCheck`, `ServiceAuthorization`, `Endpoints.kt` and `JdbcInboxStore`.

Read only, no Gradle. I ran `scripts/risk-check-test.sh` at the PR head (see Pins) and checked all pins in `KNOWN_FILES` against the head blobs. `inv/` means `services/inventory-service/src/main/kotlin/com/neovatus/inventory/`. Line numbers are at `6a978b47f`.

## Findings

### MEDIUM-1: inventory's `application-local.properties` is not in the PR, so `LocalRunPortsTest` and the local run break on any other checkout

- **Where.**
  - `.gitignore:45` (`**/application-local.properties`).
  - `git ls-tree 6a978b47f services/inventory-service/src/main/resources/` lists only `application.properties` and `db/`.
  - Every other service's file is tracked (force-added): accounts, gateway, audit, auth, hr, org, payroll, realtime and user.
  - `architecture-tests/.../LocalRunPortsTest.kt:23-32` reads `services/<svc>/src/main/resources/application-local.properties` for each `start_service` line.
  - `scripts/run-all-services.sh:599` adds `start_service "inventory-service" … 8090`.
- **Scenario.**
  1. The builder's `:architecture-tests:test` 198/0 passed because the file exists, untracked, in this checkout.
  2. On a clean checkout (the old Mac, a merge-batch full run, itqan image builds from git) it fails with `inventory-service: script 8090, application-local.properties (no server.port)`.
  3. `run-all-services.sh` then starts inventory under the `local` profile with no `server.port` (Spring's 8080, the gateway's port), no datasource URL and no machine-client secret. It fails closed (`application.properties:16`, `:36`, `:38` have no defaults), so nothing is exposed, but the stack and the gate are red.
- **Security check of the fix.** I checked the untracked file without printing values.
  - It holds the same ten keys as payroll's tracked file.
  - The client secret is the env reference with the dev default `neoerp-inventory-service-secret`. That default is on `AuthProductionSecretValidator` `LocalSecretDefaults` (`:21`), so production refuses it.
  - It has no password key: the DB passwords stay env-only, with no default.
  - Committing it is therefore consistent with the convention.
- **Fix.** `git add -f services/inventory-service/src/main/resources/application-local.properties` in the fix commit.
  - No regression test is needed beyond `LocalRunPortsTest` itself.
  - Prove it on a clean worktree, e.g. `git worktree add` of the fix head, then `:architecture-tests:test --tests '*LocalRunPortsTest'` through `verify.sh`.

### LOW-1 (D16): the legal-profiles admission is scoped to one endpoint but not least privilege on fields

- **Where.**
  - `services/org-service/.../facts/controller/OrgDatedMachineFactsController.kt:15`, `:20`.
  - `OrgMachineFactsScopes.kt:61-62` (`LEGAL_PROFILE_CLIENTS = CLIENTS + INVENTORY_CLIENT`).
  - Response: `.../facts/dto/OrgDatedFactsDtos.kt:17-18`.
  - Consumer: `inv/infrastructure/client/OrgCompanyCountryClient.kt:38-39`, `:59-68`.
- **What is right.**
  - Only `neoerp-inventory-service` gains access, and only on `POST /legal-profiles`. `branches` (`:22-24`) and `history` (`:25-27`) keep the old `allowedClients`, and `scopes.read` keeps its default `CLIENTS`. The report says `FactsScopePinningTest` pins this.
  - No other caller gains anything: `LEGAL_PROFILE_CLIENTS` is used only at `:20`.
  - The machine token is narrow. Inventory asks auth for one scope per token (`InventoryAuditServiceSenders.kt:40-61`), and its catalog entry is exactly `org.facts.read`, `org.events.read` and `audit.event.write` (`MachineClientCatalog.kt:224-230`; ADR-016 line 31).
  - Org is asked only after the human call has passed authorization, for `scope.companyId`, never the raw parameter (`InventorySettingsService.kt:13-14`).
  - Nothing from the answer is stored or logged except the 2-letter code. Logs carry a status code or exception class only (`:43`, `:47`).
- **What is wider than needed.**
  - Inventory needs `countryCode`. It receives the whole `OrgLegalProfileV1`: legal and trading name, registered address, organisation number, VAT number, `taxIds` (PK NTN/STRN, DK SE-nr), `employerRegistrations`, `companyCode` and the demo flag.
  - It can ask for any company id, 1 to 100 per call, as accounts, hr and payroll can today.
  - These are company-register identifiers, printed on invoices, not personal data. That is why this is LOW. It is still the widest read inventory has, taken for one field.
- **Fix (follow-up, not blocking).** Pick one:
  - (a) add the normalised ISO `countryCode` to `/api/internal/org/facts/resolve` (`OrgCompanyFactResult.country` is raw text today, `OrgFactsUseCases.kt:118-119`; resolve is already open to every `org.facts.read` holder), switch `OrgCompanyCountryClient` to it, and take inventory back off `LEGAL_PROFILE_CLIENTS`; or
  - (b) answer a country-only projection to `INVENTORY_CLIENT`.

  Add a backlog row before INV-1 adds more org reads.

### LOW-2: EV-RLS (a) is proven for drift, grants and drops on inventory, but not for NO FORCE on an event table

- **Where.** `services/inventory-service/src/test/.../persistence/InventoryRuntimeRoleTest.kt` (6 tests). Its twins have a NO FORCE case: `PayrollRuntimeRoleTest.kt:66-67` and `HrRuntimeRoleTest.kt:64-65`. Inventory's copy dropped it.
- **Code is right.** `RlsPolicyCheck.kt:89-96` refuses `does not force row-level security` for every table in `expected`, and `InventoryRlsPolicies.EXPECTED` includes the inbox through `RlsEventPolicies.consumer` (`:81`). So `ALTER TABLE inventory.domain_event_inbox NO FORCE ROW LEVEL SECURITY` does refuse start-up, in every mode (`DatabaseRoleCheck.kt` `verify`, policy problems thrown before the mode check).
- **Gap.** The brief's four cases are a missing policy, NO FORCE, broad grants, and the registry or role-script grant. Three are proven on inventory or the shared fixture (`aDroppedInboxJobPolicyRefusesStartUp`, `aRerunOfTheRoleScriptWidensTheInboxAndRefusesStartUp`, `RlsEventStartupCheckTest.aRerunOfTheRoleScriptGrantIsFoundOnEveryEventTable`, which includes INSERT on both registry tables). NO FORCE on an event table is not.
- **Fix.** Add one test to `InventoryRuntimeRoleTest`: NO FORCE on `inventory.domain_event_inbox` → refusal names `does not force`. It passes on today's code; it guards the shared list.

### INFO

- **I-1: another company answers 403, which is the system's convention, not an oracle.**
  - The convention:
    - The library default is `notMemberAsNotFound = false`: a person with no membership in the `companyId` company gets 403 `PERMISSION_DENIED` (`shared/neoerp-security/.../authz/Endpoints.kt:65-68`, `ServiceAuthorization.kt:109-112`).
    - 404 for a non-member is a named exception: the Owner's decisions report (`AccountsEndpoint.kt:31-32`; its only uses are `ApprovalLimitController.kt:128`, `:140`).
    - Payroll, hr and accounts all answer 403 on the `companyId` parameter.
    - The no-oracle rule, "one answer for missing and not yours", is about **record ids** looked up inside the bound company (`docs/agents/accounts-be-close/g2-judgement.md:26`, J-12). There, another company's id is a 404 like a missing one.
  - Inventory's case:
    - Its only id is the `companyId` parameter itself. An unknown company and another real company both have no membership, so both get the same 403 (`:110-111`).
    - The membership check comes before the module check (`:113` then `:115-129`), so an outsider never learns whether INVENTORY is on.
    - Done row 2 allows 403 or 404, never 200. The Define's "404" in the test table was not a rule.
  - **Judgement: consistent; keep 403.** Item endpoints (INV-1) must answer 404 for another company's item id, as the J-12 rule requires. Their cross-company case lines should assert that.
- **I-2: tenant isolation, checked against the code.**
  - V1 (`migration/V1__inventory_foundation.sql`):
    - Each of the five tables has `company_id` first in its primary key, ENABLE plus FORCE, and policies `TO` a named role only (`:104`/`:109-124`, `:140`/`:144-159`, `:175`/`:186-195`, `:216`/`:222-231`, `:277`/`:295-306`).
    - The system-job policies match payroll V7/V9 exactly: dispatcher SELECT/UPDATE, cleanup SELECT/DELETE, inbox job SELECT only.
    - The grants are exact: audit outbox SELECT and INSERT plus delivery columns only, no DELETE; challenges UPDATE on (consumed_at, outcome) only; inbox per its template (`:309-311`, `:318-327`).
  - `afterMigrate__inventory_outbox_grants.sql` re-asserts the four service tables and leaves the inbox alone (the architecture rule).
  - The role copy creates `neoerp_inventory_app` `NOSUPERUSER NOBYPASSRLS NOINHERIT` with data rights only, and the owner `NOBYPASSRLS` (`inventory-db-roles.psql:41-51`).
  - `DatabaseRoleCheck` refuses a superuser, BYPASSRLS, ownership or escalation (`:45-46`, `:75-90`).
  - The V1 role guard refuses a missing role or a wrong `current_user` (`:10-22`), and `beforeMigrate` refuses without the flag.
  - All adapters sit behind `@TenantOwnedRepository` ports. The dispatcher alone binds a system job, and it is on the architecture allowlist.
- **I-3: EV-RLS (b) holds.**
  - Requeue: `JdbcInboxStore.kt:290-305` reads the event's company under the inbox job in its own transaction, refuses if the event id spans companies, then runs the UPDATE and the operator audit under that company. `InventoryEventOperatorAudit.requeued` writes with `SystemTenantScopes.forCompany(companyId, …)` from the RETURNING row (`inv/configuration/events/InventoryEventsConfiguration.kt:99-117`).
  - Replay: `replayed` throws (`:92-97`), so a replay rolls back (fail closed) until INV-1 builds a company-free audit.
  - The library registers no operator endpoint.
- **I-4: the `WITH CHECK (false)` exemption is sound.**
  - `RlsPolicyCheck.kt:124-127` lets a condition that normalises to `false` pass without an M2 function. It refuses every row and reads no setting.
  - `USING (true)` and `true OR …` are still found (`:126`, plus the exact-condition compare). No rule was weakened.
- **I-5 (for INV-1): `events_retention_delete` has no condition pinned at start-up.**
  - `RlsEventPolicies.kt:74-76` gives no `using`, so `RlsPolicyCheck.kt:111-116` checks only name, command and role. The parity test pins the text at build time only.
  - A hand `ALTER POLICY … USING (neoerp_system_job() IS NOT NULL OR true)` would contain an M2 function and pass start-up.
  - Not reachable in INV-0a (consumer part only). INV-1, which adds `producer`, should pin that condition, or at least require the retention job name, in the start-up check.
- **I-6: authentication and authorization floor.**
  - One route: `GET /api/inventory/settings`, `@InventoryEndpoint(anyOf = [INVENTORY.SETTINGS.READ])`, module INVENTORY (`["*MODULE"]`, `InventoryEndpoint.kt:22`). No route lacks a check.
  - The route scan (`InventoryCrossCompanyRouteCoverageTest`) and `cross-company-cases.txt` fail on a new uncovered route.
  - Token contract: machine token 401, no `neoerp.app` 403, no code 403, module off 403 `MODULE_NOT_ENABLED`, another company 403.
  - Gateway: `routes[19]` is `Path=/api/inventory/**` only, the same shape as payroll's `routes[18]`; `/api/internal/**` is never matched.
  - Actuator: `health,info` only, as payroll (`application.properties:22-24`). The gateway has no actuator route.
  - The step-up kit is adopted with no rows. The store and audit use only the request's authorised company (`InventoryStepUp.kt:35-41`).
- **I-7: secrets and config.**
  - Nothing new is committed with a value. Inventory DB and Flyway passwords and the client secret have no default in `application.properties`; a missing one fails start-up.
  - itqan uses `${…:?}` (`infra/itqan-test/compose.yml` inventory block, auth `:224`), and `init-secrets.sh` generates the three.
  - `itqan-test.env.example` has names only.
  - Auth's local line is the env reference with the dev default, which `LocalSecretDefaults` refuses in production.
  - The role script reads passwords from the environment and passes them with `docker exec -e`/`\getenv`, never on a command line or in output (`scripts/inventory-db-roles.sh:31-41`).
  - The test placeholder secret is test-only. No `.env` content was opened or printed in this review.
- **I-8 (existing, not new): itqan runs `SPRING_PROFILES_ACTIVE: local`.** `infra/itqan-test/compose.yml:44` puts the role-attribute check in WARN (`DatabaseRoleCheck.kt:170-173`). Policy and grant drift still refuse there. It is the same for hr, payroll and realtime, and already a go-live gate (ADR-026 R6b).

## Pins and gate files

- `scripts/risk-check.sh` changes only the `READ_EDGES` wording (`:266`, hr/payroll/inventory) and pins:
  - 3 re-pins: `GatewayPropertiesTest`, `AuthProductionSecretValidator`, `AuditOutboxTwoInstancesIntegrationTest`;
  - 5 new pins: `InventoryEventsConfiguration`, `InventoryAuditServiceSenders`, `InventoryRuntimeRoleCheck` and `LocalDatabaseGuard` (data), `InventoryDbRolesScriptTest` (full).
  - No rule, glob or tier was removed or lowered.
- All 198 `KNOWN_FILES` pins equal the head blobs (`git rev-parse 6a978b47f:<path>` per row, 0 mismatches).
- `docs/risk-paths.txt` adds `scripts/inventory-db-roles.sh`, `InventoryRuntimeRoleCheck.kt` and `services/inventory-service/**`. These are additions only; placing the block mid-HR is cosmetic.
- `verify-test-floor.txt` adds `:services:inventory-service min_tests=38` (43 ran) and five must-run classes, the RLS contract, migration, runtime role and token contract included.
- Architecture tests are additive only: inventory joins `TENANT_SCHEMAS`, `SOURCES`, `V2_MIGRATIONS`, `RLS_EVENT_ADOPTERS`, the repository classification (156→160), the dispatch allowlist (4→5) and critical-action coverage.
- `scripts/risk-check-test.sh` (unchanged by the PR) at the PR head `6a978b47f`: **171/171 PASS**, exit 0 (`all 171 cases passed`).

## §5 step-up rows (decide the tiers, never lower)

**INV-0a: none.** The only route is a GET. A GET is never critical, and `StepUpStartupCheck` runs in the started context (`InventoryStartupTest`). For the later slices, I confirm every proposed tier as the floor and settle the two open rows:

- **Valuation switch and method (INV-2): T3.** It changes how existing stock value is measured and posted, so it has a direct ledger effect, on a par with the auto-post limit's T3 (`critical-actions.md:260-262`).
- **Category posting accounts (INV-1): T2.** It changes where value posts, the same reasoning as the valuation row.
- **Blind counting, blind receiving and negative stock (INV-2): T2.**

Each slice's security seat may raise these tiers, never lower them.
