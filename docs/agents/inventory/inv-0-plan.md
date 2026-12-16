# INV-0 plan and Inventory first-round readiness

Status: **draft for the lead and Jabran**, docs only. Nothing is built from this until the leftovers (L-401) are merged
and Jabran answers the decisions in §5.

Progress notes:
- 2026-12-16 06:00: facts gathered against BE `origin/develop` `086a16b79` and App `origin/develop` `f8fcffc50`
  (read with `git show` / `git grep`, no checkout). Writing.
- 2026-12-16 06:40: plan written; §6 lists what was not checked.

Sources: approved scope `docs/drafts/items-inventory-scope.md` (§10, decisions 1-25), Fable settlement
`docs/agents/inv-scope/fable-settlement.md`, `docs/PRINCIPLES.md`, `docs/process/workflow.md` (step 1 Define, J-6).
Short names: **BE** = `NeoERP-BackEnd`, **App** = `NeoERP-App`, **WS** = this workspace. A BE or App citation is to
`origin/develop` at the heads above. Line numbers in the scope that moved since 2026-11-21 are corrected here (for
example `BATCH_SERIAL` is now `EntitlementCatalog.kt:183`, not `:175`).

## 1. What changed since the scope was read (2026-11-21, BE `phase/4`)

- **A per-feature "released" flag exists.** `CatalogFeature.released` ("Coming later", Jabran 2026-11-15) is in
  `BE/shared/entitlement-catalog/.../CatalogModel.kt` (doc block above `data class CatalogFeature`). Org refuses to
  switch an unreleased feature (`BE/services/org-service/.../entitlement/EntitlementService.kt:528-531`,
  `FEATURE_NOT_RELEASED` at `:720`) and the App already shows it as "Coming later"
  (`App/composeApp/.../entitlement/domain/EntitlementModels.kt:69`; `CompanyModulesTab.kt:1114`). The scope's worry that
  "only the module has an implemented flag" (decision 14) is solved by data: hiding `BATCH_SERIAL` is now a one-word
  catalogue change, with no migration (V41's catalogue is a frozen temp copy, `V41__fe_upgrade_entitlement_rows.sql:16-26`).
- **RLS from the first migration is a proven pattern.** Payroll v2 and HR v2 were built on it:
  `BE/services/payroll-service/src/main/resources/db/migration/V7__payrollv2_foundation.sql:3-20` (roles checked,
  owner-only), `:37-76` (setting functions), `beforeMigrate__payroll_migration_flag.sql` (migration flag), shared binder
  `BE/shared/tenant-security/.../binding/TenantTransactionBinder.kt:70`.
- **Per-account dimension rules (4.14) are built** (`BE/.../accounts-service/.../db/migration/V80__dimension_rules.sql`;
  `item` is one of the ten known dimension names, V80 guard block).
- **ORG-SEC-1 is fixed in code** although backlog:139 still says "in progress": location create looks the branch up
  through the company scope (`BE/services/org-service/.../warehouse/WarehouseService.kt:40-41`,
  `.../adapter/branch/BranchRepositoryAdapter.kt:37`).
- **New gaps the scope did not name** (§2.2): the shared security library checks one module per service, so "Items on
  from any of four modules" (decision 1) has no mechanism; the shared tenant library has no stock-location scope; and
  decision 22 (manual journals on stock accounts refused) needs an Accounts change.

## 2. Prerequisite status

### 2.1 Every scope §9.1 row

Risk words: **money**, **security**, **statutory**, **none**, as the workflow risk switch uses them.

| # | Prerequisite (scope §9.1) | Status | Evidence on develop | Smallest slice that would finish it | Repo | Risk |
|---|---|---|---|---|---|---|
| P1 | AccountsPostingV2 core (5.13a) and machine client config | **Partly** | Machine posting v1 exists with config pinning `{clientId, sourceModules, journalTypes, controlKinds}` (`accounts-service/.../configuration/posting/PostingConfiguration.kt:21-33`); source module `INVENTORY` already maps to entitlement `INVENTORY` (`.../posting/MachinePostingService.kt:42`); IV is machine-allowed (`V10__a1_journals.sql:34`, backlog:86). But all four posting handlers still pin only the test client at compile time (`.../internal/postings/MachinePostingController.kt:39`, `:61`, `:73`, `:86`; `AccountsMachineReadScopes.kt:44`), so backlog:81 is still true. The 5.13a core (source outbox, exactly-once, posting status, daily tie-out, alert list; WS `docs/drafts/accounts-roadmap.md:151`) is not built: no `AccountsPostingV2` code (grep finds only a comment, `PostingLineValidator.kt:27`), and payroll-service has no posting code. | (a) **ACC-PIN**: `allowedClients` read from the pinned-client config (or the Inventory client added), with a start-up test. (b) **5.13a core** as its own Accounts flow (decision J2). Both before INV-2. | BE | money, security |
| P2 | Domain-event relay consumers (ADR-019) | **Partly** | Shared producer and consumer library: `BE/shared/domain-events/` (`ConsumerPoller`, `InboxProcessor`, `DomainEventFeed`). Feeds: org (`OrgEventsController`, `OrgEventsV2Controller`), accounts (`AccountsEventsController.kt:27`, pinned to the realtime client only), user (`IamEventsController`). Consumers: realtime-service (`AccessEventHandlers.kt`, `ActionFinishedHandler.kt`), payroll (`infrastructure/client/OrgEventsFeedClient.kt`, `V35__payroll_org_events.sql`). Accounts writes `accounts.sales_invoice.posted`, `accounts.purchase_bill.posted` (`AccountsDomainEventWriter.kt:30`, `:55`). Missing: an Inventory feed, Accounts consuming it (item display cache, decision 1), and Inventory as a client of the accounts feed. | Inventory feed skeleton in INV-0a; Accounts item-cache consumer with INV-1; Inventory pinned on the accounts feed with INV-3. | BE | security |
| P3 | ADR-026 row-level security decided | **Done** | Accepted (WS `docs/drafts/ADR-026-row-level-security.md:4`); built for hr and payroll (P1 evidence in §1). Accounts R2/R3 are not needed by a new service. | — (INV-0a copies the payroll pattern) | — | — |
| P4 | Cross-company scope ADR (written in INV-0) | **Not started** | No file. ADR-018 still lists group-level shared masters as out of scope (`BE/docs/adr/ADR-018-parties-and-ledger-documents.md:96`). Next free number: **ADR-036** (029-034 are reserved by WS `docs/agents/arch1/gap-map.md`; 035 is time and attendance). | INV-0e writes the draft (outline in §3.6); Jabran accepts before INV-1c. | WS | security |
| P5 | Org fixes: Returns type, ORG-SEC-1, inactive-branch create | **Partly** | ORG-SEC-1 done in code (§1); no test that names the cross-company case was found by grep (§6). Returns still refused: `CreateWarehouseRequest.kt:16` and `UpdateWarehouseRequest.kt:10` accept only `WAREHOUSE|STORE`, while `WarehouseType.kt:3` has `RETURNS`. Inactive branch: `WarehouseService.create` (`:36-50`) never checks branch or company status (backlog:142 true). Decision 25 (Org asks Inventory before deactivating a location) not built: `deactivate` checks only the default location (`:94-111`). | **ORG-INV**: Returns type accepted (BE + App stock-locations form), create refused under an inactive branch or non-active company, a named cross-company test; decision 25's hook with INV-2 (it needs Inventory's on-hand read). | BE, App | security |
| P6 | Account rules 4.14 and a pack edition (item tag on COGS-type accounts, write-down role) | **Partly** | 4.14 done (`V80__dimension_rules.sql`). Pack edition not done: the latest edition is 2026.5 (`packs/2026.5/MANIFEST.txt`); no account allows `item` (for example `packs/2026.2/se-bas.csv:29` 1460 = `branch|stock_location`, `:158` 4010 = `branch|cost_centre|project`); roles exist for `COGS`, `GRNI`, `INVENTORY`, `INVENTORY_ADJUSTMENT` (`packs/2026.2/account-roles.csv:14`, `:29`, `:39`, `:40`) but none for the write-down provision; provision accounts exist only as subtype `INVENTORY_PROVISION` (1490; NO 1498: `packs/2026.2/base-ifrs.csv:41`, `no-ns4102.csv:36`), none in SE. | **PACK-INV** (next edition 2026.6, Accounts lead): item allowed on COGS, INVENTORY_ADJUSTMENT and purchase price variance accounts; a write-down provision role in every chart and an SE account; the tax classes of P9; the landed-cost clearing role if J3 is accepted. Before INV-1 (tax class) and INV-2 (item tag). | BE | statutory, money |
| P7 | Multi-currency (5.9) | **Not started** | Bills and invoices refuse any currency but the base: `.../payables/bill/ApDocumentWrites.kt:118`, `.../receivables/document/ArDocumentDraftService.kt:655` (`CURRENCY_NOT_ALLOWED`). | 5.9 as planned (roadmap:147). It blocks only foreign-currency receipts into stock, not any INV slice, because bills are base-currency only until then. | BE | money |
| P8 | Year-end item buckets | **Not started** | `YearEnd.kt:51` calls `requireNoItem`; `:62-67` stops the year end on a bucket with an item, `TODO(Inventory)` at `:64`; `BE/docs/api/accounts-a3.md:1236`. | **ACC-YE-ITEM**: closing lines carry the item; the `check()` becomes a blocking check with a code. Before INV-2 posts item on P&L lines. | BE | money |
| P9 | Tax class mapping per country in the packs (decision 23) | **Not started** | No `tax_class`, `taxClass` or `TAX_CLASS` anywhere in BE (grep, all paths). | In PACK-INV: class list per country, class → sales and purchase tax code, company picks only. Before INV-1. | BE | statutory |
| P10 | Hide `BATCH_SERIAL` until INV-9 | **Partly** | Mechanism built (§1). The row itself is still released: `EntitlementCatalog.kt:183` `inv("BATCH_SERIAL", ..., true)` and the `inv()` helper (`:179-180`) does not pass `released`. | INV-0d (§3.5). | BE | none |
| P11 | Org catalog flips `INVENTORY` to implemented | **Not started** | `EntitlementCatalog.kt:30` `implemented = false`. | Timing is decision J1; the flip itself is one word plus tests. | BE | none |
| P12 | ADR-018 change (INVENTORY beside PURCHASING as a source) and decision 1's wording in RULES §3 and ADR-018 | **Not started** | ADR-018 unchanged since 2026-10-09 (`ADR-018:5`); table rows `:31-33` and rules `:40-41` name only Purchasing for GRNI. RULES §3 (WS `docs/domain/RULES.md:56-75`) has no Items rule. The library cannot express the rule yet: `@ServiceEndpoint` checks the service's single `module-code` and refuses another module's feature codes at start-up (`BE/shared/neoerp-security/.../web/authz/Endpoints.kt:47-54`). | INV-0e (texts) and INV-0b (library). Jabran's explicit yes for the ADR-018 change is already given (scope decision 8); he sees the exact text at the INV-0 Define approval. | BE, WS | security |
| P13 | B/C contract change (`itemId`, `stockLocationId`, `sourceLineId` links, INVENTORY-sourced client, item cache) | **Partly** | Columns exist: AR lines `item_id` (`V26__b_receivables.sql:423`), AP lines `item_id` (`V31__c_payables.sql:616`), C's GRNI line kind with `received_value` and `source_line_id` (`V31:620-655`); B accepts `itemId` on the line's own column (`BE/docs/api/accounts-b.md:99`, `:124`). Missing: the item id is not checked against anything; C-27's GRNI clearing is pinned to source module PURCHASING (`accounts-c.md:291`); the internal service APIs C-27 and B C-47 are not built (the only internal controllers are books state, cost centres, events and postings); no Delivery link on invoice lines. Decision 8 (b) needs **no** C-6 exception: a stock bill line is C's existing GRNI line kind, which never touches an INVENTORY account. | **ACC-STOCK-LINES** with INV-3: GRNI line from an Inventory Receipt line (INVENTORY allowed beside PURCHASING), invoice line → Delivery line, item and location checked against the display cache. Item cache and picker with INV-1. | BE, App | money |
| P14 | `linkedCompanyId` on customers and suppliers (Accounts F PR-9) and a dated VAT-group fact per company pair | **Not started** | No `linked_company_id` in any service (grep); `BE/docs/api/accounts-f-design.md:47` "Not in B/C drafts yet". VAT-group fact: not found (§6). | PR-9 as an Accounts F slice; only INV-4b needs it. | BE, App | money, statutory |
| P15 | Invariant checks (GRNI only against a posted receipt; one posted delivery per stock invoice line; stock value = GL) | **Not started** | `BE/scripts/money-invariants.sql:1-30` covers the accounts database only; no stock or GRNI check. | Inventory invariants SQL over the inventory database with INV-2 (stock ledger internal ties) and INV-3 (receipt and delivery links); the stock = GL tie-out is a daily job comparing two services (no cross-database SQL), wired into `money-invariants.sh`. | BE | money |

