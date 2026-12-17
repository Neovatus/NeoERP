# DS-PERSON-1 B4 B1: security and rights seat

**Verdict: MERGE**

Reviewed: NeoERP-BackEnd `git diff e8e778622..3c5013191` (commits `31dc496b4` red, `15f7269b4` green, `3c5013191` report)
against `docs/agents/ds-person-1/b4-define.md` §3, §6, §7 B1 (at `e8e778622`) and `docs/api/accounts-c.md` "Person ids
beside stored names" (D2′). Read only; no Gradle run. Paths below are under
`services/accounts-service/src/{main,test}/kotlin/com/neovatus/accounts/` at `3c5013191`.

## Findings

No HIGH or MEDIUM findings.

### LOW-1: CSV leak check skips the e-mail subject

`test/.../delivery/http/approvallimits/OwnerSelfPeopleIdsTest.kt:225` asserts the CSV holds neither `akhan.login` nor the
Owner's UUID, but not `ann@example.com`, the third stored subject the test writes (`:213`).
- Failure scenario: a later change adds an owner column to the CSV that copies the raw subject. The login check would
  catch it, so the actual risk is small. The gap is only that the e-mail case the test sets up is not asserted.
- Fix (optional, may ride with a later slice): add `"ann@example.com" !in csv` to the same assertion.

### INFO-1: upper-case UUID subjects map to the same id, while two-person gates compare raw subjects

`main/.../domain/journal/Journal.kt:71-72`: `personIdOf` accepts an upper-case UUID and sends it lower-case. Pinned by
`test/.../domain/journal/PersonIdOfTest.kt:17`. Padded text, short forms (`1-2-3-4-5`), braces, `""`, `system` and
e-mails all read null (`PersonIdOfTest.kt:24-31`). So no two *different* IAM users can share an id, and no false "(you)"
is possible. The gates (`OpeningItemImportService.kt:735, 741, 778`; spreading writers) still compare stored subjects,
which is correct for D2′. This was already true before B4 and is not a regression. Noted only because the read side and
the gate side use different equality for a subject that is not canonical.

### INFO-2: the D1 audit payload keeps the raw subject, as decided

`main/.../application/service/subledger/openingimport/OpeningItemImportService.kt:808` (`APPROVAL_PAUSE`, `"startedBy" to
run.startedBy.subject`) is unchanged. `accounts.audit_outbox` is read only by the dispatcher
(`main/.../infrastructure/persistence/jdbc/AuditOutboxJdbcAdapter.kt`). No accounts endpoint returns `payload_text`.
Audit-service readers and their rights are untouched by this diff. D1 is respected: no new API path reaches the audit
detail.

## What I checked

1. **Identifier leaks.**
   - Every changed key goes through the one rule:
     - `ApprovalLimitJson.kt:149` `personIdOf(r.ownerUserId)`
     - `SpreadingJsonMapper.kt:94` writers and `:264` `proposedById` (the old `w.submittedBy ?: ""` is gone)
     - `OpeningImportJson.kt:67-68, 123` `?.userId` / `.userId`
     - `OpeningItemImportService.kt:742` `active.startedBy.userId`
   - The private `personId` copy in the spreading mapper was folded into `personIdOf`. The old and new expressions are
     identical (D7).
   - A grep of `delivery/**` for `startedByName`, `.subject)`, `writers`, `proposedById` and `ownerUserId` shows no
     remaining emitter of a raw subject under these keys. The budget `*Subject` keys stay out of scope (backlog :66).
   - The Owner's-own CSV has no id column (`OwnerSelfApprovalReportService.kt:80`, name only, `guardText`).
   - Refusal details are not logged: `ApiExceptionHandler` passes `ex.details` into the body and logs only request id,
     route and code.
   - No domain events changed.
2. **False "(you)".** `personIdOf` accepts only text whose parsed UUID `toString()` equals the lower-cased input, and it
   always emits lower case. The same function is used everywhere through `JournalActor.userId`. `""` can no longer
   occur: `proposedById` is now `String?`, and `PersonIds.canonical` rejects `""` because the regex does not match.
3. **Rights and isolation.**
   - No controller, permission annotation, port or SQL changed.
   - The owner-self query is `company_id = :companyId` throughout (`OwnerSelfApprovalJdbcAdapter.kt:108-178`), behind
     `APPROVAL_LIMIT.READ` with `notMemberAsNotFound`.
   - Spreading reads are unchanged (READ right, `CompanyTenantScope`).
   - On opening imports, the new `confirmedBy`, `withdrawnBy` and `startedBy` go to the same readers who already got
     `createdBy` (an id since B3) and all three names.
   - None of these changes exposes a person to a reader who could not already see them by name. Tests pin company B
     getting 404 and no A ids: `OpeningImportPeopleIdsTest.kt:322`, `SpreadingPeopleIdsTest.kt:458-459`,
     `OwnerSelfPeopleIdsTest.kt:228-229`.
4. **`APPROVAL_RUN_ACTIVE.startedBy`.** It is thrown only after these checks:
   - `caller.platform` is refused
   - `caller.require(side.approveCode)` passes
   - `find(scope, …)` finds the import
   - `runs.findActive(scope, sideOf)` finds the run, scoped to the company
   
   So the recipient is a non-platform approver of the same company and side. That person already received `runId`,
   `importId` and `startedByName`, and can read the import detail where `approvalRun.startedBy` now appears. The id is
   fine for them. The other `APPROVAL_RUN_ACTIVE` sites (`:893`, `:921`, `:1068`) carry no person. No condition line
   changed (`:741` is identical apart from the added map entry).
5. **Tests.**
   - Non-UUID gives null: login and e-mail for `ownerUserId`, login for writers and `proposedById`, `acc-1` / `fm-1`
     for `createdBy`, `confirmedBy`, `withdrawnBy`, `startedBy` and the refusal.
   - NULL `submitted_by` gives null, never `""`.
   - `PersonIds.absent` checks the raw subjects over the whole answer bodies.
   - `PersonIds.canonical` walks every answer. `ID_KEYS` gained `ownerUserId`, `proposedById` and `startedBy`.
   - `writers[].id` is not an `ID_KEYS` entry (`id` is too generic), but it is asserted by exact equality in
     `SpreadingPeopleIdsTest.kt:444, 452`.
   - D1 is pinned at `OpeningImportPeopleIdsTest.kt:376-380`.
6. **Guards, pins, invariants.** No file under `application/service/**` lost or changed a condition. None of the changed
   files is named in `scripts/risk-check.sh`. No architecture test, guard, RLS policy or migration is touched. The
   spreading fixtures already carry UUID ids and `proposedById` values (`docs/api/fixtures/app/accounts/spreading/change/*.json`).
