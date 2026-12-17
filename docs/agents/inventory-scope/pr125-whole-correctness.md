# PR #125 (EV-RLS): whole-PR correctness seat

**Verdict: FIX.** One MEDIUM: the RLS templates do not take back the runtime role's default privileges, so in a real
service the registry tables are not SELECT-only. Its test fixture hides this. The fix is small, and it is due now:
INV-0a's copy freezes the template once it is applied. The rest holds; there are three LOWs and three INFOs.

Reviewed `git diff origin/develop...origin/inv/ev-rls` at head `bc654eb33` (red `3683c0864`, green `a21e1006f`; fix
round red `2e99a61dd`, green `baeb99a82`) against `inv-0-define.md` §3.0b, `ev-rls-report.md` (with the "Fix round"
section) and both slice seats. This was a read-only review with no Gradle; I traced the code and used `git grep` on the
branch.

## Focus checks

| Focus | Result |
|---|---|
| Plain mode byte-for-byte | **Holds.** The plain templates and `TemplateSql` are not in the diff. Every store path checks `rls == null` first and makes the old call with the old SQL (`claim`, `purge`, `requeue`, `receiveAll(receiveSql…)`, `leaseUnbound`; the `feedJob`/`retentionJob`/`inboxJob`/`ofEvent` wrappers return `work()`). The `outsideATransaction` checks sit after the plain return. `ConsumerPoller`: one group `(null, leased)` with no bind and the same calls in the same order. The total-failure path still gives `PollResult(leased, 0, false, inboxFailed=true)`, and the ack still comes after the store. `rlsOf` returns null when the setting is off, and the binder is `binder.getIfAvailable()` as before. |
| "Later migration weakens the walls" | **Holds for `domain_event_*` in `.sql` files.** `laterStatementProblems` (`TenantRlsArchitectureTest.kt:419-455`) catches `ALTER POLICY`, `DROP POLICY [IF EXISTS]`, `NO FORCE` and `DISABLE` (with `IF EXISTS`/`ONLY` and quoted names). It also catches any other statement naming `domain_event_*` outside the pinned copy, including statements in the copy's own file; registry-row DML is excepted, but only when it names nothing but registry tables. Schema-wide grants beyond SELECT are caught (`ON ALL TABLES IN SCHEMA`, `ALTER DEFAULT PRIVILEGES … ON TABLES`), and so is `EXECUTE` dynamic SQL, with stale-checked exceptions. It runs over every V file from the first v2 version on, and over the non-V files (callbacks, `R__`). Gaps: Kotlin migrations (LOW-1) and non-`domain_event_` inbox tables (LOW-2). |
| No false failures on hr and payroll | **Holds** (grep on the branch). There is no non-comment `ON ALL TABLES` or `DEFAULT PRIVILEGES`. `EXECUTE` appears only in payroll V13 (4) and V28 (4), matching `DYNAMIC_SQL_EXCEPTIONS`; the hits in hr V11:31 and payroll V7:31 are full-line comments and get stripped. The only `DROP POLICY` statements are hr V24:11 (`security_step_up_challenges`) and payroll V9:75 (`idempotency_keys`), and neither is an event table. The later statements on `payroll.org_event_inbox` (V36 `ADD COLUMN`/index/grants; V37 a `RESTRICTIVE` policy; the `afterMigrate` grants) do not weaken anything. The V13 and V28 reasons are accurate: V13:481-485 revokes, then grants SELECT; V28:326-330 adds ENABLE, FORCE and two policies. |
| Retention `NOT EXISTS` | **Correct.** The policy subquery reads deliveries under `events_retention_select` (deliveries policies do not reference the outbox, so there is no recursion). The cascade runs as the owner. The policy agrees with `purgeDelivered`'s filter. The plain template and the plain SQL are untouched. It is proven by `theRetentionPolicyKeepsAnEventWithAnOpenDeliveryEvenForARawDelete`, pinned deparsed in `RlsTemplateParityTest`, and its scope is required by the shape rule (`RETENTION_DATA_SCOPE`). |
| New index | **Matches.** `ix_domain_event_inbox_pending (next_attempt_at, company_id) WHERE status='PENDING'` serves `WHERE status='PENDING' AND next_attempt_at <= :now GROUP BY company_id` (`JdbcInboxStore.kt` claimDue). It allows a range scan or an index-only scan. The quals are leakproof (`texteq`, `timestamptz_le`), so RLS does not block them. |
| Open-transaction check | **Correct.** `isActualTransactionActive()` is checked before any statement in RLS `claimDue`/`purgeDone`, matching `ConsumerPoller.pollOnce`. Requeue uses `REQUIRES_NEW` for the lookup and needs no check. The test proves nothing was claimed. |
| `tenant-binder.md` | **Complete and consistent** with the code: the bind-caller rows match `SYSTEM_JOB_BINDERS` and the company list in `TenantBindingArchitectureTest`; `:93-95` says plain mode; `:101` says the R4 savepoint narrowing is still open; the `:249` row is renamed. One wording overstatement is covered under LOW-1. |

