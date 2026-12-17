# DS-PERSON-1 B4 A1 (App PR #210): correctness review

**Verdict: MERGE**

No HIGH or MEDIUM findings. One LOW (mock fidelity), five INFO.

Reviewed: App `origin/ds/person-1-b4-app` at `6719f8114` (4 commits on `origin/develop`; no newer develop commits; merges
clean). Diff: `git diff origin/develop...origin/ds/person-1-b4-app`. Spec: BE `origin/develop`
`docs/agents/ds-person-1/b4-define.md` §5, §7 A1, D3, D4, D6. Contract: BE `origin/develop` (`dc9a1842a`) `docs/api/`.
Read only. No Gradle run (per brief), so the red and green runs below are checked by reading the code, not by running it.

`app/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`.

## 1. Define A1 items: all done

| Define item | Where (branch) | Check |
|---|---|---|
| Separate writer DTO, `id: String? = null`; branches keep `SpreadingNamedRefDto` (D3) | `app/data/remote/dto/SpreadingDtos.kt:27`, `:124` | ok. `SpreadingNamedRefDto` still used for branches only (`SpreadingDtos.kt:120, 361`, `SpreadingChangeDtos.kt:118`) |
| Domain `writers: List<NeoPersonRef.User>` built with `NeoPersonRef.of(it.id, it.name)` (D4) | `app/domain/model/SpreadingModels.kt:406`; `app/data/mapper/SpreadingMapper.kt:185` | ok. The only `SpreadingSchedule(` constructor is the mapper (`SpreadingMapper.kt:159`) |
| Writers line through the person piece | `app/presentation/spreading/state/SpreadingDetailState.kt:166` | ok. Presentation no longer builds a `NeoPersonRef` from a loose id and name |
| Writer-cannot-approve by `viewerMatch == Own` | `SpreadingDetailState.kt:264` | ok. Fail-closed: null or blank on either side gives Unknown. The old raw `==` failed open for a `""` reader against a `null`→`""` writer id (the `flow` reader coerces it) |
| Opening DTOs `startedBy`, `confirmedBy`, `withdrawnBy`, all `String? = null` | `app/data/remote/dto/OpeningImportDtos.kt:75, 125, 129` | ok. Absent and `null` both read `null` under the strict reader |
| Confirmer by id | `app/data/mapper/OpeningImportMapper.kt:56` (`actedAt`) | ok. This is deviation 1; see §5 |
| Withdrawer and run starter `.named()` | `OpeningImportMapper.kt:58, 107` | ok |
| `APPROVAL_RUN_ACTIVE` starter | `app/data/remote/AccountsA2Transport.kt:811` | ok. `text()` drops `JsonNull`; `NeoPersonRef.of` drops a blank id |
| Mock ids | `app/data/mock/MockOpeningImportRepository.kt:413, 470, 484`; the refusal at `:399` passes `run.starter` and so now carries the id | ok. See LOW-1 |
| No screen or wording change (F12, D6) | `OpeningImportPageScreen.kt` and `OpeningImportWording.kt` untouched | ok. The paused card reads the viewer from `LocalNeoViewerUserId` through `resolveText` (`designsystem/.../NeoPerson.kt:33-36`). The withdrawn card passes `LocalNeoViewerUserId.current` directly (`OpeningImportPageScreen.kt:215`); nothing is cached in `remember`, so the "viewer in the remember keys" rule does not apply |

### Reader sweep (`git grep` on the branch)

- **`startedBy`, `confirmedBy`, `withdrawnBy`.** The App reads these keys only in the DTO, the run mapper, the import mapper and the
  refusal transport. The same key names in SIE and journal imports are separate DTOs, already read by id.
- **The cancel answer.** It goes through `OpeningRunEnvelopeDto` and then the same `OpeningImportMapper.run`. The BE amendment
  "cancel answer carries `startedBy`" is therefore covered.
- **The withdraw-refusal.** Its `APPROVAL_RUN_ACTIVE` `details {runId}` has no id and no name, so there is no starter.
- **`writers`.** Read by one DTO field, one mapper line and two state functions (`SpreadingDetailState.kt:166, 264`). The screen
  reaches them only through `SpreadingDetailRules.writers(d, vm.viewerId)` (`SpreadingDetailScreen.kt:361`).
  `SpreadingEntryPoints.kt:194` reads the journal source's `writerNames`, a different key that A1 does not touch.
