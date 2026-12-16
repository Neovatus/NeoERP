# PR #205 (`ds/person-1-a2-money` → `develop`, head `bf09036df`): final correctness review

Scope: A2m-5 (`76198c62f..bad9b1901` plus the report `bf09036df`), the develop merge `cacf89739` (parents `bad9b1901`, `44a1f7c7d`), and the whole branch against `origin/develop` (`44a1f7c7d`, which is also the merge base).

How this was done: read-only, using `git fetch -q`, `git diff`, `git show`, `git grep` and `git merge-tree`. I read the BackEnd at `origin/develop`. No Gradle, no PR comments. The run results quoted below are the builder's.

## Part A: A2m-5

### A1. The builder's call beyond the Define: the go-live name comes from `LocalNeoViewerName`

The Define's A2m-5 precondition is that the old Mac stops reading `actorName` (go-live). That has not happened (`AccountsPageViewModel.kt:91, 203`). The builder instead feeds the §1.2 line `AccountsRoute:340-341`, which is textually unchanged, from a local: `val actorName = LocalNeoViewerName.current.orEmpty()` (`:339`). That let the whole shell pipe go.

**It is the same value.**
- Before: `NeoSmartContentArea:455` passed `session.fullName.orEmpty()`.
- Now: `NeoEnterpriseShell.kt:158` provides `session.fullName?.takeIf { it.isNotBlank() }`, and the local applies `.orEmpty()`.
- The only difference is a whitespace-only name, which now becomes `""`. `NeoPersonRef.of` turns a blank name into null anyway, so the result is identical.

**The provider is in scope.**
- `AccountsRoute(` has exactly one caller, `NeoSmartContentArea.kt:450`.
- `NeoSmartContentArea` is composed at `NeoEnterpriseShell.kt:307`, inside the `CompositionLocalProvider` that opens at `:146-159`.
- Tests that build the route without the provider get `null` → `""`, which is the same as the empty-name path that already exists ("Add your name").

**The name decides nothing.**
- It reaches only `GoLiveReviewViewModel(reader = NeoPersonRef.of(actorId, actorName, isViewer = true))`.
- `reader` is read in only two places, both display: `ReviewAndGoLiveScreen.kt:692` (the own name, or "Add your name") and `:1128` (the name on the role-change line).
- The go-live view model's own match (`GoLiveReviewViewModel:319`) uses ids.
- No `actorName` is left in any MINE host, editor, state or context. `JournalsHost`, `PayablesScreens` and `ReceivablesScreens` all dropped it, and the define's "MINE side only used it for C9 matches and the contributor notice" is now empty.

**OK.** The call is sound, and it is better than waiting: it removes the pipe without touching the old Mac's file.

### A2. `PayablesHost` → `SuppliersScreen(…, "", …)`

`SuppliersScreen.kt:65` has a required `actorName`. Its only uses are two hand-offs and one unused parameter:
- `:109` passes it to the detail composable as `actorName = actorName`.
- That composable's parameter (`:200`, defaulted `""`) is used only at `:222`, `SupplierBankViewModel(repository, companyId, id, actorName, …)`.
- `SupplierBank.kt` has `@Suppress("UNUSED_PARAMETER") actorName: String = ""` on both constructors.
- `git grep actorName` over `SuppliersScreen.kt` finds nothing else.

**OK.** The `""` reaches only the unused parameter. `SupplierQuickAddHost` (`:469`) now takes `isOwner` and `lookups` by name and drops our argument; `SupplierQuickAdd.kt` is untouched.

### A3. Receipt "Posted by" / "Approved by": `ReceiptDetailRules.signer`

What the BackEnd does (`ReceiptPostingService.kt:271-275`, `origin/develop`):
- Every post stamps `postedBy = caller.actor, postedAt = now`.
- `approvedBy = caller.actor.takeIf { twoPerson }`, so an approver is stamped only on a two-person post, and is then the same person.
- `ReceiptJson.kt:150-151` sends `postedBy` (the subject) plus `postedByName`, but `approvedByName` only (B3).

