# PR #151 (INV-1.3) review: correctness and money seat

**FIX** (small round: one MEDIUM, a missing red test; the production code needs no change for it).

Head `3fdfa37b4` (`origin/inv/inv-1-3`), base `origin/develop`. Read only: `git show` / `git diff`. No Gradle, no
scripts. Paths are BE paths on the PR branch unless marked WS. Short paths:
`svc/` = `services/inventory-service/src/main/kotlin/com/neovatus/inventory/`,
`test/` = `services/inventory-service/src/test/kotlin/com/neovatus/inventory/`.

## Verdict basis

The Holds are built and the code is right:
- Every category and item write records its event inside the business transaction. The shared writer is `MANDATORY`
  (`shared/domain-events/.../producer/DomainEventWriter.kt:34,55`). Call sites:
  - categories: `svc/application/service/category/ItemCategoryService.kt:126,146,167,204`,
    `CategoryAccountsService.kt:124`, `GeneralCategorySeed.kt:106`;
  - items: `svc/application/service/item/ItemService.kt:206,240,350`.
- No event is written on a refusal, an unchanged update or an idempotent replay:
  - refusals throw before the write;
  - unchanged updates return early (`ItemCategoryService.kt:109`, `ItemService.kt:200`);
  - an idempotent replay never re-enters `insert`.
- `subjectVersion` is the row's new version (`InventoryFeedEvents.kt:37,61`). Writes to one subject serialise on the
  version check, so feed `seq` follows version per subject.
- The payloads match the Define:
  - category: `categoryId, code, name, status, parentId, change` (`InventoryFeedEvents.kt:39-46`);
  - item: the C3 field list exactly (`InventoryFeedEvents.kt:63-74` against WS-BE `inv-1-define.md:394-395`). No
    amount appears.
- The V4 producer block is the rendered template, pinned by `InventoryRlsTemplateDriftTest.kt:24` and the
  `TenantRlsArchitectureTest` adopter row.
- The item read:
  - caps at 1 000 distinct ids (`InventoryInternalControllers.kt:89`);
  - binds the path's company before the read (`ItemMachineReadService.kt:32-33`, `ItemJdbcAdapter.kt` `heads`:
    `i.company_id = :c`);
  - answers every status by default.

The one MEDIUM is a red test that the Define moved into this slice and that was not built.

## Findings

### MEDIUM

**M1. Red test 32 ("rolled back → none") was moved to INV-1.3 but not built; nothing proves an event dies with its
rolled-back change.**
- Where:
  - WS-BE `docs/agents/inventory/inv-1-define.md:68` moves red test 32 to INV-1.3;
  - `inv-1-define.md:442` defines it as `ItemEventTest.aCreateWritesOneItemChangedEventInTheSameTransaction` (rolled
    back → none).
- What exists: no `ItemEventTest` on the branch (`git grep ItemEventTest` finds only the Define line).
  - `test/delivery/CategoryEventsTest.kt:105` `aRefusedChangeWritesNone` refuses before any write: a stale version, a
    taken code (pre-checked at `ItemCategoryService.kt:178`), and a replay.
  - So no test has an event already inserted and then rolled back.
- The report's self-check (`inv-1-3-report.md`, "None on refusal or replay") does not mention test 32, and the
  "Changes at build" table (`inv-1-define.md:75-89`) does not either.
- Failure scenario: a later edit puts the outbox call in its own transaction, for example `REQUIRES_NEW` in an adapter,
  or an `afterCommit` hook that runs before a failing step. A create that then rolls back still leaves an
  `inventory.item.changed CREATED` row. Accounts' cache (ACC-ITEM-CACHE) would accept a phantom `itemId` on B/C lines,
  a money document line pointing at an item that does not exist. Today's suite stays green.
- The same gap applies to the item create's idempotent replay: only the category's replay is asserted
  (`CategoryEventsTest.kt:112-115`).
- Fix:
  - Add `ItemEventTest.aCreateWritesOneItemChangedEventInTheSameTransaction`. Drive an item create whose transaction
    fails after `events.itemChanged`. For example, use the item-number unique race in `takenOnRace`, or make the audit
    append throw through a test bean. Assert zero `inventory.item.changed` rows for the company and zero items.
  - Add an item `Idempotency-Key` replay to the "writes none" assertions.
  - Alternatively, record in the "Changes at build" table why test 32 is dropped. I do not recommend this.

### LOW

