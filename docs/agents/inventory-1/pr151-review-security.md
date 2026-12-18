# PR #151 review: security / gates seat (INV-1.3 feed and machine read)

- PR: BackEnd #151, branch `inv/inv-1-3`, head `3fdfa37b4`, base `develop`
- Seat: security and gates (read-only; no Gradle, no checkout)
- Spec: `docs/agents/inventory/inv-1-define.md` §"INV-1.3 Feed and machine read for Accounts"; builder report `docs/agents/inventory/inv-1-3-report.md`
- Date: 2026-12-18

## Verdict: MERGE

No HIGH or MEDIUM finding. Three LOWs below can go to a fix-lane row (none blocks).

## Checks

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Machine auth on feed, ack, item read | PASS | `InventoryInternalControllers.kt:35,42` (`EVENTS_READ`, `allowedClients=[neoerp-accounts-service]`), `:75` (`ITEMS_READ`, same pin); `application.properties` sets `neoerp.security.internal.audience=neoerp-inventory-internal`. Shared `TokenRulesFilter.kt:60-66`: any `/api/internal/**` request with a non-machine token or without the service's internal audience is 403 `PERMISSION_DENIED`; `ServiceAccessInterceptor.kt:179` refuses a client not in `allowedClients`. |
| 1a | Human token = 403, not the Define's 401 | PASS (Define drift accepted) | Shared `FirstPartyTokenContract.kt:218-222` asserts 403 for a human token (also with the internal audience + scope). Builder logged it in the Define's "Changes at build" table. No token is 401 (`InventoryEventsFeedTest.kt:101-104`). |
| 1b | Tests | PASS | `InventoryEventsFeedTest.kt:91` (other client 403), `:101` (human 403 + none 401), `:108` (wrong scope 403), `:113` (ack other client 403); `InternalItemsReadTest.kt:94,100,106`; `InventoryFirstPartyTokenContractTest` now runs both internal cases (human, human with scope, wrong audience, wrong scope, pinned other client). |
| 1c | Gateway | PASS | `api-gateway/.../application.properties:130-134` routes only `Path=/api/inventory/**`; `/api/internal/inventory/**` does not match; no gateway file changed. |
| 2 | `MachineClientCatalog` | PASS | Only `AUD_INVENTORY_INTERNAL`, `SCOPE_INVENTORY_EVENTS_READ`, `SCOPE_INVENTORY_ITEMS_READ`, both mapped to that audience, both added to the existing accounts client only. No new client, no realm/Keycloak file, `AuthProductionSecretValidator` not in the diff. `MachineClientCatalogTest.accountsHoldsTheTwoInventoryScopes` pins holder = accounts only, audience = inventory-internal only. |
| 3a | V4 producer tables | PASS | `InventoryRlsTemplateDriftTest.v4CarriesTheProducerTemplateRenderedForInventory`; `InventoryRlsPolicies.EVENTS = consumer + producer`; `TenantRlsArchitectureTest` `RLS_EVENT_ADOPTERS` gains the V4 PRODUCER row; `InventoryRuntimeRoleTest.aMissingProducerPolicyRefusesStartUp` drops `events_feed_select` and asserts start-up refuses. |
| 3b | `event_backfill_queue` | PASS (LOW-2) | V4 §3: ENABLE+FORCE RLS, `company_isolation` on `neoerp_current_company()` (system-job table rule), `events_backfill_select` job-only SELECT, owner migration policy. Job lists company ids only (`InventoryEventBackfillJdbcAdapters.kt` due-companies adapter); every row is read/written/deleted under its company's bind. |
| 3c | `system_audit_outbox` (company-free) | PASS | V4 §4: ENABLE+FORCE RLS; INSERT only under `inventory-events-feed`, SELECT/UPDATE only under `inventory-audit-dispatcher`, no DELETE grant, UPDATE column-limited. Payload is `consumer`, start point, count, reason, operator actor (`InventoryEventsConfiguration.kt` `replayed`): no company id or business data, so it cannot leak a company's data. `InventoryRlsContractTest.theSystemAuditOutboxIsReachedOnlyByItsTwoJobs` proves company/dispatcher/unbound inserts refused and company/feed reads see none. Audit-service accepts a null `orgId` (`AuditDtos.kt:9`). |
| 3d | Item read tenancy | PASS | `ItemMachineReadService` binds `SystemTenantScopes.forCompany(companyId-from-path)`; `ItemJdbcAdapter.heads` filters `i.company_id = :c` on top of RLS. `InternalItemsReadTest.idsOfAnotherCompanyAreLeftOut`. The pinned accounts client may name any company by design (machine-wide read, same as other `/api/internal` reads). |
| 4 | `InventoryNotCritical` | PASS | Only addition: `POST /api/internal/inventory/events/ack`; `CriticalActionCoverageArchitectureTest` count 6→7 with the 4 critical handlers unchanged. No human write added to the list. |
| 5a | Skip allowlist 6→4 | PASS (honest) | `FirstPartyTokenContract.kt:211-258`: exactly two tests assume `internalRequest() != null`; with `internalRequest` set and `internalClientPinned=true` both now run. |
| 5b | Test floor / risk paths | PASS | Five new classes on `verify-test-floor.txt`; `docs/risk-paths.txt:121` already covers `services/inventory-service/**`. Nothing removed. |
| 5c | risk-check KNOWN_FILES | PASS | All 198 pins in `scripts/risk-check.sh` match the branch's blob ids (checked each with `git rev-parse <branch>:<path>`); the three touched pinned files (`RlsTableContract.kt`, `InventoryEventsConfiguration.kt`, `InventoryAuditServiceSenders.kt`) were re-pinned. |
| 6 | Shared files | PASS (LOW-3) | Only shared change: `shared/tenant-security/src/testFixtures/.../RlsTableContract.kt` (new optional `elsewhere`, default empty). No change to `shared/domain-events`, `shared/neoerp-security`, hr or payroll. Other services' contract runs are unchanged while they pass no `elsewhere`. |

