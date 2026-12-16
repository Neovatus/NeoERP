# DS-PERSON-1 A2m-4 round 2 + A2m-1 (journals): correctness review

Seat: correctness (one seat of two; RISK range). Read only, no Gradle.
Range: `f3f122b57..603ded14f` on `origin/ds/person-1-a2-money` (NeoERP-App). Commits `7ba749ece`, `6fd193550` (A2m-4
round 2), `dd3b5d28f`, `6fb434e17`, `2d5f394a3`, `603ded14f` (A2m-1).
Read: `a2-money-define.md` §1.2, §3.3, §3.4, §4; `a2m-4-report.md` "Round 2"; `a2m-1-report.md`; the earlier
`a2m-4-review-correctness.md`; core `NeoPersonRef.kt` (`of`, `isViewer`, `viewerMatch`), `NeoPersonText.kt`,
`ItemApprovalModels.kt` (`deciderOf`); BackEnd `JournalPostingService.kt:110, 210` (the server decides own posting from
the contributors).
Line numbers are at `603ded14f`.

## Findings

Counts: HIGH 0, MEDIUM 1, LOW 4, INFO 9.

### 1. MEDIUM: on Reverse, a re-read that fails is treated as Another, not Unknown

- **Where:** `JournalDetailViewModel.kt:715-727`, at the line
  `val by = if (rv is AccountsResult.Ok) rv.value.poster.match(actor) else NeoViewerMatch.Another`.
- **What happens:** the original journal moved (`moved == true`), so the reversal may well be this reader's. The code then
  re-reads the reversal journal (`repository.journal(…, link.id)`). If that re-read fails (`NoAnswer` or `Refused`, which is
  likely on the same bad connection that lost the first answer), `by` is set to `Another`. The page then clears `attempt`,
  closes the dialog and shows the "Already reversed by RV-…" `Changed` notice. That is the "someone else did it" branch.
- **Rule:** Define §3.3 (the `:711` row and the fail-closed rule): if who did it cannot be told, the answer is Unknown, which
  shows the uncertain words and leaves the action available. Only the `!moved` case is surely Another (the reversal was
  already there before this attempt).
- **Regression?** No. The old code did the same thing (its `else` branch). But this slice exists to make this site
  three-way, and it is still two-way on this path.
- **Fix:**
  ```kotlin
  val by = when {
      !moved -> NeoViewerMatch.Another
      rv is AccountsResult.Ok -> rv.value.poster.match(actor)
      else -> NeoViewerMatch.Unknown
  }
  ```
  If the re-read was a transport failure, also keep `offline`. Add a red test: a lost Reverse answer, the original
  re-reads with a higher version, and the reversal's re-read answers `NoAnswer`. Expect no toast, no `Changed`, the dialog
  kept, and the uncertain words.

### 2. LOW: the editor's `isMine` still fails open (behaviour change (b))

- **Where:** `JournalEditorRules.kt:878-879`, `createdByYou ?: (creatorId == null || creatorId == actorId)`.
- **What it gates:** `postOwnVisible` (`:797`). That decides two things:
  - whether the Company Owner is offered **"Post my own journal"**, which sends `ownerSelfApproval = true` (`JournalEditorViewModel.confirmPostOwn` `:467`);
  - the Owner draft subtitle (`DRAFT_SUBTITLE_OWNER`).
- **Is it an "is it me" check by our rules?** Yes. building-blocks ("'Is it me' that decides what a screen offers", L-414)
  says: a rule for the reader's own item needs `Own`, and nobody acts on `Unknown`. The Define's C9 table missed this site,
  so the builder's "outside the Define's C9 list" is true to the letter, not to the rule.
- **How it fails open:**
  - `creatorId == null` is correct only for a draft that is not saved yet. A loaded draft always has `creatorId = detail.createdBy` (`:85`, a non-null String).
  - The real hole is blank against blank. Journals get `actorId.orEmpty()` (Define §3.3), and `createdBy` may be `""`. So
    `"" == ""` gives "mine", while `viewerMatch` gives Unknown.
  - The new contributor notice (`:846`, `Another` only) and this offer can now disagree on the same draft. With
    blank/blank, the notice is hidden (correct) but Post own is offered (wrong).
