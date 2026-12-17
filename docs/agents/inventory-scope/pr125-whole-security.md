# PR #125 (EV-RLS): whole-PR security and tenant-isolation seat

**Verdict: MERGE.** No HIGH and no MEDIUM finding. I found no way for one company to read or write another company's
outbox, delivery or inbox rows in the templates or the stores. Three LOW gaps in the static rule can wait for the
INV-0a brief or a fix-lane row. All three need a migration that a reviewer let through. Two of them are also caught by
the payroll start-up catalog check. None can be exploited today, because `RLS_EVENT_ADOPTERS` is empty.

**Scope.** I read the whole diff, `git diff origin/develop...origin/inv/ev-rls`, at head `bc654eb33`. I also read:
- the spec, `inv-0-define.md` §3.0b, and the report, `ev-rls-report.md`;
- `TenantTransactionBinder.kt`, `tenant-rls-functions.sql`, `RlsPolicyCheck.kt` and `risk-check.sh`;
- the payroll migrations V35, V13 and V28, and the payroll Kotlin migrations V14 and V45.

I formed my view first and read the slice seat (`pr125-review-security.md`) afterwards. I ran no Gradle and checked
nothing out. Unless a path is given, the paths below are on the branch, and `Arch` is
`architecture-tests/.../TenantRlsArchitectureTest.kt`.

## Threat by threat: what holds

1. **No cross-company read or write in the templates or the stores.**
   - Every company policy compares `company_id` with `neoerp_required_company()` or `neoerp_current_company()`
     (`domain-events-producer-rls.sql:90-93`, `:115-116`; `domain-events-consumer-rls.sql:63-64`).
   - The binder allows one bind per transaction (`TenantTransactionBinder.kt:198`). The permissive policies therefore
     never add up to "my company plus a job".
   - A company bind has none of these: a SELECT, UPDATE or DELETE policy on deliveries; an UPDATE or DELETE policy on the
     outbox; any job policy.
   - The deliveries foreign key `(company_id, event_id)` stops a company from attaching a delivery to another
     company's event.
   - The registry tables carry no `company_id`, and the runtime role may only read them (`:133`).
   - `JdbcOutboxStore` refuses a write whose bind is not the event's company, before any SQL runs.
   - In `JdbcInboxStore`, the inbox job only lists company ids or counts. Every row is then read and changed under its
     own company's bind (receive, claim, mark, purge and requeue). Requeue refuses an event id that belongs to two
     companies.
2. **The system-job policies are exact, and unbound means zero rows.**
   - Each job policy is an equality with one literal, `'<service>-events-…'`.
   - `neoerp_system_job()` and `neoerp_current_company()` turn `''` into NULL (`tenant-rls-functions.sql:30-40`).
     Unbound, a platform bind, or a leftover `''` from an earlier transaction all compare NULL, so they match no row.
   - The required-company INSERT raises an error when no company is bound.
   - The inbox job cannot UPDATE or DELETE: those go through `company_isolation`, which is NULL under a job.
   - The service name is checked by a regex, and an empty name fails at start-up.
   - `RlsTemplateParityTest` pins the deparsed `pg_policies` exactly.
3. **The retention DELETE cannot remove an event with an open delivery.**
   - `events_retention_delete` (`producer-rls.sql:105-109`) needs both the job and `NOT EXISTS` an open delivery.
     Under the same job, the `NOT EXISTS` reads deliveries through `events_retention_select` (`:122-123`), which the
     shape rule requires.
   - `theRetentionPolicyKeepsAnEventWithAnOpenDeliveryEvenForARawDelete` proves it.
   - The lock policy is `WITH CHECK (false)`, and the only UPDATE grant is on the column `created_at`.
   - Deliveries have no DELETE grant; they go by FK cascade. One limit, about timing: see INFO-2.