**Slice findings.** Every one of them is fixed or carried:
- correctness LOW-1 to LOW-6: fixed;
- security M-1 (a)–(d): fixed, and (e) is backlog (a);
- security LOW-1 and LOW-2: fixed;
- the INFOs: carried in the report.

The security seat suggested a variant of M-1(b): apply the weakening ban to every table, not only event tables. The builder chose event tables only. That is acceptable (INFO-3).

## Findings

### MEDIUM-1: the RLS templates leave the role script's default privileges in place, so the registry is not SELECT-only in a real service

- **Where:**
  - `shared/domain-events/src/main/resources/db/template/domain-events-producer-rls.sql:127-128` and `domain-events-consumer-rls.sql:71`: `REVOKE ALL … FROM PUBLIC` only.
  - The fixture `shared/domain-events/src/test/kotlin/com/neovatus/events/RlsEventsDatabase.kt:51-52` sets no default privileges.
- **Why:**
  - `shared/tenant-security/src/main/resources/db/roles/service-db-roles.sql:89` runs `ALTER DEFAULT PRIVILEGES FOR ROLE <owner> IN SCHEMA <s> GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO <app>`.
  - Flyway creates the template's tables as that owner, so the app role gets full DML on all five tables at `CREATE TABLE`. The template's REVOKE is from PUBLIC only, and its GRANTs add on top.
  - Result: the runtime role can INSERT and UPDATE `domain_event_consumers` and `domain_event_subscriptions` (no RLS). It could, for example, re-point a consumer's `client_id` and subscribe it to every type, which is a path to every company's feed.
  - It also gets table-wide UPDATE on the outbox, deliveries and inbox, which makes the column grants moot.
  - This breaks §3.0b ("the runtime role gets `SELECT` only") and `domain-events.md:254`. hr V11:205-206 shows the convention this misses: `REVOKE ALL … FROM PUBLIC` and `FROM neoerp_hr_app`, "whatever default privileges the role script left".
  - `theRuntimeRoleOnlyReadsTheRegistryAndNothingIsGrantedToPublic` passes only because the fixture does not model the role script.
- **Backlog (a) covers only part of this.** It covers the role script's re-run `GRANT … ON ALL TABLES`. It does not cover default privileges at first migrate. Also, the new statement rule now forbids the hr/payroll remedy of re-asserting grants in `afterMigrate`, because any `domain_event_*` statement outside the copy fails.
- **Fix:**
  - (1) Add `REVOKE ALL ON <the tables> FROM __APP_ROLE__;` after the PUBLIC revoke in both templates.
  - (2) Red first: in `RlsEventsDatabase`, before rendering, run the role script's `ALTER DEFAULT PRIVILEGES FOR ROLE $OWNER IN SCHEMA $schema GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO $APP`. The registry-grant test then fails on today's template.
  - (3) Re-sync the two blocks in `domain-events.md`.
  - (4) Either let the rule accept an exact rendered grants fragment in a callback (stripped like the copy), or add to backlog (a) that the `afterMigrate` route is closed by the rule, so INV-0a must narrow the role script.

