# App PR #210 (DS-PERSON-1 B4 A1): whole-PR security and rights seat

**Verdict: MERGE**

Reviewed: NeoERP-App `git diff origin/develop...origin/ds/person-1-b4-app` after `git fetch`, develop `b17a996a9` (#209)
to head `5701a0b53`: commits `117abd1df`/`ddea01287` red, `2f93eaaa0` green, `6719f8114` report, `99853f012` merge of
develop, `5701a0b53` review LOW-1 (mock people). 16 files. The merge is clean: the two-dot and three-dot diffs are
identical and develop is an ancestor of the head.

Checked against BE `origin/develop` `docs/agents/ds-person-1/b4-define.md` §7 A1 (and §8 baselines). I formed my view first
and only then read the slice seat (`a1-review-security.md`). Read only; no Gradle.

Path abbreviations: `acc/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`;
`core/` = `core/common/src/commonMain/kotlin/com/neovatus/neoerp/app/core/`. Line numbers are at `5701a0b53`.

No HIGH, MEDIUM or LOW findings. Four INFO.

## Threat checks

| Threat | Result | Evidence |
|---|---|---|
| False "(you)" from a blank, null or missing id | Closed | New DTO keys are `String? = null` (`acc/data/remote/dto/OpeningImportDtos.kt:75, 125, 129`; `SpreadingDtos.kt:27`). `NeoPersonRef.of` drops a blank id (`core/model/NeoPersonRef.kt:50`); `viewerMatch` is Unknown for a blank or null id on either side (`:131`), `isViewer` the same (`:107`). The details reader skips `JsonNull` (`acc/data/remote/AccountsA2Transport.kt:791`). Pinned by `B3PersonReaders.assertFourReaders` (null, `""`, absent key × reader `VIEWER`/`""`/`null`), `B4A1PeopleIdsTest.openingPeopleKeysAbsentStayFailClosed` and `theWriterLineNeverFiresOnANullOrBlankId`. |
| Old writer check failed open | Fixed by this PR | Before: `viewerId != null && writers.any { it.id == viewerId }` with a DTO default `id = ""`, so a blank reader matched an id-less writer. Now `any { it.viewerMatch(viewerId) == NeoViewerMatch.Own }` (`acc/presentation/spreading/state/SpreadingDetailState.kt:264`). |
| Compare by name | Closed | `viewerMatch` / `isViewer` never read `name`; the writers line (`SpreadingDetailState.kt:166`), the paused card (`OpeningImportPageScreen.kt:189-190` via `resolveText`) and the withdrawn card (`OpeningImportWording.withdrawn` with `LocalNeoViewerUserId.current`) all go through them. |
| Case ids | Fail-closed | Exact `==` (`core/model/NeoPersonRef.kt:132`); another case is Another, never Own. INFO-2. |
| Stale viewer in `remember` keys | None added | `resolveText` reads `LocalNeoViewerUserId.current` on each composition (`designsystem/.../NeoPerson.kt:35-36`); the spreading line takes `vm.viewerId` (`SpreadingDetailScreen.kt:361`, unchanged). No `remember` touched by the diff. |
| An id shown as text | Closed | Every new person goes through `NeoPersonRef.of` (`usableName` drops a name equal to the id, with `@`, or UUID-shaped, `core/model/NeoPersonRef.kt:54-55`); an id with no name reads "an unknown person"; `User.toString()` is redacted (`:26`). |
| "(you)" moving an action | None | Spreading: `blockedLine` returns early when `approve.allowed` (`SpreadingDetailState.kt:258`), so the writer match only picks a sentence. Opening paused card: Continue / Cancel come only from `canContinue` / `canCancel`, i.e. the server's actions (`OpeningImportPageController.kt:121`); "(you)" only changes the title when `canContinue` is false. Withdrawn card is text only. `APPROVAL_RUN_ACTIVE`'s `starter` (`AccountsA2Transport.kt:811`) has no screen consumer. |
| Mock data or mock "me" in production paths | Holds | The mock people are in `acc/data/mock/MockOpeningImportRepository.kt:413, 470, 483-487`, built only when `useMockData` (`app/di/NeoAppDi.kt:314-315`). `actor()` reads `MockAccountsIds.me()` / `myName()` on each call, which read the #209 `MockEnterpriseData.signedIn` (single writer `SignedInPublisher`, cleared on app close). No new global, no cached session, no new `var` in an `object`. The tests add no global writes. |
| Guards, baselines, build rules weakened | Untouched | No file under `build-rules/`, no `*baseline*`, Gradle file or script in the diff. The B3 tests are flipped from "name only" to stricter by-id assertions (`B3ReadS6bTest.kt`, `B3SweepLeftoverStarterTest.kt`), not loosened. |

## Findings

### INFO-1: the confirmer is a person on an id alone (Define said "the same takeIf")

- `acc/data/mapper/OpeningImportMapper.kt:56` uses `actedAt(dto.confirmedAt)`, so an id with no name and no time is a
  confirmer; the Define's `takeIf { name != null || confirmedAt != null }` would drop it.
- Scenario: a server sends `confirmedBy` before confirm (contract: `null`). The model holds a confirmer no screen draws
  (D6: no confirmer card); "(you)" still needs a matching non-blank id. No right is affected.
- Fix: none now. If a confirmer card is added, gate it on the status, not on `confirmer != null`. Same as the slice seat's
  LOW-1; I rate it INFO because nothing reads it.

### INFO-2: no case-folding test

- Ids compare exactly; a case mismatch can only hide "(you)". Optional one-line pin: `VIEWER.uppercase()` → Another.

### INFO-3: the mock's "another starter" can collide with the mock "me" by name

- `MockOpeningImportRepository.kt:487`: `MockAccountsIds.of("Sara Lind")` returns `me()` if the signed-in mock name is
  "Sara Lind". No demo session has that name today (`MockEnterpriseData.sessionFor`: Ava Thompson, Marcus Lee, Sofia
  Nilsen, Daniel Ahmed, Emma Johnson), and this is mock only.
- Fix: none needed; if a demo session is ever named "Sara Lind", give the other starter a fixed id instead of `of(name)`.

### INFO-4: the mock withdrawer and starter are the mock "me", not the page's actor

- `MockOpeningImportRepository.kt:470, 483`: the withdrawer is `MockAccountsIds.me()` whatever actor the test rig passes
  (the test uses `actor = KARI` and asserts against `me()`). Demo consistency only; the real server decides people.
- Fix: none for security.

## Agreement with the slice seat

I agree with `a1-review-security.md` (MERGE). Its LOW-1 (confirmer by id alone) is my INFO-1; its INFO-1 to INFO-4 still
hold. The fix round after it (`5701a0b53`) replaced the hard-coded mock names with the mock "me" read at call time; it
adds no process-global state and stays behind `useMockData`.
