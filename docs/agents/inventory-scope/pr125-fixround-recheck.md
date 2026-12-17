# PR #125 (EV-RLS): whole-PR fix-round re-check (correctness and security)

**Verdict: MERGE.** Every finding from the two whole-PR seats is fixed: correctness MEDIUM-1 and LOW-1 to LOW-3, and
security LOW-1 to LOW-3. The red evidence holds up. Plain mode is untouched. I found no HIGH and no MEDIUM. There is one
LOW, a dodge of the new inbox-policy check that would take deliberate effort. It can go to a fix-lane row or the INV-0a
brief and does not block the merge.

**Scope.** Read only, no Gradle, fetched first. I read `git diff bc654eb33 origin/inv/ev-rls`:
- `c8f941a20` red;
- `82b05e965` green;
- `6efc49ad2` the split into one test per fixture;
- `975fc2eb4` and `5ce37be7a` the report.

I checked the result against both whole-PR seat files and the "Whole-PR fix round" and "Fixture-by-fixture red proof"
sections of `docs/agents/inventory/ev-rls-report.md`. `Arch` below is
`architecture-tests/src/test/kotlin/com/neovatus/architecture/TenantRlsArchitectureTest.kt` on `origin/inv/ev-rls`.

## 1. Is each finding fixed?

| Finding | Result |
|---|---|
| corr MEDIUM-1: the registry is not SELECT-only | **Fixed.** `domain-events-producer-rls.sql:130-132` revokes everything from `PUBLIC, __APP_ROLE__` on all four tables and on `domain_event_outbox_seq_seq`, then grants exactly `:133-139`. `domain-events-consumer-rls.sql:72` does the same for the inbox. The outbox `seq` is the only serial or identity column in either template, so no registry sequence is left. The fixture `RlsEventsDatabase.kt:53-57` now runs both of the role script's `ALTER DEFAULT PRIVILEGES` lines (`service-db-roles.sql:89-90`). `theRuntimeRoleOnlyReadsTheRegistryAndNothingIsGrantedToPublic` pins every grantee except the owner, via `role_table_grants`, so PUBLIC and a leftover table-level UPDATE would both show. The column check would also catch the UPDATE. `theOutboxSequenceIsUsageOnly` is new. Both `domain-events.md` blocks are re-synced, and a "Grants" bullet is added. Item (4), the closed `afterMigrate` route, is in the report and in workspace `docs/backlog.md:1261` row (a), so INV-0a must narrow the role script or refuse start-up. |
| sec LOW-1: a flag function can be redefined | **Fixed.** `FLAG_FUNCTION` (`Arch:1055`) catches `CREATE OR REPLACE`, `ALTER` and `DROP [IF EXISTS] FUNCTION` on the five functions, with or without a schema, and is checked first in the `when` (`Arch:589-592`). The template, hr V11 and payroll V7 use plain `CREATE FUNCTION` (Postgres refuses that for an existing function), so they pass. The owner is `NOCREATEROLE` (`service-db-roles.sql:41,43`), so a role-level `SET neoerp.*` default is not a way around this either. |
| corr LOW-1 / sec LOW-2: Kotlin migrations and `db/rls-callback` | **Fixed.** `rlsServiceFiles()` (`Arch:540-545`) reads three groups of files. The first is the V files from the first v2 version on, plus the non-V `.sql` callbacks. The second is `src/main/kotlin/db/migration/*.kt`, found from the same folder list, so inventory joins it automatically. The third is `RLS_CALLBACK_DIR`. A `.kt` file that names `domain_event_`, `POLICY`, `ROW LEVEL SECURITY` or a flag function fails unless it is listed (`Arch:578-586`, `KOTLIN_TOUCHES`). The list is empty today: payroll V14 and V45 name none of these, which I confirmed with grep. Both payroll services' `spring.flyway.locations` are exactly `db/migration,db/rls-callback`, and every hr/payroll migration is flat in that folder, so nothing else is unread. |
| corr LOW-2 / sec LOW-3: other inbox tables | **Fixed for every shape the seats named.** `NO FORCE` and `DISABLE` now match anywhere in an `ALTER TABLE` of an event table (`[^;]*?`). Both comment forms are stripped. A later `CREATE POLICY` on an inbox outside `domain_event_*` fails when it is not `AS RESTRICTIVE` and not in the creating file (`Arch:596-600`). Payroll V37's restrictive policy passes. The builder did not take the security seat's wider option, failing every later statement that names the inbox. So `GRANT` and `OWNER TO` on `payroll.org_event_inbox` are still static-free. That is acceptable: a GRANT cannot get past FORCE plus the policies, and the payroll start-up catalog check is the backstop (INFO-2). |
| corr LOW-3: trailing comments | **Fixed.** `stripComments` (`Arch:785-818`) drops `--` to the end of the line and `/* */`, both outside `'…'` and `"…"`. `statements()` (`Arch:821-835`) splits on `;` outside `'…'`. The allowed sample has a trailing comment and a `;` inside a string, and its red message is exactly the old false failure. |

The seats' INFO items that were taken are done: sec INFO-2 (the "statement's snapshot" wording) and sec INFO-3 /
corr INFO-2 (a dynamic-SQL exception now matches on `File(dir, file).path`, `Arch:624`).

## 2. Is the red evidence believable?

