# BE PR #117 (DS-PERSON-1 B4: Define + B1): whole-PR security and rights seat

**Verdict: MERGE**

Reviewed: NeoERP-BackEnd `git diff origin/develop...origin/ds/person-1-b4-define` after `git fetch`. That is the whole PR,
develop `ef98c8130` to head `f6711e75d`: commits `e8e778622` Define, `31dc496b4` red, `15f7269b4` green, `3c5013191`
report and `f6711e75d` fix round, 19 files.

Checked against:
- `docs/agents/ds-person-1/b4-define.md` §3, §6 and §7 B1;
- `docs/api/accounts-c.md` "Person ids beside stored names" (D2′);
- workspace `docs/PRINCIPLES.md` 9–12.

I formed my view first and only then read the slice seat (`b1-review-security.md`). Read only; no Gradle.

Path abbreviations: `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`, `acct/` = the matching
`src/test/kotlin/...`. Line numbers are at `f6711e75d`.

## Findings

No HIGH, MEDIUM or LOW findings.

### INFO-1: the spreading tests prove only the login case, not the e-mail case

`acct/delivery/http/spreading/SpreadingPeopleIdsTest.kt:41, 66` write `akhan.login` only. The owner-self test covers both
a login and an e-mail.
- **Scenario:** none today. Both spreading keys go through the one helper `personIdOf` (`acc/delivery/http/spreading/SpreadingJsonMapper.kt:94, 264`), and `PersonIdOfTest` already proves that an e-mail reads null.
- **Fix:** optional. Add an `ann@example.com` writer next to the login one in a later slice.

### INFO-2: upper-case UUID subjects map to the same id

`acc/domain/journal/Journal.kt:71-72`: an upper-case UUID subject reads as its lower-case id. The two-person gates
(`OpeningItemImportService.kt:734, 741`; spreading writers) still compare the raw stored subjects.
- **Scenario:** two different IAM users can never share an id, so no false "(you)" is possible. The difference only matters for a non-canonical stored subject.
- **History:** this was already true before B4. The slice seat noted the same point (its INFO-1).
- **Fix:** none needed.

### INFO-3: the key name `startedBy` follows the id rule on reads and keeps the stored subject in records

The run object and the refusal (`acc/delivery/http/openingimport/OpeningImportJson.kt:123`, `OpeningItemImportService.kt:742`) send
the user id. Two records keep the raw subject under the same key name:
- the `APPROVAL_PAUSE` audit payload (D1, docs `accounts-opening-items-import.md:564`);
- the `accounts.action.finished` event payload (`docs/api/actions.md:113`).

Both are records, not reads, which `accounts-c.md` allows. No accounts endpoint returns `audit_outbox.payload_text`.

**Fix:** none needed. If a future read ever exposes either payload, it must map `startedBy` through `personIdOf` first.

## What I checked

1. **Raw subjects on the five keys.** Each changed emitter uses the one rule:
   - `ApprovalLimitJson.kt:149` uses `personIdOf(r.ownerUserId)`;
   - `SpreadingJsonMapper.kt:94` (writers) and `:264` (`proposedById`; the old `?: ""` is gone) use `personIdOf`;
   - `OpeningImportJson.kt:67-68, 123` and `OpeningItemImportService.kt:742` use `JournalActor.userId`.

   A grep of `delivery/**` and the export and CSV code found no other emitter of `writers`, `proposedById`, `ownerUserId`
   or `startedBy` on a read.
   - The owner-self CSV is unchanged and still has no id column. The fix commit added the e-mail absence check to the test (`OwnerSelfPeopleIdsTest.kt:71`).
   - Refusal `details` go only into the body. `ApiExceptionHandler` does not log them.
   - No log or event line changed.
2. **False "(you)".** `personIdOf` passes only text whose parsed UUID equals the lower-cased input (no short forms, braces or padding).
   - `""` can no longer be sent: `proposedById` is now `String?`.
   - The D7 fold of the private `personId` into `personIdOf` is the identical expression (`SpreadingJsonMapper.kt:230`).
3. **New exposure of person ids.** Every new id belongs to a person whose name the same reader already received:
   - **Owner's-own report and spreading writers:** these were raw subjects before, and now send the same value or null, so they show strictly less.
   - **Opening-import `confirmedBy` / `withdrawnBy` / `startedBy`:** they go to the readers who already had `createdBy` (an id since B3) and all three names.
   - **`APPROVAL_RUN_ACTIVE`:** it is thrown only after all of these pass:
     - the `caller.platform` refusal;
     - `caller.require(approveCode)`;
     - `find(scope, …)`;
     - `runs.findActive(scope, side)`, which is company-scoped.

     The recipient was already sent `runId`, `importId` and `startedByName`.
   - **Platform staff ids:** none can appear, because `neoerp.security.platform-read-only=true` (`services/accounts-service/src/main/resources/application.properties:22`) refuses every platform write.
4. **Tenant and company isolation.**
   - No controller, permission, port, SQL, RLS or migration changed.
   - The owner-self union is `company_id = :companyId` in every part.
   - The tests pin that company B gets 404 and none of A's ids, for the import, the schedule and the report.
5. **Guards, pins and invariants.**
   - `application/service/**` has one changed line, an added map entry; no condition changed.
   - `scripts/risk-check.sh`, `architecture-tests/` and the baselines are untouched.
   - `PersonIds.ID_KEYS` only grows (`acct/delivery/http/payables/PersonIds.kt:29`), which makes the `canonical` walk stricter.
6. **Fix commit `f6711e75d`.** It changes one doc sentence (the cancel answer also carries the run object, which is true: `OpeningImportControllers.kt:189`) and adds one test assertion. It changes no code and weakens nothing.
7. **Develop drift.** The merge base is `ef98c8130`, which is the current `origin/develop` tip. Develop has not moved since the branch was cut, so nothing needs a rebase.

## Comparison with the slice seat

The slice seat (`b1-review-security.md`) also gave MERGE. Its LOW-1 (the CSV e-mail check) is fixed in `f6711e75d`. Its
INFO-1 and INFO-2 match my INFO-2 and INFO-3. My view adds three points:
- INFO-1 (the spreading e-mail case);
- the platform-read-only property as the reason no staff id can appear;
- the develop-drift check.

I found no disagreement with the slice seat.
