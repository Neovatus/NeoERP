# PR #125 (EV-RLS): correctness seat review

**Verdict: MERGE.** There are no HIGH or MEDIUM findings. The six LOWs below can be carried into the INV-0a brief or a fix-lane row.

Reviewed `git diff origin/develop...origin/inv/ev-rls` (red `3683c0864`, green `a21e1006f`, report `33c03bb3f`)
against `docs/agents/inventory/inv-0-define.md` §3.0b, R1 to R3, and `docs/agents/inventory/ev-rls-report.md`.
This was a read-only review. I ran no Gradle. Behaviour was traced through the code and against Postgres RLS semantics.

## 1. Plain mode is byte-for-byte unchanged: holds

- `JdbcFeedStore`, `JdbcOutboxStore`, `JdbcInboxStore`: no plain SQL string changed. The new `feedJob`, `retentionJob`, `inboxJob`, `ofEvent` and `inCompany` wrappers return `work()` when `rls == null`. The lease body moved verbatim into `leaseUnbound`. `rlsReceiveSql` is a separate string, used only in RLS mode.
- `ConsumerPoller`: with `receivesPerCompany == false` there is one group `(null, leased)`. `storeGroup` makes the same calls in the same order and does not bind. The total-failure path `Stored(0, [], true)` still produces `PollResult(leased.size, 0, false, inboxFailed=true)`. The ack runs after the single group, as before.
- Auto-configuration: `rlsOf` returns null when the flag is off and never touches the binder. The writer and processor still get `binder.getIfAvailable()`. The new `InboxStore` members have defaults.
- Accounts and org: neither builds the stores directly (`git grep` finds only the auto-configuration). Org's `bounded-delivery-retries=true` (`services/org-service/.../application.properties:73`) is a plain-mode setting, so it is untouched.

## 2. The seven corrected Define facts, checked against the code

| # | Fact | At the code | Fix right? |
|---|---|---|---|
| 2 | The outbox needs a SELECT policy for `INSERT … RETURNING` | True. `JdbcOutboxStore` `insertSql` is `ev AS (INSERT … RETURNING id, company_id, occurred_at)`, and Postgres checks RETURNING rows against SELECT USING. | Yes. `company_read` uses `neoerp_current_company()` (own company only) and is pinned in `RlsTemplateParityTest:123`. |
| 3 | Retention needs the SELECT, lock and UPDATE grants | True. `purgeDelivered` uses `FOR UPDATE SKIP LOCKED` on `e` (needs the UPDATE privilege and an UPDATE USING policy). `DELETE … USING old WHERE` needs SELECT. `NOT EXISTS` on deliveries needs SELECT, or it sees no rows and deletes undelivered events. | Yes. `WITH CHECK (false)` refuses every real change (`RlsTemplateParityTest:180-186`). The open-delivery case is covered (`RlsEventFlowTest:104-118`). |
| 4 | Deliveries need no DELETE policy | True. RI cascade actions run as the owner with `SECURITY_NOFORCE_RLS`. The FK is `(company_id, event_id)`. | Yes. This is stricter than the spec's "DELETE only under retention". The cascade is proven at `RlsEventFlowTest:117`. |
| 5 | The inbox job reaches metrics, retention and requeue lookups | True (`JdbcInboxStore:132-142`, `:225`, `:246-254`, `:287-296`). | Yes. As in V35, the policy cannot limit columns: "ids and counts only" is enforced by the code, not the DB (INFO). |
| 6 | D-14: a system-job bind conflicts with §3.0b | True. The job policy is SELECT-only, so a job bind could not insert. | Yes. The company bind comes first in both poller transactions, before the savepoint. `aPoisonFirstRowDoesNotStopTheGoodSecondRow` would fail on a lazy bind (a set_config made after the savepoint is rolled back with it; the marker stays). |
| 7 | RLS plus bounded retries is refused | True. The RLS deliveries CHECK has no `PARKED`, so `parkExhausted` would fail at runtime. | Yes. Failing fast at construction (`JdbcFeedStore:40`) is correct, but see INFO-2. |
| 8 | The added `*event_inbox` rule | It gives R2's exception a real rule to exempt. | Yes, but it is narrow (LOW-4). |

