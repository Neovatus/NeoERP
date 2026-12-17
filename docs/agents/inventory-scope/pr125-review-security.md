# PR #125 (EV-RLS): security and tenant-isolation seat

**Verdict: FIX.** One MEDIUM finding, a small test-only fix. No HIGH finding: I found no path that lets one company read or write another company's outbox, delivery or inbox rows.

Reviewed: `git diff origin/develop...origin/inv/ev-rls` (3 commits, `3683c0864`, `a21e1006f`, `33c03bb3f`). I also read `docs/agents/inventory/inv-0-define.md` §3.0b, `docs/agents/inventory/ev-rls-report.md`, `docs/modules/shared/tenant-binder.md`, `TenantTransactionBinder.kt` and `tenant-rls-functions.sql` on the branch. This was a read-only review: no Gradle run, no checkout. All paths below are on the branch.

## What holds (checked, no finding)

- **The binder allows one kind of bind per transaction.** `TenantTransactionBinder.kt` (`BindMarker.accept`) refuses a second company, or a job after a company and the other way round. It also refuses the commit. So a store can never hold a company bind and a job bind at once: the permissive policies cannot add up to "company A plus every company".
- **Unbound and wrong-bound connections reach no rows.**
  - `neoerp_current_company()` and `neoerp_system_job()` return NULL when unbound. Every job policy then compares NULL to the name and fails. A platform bind writes `''` for company and job, so it gets the same result.
  - `neoerp_required_company()` raises an error. The outbox and deliveries use it for INSERT, so an unbound insert fails.
  - `RlsEventTablesTest` covers: unbound in autocommit and inside a transaction, A cannot see B, the feed outside its job, and a cross-company inbox INSERT refused with SQLSTATE 42501.
- **Each job policy names one exact job** (`'<service>-events-feed'`, `-retention`, `-inbox`). The service name is checked with a regex at render time and at runtime (`RlsEventTemplates.kt` `requireService`). An empty `rls.service` fails at start-up. `RlsTemplateParityTest` pins the exact `pg_policies` list.
- **A business request cannot run as a job.**
  - `SYSTEM_JOB_BINDERS` gains only `JdbcFeedStore` and `JdbcInboxStore`, each with its reason (`TenantBindingArchitectureTest`).
  - If a feed statement runs inside a company-bound transaction, it is refused rather than widened. `RlsEventFlowTest` asserts this at `theFeedLeasesAcksAndReplays…`.
- **The outbox `company_read` SELECT policy is bound to one company only** (`domain-events-producer-rls.sql:92-93`, `company_id = neoerp_current_company()`). Unbound or under a job it matches nothing.
  - `JdbcOutboxStore.kt:63` also refuses a write whose bind is not the event's own company, before any SQL runs.
  - The arch rule allows `company_read` only in its company shape (`OPTIONAL_EVENT_POLICIES`).
- **Retention can delete but not change event data.**
  - `events_retention_lock` is `WITH CHECK (false)`, and the only column UPDATE grant is on `created_at`. A real UPDATE fails under the job and matches no rows outside it. `RlsTemplateParityTest` proves the refusal.
  - The SQL deletes only fully acked old events (`JdbcFeedStore.kt:154-176`). `retentionUnderItsJobDeletesOnlyFullyAckedOldEvents…` covers this, and the deliveries `events_retention_select` policy that the `NOT EXISTS` depends on is pinned by the shape rule.
  - There is no DELETE grant on deliveries; they go by FK cascade, and Postgres RI actions run as the owner with FORCE skipped.
- **The registry tables are company-free.** The template gives them no `company_id`, no RLS and only `GRANT SELECT` to the runtime role (`:128`). The arch rule flags any non-SELECT grant in the creating file.
- **Inbox inserts bind the event's own company.**
  - `ConsumerPoller.kt:56` groups the leased events by company. `bindForReceive` is the first statement of both transactions, before the first savepoint (`:100`, `:110`).
  - `receive` refuses a batch that mixes companies, and the `WITH CHECK` refuses a company other than the bound one.
  - R3 is met: `claimDue`, `purgeDone`, `stats` and requeue list company ids or counts under the inbox job, then work per company under that company's bind (`JdbcInboxStore.kt:132-150`, `:252`, `:287-302`).
  - Requeue looks the company up in a `REQUIRES_NEW` transaction, so the operator's transaction is never bound to the job. It refuses an event id that belongs to more than one company (`:301`).
  - The inbox job cannot UPDATE or DELETE: those need `company_isolation`, which is NULL under a job.
- **Plain mode loses nothing.** `rls == null` takes the old statement in every store. The writer and processor binder is `rlsOf(...)?.binder ?: binder.getIfAvailable()`, the same as before when the RLS setting is off. The plain `ConsumerPoller` path is one group with the same statements, and a full recovery failure still acks nothing. Accounts and org event tests are green (report).
- **The arch test, the floor file and the risk-check are kept.**
  - A plain copy is caught both unqualified (`unqualifiedTables`) and qualified (`eventTableProblems`). The report shows two red plants.
  - The payroll V35 exception covers one file and one table. It is dated (`since = 2026-12-17`), names the rule it exempts, and re-checks six shape regexes on every run (`aStaleEventTableExceptionFailsTheRule`).
  - The floor row is renamed in place (`verify-test-floor.txt:80`) and three rows are added; `min_tests` is unchanged.
  - The diff does not touch `scripts/risk-check.sh`, `KNOWN_FILES` or `risk-paths`. `:architecture-tests` always runs, so its new `../docs` read needs no pin.

## Findings

### MEDIUM-1: The copy pin is "contains", not "equals", and later statements are not checked. A tampered RLS copy passes every rule.