- **Impact:** small. The server decides own posting from the journal's contributors
  (`TwoPersonPolicy.decide(caller.subject, contributors, …)`, BE `JournalPostingService.kt:110`). So a wrong offer is
  refused, and nothing posts wrongly.
- **Fix (two lines, plus a test):**
  ```kotlin
  internal fun JournalEditorState.isMine(actorId: String?): Boolean =
      !exists || NeoPersonRef.of(creatorId, null, isViewer = createdByYou).viewerMatch(actorId) == NeoViewerMatch.Own
  ```
  Build the person from `creatorId` and `createdByYou`, not from `s.creator`. `adopt` keeps the first-loaded `creator`
  (`creator = s.creator ?: d.creator`) but refreshes `createdByYou`, so `creator.isViewer` can be stale. Tests:
  - blank `createdBy` with a blank reader and no flag → no Post own;
  - `youCreated = false` with equal ids → no Post own;
  - a new draft → Post own.

### 3. LOW: a step decision with no id and no name is treated as the system, so Another

- **Where:** `JournalDetailViewModel.kt:697-706` via `ItemStepDecision.deciderOf` (`ItemApprovalModels.kt:42-43`, shared
  core from develop).
- **What happens:** the DTO defaults `byUserId = ""`. If the server also leaves the name out, `decider` becomes
  `NeoPersonRef.System()`. `viewerMatch(System)` gives `Another`, so a lost Approve shows "System (automatic) approved this
  step…" and clears the attempt.
- **Why it matters:** a journal approval step is always a person's. The test `aStepTakenWithTheDtosBlankIdIsUncertain`
  sends a name, so it does not cover this case.
- **Fix:** at this site, treat a `System` decider on a person-only step as `Unknown`. Or raise it with the shared-core
  owner: `deciderOf` decides display, not "is it me".

### 4. LOW: test gaps

The red proof is real for the name-fallback cases:
- `JournalViewerMatchTest`: 12 of 12 failed on the old code, with messages that show the behaviour.
- `PeriodViewerMatchTest` and `PeriodCloseStateTest`: 4 failed on the old code.

`JournalStoredNameTest` and the period F3 tests are guards only (they cannot compile on the old API, or they passed
there). The report says so plainly.

