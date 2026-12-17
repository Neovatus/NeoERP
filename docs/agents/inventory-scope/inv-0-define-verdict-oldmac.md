# INV-0 Define: old-Mac cross-lead final verdict

**Verdict: GAPS.** There is one HIGH and three MEDIUMs. Everything else holds. When the HIGH and the MEDIUMs are fixed in
the Define, the next verdict is READY with no new read; I re-check only those rows. The docs slices INV-0e1 and INV-0e2
may start now. None of the findings touches them, except that the feed text in INV-0e1 §3 must follow the H1 choice.

**Read.** Define: BE PR #120 at `a30e61985`, `docs/agents/inventory/inv-0-define.md` (924 lines). Code: BE
`origin/develop` `dc9a1842`, App `origin/develop` `e729997f9`. All reads used `git show` / `git grep`; nothing was
checked out. Context: the plan (`docs/agents/inventory/inv-0-plan.md`), D-196 (WS `.review-channel/lead-decisions.md:1235-1248`),
accounts-roadmap AL-SHARED (`docs/drafts/accounts-roadmap.md:300-370`), workflow §2–§3, PRINCIPLES 9–12, and L-529.

## Findings

### HIGH

**H1. INV-0a's event tables are not designed for a service under FORCE row-level security, and no reference exists.**
- The Define asks for two things that conflict (§3.1 Migrations, item 3):
  - "each with `company_id` first in the key, ENABLE + FORCE ROW LEVEL SECURITY";
  - the producer tables of `domain-events-producer.sql` and the consumer tables of `domain-events-consumer.sql`,
    "unchanged".
- Why they conflict:
  - The producer template creates `domain_event_consumers` and `domain_event_subscriptions` with no `company_id`.
    All four of its tables are unqualified, and `domain_event_outbox` is keyed by event, not company first
    (BE `shared/domain-events/src/main/resources/db/template/domain-events-producer.sql:9`, `:16`, `:35`, `:43`, `:58`).
  - The RLS architecture test rejects such a table in a tenant migration: "is in schema …, which is not a reviewed
    platform-reference schema" (`architecture-tests/.../HrPayrollRlsArchitectureTest.kt:150-161`). The Define extends
    that test to inventory and adds **no** baseline entry (§3.1, "inventory starts clean").
- Why there is no reference:
  - No service today produces events under RLS. The producer reference is accounts, which has no row-level security
    yet: `git grep -il "ROW LEVEL"` in `services/` finds only hr-service and payroll-service. G.1 (ERP-Q4) is still
    open.
  - The relay worker reads across companies. Under FORCE it needs a named system-job policy, as the payroll audit
    dispatcher has (V7 `:79-81`). The Define does not mention one.
- The consumer side has the same gap. Payroll, the RLS consumer reference the Define names (§4 row "Consumer"), did
  **not** use the consumer template. It built its own company-first `payroll.org_event_inbox` with forced RLS, "not the
  shared library's template table" (`services/payroll-service/.../V35__payroll_org_events.sql:1-3`, `:15`, `:32`).
- The feed is also half-built. `InventoryEventsController` would ship with no pinned consumer. On
  `@InternalEndpoint`, an empty `allowedClients` means any client that holds the scope is accepted
  (`shared/neoerp-security/.../web/authz/Endpoints.kt:128-129`; accounts pins its client at
  `AccountsEventsController.kt:27`, `:34`).
- **Fix** (Define, §3.1 and §4). Decide at the source (PRINCIPLES 11). Pick one:
  - **(a) Preferred.** Move the producer feed (outbox, deliveries, controller, scope and audience) to INV-1, the first
    slice that emits an event and has a consumer to pin. INV-1's Define then sets the RLS producer shape once, as an
    RLS variant in `shared/domain-events`. Accounts will need the same variant at G.1. INV-0a keeps only the org
    consumer, on payroll's V35 shape, named as the reference.
  - **(b)** Keep the feed in INV-0a. Then write down:
    - the RLS producer shape;
    - where the two reference tables live (a reviewed platform-reference schema, or company-free tables with a reason);
    - the relay's system-job policy;
    - how the parity test treats the RLS additions;
    - the pinned client.

  Either way, red tests are needed: the RLS architecture test fails on the template copied as-is, and the feed refuses
  an unpinned client.

