# App PR #207 (`ds/person-1-b3-app-null` → `develop`, head `7a286a9d1`): correctness review

**Range.** `origin/develop...7a286a9d1`, 3 commits: `3f576e2b5` red, `ec9a73ecc` green, `7a286a9d1` report.

**How I worked.** Read-only: `git fetch -q`, `git diff`, `git show`, `git grep`, plus the BackEnd migrations at `origin/develop`. I ran no Gradle. The run results quoted below are the builder's.

## Checks

### 1. The five fields: null reads as Unknown, never Own. OK.

| Field | Domain path | Result for a `null` id |
|---|---|---|
| `JournalRowDto.createdBy` | `JournalsMapper:44-45`: `createdBy` (now `String?`) and `creator = NeoPersonRef.of(dto.createdBy, dto.createdByName)` | Unknown; the stored name is kept |
| `JournalDetailDto.createdBy` | `JournalsMapper:117-118`: `of(createdBy, name, isViewer = youCreated)`. The editor gets `creatorId = detail.createdBy` (`JournalEditorRules:85`, VM `:523/:668`) | Unknown, unless the server's `youCreated` says so (the flag wins, as designed) |
| `SieImportDto.createdBy` | `SieImportMapper:117`: `SieImportStamp.of(NeoPersonRef.of(createdBy, name), at)` | Unknown; the stored name is kept |
| `RecurringContributorDto.subject` | `RecurringMapper:82` | `subject = null`; see check 2 |
| `WriteOffPersonDto.subject` | `SalesDocumentMapper`: `NeoPersonRef.of(it.subject, it.name)` | Unknown; the stored name is kept |

- Nothing in presentation or mappers compares the raw `createdBy` string. `git grep createdBy` outside the DTOs finds only the mappers that build refs and the mock.
- **Journal editor stays fail-closed.**
  - `isMine(actorId) = !exists || creatorMatch(actorId) == Own`, with `creatorMatch = NeoPersonRef.of(creatorId, null, isViewer = createdByYou).viewerMatch(actorId)`.
  - With no id and no flag this is Unknown, so "Post my own journal" stays hidden (`postOwnVisible` at `JournalEditorRules:797`).
  - The test checks `showPostOwn == false` for 3 readers.
- **Recurring contributors never decide "is it me".** "You contributed" is the server's `youContributed`. `RecurringContributor.subject` is read only by the mapper; the screen reads only `name` (`RecurringDetailScreen:219`).

### 2. `RecurringMapper:82`: a real fix. OK.

- **Old code:** `filter { it.subject.isNotBlank() }`. The live reader is `AccountsJson.tolerant` with `coerceInputValues = true`, so a `null` subject became `""`, and a named contributor was **dropped**. That is a BFL 5 kap. loss, and it went red in the builder's run with "List is empty".
- **New code:** `map { RecurringContributor(subject.blank(), name.blank()) }.filter { subject != null || name != null }`.
  - A stored name is always kept, with or without an id.
  - A blank id becomes null.
  - A fully empty contributor (`{}` or both fields blank or null) is filtered out, so it never becomes a row.
- **Remaining case (pre-existing, Finding 2).** A contributor with an id but no name is kept in the model, but "Written by" shows names only (`mapNotNull { it.name }`). An unnamed writer is therefore left out of the line rather than shown as "an unknown person". Old and new code behave the same here.

### 3. The sweep is complete. OK.

I ran my own grep of `features/accounts/data/**` for `(userId|UserId|subject|Subject|actorId|ActorId|[a-z]By): String` without `?`, and a second pattern for `actor|owner|creator|requester|decider|poster|approver|uploader|by…: String`. The only hits besides the mocks are the ones the builder lists:

- `ApprovalLimitsDtos.kt`:
  - `:85`, `:242`, `:244`: read fields with default `""`;
  - `:271`: a read field with default `""` (`StandInCandidateDto`, the candidate list);
  - `:276-277`: a request body (`StandInBodyDto`).
- `ItemApprovalDtos.kt:27, 37, 41, 118`: read fields with default `""`.

Every other person-id key (`postedBy`, `approvedBy`, `decidedBy`, `requestedBy`, `confirmedBy`, `closedById`, `lockedById`, `submittedBy`, …) is already `String?`; the grep finds none non-null.

- **Remaining fields fail closed.** The main reader (`AccountsJson.instance`) does not coerce, so an explicit `null` on a `String = ""` field refuses the whole answer. Nothing misreads it as a person, but the page fails to load (Finding 1).
- **Why leaving them is defensible.** The builder's reason (UUID columns, not routed through `personIdOf`) is consistent with B3 D2′: D2′ only nulls subjects that are not UUIDs, at the places it routes.
- **Condition.** If a later BE slice routes any of these through `personIdOf`, the App must change first. The report says so.

### 4. Tests. OK.

- **`PersonIdNullReadTest`** has 5 tests and all 5 were red, 4 of them at decode. Each test:
  - decodes a real contract example with an explicit `null`;
  - asserts the id is null and the stored name is kept;
  - asserts `viewerMatch` is Unknown for the reader's own id, `""` and `null`;
  - asserts the screen words show the name with no "(you)";
  - for the journal detail, also asserts the editor's `showPostOwn == false`.

  This is strong. The recurring test goes through the real tolerant reader, which is the one that hid the drop.
- **SIE `SOMETHING` → `INFO`.** The swap only changes the test's local copy of the example (`wire.replace(...)`). It does not touch the mapper or the shared fixture. The deliberate refusal of an unknown severity stays in the mapper and stays covered by the existing SIE severity tests (`SieImportCheckStepFixesTest` uses the same swap). Nothing is hidden: the person assertions run after a successful decode, and the red run failed earlier, at the `createdBy` decode.
- **`RecurringDtoTest` companion now `internal`.** Fine. It is test-only, the visibility is module-internal, and nothing else changes; it is there only so the new test can reuse `DETAIL_EXAMPLE` without a copy.

### 5. No request body changed and no baseline grew. OK.

- The 10 changed files are DTO read classes, 2 domain models, 1 mapper, 2 tests and the report. `StandInBodyDto` and other request bodies are untouched.
- No baseline file is in the diff. `person-display-baseline.txt` stays empty.

## Findings

1. **INFO.** The fields left non-null with a `""` default (`ApprovalLimitsDtos` `userId` / `awayUserId` / `standInUserId`; `ItemApprovalDtos` `byUserId` / `userId`) are read by the strict `AccountsJson.instance`. If the BE ever sends `null` there, the whole page fails to load (fail-closed, not a misread).
   - Today the BE writes them from UUID columns, so this is acceptable.
   - Suggest a backlog row on the B3 BE slices: "before routing these through `personIdOf`, make them `String?` in the App".
2. **INFO (pre-existing).** Recurring "Written by" uses `contributors.mapNotNull { it.name }`, so a contributor with an id but no name is left out instead of reading "an unknown person". This is unchanged by this PR. It conflicts mildly with "an act that happened is always a person"; it could go with a later recurring touch.
3. **INFO (pre-existing).** `SieImportStamp.of` drops the person when there is no id, no name and no flag, even when `createdAt` is set. This is unchanged here; the same pattern already exists elsewhere (`actedAt`).

## Verdict

**MERGE.** 0 HIGH, 0 MEDIUM, 0 LOW, 3 INFO.