- **`proposedById`, `ownerUserId`.** Already `String?` and read through `NeoPersonRef.of`
  (`SpreadingChangeDtos.kt:145` with `SpreadingChangeMapper.kt:143`; `ApprovalLimitsDtos.kt:215` with
  `ApprovalLimitsMapper.kt:207`). No App change needed (F7, F8).
- **Fixtures.** The App fixtures hold UUID writer ids. `detail-nulls.json` (name `null`) is still pinned by
  `SpreadingContractTest.kt:217`.
- **Person-display baseline.** No spreading or opening-import entry, so nothing goes stale. No `// person-ok:` exception is
  needed: the presentation file lost its only loose `NeoPersonRef.of`.

## 2. Spreading writers

The new `SpreadingPersonRefDto` holds writers only; branches keep the non-null `SpreadingNamedRefDto`. The other spreading
people are unchanged:

- proposer, pauser, ender, reverser and the history `actorId`: `SpreadingChangeRules.kt` is untouched;
- `creator`: still `NeoPersonRef.of(null, createdByName)`.

The server's `blockedBy = WRITER_CANNOT_APPROVE` still returns the writer line whatever the id (`SpreadingDetailState.kt:270`).
Only the App's own "the reader is a writer" check changed, and it got stricter. The new name filter in `NeoPersonRef.of` (no UUID
or `@` as a name) is a stricter rendering than the old `name.blank()`.

## 3. Opening-import people

"(you)" comes only from `text(viewer)`, which calls `isViewer` (`NeoPersonRef.kt`, after `viewerMatch`): equal ids, and the
viewer non-blank. Names are never compared.

| Case | Result |
|---|---|
| Absent or `null` key | `userId = null`, Unknown, stored name only |
| Id and no name | still a person ("an unknown person") |
| No id and no name | no starter or withdrawer, so the card's `_unknown` or "withdrawn on" variants show |

## 4. Tests

- **Red proof.** The test files are byte-identical between the red commit `ddea01287` and the green commit `2f93eaaa0`
  (`git diff ddea01287 2f93eaaa0 -- '*Test.kt'` is empty). The ten failures in the report follow from the old code:
  - the old code built `NeoPersonRef.of(null, …)`, so every own-id check read Unknown;
  - `takeIf { name != null }` dropped id-only people;
  - the strict decode of `"id": null` into `String = ""` throws;
  - the old `writer` check matched `""` against `""`.
- **Coverage.** `B3PersonReaders.assertFourReaders` covers viewer, other, `null`, blank, absent and id-without-name for the
  confirmer, the withdrawer, the run starter and the `APPROVAL_RUN_ACTIVE` starter. The extra tests cover:
  - no id and no name: no starter;
  - a blank reader;
  - writers with viewer, other, `null`, blank or absent id, and no reader;
  - the writer line for the cross-product of writer ids `{null, "", absent}` and readers `{viewer, "", null}`;
  - absent keys from a pre-B4 server;
  - both cards rendered with `LocalNeoViewerUserId`, for viewer, other, `null`, absent and no reader.
- **Neighbours.** The flipped B3 pins now assert the new rule. The spreading, opening-import and approval-limits packages were run
  as targeted tests (per the report; not re-run here).

## 5. The three deviations

1. **Confirmer via `actedAt`: right.** It is the shared "who did an act" helper (`app/data/mapper/PersonRefs.kt`), and the journal
   import's confirmer already uses it (`JournalImportMapper.kt:41, 96`), as PRINCIPLES 11 asks. It is a superset of the Define's
   takeIf: an id with no name and no time keeps the person, which matches the Define's own test idea "an id with no name is still a
   person". The one narrowing is in INFO-2. Nothing draws the confirmer (F12), so nothing visible changes.
2. **Three docs pages: right.** Define §5 names exactly these three pages. The old text ("name only, never (you)") would be false
   after A1.
3. **Mock id `usr-sara-lind`: acceptable.** It follows the `usr-<slug>` scheme of `MockAccountsIds.of`, and it keeps the starter
   a different person from the importer. See LOW-1.

## 6. Docs

- **`building-blocks.md:1093-1097`** matches the code: starter, confirmer and withdrawer by id; `null` or missing shows the
  name only; writers are `NeoPersonRef.User` matched by `viewerMatch`. The old "stay name only" sentence is removed, and no other
  building-blocks line contradicts the change.