### MEDIUM

**M1. INV-0a's file list misses three cross-service pins** (§3.1, "Files to change"). A new machine client is refused
until each of these is changed:
- **Org events feed.** `services/org-service/.../events/controller/OrgEventsV2Controller.kt:24`, `:29` list
  `allowedClients = [accounts, hr, payroll, realtime]`. INV-0a's `OrgEventsFeedClient` would get 403 until
  `neoerp-inventory-service` is added. Org's events tests join the neighbour set.
- **Production secret check.** `services/auth-service/.../security/AuthProductionSecretValidator.kt:12-21`
  (`LocalSecretDefaults`) lists every service's default secret. Add `neoerp-inventory-service-secret`.
- **Local client secret.** `services/auth-service/src/main/resources/application-local.properties:25` holds the local
  secret line for the payroll client. Add the matching inventory line.
- Also add `/api/inventory/settings` to `scripts/gateway-route-check.sh` (the per-service path list, `:275-278`).

The org facts read needs no change: it is open to any verified machine client (`OrgMachineFactsScopes.kt:20`).

**M2. Q-A: `INVENTORY_VALUATION` is the wrong feature to gate approval limits. Use a dedicated approval-limits feature
instead.**
- In AL, the kind's `feature_code` is the switch for *configurable approval limits*. When it is off:
  - new items use Standard (one decide step);
  - propose, confirm and decline answer 403 `FEATURE_NOT_ENABLED`

  (BE `docs/api/accounts-approval-limits.md:144-155`).
- Every existing kind points at a dedicated approvals feature that is off by default:
  - `FINANCE.APPROVAL_LIMITS` (`EntitlementCatalog.kt:113`, `user V48:22-24`);
  - `PAYROLL.PAY_MULTI_APPROVAL` (`:170`, `V63:376-377`);
  - `PURCHASING.PURCHASE_APPROVALS` (`:203`; accounts-roadmap `:351-352`).
- `INVENTORY_VALUATION` (`:185`) is on by default and means "stock carries value". Using it would:
  - open limit proposals for every Inventory company on day one, unlike Finance;
  - tie the limits switch to the valuation switch, a T2/T3 money setting. That is one switch with two jobs
    (PRINCIPLES 10).
- **Change:**
  - INV-0d adds `INVENTORY.APPROVAL_LIMITS` ("Approval limits"), company scope, off by default, `released = false`
    until INV-3.
  - Its kind is `INCLUDED`, as `FINANCE.APPROVAL_LIMITS`.
  - All four G9 kinds point at it.
  - INV-0d's App test counts eight features, not seven.
  - Making it `ADD_ON` would be a commercial choice for Jabran. I do not propose that.

**M3. PERSON-ID-SHARED contradicts itself on the two look-alikes** (§3.0).
- The scope allows them to "say why they stay `UUID?`-typed".
- The new architecture rule fails on any other `uuidOrNull` in `services/`. Both look-alikes are that function:
  `JournalApprovals.kt:552` (internal) and `SubledgerApprovals.kt:689` (private).
- **Decide now:** the shared file carries a `UUID?` form beside `personIdOf`, and both look-alikes fold into it. No
  "or say why".

### LOW

- **L1. Wrong repo for D-196.** §Inputs and §3.6 cite D-196 as `.review-channel/lead-decisions.md:1235-1248` inside a
  BE file. The file is in the **workspace**; BE `develop` has no `.review-channel/lead-decisions.md`. Prefix it with
  "WS". My own brief made the same mistake.
- **L2. Wrong ADR folder fact.** §2.2 says "`docs/adr/` holds 016–028, 035 and 037".
  - BE `docs/adr/` holds 001–016, 018–023 and 037.
  - 024–028 and 035 are drafts in WS `docs/drafts/`.

  ADR-036 is still free.
- **L3. Q-C wording differs between L-529 and the Define.**
  - L-529 says "beside the existing person code"; the Define proposes a new package.
  - The Define misses that person code already exists in the library: `PersonNames` in
    `shared/neoerp-security/.../web/client/UserNames.kt:18-27`. It sits in a Spring `RestClient` file with 30 users.

  See the Q-C answer below.