Not covered:
- a. Finding 1 (Reverse, moved, the reversal's re-read fails).
- b. Finding 2 (`isMine` / Post own when blank, flag false, or new).
- c. The journal contributor notice's new rule (`JournalEditorRules.kt:846`): no Unknown → hidden case, and no flag false
  with equal ids → shown case. `JournalEditorStateTest:584/598` cover only Another and Own.
- d. A blank **reader** id on Reverse and on the editor Post. Only a blank poster id is tested for these; only detail Post
  tests both sides.
- e. `aStepTakenWithTheDtosBlankIdIsUncertain` checks no toast and no `Changed`. It does not check that the dialog stays
  with the uncertain words (the shared `assertUnknown()` would).
- f. The mapper's `creator = of(createdBy, name, isViewer = youCreated)` (`JournalsMapper.kt:118`): no test that
  `youCreated = false` with equal ids gives no "(you)" on "Written by". The fixtures build `creator` without the flag
  (`JournalStateFixtures.kt:233`).
- g. Finding 3 (a step decision with no id and no name).

### 5. LOW: part of the planned scope is not done (82 of 194 rows), including year-end's own "is it me"

- **Where:** `a2m-1-report.md` "Not done in this slice".
- **What is open:** journal import, recurring and automatic-reversal lists, and year-end were in the A2m-1 brief and are
  left for a proposed A2m-1b. None of them is a Define C9 site.
- **Two items to carry:**
  - `YearCard.isYou` is year-end's own id check (earlier review F9). It should move onto `viewerMatch`.
  - Some name-to-String reads still need checking against the stored-name rule. Examples: `JournalImportWording.kt:347-348`
    `createdByName.orEmpty()` (no stored name to drop, but an empty name in a sentence instead of "an unknown person"), and
    `YearEndMapper`.
- **For the lead:** decide whether A2m-1b runs before the flow PR to develop.

### 6. INFO: the "is it me" sites, one by one

- `PeriodCloseViewModel.attemptBy`: `:505-511`, used at `:489-490` and `:529-536`.
  - Three-way through `last.actor.viewerMatch(actorId)`. The actor is built with `isViewer = byYou` (`PeriodsMapper.kt:52`).
  - No name fallback is left, and `PeriodCloseContext.actorName` is deleted.
  - Unknown keeps the sheet with `STILL_UNCERTAIN`: no toast, no notice. This holds on both the unclear-answer path and the 409 path.
  - Earlier review F1 is closed.
  - Edge, not a regression: `Own` with `sheet == null` falls through to the `moved` "changed" notice, and that notice can
    name the reader (`:491`). The old code did the same.
- `JournalDetailViewModel` Post (`:683-692`): Own → `succeedPost`; Another → `alreadyPosted` with no viewer, so no "(you)";
  Unknown → `Unit`. `fail()` has already set the uncertain words (`:585-586`, `setNotice`), so Unknown keeps them, as the
  Define asks.
- `JournalDetailViewModel` Approve (`:697-706`): three-way on `decider`. See finding 3.
- `JournalDetailViewModel` Reverse (`:710-728`): three-way only once the reversal has been re-read. See finding 1.
- `JournalEditorViewModel` Post (`:878-897`): three-way. Unknown → `JournalEditorNotice.Uncertain` and the uncertain
  dialog words, with no `ActionCompleted`. The outdated "token subject … name is the fallback" comment is gone.
- Timeline grouping (behaviour change (a), `JournalDetailState.kt:554-557`): it folds only for the same `actorSource`, or
  the same non-blank user id. The mapper never sets an id (`of(null, actorName)`, `JournalsMapper.kt:138`, a BE gap), so
  people's consecutive changes now show as separate rows. This is the Define §3.3 target ("More rows, never two people
  merged"). Accepted. Raise the BE row (`TimelineEventDto` actor id) so the fold can come back.

### 7. INFO: the stored-name rule (BFL 5 kap.) holds in the changed code

- `actedBy` (`JournalsMapper.kt:167-168`) keeps any name, with or without an id or a time. It is null only when there is
  no time, no id and no name.
- `named()` (`:160`) drops a person only when there is no id and no name.
- `JournalWording.who/writer/postedBy` show the name. "Unknown person" / "an unknown person" appears only when there is no
  name (`NeoPersonText.kt` `personName == null`).
- "(you)" comes only from `isViewer` (the flag or the ids). A former member's id is not the reader's, and name-only people
  are built with `userId = null`, so neither ever gets "(you)". `JournalStoredNameTest` guards this.
- Where a person is replaced by words, on purpose:
  - a job ("Recurring journal …", "Spreading job …", `JournalWording.kt` `who`/`postedBy`);
  - the contributor notice on Own or Unknown (a notice, not a record).
- No path in the diff drops a stored name.
- One small inconsistency with building-blocks ("a change that happened is always a person"): a nameless canceller or
  importer gives no person (`named()` → the "cancelled" label with no name, or "Imported from {file}" with no "by").
  These are the old words, and no stored name is lost.

### 8. INFO: the `@Deprecated` String getters are correct

The getters are:
- `JournalRow.createdByName/postedByName`
- `JournalDetail.createdByName/updatedByName/submittedByName/postedBy/postedByName/authorisedByName`
- `JournalTimelineEvent.actorName/forName`
- `JournalSource.requestedByName/approvedByName`
- `JournalAutoReversal.authorisedByName/cancelledByName`
- `JournalImportSource.importedByName`
- `JournalCurrentVersion.updatedByName`
- `JournalErrorDetails.postedByName/reversedByName`

Each returns `ref?.name` (or `poster?.userId`). Two values changed:
- names are now trimmed, and a blank is null;
- `postedBy` gives null for a blank id.

Readers left in main code:
- `MockJournalsRepository.kt:250, 305` (`d.postedBy == caller.id`, now safer: a blank no longer equals a blank);
- `MockJournalsRepository.kt:671` (sort by `createdByName`).

No production reader gets a wrong value. Two side notes:
- The secondary `JournalTimelineEvent` constructor (`JournalModels.kt:374-377`) turns a blank `forName` into a nameless
  stand-in, which would read "for an unknown person". Only mocks and tests use it, and the mapper filters blanks first.
- The `postedBy` getter's `ReplaceWith("poster?.userId")` is right.

### 9. INFO: `accounts_customer_label_someone` is fully deleted

- Removed from `values`, `values-nb`, `values-sv` and `values-da` `strings_accounts_customer.xml`.
- `git grep` at `603ded14f` finds it only in docs. No code, test or i18n baseline mentions it.
- `accounts_common_label_someone` stays. It is still used by budgets, receipts, payments and spreading, and its import was
  dropped only from `JournalWording` and `AccountsWording`.
- `SupplierBank.askedByMe` is deleted and has no caller.

### 10. INFO: Define §1.2 "do not touch" lines are untouched

- `AccountsRoute.kt`: the changes are at `:1331` and in `PeriodCloseHost`'s parameter list and body (`:1682-1710`). The §1.2
  calls (`AccountsPageViewModel(…, actorName, …)` and `AccountsNotInAgreement(…)`) are not in the diff.
- `JournalsHost.kt:292-294` (the `SpreadingBranch(… actorName = actorName …)` call) is not touched. The top-level
  `actorName` parameter (`:110`) is kept for it.
- `SupplierBankViewModel(actorName)` and the customer bank `actorName` are kept, defaulted and unread, for the old Mac's
  calls by position.

### 11. INFO: baselines

- Only `build-rules/.../person-display-baseline.txt` changed: 21 rows removed or lowered, none raised.
- The row changes add up to −122 (A2m-4 round 2: −10; A2m-1: −112), which matches 506 → 384.
- No other shrink-only baseline is in the diff (`git diff --stat`: one baseline file).

### 12. INFO: architecture

- No `androidx.compose` or Koin import was added to any ViewModel or rules file.
- `NeoPersonRef` (core model) was already used by the ViewModels.
- Contexts carry only `actorId`, so no session name reaches a ViewModel.
- The feature keeps `AccountsResult` (`NeoResult` is not touched).
- Constructor injection is unchanged.

### 13. INFO: the docs match the code

- `building-blocks.md` "Where it is used" has the A2m-4 round 2 and A2m-1 lines.
- `user-guide/accounts/journals.md` has the new Unknown row and the stored-name note.
- `period-close.md` has the `STILL_UNCERTAIN` words, which match `strings_accounts_period.xml:128`.
- One wording gap: the report's Detail Reverse row ("Unknown = nothing") does not mention the re-read failure path in
  finding 1.

### 14. INFO: other behaviour changes, accepted

- "Someone" becomes "Unknown person" / "an unknown person" in the journal words. This includes VERSION_CONFLICT with no
  `current` ("Unknown person changed this journal."), which is the same meaning as before.
- The list's "Last changed" cell always names the writer ("Unknown person, {date}" when there is no name) instead of
  showing just the date.
- On editor Post Unknown, the page opens the detail with no toast, so the editor's own Uncertain notice is hardly seen.
  The user guide row covers this ("Open the journal; its **Posted by** shows the name").

## Verdict

**FIX.** One small round, then MERGE into `ds/person-1-a2-money`:

- Finding 1 (MEDIUM): make the Reverse re-read failure Unknown, with a red test.
- Finding 2 (LOW): move `isMine` onto `viewerMatch`. It is two lines on the same "is it me" rule, so it is best fixed in
  the same round, with tests 4b, 4c and 4f.

Findings 3 and 5 can go to the lead (3: the shared-core owner; 5: A2m-1b before the flow PR). Nothing else blocks.