## Findings

### LOW-1: item read has no own 401 / wrong-audience test
- Where: `services/inventory-service/src/test/kotlin/com/neovatus/inventory/delivery/InternalItemsReadTest.kt:94-108`
- Scenario: the shared filter covers every `/api/internal/**` path, so today the read is safe; but only the feed is wired into the contract test, so a later per-path change (e.g. an open-path entry or a misplaced mapping) on the item read would not turn a test red.
- Fix: add `noTokenIs401` and `aWrongAudienceIs403` to `InternalItemsReadTest`.

### LOW-2: runtime role has INSERT and UPDATE on `event_backfill_queue` it never uses
- Where: `V4__inventory_item_feed.sql` §3 `GRANT SELECT, INSERT, UPDATE, DELETE ON inventory.event_backfill_queue`; mirrored in `afterMigrate__inventory_outbox_grants.sql` (v4grants) and `InventoryRlsPolicies.kt` `ExpectedTableGrants(EVENT_BACKFILL_QUEUE, ...)`.
- Scenario: only the owner (migration) inserts; the app selects and deletes. Under a company bind a code bug could insert or rewrite queue rows (own company only, RLS holds), causing extra SNAPSHOT events. Not a cross-company risk.
- Fix: grant `SELECT, DELETE` only, in a new migration (V4 freezes once applied anywhere) plus the callback and `InventoryRlsPolicies`. Fix-lane row.

### LOW-3: `RlsTableContract.elsewhere` is an opt-out knob checked only by a non-blank string
- Where: `shared/tenant-security/src/testFixtures/kotlin/com/neovatus/security/tenant/testkit/RlsTableContract.kt` (`elsewhere`, `init` require).
- Scenario: a future service could move a company table out of the kit's walls with any non-blank reason and no test actually holding them; `RlsPolicyCheck.problems` still runs, but the two-company behaviour steps would be skipped silently.
- Fix (later, shared-kit owner): restrict `elsewhere` to tables whose policies match `RlsEventPolicies.producer` or have no company policy, or require the named test method to exist (reflection). Inventory's own use is correct: both held tests exist (`InventoryRlsContractTest.theProducerTablesHoldTheWallForTwoCompanies`, `.theSystemAuditOutboxIsReachedOnlyByItsTwoJobs`).

### INFO
- Define says a human token is 401; the shared contract says 403 and the builder followed it (recorded in the Define's "Changes at build"). Accept.

## Re-check 1 (head `9140fe508`; red `dc8d5027b`, fix `27ba84023`)

### Verdict: MERGE

Read `git diff 3fdfa37b4..origin/inv/inv-1-3` (read-only; no Gradle).

| Item | Result | Evidence |
|---|---|---|
| LOW-1 closed | PASS | `InternalItemsReadTest.noTokenIs401` (no Authorization header → 401) and `.aWrongAudienceIs403` (accounts client, `inventory.items.read`, audience `neoerp-org-internal` → 403). |
| LOW-2 closed | PASS | `GRANT SELECT, DELETE` only in V4 §3, in `afterMigrate__inventory_outbox_grants.sql` (v4grants), and `InventoryRlsPolicies` `ExpectedTableGrants(EVENT_BACKFILL_QUEUE, {SELECT, DELETE})`, so the start-up check refuses an extra grant. New `InventoryRlsContractTest.theBackfillQueueIsReadAndEmptiedOnlyPerCompany`: insert and update refused under a company and unbound; A never sees or deletes B's row; the backfill job lists both companies and deletes none. |
| V4 edited in place | OK | V4 is on no branch but `inv/inv-1-3` (`git branch -r --contains dc8d5027b`), and `develop` has no V4, so no shared or test-stack database applied it. Only the grant line and a comment changed. RLS policies, FORCE and the producer template part are unchanged, and the drift test still holds. A developer database that applied the earlier V4 would get a checksum mismatch; that is a dev-only issue (see the draft-migration note). |
| Queue moved to `elsewhere` | OK | The table now uses the LOW-3 opt-out, but a named test exists and holds stronger walls than the kit for this table. `companyReadable` is compared minus the queue, which is listed explicitly. Policies, FORCE and grants are still checked by `RlsPolicyCheck.problems`. |
| Backfill row lock | OK | `ItemJdbcAdapter.lock` / `ItemCategoryJdbcAdapter.lock`: `SELECT … FOR UPDATE` filtered on `company_id = :c` under the company bind. No new grant or policy was needed (the app already has UPDATE on both tables). The queue is now taken by `DELETE … RETURNING` in the same transaction: a concurrent instance blocks and then gets no row, so there is no double SNAPSHOT. SKIP LOCKED was dropped, which costs only throughput. |
| Define now 403 | OK | The done rows and the red-test line now say 403 `PERMISSION_DENIED` per `FirstPartyTokenContract.kt:218-223`, and no token is 401. This matches the shared rule. |
| Deploy doc | OK | `deployment-settings.md` adds the note that the V4 deploy is stop-then-start, not rolling. It is an operational safeguard and weakens nothing. |
| Risk pins / floor | PASS | All 198 `KNOWN_FILES` pins match the new head. `ItemEventTest` was added to `verify-test-floor.txt` and nothing was removed. The skip allowlist is unchanged at 4. |
| Other | OK | `InventoryEventsFeedTest` now asserts the exact payload map, so it would catch any extra field such as an amount. No change to shared libraries, auth or the gateway in this round. |

LOW-3 (`RlsTableContract.elsewhere` opt-out) goes to the backlog, as the coordinator directed.
