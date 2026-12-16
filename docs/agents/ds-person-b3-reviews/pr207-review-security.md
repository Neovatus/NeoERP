# PR #207 security review: B3 App, person ids may be null

Range `origin/develop...7a286a9d1` (3 commits: red `3f576e2b5`, green `ec9a73ecc`, report `7a286a9d1`), NeoERP-App.
Read-only review. No Gradle run, no checkout, no commit.

**Counts: 0 HIGH, 0 MEDIUM, 0 LOW, 5 INFO. Verdict: MERGE.**

## Checks

### 1. A null id never becomes "it is me"

| Site | Evidence | Result |
|---|---|---|
| Journal editor, "Post my own journal" | `JournalEditorRules.kt:797` `postOwnVisible = access.canPostOwnDraft && s.isMine(ctx.actorId) && …`; `:882-891` `isMine = !exists \|\| creatorMatch(actorId) == Own`; `creatorMatch = NeoPersonRef.of(creatorId, null, isViewer = createdByYou).viewerMatch(actorId)`. `creatorId` gets `detail.createdBy` (`JournalEditorRules.kt:85`, `JournalEditorViewModel.kt:523, 668`). With `createdBy = null` and no `youCreated` flag, `viewerMatch` gives Unknown (`NeoPersonRef.kt:86-95`: a blank id on either side is Unknown), so not mine. The server's `youCreated` still decides first. | Pass. The BE enforces the rule anyway (`TwoPersonPolicy.decide` on `caller.subject`). |
| Journal list | `JournalsMapper` builds `creator = NeoPersonRef.of(null, name)`. No presentation code reads `JournalRow.createdBy` (a `git grep` finds only the mock repository and the editor). "You wrote it" comes from the server's `youContributed` (`JournalsListState.kt:439-447`). | Pass |
| Write-off undo asker and confirmer | `SalesDocumentMapper.kt:94-95` `NeoPersonRef.of(it.subject, it.name)` is unchanged. A null subject gives `User(null, name)`, and `viewerMatch` is Unknown. The App only checks that the people are there and shows the words; the server owns the two-person rule. | Pass |
| Recurring contributors | `RecurringContributor.subject` is not used for any "me" decision. The detail shows names only (`RecurringDetailScreen.kt:219`). "You contributed" is the server's `youContributed` (`RecurringDetailState.kt:170`, `RecurringEditorState.kt:425`). | Pass |
| SIE import | `SieImportMapper.kt:117` `NeoPersonRef.of(dto.createdBy, …)` is unchanged. A null id gives Unknown. "Yours" stays the server flag. | Pass |

The red tests in `PersonIdNullReadTest` cover each site. Each asserts that the reader's own id, a blank id and null all give Unknown, with no "(you)", and that `showPostOwn` is false.

### 2. Stored names are kept (BFL 5 kap.)

- `RecurringMapper.kt:82` used to drop a contributor with a blank subject. Under the tolerant reader (`RecurringJournalsApi.kt:24`), a null subject was coerced to `""`, so the stored name was lost. It now keeps a contributor that has an id or a name, and `blank()` turns `""` into null. Pass. This is a real fix: it closes a loss of a stored name that the red test proved (`NoSuchElementException`).
- Journal list and detail, SIE and write-off still map `createdByName` / `name` unchanged. Pass.

### 3. Fields left non-null still fail closed

- `ApprovalLimitsDtos.kt:85, 242, 244` and `ApprovalStandInsApi` are read with `AccountsJson.instance` (`ApprovalLimitsApi.kt:36`, `ApprovalStandInsApi.kt:24`). That reader has no `coerceInputValues`, so a `null` fails the whole read. Pass.
- `ItemApprovalDtos.kt` (`byUserId`, `userId`) is embedded in the journal, payment, refund and spreading details. Journal, payment and refund use `instance` or the A2 transport default, so a null fails the read. Spreading uses `AccountsJson.flow`, which coerces; see INFO 1. Every "the step I decided" check uses the raw id through `viewerMatch` (`ApprovalStepsRules.kt:204`, `JournalDetailViewModel.kt:700`, `PaymentDetailState.kt:270`, `RefundDetail.kt:278`, `SpreadingChangeRules.kt:170`), so a coerced `""` reads Unknown, never Own.

### 4. No request body changed

The five DTOs (`JournalRowDto`, `JournalDetailDto`, `SieImportDto`, `RecurringContributorDto`, `WriteOffPersonDto`) are response types only; `git grep` finds them used only as decode serializers and mapper inputs. No `*Api.kt` changed. Request fields in `ApprovalLimitsDtos.kt:276-277` are untouched. Pass.

### 5. Risk pins

`risk-check` gives RISK through the existing `data/mapper/**`, `data/remote/**` and `domain/**` globs. The only new files are a test and the report. No new path needs a pin, and `docs/risk-paths.txt` is unchanged. Pass.

## Findings

1. **INFO: on spreading, a null `byUserId` reads as an Unknown person, not a failed read.** `SpreadingApi.kt:45` reads with `AccountsJson.flow` (`coerceInputValues = true`), so a `null` `byUserId` / `userId` becomes `""`. "Is it me" is still safe (`SpreadingChangeRules.kt:170`: Unknown, never Own). But if `byName` were also null, `deciderOf("", null)` (`ItemApprovalModels.kt:41`) shows **System** for a step a person decided. Today the BE writes these fields from UUID columns (report §Sweep), so this cannot happen now. If a later slice makes them nullable on the wire, make the App change first, as the report says. Fix: none now. Note it for that slice.
2. **INFO: `JournalRow.createdBy` / `JournalDetail.createdBy` are nullable, with no presentation reader except the editor's `creatorId`.** The KDoc at `JournalModels.kt:476` ("never compare the session id with createdBy") still holds. Fix: none.
3. **INFO: the recurring filter keeps a contributor that has an id but no name.** It then shows nowhere (the screen lists `mapNotNull { it.name }`). This is not a leak, and the count is unchanged. Fix: none.
4. **INFO: the test companion was widened to `internal`.** `RecurringDtoTest` examples are test-only, so this is no production exposure.
5. **INFO: open items carried over from PR #205 are unchanged by this PR.** These are the BE bank `change()` name keys, the demo mocks' `OWN_BANK_CHANGE` name compare, the unused `actorName` parameters, and the BE id gaps from define §3.4.

## Verdict

**MERGE.** All five checks pass. A null id never reaches Own, "(you)" or "Post my own journal". Stored names are kept, including the real `RecurringMapper` fix. The fields left non-null fail closed except on spreading, where they fail safe to Unknown (INFO 1). No request body changed, and no new pins are needed.