**Count:** Done 1 (P3). Partly 6 (P1, P2, P5, P6, P10, P13). Not started 8 (P4, P7, P8, P9, P11, P12, P14, P15).

### 2.2 Prerequisites the scope did not list

| # | Gap | Evidence | Smallest slice | Repo | Risk | Needed by |
|---|---|---|---|---|---|---|
| G1 | "Any of FINANCE, INVENTORY, SALES, PURCHASING" module check (decision 1) | One `module-code` per service; another module's feature codes fail start-up (`Endpoints.kt:47-54`) | INV-0b: an `anyModule` (or `modules`) element on `@ServiceEndpoint`, resolved with the same fresh entitlement read | BE shared | security | INV-1 |
| G2 | Stock-location scope for Stock Clerk and Location Manager | Memberships store a location (`user-service/.../scope/UserOwnerLookupJdbcAdapter.kt:30`; Location Manager is assignable at a stock location, `BE/docs/security/standard-roles.md:370-375`), but the shared tenant library has no location notion (grep `warehouse`, `stockLocation`, `locationId` in `shared/tenant-security` and `shared/neoerp-security`: none). Org solves it locally (`OrgScopeResolver.kt:53`, `OrgTarget.Warehouse`). | Location target in the shared library, or Inventory's own resolver copied from Org; the INV-0 contract names which (lead, with the security seat) | BE shared | security | INV-2 |
| G3 | Decision 22: manual journals on INVENTORY-role accounts refused after the first Inventory move | Today a protected control line needs `JOURNAL.POST_CONTROL` and a reason, it is not refused (`.../journal/JournalPolicy.kt:37`, `JournalModels.kt:192`) | **ACC-STOCK-LOCK** with the two named exceptions; extend the `CONTROL_POSTED_OUTSIDE` invariant (`money-invariants.sql:26-30`) to INVENTORY | BE | money | INV-2 |
| G4 | Screens designed before the contract of a screen slice | Module loop step 2 (`App/docs/module-sequence.md:32-34`); no Inventory screen in `App/docs/design/screen-rig/` and no Inventory spec in `App/docs/design/specs/` (only `stock-locations.md`) | Design flow per screen slice, starting with INV-1 | App | none | INV-1 |
| G5 | Notification service (low-stock alerts) | realtime-service has only stream tables (`V1__realtime_stream.sql`, `V2__company_wide_and_session_rows.sql`); no notification store | ADR-025 `core/notifications` | BE, App | security | INV-7 |
| G6 | Camera barcode decoder | No camera or barcode library in App (grep `camera`, `barcode`, `zxing`, `mlkit`: none) | INV-6 design step names it (decision 21) | App | none | INV-6 |
| G7 | ADR-023 (reporting layer) still Proposed | `BE/docs/adr/ADR-023-reporting-layer.md:5`; decided at the start of Phase 5b (WS `accounts-roadmap.md:21-23`) | INV-0 writes its reporting contract as a draft that binds when ADR-023 is accepted | BE | none | INV-8 levels 2-4 |
| G8 | Owner may approve its own records (standard-roles rule 7) vs decision 15 (counter never approves own variances) | `standard-roles.md` rule 7; Accounts solved the same clash with the own-journal switch 4.11 (WS `PROJECT-STATE.md`, "Own-journal switch (4.11) merged 2026-11-28": Owner may not decide own items while another approver exists) | Apply 4.11 to counts and adjustments; no new decision | BE | money | INV-5, INV-6 |