The new rule (`ReceiptDetailState.kt`): `if (d.twoPerson) approved ?: posted else posted ?: approved`. The label comes from the stamp, never from the flag. Every case where the read-time flag disagrees with the stamps:

| Read-time `twoPerson` | Stamps | Old App | New App |
|---|---|---|---|
| true | approver + poster | Approved by {approver} | Approved by {approver} (same person, name only) |
| true | poster only (flag recomputed true after a one-person post) | **Approved by** {poster}: wrong | Posted by {poster} (by id, "(you)" works) |
| false | poster only | Posted by {poster} | Posted by {poster} |
| false | approver + poster (flag recomputed false) | **Posted by** {approver, name only}: no "(you)" | Posted by {poster} (by id) |
| any | neither (draft / submitted) | label with an empty value | row omitted (`listOfNotNull`) |

**OK. This is a correctness gain.** `ownerSelfApproval` now formats only under "Approved by", where it belongs.
- Red-proven by `ReceiptSignedByUiTest`, 2 of 4.
- `ReceiptSignerRuleTest` pins the rule.

See Finding 2 for the one small display change.

### A4. `WriteOffUndoPeopleYouTest`

- It decodes a real `SalesDocumentDetailDto` JSON with `reverseRequestedBy` and `recoveryConfirmedBy` `{subject, name}`, maps it through `SalesDocumentMapper`, and checks:
  - the own subject reads "(you)";
  - another subject reads the name;
  - a blank or whitespace subject never reads "(you)" for the readers `"u-ola"`, `""`, `" "` and `null`, and its `userId` is null.
- It closes my A2m-3 test gap at the mapper/person level. It never went red: it is a guard, because the A2m-3 mapper was already right.
- It does not render `SalesDocumentDetailScreen`. The screen uses `resolveText()`, which reads `LocalNeoViewerUserId`, a pattern already covered elsewhere. **Adequate.**

### A5. Other A2m-5 edits

- **`ownerName` → `ownerLabel`** (`AccountsRoute :200, :986, :1444, :1564`; `NeoSmartContentArea:459`).
  - The Define's condition for `:1563` is that the old Mac renames its parameter. That holds: `AccountsHomeScreen.kt:202` has `ownerLabel: String? = null`.
  - The call is positional, so only the local name changed. Behaviour is unchanged.
- **`AccountsAreaPage.kt:73`**: the edit drops only `screens.actorName` from the call to the MINE `ReceivablesHost`, plus the `ReceivablesScreens.actorName` field. See Finding 3.
- **`JournalsHost` and `ReceivablesHost`** drop the parameter. `SpreadingBranch` and `CustomersScreen` default it, and their files are untouched.
- **Architecture:** no Compose or Koin imports added to view-models or state.

## Part B: the merge and the whole branch

### B1. Merge `cacf89739`: nothing dropped

I ran `git merge-tree --write-tree bad9b1901 44a1f7c7d`. It auto-merges everything except two files. `git diff <merge-tree> cacf89739` shows changes in those two files only:

- **`docs/design/specs/building-blocks.md`**: only the conflict markers are removed. Both our A2m-4/A2m-5 lines and develop's "A3 (2026-12-16): the audit trail … Inbox." line are kept.
- **`person-display-baseline.txt`**: the conflict block is removed with neither side kept, and that is correct:
  - Ours held `AuditWording.kt#3|2` and `CompanyBranchDetail.kt#3|1`. Develop's A3 cleared both: neither row is in `origin/develop`'s baseline.
  - Develop's side held the year-end rows (`YearActionController/State/Texts`, `YearOffers`, `YearEndTexts`, `YearEndWizardViewModel`) and `NeoSmartContentArea#1|2`. Our branch emptied all of these (A2m-1/1b, A2m-5).
- Every other file equals the automatic merge.

### B2. Baseline 812 → 51, nothing new or grown

