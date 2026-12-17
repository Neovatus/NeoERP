# DS-PERSON-1 B3 App read · S6 review (correctness seat)

Range `f367b625b..af5da2c10` on `ds/person-1-b3-app-read` (NeoERP-App). The range includes `12d3ba0ca`, which the S5 review already covered.
- S6a: `db947cf85` red, `7a039c61c` green, report `ae9cda01d`.
- S6b: `00b737882` red, `924dc16b0` green, report `af5da2c10`.

Read only. Every citation below was checked with grep at `af5da2c10`. The BE contract is `ed95c8013`.

## Verdict: MERGE

No HIGH and no MEDIUM findings. Every row 6.1–6.9, gap 1, gap 2 and C11 is built and matches the Define.

## Row check

| Row | Where | Result |
|---|---|---|
| 6.1 | `JournalImportMapper.kt`: creator, confirmer, discarder in the detail and the summary; `JournalImportDto` / `JournalImportSummaryDto` | `of(id, name)` pairs each id with the same person's name. The creator keeps `isViewer = dto.yours`, so the server flag wins (R3). All DTO fields are `String? = null`. |
| 6.2 | `JournalImportMapper.kt:60` | `importer` is set only for `FILE_ALREADY_IMPORTED`. It reads `importedBy` with `importedByName` (fallback `confirmedByName`). The BE sends `importedBy = personIdOf(earlier.confirmedBy)` beside `importedByName = earlier.confirmedByName` (`JournalImportValidator.kt:472-473` at ed95c8013), so the id and the name are the same person. The words read `w.importer?.text(viewer, Inline)` and never a raw name. |
| 6.3 | `RecurringMapper.kt`: creator, updater, `statusChanger` (:89), run resolver, list updater | All are paired. `RecurringDetailContext.viewerId` is required and fed from `actorId`. |
| 6.4 gap 1 | `RecurringContributor(person)`; `RecurringWording.kt:253` `writtenBy` | `of(subject, name).named()` keeps a writer that has an id and no name. The test at `B3ReadS6aTest`/`S6b` :158-163 pins four cases: "Written by an unknown person", "Name (you)" by id, a name only, and "—" when there is neither. |
| 6.5 | `AccountsA4Transport.kt:123, 137` | The changer reads `changedBy` + `changedByName` with `.named()`. `current.updater` reads `updatedBy` + `updatedByName`. |
| 6.6 | `PeriodsMapper.kt:42`, `AccountsSetupMapper.kt:202`, `CalendarTabHolder.kt:169-176` | Both mappers use `of(id, name).actedAt(statusChangedAt)`. `statusTip(…, viewer)` is required; `AccountsCalendarTab` passes `LocalNeoViewerUserId.current`. A changer that has only an id now reads "an unknown person" instead of disappearing. |
| 6.7 | `AccountsA2Transport.kt:461/463, 685/687 → 823` `RefusalPeople` | One private reader replaces the two identical copies. Its `changer` keeps the person when there is a time, an id or a name; the old rule was a time or a name. `checkJournals` pairs `createdBy` with `createdByName`. `PeriodCloseViewModel.kt:558` now prefers a refusal changer that has an id but no name. That is right: it is the same act, and only its name is missing. |
| 6.8 | `YearEndMapper.kt:167` | `of(dto.byId, dto.byName)`. Read only; nothing shows it. |
| 6.9 gap 2 | `SieImportModels.kt:148` `personOf(p, at)` | Used in both `of` and the wire constructor. A stamp with a time keeps "Unknown person" / "an unknown person". A stamp with no time, id or name stays null. `SieResultState.kt:35` `isBy` goes through `viewerMatch`, so an unknown person never counts as "me" (fail closed). `SieResultPage.kt:290-296` already showed a line when `at` was set. |
| C11 | `SieImportListTexts.kt:70-71`, `OpeningImportWording.kt:434` | Both take a required `viewer`. Their screens pass `LocalNeoViewerUserId.current`. There is one test each (`sieListRowSaysYouByIdOnly`, `openingImportWithdrawnSaysYouByIdOnly`). |

Year-end and calendar agree:
- `YearEndMapper.kt:101/106/143/144` read `closedById` / `lockedById` beside the names.
- `CalendarYearLines` uses the same `CalendarYear.facts` people and `isMe` through `viewerMatch`.
- S6 does not change either.

## Out-of-Define fix: recurring VERSION_CONFLICT (`RecurringEditorViewModel.kt:329`)

The fix is right.
- `VERSION_CONFLICT` is not in `AccountsA4Details.CODES` (`AccountsA4Transport.kt:89-95`), so `details.a4` is null for it.
- `AccountsA4Transport.refusal` (:76-82) and `JournalsApi.kt:184` both put the A1 `current` in `details.journal`.
- Before the fix, the line therefore always said "an unknown person". The fallback `a4?.current ?: journal?.current` reads the real updater. The red test failed for the right reason (`ComparisonFailure` at :83).

Not adding `VERSION_CONFLICT` to `CODES` is also right. `of()` returns non-null A4 details only for codes in that set, and every A4 caller branches on that. Adding the code would change the behaviour of those callers for a words-only fix. The lead should note this deviation from the Define in the lane-ready file.

## Red tests and `: Unit`

- Both red commits change one test file each and nothing else: `B3ReadS6aTest.kt` (+112) and `B3ReadS6bTest.kt` (+194).
- The failures the reports give are the right ones: the own id read as Unknown, an id-only or time-only person was dropped, and the conflict line named nobody.
- Every `@Test` in both files declares `: Unit`. The only `fun` lines without it are local helpers (`words(…)`).
- Green-only tests (5 in S6a, 3 in S6b) cover word signatures that did not exist in the red commit. That is acceptable.

## Standing checks

- DTO ids are `String? = null`.
- "(you)" comes only from ids or server flags. A null or blank viewer reads "Unknown", never "(you)".
- Stored names are always shown.
- No new string, token or component. The baseline is unchanged. The S6b `.text(viewer, …)` calls need no `person-ok` marker.
- Neighbours: the builder's runs cover the import wizard, history, recurring, journals, period close, year-end, calendar, SIE, opening import and A4, with 0 failures.

## Findings

**INFO-1 — the opening-import `startedByName` is still name-only.**
- Where: `AccountsA2Transport.kt:809` and `OpeningImportMapper.kt:105`.
- The BE sends `startedBy` (`OpeningItemImportService.kt:807` at ed95c8013) beside the stored `startedByName` (`OpeningImportJdbcAdapter.kt:440`).
- Failure scenario: none today. No line words the starter with a viewer, so nobody can see a wrong "(you)". Once one does, the starter would never read "(you)".
- Fix: add a Define row in the opening-import slice (with `OpeningImportMapper.kt:55, 57`).

**INFO-2 — `IMPORT_QUEUE_FULL` `imports[].createdBy` is not read.**
- The App reads that list as strings and shows no person, so nothing is lost.
- Fix: none needed.

**INFO-3 — a discarder with an id and no name is not shown.**
- Where: `JournalImportWording.kt:373` `discarded` keeps `takeIf { it.name != null }`.
- Failure scenario: such a discarder (pre-B3 data without a name) gets the generic "discarded" notice, not "by an unknown person".
- This matches the A2m-1b wording, where the sentence without a person is valid. Change it only if the design wants an "unknown person" here, as in gap 1 and gap 2.

**INFO-4 — `NeoPersonRef.of(null, …)` sites outside accounts S6 remain.**
- Examples: allocations, budgets, approval limits, spreading, reports, people.
- They belong to later B3 slices and do not block this one.