## 3. Architecture test

- **The rename keeps history.** The red commit is a pure `git mv` plus 68 lines, detected as a rename. `git log --follow TenantRlsArchitectureTest.kt` reaches `da49ccdd4` (H0-B7).
- **R1 holds.** `scripts/verify-test-floor.txt:80` was renamed, not dropped, and three new floor rows were added. `tenant-binder.md:247` was renamed ("was `HrPayrollRlsArchitectureTest`"). No live reference to the old name is left; the one in frozen `V13` is a comment.
- **R2 holds.** `EVENT_TABLE_EXCEPTIONS` (`TenantRlsArchitectureTest:580-603`) is structured: table, the rule it exempts, `since = 2026-12-17`, the reason, and six shape regexes that are re-checked on every run. `aStaleEventTableExceptionFailsTheRule` mutates FORCE and the key. V35 is untouched.
- **`CREATE_TABLE` now matches unqualified names.** Unqualified tables fail. The real-migration scan is non-vacuous (size > 20, and V35 must be found).

## 4. R3: spelled out and implemented

The retry path is documented in `JdbcInboxStore`'s KDoc (`:297-308` in the diff), in `domain-events.md` "RLS variant" and in the consumer template header. It runs as follows:

1. `claimDue` lists the due company ids under the inbox job.
2. Each company's claim runs under its own bind, in its own transaction.
3. The processor binds the event's company. `markDone` re-binds the same company, which is a no-op.
4. A failed or parked row is marked under its company.

Tested in `RlsEventFlowTest:149-170`.

## 5. Template parity

`RlsTemplateParityTest` pins the template itself from the catalog: the columns match the plain templates, plus the exact keys, walls, `pg_policies` list, table grants and column grants. For adopter copies, `adopterProblems` requires any V2 migration that creates `schema.domain_event_*` to be listed in `RLS_EVENT_ADOPTERS` and to contain the rendered template. The pin is "contains", not "equals" (LOW-1).

## 6. Red tests and the INV-0a hook

- The arch fixtures went red on the old code for the right reason (V99 gave `[]`; the no-FORCE outbox gave one line).
- `RlsEventTablesTest` went red only because the template was missing, which is an honest red for a new template. Its four cases match the spec list, and they would fail on a template that is open (`USING (true)`) or not company-bound.
- The `RLS_EVENT_ADOPTERS` hook (`:529-534`) is clear: it names the list, the data class fields and the four companion lists.

## Findings

**LOW-1: the adopter pin is "contains", so a later weakening statement passes the static rules.**
- Where: `architecture-tests/.../TenantRlsArchitectureTest.kt:422` (`it.rendered() in text`) and `:382`. `holds` takes the first `CREATE POLICY` match.
- Scenario: INV-0a's V1 holds the rendered template followed by `DROP POLICY company_read …; CREATE POLICY company_read … USING (true);`. Alternatively, a later migration runs `ALTER POLICY events_feed_select … USING (true)` or `ALTER TABLE inventory.domain_event_outbox NO FORCE ROW LEVEL SECURITY`. All of these pass, because only creating files are scanned. The hr/payroll walls rule has the same limit, and their runtime-role catalog tests cover it.
- Fix: in an RLS migration, ban `ALTER POLICY`, `DROP POLICY`, `NO FORCE` and `DISABLE ROW LEVEL SECURITY` on `domain_event_*` (a text rule with a bad sample). In the INV-0a brief, require inventory's runtime-role check and catalog test to list the event-table policies.

