# DS-PERSON-1 B3 App read lane, S5 (journals) · correctness seat

## Scope

- Range: NeoERP-App `cf2b917e7..f367b625b` on `ds/person-1-b3-app-read`.
  - S5a: `efaa00ea3` red, `2be92bdb1` green, report `63601ab82`.
  - S5b: `1f53243d7` red, `9f98b5743` green, `65d03534c` rule fix, report `f367b625b`.
- One commit landed after the range while I reviewed, `12d3ba0ca`. It changes only `AutoReversalCard.kt`; see ruling (1).
- Read only: no Gradle run, no checkout. Line numbers are at `12d3ba0ca`, the current HEAD, checked with grep.
- `A/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`.

## Rows 5.1–5.7

Every new DTO field is `String? = null`:
- `JournalRowDto.submittedBy`, `postedBy`
- `JournalRejectionDto.byId`
- `JournalDetailDto.updatedBy`, `submittedBy`
- `JournalTimelineEventDto.actorId`
- `JournalSourceDto.requestedBy`, `approvedBy`
- `JournalImportRefDto.importedBy`
- `JournalAutoReversalDto.authorisedBy`, `cancelledBy`
- `ScheduledReversalDto.authorisedBy`

In every mapper change, the id key is paired with its own name key.

| Row | Mapper | Words (with the reader) |
|---|---|---|
| 5.1 | `JournalsMapper`: `of(dto.submittedBy, …)`, `of(dto.postedBy, …)`, `JournalRowRejection(of(it.byId, it.byName), …)` | `JournalsListContext.viewerId` is required. It is built at `JournalContexts.kt:37` from `JournalsHost.kt:159` `actorId`. `statusCell(row, viewer)` is required. |
| 5.2 | `of(dto.updatedBy, …).actedAt`, `of(dto.submittedBy, …).actedAt` | The editor's conflict words and `JournalEditorRules` use `context.actorId`. |
| 5.3 | `of(it.actorId, it.actorName)`. The stand-in is `of(detailText("forUserId"), detailText("forName")).named()`. | `timeline(d, f, viewer)`, `approvedStep(…, viewer)` and `JournalWording.timeline(…, viewer)` are all required. |
| 5.4 | `of(dto.requestedBy, …)`, `of(dto.approvedBy, …)` (`.named()`) | `sourceApprovals(…, viewer)` and `JournalYearEndTexts.source(…, viewer)` (`LocalNeoViewerUserId`) are required. |
| 5.5 | `of(it.importedBy, it.importedByName).named()` | `sourceJournalImport`, `SourceWords.JournalImport.viewer` and `SourceDocumentLinks.resolve(…, viewer)` are required. |
| 5.6 | `authoriser` and `canceller` by id + name; `ScheduledReversalMapper` `of(dto.authorisedBy, …)` | `AutoReversalCard` lines use `ctx.actorId`. `AutoReversalListContext.viewerId` is required; `RecurringBranch.kt:93` passes `actorId`. |
| 5.7 | `current.updatedBy`. `poster` and `reverser` are `of(id, name).named()`; an id with no name is still a person. | `detailChangedBy`, `alreadyPosted` and `alreadyReversed(…, viewer)` are required. `JournalWordsContext.viewer` is set by the journal detail (`JournalDetailViewModel.kt:654`) and the editor (`JournalEditorViewModel.kt:695`). |

The diff adds or removes no `viewerMatch` or `isViewer(` call. It adds no string, token, component or baseline entry.

No production call passes `null` as the viewer. The only new `null`s in `+` lines are `changes = null` and the
`alreadyReversed(number, null, null, actorId)` reverser and time.

## History grouping

`A/presentation/journals/state/JournalDetailState.kt:541, 557-560`:
- Only consecutive `UPDATED` events fold. The loop checks `events[j + 1].kind == "UPDATED"`.
- Job events fold only by an equal `actorSource`. This rule is unchanged.
- Person events fold only when `a.actor.userId != null && a.actor.userId == b.actor.userId`.
- A blank id becomes `null` in `NeoPersonRef.of` (`takeIf { isNotBlank() }`), so it never folds.
- Names are never compared.

The tests in `B3ReadS5aTest.kt` cover each case:
- same id → 1 row, "2 changes" (`:117`);
- same name with different ids → 2 rows (`:124`);
- null, missing or blank ids → 2 rows (`:131-135`);
- another event in between → no fold (`:139`).

## Red tests

- `efaa00ea3` and `1f53243d7` each contain only their test file.
- S5a: 11 tests run, 8 fail. Seven fail with "own id is Own expected:<Own> but was:<Unknown>", and the fold test fails with
  `expected:<1> but was:<2>`. The three grouping guards pass on both sides by design.
- S5b: 9 tests run, 9 fail. In each, the own id reads Unknown or the id-only person is dropped.
- Both failure kinds are the right reason: the old code ignored the id keys.
- All `@Test` functions declare `: Unit`: 14 in S5a, 12 in S5b. The only `fun`s without it are nested helpers
  (`B3ReadS5aTest.kt:165`, `B3ReadS5bTest.kt:155`).

## Rulings

**(1) Rule fix `65d03534c` (`AutoReversalCard`).**
- The flagged `ctx.actorId` is the viewer argument of `JournalWording.who(it, viewer = …)`. It only decides "(you)" and
  is never shown, so rule 3 flagged a false positive.
- Moving it into a local `reader` sidestepped the rule the same way as the S1–S2 LOW-1. `reader` does not match the
  rule's `ID` pattern, so a later `raw(reader)` would go unseen.
- The right form is `// person-ok:` on the line. Commit `12d3ba0ca`, just after the range, does exactly that: it removes
  the local and keeps `viewer = ctx.actorId` with `// person-ok: the reader's id, for "(you)" by the ids only` at
  `AutoReversalCard.kt:65, 108, 114`.
- Closed by `12d3ba0ca`. Merge the branch at or after that commit.

**(2) `JournalWordsContext.viewer` keeps a `null` default (33 sites).** Acceptable until the sweep:
- The default fails closed.
- The two journal pages that can get `ALREADY_POSTED` / `ALREADY_REVERSED` set it.
- The callers that leave it out word a person-free code:
  - budgets, allocations, SIE, recurring and spreading refusals;
  - `JournalPageSupport.kt:69` (load refusal);
  - `AccrualDialogState.kt:601` (it creates journals; it does not post or reverse an existing one).

**(3) 409 `AUTO_REVERSAL_STATE` `cancelledBy` is not read.** Correct by Define C6: the App shows no person there, and the
words come from the status only.

## Findings

No HIGH, MEDIUM or LOW findings within the range once `12d3ba0ca` is included.

**INFO-1 · The verdict depends on `12d3ba0ca`.** Without it, `65d03534c` leaves the same rule-3 sidestep as the S1–S2
LOW-1. The lane-ready and merge must name a SHA at or after `12d3ba0ca`.

**INFO-2 · Remaining no-viewer journal contexts.** `AccrualDialogState.kt:601` and `JournalPageSupport.kt:69` build
`JournalWordsContext` without the viewer. They are harmless today: no person-naming code is reachable. They belong in the
required-viewer sweep.

## Verdict

**MERGE at `12d3ba0ca` or later.**
- Rows 5.1–5.7 are built, with each id paired to its own name.
- Grouping folds only consecutive changes with the same non-null, non-blank id, never by name.
- The red tests fail for the right reason, and every `@Test` declares `: Unit`.
- The rule-3 sidestep is already replaced by `// person-ok:`.