**L1. The Define still says 401 for a human token (open question a); amend it.**
- The shared contract settles it: `shared/neoerp-security/src/testFixtures/kotlin/com/neovatus/security/web/contract/FirstPartyTokenContract.kt:218-223`
  asserts `403 PERMISSION_DENIED` for a person's token on every internal endpoint, with and without the internal
  scope and audience.
- 401 is for an unauthenticated call, which the test also pins: `InventoryEventsFeedTest.kt:101-105`.
- The builder's 403 is right, and a "Changes at build" row records it (`inv-1-define.md:82`). But the Done row
  (`inv-1-define.md:482`, "a human token is 401") and the red-test list (`inv-1-define.md:487`,
  `.aHumanTokenIsRefused (401)`) still say 401.
- Fix: the lead edits those two places to "403 `PERMISSION_DENIED` (shared `FirstPartyTokenContract`); no token 401".

**L2. A backfill `SNAPSHOT` can carry a lower version than a live event already in the feed.**
- Where: `svc/application/service/events/InventoryEventBackfill.kt:53-54` read the category or item without a lock.
- Failure scenario: under READ COMMITTED, the backfill reads version 1. A live update then commits version 2 with
  `UPDATED` (seq N). The backfill inserts `SNAPSHOT` version 1 at seq N+1.
  - A consumer that applies events in seq order without keeping the highest version shows stale data.
  - The kdoc says the consumer keeps the highest (`InventoryFeedEvents.kt:15-16`), but ACC-ITEM-CACHE is not built
    yet.
- Fix (either):
  - lock the subject in the backfill transaction (`SELECT … FOR UPDATE`, or `categories.lockTree` for categories); or
  - add a line to the ACC-ITEM-CACHE row (`inv-1-define.md:635`): "apply an event only when its `subjectVersion` is
    greater than the cached one".
  The second is needed anyway for the library's seq-versus-commit order.

**L3. Rows written by old-code instances after V4 are neither queued nor evented.**
- Where: `V4__inventory_item_feed.sql:210-213` queues at migration time. New code writes `CREATED` from then on. An
  instance still running pre-INV-1.3 code during a rolling start writes rows with no event and no queue row.
- Impact: none on today's single-instance dev stack.
- Fix: a line in `docs/modules/inventory/README.md` saying the INV-1.3 deploy is stop-then-start, not rolling. Or a
  go-live gate row (WS `NeoERP-BackEnd/docs/operations/hosting-and-go-live-requirements.md`).

**L4. Test assertions narrower than their names.**
- `InventoryEventsFeedTest.kt:61-62` omits `categoryId` from the item payload it compares, and does not check that no
  other field rides along. The category test compares the exact map (`CategoryEventsTest.kt:98-101`).
  - Fix: compare the item payload as an exact map. This also pins "no amount".
- `CategoryEventsTest.kt:111`: the taken-code create is never observed, because the test only reads the events of
  `id` and `first`.
  - Fix: assert the company's total event count is 2.
- `InventoryEventsFeedTest.kt:70-78` proves order per subject only.
  - Fix: add a second subject in the same company and assert seq order matches write order. Optional.

**L5. Least privilege on the backfill queue.**
- Where: `V4__inventory_item_feed.sql:207` and `afterMigrate__inventory_outbox_grants.sql` grant `SELECT, INSERT,
  UPDATE, DELETE`. The runtime only selects and deletes (`InventoryEventBackfillJdbcAdapters.kt:27-40`).
- Fix: grant `SELECT, DELETE` and match the `RlsPolicyCheck` grant expectation. The security seat may already cover
  this; skip it if so.

## Point checks

