# DS-PERSON-1 B4 A1 (App PR #210): security and rights review

**Verdict: MERGE**

- Seat: security and rights (read only, no Gradle).
- Diff: `git diff origin/develop...origin/ds/person-1-b4-app` (App develop `e729997f9`, branch `6719f8114`).
- Spec: BE `origin/develop` (`dc9a1842a`) `docs/agents/ds-person-1/b4-define.md` §7 A1.
- Contract: BE `docs/api/accounts-c.md:34-36`, `accounts-opening-items-import.md:40-44, 262, 465`,
  `accounts-spreading.md:15, 362`, `accounts-approval-limits.md:434`.

No HIGH, no MEDIUM. One LOW and four INFO.

## Threat checks

| Threat | Result | Evidence |
|---|---|---|
| False "(you)" from a blank or null id | Closed | `NeoPersonRef.of` drops a blank id (`core/common/.../NeoPersonRef.kt:50`); `viewerMatch` gives Unknown for a blank or null id on **either** side (`:131`); `isViewer` the same (`:107`). Tests: `B3PersonReaders.assertFourReaders` (null, `""`, missing key, readers `VIEWER`/`""`/`null`), `B3SweepLeftoverStarterTest.aBlankReaderIsNeverTheStarter`, `B4A1PeopleIdsTest.theWriterLineNeverFiresOnANullOrBlankId`. |
| Compare by name | Closed | `viewerMatch` and `isViewer` never read `name`; every new call site uses them (`SpreadingDetailState.kt:166, 264`; `OpeningImportWording.kt:435` via `text(viewer, …)`; `OpeningImportPageScreen.kt:189` via `resolveText`). |
| Case differences | Fail-closed | Exact `==` (`NeoPersonRef.kt:132`): an id in another case is Another, never Own. See INFO-2. |
| Stale viewer after a user switch | Closed | Opening cards read `LocalNeoViewerUserId.current`, provided from `session.userId` each composition (`NeoEnterpriseShell.kt:155`); the spreading VM is keyed by `page.session` (`SpreadingBranch.kt:159`). Not changed by this diff. |
| Fail-open on a missing or null key | Closed | New DTO keys are `String? = null` (`OpeningImportDtos.kt:75, 125, 129`; `SpreadingDtos.kt:27`); the details reader skips `JsonNull` (`AccountsA2Transport.kt:791`). Old writer check `viewerId != null && it.id == viewerId` matched a blank reader against a `""` writer id; the new three-way check removes that. |
| An id shown as text (person-display rule 3) | Closed | Names go through `NeoPersonRef.of` (`usableName` drops a name equal to the id, holding `@`, or UUID-shaped, `NeoPersonRef.kt:54-55`); an id with no name reads "an unknown person" (`assertFourReaders` nameless case). `User.toString()` is redacted (`:26`). |
| Wording that moves rights | None | Paused card: Continue and Cancel come only from the server's `actions.continueRun` / `actions.cancel` (`OpeningImportPageController.kt:102-103, 121`); the starter's "(you)" only changes the title text when `canContinue` is false (`OpeningImportPageScreen.kt:189-192`). Withdrawn card: text only. Spreading writer: `blockedLine` runs only after `approve.allowed` is false (`SpreadingDetailState.kt:258-259`), so the writer match picks a sentence, never a button. `APPROVAL_RUN_ACTIVE` `starter` has no screen consumer; the refusal text ignores it (`OpeningImportWording.kt:361-362`). `isImporter` (pre-existing, `Controller.kt:198`) uses `viewerMatch == Own`. |
| Mock ids out of production paths | Holds | `usr-sara-lind` / `STARTER_ID` only in `features/accounts/data/mock/MockOpeningImportRepository.kt:413, 484` and tests; the mock is built only under `useMockData` (`NeoAppDi.kt:308-309`). See INFO-3. |
| Guards, baselines, build rules | Untouched | No change under `build-rules/`, any `*baseline*`, Gradle files or `scripts/`. B3 tests are flipped to stricter by-id assertions, not loosened (`B3ReadS6bTest.kt:225-246`, `B3SweepLeftoverStarterTest.kt:22-60`). |

## Findings

### LOW-1: confirmer now a person on an id alone (harmless, documented deviation)

- `composeApp/.../data/mapper/OpeningImportMapper.kt:56` uses `actedAt(dto.confirmedAt)` instead of the Define's
  `takeIf { name != null || confirmedAt != null }`, so an id with no name and no time is a confirmer.
- Scenario: a server sends `confirmedBy` for a not-yet-confirmed import (contract says `null` before confirm,
  `accounts-opening-items-import.md:40`). The model holds a confirmer that no screen draws (Define D6: no confirmer card).
  No right is affected; "(you)" still needs a matching id.
- Fix: none needed now. If a confirmer card is ever added, gate it on `status == Confirmed`, not on `confirmer != null`.
  Pinned by `B4A1PeopleIdsTest.openingConfirmerIdWithNoNameAndNoTimeIsStillAPerson`; listed in the report's Deviations.

### INFO-1: `NeoPersonRef.of` stores the id untrimmed

- `core/common/.../NeoPersonRef.kt:50` keeps `userId` as sent (only blank is dropped) while `usableName` compares the
  trimmed id. A padded id never equals the reader's id, so it fails closed. Pre-existing; no change asked.

### INFO-2: no case-folding test

- Ids compare exactly. BE `personIdOf` sends the canonical lowercase UUID; a case mismatch can only hide "(you)", never add it.
  A one-line test (`VIEWER.uppercase()` → Another) would pin it; optional.

### INFO-3: mock people live in `commonMain`

- `MockOpeningImportRepository` is in `commonMain/.../data/mock/` (project pattern; `IMPORTER_ID` was already there). It is
  reachable only through `useMockData`. Not a mock-or-test source set in the strict sense, but no production path builds it.

### INFO-4: `APPROVAL_RUN_ACTIVE` starter read but not shown

- `AccountsA2Transport.kt:811` now reads `startedBy`; no screen draws `details.starter`. If one is added, it must draw it
  through the person piece and keep the next step on the server's `actions`.