The head baseline is 51 hits in 15 rows (`cacf89739` and `bf09036df` are equal). `origin/develop` = merge base = 545 hits in 97 rows (after the old Mac's A2a and A3).

I compared every `c…` row of the head with develop: **0 new rows and 0 rows grown.** This agrees with the coordinator's own check.

### B3. §1.2 and old-Mac files

`git diff origin/develop...bf09036df` touches none of: `CustomerQuickAdd.kt`, `CustomersScreen.kt`, `SuppliersScreen.kt`, `SupplierQuickAdd.kt`, `SpreadingBranch.kt`, `AccountsPageViewModel.kt`, `AccountsHomeScreen.kt` (`AccountsNotInAgreement`), `CalendarYearLines.kt`, `ReturnSettings.kt`, `ApprovalStepsRules.kt`.

The only §1.2-adjacent lines edited are the ones A2m-5's row covers:
- `NeoSmartContentArea:455/459`;
- `AccountsRoute`'s `ownerName` lines (`:1563` with the rename condition met);
- `AccountsAreaPage:73` (Finding 3).

`AccountsRoute:340-341` (the go-live view model call) is textually unchanged.

### B4. My earlier findings across A2m-1..5

| Review | Finding | Status |
|---|---|---|
| a2m-1 (A2m-4 r2 + A2m-1) | 1 MEDIUM (Reverse re-read fail → Another), LOW 2–5 | CLOSED in round 2 (a2m-1b review) |
| a2m-1b | LOW 1 (no-time stored name), LOW 2 (guards) | CLOSED in round 3 (a2m-2 review) |
| a2m-2 | LOW 1 (Bills list Written by dead check), LOW 2 (mock list rows / draft ids) | CLOSED in A2m-3 (a2m-3 review) |
| a2m-3 | INFO test gap (write-off "(you)" by subject) | CLOSED: `WriteOffUndoPeopleYouTest` |
| a2m-3 | INFO 2: mock-data mode's repository person (`mock-actor-anna`) never equals the mock session viewer (`usr-<role>`) | **OPEN, INFO only.** Demo mode: the writer note shows on the reader's own mock drafts and "(you)" never shows. This existed before (name mismatch). Mock only. |

No HIGH, MEDIUM or LOW from my seats remains open.

## Findings

1. **INFO**: A2m-5 went beyond the Define by feeding `AccountsRoute:340-341` from `LocalNeoViewerName`. Verified safe:
   - it is the same value, with one caller inside the provider's scope;
   - the name is display-only (go-live "Add your name" and the role-change line) and never decides anything.

   The Define's A2m-5 precondition (the old Mac stops reading `actorName`) is replaced by this local. A2a.9 still has to move `AccountsPageViewModel` to the viewer and drop the local. This is listed in the report.
2. **INFO**: On a draft or submitted receipt, the head's "Posted by" / "Approved by" row is now omitted. Before, it showed the label with an empty value (`signer` returns null, and the row sits in `listOfNotNull`). Nothing was signed yet, so this is more correct. Noted only because it is a visible change outside the person words.
3. **INFO**: `AccountsAreaPage.kt:73` is on the Define's L-411 "do not touch" list, but Q3 recommended that A2m-3 own it after checking with the old Mac. The edit drops only our own argument to our own `ReceivablesHost`, and the old Mac's file set is untouched. I cannot see in git whether Q3 was confirmed with the old Mac. **The lead should confirm it before the merge.** No code change is needed.
4. **INFO**: Under a two-person "Approved by", the approver has no "(you)", because the BackEnd sends `approvedByName` only (B3). The backend stamps the approver as the same person as the poster, who does carry an id. Taking the poster's id for the approver would be an inference, so the code correctly does not do it. A BE gap item: send `approvedBy` (the subject) on the receipt detail.
5. **INFO**: The mock-mode viewer mismatch (B4 table) is still open. It is optional and mock only.

## Verdict

**MERGE.** 0 HIGH, 0 MEDIUM, 0 LOW, 5 INFO.

- The merge kept both sides.
- The baseline is 812 → 51 with no new or grown rows.
- No §1.2 or old-Mac file was edited outside A2m-5's row.
- Every earlier HIGH, MEDIUM and LOW from my seats is closed.
- Finding 3 (Q3 confirmation) is for the lead to confirm. It does not block the merge.