| # | Check | Result |
|---|---|---|
| 1 | Holds and Done rows built; red tests exist and assert their names | All Holds built. Red tests present with real assertions: `InventoryRlsContractTest.kt:70,88,125,200`, `InventoryRuntimeRoleTest.kt:69`, `ProducerReplayAuditTest.kt:46`, `CategoryEventsTest.kt:73,105,165`, `InventoryEventsFeedTest.kt:49,91,101`, `InternalItemsReadTest.kt:45,54,61`, `MachineClientCatalogTest.kt:72`, `InventoryFirstPartyTokenContractTest` (internal overrides; `verify-skip-allowlist.txt` 6 → 4). Missing: test 32 (M1). |
| 2 | Events in the same transaction, none on refusal or replay, version and order, payloads | Correct (Verdict basis). Backfill: `FOR UPDATE SKIP LOCKED` (`InventoryEventBackfillJdbcAdapters.kt:29`) plus delete in the event's transaction (`InventoryEventBackfill.kt:49-58`), so there is no double fire across instances and a rerun is a no-op (`CategoryEventsTest.kt:170-172,182-183`). Gaps: L2, L3. |
| 3 | V4 template unchanged; two extra tables justified (PRINCIPLES 11) | Template block (`V4:30-171`) pinned by the drift test. **Backfill queue: justified.** `DomainEventWriter.record` needs a company scope and a live transaction. A migration may not write `domain_event_*` rows (`TenantRlsArchitectureTest`). Every item table is company-only (`InventoryRlsPolicies.kt:80`), so a job cannot list companies without widening one. Inventory has no company-free table to list from (V1–V3 `CREATE TABLE`s are all company tables). The queue is the narrowest option and follows payroll's due-companies pattern. **System audit outbox: justified.** `audit_outbox` is `company_id NOT NULL` with a company insert policy (V1). The replay runs with no company (WS-BE `inv-0a-delta.md:64-67`). Inventory is the first RLS producer, so no shared company-free audit exists (only org's non-RLS `OrgDomainEventOperatorAudit`). audit-service accepts a null `orgId` (`AuditDtos.kt:9`). Suggestion, not a finding: when a second RLS producer comes, lift `system_audit_outbox` into the shared RLS producer template instead of copying it. |
| 4 | Item read | ≤ 1 000 distinct ids, otherwise 400 `VALIDATION` (`InventoryInternalControllers.kt:89,100`). Only the asked company: the bind plus `company_id = :c` (`ItemMachineReadService.kt:32`, `ItemJdbcAdapter` `heads`). Retired items are answered (no default status filter, `:93-96`). Shape follows ADR-021 D2.5 (`docs/adr/ADR-021-shared-dimensions.md:55`): `GET /api/internal/inventory/companies/{companyId}/items?ids=&status=`, `{items:[…]}`, with paging added for the first fill. |
| 5 | Docs | `docs/api/inventory.md` §3 and §6.1, `db-design.md` V4, `domain-events.md` adopters and operator actions, `deployment-settings.md`: all updated and match the code (feed default 50 / max 200 matches `DomainEventsProperties.kt:30,32`). The Define's own Done row and red list still say 401 (L1). |
| 6a | 403 vs 401 | 403 is right (L1). The Define should be amended. |
| 6b | No replay endpoint | Within scope. The Holds ask only that the replay audit be a company-free record and that `replayed` stop throwing (`inv-1-define.md` INV-1.3 Holds, bullet 2). The shared library registers no operator endpoint (`application.properties`, operations comment). The replay is proven through `DeliveryReplayService` (`ProducerReplayAuditTest.kt:46-82`). An operator endpoint is a separate decision, not a gap here. |

## Re-check 1 (head `9140fe508`; red `dc8d5027b`, fix `27ba84023`)

**MERGE.** All six findings are closed honestly. The fix adds one new LOW (N1, a possible deadlock in a short window
after deploy). It is a one-line change: fold it into this PR, or file it as a backlog row before INV-1.4.

Read only: `git diff 3fdfa37b4..origin/inv/inv-1-3`, `git show`. No Gradle.