### LOW-1: "every migration" excludes Kotlin Flyway migrations and the shared callback location

- **Where:**
  - `TenantRlsArchitectureTest.kt:250`, `:266`, `:268`: only `.sql` files in `db/migration` are read.
  - Payroll has `services/payroll-service/src/main/kotlin/db/migration/V14__…kt` and `V45__…kt` (`BaseJavaMigration`, JDBC through `PayrollPackLoader`).
  - `spring.flyway.locations` also includes `classpath:db/rls-callback` (`shared/tenant-security/.../afterMigrate__neoerp_history_guard.sql`, which has dynamic `EXECUTE`).
- **Problem:** a Kotlin migration in an adopter could run `ALTER POLICY` and pass the rule. Meanwhile `domain-events.md:245`, `tenant-binder.md:249` and the report (line 112) say "every migration and Flyway callback".
- **Fix:** scan `src/main/kotlin/db/migration/**` for the same patterns (or forbid `domain_event_` and `POLICY`/`ROW LEVEL SECURITY` text there). Alternatively, narrow the three texts to "SQL migrations and callbacks in `db/migration`".

### LOW-2: the weakening rule is weaker on inbox tables that are not `domain_event_*`

- **Where:** `TenantRlsArchitectureTest.kt:430-440`, `:457-460`.
- **Problem:** for `payroll.org_event_inbox` (the exception) or any `*inbox*` table, only the four exact WEAKENING shapes fail. These pass:
  - a later permissive `CREATE POLICY open ON payroll.org_event_inbox FOR SELECT USING (true)` (V37 already adds a later policy, a restrictive one);
  - a multi-action `ALTER TABLE payroll.org_event_inbox ADD COLUMN x int, DISABLE ROW LEVEL SECURITY`;
  - a `/* */` comment between keywords.
- **Backstop:** `PayrollRuntimeRoleTest` already refuses an extra or unforced policy.
- **Fix:** for event tables outside `domain_event_*`, fail on any later non-`AS RESTRICTIVE` `CREATE POLICY`, and on `DISABLE|NO FORCE ROW LEVEL SECURITY` anywhere in an `ALTER TABLE <event table>` statement. Strip block comments in `stripComments`.

### LOW-3: the statement splitter will fail legitimate adopter lines

- **Where:** `:429` (`split(';')` after whitespace normalisation) and `REGISTRY_ROWS` `^` anchor (`:812-813`); `stripComments` drops only full-line comments (`:612-613`).
- **Problem:** `INSERT … ;  -- register stock` followed by `INSERT INTO inv.domain_event_subscriptions …` makes the second statement start with `-- register stock INSERT…`. The anchor then fails and the rule reports "a domain_event_* statement outside the pinned template copy". A `;` inside a string literal has the same effect. Nothing hits this today because there is no adopter; INV-0a would.
- **Fix:** strip `--` comments to the end of the line (outside quotes) before splitting, and add an allowed sample with a trailing comment.

### INFO

- **INFO-1:** The RLS inbox-retention lookup (`SELECT DISTINCT company_id … status='DONE' AND last_seen_at < :cutoff LIMIT`) can only use the company-first `ix_domain_event_inbox_last_seen`. In the worst case it scans every DONE entry. A `(last_seen_at, company_id) WHERE status='DONE'` index would mirror the new pending index. Retention runs rarely, so this is optional, but it is cheapest before INV-0a copies the template.
- **INFO-2:** `DYNAMIC_SQL_EXCEPTIONS` matches on file name only (`:451`). Add the directory to the match when inventory joins `V2_MIGRATIONS`.
- **INFO-3:** A later `DROP POLICY` or `DISABLE` on an ordinary company table is still out of the static rule (hr V24:11 and payroll V9:75 do it legitimately). The hr and payroll runtime catalog tests cover it. INV-0a's catalog test must do the same for inventory.
