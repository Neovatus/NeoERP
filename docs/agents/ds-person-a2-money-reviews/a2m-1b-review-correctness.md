# DS-PERSON-1 A2m-1 round 2 + A2m-1b: correctness review

Seat: correctness (one of two seats; RISK range). Read only, no Gradle.
Range: `603ded14f..2961d1327` on `origin/ds/person-1-a2-money` (NeoERP-App):
- `112f63771` / `99cc08c16`: round 2, the fixes for F1–F4 of `a2m-1-review-correctness.md`;
- `f060a9198` / `7010717d4` / `2961d1327`: A2m-1b.

Read: `a2m-1-report.md` ("Round 2", "A2m-1b"); my earlier review; core `NeoPersonRef.kt` / `NeoPersonText.kt`; the
calendar reader `CalendarYearLines.kt`; the string files in all 4 locales.
Line numbers are at `2961d1327`.

## Earlier findings F1–F5

| # | State | Evidence |
|---|---|---|
| F1 (MEDIUM) Reverse: a failed re-read was taken as Another | **CLOSED** | `JournalDetailViewModel.kt:720-724`: `!moved → Another; rv Ok → poster.match; else → Unknown`. Red test `aMovedReversalWhoseReReadFailsIsUncertainNotSomeoneElses` (a decorator that fails only the reversal's read). It failed on the old code with "Already reversed by RV-…" and also checks "never sent twice". |
| F2 (LOW) `isMine` failed open | **CLOSED** | `JournalEditorRules.kt` `isMine = !exists \|\| creatorMatch == Own`. `creatorMatch` is built from `creatorId` + `createdByYou` (not the stale `creator`), and the contributor notice uses the same `creatorMatch` (Another only). `JournalEditorOwnDraftTest` covers: blank against blank, the flag "no" beating equal ids, the flag "yes", ids, Unknown with no notice, and a new draft. Three of these were red on the old code. |
| F3 (LOW) a step with no id and no name became the System | **CLOSED** | `JournalDetailViewModel.kt:700`: "is it me" now uses the raw `byUserId` (`NeoPersonRef.of(it.byUserId, null)`). `decider` still supplies the words, and `ItemApprovalModels.kt` is not touched. Red test `aStepTakenWithNoIdAndNoNameIsUncertainNeverTheSystem`. |
| F4 (LOW) test gaps | **CLOSED** | 4a, 4b, 4c, 4e and 4g each have a test. 4d (a blank reader on Reverse and on the editor Post) is covered by `aReversalSeenWithABlankReaderIdIsUncertain` and `theEditorsPostSeenWithABlankReaderIdIsUncertain`. 4f is covered by `theMapperNeverSaysYouWhenTheServerSaysNo`. The approve tests now use `assertUnknown()` (the dialog and the uncertain words stay). The report names the tests that were never red and calls them guards. |
| F5 (LOW) scope left over | **CLOSED** | A2m-1b covers the 79 baseline hits that were left (82 planned; the 3 in `JournalsHost#1` stay for A2m-5, see finding 7). `YearCard.isYou` became `YearActorRef.match` (three-way). |

## A2m-1b findings

Counts: HIGH 0, MEDIUM 0, LOW 2, INFO 8.

### 1. LOW: a close, lock or reopen with no time hides the stored name (BFL 5 kap.)

**Answer to the question: yes, in rule terms.**

Where the name is hidden:
- **Year card.** `yearCardLines` (`YearActionTexts.kt` Closed, Locked and Reopened branches) shows "Closed {date} by {name}"
  only when `closedAt != null`. With no time, even a stored `closedByName` falls to `core_status_closed`, a status with no
  person. Lock (`lockedAt`) and reopen (`r.at`) behave the same way.
- **`YearChanged`.** It drops the name when there is no time (`name == null || at == null →
  accounts_year_error_state_changed`, "changed by someone else").

How likely it is:
- The backend writes `closed_at` / `locked_at` in the same action that stores the name. So today this only happens with an
  older or incomplete answer. That makes it LOW, not MEDIUM.
- It is still the lead's rule: a stored name is always shown.
- The report says "no key exists without a time". That is wrong. Suitable keys exist in all four locales:

| Key | en | nb | sv | da |
|---|---|---|---|---|
| `accounts_period_fmt_history_closed_by` | "Closed by %1$s" | "Avsluttet av %1$s" | "Stängd av %1$s" | "Afsluttet af %1$s" |
| `accounts_period_fmt_history_locked_by` | "Locked by %1$s" | "Låst av %1$s" | "Låst av %1$s" | "Låst af %1$s" |
| `accounts_period_fmt_history_reopened_by` | "Reopened by %1$s" | "Gjenåpnet av %1$s" | "Öppnad igen av %1$s" | "Genåbnet af %1$s" |

**Fix (no new string):**
- In the three branches, add a branch before the status-only fallback for `at == null && person != null`. Use the period key
  with `person.text(viewer, Inline)`. For a "by you" person, that gives "Closed by Name (you)", because `text()` adds
  "(you)" by the flag or the ids.
- The reopen reason is then left out, as it already is today in the status-only line.

**Alternatives:**
- If the lead prefers not to borrow period keys on the year card, add three year keys in all 4 locales:
  `accounts_year_fmt_closed_by_no_time`, `accounts_year_fmt_locked_by_no_time`, `accounts_year_fmt_reopened_by_no_time`.
  Their texts are the same as the table above.
- For `YearChanged`, add `accounts_year_error_state_{closed,locked,reopened}_no_time` ("{FY} was closed by {name}. It is
  shown as it is now.") in 4 locales. Or accept the generic sentence, because it is a refusal notice, not the record.

**Tests:** a closed and a locked year with a stored name and no time → "Closed by Kari Former" / "Locked by Kari Former".

Related, INFO: `YearEndTexts.doneClosedBy` does not check `closedAt` and formats `localDate(null)` into "Closed {date} by …".
The same fix (the no-time key when `closedAt == null`) covers it.

### 2. LOW: the "is it me" sites in year-end are three-way, with no name fallback

Every site gets its "is it me" answer from `NeoPersonRef.viewerMatch`, so a blank id on either side is Unknown, and no name is read. The sites:

- `YearActorRef.match` (`YearCard.kt:88`): `NeoPersonRef.of(id, null, isViewer = serverByYou).viewerMatch(myId)`. The card
  sets `byYou` only on `Own` (`:156-158`). A missing person becomes `YearActorRef()`, which is Unknown.
  `theYearCardsByYouIsThreeWay` pins all 7 cases.
- `YearActionController.doneByMe` (`:245-258`). The flag comes from the history entry, else (reopen) from `lastReopen`. The
  id comes from the entry, else from the facts (`lastReopen` / `locker`). The answers are Own → success, Another →
  `changedMeanwhile`, Unknown → one replay, and the server answers that replay idempotently (C-22). This is the same
  data and the same order as before, now through the shared check.
- The wizard `doneByMe` (`YearEndWizardViewModel.kt:306-315`): Own / Another, else `return null`. Then the reason is compared.
- `WizardRules.doneOf` (`YearEndWizardState.kt`): `closedByYou` is Own → true, Another → false, else null.

Why this is LOW and not INFO: the controller and wizard Unknown paths have no new tests. They are a blank reader id, a
missing actor id, and the server's "no" with equal ids. The old code already answered these cases fail-closed, so they could
not be red. Existing tests (`YearEndWizardStateTest` with `userId = null`) cover only the missing-actor-id case. Add one
guard per site for the flag "no" with equal ids → Another, so the order (flag before ids) is pinned there too.

### 3. INFO: the new helpers are sound

- `PersonRefs.kt`:
  - `named()` keeps a person when there is an id or a name.
  - `actedAt(at)` keeps the person when there is a time, an id, a name or a server flag. It is null only when the act did
    not happen.
  - Both are `internal` and the name is read only inside `NeoPersonRef.of`. Moving them out of `JournalsMapper` changed no
    behaviour (`actedBy(id, name, at)` ≡ `of(id, name).actedAt(at)`, plus the flag).
- `YearPeople.lastMover` picks the person of the year's current status (locker, closer or last reopener) with that act's
  time. The wizard and the controller now share it, instead of two copies.

### 4. INFO: the deprecated getters for the calendar page are correct

The getters:
- `FiscalYearFacts.closedByName/lockedByName/closedById/lockedById`
- `LastReopen.byName/actorId/byYou`
- `YearHistoryEntry.byName/actorId/byYou`
- `SuspenseOverride.byName`
- `ScheduledReversal.authorisedByName`

Each returns the matching field of the person.

How the calendar reads them:
- `CalendarYearLines.kt:38-46` rebuilds `person(closedById, closedByName)` and `person(r.actorId, r.byName, r.byYou)`.
- It gets the same values as before, now normalised. A blank id becomes null; before, the calendar mapper passed
  `dto.closedById` through raw, so a `""` could reach its `isMe`. That is safer now.

Two other notes:
- `YearEndMapper.calendar` builds `closer` / `locker` on the outer `copy` (`:141-145`). The inner DTO no longer carries the
  names, so the people are built once.
- No other production reader of these getters is left (grep).

### 5. INFO: stored names in import, recurring and automatic reversals

- **Journal import:**
  - The uploader is always a person ("(you)" only by the server's `yours`).
  - The confirmer and discarder come from `actedAt`.
  - `by` is the discarder, else the confirmer, else the creator, so the history By is never blank.
  - `byAt` follows the same choice.
  - The discard title and hint name the uploader or "an unknown person". The nb, sv and da keys put the name in a
    position where "en ukjent person" reads correctly.
  - `notYours` and `discarded` drop the flag and fall back to the sentence that names nobody only when there is no name.
- **Recurring:** `updater`, `creator`, `statusChanger` and `resolver` come from `actedAt`. `RecurringWording.conflict` uses
  the sentence-start form.
- **Automatic reversals:** `authoriser` is always a person.
- No path in these areas drops a stored name. The only stored-name gap is the year-end time case in finding 1.

### 6. INFO: small doc and code mismatches

- `ReversalModels.kt` `ScheduledReversal.authoriser` KDoc says "null when the server names nobody". The mapper always sets
  it (`ScheduledReversalMapper.kt:36`), and the `AutoReversalRowView.approvedBy` KDoc repeats the claim. Fix the docs (or
  make the field non-null).
- `AccountsA4ErrorDetails.changer` (`AccountsA4Transport.kt:123`) has no reader yet. That is harmless.
- `lockerOf` (`YearOffers.kt`) takes only the LOCK entry's flag. `closerOf` also fills the id from the history. This is
  asymmetric but the same as before (the lock "by you" uses `lockedById` or the flag).
- `YearChanged` can mix the refusal's person with the facts' time (`details?.changer ?: who.first`,
  `details?.changedAt ?: who.second`). The old code did the same.

### 7. INFO: `JournalsHost#1` stays at 3, correctly

- At `2961d1327`, the 3 hits are the top-level `actorName: String` parameter (`JournalsHost.kt:110`) and the two
  `actorName` tokens of the Define §1.2 do-not-touch `SpreadingBranch` call (`:294`). Neither may change before the old
  Mac drops its argument, so they are A2m-5's.
- `JournalsHost.kt`, `AccountsRoute.kt` and `SpreadingBranch.kt` are not in this range's diff.

### 8. INFO: baselines

- Only `person-display-baseline.txt` changed: 19 rows deleted, adding up to −79 (384 → 305). No row grew.
- No other shrink-only baseline changed, and no `.xml` string file changed (no key added or deleted).

### 9. INFO: architecture

- No `androidx.compose` or Koin import was added to main code.
- The ViewModels and rules stay Compose-free. `YearActionTexts` / `YearEndTexts` were already `@Composable` text helpers.
- `NeoResult` is not touched (the feature keeps `AccountsResult`).

### 10. INFO: docs match the code

- The user-guide changes (journals, journal-import, year-end, recurring, automatic reversals) and the `building-blocks.md`
  lines describe what the code does.
- `year-end.md` says nothing about the no-time case, which is right once finding 1 is fixed.

## Verdict

**MERGE** (into `ds/person-1-a2-money`).
- F1–F5 are closed, and A2m-1b adds no HIGH or MEDIUM.
- Finding 1 (LOW, BFL stored name with no time) should be fixed before the flow PR to develop. It needs no new string: use
  the existing `accounts_period_fmt_history_{closed,locked,reopened}_by` keys, which are in all 4 locales.
- Finding 2's guard tests can go in the same small change.