4. **The arch rules block later weakenings of `domain_event_*` tables.**
   - The catch-all (`Arch:434-439`) flags any statement outside the pinned copy that names a `domain_event_*` table.
     The only exception is registry rows (`INSERT`, `UPDATE` or `DELETE` on `domain_event_consumers` or
     `domain_event_subscriptions`).
   - Because the catch-all matches the table name itself, it also catches these: `ALTER`/`DROP POLICY`; a new
     `CREATE POLICY … FOR ALL`; `OWNER TO`; `RENAME`; `TRUNCATE`; `GRANT`; `CREATE UNLOGGED TABLE`; a
     `SECURITY DEFINER` function whose body names the table; block or trailing comments between keywords; any case;
     quoted names (dequoted at `:612-613`).
   - Dynamic SQL is flagged by `EXECUTE` (`:450-452`).
   - A schema-wide grant other than SELECT fails (`:441-448`).
   - At run time, `SET ROLE`, owner membership and `SECURITY DEFINER` functions are refused by
     `DatabaseRoleCheck` and `RlsPolicyCheck` (`RlsPolicyCheck.kt:59`, `:130-131`).
   - The rename keeps every old hr/payroll rule. `CREATE_TABLE` now also sees unqualified names and names with digits,
     so the rule is stricter than before.
5. **The payroll exception is narrow and dated.** It is one entry: `V35__payroll_org_events.sql`, table
   `payroll.org_event_inbox`, `since = 2026-12-17`. It names the one rule it exempts and re-checks six shape regexes on
   every run. It goes stale when the table is dropped. The wall rule and the `WEAKENING` regexes still apply to the
   table.
6. **The risk-check and `KNOWN_FILES` are not weakened.**
   - The diff leaves these untouched: `scripts/risk-check.sh`, `risk-check-test.sh`, `KNOWN_FILES` and `risk-paths`.
   - `:architecture-tests` always runs.
   - The floor row is renamed in place (`verify-test-floor.txt:80`), three rows are added, and `min_tests` is
     unchanged.
   - The D-14 tripwire now also fails if the scan finds nothing, so it cannot pass vacuously.

## Findings

### LOW-1: A later migration can redefine a flag function and open every job policy without naming an event table

- **Where:**
  - The flag functions: `shared/tenant-security/src/main/resources/db/template/tenant-rls-functions.sql:36-40`
    (`neoerp_system_job`) and `:13-35`.
  - The statement rule `Arch:419-455`: it reads only statements that name `domain_event_*` or `*inbox*`.
  - `RlsPolicyCheck.kt:130-131`: it checks the functions for `SECURITY DEFINER`, never their bodies.
- **Scenario:** an inventory migration, V5 say, runs
  `CREATE OR REPLACE FUNCTION inventory.neoerp_system_job() RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'inventory-events-feed' $$;`.
  The function keeps its OID, so every policy that calls it now matches for every transaction. A company-bound request
  can then read every company's outbox payloads.
  - No static rule fails, because the statement names no event table.
  - No start-up check fails: the function is still `SECURITY INVOKER`, and the policy text is unchanged.
  - The same swap of `neoerp_current_company()` would open every hr and payroll table today, so this is older than the
    PR. The PR's stated guarantee, though, is "no statement … weakens an event table", and this statement does.
- **Fix:**
  - Add a static rule: `CREATE OR REPLACE FUNCTION`, `ALTER FUNCTION` or `DROP FUNCTION` on a
    `neoerp_(required_company|current_company|system_job|platform_access|migration)` function fails in an RLS
    migration, except in the file that holds the unchanged copy of `tenant-rls-functions.sql`.
  - Better still, also have `RlsPolicyCheck` compare `pg_get_functiondef` of the five functions with the template.
  - Owner: INV-0a brief or a fix-lane row.

### LOW-2: Kotlin (Java-API) Flyway migrations are not read by any statement rule

- **Where:**
  - `Arch:706-710`, where `V2_MIGRATIONS` covers `src/main/resources/db/migration`, and `:266`, where the callbacks
    are read. Only `.sql` files are read.
  - Payroll already ships Kotlin migrations: `services/payroll-service/src/main/kotlin/db/migration/V14__…kt` and
    `V45__payroll_pack_pk_2026_2.kt`, both `BaseJavaMigration`.
- **Scenario:** a `V50__x.kt` runs
  `context.connection.createStatement().execute("ALTER TABLE payroll.domain_event_outbox NO FORCE ROW LEVEL SECURITY")`.
  - The arch test passes.
  - The payroll start-up check would refuse it, because the table is unforced.
  - Inventory has no catalog check until INV-0a ships `InventoryRuntimeRoleCheck`.
- **Fix:**
  - Scan `src/main/kotlin/db/migration/**` too. Its text must never name `domain_event_`, `ROW LEVEL SECURITY`,
    `POLICY` or the flag functions; the sources are string literals, so the same regexes apply.
  - Or list each Kotlin migration as a reviewed exception, as `DYNAMIC_SQL_EXCEPTIONS` does.

