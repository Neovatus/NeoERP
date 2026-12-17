# BE PR #124 (PERSON-ID-SHARED): correctness seat

**Verdict: MERGE.** No HIGH or MEDIUM findings. The LOW items below are wording and test polish. None of them blocks the merge.

Reviewed: `git diff origin/develop...origin/inv/person-id-shared` (red `bff58a275`, green `9a87f05b7`, `dff759bc2`, report
`73290a429`). I read it only and ran no Gradle. I checked it against INV-0 Define §3.0, the builder report and lead decisions (a) and (b).

## Behaviour equivalence (lead decision a)

Old (develop `Journal.kt:71-72`): `UUID.fromString(s).toString().takeIf { it == s.lowercase() }`.
New (`shared/neoerp-security/.../security/person/PersonIds.kt:15-16,22`): `personUuidOf` = `UUID.fromString(s).takeIf { it.toString() == s.lowercase() }`,
and `personIdOf` = `personUuidOf(raw)?.toString()`. The calls are the same, only reordered, so every input gives the same result.

| Input class | Old `personIdOf` | New `personIdOf` | New `personUuidOf` |
|---|---|---|---|
| canonical lower-case | itself | itself | the UUID |
| upper case | lower-case id | lower-case id | the UUID |
| mixed case | lower-case id | lower-case id | the UUID |
| `1-1-1-1-1` (parses, not canonical) | null | null | null |
| login, e-mail, `system` | null (parse fails) | null | null |
| blank / spaces / padded | null | null | null |
| null | null | null | null |

`personUuidOf` and `personIdOf` agree by construction. `personIdOf` is defined as `personUuidOf(...)?.toString()`, so the two cannot disagree.
The folded `JournalApprovals.uuidOrNull` (develop `:552`) and `SubledgerApprovals.uuidOrNull` (develop `:689`) were the same expression
as `personUuidOf`, applied after the unchanged `filter { it != SYSTEM_ACTOR }`. Their semantics are therefore kept. Decision (a) holds,
and keeping upper case also keeps `Identity.sameAs` matching for the approval rules.

## Allowlist (lead decision b)

Both reasons hold, and neither function should fold:
- accounts `JdbcSupport.kt:13`, `ResultSet.uuidOrNull(column)`: this is a typed JDBC read (`getObject(column, UUID::class.java)`). It parses no text, so it is not the person rule.
- user-service `UserServiceSecurityConfig.kt:196`, `uuidOrNull(raw)`: this parses the access id, company id and branch id from the server-side
  lifecycle decision (`:183-186`). These are never a person. It trims and accepts non-canonical input, so folding it would change its behaviour.

## Other checks

- **Callers:** all 24 code users in accounts now import `com.neovatus.security.person.personIdOf`. No file calls it without an import.
  No `accounts.domain.journal.personIdOf` reference is left. Two fully qualified KDoc links were updated. `JournalActor.userId` still delegates to the shared function.
- **Arch rule** (`PersonIdsArchitectureTest.kt:25,57-71`): the regex catches top-level, private and internal functions, extension functions and generic functions named
  `personIdOf`, `personUuidOf` or `uuidOrNull` under `services/` and `shared/` main sources. The allowlist matches on file plus signature,
  so a second declaration in an allowlisted file is still flagged. The `count == 2` check pins the source file.
  The report's plant run (2 of 2 failed) agrees with this reading.
- **Spring-free:** `PersonIds.kt` imports only `java.util.UUID`. Two checks cover this: a text check for imports and an ArchUnit `noClasses` check for fully qualified use.
  The package reaches the test classpath through accounts' `implementation(project(":shared:neoerp-security"))`. No `archunit.properties` exists,
  so the default `failOnEmptyShould=true` makes the rule fail if the package goes missing.
- **Tests fail on wrong code:** `PersonIdsTest` would catch each of these wrong implementations:
  - one that returns raw text;
  - one that is stricter on upper case;
  - one that trims;
  - one that drops the canonical check (`1-2-3-4-5`);
  - a `personUuidOf` that differs from `personIdOf`.

## Findings

- **LOW: the Define still states the wrong fact.** `docs/agents/inventory/inv-0-define.md:204-205` lists "upper case" among the inputs that give `null`.
  Scenario: a later builder or reviewer follows §3.0 and "fixes" `PersonIds.kt` to be stricter. That would break the approval `Identity` match
  for upper-case subjects. Fix: amend the row to "upper or mixed case → the lower-case id", citing decision (a). This is the lead's doc, outside this PR.
- **LOW: the docs line hides the case rule.** `docs/architecture/architecture-and-standards.md:267-269` says "a canonical UUID, else `null`". Read
  literally, upper case would give null. Fix: write "a canonical UUID in any case, sent lower-case, else `null`, never the raw text".
- **LOW: the allowlist comment is incomplete.** `PersonIdsArchitectureTest.kt:33` says "company and branch ids". The function also parses `platformAccessId`.
  Fix: "the access, company and branch ids".
- **INFO: no mixed-case row in the test table.** `PersonIdsTest.kt:21-22` checks upper case only. A row like `"3F2b8C1e-…"` would pin the case rule fully.
- **INFO: the arch rule matches by name only.** Inline copies of the canonical-UUID check under other names still exist, for example
  `audit AuditSubjectEventsInternalController.kt:100` and the delivery `*Bodies.kt` validators. These are request or company-id validators,
  not the stored-subject → person rule, so they are out of scope. This matches the §3.0 scope ("fun personIdOf or uuidOrNull").