- **L4. INV-0b and INV-0c need INV-0e1 merged first.** Both edit `docs/api/inventory.md`, which INV-0e1 creates (§3.2
  "Contract and docs"; §3.3 "Contract"). §7.2 lists only §7.1 as their wait. Add "after 0e1" to both rows. INV-0e2
  should also merge before INV-0c, because both touch §Permissions. This is not a cycle.
- **L5. The "ITEMS" mapping in the App is unnecessary.** §6 has the App mapper map `ITEMS`. The mapper keys on the
  **code prefix** (`AuthSessionMapper.kt:420-422`), and the item codes are `INVENTORY.ITEM.*`. Only `INVENTORY` needs
  mapping; `ITEMS` is a group column, not a prefix.
- **L6. PERSON-ID-SHARED waits on an App slice.** The Define does not say why a BE-only move waits for B4 A1, an App
  slice (§3.0 "When"). The §7.1 gate makes the wait harmless; say so in one line.
- **L7. The test stack gains a fifth 768 MB container** (`infra/itqan-test/compose.yml:286` pattern). Note it in
  `deployment-settings.md` with the stack's memory total.

## Checks that pass

**1. Brief quality.**
- Every code slice is RISK with two seats: PERSON-ID-SHARED, 0a, 0b, 0c, 0d.
- The docs slices are NORMAL by path, with one Opus read; the ADR texts go to Jabran.
- Each slice has a red test that fails on today's code:
  - 0b: Finance-only → 200 and the G2 location test;
  - 0c: `InventoryCodesMigrationTest`;
  - 0d: `released == false`, which fails at `:183`;
  - PERSON-ID-SHARED: the architecture rule fails while accounts keeps its copy.
- Each slice lists its neighbour tests by `verify.md` row: `:30`, `:495`, `:674-677` checked.

**2. Facts.** I re-read 34 citations at `dc9a1842`. All hold, apart from L1 and L2:
- **Person id:** `Journal.kt:71-72`, `:75`; 29 files use `personIdOf`.
- **Security library:** `ServiceAuthorization.kt:100-104`, `:114-125`; `Endpoints.kt:48-54`, `:72-81`;
  `EntitlementGate.kt:42-48`.
- **Catalogue:** `EntitlementCatalog.kt:30`, `:179-186`, `:202`; `CatalogModel.kt:55-56`, `:69`.
- **user-service rules:** `EffectiveAccess.kt:55`, `:71`, `:110-117`; `RoleService.kt:336`, `:690`, `:911-914`,
  `:939-944`, `:953`; `PermissionService.kt:76-107`, `:133-134`, `:141-143`, `:151-159`; `AuthzController.kt:53-67`.
- **Org:** `EntitlementResolution.kt:295-300`, `:324`; `WarehouseType.kt:3`.
- **Gateway and auth:** `MachineClientCatalog.kt:187-196`, `:252-254`; realm `:495`, `:529`.
- **Migrations:** V7 `:11-23`, `:25-27`, `:79-83`, `:177`; `V48:9-25`; `V63:376`.
- **Run and stack files:** `run-all-services.sh:99`, `:254-259`; itqan compose `:86-87`, `:219`, `:282-293`;
  `lib.sh:44`.
- **Risk files:** `risk-paths.txt:93`, `:98`, `:111`, `:145`, `:152`, `:256-258`; `risk-check.sh:246-247`, `:261-269`.
- **Docs:** `standard-roles.md:26-29`, `:46-48`, `:295`; `critical-actions.md:29-30`, `:189`, `:260-262`, `:285`,
  `:293`, `:341`.
- **Architecture tests:** `CriticalActionCoverageArchitectureTest.kt:38-45`, `:104-111`;
  `TenantRepositoryArchitectureTest.kt:22-24`; `DomainEventsArchitectureTest.kt:27`;
  `TenantBindingArchitectureTest.kt:139`; `architecture-tests/build.gradle.kts:26-35`; floor `verify-test-floor.txt:60`.
- **App:** `EntitlementModels.kt:67-73`, `:95-100`; `AuthSessionMapper.kt:406-422`; `NeoPermission.kt:6-19`;
  `RoleDtos.kt:20`.

The numbers and names the Define reserves are free:
- **Port 8090:** free. Ports in use are 8080–8089 (`GatewayPropertiesTest.kt:233-243`; Keycloak `compose.yml:89`). No
  `8090` anywhere in `infra/`, `scripts/` or the gateway.
