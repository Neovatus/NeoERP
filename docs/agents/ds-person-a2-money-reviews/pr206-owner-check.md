# PR #206 (A2a.9 cleanup, head `db24655c7`): owner check for the A2 money files

This is an owner check, not a full review. The base is `origin/develop`. I worked read-only (`git fetch`, `git diff`, `git show`, `git grep`) and read the BackEnd at `origin/develop`. No Gradle, no PR comments.

## Verdict: **OK**

## Points

1. **"Is it me" stays three-way. OK.**
   - No presentation file in the money area changes a `viewerMatch` / `isViewer` / `byYou` site. A grep of every `+`/`-` line under `composeApp/src/commonMain` finds such changes only in the mocks.
   - `PaymentDetailState:269` and `RefundDetail:278` still use `NeoPersonRef.of(decided.byUserId, null).viewerMatch(actorId)`, so the name drop cannot touch them (no name is passed).
   - `ItemApprovalMapper` now builds `decider = NeoPersonRef.of(byUserId, byName)`. A step with no id and no name is now `User(null, null)`, so Unknown, not `System()`, so Another. This closes the fail-open I raised in my first review (LOW 3) and follows lead ruling L-441.
   - No name fallback is added anywhere.

2. **The 2-arg `of(...)` name drop and BFL 5 kap. OK, with a note.**
   - The drop removes only these non-names: blank; equal to the id (any case); containing `@`; UUID-shaped. Any real name is kept, trimmed, with its id (`NeoPersonRefOfTest`).
   - A stored name becomes "Unknown person" only if the backend stored an id, an e-mail or a UUID as the display name. Those are not names, and the kind-based `of` already dropped them for audit (A3).
   - The posting stamp itself (subject + name) is unchanged on the server, so the record stays traceable.
   - Note for the lead: I did not trace every backend name source (`nameLookup` / `actorName` in `AccountsCall`). If any path falls back to the e-mail when a member has no full name, that member's acts will now read "Unknown person" in the App. Please confirm that with the backend owner. It does not block this PR.

3. **Deprecated getters removed; people are now fields. OK.**
   - **`ReceiptReversal.reverser`:** now a `User` field. `of(…)` passes the ref through unchanged.
   - **`DocumentAllocation.creator` / `undoer`:** now fields. `of(…)` keeps the creator when it has a name or an id. The undoer is "an unknown person" whenever `undoneOn` is set. This is the same rule as the old getters, and it now also keeps an id.
   - **`TimelineEntry`:** `actor` and `standIn` are fields. The names-only secondary constructor (mocks and fixtures) builds the same `named()` people. The same holds for `FiscalRegistration` and the period, year-end and journal models.
   - **No person lost:** the readers on the money screens (`BillDetailScreen`, `PaymentDetailScreen`, `ReceiptDetailScreen`, `RefundDetailScreen`, `SalesDocumentDetailScreen`, `AllocationDocumentLinks`, `SupplierRefundsScreen`) are not in the diff. They already read the refs, so no money screen loses a person, a stored name or a "(you)".
   - **`FiscalRegistration.updater`** is now kept when `updatedAt` is set, even with no name ("Unknown person"). This shows more than before.

4. **The A2m-5 "stopped on" lines are handled as listed. OK.**
   - `AccountsRoute` builds `NeoPersonRef.of(actorId, LocalNeoViewerName, isViewer = true)` and passes it to `AccountsPageViewModel(reader)`. `actorId = reader.userId`, the name is display only, and the local `actorName` is gone.
   - `PayablesHost` no longer passes `""`, because `SuppliersScreen` dropped `actorName`.
   - The `actorName` parameters are gone from `SupplierBank`, `CustomerBank`, `SupplierQuickAdd`, `CustomerQuickAdd`, `SpreadingBranch`, `SuppliersScreen` and `CustomersScreen`. `git grep actorName` over these files plus `AccountsRoute` and `NeoSmartContentArea` finds nothing.

5. **Mock "me" (my INFO). Mostly fixed.**
   - What is fixed:
     - Mock sign-in sets `MockEnterpriseData.signedIn`.
     - `MockAccountsIds.me()` is the session's `userId` (`usr-<role>`), the same value `LocalNeoViewerUserId` gives.
     - The mock repositories' `actorName` defaults to the signed-in full name, and `actorId = MockAccountsIds.of(actorName)` maps that name to `me()`.
     - So in demo mode the writer note and "(you)" now follow the reader.
   - Remaining (INFO, mock only):
     - `actorName` is fixed when the repository is created.
     - If the Koin single is created before sign-in, or the demo user signs out and back in as another role in the same process, the mock person goes stale, and its id no longer maps to `me()`.
     - Fix: read `myName()` each time rather than storing it.
   - Separately, a demo person whose name equals the signed-in name maps to "me". That is by design.

6. **No money test deleted or weakened. OK.**
   - No file is deleted.
   - Every assertion removed from a money test has a same-strength replacement on the new field: `actorId` → `actor?.userId`, `reopener?.userId`, `statusChangedByName` → `statusChanger?.name`, `byName` → `by.name` / `decider.name`, `createdByName` → `creator.name`, and so on.
   - Fixture ids moved to the `usr-<slug>` scheme consistently, in both the inputs and the expected values.
   - Two expectations changed on purpose, and both are stricter:
     - "Approved by the system" with no id and no name now reads "Approved by an unknown person" (L-441).
     - `deciderOf(" ", null)` is now `User(null, null)`.
   - My guard classes are unchanged, except `ReceivablesPeopleA2m3GuardTest`, whose two deprecated-getter checks moved to `poster.name` / `creator?.name` / `updater`. That covers `PayablesPeopleA2m2*`, `ReceivablesPeopleA2m3*`, `YearNoTimeNameTest`, `WriteOffUndoPeopleYouTest`, `ReceiptSigned*`, `JournalImportOwnReadOnlyNoticeTest`, `YearActionControllerTest` and `YearEndWizardStateTest`.
   - Assertion lines: 45 removed, 88 added.
