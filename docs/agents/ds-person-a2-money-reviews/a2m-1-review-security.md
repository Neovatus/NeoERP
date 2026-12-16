# A2m-4 round 2 and A2m-1 (journals) security review

- Range: `f3f122b57..603ded14f` on `origin/ds/person-1-a2-money` (NeoERP-App): `7ba749ece` / `6fd193550` (A2m-4 round 2 red / green),
  `dd3b5d28f` / `6fb434e17` (A2m-1 red), `2d5f394a3` (A2m-1 green), `603ded14f` (report).
- Seat: security (money and rights: journal post, approve step, reverse, editor post, period close; separation of duties; audit "who did it").
- Sources: `docs/agents/ds-person-1/a2-money-define.md` (§3.3 C9 table, §3.4 gaps, §4, §5), `docs/agents/ds-person-1/define.md` C9,
  `a2m-4-report.md`, `a2m-1-report.md`, the earlier `a2m-4-review-security.md`, `scripts/risk-check.sh origin/develop..603ded14f` (RISK),
  `docs/risk-paths.txt`. For the server side of finding 2, read only: BackEnd `origin/develop`
  `services/accounts-service/.../service/journal/JournalPostingService.kt`.
- Read only. No Gradle run. Line numbers are at `603ded14f`. `P` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts`.

## Summary

All five C9 sites are now decided by the ids or the server's flag only. Nothing is decided by a name. A same-named colleague is
Another when the ids differ, and Unknown when an id is missing. It is never Own.
- Editor post: `JournalEditorViewModel.kt:882-897`.
- Detail post, approve step and reverse: `JournalDetailViewModel.kt:684-691, 698-705, 718-727`.
- Period close: `PeriodCloseViewModel.kt:490, 505-514, 533`.

All of them go through the shared `NeoPersonRef.viewerMatch`. Its order is the server flag, then a blank id on either side
(Unknown), then the id compare (`core/common/.../core/model/NeoPersonRef.kt:86-95`).

Unknown never shows the success and never says that someone else did it. Instead:
- the period sheet stays with `STILL_UNCERTAIN`;
- the editor shows `JournalEditorNotice.Uncertain`;
- the detail keeps the dialog and the attempt.

The server still holds every gate, and no request body changed:
- post: two-person rule C-6 and the Owner exception C-7, in `TwoPersonPolicy.decide`;
- approve: `approval.allowed`, `ownerSelfApproval`;
- period: `actions`.

"(you)" comes only from the ids or the server flag. Stored names are kept when the time is missing (`actedBy`,
`JournalsMapper.kt:167`), so the BFL 5 kap. trail is intact. No display reads an e-mail.

Counts: HIGH 0, MEDIUM 0, LOW 3, INFO 6.

## Findings

### 1. LOW: approve step: a decided step with a blank `byUserId` and no name reads "taken by" (Another), not Unknown
- File: `P/presentation/journals/state/JournalDetailViewModel.kt:698-705`, with `P/domain/model/ItemApprovalModels.kt:42-43`
  (`deciderOf`) and `P/data/mapper/ItemApprovalMapper.kt:71`.
- Evidence: `deciderOf("", null)` returns `NeoPersonRef.System()`. `viewerMatch` maps every non-User to **Another**
  (`NeoPersonRef.kt:94`). So a decision whose DTO `byUserId` is the default `""` (define §3.3: "a blank one is Unknown") and that has no
  `byName` goes to the Another branch. That branch drops the attempt, closes the dialog and shows `taken(System…)`: "{system words}
  approved this step at …". This is a "another one did it first" claim with no id behind it, and the reader may be the person who
  approved. The test `aStepTakenWithTheDtosBlankIdIsUncertain` (`JournalViewerMatchTest.kt:159-166`) covers a blank id **with** the
  reader's name (→ `User(null, name)` → Unknown) only. Nothing is sent, and the BE contract says a human decision always carries
  `byUserId` (approval-limits contract `StepDecision`), so this is unlikely and words only.
- Fix: decide "is it me" on the raw id, as `ApprovalStepsRules.mineOf` already does (security L1 there:
  `NeoPersonRef.of(decided.byUserId, null).viewerMatch(actor)`). Keep `decider` for the words only. Alternatively, in the local `match`
  helper treat a `System` decider with a blank `byUserId` as Unknown. Add a test: `ItemStepDecision("", null, …)` → no "taken", the
  attempt is kept.

### 2. LOW: editor `isMine` counts a missing id as mine; it only offers "Post my own journal" to the Owner, and the server holds
- File: `P/presentation/journals/state/JournalEditorRules.kt:878-879` (`createdByYou ?: (creatorId == null || creatorId == actorId)`),
  only reader `:797` (`postOwnVisible = access.canPostOwnDraft && s.isMine(...)`). The line is unchanged in this range
  (`4abc060d0`, 2026-10-27).
- What it offers: `postOwnVisible` drives the "Post my own journal" button (`showPostOwn`, `postOwnEnabled`), the owner subtitle and the
  opening-balances notice wording. It gates nothing else: edit, save and submit follow `access.*` (`:784-790`, `:869-871`). Delete and
  withdraw follow the server's `actions`. `canPostOwnDraft` is `companyOwner && post` (`P/presentation/AccountsAccess.kt:308`), so only
  the Company Owner can ever see it.
- Fail-open cases: (a) an older server with no `youCreated` **and** a loaded draft with no `createdBy`; (b) `createdBy == ""` and a
  blank `actorId` (journals get `actorId.orEmpty()`, define §3.3). In both cases an Owner is offered the own-journal confirm, with the tick
  "I am posting my own journal as the Company Owner", on a colleague's draft. The server reads `youCreated` from the detail today, so
  (a) needs an old server.
- Server: `JournalPostingService.kt:208-226` (BE `origin/develop`) runs `TwoPersonPolicy.decide(caller.subject, journal.contributors,
  caller.companyOwner, command.ownerSelfApproval)`. A real contributor is refused `TWO_PERSON_RULE` unless they are the Owner with the
  tick. For a non-contributor, `ownerSelfApproval` "is ignored there (recorded false)" (`:270`). So no separation-of-duties breach comes
  from the button. The cost is a wrong statement ticked by the Owner, which is not recorded as Owner's own. If the Owner had changed
  the draft, the save before posting makes them a real contributor, and "own" is then true.
- Fix (A2m-1b or A2m-5): `createdByYou ?: if (!exists) true else creator?.viewerMatch(actorId) == NeoViewerMatch.Own`. Then Unknown is
  not mine, a new draft stays mine, and the rule matches the contributor notice at `:846`. Add a test: an existing draft with
  `youCreated = null` and no `createdBy` → no Post-own.

### 3. LOW: reverse: a failed re-read of the reversal journal counts as Another
- File: `P/presentation/journals/state/JournalDetailViewModel.kt:715-727`.
- Evidence: when the original moved (`version > a.version`) but `repository.journal(link.id)` fails, `rv` is not `Ok`, so
  `by = NeoViewerMatch.Another` (`:718`). The attempt is dropped, the dialog closes and "Already reversed by {number}." is shown
  (`accounts_journal_msg_reversed_number`). The sentence names the reversal number, not a person, so it makes no false "another person"
  claim. But a lost read is not proof, and the reader's own reversal ends without its success. The behaviour is the same as before (old
  `else`).
- Fix: `moved && rv !is Ok` → Unknown (keep the attempt and the uncertain words). Keep `!moved` → Another ("a reversal already there is
  never ours", as the comment says).

### 4. INFO: the five C9 sites match the define's target table
- Editor post (`JournalEditorViewModel.kt:882-897`):
  - Own → `ActionCompleted` + `OpenDetail` with the number.
  - Another → `alreadyPosted(poster)` with no viewer, so never "(you)".
  - Unknown (a null poster, or a blank id on either side) → `Uncertain`, no `ActionCompleted`.
  - The out-of-date "token subject" comment is gone (define.md C9: since ID-1 `sub` is the user id).
- Detail post (`:684-691`): Unknown → `Unit`, so the attempt and dialog stay. Another → `Changed`.
- Detail approve (`:698-705`): `null`/Unknown → `Unit`. A same name with another id → Another (test
  `aStepTakenBySomeoneWithTheReadersNameIsTheirs`). See finding 1 for the System case.
- Period close (`PeriodCloseViewModel.kt:505-514`): `attemptBy` first proves "this very attempt" (same action, reason, status, version
  moved), then asks `last.actor.viewerMatch`. `last.actor` carries `isViewer = byYou` (round 1 mapper), so the server's flag wins.
  Unknown → `keepUncertain()` in `confirmAttempt` (`:490`) and in `onConflict` (`:533`). Another, or a different action with the version
  moved → the "changed" notice, worded by `periodNow(..., statusChanger, ..., actorId)`. `statusChanger` has no id, so the notice never
  says "(you)".
- `PeriodCloseContext.actorName`, `JournalDetailContext.actorName` and `JournalEditorContext.actorName` are deleted. No caller can feed
  a name into a decision any more.
- The earlier review's finding 1 (period name fallback, LOW, carried) is closed.

### 5. INFO: contributor notice and grouping fail toward "show nothing / merge nothing"; the server enforces the rule
- `JournalEditorRules.kt:846`: the note "You're editing {name}'s draft. Once you change it, someone other than you must post it." shows
  only when the writer is Another. The creator carries `isViewer = youCreated` (`JournalsMapper.kt:118`). On Unknown the warning is now
  hidden where before `!isMine` could show it. The loss is only the warning: the server still refuses the post with `TWO_PERSON_RULE`
  (`JournalPostingService.kt:210-221`), so it cannot lead to a breach.
- Timeline grouping (`JournalDetailState.kt:554-557`): the same job, or the same non-null user id. Events carry no id (BE gap §3.4 #1), so
  two same-named people are never merged into one "changed by X · n changes" row. That is more rows and never a wrong person.

### 6. INFO: stored names (Swedish BFL 5 kap.): nothing hides who made or corrected an entry
- `actedBy` (`JournalsMapper.kt:167`) returns null only when id, name **and** time are all blank. A former member's stored name stays
  even without a time (`JournalStoredNameTest`; red shown in `Ap2BeFixesTest` on the intermediate code).
- Refusal details keep the server's names: `ALREADY_POSTED` poster, `ALREADY_REVERSED` reverser, `VERSION_CONFLICT` updater.
- The reversal link, the REVERSED timeline event (`actor`), the stand-in (`standIn`), the importer, the source requester / approver and
  the auto-reversal authoriser / canceller all keep the name. `named()` drops only an empty person.
- "Someone" became "Unknown person" only when the books hold no name. This is a wording change, not a loss of data.

### 7. INFO: PII and company scope
- Every word goes through `NeoPersonRef.text()` (`core/common/.../core/text/NeoPersonText.kt:29-37`): the name, "Name (you)" or
  "Unknown person", never an id or an e-mail. `emailWhenNameless` has 0 hits in the range diff.
- The new DTO field `authorisedBy` (`P/data/remote/dto/AccountsA1Dtos.kt`) is read into `authoriser.userId`. It is used only for
  "(you)", never shown.
- No new source of people: every name comes from the same company-scoped journal read as before, so no person of another company
  is added.

### 8. INFO: `@Deprecated` getters and deleted plumbing: no decision reads a wrong or empty name
- Main-code readers of the new deprecated journal getters: only the mock (`MockJournalsRepository.kt:250, 305`,
  `d.postedBy == caller.id`, now `poster?.userId`, which the mock sets with an id) and mock sort fields.
- `git grep` finds no `.postedByName`, `.createdByName`, `.updatedByName`, `.submittedByName`, `.authorisedByName`, `.actorName` or
  `.forName` read on the journal or period models in presentation code. The hits are the other modules' own models
  (payables, receivables, journal import), not these getters.
- The deprecated `postedBy` now normalises `""` to null. An old `postedBy == actorId` with both blank was true before and is false now,
  which is stricter.
- The `PeriodHistoryEntry` getters (`actorName`, `actorId`, `byYou`) have no reader left in periods or year-end.
- The `ItemStepDecision.byName` / `forName` deprecations are the approvals branch's, untouched here.

### 9. INFO: pins
- `risk-check.sh origin/develop..603ded14f`: RISK. It lists the journals mapper, DTOs, domain models, `journals/route/**`,
  `journals/state/**`, `SupplierBank`, `CustomerBank`, period close, the person-display baseline, plus earlier A2 slices' inbox and
  organization files. Two seats are needed.
- The range adds only three test files and one report (`git diff --name-status`). No new main file, no change to
  `docs/risk-paths.txt`, and no new pin needed.
- `AccountsWording.kt` and `SourceDocumentLinks.kt` are outside the pins. They were read: words only, no sender.

## Verdict

**MERGE.** No HIGH or MEDIUM. The C9 sites now fail closed, the server keeps every gate, and no stored name is lost. Carry LOW 1–3 to
A2m-1b (or A2m-5 for `isMine`), each with a test:
1. approve-step "is it me" on the raw `byUserId`;
2. `isMine` → `viewerMatch == Own` for an existing draft;
3. a lost reversal re-read → Unknown.