### LOW-3: For an inbox not named `domain_event_*` (payroll's `org_event_inbox`), only the four `WEAKENING` regexes apply, and they can be dodged

- **Where:** `Arch:457-460` (`isEventTable` includes `*inbox*`), `:801-809` (`WEAKENING`), `:612-613`
  (`stripComments` drops whole-line `--` comments only), and `:434-439` (the catch-all matches `domain_event_*` only).
- **Scenario:** a later payroll migration contains any of these:
  - `ALTER TABLE payroll.org_event_inbox /* x */ NO FORCE ROW LEVEL SECURITY;`
  - the same statement with a trailing `-- x` before `NO FORCE`;
  - `CREATE POLICY wide ON payroll.org_event_inbox FOR SELECT TO neoerp_payroll_app USING (true);`
  - `GRANT … ON payroll.org_event_inbox …` or `ALTER TABLE payroll.org_event_inbox OWNER TO …`.

  Every static rule passes. The payroll start-up catalog check (exact policies, FORCE, membership) would still refuse
  each of them, so this is defence in depth only.
- **Fix:**
  - Strip `/* … */` and trailing `--` comments in `stripComments`.
  - Apply the catch-all to `isEventTable` names as well, so any later statement naming an inbox table fails.
  - A side effect of the catch-all: payroll's "moves when it next changes its consumer" becomes a rule (see INFO-5).

### INFO

- **INFO-1: The regexes are a tripwire, not a security boundary.**
  - Unicode-escaped identifiers defeat every pattern: `payroll.U&"domain\005fevent_outbox"`.
  - The real boundary is the start-up catalog check: exact policies, FORCE, grants, `SECURITY DEFINER` and
    membership.
  - INV-0a's `InventoryRuntimeRoleCheck` must list the five event tables with their exact policy conditions. It can
    reuse the strings in `RlsTemplateParityTest.kt:120-123`, ideally exposed from `RlsEventTemplates`. The slice seat
    raised the same point as M-1(e) and I-3. Please confirm it is in the INV-0a brief.
- **INFO-2: Retention vs replay. The DELETE policy's guarantee holds for the statement, not under concurrency.**
  - The two windows are computed on different clocks:
    - replay's `notBefore` uses the app clock (`Operations.kt:109`);
    - retention uses the database's `clock_timestamp()` (`JdbcFeedStore.kt:162`, `:168`).
  - Replay locks only deliveries (`:227`), and the policy's `NOT EXISTS` reads the DELETE statement's snapshot.
  - The race: the app clock trails the database clock, and a replay commits during a retention run, at the 90-day
    edge. Retention can then cascade-delete a delivery that the replay just reset to PENDING.
  - This is older than the PR (plain mode has the same race), and the window is the clock skew. A fix, if wanted:
    compute `notBefore` in SQL, or keep a margin of about a day.
  - Either way, the comment at `producer-rls.sql:103-104` should say "at the statement's snapshot".
- **INFO-3: `DYNAMIC_SQL_EXCEPTIONS` match by file name and `EXECUTE` count, ignoring the folder** (`Arch:451`). An hr
  file with the same name and count would be exempt. Compare `dir` as well.
- **INFO-4: The shape rule's policy check is loose** (`Arch:549-556` uses `containsMatchIn`). For example,
  `= 'x-events-feed' OR true` passes the shape. The adopter pin (`rendered() in text`) and the catch-all close this, so
  keep them as the guard and never relax the pin.
- **INFO-5: The payroll exception has no rule that enforces "moves when it next changes its consumer".** A later
  `ALTER TABLE payroll.org_event_inbox ADD COLUMN …` passes today. LOW-3's catch-all would make that change fail.
- **INFO-6: Older than the PR, outside the event tables.**
  - `CREATE_TABLE` misses `CREATE UNLOGGED TABLE` and `PARTITION OF` for ordinary company tables; the start-up check
    catches unwalled company tables.
  - `WEAKENING` guards event tables only; hr and payroll company tables rely on the catalog check.
- **INFO-7: No runtime negative tests for some job crossings:** the feed job deleting from the outbox, the inbox job
  reading the outbox, and another service's job name. The exact `pg_policies` pin covers these structurally.

## Known and accepted (not re-raised)

- `service-db-roles.sql` grants INSERT on every table, the registry included. INV-0a must narrow it or fail start-up,
  per the workspace `docs/backlog.md` row.
- The R4 savepoint narrowing is open, as stated in `tenant-binder.md`.
