# A2m-1 round 3 + A2m-2 (payables): correctness review

Branch `origin/ds/person-1-a2-money`, range `2961d1327..a680d4911` (round 3 `7f150a0de` red, `1f5ac942f` green; A2m-2 `1420754a1` red, `50a47b839` green, `a680d4911` report).
Read-only: `git fetch -q`, `git diff` / `git show` / `git grep` only. No Gradle. Test results are the builder's (Accounts run 4829, 0 failed), not re-run.

## 1. My earlier LOWs (a2m-1b review)

| # | Status | Evidence |
|---|---|---|
| LOW 1 (no-time stored name on the year card, the YearChanged notice, the wizard's done line) | **CLOSED** | `YearActionTexts.kt` `yearCardLines`: new branches `else if (r.reopener != null)` / `c?.closer != null` / `l?.locker != null` use `accounts_period_fmt_history_{reopened,closed,locked}_by` via `noTimePerson(person, byYou)`. "(you)" comes only from `byYou`; otherwise the flag is stripped and the viewer is null. `yearActionMessageText`: `name == null` keeps the plain sentence, and `at == null` now gives `core_fmt_join_dot(yearCode, noTimeBy(now, name))`. The name is built with `isViewer = null` and no viewer, so it never says "(you)". A null status falls back to the plain sentence. `YearEndTexts.doneClosedBy`: when `closedAt == null`, it returns "Closed by {name}" and no longer formats `localDate(null)`. Covered by `YearNoTimeNameTest` (7 tests: closed, locked, reopened, own by ids, nameless, notice, wizard). |
| LOW 2 (guards for the controller and the wizard `doneByMe`) | **CLOSED** | 4 new tests: `YearActionControllerTest.anUncertainWriteSeenWithABlankReaderIdIsUnknownAndReplaysOnce`, `.theServersNoWinsOverEqualIdsInTheControllersDoneByMe`, `YearEndWizardStateTest.anUncertainCloseSeenWithABlankReaderIdIsUnknownAndReplaysOnce`, `.theServersNoWinsOverEqualIdsInTheWizardsDoneByMe`. |

Import notice (round 3 extra): `JournalImportWording.ownReadOnly` is non-null only when `creator.viewerMatch(null) == Own`, which means the server's `yours` flag (the import sends no uploader id). It then names the missing right (NoRight, platform, FeatureOff, BooksNotLive), or the unnamed "not yours" sentence when the gate is open. Another or Unknown keeps `notYours(creator)`. The state (`JournalImportWizardState:147`) and the screen (`JournalImportWizardScreen:305`) both use it. Correct.

## 2. A2m-2 checks

- **`PaymentDetailState` "is it me" (C9).** `stepMatch(decided) = NeoPersonRef.of(decided.byUserId, null).viewerMatch(actorId)`. It uses the raw id and no name, so a blank id on either side is Unknown.
  - Step-up `mine`: `decided != null && stepMatch(decided) == Own`. Own only.
  - Unclear approve: three-way. Own → success toast and Changed. Another → `ApprovalStepsRules.taken(decided.decider, at, base, actorId)`. Unknown → `ReceiptWording.uncertain`.
  - The name fallback (`actorName`, `decided.byName == actorName`) is gone. A grep of `actorName|byName` in `PaymentDetailState.kt` at `a680d4911` finds nothing. **OK.**
- **Bill writer note.** `BillEditorState.contributorNotice(viewerId)` returns null unless `writer.viewerMatch(viewerId) == Another`. The words are `w.text(viewerId, Inline)`, so it never says "(you)".
  - `writer` is `d.creator` = `NeoPersonRef.of(dto.createdBy, dto.createdByName)`. The BE sends `createdBy` (`BillJson.kt:136`, `d.createdBy.subject`).
  - After the first save, `it.writer ?: d.creator` keeps the loaded writer, and a new draft's writer is the reader (Own), so no note shows.
  - The screen reads `LocalNeoViewerUserId.current`. **OK.**
- **`actorName` removal vs §1.2.** The `PayablesHost` diff has only two hunks, `@@ -341` and `@@ -364` (the bill editor VM and screen). Line 316 (`SuppliersScreen(..., screens.actorName, ...)`) and line 469 (`SupplierQuickAddHost(..., screens.actorName, ...)`) are untouched. The field `PayablesScreens.actorName` (:45) stays. `SupplierQuickAdd.kt` is not in the diff. Its `actorName` keeps its default, so the editors that now pass named arguments still compile. **OK.**
- **Shared types and receivables (A2m-3).**
  - `TimelineEntry`, `DocumentAllocation` and `ReceiptReversal` keep their primary constructors and the stored-name fields. The fields gain only `@Deprecated` (no level means a warning).
  - The new members are getters (`actor`, `standIn`, `creator`, `undoer`, `reverser`) plus a named `companion of(…)`. Nothing collides with the constructor, and `equals`/`copy` do not change.
  - The receivables code is not in the diff. The 4 receivables tests change only the `BillEditorViewModel` arguments (the dropped `"Anna"`). Receivables behaves exactly as before. **OK.**
  - The `of(…)` path stores `ref.name`, which `NeoPersonRef.of` has already trimmed (blank → null), and only payables callers use it.
- **Stored names are kept (BFL 5 kap.).** Every mapper builds its person with `NeoPersonRef.of(id?, storedName)`, and none drops a non-blank name:
  - `.named()` keeps a named person.
  - `.actedAt(at)` keeps it when there is a name or a time.
  - The non-null `creator`, `requester`/`approver` (bank change), `BankDetailsChange.by` and `ReceiptReversal.reverser` are always people.
  - The screens show `resolveText()` (the name, or "Unknown person"). The refund send-back keeps "the writer" only when there is no name.
  - Ids come in only where the BE sends them (`BillJson:136/139`, `PaymentJson:187/190`, refund `PaymentJson:324`). Everything else is names only, with no id, so it never says "(you)".
- **Baseline.** 18 rows removed (−110), 2 lowered (+5 left): `AccountsA2Transport#2` 3 → 2 and `PayablesHost#1` 5 → 3. Net −105, so 305 → 200. No row grew and no row was added. **OK.**
- **Architecture.** No new `androidx.compose` or `org.koin` import in the VMs or state. `LocalNeoViewerUserId` is read only in `BillEditorScreen`. **OK.**

## 3. Findings

1. **LOW**: `BillsList.kt:186`. `BillColumn.WrittenBy -> it.writtenBy == null` is now dead code. `BillRow.writtenBy` is typed `NeoPersonRef.User?`, but it is always `item.creator`, which is non-null (`PayablesMapper` `creator = NeoPersonRef.of(null, dto.createdByName)`). The column's "empty" check can no longer be true. A list with no writer names now shows "Unknown person" in every row instead of treating the column as empty. That matches "a change that happened is always a person", but the nullable type and the dead check are misleading. **Fix:** make `writtenBy` non-null and drop the check, or test `writtenBy.name == null` if the empty-column rule should stay.
2. **LOW**: `MockPayablesRepository`. The mock's list rows reuse the detail's person (`creator = d.creator, approver = d.approver`). The real list sends names only (B3 gap), so mock rows can carry an id and show "(you)" where the real app never does. Mock-created bills, payments and refunds use `NeoPersonRef.of(null, actorName)` with no id, so the mock demo never shows the contributor note. Tests use the mapper paths, so nothing in production is wrong. **Fix:** in the mock list, strip ids (`NeoPersonRef.of(null, d.creator.name)`), and give mock-created drafts the demo user's id.
3. **INFO**: The bill and payment detail timelines treat a null actor differently. `BillDetailScreen` shows "Unknown person" (`t.actor ?: NeoPersonRef.of(null, null)`); `PaymentDetailScreen` leaves the actor out (`t.actor?.resolveText()`). This matches the server: bill events always carry `e.actor`, while payment approval events go through the shared `ItemApprovalMapper`. Fine as is; noted for A2m-3 consistency.
4. **INFO**: Two wording changes follow the lead rule:
   - ALREADY_POSTED/APPROVED in `PaymentWording`: "someone" becomes "Unknown person" (`core_label_person_unknown`).
   - A reversal with a date but no name reads "Reversed by an unknown person on {date}", no longer "Reversed on {date}".

   Both are intended ("a change that happened is always a person").
5. **INFO**: NOT_SUBMITTER (`AccountsA2Transport:755`) keeps no person when there is no name (`takeIf { it.name != null }`), so the sentence names nobody. This is acceptable for a refusal; no stored name is lost.

## 4. Test strength

- **Red-proven:** `aStepTakenSeenWithNoReaderIdIsUncertainNeverSomeoneElse`, `aStepTakenWithTheDtosBlankIdIsUncertain`, `myOwnDraftShowsNoContributorNote` (and the other note tests), `YearNoTimeNameTest`, the import-notice tests.
- **Guards only** (they would pass on the old code): `anotherWritersDraftNamesThem`, `aStepTakenByAnotherIdNamesThemAndNeverSaysYou`, `aStepTakenByMyIdIsMySuccess`, `aStepUpEndSeenWithABlankStepIdIsNotDone`, all 8 tests of `PayablesPeopleA2m2GuardTest`, and the 4 LOW 2 guards. That is the right set for these paths.
- **Gap:** no test for the Bills list WrittenBy column (Finding 1).

## Verdict

**MERGE.** 0 HIGH, 0 MEDIUM, 2 LOW, 3 INFO. LOW 1 and LOW 2 of the previous review are CLOSED. The two new LOWs can ride with A2m-3.
