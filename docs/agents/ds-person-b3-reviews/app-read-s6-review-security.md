# DS-PERSON-1 B3 App read S6 (import, recurring, periods, calendar, year-end, SIE): security review (money, rights, data exposure)

**Range:** `NeoERP-App` `f367b625b..af5da2c10` on `ds/person-1-b3-app-read`.

| Part | Commits |
|---|---|
| S6a | `db947cf85` red, `7a039c61c` green |
| S6b | `00b737882` red, `924dc16b0` green |
| Also in range | `12d3ba0ca`, the S5b person-ok follow-up |

Reports: `b3-app-read-s6a-report.md`, `b3-app-read-s6b-report.md`.

**Method:** read only (no Gradle, no checkout, no commit). Paths are relative to `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/` unless stated.

## Checks

### Request bodies

Not affected. The new ids are fields on response DTOs only (`AccountsA0/A2/A3/A4Dtos`). The refusal-detail keys `changedBy`, `createdBy`, `updatedBy` and `importedBy` are read only into `NeoPersonRef.of(id, name)` (`data/remote/AccountsA2Transport.kt:823-843`, `AccountsA4Transport.kt`, `data/mapper/JournalImportMapper.kt`).

### Enablement and "is it me" decisions

None of the decisions in scope reads a new id: period close/reopen/lock, year-end close/lock/suspense override, recurring run/approve, and import confirm/approve/withdraw. The diff adds no `viewerMatch`/`isViewer(` line. The existing decisions read only ids that were there before this range:

- **Period re-read:** `presentation/periods/PeriodCloseViewModel.kt:510` reads `history.last.actor`. This range changes only `statusChanger`.
- **Year actions:** `presentation/yearend/actions/YearActionController.kt:252-258` reads `history.actor` and the facts' `reopener`/`locker` with `byYou`.
- **Calendar:** `presentation/calendar/CalendarYearLines.kt:57` reads `closer`/`locker`/reopen.
- **SIE:** `presentation/sie/imports/result/SieResultState.kt:35` reads the stamp, which already carried `byId`.
- **Journal import:** `presentation/journalimport/JournalImportWording.kt:359` calls `import.creator.viewerMatch(null)`, so only the server's `yours` flag can make it Own. The creator's new id cannot, because the viewer passed in is null. Its own KDoc says "the server's flag only".

The new people are used only in wording, through `who(…, viewer)`, `text(viewer)` or `resolveText()`:

- statusChanger, import creator/confirmer/discarder/importer
- recurring updater/creator/statusChanger/resolver/contributors
- suspense-override `madeBy`
- the refusal changer and journals

`RecurringContributor` changes from `subject` to `person`. Its only reader is `RecurringWording.writtenBy` (`presentation/recurring/ui/RecurringDetailScreen.kt:219`). `subject` had no decision reader before this range either.

### Gap 1 and gap 2

Both show "Unknown person" or "an unknown person". They never show "(you)" and never show an id.

- **Gap 1, recurring writer:** a writer with an id but no name is kept (`RecurringMapper.kt:83`, `of(subject, name).named()`). It is worded by `JournalWording.who`.
- **Gap 2, SIE stamp:** a stamp with a time is kept as a person (`domain/model/SieImportModels.kt`, `personOf(p, at)`).
- **Why no "(you)":** `NeoPersonRef.text` returns the unknown label whenever the name is null, before it checks the viewer (`core/common/.../core/text/NeoPersonText.kt:35-36`). So a nameless person never reads "(you)", even when the id matches.
- **Why no id:** the id is only stored in `userId`, and `toString` is redacted (`NeoPersonRef.kt:26`).

### `RefusalPeople`

Fail-closed (`AccountsA2Transport.kt:823-843`):

- It builds only `NeoPersonRef.of(id, name)`. A blank id becomes null, and it never sets an `isViewer` flag.
- `changer` keeps a person only when there is a time, an id or a name.
- `checkJournals` writers are always a person, reading "Unknown person" when nameless.
- Its users are period-close and year-end refusal wording only.

### VERSION_CONFLICT fallback

Wording only. `presentation/recurring/state/RecurringEditorViewModel.kt`: `current = a4?.current ?: journal?.current` feeds only `RecurringWording.conflict(…)` into `RecurringEditorNotice.Conflict`. It sends nothing and enables nothing.

### Viewer sources

| Screen | Where the viewer id comes from | Rebuilt on user switch |
|---|---|---|
| Journal import | `LocalNeoViewerUserId` (blank → null), `journals/route/JournalImportBranch.kt` | Yes, in `remember` |
| Recurring detail | `actorId` (= `session.userId`, blank → null), `RecurringBranch.kt` | Yes, in `remember` |
| Calendar, SIE list, import history, opening import | `LocalNeoViewerUserId.current` at the call site | Not cached |

### person-ok follow-up (`12d3ba0ca`)

This fixes the S5 LOW-1 sidestep. `presentation/journals/state/AutoReversalCard.kt:65, 108, 114` now pass `ctx.actorId` inline as `who(…, viewer = …)`, with a `// person-ok:` marker on each line. The `reader` local is gone.

### Mock ids

They stay in `data/mock/`. The changes are in `MockJournalImportsRepository`, `MockPeriodsRepository`, `MockRecurringJournalsRepository` and `MockYearEndRepository`.

### build-rules, baselines, pins, risk-paths

All unchanged. `git diff --stat f367b625b..af5da2c10 -- build-rules docs/risk-paths.txt scripts '*baseline*'` is empty. `scripts/risk-check.sh f367b625b..af5da2c10` gives **RISK** with 28 paths: mappers, DTOs, transports, domain, and the import/recurring/period/calendar/year-end/SIE presentation. That is the set this range should hit.

## Findings

**INFO-1.** `JournalImportWording.ownReadOnly` (`:359`) still decides "your own check" by the server's `yours` flag only (`viewerMatch(null)`), although the import now carries `createdBy`. This is safe: it fails closed and the server flag is authoritative. If someone later switches it to the id, that would be an "is it me" change and needs its own review.

No HIGH, MEDIUM or LOW findings. The S5 LOW-1 is resolved by `12d3ba0ca`.

## Verdict

**MERGE.** S6 changes only what is shown:

- No request body, enablement or "is it me" decision reads a new id.
- Gaps 1 and 2 read "Unknown person", never "(you)" and never an id.
- `RefusalPeople` and the VERSION_CONFLICT fallback are fail-closed and wording-only.
- Viewer ids come from the session, and the cached contexts are rebuilt on a user switch.
- Mock ids stay in the mocks.
- No build-rules, baselines, pins or risk-paths changed.