## 3. The INV-0 plan

### 3.1 Shape

INV-0 is the contract and the empty service. It is **RISK** (new service, company isolation, permissions, a gate-file
change). It ships no screen, so there is no App half beyond a check that the module grid shows the new rows as
"Coming later" (L55: nothing user-facing is split off; the first App work is INV-1). It is cut into five parts so no
agent passes half its context. Order: INV-0e (texts) first, then INV-0a, 0b, 0c, 0d; 0b and 0d can run in parallel with
0a only on separate checkouts and Gradle slots (one heavy job at a time on the new Mac).

| Part | Holds | Risk | Seats |
|---|---|---|---|
| INV-0a | inventory-service skeleton, database and RLS, feed, one read endpoint, gateway, machine client | security (new service, isolation, gate files) | two: correctness; security and rights |
| INV-0b | shared library: any-of module check (G1); location target decision recorded (G2) | security (shared part) | two |
| INV-0c | permission manifest and defaults; roles reserved | security (rights) | two |
| INV-0d | entitlement catalogue rows | none (data) | one, with flag-back checklist |
| INV-0e | contract doc, events catalogue, reporting contract, ADR-036 draft, ADR-018 amendment, RULES §3 wording, §10 decisions recorded | security (ADR) | one Opus read of the texts; the ADR then goes to Jabran |