- **`routes[19]`:** free. The highest route is `routes[18]` in all three gateway files (`application.properties:127`,
  `-local:130`, `.example:132`).
- **Migrations:** the heads are user `V66__user_formats`, org `V45__payroll_entitlements_subscription` and accounts
  `V98`. No Kotlin migration in user or org goes above them. So user V67, org V46 and inventory V1 are next.
- **Open BE PRs:** only #116 (product name; no migration, no gateway change) and #120 (this Define, docs only). No
  collision. The Define's "take the number right before commit" covers later collisions.

**3. Principles.**
- The any-of rule has one source: the catalogue's `modulesSatisfying`. Both the library and user-service read it. The
  two private copies are folded in (C5), and an architecture check fails on a planted copy.
- PERSON-ID-SHARED moves the function rather than copying it, with the "no second copy" rule (see M3).
- Approvals come from D-196 with no local copy. `company_settings` has no amount (M1 of the plan), the
  `INVENTORY.APPROVAL_LIMIT.*` codes are used, and limits live in the shared part. INV-3 waits for that part.
- Connectors (ADR-037): INV-0 uses no outside service. Later imports and exports, FBR reads and barcode handling are
  routed to R2 and the D8b rows (§4). This is consistent.
- Decided per feature where it belongs at the source: only H1's event shape and M2's feature gate. Both are fixed
  above.

**4. Order.**
- 0e1 and 0e2 now.
- Then 0d, 0b and 0c after the App promotion.
- PERSON-ID-SHARED after B4 A1.
- 0a last.

There is no cycle. INV-0e2 blocks INV-3 only. Add the L4 edges.

## Lead questions

- **Q-A: change.** Use a dedicated `INVENTORY.APPROVAL_LIMITS` feature (INCLUDED, off by default, unreleased until
  INV-3), added in INV-0d, for all four G9 kinds. Reason: M2. The feature gates the limits machinery, not stock value,
  and the existing kinds follow this pattern.
- **Q-B: agree.** Add a `warehouseId` read in the library plus a location target in `ServiceCall`.
  - user-service already answers it (`AuthzController.kt:59-64`, and it requires `branchId`).
  - This gives one rule for Org and Inventory.
  - Add one condition: the location id is checked by user-service's membership answer, never trusted from the request
    alone. INV-0b's G2 test pins the fail-closed case.
- **Q-C: agree on `shared/neoerp-security`, in the new Spring-free package `com.neovatus.security.person`.**
  - Do not put it beside `PersonNames`: that file imports Spring `RestClient`, and accounts' `domain` would then import
    a `web.client` package.
  - Add an architecture check that `security.person` has no Spring import.
  - `PersonNames` (30 users) stays where it is for now. Cross-link the two files in KDoc.
- **Q-D: agree.** In transit is an Inventory stock-place kind, not an org location type.
  - Org's types are places where people work (`WarehouseType.kt:3`; `EffectiveAccess.kt:55`).
  - A membership must never reach goods on the way.
  - One shape serves both PUR-13 and INV-4.

## Moved plan facts C1–C13

- **All correct at `dc9a1842`.** C1–C11 and C13 were re-read; C12 holds through the library's auto-config. Accounts
  calls `EffectivePermissions` only through `ServiceAuthorization`, not directly.
- **None changes a Jabran decision:**
  - C8 and K1 (kinds registered per slice) and K9 (limits move to `INVENTORY.APPROVAL_LIMIT.*` under D-196 C5) keep the
    J4 holders. UPDATE and CONFIRM stay with the Owner and the Finance Manager. READ goes to the same four roles that
    hold `SETTINGS.READ`.
  - Tell Jabran in one line with the INV-0 approval, as information.
- **C1** is right, but it is also what exposes H1: the producer reference has no row-level security.

## RE-ASK

None.

## Re-check (BE #120 at `1422350a5`, diff from `a30e61985`)

**Verdict: READY.** H1, M1–M3, Q-A..Q-D and L1–L7 are fixed in substance (Define §9 maps each one). Three new LOWs
follow; they go into the EV-RLS plan and need no new verdict.

