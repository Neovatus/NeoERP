# A2m-3 (receivables) + A2m-2 LOW fixes: correctness review

Branch `origin/ds/person-1-a2-money`, range `a680d4911..76198c62f` (`7017aa33a` red, `2313a0a31` green, `aa771c2cf` test fix, `76198c62f` report).
Read-only: `git fetch -q`, `git diff` / `git show` / `git grep` only. No Gradle. The run results are the builder's; I did not rerun them.

## 1. My A2m-2 LOWs

| # | Status | Evidence |
|---|---|---|
| LOW 1: `BillsList:186` dead `writtenBy == null` | **CLOSED** | `BillRow.writtenBy` is now a non-null `NeoPersonRef.User`. The column leaves the table only when `writtenBy.name == null` for every row. `BillsListScreen` reads `r.writtenBy.resolveText()`. The same fix is applied to `SalesDocumentsList`/`DocumentsListScreen`: Written by = `writtenBy.name == null`, Submitted = `submittedBy == null`. Proven red by `PayablesPeopleA2m3LowsTest.theWrittenByColumnStepsOutWhenNoRowNamesItsWriter`, with a guard for one named row. |
| LOW 2: mock list rows carry ids; mock drafts have no writer id | **CLOSED** | Both mocks build list rows through `listed(p) = NeoPersonRef.of(null, p.name)`, so rows are names only. Mock-created drafts carry `actorId` (bills, payments, supplier refunds, invoices, receipts, invoice approver, receipt poster, write-off undo people). Proven red by `theMocksListRowsCarryNoPersonIds` and `aDraftTheMockCreatesCarriesTheWritersId`. |

## 2. A2m-3 checks

- **`RefundDetail` step "is it me" (C9). OK.**
  - `stepMatch(decided) = NeoPersonRef.of(decided.byUserId, null).viewerMatch(actorId)`. It uses the raw id and no name.
  - Step-up `mine` is Own only.
  - An unclear Approve is three-way:
    - Own: success toast and Changed.
    - Another: `ApprovalStepsRules.taken(decided.decider, at, base, actorId)`.
    - Unknown: `accounts_common_error_result_uncertain`.
  - `actorName` and `decided.byName` are gone from `RefundDetail.kt`. This is the same shape as payments in A2m-2.
- **Invoice writer note. OK.** `InvoiceEditorState.contributorNotice(viewerId)` shows the note only when `writer.viewerMatch(viewerId) == Another`. It builds the words with `text(viewerId, Inline)`, so it never says "(you)".
  - `writer` is `d.creator`, which is `of(dto.createdBy, dto.createdByName)`. The backend sends `createdBy` (`ReceivablesJson.kt:207`).
  - On save, `it.writer ?: d.creator` keeps the loaded writer.
  - The screen passes `LocalNeoViewerUserId.current`.
  - Red-proven by `myOwnInvoiceDraftShowsNoContributorNote` and `anInvoiceWriterWithNoIdShowsNoContributorNote`.
- **Write-off undo asker and confirmer. OK.**
  - The mapper builds `w.reverseRequestedBy?.let { NeoPersonRef.of(it.subject, it.name) }`, and the same for `recoveryConfirmedBy`. The subject becomes `userId`; a blank subject becomes null and so reads Unknown, which fails closed.
  - Presence is unchanged: a person exists exactly when the DTO object exists. So `asked = reverseRequester != null` (`SalesDocumentDetail:163`) and `requested` (`:330`) gate exactly as before.
  - The only code that ever read `.subject` was the mock. It now compares `userId == actorId` (`MockReceivablesRepository:416/428/431/520`).
  - The screens show `resolveText()`, so "(you)" comes only from the id.
- **§1.2. OK.** `CustomerQuickAdd.kt`, `CustomersScreen.kt` and `AccountsAreaPage.kt` are not in the diff.
  - `ReceivablesHost` keeps its `actorName` parameter (needed by the `AccountsAreaPage:73` positional call and `CustomersScreen`), with a note that A2m-5 removes it.
  - The `CustomerQuickAddHost` calls drop only our argument and use the named default.
- **Removed key `accounts_receipt_title_reversed_on`. Nothing shows less than before.**
  - Old `ReceiptDetailScreen` branches:
    - name + date → "Reversed by {name} on {date}";
    - name → "Reversed by {name}";
    - date → "Reversed on {date}";
    - neither → "Reversed".
  - New branches:
    - date → "Reversed by {name | an unknown person} on {date}";
    - otherwise → "Reversed by {name | an unknown person}".
  - `reverser` is always a person, so every case shows the same or more. Only the no-name, no-date case changes, from the bare status to "Reversed by an unknown person", which is the intended rule ("a change that happened is always a person"; the same as payments in A2m-2).
  - The key had no caller left. It was removed in all four languages, and the i18n unused-key rule enforces that.
