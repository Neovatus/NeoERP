# DS-PERSON-1 B4: BE PR #117 whole-PR correctness seat

**Verdict: MERGE**

Reviewed: NeoERP-BackEnd `git diff origin/develop...origin/ds/person-1-b4-define` (19 files, +760 / -32), commits
`e8e778622` (Define), `31dc496b4` (red), `15f7269b4` (green), `3c5013191` (report), `f6711e75d` (fix round). Spec
`docs/agents/ds-person-1/b4-define.md`; rule `docs/api/accounts-c.md` "Person ids beside stored names" (D2′); workspace
`docs/PRINCIPLES.md` 9–12. Read only, no Gradle (the builder's red 6/6 failed and green runs are the gate). I formed my view
first, then read the slice reviews (`b1-review-correctness.md`, `b1-review-security.md`); comparison at the end.

`acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`, `acct/` = `services/accounts-service/src/test/kotlin/com/neovatus/accounts/`.
Line numbers at `origin/ds/person-1-b4-define` (`f6711e75d`).

## Findings

No HIGH or MEDIUM.

### LOW-1: the `APPROVAL_RUN_ACTIVE` error row promises `details {…startedBy}` on paths that send none

- **Where:** `docs/api/accounts-opening-items-import.md:465` ("a run started by someone else (or for another import) has
  `details {runId, importId, startedByName, startedBy}`").
- **Fact:** only the approve path's pre-check sends those keys (`acc/application/service/subledger/openingimport/OpeningItemImportService.kt:742`).
  Two other refusals with the same code and the same situation send fewer keys:
  - `:893`: a start that loses the insert race to another person's start (`DataIntegrityViolationException`) answers
    `APPROVAL_RUN_ACTIVE` with **no details**;
  - `:1068`: `POST …/withdraw` while a run is active answers `details {runId}` only, whoever started the run.
- **Scenario:** two approvers press "Approve all" on the same side at the same moment; the loser gets 409 with no
  `startedBy` / `startedByName`. An App built to the row expects the starter and shows nothing (fail-closed, so no wrong
  "(you)"), but the contract is not exact. The same for a withdraw during someone else's run.
- **Fix (docs, can ride with A1 or the next BE docs commit):** scope the sentence: "on `POST …/approve`, a run already
  active and started by someone else (or for another import) has `details {runId, importId, startedByName, startedBy}`;
  a start that loses the race to another start has no details; `withdraw` sends `{runId}`". (A code alternative, re-reading
  the winning run in the `:893` catch to fill the details, is not needed for B4.)

### INFO-1: `startedBy` is now an id-rule key, but the action-finished event still sends the raw subject under that name

- **Where:** `docs/api/actions.md:113` and `docs/api/fixtures/app/accounts/actions/event-action-finished.json:7`
  (`"startedBy": "acc-anna"`); `shared/actions/.../ActionRuns.kt` builds it from `ActionRun.startedBy` (token subject).
- **Fact:** the event is a domain-event payload (a record, delivered to the starter's realtime stream), so it is covered by
  D1 and `accounts-c.md:37` ("A stored event's `details` keep their subjects as recorded"). No App code reads it (Define F11).
  But `accounts-c.md:37` also says "no key name carries two value rules on the read side", and B4 adds `startedBy` to the
  id family, so the same key name now means a user id in Accounts answers and a token subject in an event the App receives.
- **Fix (optional):** one clause in the `accounts-c.md` B4 sentence or in `actions.md:113`: "the `ACTION_FINISHED` event's
  `startedBy` is the token subject (a record, D1), not an id key". `PersonIds.canonical` never walks event payloads, so no
  test change.

### INFO-2: the Define still reads D1 as open and the run object without the cancel answer

- **Where:** `docs/agents/ds-person-1/b4-define.md:245` ("please confirm"), `:259` ("the lead confirms it"); §3 table row
  `approvalRun.startedBy` lists detail and approve / batch answers, not cancel (`OpeningImportControllers.kt:189`).
- **Fact:** the builder report (`b4-b1-report.md`, Spec line) records D1 as confirmed by the lead, and the fix commit
  corrected the contract to include cancel. The Define is the record of what was decided.
- **Fix (optional):** one line under §10/§11 "D1 confirmed (lead, 2026-12-17)"; the contract is already right.

### INFO-3: test coverage notes (no fix needed)

- `writers[].id` is not walked by `PersonIds.canonical` (`acct/delivery/http/payables/PersonIds.kt:19-30`; `id` is too
  generic); it is pinned by exact equality in `SpreadingPeopleIdsTest.kt` for detail and editor. Agreed with the slice seat.
- The cancel answer's `approvalRun.startedBy` has no direct test; it is built by the same `OpeningImportJson.run`
  (`OpeningImportJson.kt:117-135`) the approve test covers, so it is pinned structurally.

## What I checked

### 1. Develop since branching, and BE #116

- `git merge-base origin/develop origin/ds/person-1-b4-define` = `ef98c8130` = `origin/develop` head (Merge PR #115).
  Develop has not moved; the Define's commit pins are current. No rebase needed.
- BE #116 (`ds/be-product-name`, DRAFT, not merged, 31 files): `git diff --name-only` intersection with #117 is **empty**.
  #117 does not touch `scripts/risk-check.sh`, so a #116 re-pin cannot conflict.

### 2. Define vs build (every §3 / §7 B1 item)

| Define item | Build | Result |
|---|---|---|
| `ownerUserId` → `personIdOf` | `ApprovalLimitJson.kt:149`; port field keeps its name (D9) | match |
| `writers[].id` nullable, `personIdOf(it.subject)` | `SpreadingJson.kt:27` `String?`; `SpreadingJsonMapper.kt:94` (only builder of `SpreadPersonJson`) | match |
| `proposedById` nullable, never `""` | `SpreadingChangeJson.kt:165` `String?`; `SpreadingJsonMapper.kt:264` (only `SpreadChangeJson(` construction) | match |
| D7 fold | private `personId` removed; history uses `personIdOf` (`SpreadingJsonMapper.kt:230`); old and new expressions identical | match, no behaviour change |
| `confirmedBy` / `withdrawnBy` | `OpeningImportJson.kt:67-68` (`?.userId`, null sent) | match |
| `approvalRun.startedBy` | `OpeningImportJson.kt:123`; reaches detail (`:62`), approve / batch (`:135`), cancel (`OpeningImportControllers.kt:189`) | match |
| `APPROVAL_RUN_ACTIVE.startedBy` (D2) | `OpeningItemImportService.kt:742`, one added map entry, the `if` condition unchanged | match (doc LOW-1) |
| D1 audit kept | `OpeningItemImportService.kt:808` `run.startedBy.subject` unchanged | match, pinned by test |
| `ID_KEYS` += 3 | `PersonIds.kt:28-29` | match |
| Docs §3 + F14 leftovers | `accounts-approval-limits.md:434-436`, `accounts-spreading.md:11-17, 362-363`, `app-flows/accounts-spreading.md:75`, `accounts-opening-items-import.md:39-45, 256-262, 348, 376, 465, 564`, `accounts-budgets.md:37-38`, `accounts-a4.md:36`, `accounts-c.md:34-37` | match |

No out-of-scope change: no migration, controller, port, SQL, permission or condition line changed; `application/service/**`
diff is the one map entry plus an import.

### 3. `""` or raw-subject paths left under the five keys

- `git grep` of `acc/delivery/**` for `?: ""` near person words: none under an id key (remaining hits are account
  numbers, period ids, reasons). `.subject` in the spreading, opening-import and approval-limits delivery folders: none.
- All `APPROVAL_RUN_ACTIVE` sites (`:439, :447, :454` action hints; `:742`; `:893`; `:921`; `:1068`): only `:742` names a
  person, and it now sends the id.
- Other `"startedBy"` emitters: `:808` (audit, D1) and the actions event (INFO-1). `BudgetJobRow.startedBy` and
  `ActionRun.startedBy` are never serialized into an answer (`ActionHttp.kt` status view has no `startedBy`).
- Refusal `details` keep null values (`ApiExceptionHandler.kt:123, 140` pass `ex.details`; `NeoErpRefusalAdviceTest.kt:34`
  shows null entries kept), so `startedBy: null` is sent, as the rule asks.

### 4. Contract docs, examples, fixtures

- Spreading fixtures: 44 files with `writers`; every writer `id` is a canonical UUID (`…000006/7/8`); no fixture has
  `"proposedById": ""` or a non-UUID under the five keys. Owner-self examples hold UUIDs. No regenerated example changed.
- Opening-import detail example (`:248-258`) now sends a UUID `createdBy` (was `kc-sub-1f3a…`) and the new null keys.
- Approval-limits `index.json` `nullable` list does not name `items[].ownerUserId`: consistent with the B3 precedent (id
  keys are not added) and the App DTO is already `String? = null` (Define F8).
- App compatibility before A1: new opening keys are ignored (`ignoreUnknownKeys`); a null writer id reads `""` through
  `flow` and `NeoPersonRef.of` drops it (Define F6); `proposedById` / `ownerUserId` are already nullable in the App. With
  UUID subjects (ID-1) values do not change.

### 5. Tests fail on the old code

Read against `ef98c8130`: old `ownerUserId` / `writers[].id` / `proposedById` sent `akhan.login` (and `""` for a NULL
`submitted_by`); old opening JSON had no `confirmedBy`, `withdrawnBy`, `startedBy`, and the refusal had no `startedBy`.
`PersonIds.pair` uses `sent`, so a missing key fails, not only a wrong value. Matches the builder's red table (6/6, each
for the reason under test). The D1 pin reads `audit_outbox.payload_text` and asserts `fm-1` (a login), so a switch to
`userId` (null) would fail. The fix commit `f6711e75d` changes a doc paragraph (cancel answer) and adds
`"ann@example.com" !in csv` to `OwnerSelfPeopleIdsTest.kt:71`; both correct, no code change.

### 6. Company scope (rights not my seat, checked for correctness of tests)

B reads of A's import and schedule are 404 (`OpeningImportPeopleIdsTest`, `SpreadingPeopleIdsTest`); A's owner-self report
counts only A's 3 rows (`totalElements`). The refusal's `startedBy` goes only to a non-platform approver of the same
company and side, who already reads the same id on the detail.

## Comparison with the slice seats

- Both slice seats said MERGE with one LOW each; both LOWs are fixed in `f6711e75d` (verified above). I agree with their
  INFOs (writers not in the `canonical` walk; upper-case UUID maps to lower case, pinned by `PersonIdOfTest`; D1 kept).
- New here: LOW-1 (the error row over-promises details on the race and withdraw paths; the slice correctness seat listed
  `:893` / `:1068` as "carry no person" but did not compare them with the new doc row), INFO-1 (the `accounts-c.md`
  "one rule per key name" sentence vs the actions event's `startedBy`), INFO-2 (Define record not updated), and the
  whole-PR checks the slices could not make: develop unmoved, no overlap with #116.