**LOW-2: the static check on registry grants misses `GRANT … ON ALL TABLES IN SCHEMA`.**
- Where: `TenantRlsArchitectureTest:574`. The `(?!…ALL\b)` look-ahead skips it.
- Scenario: `GRANT INSERT ON ALL TABLES IN SCHEMA inventory TO neoerp_inventory_app` lets the runtime role add itself to `domain_event_consumers` or `domain_event_subscriptions`, which have no RLS.
- Fix: flag any `ON ALL TABLES IN SCHEMA <tenant schema>` grant other than SELECT in an RLS migration. The INV-0a runtime-role check should cover the registry grants too.

**LOW-3: the RLS inbox's due-company lookup cannot use the company-first index.**
- Where: `shared/domain-events/.../domain-events-consumer-rls.sql:49` and `JdbcInboxStore.kt:140-142`.
- Scenario: `WHERE status='PENDING' AND next_attempt_at <= :now GROUP BY company_id` runs under the job on every processor poll. Its only index is `(company_id, status, next_attempt_at)`, so it scans the whole inbox, including 90 days of DONE rows. The plain template has `(status, next_attempt_at)`. Large customers would pay for this on every poll.
- Fix (cheap now, before INV-0a freezes a copy): add `CREATE INDEX ix_domain_event_inbox_pending ON __SCHEMA__.domain_event_inbox (next_attempt_at) WHERE status = 'PENDING';` and re-pin the parity and docs blocks.

**LOW-4: the new event-inbox rule matches only names ending in `event_inbox`.**
- Where: `TenantRlsArchitectureTest:410`.
- Scenario: a hand-rolled `inventory.org_events_inbox` or `inventory.inbox_events` escapes the rule. The exception also never goes stale once payroll drops V35's table in a later migration, because V35 stays frozen.
- Fix: match any qualified table name that contains `inbox`; today only `payroll.org_event_inbox` matches. Optionally, fail the exception when a later payroll migration drops `payroll.org_event_inbox`.

**LOW-5: the RLS `claimDue` and `purgeDone` must run outside a transaction, and nothing says so up front.**
- Where: `JdbcInboxStore.kt:132`, `:246`; `InboxRetentionJob.runOnce` has no guard.
- Scenario: a service schedules inbox retention inside `@Transactional`. `inboxJob` binds the job and the first `inCompany` throws `TenantBindingException`. The failure is loud (not a leak), but the message is confusing.
- Fix: in RLS mode, `check(!isActualTransactionActive())` with a plain message in both methods, as `InboxProcessor.runOnce` does.

**LOW-6: `tenant-binder.md` is half-updated.**
- Where: `docs/modules/shared/tenant-binder.md:93` and `:100-103`.
- Scenario: line 93 still says the recovery transaction "carries no company bind", which is now plain mode only. Lines 100-103 still say "Until R4 … R4 … narrows the exception", while line 94 says EV-RLS settled R4. Readers cannot tell whether narrowing the savepoint exception is still owed.
- Fix: say "(plain mode)" at :93. State that the R4 narrowing remains open, or close it.

**INFO-1:** As in V35, the `events_inbox_select` policy lets the inbox job read whole rows, payload included. "Ids and counts only" is a code rule. A column-limited view or a `SECURITY DEFINER` function would make it a DB rule; this is optional.

**INFO-2:** Bounded retries cannot be used with RLS (fact 7), and org uses them. Add a backlog row for an RLS variant of the bounded-retries template, to be built before any RLS producer (INV-1, accounts G.1) needs it.

**INFO-3:** These carries are documented, but INV-1 and INV-0a should own them:
- A replay's audit record runs in the feed-job transaction.
- A requeue now binds the operator's transaction to the event's company, so the audit port runs under that bind.
- An RLS writer refuses any transaction that is not bound to the event's company, which rules out a multi-company system job emitting events.
- A mismatch between `rls.service` and the rendered `__SERVICE__` fails closed: events stall rather than leak. The adopter's runtime check could compare the two.