- **Where:**
  - `architecture-tests/.../TenantRlsArchitectureTest.kt:422`: `listed.filterNot { it.rendered() in text }`, a substring check.
  - `:574`: the `GRANT` regex skips `ON ALL TABLES IN SCHEMA`.
  - `:351-402`, `:482-498`: every rule is triggered by `CREATE TABLE` in the same file.
- **Scenario:** INV-0a (or any later inventory migration) ships the rendered producer template and then adds, in the same file or in V2+, statements such as:
  - `ALTER POLICY company_read ON inventory.domain_event_outbox USING (true);`
  - `ALTER TABLE inventory.domain_event_inbox NO FORCE ROW LEVEL SECURITY;` or `DISABLE ROW LEVEL SECURITY`
  - `DROP POLICY …`
  - `GRANT INSERT ON ALL TABLES IN SCHEMA inventory TO neoerp_inventory_app;` (the runtime role could then write the consumer registry)

  Every rule stays green: the parity check finds the rendered text, the extra-policy rule only reads `CREATE POLICY`, and the walls and FORCE rules only look for a `FORCE` line in the creating file. With `ALTER POLICY … USING (true)`, any company-bound request can read every company's outbox payloads.
- **Why this matters now:**
  - The javadoc and the report both say the copy "equals the rendered template", so INV-0a will rely on a guarantee the test does not give.
  - The start-up check that would catch it at catalog level (the "runtime role check", §3.0b table row 3 and §3.1 `InventoryRuntimeRoleCheck`) is not in this PR.
  - There is no live exposure today: `RLS_EVENT_ADOPTERS` is empty.
- **Fix (test-only, before merge):**
  - (a) For a listed adopter, require that the file minus the rendered block has no statement naming `domain_event_`. Or require the rendered block to be the whole file after a header comment.
  - (b) For every migration of an RLS service, fail on `ALTER POLICY`, `DROP POLICY`, `NO FORCE ROW LEVEL SECURITY` and `DISABLE ROW LEVEL SECURITY` on any `domain_event_*` table (better: on any table, with a reviewed-exception list).
  - (c) Treat `GRANT … ON ALL TABLES IN SCHEMA <tenant>` with anything other than SELECT as a registry-grant problem.
  - (d) Add a red fixture for each of (a) to (c): the old rule passes them, the new rule fails them.
  - (e) Separately, write into the INV-0a brief that `InventoryRuntimeRoleCheck` must cover the five event tables: exact policies, FORCE, and registry SELECT-only.

### LOW-1: The retention DELETE policy is scoped to the job, not to the data

- **Where:** `domain-events-producer-rls.sql:103-104` (`events_retention_delete … USING (neoerp_system_job() = '<svc>-events-retention')`).
- **Scenario:** a later bug in the `purgeDelivered` SQL (`JdbcFeedStore.kt:154-176`), or a second caller of the retention job, deletes events that still have open deliveries. The database does not stop it. This is data loss, not a leak.
- **Fix (defence in depth):** add `AND NOT EXISTS (SELECT 1 FROM <schema>.domain_event_deliveries d WHERE d.company_id = domain_event_outbox.company_id AND d.event_id = domain_event_outbox.id AND d.status <> 'DELIVERED')` to the policy's USING, then update the parity, shape and docs pins. Optional; can go to a fix-lane row.

### LOW-2: The inbox rule catches only table names ending in `event_inbox`, and DDL regexes miss quoted names and dynamic DDL

- **Where:** `TenantRlsArchitectureTest.kt:405-411`, `:640`.
- **Scenario:** an RLS service creates `inventory.org_events_inbox`, a quoted `"inventory"."domain_event_outbox"`, or a table built by `EXECUTE format('CREATE TABLE %I.domain_event_…')`. The event-shape rule does not see it. The walls rule still applies to the first case only.
- **Fix:** match `(event|events)_inbox` and quoted identifiers, and flag `EXECUTE` DDL that names `domain_event_`. Low priority: a fix-lane row.

### INFO

- **I-1: The job policies expose whole rows.** `events_inbox_select` (`consumer-rls.sql:63`), `events_feed_select` and `events_retention_select` show whole rows, payload included, of every company under their job, although the inbox and retention code read only ids and counts. Postgres cannot limit columns per job. Payroll V35 has the same shape. Accept, or later expose ids and counts only through a `SECURITY DEFINER` function.
- **I-2: Replay writes its audit record inside the feed job's transaction** (`Operations.kt:112-121` with `JdbcFeedStore.kt:221`). An RLS producer whose audit adapter writes a local RLS table would be refused (fail closed, not a leak). The report already lists it; INV-1 must check it before it turns on replay.
- **I-3: Nothing at start-up compares the setting with the table shape.** `rls.enabled=false` against RLS tables fails closed, which is fine. `rls.enabled=true` against plain tables runs with no isolation (and, for the inbox, errors on `ON CONFLICT (company_id, event_id)`). The arch rule prevents plain tables in RLS services. The runtime role check from MEDIUM-1 (e) would close this too.
- **I-4: The RLS inbox key is `(company_id, event_id)` with no `UNIQUE (event_id)`.** A faulty producer could store one event id under two companies. Requeue refuses that case; claim and mark stay per company. Acceptable.
- **I-5: The D-14 tripwire checks that the calls are present, not their order.** The order (bind before the savepoint) is proven only by `RlsEventFlowTest.aPoisonFirstRowDoesNotStopTheGoodSecondRow` and the `storeGroup` code. Acceptable; it is on the floor.
- **I-6: Untested negatives.** There is no runtime test that a platform bind, or another job name such as `<svc>-events-inbox` on the outbox, sees zero rows. The exact `pg_policies` pin covers this structurally. Optional test.