| Finding | Closed? | Evidence |
|---|---|---|
| M1 red test 32 | **Yes** | `test/delivery/ItemEventTest.kt:42-59`. It creates an item with an `Idempotency-Key`, and the replay answers 201. It then runs `ItemService.deactivate` inside an outer `TransactionTemplate` that is set rollback-only after the service wrote its row, audit and event (`:51-56`). The service's `tx.execute` joins with REQUIRED, so everything rolls back. The test asserts `[INACTIVE, 201, ACTIVE, [CREATED]]` (`:58`). A `REQUIRES_NEW` or after-commit outbox write would leave a `DEACTIVATED` row, so the test is a real guard. It is green on the old code, as expected, because the code was already right. Added to the test floor (`scripts/verify-test-floor.txt`). Define "Changes at build" row added. |
| L1 Define 401 | **Yes** | The Done row and the red list now say 403 `PERMISSION_DENIED` (shared `FirstPartyTokenContract.kt:218-223`), and no token 401 (`inv-1-define.md:486,490` on the branch). |
| L2 snapshot version | **Yes** | The backfill takes the subject's row lock before it reads (`InventoryEventBackfill.kt:56-63`; `ItemJdbcAdapter.kt` `lock`, `ItemCategoryJdbcAdapter.kt` `lock`: `SELECT … FOR UPDATE`). The `find` after the wait is a new READ COMMITTED statement, so it reads the committed version. Two tests prove it: `CategoryEventsTest.theBackfillWaitsForALiveItemChange` / `…CategoryChange` (`:216-246`) hold an uncommitted version raise on another connection, assert the backfill has not finished after 2 s, and assert the snapshot carries version 2. Both were red on the old code (report "Fix round 1", Red). The ACC-ITEM-CACHE row now carries the keep-highest rule (`inv-1-define.md:638`). |
| L3 rolling deploy | **Yes** | Stop-then-start is written in `docs/operations/deployment-settings.md` ("Inventory V4 deploy") and `docs/modules/inventory/README.md` ("Deploying INV-1.3 (V4)"). |
| L4 narrow asserts | **Yes** (the optional part was declined, which is acceptable) | The item payload is now compared as an exact map with `categoryId` (`InventoryEventsFeedTest.kt:55-68`). `aRefusedChangeWritesNone` asserts 409, 409 and a company-wide outbox delta of 1 (`CategoryEventsTest.kt:115-126`). The two-subject order check was not added; I had marked it optional. |
| L5 queue grants | **Yes** | The runtime role has `SELECT, DELETE` only: `V4__inventory_item_feed.sql:207-208`, `afterMigrate__inventory_outbox_grants.sql:66`, and `InventoryRlsPolicies.kt:130`, so the start-up check pins it. Walls: `InventoryRlsContractTest.theBackfillQueueIsReadAndEmptiedOnlyPerCompany` (`:150-184`). A company insert or update is refused, and so is an unbound insert. Unbound sees nothing. The job lists both companies and deletes none. A reads and deletes only its own row, and B's row stays. Moving the queue to the kit's `elsewhere` is backed by that named test. |

### New-problem checks

- **`DELETE … RETURNING` (`InventoryEventBackfillJdbcAdapters.kt:27-34`): no lost row and no double event.**
  - The rows are deleted in the transaction that writes their events (`InventoryEventBackfill.kt:50-66`), so a
    rollback restores both.
  - A second instance on the same company selects the same `LIMIT` set in its subquery and blocks on the first
    instance's row locks. After the commit it re-checks, finds the rows gone, and deletes nothing.
  - Its `batch < ROWS` then ends that company's loop early (`:67`). Any rest is taken on the next 15 s pull. This is
    harmless.
  - Two backfills never wait on each other in a cycle: the second waits on the queue rows before it takes any subject
    lock.
- **V4 edited in place: acceptable.**
  - V4 is on no other remote branch: I listed every `origin/*` branch for an inventory `V4__` migration, and only
    `origin/inv/inv-1-3` has one.
  - V4 is not on `develop` or `main`.
  - The builder states that no local database has it (`inv-1-3-report.md`, "Fix round 1", L5 row).
  - The edit only narrows a grant and a comment, and the template block the drift test checks is untouched.

### New finding

**N1 (LOW). The backfill's `FOR UPDATE` subject lock can deadlock with a live category or item move.**
- Where: `ItemCategoryJdbcAdapter.kt` `lock` and `ItemJdbcAdapter.kt` `lock` use `FOR UPDATE`, which conflicts with
  the `FOR KEY SHARE` lock that a foreign-key check takes on the referenced category.
- The foreign keys involved:
  - the parent key, `V2__inventory_item_categories.sql:33`;
  - an item's category, `V3__inventory_items.sql:160` (on `item_company_settings`).
- Scenario 1, a category move:
  - One backfill transaction locks up to 200 categories in queue order (V4 queues them in one migration transaction,
    so `created_at` ties and the order is by `subject_id`).
  - A live `PUT` moves category C1 under P. It holds C1's row from its update and then needs `KEY SHARE` on P.
  - If the backfill already holds P and next asks for C1, Postgres detects a deadlock and aborts one side.
  - If the backfill is aborted, the batch retries and nothing is lost. If the user's write is aborted, they get an
    error on save.
- Scenario 2, an item move: the same, between an item's row and its new category, while one batch holds both.
- The window is only the one-time backfill after deploy.
- Fix: lock with `FOR NO KEY UPDATE` instead of `FOR UPDATE` in both `lock` methods. It still conflicts with the live
  write's update lock, so L2's guarantee and its two tests stay valid. It does not conflict with `KEY SHARE`, so the
  cycle cannot form.