**Fixed, checked at BE `develop` `dc9a1842`.**

- **H1, the event tables.** The producer feed moves to INV-1. INV-0a keeps only the org consumer, on the RLS inbox. The
  new slice EV-RLS (§3.0b) sets one RLS shape in `shared/domain-events`, RISK, and comes before INV-0a (§7.2 step 4b).
  The Define's facts hold:
  - Producer template `:9`, `:16`, `:35`, `:43`, `:58`.
  - Payroll's own inbox: V35 `:1-3`; policies `:54-72` (re-read: `company_isolation` on `neoerp_current_company()`,
    the processor's system-job SELECT, `owner_migration`).
  - The `CREATE_TABLE` regex sees qualified names only (`HrPayrollRlsArchitectureTest.kt:264`). This corrects my H1
    wording: an unqualified copy was not rejected, it was invisible.
- **M1, the missed pins.** All four are now in §3.1: `OrgEventsV2Controller.kt:24`, `:29`;
  `AuthProductionSecretValidator.kt:12-21`; the auth local key at `:25`; `gateway-route-check.sh:37-43`, `:172`,
  `:215-226` (re-read).
- **M2 / Q-A, the feature gate.** INV-0d adds `INVENTORY.APPROVAL_LIMITS`: included, off by default, unreleased until
  INV-3. The App test now counts eight features.
- **M3, the look-alikes.** Both fold into `personUuidOf`, with no exception.
- **Q-B.** The condition is written: the location id is validated by user-service's membership answer.
- **Q-C.** The new Spring-free package is decided, with its architecture check. `PersonNames` stays where it is.
- **Q-D.** Agreed.
- **L1–L7.** All applied: WS prefix, ADR folders, §7.2 edges, App prefix-only mapping, the wait sentence, the stack
  memory note.

**The four checks.**

- **EV-RLS is buildable and testable, and comes before INV-0a.**
  - `shared/domain-events` already depends on `shared/tenant-security`: `api(...)`, `build.gradle.kts:22`.
  - It can therefore call `TenantTransactionBinder.bindSystemJob` / `inSystemJob` (`TenantTransactionBinder.kt:80`,
    `:93`).
  - The stores already take a `schema` (`JdbcInboxStore.kt:32`, `JdbcOutboxStore.kt:19`, `JdbcFeedStore.kt:28`;
    `DomainEventsProperties.kt:28`, `:82`).
  - The red tests (planted plain copy; unbound / cross-company database tests) are concrete.
- **The rename to `TenantRlsArchitectureTest` adds and removes nothing as written.**
  - The lists get longer, and `CREATE_TABLE` also catches unqualified names, which is stricter.
  - The walls rule, the S16 exemption and its stale check (`:20-73`), the platform-reference rule, the view rules and
    the optional-company ban all stay.
- **The payroll V35 exception is narrow.** It covers one applied table and has a reason. See LOW R2 for what it still
  needs.
- **Refusing unqualified tables breaks no existing migration.** hr and payroll `.sql` files hold 119 `CREATE TABLE`
  lines, and every one is `schema.table`. Neither service has a Kotlin migration that creates a table.

**New LOWs (for the EV-RLS plan).**

- **R1. The rename must carry the floor row and its count.**
  - `scripts/verify-test-floor.txt:80` names `HrPayrollRlsArchitectureTest`. The row must be renamed in the same
    commit, with its count at least the current one. The row must never be dropped.
  - `docs/modules/shared/tenant-binder.md:244` also names the class.
  - Leave the comment in the applied migration `V13__payroll_ref.sql:4` unchanged; it is frozen.
- **R2. The payroll V35 exception needs a defined entry, or it is dead text.**
  - Make it a structured entry, like `WallExemption` (`:45-51`): file, table, date, decision id (L-532) and reason.
  - Give it a stale check, as `:31-42` has.
  - The new rule matches `domain_event_*` names, and V35's table is `payroll.org_event_inbox`. So the plan must say
    which rule the entry exempts, or drop it.
- **R3. The RLS inbox's retry path needs spelling out.**
  - Due and parked rows are re-processed in two steps, as payroll V35 `:63-65` does:
    1. the system job lists only the company ids with due rows;
    2. each company is processed with its own company bound.
  - The Define states only the insert path ("bind each event's company").
