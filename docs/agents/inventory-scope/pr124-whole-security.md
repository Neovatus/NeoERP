# PR #124 PERSON-ID-SHARED: whole-PR security and rights seat

**Verdict: MERGE**

No HIGH or MEDIUM findings. One LOW (doc wording) and three INFO items; none blocks the merge.

Reviewed `git diff origin/develop...origin/inv/person-id-shared` at head `b60ce57be` (merge base `202be6127`; develop has
moved since only in `docs/adr/ADR-018…` and `docs/api/inventory.md`, no overlap with this PR). The PR has 5 commits:
red `bff58a275`, green `9a87f05b7`, `dff759bc2`, report `73290a429`, LOW round `b60ce57be`. Spec: `docs/agents/inventory/inv-0-define.md`
§3.0. I formed my own view first, then read the slice seats `pr124-review-security.md` and `pr124-review-correctness.md`
(both at `73290a429`). Read only: no Gradle, no checkout (git show / git grep on the ref).

Lead decisions applied: (a) upper case → the same lower-case id (old behaviour); (b) the other services' resolvers are
PERSON-ID-ALL, out of scope.

## Threat checks

| Threat | Result |
|---|---|
| Behaviour of the moved rule | `shared/neoerp-security/.../security/person/PersonIds.kt:16-17` (`personUuidOf`) is the exact body of the removed `JournalApprovals.uuidOrNull` and `SubledgerApprovals.uuidOrNull` (develop `:552`, `:689`) plus `raw?.let`. `personIdOf` (`:26`) = `personUuidOf(raw)?.toString()`, which equals the old `Journal.kt:71-72` for every input. No value changes on any read or approval path. |
| Duty separation: maker = checker, self-approval | `JournalApprovals.kt:551` and `SubledgerApprovals.kt:688` still build `Identity(personUuidOf(it), it)` after the unchanged `filter { it != SYSTEM_ACTOR }`. The caller side is untouched (`JournalApprovals.kt:548`, `SubledgerApprovals.kt:324`, `SpreadingApprovals.kt:274,337` use `SubledgerApprovals.identities`). `shared/approval-model` is not changed by the PR. |
| Upper case (decision a) | Fail-closed choice confirmed. Upper → null would make an upper-case stored maker id-less (`Identity(null, "3F2B…")`), so they would not match their own lower-case caller: a self-approval fail-open. `ContributorCaseTest.kt:44-56` now pins it for both builders. The test asserts both the built `Identity` and the `TWO_PERSON_RULE` refusal. The caller subject is lower case, so only the id path can refuse, and a strict rule would turn both tests red. Two different people cannot collide: only case variants of one UUID map to one id. |
| Stand-in | Unchanged. A non-id contributor stays subject-only; the model then refuses stand-in paths (fail closed, KDoc `JournalApprovals.kt:545-549`). |
| Null treated as a match | No. `Identity.sameAs` (`shared/approval-model/.../ApprovalTypes.kt:191-192`) needs a non-null side on both id and subject. `personUuidOf(null)` = null. The caller id is still required (`requireUserId()`, 503 without). |
| Raw subject leaking as an id | No. `personIdOf` returns only the re-serialised UUID text. `PersonIdsTest.kt:27-48`: 12 non-id rows × both functions → null (null, `system`, e-mail, login, blank, spaces, padded both sides, `1-2-3-4-5`, braced, no dashes). All accounts code users import `com.neovatus.security.person.personIdOf`. The 6 files that mention it without an import mention it in KDoc or comments only (checked each). No caller of the removed `uuidOrNull` is left. |
| Arch rule (decide once) | `PersonIdsArchitectureTest.kt:25` scans `services/` and `shared/` main sources (wider than §3.0's `services/`). The regex covers private/internal/extension/generic declarations. The `count == 2` check pins the source file, and `assertTrue(isDirectory)` stops a silent empty scan. Allowlist: `JdbcSupport.kt:13` is a typed column read; `UserServiceSecurityConfig.kt:196` parses access/company/branch ids (used `:184-187`), never a person. Both reasons hold. The builder's plant run made both tests fail (report line 46). Bypass by another name or a lambda: see LOW-1 and INFO-1. |
| Spring check | Source-import check walks the package tree (`:81-85`), and the ArchUnit `noClasses` check covers `com.neovatus.security.person..` (`:88-93`). It catches a fully qualified use. ArchUnit 1.4.1 has no `archunit.properties`, so `failOnEmptyShould` stays true and an empty import fails. The package reaches the test classpath via accounts' dependency on neoerp-security. Not weakened. |
| risk-check, `KNOWN_FILES`, tests, baselines | `scripts/`, `.githooks/`, `architecture-tests/src/test/resources` and every baseline are untouched. None of the 37 changed paths is pinned in `KNOWN_FILES` (each checked against `scripts/risk-check.sh` at the head), so no re-pin is needed. The new `../services` reads sit in `:architecture-tests`, which the scan exempts (`risk-check.sh:243`, `ALWAYS_PROJECTS`). The deleted `PersonIdOfTest` lost no row: every row moved to `PersonIdsTest` (plus mixed case, spaces, trailing pad, no dashes, `ann`) or to `JournalActorUserIdTest`. No test was weakened. |
| KDoc honest about scope | `PersonIds.kt:11-12` now says "accounts and new services … Other services still have their own resolvers (a follow-up reviews them)". It is honest. The arch-test KDoc (`:13-16`) speaks of the three names only, which is accurate. See LOW-1 for the standards page. |

## Findings

### LOW-1: standards page says "No service declares its own copy" while other services do

- **Where:** `docs/architecture/architecture-and-standards.md:270`.
- **What:** in the same bullet, the page says no service declares its own copy (citing `PersonIdsArchitectureTest`) and then that
  "other services' own resolvers are to be reviewed". The test enforces three function names only. Other services
  keep person-id resolvers under other names, e.g. payroll `PayRunApprovals.kt:847` (`submitterId`, lenient
  `UUID.fromString`, no canonical check, used to exclude the submitter from approval candidates), audit
  `AuditActorNames.kt:121-124`, user-service `UserIdentityResolver.kt:10`. A reader may take the arch test as a full guard.
- **Fix (wording only):** "No service declares a function named `personIdOf`, `personUuidOf` or `uuidOrNull` outside the
  allowlist (`PersonIdsArchitectureTest`); resolvers under other names in other services are PERSON-ID-ALL." This can go in
  the PERSON-ID-ALL lane or the next docs touch; it does not block the merge.

### INFO-1: the arch rule is name-based by design

A new copy named e.g. `toPersonId`, a `val personIdOf = { … }` lambda, a backticked name or a declaration split across lines
passes `PersonIdsArchitectureTest.kt:25`. §3.0 asked for the name rule only, and reviews remain the guard. PERSON-ID-ALL should
decide whether a body-shape rule (`UUID.fromString` + `lowercase` outside `PersonIds.kt` in person contexts) is worth it.

### INFO-2: spreading's own writer pre-check compares raw strings

`SpreadingApprovals.kt:263,323` checks `caller.subject in writers || caller.userId.toString() in writers` as raw text, so an
upper-case stored writer misses this pre-check. The model call right after (`:274`, `:337`, via
`SubledgerApprovals.identities`) still matches by id and refuses. This is fail-closed overall and not changed by this PR; note it for PERSON-ID-ALL.

### INFO-3: ContributorCaseTest was not run red against a strict rule

The report says so (report "Not verified"). By reading, both assertions (`Identity` equality and `TWO_PERSON_RULE`) would fail under
upper → null, so the pin is real. No action needed.

## Slice seats compared

I agree with both seats. Their LOW items are closed at `b60ce57be`:

- the §3.0 row is corrected;
- the approval-case test is added;
- `PersonIds.kt` KDoc scope is fixed;
- the Spring check now covers sub-packages;
- the allowlist comment is complete;
- the mixed-case row is added.

LOW-1 above is the one wording gap left after that round.
