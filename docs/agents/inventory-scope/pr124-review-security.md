# PR #124 PERSON-ID-SHARED: security and rights seat

**Verdict: MERGE**

Reviewed `git diff origin/develop...origin/inv/person-id-shared` at `73290a429` (merge base `202be6127`; develop has
moved only in docs since: `ADR-018`, `docs/api/inventory.md`). Spec: `docs/agents/inventory/inv-0-define.md` §3.0.
Report: `docs/agents/inventory/person-id-shared-report.md`. Read only, no Gradle.

## What I checked

| Threat | Result |
|---|---|
| Behaviour of the moved rule | `PersonIds.kt:15-16` (`personUuidOf`) is the body of the old `JournalApprovals.uuidOrNull` / `SubledgerApprovals.uuidOrNull` (develop `:552`, `:689`) with a `raw?.let`; `personIdOf` (`:22`) = `personUuidOf(raw)?.toString()`, equal to old `Journal.kt:71-72` for every input (both return the parsed UUID's text when it equals `raw.lowercase()`). No value changes on any read or approval path. |
| Duty separation (maker ≠ checker, self-approval, stand-in) | `JournalApprovals.kt:551` and `SubledgerApprovals.kt:688` still build `Identity(personUuidOf(it), it)` from the stored subject; the caller side (`JournalApprovals.kt:548` `Identity(caller.requireUserId(), caller.subject)`, `SubledgerApprovals.kt:324`) is untouched. `Identity.sameAs` (`shared/approval-model/.../ApprovalTypes.kt:191-192`) matches on id or exact subject; a null side never matches. Two different people cannot match: the canonical check (`toString() == raw.lowercase()`) means only case variants of one UUID map to one id, and a UUID's case carries no meaning. Kotlin `lowercase()` is locale-invariant; non-ASCII digits that `UUID.fromString` may accept fail the canonical check. |
| Upper case kept (decision) | Confirmed as the safe choice. Upper case → null would make an upper-case stored contributor id-less (`Identity(null, "3F2B…")`), which no longer matches the same person's lower-case caller: a fail-open on self-approval. Keeping upper → same id fails closed. |
| Raw subject leaking as an id | No. `personIdOf` returns only the re-serialised UUID text; `system`, logins, e-mails, blank, padded, braced and short forms answer null (`PersonIdsTest.kt:27-45`, 12 rows × both functions). All 24 accounts callers now import `com.neovatus.security.person.personIdOf`; the 5 remaining mentions without an import are KDoc only. |
| Null → allowed | No. `personUuidOf(null)` is null; approvals already filter `system` and keep other non-ids subject-only (fail closed, unchanged). Caller id is still required (503 without, `JournalApprovals.kt:547-548`). |
| Allowlisted `uuidOrNull` copies | `accounts .../persistence/jdbc/JdbcSupport.kt:13` reads a UUID column (no text parse); `user-service .../UserServiceSecurityConfig.kt:196` parses company/branch ids for the Enter-company audit, never a person. Neither is a person-id rule; allowlisting by exact signature text is fine. |
| Spring in the person package | `PersonIds.kt` imports only `java.util.UUID`. `PersonIdsArchitectureTest.personPackageImportsNoSpring` checks source imports and the compiled classes (ArchUnit; `neoerp-security` is on the classpath through the services; ArchUnit 1.4.1 fails an empty should). The library as a whole already depends on Spring; that is unchanged and not in scope. |
| risk-check / `KNOWN_FILES` | No changed path is in `KNOWN_FILES` (cross-checked all 35 paths against the table in `scripts/risk-check.sh` at the branch tip). The new test's `../services` reads sit in `:architecture-tests`, which the scan exempts (always runs). Re-pin not needed. |

## Findings

### LOW-1: no approval test pins "upper-case contributor = same person"

- **Where:** `shared/neoerp-security/src/test/kotlin/com/neovatus/security/person/PersonIdsTest.kt:21-22` is the only pin;
  no accounts approval test covers it (grep for `uppercase` in approval/contributor tests: none).
- **Scenario:** a later writer aligns the code with §3.0's red-test text ("upper case → null", still in the spec) or
  follows the report's own hint ("a one-line change in `PersonIds.kt` plus the two upper case rows"). Both rows are
  edited together, every test stays green, and `JournalApprovals.contributors` / `SubledgerApprovals.identities` turn
  an upper-case stored maker into an id-less contributor who no longer blocks their own approval. Practical exposure is
  low today (stored subjects come from auth-service tokens, canonical lower case), but the guard lives in a different
  module from the rule it protects.
- **Fix:** add one row each to the accounts approval tests: `contributors(journal with subject = ann.uppercase())`
  and `identities(listOf(ann.uppercase()))` produce an `Identity` that `sameAs(Identity(UUID.fromString(ann), ann))`;
  and correct §3.0's red-test row ("upper case → the same id, sent lower-case") so the spec no longer asks for the
  fail-open form. Can follow in a fix row; not merge-blocking (no behaviour change in this PR).

### LOW-2: "the one place … for every service" is not true; the arch rule is name-only

- **Where:** `PersonIds.kt:11` KDoc; `PersonIdsArchitectureTest.kt:25` (regex on `fun personIdOf|personUuidOf|uuidOrNull`).
- **Scenario:** other subject → person-id rules exist under other names and differ: user-service
  `application/service/user/identity/UserIdentityResolver.kt:10` (strict: upper case → null, plus `neoErpIdentityId`
  check), audit-service `configuration/security/AuditActorNames.kt:121-124` (`ActorShapes.userIdOf`, trims),
  payroll-service `application/service/common/PayrollCommon.kt:86` (`userId`, lenient `UUID.fromString` with no
  canonical check, so `"1-2-3-4-5"` → `00000001-…`) and `run/PayRunApprovals.kt:847` (`submitterId`, same lenient
  parse, used to exclude the submitter from approval candidates). A new copy named e.g. `toPersonId`, a
  `val personIdOf = { … }` lambda, a declaration split over two lines, or a Java file also passes the rule. None of
  this is introduced by the PR and §3.0 only asked for the name-based rule; tokens are canonical today, so not
  exploitable now.
- **Fix:** reword the KDoc to "the one place accounts (and new services) …", and add a backlog/fix row to fold or
  allowlist the payroll, audit and user-service rules (payroll/hr belong to the old Mac's lane; do not touch here).
  Optionally widen the rule to flag `UUID.fromString(` on a `subject`/`actor` name outside `PersonIds.kt`.

### INFO-1: the Spring check covers the exact package only

`PersonIdsArchitectureTest.kt:76` lists files in the `person` folder only, and the ArchUnit rule uses
`resideInAPackage("com.neovatus.security.person")` without `..`. A future sub-package (`person.x`) could import
Spring unchecked. Fix when one is added: use `"com.neovatus.security.person.."` and walk the folder.

### INFO-2: allowlist matches by line text

`PersonIdsArchitectureTest.kt:59-60` accepts any line in the allowlisted file that contains the allowed signature.
Repurposing `UserServiceSecurityConfig.uuidOrNull(raw)` to parse a person subject would stay green. Acceptable: the
allowlist comment states the reason and a reviewer would see the change.
