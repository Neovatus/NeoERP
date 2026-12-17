# BE PR #124 (PERSON-ID-SHARED): whole-PR correctness seat

**Verdict: MERGE.** No HIGH or MEDIUM findings. Every slice-seat LOW is fixed. One new LOW and two INFO below are wording only.

Reviewed `git diff origin/develop...origin/inv/person-id-shared` at head `b60ce57be` (5 commits: red `bff58a275`, green
`9a87f05b7`, `dff759bc2`, report `73290a429`, LOW round `b60ce57be`). Spec: `docs/agents/inventory/inv-0-define.md` §3.0
as amended. Report: `docs/agents/inventory/person-id-shared-report.md`. Read only, no Gradle. I formed this view before
reading the slice seats (`pr124-review-correctness.md`, `pr124-review-security.md`).

Lead decision checked against: upper case → the lower-case id (old behaviour).

## 1. No behaviour change

| Old (develop) | New (head) | Same for every input? |
|---|---|---|
| `Journal.kt:71-72` `personIdOf(s)` = `UUID.fromString(s).toString().takeIf { it == s.lowercase() }` | `PersonIds.kt:23` `personIdOf(raw)` = `personUuidOf(raw)?.toString()`, `:16-17` `personUuidOf` = `UUID.fromString(s).takeIf { it.toString() == s.lowercase() }` | Yes. The same parse, the same comparison, the same text returned. Kotlin `lowercase()` is locale-invariant. |
| `JournalApprovals.kt:552` internal `uuidOrNull(text)` | `JournalApprovals.kt:551` `Identity(personUuidOf(it), it)` | Yes. Identical body; the `SYSTEM_ACTOR` filter is unchanged; input is non-null. |
| `SubledgerApprovals.kt:689` private `uuidOrNull(text)` | `SubledgerApprovals.kt:688` `Identity(personUuidOf(it), it)` | Yes. Identical body; `distinct()` and the filter are unchanged. |

Callers. At head, 24 accounts main files call `personIdOf`/`personUuidOf` in code; every one imports
`com.neovatus.security.person.*` (22 switched imports + the two folded builders; `Journal.kt` now imports it for
`JournalActor.userId`). The other 5 mentions (`PeriodControlRepository.kt:55`, `JournalImportRepositories.kt:116`,
`RecurringJournal.kt:150`, `SupplierBankChangeService.kt:149`, `PaymentJson.kt`/`SpreadingJson.kt` KDoc) are comments; the two
fully qualified KDoc links are updated. No reference to `accounts.domain.journal.personIdOf` or `JournalApprovals.uuidOrNull`
remains in main or test. The remaining `uuidOrNull(` calls in accounts are `ResultSet.uuidOrNull` (JDBC column reads).
`java.util.UUID` is still used in both approval files and `Journal.kt`, so no unused import.

## 2. Do the new tests catch wrong code?

**`ContributorCaseTest`.** Mutant: `personUuidOf` maps upper case → null.
- `JournalApprovals.contributors(journal(ANN_UPPER))` gives `[Identity(null, "3F2B…")]`. The first `assertEquals` against
  `Identity(annId, "3F2B…")` fails (`Identity` is a data class, `ApprovalTypes.kt:187`).
- The verdict also fails on its own. `Identity.sameAs` (`ApprovalTypes.kt:191-192`) needs equal ids or equal subjects;
  `null` id and `"3F2B…" != "3f2b…"`, so `isContributor` (`StepAuthority.kt:273`) is false. The holder has the code, the step
  is `decideCode()`, so the direct path gives `Allowed`, and `assertIs<Refused>` fails.
- `someoneElseMayApprove` is the positive control: it proves the fixture reaches `Allowed` for a non-contributor, so the
  `TWO_PERSON_RULE` refusal is caused by the contributor match and not by a broken setup.
- The same holds for `SubledgerApprovals.identities`. A mutant that drops the fold (`Identity(null, it)`) is caught the same way.
- The report's "not run red against a strict rule" (`person-id-shared-report.md`, last line) is therefore closed by reasoning.

**`PersonIdsTest` mixed-case row** (`PersonIdsTest.kt:23-25`). It catches a rule that accepts only all-lower or all-upper
(`s == s.lowercase() || s == s.uppercase()`), which the upper row alone would let through. The other rows catch a raw-text
return, trimming, a dropped canonical check (`1-2-3-4-5`), and braces/no dashes. Both functions are asserted on every row.

**`JournalActorUserIdTest`.** It catches `userId` returning the raw subject (`system` would not be null) or a case-strict rule.

**Spring check** (`PersonIdsArchitectureTest.kt:79-94`). The source check now walks the whole folder; the ArchUnit rule now
uses `com.neovatus.security.person..`. A fully qualified Spring use (no import) fails the bytecode check. The package reaches the
test classpath through the services' `implementation(project(":shared:neoerp-security"))`. There is no `archunit.properties`,
so `failOnEmptyShould` stays true and a missing package fails instead of passing empty.

**Decide-once rule** (`PersonIdsArchitectureTest.kt:31,62-77`). Simulated with `git grep -P` at head: the only matches are
`PersonIds.kt:16,23` and the two allowlisted lines, whose text contains the allowlisted signatures. So the rule is green, and it
fails on a planted copy (the report's plant run agrees).

## 3. Slice LOWs: fixed?

| Seat finding | Fixed at head |
|---|---|
| Correctness LOW: Define said upper case → null | Yes. `inv-0-define.md:204-205`: "upper or mixed case → the same lower-case id (old behaviour; lead decision on #124)". |
| Correctness LOW: standards line hid the case rule | Yes. `architecture-and-standards.md:268-269`: any case accepted, sent lower-case. |
| Correctness LOW: allowlist comment missed the access id | Yes. `PersonIdsArchitectureTest.kt:39`: "access, company and branch ids". |
| Correctness INFO: no mixed-case row | Yes. `PersonIdsTest.kt:23-25`. |
| Security LOW-1: no approval test pins upper-case contributor | Yes. `ContributorCaseTest` (both builders). It catches the mutant (see §2). |
| Security LOW-2: "every service" claim; name-only rule | Yes. `PersonIds.kt:10-12` KDoc says accounts and new services; the follow-up is workspace `docs/backlog.md:1258` PERSON-ID-ALL. |
| Security INFO-1: sub-packages unchecked | Yes. `walkTopDown` plus `PERSON_PACKAGE..`. |
| Security INFO-2: allowlist matches by line text | Accepted as is (the reason is in the comment). No change needed. |

## 4. Findings

- **LOW-1: the standards line still says "No service declares its own copy".** At
  `docs/architecture/architecture-and-standards.md:270`, the sentence after it says other services still have their own
  resolvers. The arch rule is name-only, and two same-name declarations are allowlisted. A reader may take the first sentence
  as an enforced guarantee. Fix: "No service declares its own `personIdOf`, `personUuidOf` or `uuidOrNull` (two same-name
  look-alikes allowlisted with reasons; `PersonIdsArchitectureTest`)". Can go in the next docs touch; does not block.
- **INFO-1: Define §3.0 numbers and scope lag the code.** `inv-0-define.md:200` says "accounts' 29 users"; the real count is
  24 code users and 5 KDoc mentions (the report states this). `:206-207` says "no other … in `services/`"; the rule covers `shared/`
  too and allowlists two declarations. Fix if the Define is touched again: "24 code users (29 files)", "in `services/` and
  `shared/`, two allowlisted".
- **INFO-2: the report's last line is now closed.** The ContributorCaseTest red-run gap is closed by the reasoning in §2. No red run
  is needed. A one-line note in the report would close it on paper.