- **Mock `actorId` default `mock-actor-<name>`: acceptable for mocks.**
  - Two mock users with the same name would match as Own. The mock is the only place where an id is derived from a name: production ids come from the server.
  - Tests that need two people use different names or set `actorId`.
  - See Finding 2 for the mock-mode viewer.
- **Run gap: the fix is test-only. Accepted.**
  - `aa771c2cf` touches only `InvoiceEditorViewModelTest.kt`: 3 lines change the note call from names to ids (`contributorNotice("mock-actor-anna")`, `contributorNotice(repo.actorId)`).
  - No main code changed after the full run (4851 tests, 1 failed: that test). The rerun of that class gave 14 tests, 0 failed.
  - The test now matches the new API, and the expected text is unchanged.
- **Stored names are always kept (BFL 5 kap.). OK.** Every mapper builds `NeoPersonRef.of(id?, storedName)`:
  - `.named()` keeps a named person; `.actedAt(at)` keeps a named or dated one.
  - `creator`, `reverser` and `ReceiptErrorDetails.poster` are always a person.
  - Refund payee `changer` uses `actedAt(changedAt)`, and the transport's `changer` keeps a name or a date.
  - Send-back falls back to "the writer" only when there is no name.
  - `FiscalRegistration` `createdByName`/`updatedByName` are now deprecated getters returning the same value. For `ReturnSettings:212` (`updatedByName ?: createdByName`) one thing improves: a blank updater no longer hides the creator.
  - Ids are read only where the backend sends them: `ReceivablesJson:207/210` (invoice writer and approver), `ReceiptJson:147/150` (receipt writer and poster), `RefundController:402` (refund writer), and write-off `subject`. Everything else is names only and never says "(you)".
- **Wording. OK.**
  - `ReceiptWording` ALREADY_POSTED: "Someone" becomes "Unknown person".
  - `RefundWording` BANK_DETAILS_NOT_CONFIRMED: an empty name ("…by . Tick…") becomes "an unknown person".
  - The bank-pending hint keeps the "someone other than {name}" sentence only when there is a stored name; otherwise the plain sentence.
  - NOT_SUBMITTER uses `submitter.text(null, Standalone)`.
- **Baseline. OK.** 200 → 78: −125 removed, +3 kept, net −122, 22 rows. The only `+` row is `ReceivablesHost#1`, which went 9 → 3. No row grew and no row was added. `AccountsAreaPage#1` 2 is kept (§1.2).
- **Architecture. OK.** No new Compose or Koin imports in the view-models or state. The viewer id is read only in `InvoiceEditorScreen`.

## 3. Findings

1. **INFO**: Null timeline actors are handled differently on two screens, matching A2m-2:
   - `ReceiptDetailScreen` and `SalesDocumentDetailScreen` show "Unknown person" (`t.actor ?: NeoPersonRef.of(null, null)`).
   - `RefundDetailScreen` leaves the actor out (`t.actor?.resolveText()`).

   This is consistent: the refund timeline goes through `ItemApprovalMapper`, and receipt and invoice events always carry `e.actor`. No change needed.
2. **INFO**: Mock-data mode (`NeoErpEnvironment.useMockData`) has a viewer mismatch.
   - The mock repositories' person is `actorName = "Anna"`, id `mock-actor-anna`.
   - The mock session's viewer id is `usr-<role>` (`MockEnterpriseData.kt:41`).
   - Result: in the demo, the reader's own mock drafts show "You're editing a draft written by Anna", and "(you)" never appears on mock details.
   - This is not a regression: by name it already mismatched unless the demo user was called Anna. It affects the mock only, never production.
   - Optional: wire the mock repositories' `actorId` to the mock session's user id.
3. **INFO**: `ReceiptErrorDetails.poster` is now a constructor field with default `NeoPersonRef.of(null, null)`, and `postedByName` is a deprecated getter returning the same value. Only ALREADY_POSTED/APPROVED read it. Fine.

## 4. Test strength

- **Red-proven:**
  - `ReceivablesPeopleA2m3Test`: 7 of 11 (the refund step with no reader id / blank DTO id, the invoice note own / no id, ALREADY_POSTED nameless, the two refund bank-change nameless cases).
  - `PayablesPeopleA2m3LowsTest`: 3 of 4.
- **Guards only:** `aRefundStepTakenByAnotherIdNamesThemAndNeverSaysYou`, `aRefundStepTakenByMyIdIsMySuccess`, `aRefundStepUpEndSeenWithABlankStepIdIsNotDone`, `anotherWritersInvoiceDraftNamesThem`, `theWrittenByColumnStaysWhenOneRowNamesItsWriter`, and all 7 of `ReceivablesPeopleA2m3GuardTest` (written after the red run).
- **Gap (INFO):** no dedicated test pins the write-off asker or confirmer "(you)" by subject id. `T3WriteOffFixesTest` and `WriteOffReviewFixesTest` cover the gate presence only.

## Verdict

**MERGE.** 0 HIGH, 0 MEDIUM, 0 LOW, 3 INFO. My A2m-2 LOW 1 and LOW 2 are CLOSED.