Next free migration numbers on develop (take them right before commit, they drift): user-service **V67**
(last `V66__user_formats.sql`), org-service **V46** (last `V45__payroll_entitlements_subscription.sql`), accounts-service
**V99** (last `V98__person_names_optional.sql`). inventory-service starts at **V1**.

### 3.2 INV-0a: service skeleton

**Reference service: payroll-service**, the most recent service built on ADR-026 from its first migration, with its
own feed client, outbox and step-up (package layout `application/port`, `application/service`, `configuration/*`,
`delivery/http`, `domain/model`, `infrastructure/{client,persistence}`). Accounts stays the reference for the security
library (ADR-016 D4: "Accounts' current implementation ... is the reference").

Files to create (BE):
- `services/inventory-service/build.gradle.kts`, `settings.gradle.kts` (only `rootProject.name`), `src/main/kotlin/com/neovatus/inventory/InventoryServiceApplication.kt`, `configuration/security/*` (module code `INVENTORY`, internal scopes), `src/main/resources/application.properties`.
- `db/migration/V1__inventory_foundation.sql`: role guard and owner-only check as `V7__payrollv2_foundation.sql:8-20`; setting functions as `:37-76`; tables `inventory.audit_outbox`, `inventory.domain_event_outbox` and `domain_event_deliveries` (ADR-019 producer), `inventory.event_inbox` (consumer), `inventory.idempotency_keys`, `inventory.company_settings` (defaults only: valuation on, method FIFO, negative stock off, posting detail per document, count auto-post limit 0, decisions 5, 6, 11, 12, 15). Every table starts with `company_id`, ENABLE + FORCE ROW LEVEL SECURITY and its policies in the same migration.
- `db/migration/beforeMigrate__inventory_migration_flag.sql` and `afterMigrate__inventory_outbox_grants.sql` (payroll pattern).
- `infra/postgres/initdb/inventory-db-roles.psql`; lines in `01-create-dbs.sh` and `02-service-db-roles.sh`; `scripts/inventory-db-roles.sh` (as `scripts/hr-payroll-db-roles.sh`); service in `infra/compose.yml` and `infra/itqan-test/compose.yml`.
- `infrastructure/persistence/InventoryRlsPolicies.kt` and `InventoryRuntimeRoleCheck.kt` (as `PayrollRlsPolicies.kt`, `PayrollRuntimeRoleCheck.kt`).
- One human endpoint: `GET /api/inventory/settings?companyId=` (read-only, `INVENTORY.SETTINGS.READ`, `features = ["*MODULE"]`), so the gateway, module check, permission check, binder and RLS are proven end to end. Writes come with the slice that uses them.
- Internal feed: `GET /api/internal/inventory/events` and `/ack`, scope `inventory.events.read`, no consumer pinned yet (Accounts joins in INV-1).
- Org reads: the existing `org.facts.read` machine read for locations and branches; consumes `org.company.facts_changed` and `org.company.entitlements_changed` (event types from `org-service/.../V30__domain_event_outbox.sql`; a new consumer is subscribed in an org migration,
  as payroll's `V45__payroll_entitlements_subscription.sql`, so INV-0a also takes the next org number).

Files to change (BE): `settings.gradle.kts` (include); `services/auth-service/.../security/MachineClientCatalog.kt` (client `neoerp-inventory-service`: `org.facts.read`, later `accounts.posting.write`); `infra/keycloak/realm/neoerp-realm.yaml` (client); `services/api-gateway/src/main/resources/application-local.properties` (route `/api/inventory/**`, never `/api/internal/**`); `services/inventory-service/src/test/resources/cross-company-cases.txt`; `docs/risk-paths.txt` (add `services/inventory-service/**`, as payroll at line 104); `scripts/risk-check.sh` `NESTED_SETTINGS` (`:262-268`) and any `KNOWN_FILES` re-pin in the same commit; architecture tests: a copy of `HrPayrollRlsArchitectureTest` for inventory, `TenantRepositoryArchitectureTest`, `DomainEventsArchitectureTest`, `TenantBindingArchitectureTest` and `FrozenTenantBaselines` entries.

Tests (security tests first, before the endpoint body is filled):
- RLS: no company bound → zero rows on every table; company A bound → never B's row; owner without the migration flag changes 0 rows and the before-migrate callback fails the run (payroll tests are the template).
- Endpoint: `InventoryEndpointCoverageTest` (every handler annotated, every code in the manifest), cross-company case through the gateway file, module off → refused, no code → 403, machine token on a human path → 401.
- Start-up: missing DB role refuses Flyway; runtime role check.
- Neighbour set (BE `docs/operations/verify.md:26-32`): `DatabaseGuardCatalogueTest`, migration-head tests, architecture tests, `GatewayPropertiesTest` (`risk-check.sh:246-247`), `MachineClientCatalogTest`, auth-service whole and the gateway configuration (`verify.md:674-677`).

Docs: `BE/docs/modules/inventory/README.md` (developer page: service, database, roles, how to run); `BE/docs/database/db-design.md` (inventory database); `BE/docs/operations/deployment-settings.md` (new service settings); `BE/docs/operations/verify.md` neighbour row for inventory; `BE/docs/modules/shared/domain-events.md` (new feed). User guide: none (no screen).

### 3.3 INV-0b: shared library

- **Any-of module check (G1).** Add `anyModule: Array<String>` to `@ServiceEndpoint` (default empty = the service's
  `module-code`); the check passes when any listed module resolves on for the company; features stay of the service's
  own module. Item endpoints in INV-1 then declare `anyModule = ["FINANCE", "INVENTORY", "SALES", "PURCHASING"]`, and
  stock endpoints keep `INVENTORY` alone. Red-first: a tests-only commit with an endpoint on FINANCE only (passes) and
  on none of the four (refused), failing on today's code.
- **Location scope (G2).** INV-0 records the choice; the build is with INV-2. The lead's leaning: a location target in
  the shared library modelled on `OrgTarget.Warehouse`, so Org and Inventory share one rule. Decided by the lead with
  the security seat, from ADR-012 and standard-roles; not a Jabran question.

Files: `BE/shared/neoerp-security/src/main/kotlin/com/neovatus/security/web/authz/Endpoints.kt` and its interceptor,
tests in the library. Risk pins: `shared/neoerp-security/**` is a risk path (`docs/risk-paths.txt`, last block);
neighbour set = the first-party token contract tests of every service (`verify.md:495-501`). Docs:
`BE/docs/adr/ADR-016-security-model-and-scopes.md` amendment line (module check), `docs/modules/shared/` page if one
covers the annotation.

### 3.4 INV-0c: permission manifest and defaults

Rules: one code per action (`BE/docs/security/permission-actions.md`, "The standard" 1-2); manifest and defaults in
the same migration; roles ship with their module but are seeded with the first slice that uses them
(`standard-roles.md` rules 1, 2, 6); Owner gets every code; the backend refuses "approve what you submitted" (rule 7)
with the 4.11 Owner rule (G8); values hidden by the backend for people without the value code (decision 18, Fable).

Proposed code list for the first round (the INV-0 contract lists all; each migration seeds only the codes its slice's
endpoints check):

| Code | Slice | Owner | Inventory Manager (company) | Stock Clerk (location) | Location Manager (location) | Finance Manager / Accountant |
|---|---|---|---|---|---|---|
| `INVENTORY.SETTINGS.READ` / `.UPDATE` | 0 / 2 | ✓ / ✓ | ✓ / ✓ | — | — | ✓ / — |
| `INVENTORY.ITEM.READ` | 1 | ✓ | ✓ | ✓ | ✓ | ✓ |
| `INVENTORY.ITEM.CREATE` / `.UPDATE` / `.DEACTIVATE` / `.IMPORT` | 1 | ✓ | ✓ | — | — | ✓ (non-stock items, decision 1) |
| `INVENTORY.CATEGORY.CREATE` / `.UPDATE` / `.DEACTIVATE` | 1 | ✓ | ✓ | — | — | — |
| `INVENTORY.CATALOGUE.SHARE` (group catalogue) | 1c | ✓ | — | — | — | — |
| `INVENTORY.STOCK.READ` (quantities) | 2 | ✓ | ✓ | ✓ | ✓ | ✓ |
| `INVENTORY.VALUE.READ` (values, decision 18) | 2 | ✓ | ✓ | — | — | ✓ |
| `INVENTORY.RECEIPT.CREATE` / `INVENTORY.DELIVERY.CREATE` | 3 | ✓ | ✓ | ✓ | ✓ | ✓ (Receive and bill, decision 8) |
| `INVENTORY.MOVE.CREATE` (manual goods in and out, internal use) | 3 | ✓ | ✓ | ✓ | ✓ | — |
| `INVENTORY.TRANSFER.CREATE` / `.RECEIVE` | 4 | ✓ | ✓ | ✓ | ✓ | — |
| `INVENTORY.ADJUSTMENT.CREATE` / `.APPROVE` | 5 | ✓ / ✓ | ✓ / ✓ | ✓ / — | ✓ / — | — / ✓ |
| `INVENTORY.REVALUATION.CREATE` (write-down, revaluation) | 5 | ✓ | ✓ | — | — | ✓ |
| `INVENTORY.COUNT.CREATE` / `.ENTER` / `.APPROVE` | 6 | ✓ / ✓ / ✓ | ✓ / ✓ / ✓ | — / ✓ / — | ✓ / ✓ / — | — / — / ✓ |
| `INVENTORY.REPORT.EXPORT` | 8 | ✓ | ✓ | — | ✓ | ✓ |

Names follow `permission-actions.md` words; Jabran approves the table (decision J4). Files: `BE/services/user-service/src/main/resources/db/migration/V67__inventory_codes.sql` (V64 pattern: catalogue rows with record and action labels, defaults, role versions); `BE/docs/security/standard-roles.md` §5 row moves to an Inventory table; `BE/docs/security/audit-catalogue.md` and `critical-actions.md` rows when the slice that writes them lands (none in INV-0 apart from settings read). Step-up: none in INV-0; later money actions (approve adjustment, revalue, approve count) are listed for `shared/step-up/.../CriticalActionInventory.kt` in their slices. Tests: manifest coverage, defaults present for every code, role-version rows (as `OrgFactsPermissionsMigrationTest`). Neighbour: `DatabaseGuardCatalogueTest`, migration-head, the tests that read the step-up and critical-action lists (`verify.md:30`).

### 3.5 INV-0d: entitlement mapping

- `BATCH_SERIAL` → `released = false` until INV-9 (decision 14). Every other INVENTORY feature also `released = false`
  until its slice ships, so a flip of the module (J1) never shows an unbuilt feature: `STOCK_BY_WAREHOUSE` and
  `INVENTORY_VALUATION` with INV-2, `INTER_BRANCH_TRANSFERS` with INV-4, `STOCK_COUNT` with INV-6.
- Two new rows (scope §7): `GROUP_CATALOGUE` and `INTERCOMPANY_TRANSFERS`, company scope, **off by default**,
  `released = false` until INV-1c and INV-4b. Kind: see J1.
- Mapping kept in the contract: `STOCK_BY_WAREHOUSE` → per-location stock (S1); `INTER_BRANCH_TRANSFERS` → INV-4;
  `INVENTORY_VALUATION` → perpetual vs periodic (decision 6); `STOCK_COUNT` → INV-6; `BATCH_SERIAL` → INV-9. Items,
  variants, reorder and reservations need no row (scope §7).
- Files: `BE/shared/entitlement-catalog/.../EntitlementCatalog.kt:179-186` (the `inv()` helper gains `released`),
  `ModuleFeatureCatalogTest.kt`. No org migration (V41 temp copy). Red-first: the catalogue test asserts
  `BATCH_SERIAL.released == false` and org resolves it as `NOT_AVAILABLE`, failing on today's code. Neighbour:
  `shared/entitlement-catalog/**` forces org and user tests (`verify.md:674-675`). App: no code; one screenshot or
  view-model test that the Company modules tab shows the rows as "Coming later" once the module is implemented
  (existing pill, `EntitlementModels.kt:69`). Docs: WS `docs/agents/feature-catalog/catalog.md` rows; App user guide
  none.

### 3.6 INV-0e: contract, events, reporting contract, ADR texts

**Contract doc** `BE/docs/api/inventory.md` (module loop step 3): service, base paths, error body, the settings read,
the code table (§3.4), events, reporting contract, idempotency (one key per source line, ADR-018 §5), the posting
shape for INV-2 (journal type IV, source module INVENTORY, control kinds INVENTORY and GRNI, `accounts-a1.md:65`).
Contract examples live in BE (ADR-027 Q6).

**Events** (ADR-019; thin events plus a scoped read, ADR-023 Q2's recommendation):

| Produced | Slice | Consumers |
|---|---|---|
| `inventory.item.changed` (created, updated, deactivated; version) | 1 | accounts (display cache for B and C lines, decision 1), later sales, purchasing, reporting |
| `inventory.category.changed` | 1 | reporting |
| `inventory.receipt.posted`, `inventory.delivery.posted` (with line ids and values) | 3 | accounts (B and C line links), later purchasing, sales |
| `inventory.move.posted` (summary per document) | 2 | reporting |
| `inventory.count.approved`, `inventory.valuation.changed` | 5, 6 | reporting, accounts close checklist |

| Consumed | Slice | Why |
|---|---|---|
| `org.company.facts_changed`, `org.company.entitlements_changed` | 0 | location and branch cache, module state |
| `accounts.purchase_bill.posted`, `accounts.debit_note.posted` | 3 | close the receipt line, valuation (`ADR-018:78`) |
| `accounts.sales_invoice.posted`, `accounts.credit_note.posted` | 3 | reconcile delivery and return lines (`ADR-018:76`) |
| `accounts.period.closed`, `accounts.period.reopened` | 2 | refuse moves in closed periods (scope §8.7) |

**Reporting contract** (ADR-023 D2, `ADR-023:44`; draft until ADR-023 is accepted, G7): facts at source-line grain
(move line, valuation layer change, count line); measures quantity, value in company currency; visibility classes
`INVENTORY_QUANTITY` and `INVENTORY_VALUE` (the latter needs `INVENTORY.VALUE.READ`, decision 18); dimension ids only
(ADR-021); a paged snapshot read per company (`ADR-023:118`); retention as the source.

**ADR-036 cross-company scope (draft outline)**, written in WS `docs/drafts/` (system ADRs stay in the workspace):
1. Context: one item id across a group (decision 3); linked transfers (decision 13); ADR-018 §2 "a link, not a share"
   (`ADR-018:49`) and `:96`; RULES §7 (books belong to companies) and §8 (franchise).
2. What may cross: item master data and category tree only; never stock, cost, values, journals or parties.
3. Who owns the shared rows: the parent company; member companies hold per-company settings rows (accounts, prices,
   country fields per country, decision 3 change); a franchise only by its own opt-in (RULES §8).
4. Switch: the parent's `GROUP_CATALOGUE`; a member follows; both companies' `INTERCOMPANY_TRANSFERS` for a transfer.
5. Database rule: how an RLS policy lets company B read company A's shared catalogue rows (a share table checked by
   the policy, ADR-026 style), and how a write is refused.
6. Audit: every cross-company read capability is audited (ADR-013 rule quoted at `ADR-018:96`).
7. Leaving a group and franchise exit: copies made, links cut, history kept.
8. Linked transfers: one transfer id, each company posts its own documents; same-country pairs only (S3c-1x later).
9. Open questions with recommendations for Jabran (the ADR brings its own list).

**ADR-018 amendment** (BE `docs/adr/ADR-018-parties-and-ledger-documents.md`, a dated amendment section, Jabran's yes
from scope decision 8): INVENTORY beside PURCHASING as a source module for Inventory's own Receipt and Delivery
documents; GRNI cleared by `receivedValue` against a posted receipt line from either source; COGS still from
Inventory's own delivery and return events (`:40`); the invoice event only reconciles (`:76`); Items readable by
Accounts B and C from a display cache without the INVENTORY module (decision 1).

**RULES §3 wording** (WS `docs/domain/RULES.md`, after the four levels): "An area can be shared by modules. The Items
area is on when any of Finance, Inventory, Sales or Purchasing is on. With Finance alone, a company keeps non-stock
and service items; stock items and every stock feature need Inventory. Approving an invoice or bill without a stock
line never depends on Inventory being reachable." Shown to Jabran with the INV-0 approval.

**§10 decisions applied in INV-0** (recorded in the contract, nothing reopened): 1 (any-of rule, display cache),
3 (ADR-036, per-country fields), 5 (method column on the item, company default), 6 (valuation switch in settings,
period-start change only), 7 (pool key that can hold a location), 8 (option b; no C-6 exception, P13), 11 (company
switch, per Store location), 12 (posting detail setting per source), 14 (`BATCH_SERIAL` hidden; lot-capable balances
in INV-2), 15 (auto-post limit 0), 18 (value code, backend hides), 22 (G3), 23 (tax class in packs, P9), 24
(back-dated re-costing, INV-2), 25 (Org asks Inventory, P5).

Risk pins for INV-0e: none in code; the ADR and RULES change are reviewed by one Opus seat, then Jabran.

### 3.7 Define checks (J-6)

- **Facts against code:** every row in §2 cites develop.
- **Design system:** INV-0 changes no screen and no token. The only visible effect is existing "Coming later" pills
  (`CompanyModulesTab.kt:1114`); nothing to check against `neoerp-tokens.json`, building-blocks or common-parts. INV-1
  will use the existing `NeoSearchSelect` and `NeoQuickAdd` (`App/designsystem/.../components/`) for the item picker
  and quick add; its Define checks them then.
- **Conflicts resolved here:** G8 (Owner self-approval) by the 4.11 precedent; decision 8 (b) and C-6 by C's GRNI line
  kind (P13); decision 14's catalogue problem by the released flag (P10).

## 4. Readiness of INV-1 to INV-9

| Slice | Risk | Blocked by (beyond the slice before it) |
|---|---|---|
| INV-1 Item master | statutory | INV-0 merged; G1 any-of check; P9 tax classes in PACK-INV; G4 screens designed and approved; Accounts item-cache consumer and B/C picker (P2, P13 part); per-country fields incl. PK FED (decision 19); starter sets as versioned pack-like data (`shared/pack-core` exists). J1 if INVENTORY is flipped here. |
| INV-1b Variants | none | INV-1; grid screen in the rig |
| INV-1c Group catalogue | security | ADR-036 accepted by Jabran; RLS share policy built; `GROUP_CATALOGUE` released |
| INV-2 Stock ledger | **money** | P1 (ACC-PIN and 5.13a core, J2); P6 item tag; P8 year-end item buckets; G2 location scope; G3 manual-journal lock; P5 ORG-INV and decision 25 hook; P15 inventory invariants; opening stock against the OB import (decision 10) |
| INV-3 Receipts and issues | **money** | P13 ACC-STOCK-LINES; Inventory pinned on the accounts feed (P2); J3 landed-cost role in PACK-INV; P15 receipt and delivery invariants. Foreign-currency receipts wait for P7 |
| INV-5 Adjustments, write-downs | **money** | P6 write-down role and SE provision account; G8; the NO books-versus-tax report (decision 16); K3 question to the accountant (ERP-Q1) |
| INV-6 Counts | **money**, statutory | A2 close checklist rows in Accounts (scope §8.7); G6 decoder choice; year-end count warning |
| INV-4 Transfers | money | INV-2; in-transit location design |
| INV-4b Linked inter-company | **money**, statutory | P14 PR-9 and the VAT-group fact; ADR-036; INV-4 |
| INV-8 Reports | none | INV-2 to INV-6; level 2-4 reports wait for ADR-023 (G7) |
| INV-7 Reorder | none | G5 notification service for alerts (suggestions alone are not blocked) |
| INV-9 Batch, serial, expiry | statutory | INV-2's lot-capable balances; `BATCH_SERIAL` released; DRAP and food rules checked by the accountant (scope §11) |

Accounts-side slices this round needs, in order: ACC-PIN, PACK-INV, ACC-YE-ITEM, ACC-STOCK-LOCK, 5.13a core (J2), then
ACC-STOCK-LINES with INV-3. Org: ORG-INV before INV-2.

## 5. Decisions for Jabran

Checked first: scope §10 (decisions 1-25) and the Fable settlement. None of these reopens an approved decision.

1. **J1. When INVENTORY becomes something an agreement can include, and the kind of the two new rows.**
   Recommend: flip `implemented = true` when INV-1 merges (the first function), with every Inventory feature
   `released = false` until its slice ships (§3.5), and add `GROUP_CATALOGUE` and `INTERCOMPANY_TRANSFERS` as
   **included, off by default**, not add-ons. Why: the released flag you approved (2026-11-15) already shows "Coming
   later" in the App, so nothing unbuilt is offered; demo companies and tests need the module from INV-1; release
   contents stay with ROADMAP-P. The scope says both rows "belong to the INVENTORY module" and are off by default
   (§7); making them add-ons would be a pricing call, which is yours. Reference: Dynamics 365 Finance licence
   configuration keys and Business Central's module features switched on per company; SAP activates functions per
   company code once licensed.
2. **J2. When the posting core (5.13a) is built and who is its first user.** The approved roadmap builds it early in
   Phase 5 "with A5 as first user", timed by Payroll P2 (WS `accounts-roadmap.md:151`, decision 6 there). Inventory's
   INV-2 cannot post without it. Recommend: build 5.13a as its own Accounts flow right after INV-1 and before INV-2,
   with whichever of Inventory or A5 is ready first as first user. Why: the core is source-neutral by design (outbox,
   one key per source line, status, tie-out per source), and "all bases from the start" (your 2026-11-21 principle).
   Reference: SAP's single accounting interface for MM and SD postings; Dynamics 365 Finance's subledger journal
   transfer used by every source.
3. **J3. Credit side of a landed-cost charge (decision 9; decision 20's note says the INV-0 contract settles it).**
   Recommend: a new clearing role `LANDED_COST_CLEARING` in PACK-INV. The freight or customs bill line (C) debits it as
   a charge line linked to receipts, like the GRNI line kind; Inventory credits it and debits INVENTORY for the on-hand
   share and COGS for the sold share. Why: the bill never touches a stock account (C-6 kept), the clearing balance
   shows charges not yet spread, and GRNI keeps its single meaning (the invariant "GRNI cleared only against a posted
   receipt" stays exact). Alternative: reuse GRNI, which mixes charges into GRNI ageing. Reference: SAP freight
   clearing account for delivery costs; Business Central item charges assigned to receipts; Dynamics 365 Finance
   charges and landed cost.
4. **J4. The Inventory permission table and default roles (§3.4).** Module loop step 3 makes the contract's codes and
   defaults yours to approve. Recommend the table as written: Inventory Manager company-wide; Stock Clerk and Location
   Manager per location, quantities only; Finance Manager and Accountant see values, approve adjustments and counts,
   and may keep non-stock items; Owner everything, with the 4.11 rule for its own counts and adjustments. Why:
   standard-roles §5 reserves these roles; decision 18 hides values from shop floors; decision 15 keeps counters from
   approving their own variances. Reference: SAP authorisation per plant and movement type; Dynamics 365 warehouse
   worker vs inventory manager duties; Business Central permission sets per location.

## 6. Not verified

- No test that names the ORG-SEC-1 cross-company location case was found by grepping org-service tests for
  "other company", "another company", "foreign branch"; the guard is in code only.
- The dated VAT-group fact per company pair (P14): not searched beyond `linked_company_id`; assumed absent.
- Whether `INVENTORY_PROVISION` subtype accounts are mapped in every 2026.5 chart overlay (only 2026.1 and 2026.2 files
  and the 2026.5 PK layouts line were read).
- Whether the machine posting v1 path already accepts the stock-location tag and item on lines for source INVENTORY
  (A1 C-13 is cited by ADR-018; the code path was not traced).
- The A2 close checklist hooks (`accounts-a2.md:87`) and backlog:77 (no code can set a period CLOSED) were not re-read
  on develop; INV-6 Define must.
- The FBR reference cache for HS codes and units (`accounts-docout.md:300`) was not opened on develop.
- How user-service resolves location-level memberships for a service other than Org (G2) was not traced past the JDBC
  adapter.
- Scope GK lines and the accountant items in scope §11 remain unchecked; nothing here changes them.
- Line numbers in WS docs (`PROJECT-STATE.md`, backlog) can move with other leads' commits; BE and App citations are
  fixed to the develop heads named at the top.