Yes. There are two red proofs, each in a detached worktree at its red commit with the rule code untouched:
- Proof 2 at `c8f941a20`: 44 tests, 13 failed. The count matches. Block 2 has 12 tests; 11 of them fail, because the
  restrictive-policy allowed sample passes. The other 2 failures are the two parity tests.
- Each failure message makes sense for the old rule:
  - an empty list where a problem was expected;
  - "…kt is not read" and "…history_guard.sql is not read";
  - registry `DELETE,INSERT,SELECT…` and sequence `true false true`, once the default privileges are in.
- The allowed samples passed in red: `theFixtureCopyAloneAndRegistryRowsPass` and
  `aLaterRestrictiveInboxPolicyStaysAllowed`.
- One weaker red: `aKotlinMigrationNamingPolicySqlFails` failed in red only on its message. The old code read the
  fixture `.kt` as SQL, and `WEAKENING` caught it. The real proof that Kotlin files were skipped is
  `theStatementRuleReadsTheKotlinMigrations`, and it was red. Together the two are enough.
- Proof 1 (the first fix round, split per fixture, 15 failed) also makes sense. The flow tests failed on the old bind
  mix, before any up-front check existed.
- The first combined red stopped at its first check. The report says so openly, and the split fixes it.

## 3. New holes, false failures on hr/payroll, dynamic-SQL exceptions

- **hr/payroll:**
  - The whole-service statement test runs over the real files and expects an empty list. It is green in the
    builder's run: 307/0 after the split and 373/0 at `82b05e965`.
  - I ran no Gradle. By grep, no hr/payroll file has `CREATE OR REPLACE`, `ALTER` or `DROP FUNCTION` of a flag
    function.
  - The history guard's quotes are balanced, so comment stripping and splitting stay aligned.
- **Dynamic-SQL exceptions** (`Arch:1079-1097`) are narrow and dated:
  - payroll V13 (4 `EXECUTE`) and V28 (4), as before;
  - the new entry: the shared history guard, 1 `EXECUTE`, `since = 2026-12-17`. Its reason is accurate: it only
    revokes INSERT, UPDATE, DELETE and TRUNCATE on `flyway_schema_history`.
  - Each entry is matched on folder, file and count, and goes stale on a count change.
- **New holes:** one LOW and some INFOs, below. None of them is reachable without a migration that a reviewer let
  through, and the start-up catalog checks back each one.

## 4. Plain mode

**Unchanged.** The diff touches no plain template, `TemplateSql`, store or poller. The only changes outside tests and
docs are the two RLS templates.

## Findings

### LOW-1: the new inbox-policy check reads `AS RESTRICTIVE` anywhere in the statement, and needs a bare-word policy name

- **Where:** `Arch:599` (`RESTRICTIVE.containsMatchIn(statement)`) and `Arch:1063-1064` (`INBOX_POLICY` uses `\w+`
  for the policy name).
- **Problem:** two later permissive policies on `payroll.org_event_inbox` still pass the static rule:
  - one whose expression holds the words `AS RESTRICTIVE`, for example
    `CREATE POLICY wide ON payroll.org_event_inbox USING (status <> 'AS RESTRICTIVE')`;
  - one with a quoted name that is not a plain identifier, for example `"wide-open"`, which
    `QUOTED_IDENTIFIER` does not dequote.

  These need deliberate obfuscation. `PayrollRuntimeRoleTest` and the start-up check still refuse an extra policy.
- **Fix:** anchor the check to the syntax position, `ON <table>\s+AS\s+RESTRICTIVE\b`. In Postgres, `AS` follows the
  table name directly. Accept a quoted name too, as `(?:\w+|"[^"]+")`. Add one bad sample for each. A fix-lane row or
  the INV-0a brief is fine.

### INFO

- **INFO-1: the Kotlin check reads only the migration file.** A `.kt` migration that calls a helper class keeps the
  helper's SQL out of the scan; payroll V14 and V45 already call `PayrollPackLoader`. Splitting a keyword across
  string pieces also evades the check. This is a tripwire, as the security seat's INFO-1 says. INV-0a's
  `InventoryRuntimeRoleCheck` remains the boundary.
- **INFO-2: sec LOW-3's wider option was not taken.** `GRANT` and `OWNER TO` on `payroll.org_event_inbox` pass the
  static rule. The payroll catalog check covers exact policies, FORCE and membership. Its INFO-5 also stays open: "it
  moves when it next changes its consumer" is not enforced.
- **INFO-3: `KOTLIN_MIGRATION_EXCEPTIONS` has no staleness check.** `DYNAMIC_SQL_EXCEPTIONS` has one (the
  `EXECUTE` count). Add a content pin, such as a hash or a match count, when the first entry is added.
- **INFO-4: `FLAG_FUNCTION` does not allow whitespace around the schema dot.** Postgres accepts
  `payroll . neoerp_system_job`. The security seat's "better still" step, comparing `pg_get_functiondef` of the five
  functions with the template in `RlsPolicyCheck`, is not done. It would close this and any other spelling, and it
  belongs with INV-0a.
- **INFO-5: `statements()` and `stripComments` do not understand `E'…\'…'` or dollar-quoted text that holds a single
  `'`.** Either one shifts quote tracking. When it does, statements merge, which only makes the rule stricter, except
  for LOW-1's `RESTRICTIVE` scan. Real comments are then left in the text, which is also stricter. No current file is
  affected (green).
