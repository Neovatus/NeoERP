# A2m-1 round 2 and A2m-1b security review

- Range: `603ded14f..2961d1327` on `origin/ds/person-1-a2-money` (NeoERP-App).
  - Round 2: `112f63771` (red), `99cc08c16` (green).
  - A2m-1b: `f060a9198` (red), `7010717d4` (green).
  - Report: `2961d1327`.
- Seat: security (money and rights: year-end close, lock and reopen; journal import confirm and discard; recurring runs; automatic
  reversals; the A4 conflict; separation of duties; audit "who did it").
- Sources: `docs/agents/ds-person-1/a2m-1-report.md` (Round 2 and A2m-1b), `a2-money-define.md` §3.3–§3.4, my earlier
  `a2m-1-review-security.md`, `scripts/risk-check.sh 603ded14f..2961d1327` (RISK), `docs/risk-paths.txt`.
- Read only. No Gradle run. Line numbers are at `2961d1327`. `P` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts`.

## Earlier findings (A2m-1 review)

| # | Was | Now | Evidence |
|---|---|---|---|
| L1 | Approve step: no id and no name → System → Another ("taken") | **CLOSED** | `P/presentation/journals/state/JournalDetailViewModel.kt:700` decides on `NeoPersonRef.of(it.byUserId, null).viewerMatch(actor)`, as `ApprovalStepsRules.mineOf` does. A blank `byUserId` is Unknown → `Unit` (attempt kept). `decider` is used for the words only. |
| L2 | Editor `isMine` counted a missing id as mine (Post my own journal) | **CLOSED** | `P/presentation/journals/state/JournalEditorRules.kt` `isMine = !exists \|\| creatorMatch(actorId) == Own`. `creatorMatch` = `NeoPersonRef.of(creatorId, null, isViewer = createdByYou).viewerMatch(actorId)`: `youCreated` first, a blank id is normalised to null, so Unknown is never mine. The contributor notice uses the same `creatorMatch` (Another only). The match reads the fields a save refreshes (`creatorId`, `createdByYou`), not the first-loaded `creator`. Test file `JournalEditorOwnDraftTest.kt` (new). |
| L3 | Reverse: failed reversal re-read → Another | **CLOSED** | `JournalDetailViewModel.kt:720-724`: `!moved` → Another (a reversal already there is never this attempt), moved with `rv` Ok → the poster's `viewerMatch`, moved with a failed `rv` → Unknown (`Unit`, attempt kept). |

## Summary (A2m-1b)

Each "is it me" site of year-end now uses the shared three-way `viewerMatch`: the server's `byYou` first, then the ids, never a name.
Unknown decides nothing:
- Year actions, reopen and lock confirm: `YearActionController.doneByMe`. Unknown → `null` → the one replay; the server answers 200
  with the stored result for the same person (C-22), else 409 naming who.
- Year-end wizard close: `YearEndWizardViewModel.doneByMe`. Unknown → `null` → the replay.
- Done words: `WizardRules.closedByYou`. Unknown → `null` → no "by you".
- The calendar card: `YearActorRef.match`. Only Own → `byYou`.

Journal import keeps its gate on the server's `yours` flag (`JournalImportWizardViewModel.kt:174, 479`; `JournalImportRules.isYours`).
The server's `yours` is now also the creator's `isViewer` (`JournalImportMapper.kt:39`). It is shown as "(you)" only where the code
does not strip it.

Recurring runs, automatic reversals and the A4 conflict build their people from names only (`of(null, name)`), so they can never read
"(you)". Each of those sites shows words and decides nothing.

No request body changed, and no gate moved off the server.

Counts: HIGH 0, MEDIUM 0, LOW 1, INFO 6.

## Findings

### 1. LOW: a stored closer, locker or reopener name with no time is not shown on the year card or in the "year changed" message
- Files:
  - `P/presentation/yearend/actions/YearActionTexts.kt:227-232` (`YearChanged`: `name == null || at == null` → "the year was changed");
  - the same file `:306-307` (reopen), `:322-326` (closed), `:347-353` (locked): each has the form `at != null && name != null`,
    else status only;
  - `P/presentation/yearend/wizard/YearEndTexts.kt:466` (done line: `formats.localDate(done.facts.closedAt)` with a null time).
- Evidence: the mappers keep the name when the time is missing (`actedAt`, `P/data/mapper/PersonRefs.kt:21-22`;
  `YearEndMapper.kt` closer, locker, `lastReopen`). So the person is in the model, but these lines drop it without a time. This is the
  builder's documented choice ("a close or lock with no time stays status-only"; report row "Year words", there is no key without a
  time). It is also the old behaviour.
- Risk: a real close, lock or reopen always carries its time from the server (the same transaction writes both), so this is a
  malformed-row edge. It conflicts with the lead's BFL 5 kap. rule "a stored name is always shown", not with any gate. The year-end
  history keeps the actor, so the trail itself is not lost.
- Fix (next slice, words only): add time-less keys "Closed by {name}", "Locked by {name}", "Reopened by {name}" and "{year} was
  {closed/locked/reopened} by {name}" in en/nb/sv/da. Show the name whenever the person exists. Add a test: a closer with a name and no
  `closedAt` shows the name.

### 2. INFO: year-end "is it me": inputs and fallbacks
- `YearActionController.kt:250-262` (`doneByMe`):
  - Id: the history entry's id, else the calendar's (`lastReopen.reopener` or `locker`).
  - Flag: the entry's `isViewer`, else `lastReopen`'s on a reopen. A lock has no calendar flag.
  - Both describe the latest act of this kind, which the `moved && status == target` guard has just proved.
  - Unknown → `null` → one replay, so no "done by you" and no "someone else did it" is claimed without proof.
- `YearOffers.closerOf` / `lockerOf` (`P/presentation/yearend/actions/YearOffers.kt`) add the history's id and flag to the calendar
  person. This is the same source order as before (`closedById ?: history actorId`, `serverByYou` from the history). It only feeds
  `YearActorRef` → "(you)" words.

### 3. INFO: "you did this" words are never built from a name, and "a change found" never says "(you)"
- `YearChanged` strips the flag (`message.by?.copy(isViewer = null)`). The card's closer, locker and reopener lines use
  `text(null, …)` with no viewer and no flag on calendar people. The only "by you" keys need `byYou` from `match == Own`.
- Journal import:
  - `notYours` strips the flag.
  - The discard-other title and hint keep the server's `yours`. "(you)" there is the server's word.
  - The history column (`JournalImportWording.historyBy`) is built from summaries with no flag, so it never says "(you)".
- Note: the read-only notice "Only {name}, who uploaded the file, can create these journals" (`JournalImportWizardScreen.kt:304-305`)
  also shows when `readOnly` comes from the gate (no create right), not from ownership (`JournalImportRules.readOnly`). In that case
  {name} may be the reader. It names no other person falsely and is the old behaviour. A later words slice could show the gate's words
  when `yours == true`.

### 4. INFO: stored names (BFL 5 kap.) in import, recurring and reversals are kept
- `actedAt` returns null only when there is no time, no id, no name and no flag.
- Import: `confirmer` and `discarder` are kept with a name and no time. `creator` is always a person.
- `JournalImportSummary.by` / `byAt` now pair the person with that person's own time:
  `if (confirmer != null) confirmedAt else createdAt`. Before, the code could show a confirm time beside the uploader.
- Recurring: `updater`, `creator`, `statusChanger` and run `resolver` are kept by name. A run "created/dismissed by" shows the name or
  "an unknown person".
- Automatic reversal: the `authoriser` is always a person. The A4 conflict `changer` is kept when it has a name.
- The suspense override `madeBy` is always a person.
- "Unknown person" appears only where the books hold no name.

### 5. INFO: PII and company scope
- Every new display goes through `NeoPersonRef.text()` / `JournalWording.who`: a name, "(you)" or "Unknown person".
- `emailWhenNameless` has no hit in the range.
- No new person source: names come from the same company-scoped year-end, import, recurring and reversal reads.
- The year-end ids (`closedById`, `lockedById`, `actorId`) only feed `viewerMatch` and are never shown.

### 6. INFO: deprecated getters and deleted fields
- New deprecations:
  - `FiscalYearFacts`: `closedByName`, `lockedByName`, `closedById`, `lockedById`;
  - `LastReopen` and `YearHistoryEntry`: `byName`, `actorId`, `byYou`;
  - `SuspenseOverride.byName`;
  - `ScheduledReversalRow.authorisedByName`.
- `git grep` finds no reader of these in yearend, periods, recurring, journalimport or the year-end and scheduled-reversal mocks
  (outside DTOs). No decision is left on a name.
- The old ids now read through the person, so they are normalised: a blank id becomes null, which is stricter.

### 7. INFO: pins
- `risk-check.sh 603ded14f..2961d1327`: RISK, so two seats are needed.
- `P/data/mapper/PersonRefs.kt` is under the plain glob `composeApp/src/*/kotlin/.../accounts/data/mapper/**` (`docs/risk-paths.txt:28`).
  Every later change to it stays RISK.
- `P/presentation/yearend/actions/YearPeople.kt` is caught by `new: .../presentation/yearend/**` (`:59`) for this range. It only picks
  the person and time for the "year changed" words, as the unpinned `YearActionTexts.kt` does. It decides no offer and sends nothing,
  so it needs no plain pin, which follows the narrowing rule (RISK-NARROW-1). The deciders it feeds (`YearActionController`,
  `YearEndWizardViewModel`) are pinned (`:231, :235`).
- No new line is needed in `docs/risk-paths.txt`.

## Verdict

**MERGE.** No HIGH or MEDIUM. L1–L3 from the A2m-1 review are CLOSED. In A2m-1b every "is it me" decision uses the shared three-way
check, and no "you did this" or "another did it" claim is built from a name. Carry finding 1 (time-less name keys for year close,
lock and reopen) to the next words slice, with a test.