- **`opening-balance-import.md:65`** is correct (see INFO-3 for a precision note).
- **`spreading.md:261`** adds "wrote". It is correct.
- **No stale statements remain** in `docs/modules/accounts/` or `docs/design/specs/accounts-opening-items-import.md`.

## 7. Define citations re-checked at App `e729997f9` (PRINCIPLES 12)

All correct, except `MockOpeningImportRepository.kt:365` (INFO-1):

- `AccountsA2Transport.kt:809`: `of(null, text("startedByName")).takeIf { name != null }`.
- `OpeningImportMapper.kt:55, 57, 106`: the three name-only people.
- `OpeningImportDtos.kt:74, 122, 124`: name keys only.
- `SpreadingDetailState.kt:165`: loose `NeoPersonRef.of`.
- `SpreadingDetailState.kt:262`: raw `it.id == viewerId`.
- `SpreadingDtos.kt:18`: `SpreadingNamedRefDto(id: String = "")`.
- `SpreadingDtos.kt:115`: `writers`.
- `SpreadingMapper.kt:185`.
- `AccountsJson.kt`: `instance` has no `coerceInputValues`; `tolerant` and `flow` have it.
- `SpreadingApi.kt:45`: `withJson(AccountsJson.flow)`.
- `NeoPersonRef.kt:49-51`: blank id dropped.
- `PersonRefs.kt:13`: `named()`.
- `SpreadingChangeDtos.kt:145`.
- `ApprovalLimitsDtos.kt:215`.
- `ApprovalLimitsMapper.kt:207`.
- `MockOpeningImportRepository.kt:413, 470`.

## Findings

### LOW-1: the mock's run starter and withdrawer are fixed people, never the acting mock user

- **Where:**
  - `app/data/mock/MockOpeningImportRepository.kt:413`: `NeoPersonRef.of(STARTER_ID, "Sara Lind")`;
  - `:470`: `NeoPersonRef.of(IMPORTER_ID, "Kari Nilsen")`;
  - `:484`: the hard-coded `STARTER_ID`.
- **Scenario:** in the demo, the signed-in mock user approves (`actorStartedRun = true` by default) or withdraws. The mock "me"
  is `MockAccountsIds.me()` (`usr-<role>` or `usr-mock-owner`), which never equals `usr-sara-lind` or `usr-kari-nilsen`. So the
  demo never shows "(you)" on the paused or withdrawn card, even when the user did the act. The real server would show it. Tests
  are not affected; they inject the answer.
- **Also:** `STARTER_ID` repeats the id rule instead of calling `MockAccountsIds.of("Sara Lind")` (PRINCIPLES 11). It gives
  the same value today.
- **Fix (optional, can go to a backlog row):**
  - build the withdrawer from the actor: `NeoPersonRef.of(MockAccountsIds.me(), MockAccountsIds.myName())`;
  - build the starter from the actor when `actorStartedRun`;
  - otherwise use `MockAccountsIds.of("Sara Lind")`.

### INFO-1: Define citation slip

Define §4 (the `confirmedBy`/`withdrawnBy` row) cites `MockOpeningImportRepository.kt:365` as `of(null, "Kari Nilsen")`. At
`e729997f9`, line 365 is `confirmer = it.creator`, which already carries `IMPORTER_ID`. The PR is right to leave it alone.

### INFO-2: `actedAt` narrows one edge

With `actedAt`, a blank `confirmedAt` (`""`) with no id and no name now gives no confirmer; the old takeIf gave a person. The
contract sends an ISO time or `null`, and nothing draws the confirmer. No action.

### INFO-3: user guide precision

`opening-balance-import.md:65` says "When it was you who started approving … your name reads 'Name (you)'". The starter's name
appears only on the paused card when the server no longer lets the reader continue. With `canContinue` the server's own sentence
shows (`msg_paused_yours`), and the running card shows no starter. The sentence is not wrong, but it could say "on the paused
card". Optional.

### INFO-4: no UI pin for `canContinue = true` with the reader's own id

No UI test checks that a paused card with `canContinue = true` and the reader's own id still reads `msg_paused_yours` (Define §5
"must not move"). The screen file is untouched, so the risk is nil. A one-line case in `B4A1OpeningCardsUiTest` would pin it.
Optional.

### INFO-5: whole-run reds not checked here

The report's 17 whole-run reds (test-order dependent, through the global `MockEnterpriseData.signedIn`) are in periods,
year-end, journals, approval limits and recurring. A1 touches none of those files. They are not verified here (no Gradle) and
belong to `fix/b3-integration-reds`.
