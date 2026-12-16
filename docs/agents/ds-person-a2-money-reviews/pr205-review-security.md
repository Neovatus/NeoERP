# PR #205 security review (`ds/person-1-a2-money` → `develop`, head `bf09036df`)

- Seat: final security seat (money and rights, separation of duties, audit "who did it").
- **Part A:** A2m-5. Range `76198c62f..bad9b1901` (`6470571d9`, `699b004c7` red; `06589e28a` green; `bad9b1901` report), plus the merge
  `cacf89739` of `origin/develop`. Its only conflicts were the person-display baseline and `building-blocks.md` (`git show --cc`). The
  other merged files are develop's own (audit, inbox, organization, `NeoDataExport`, `NeoPersonRef` kind) and are not reviewed here.
  The report commit is `bf09036df`.
- **Part B:** the whole branch, security only (`origin/develop...bf09036df`).
- Sources:
  - `docs/agents/ds-person-1/a2m-5-report.md`, `a2-money-define.md`;
  - my reviews `a2m-4-review-security.md`, `a2m-1-review-security.md`, `a2m-1b-review-security.md`, `a2m-2-review-security.md`,
    `a2m-3-review-security.md`;
  - `docs/risk-paths.txt`.
- Read only. No Gradle run. No PR comment. Line numbers are at `bf09036df`. `P` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts`.

## Part A: A2m-5

### 1. INFO: the go-live view model's name from `LocalNeoViewerName` is display-only
- Source:
  - `P/presentation/AccountsRoute.kt:339`: `val actorName = LocalNeoViewerName.current.orEmpty()`.
  - The shell provides `session.fullName` (blank → null) at `ui/shell/NeoEnterpriseShell.kt:158`, the same value
    `NeoSmartContentArea` passed before. The shell no longer passes `actorName` (`NeoSmartContentArea.kt:452-455`).
- Its only use is `AccountsPageViewModel(…, actorName, …)` → `reader = NeoPersonRef.of(actorId, actorName, isViewer = true)`
  (`P/presentation/home/AccountsPageViewModel.kt:203`).
- `GoLiveReviewViewModel` keeps `reader` in state only (`GoLiveReviewViewModel.kt:94, 111`). It is read in exactly two places, both
  words: `ReviewAndGoLiveScreen.kt:692-697` ("Recorded with the go-live by {own name}", else "Add your name") and `:1128` (the role-change
  line).
- The go-live "is it me" uses the server's `byYou` first, then ids through `viewerMatch` (`GoLiveReviewViewModel.kt:318-319`), and the
  operation key uses `actorId`. No gate, request field or match reads the name.
- `isViewer = true` on `reader` is correct by construction: it is the session's own person.

### 2. INFO: `PayablesHost` passes `""` to `SuppliersScreen`, and the blank goes nowhere
- `P/presentation/payables/PayablesHost.kt:314-317` passes `""` by position. `SuppliersScreen` forwards it to `SupplierSheetHost` (`:109`)
  → `SupplierBankViewModel(…, actorName, …)` (`:222`).
- That parameter is `@Suppress("UNUSED_PARAMETER") actorName: String = ""` (`P/presentation/payables/SupplierBank.kt:257, 270`): never
  stored or read.
- `askedByMe`, the last name compare on this path, is gone from the branch (`git grep askedByMe` finds 0 hits in main code).
- So the blank cannot cause a "you" or "another" claim, and it changes no request. Approve still depends on the server's
  `approval.allowed` / `ownerSelfApproval` and `OWN_BANK_CHANGE`.

### 3. INFO: the receipt `signer` rule labels each person by the stamp they come from
- `P/presentation/receivables/ReceiptDetailState.kt` (`ReceiptDetailRules.signer`), used in `ReceiptDetailScreen.kt:171-179`.
- The rule:
  - two-person → `approver ?: poster`;
  - else → `poster ?: approver`.
- `approved = true` only for the approver stamp, so "Approved by" (and the Owner's-own tag) is used only for the stamped approver, and
  "Posted by" only for the stamped poster. This fixes the old head, which put `d.approver` under "Posted by" on a one-person receipt (my
  A2m-3 review, finding 3 note).
- If the read-time `twoPerson` disagrees with the stamps:
  - Flag true but no approver stamp: the poster shows as "Posted by". This is not a false approval.
  - Flag false on a receipt that was posted two-person: the poster shows as "Posted by", and the approver (the same person, per BE
    `ReceiptPostingService`) is not repeated.
  - Neither case names a person under the wrong act.
- What can be lost in the head line: on the second case, the Owner's-own tag. The receipt timeline still carries the APPROVED event and
  its actor, so the audit trail is intact. Before posting, the rule returns null (no line).
- `(you)` here comes from the ids only: the poster carries `postedBy`; the approver is a name only (B3 gap).
- Test: `ReceiptSignerRuleTest.kt`.

### 4. INFO: `WriteOffUndoPeopleYouTest` checks the right things
- `composeApp/src/commonTest/.../receivables/WriteOffUndoPeopleYouTest.kt:39-61`, through the mapper:
  - the asker's own subject → "Ola Berg (you)"; another reader → no "(you)";
  - the same for the confirmer;
  - a blank subject is no id (`userId == null`) and never "(you)", even for a blank reader.
- This matches `viewerMatch` and `isViewer` (both need a non-null id on both sides). No change is needed.

## Part B: the whole branch

### 5. INFO: no "is it me" is left on a name
Every C9 site of the define (§3.3) now uses the shared `viewerMatch` (server flag first, then ids, blank = Unknown):

| Site | Where | Reviewed in |
|---|---|---|
| Journal editor post | `JournalEditorViewModel.kt:882-897` | A2m-1 |
| Journal detail post, approve step (raw `byUserId`), reverse | `JournalDetailViewModel.kt` | A2m-1, round 2 |
| Post my own journal / contributor note | `isMine`, `creatorMatch` in `JournalEditorRules.kt` | A2m-1 round 2 |
| Period close | `PeriodCloseViewModel.attemptBy` | A2m-4 round 2 |
| Year actions, wizard close, year card | `YearActionController.doneByMe`, `YearEndWizardViewModel.doneByMe`, `YearActorRef.match` | A2m-1b |
| Payment step and step-up end | `PaymentDetailState.stepMatch` | A2m-2 |
| Refund step and step-up end | `RefundDetail.stepMatch` | A2m-3 |
| Bill writer note | `BillEditor.contributorNotice(viewerId)` | A2m-2 |
| Invoice writer note | `InvoiceEditor.contributorNotice(viewerId)` | A2m-3 |
| Journal timeline grouping (same job or same id only) | `JournalDetailState.sameActor` | A2m-1 |

- A grep for name equality in Accounts presentation and mappers (`== actorName`, `byName ==`, `Name ==` on people) finds no person compare.
- What remains:
  - The unused, defaulted `actorName` parameters in `SupplierBank.kt:257, 270`, `SupplierQuickAdd.kt:53`, `CustomerBank.kt:188`,
    `CustomerQuickAdd.kt:46` and `SpreadingBranch.kt:68`, plus the other half's `SuppliersScreen` / `CustomersScreen` pass-through. They
    are never read. A2a.9 deletes them.
  - The mocks' `OWN_BANK_CHANGE` checks still compare names (`MockPayablesRepository.kt:370-371`, `MockReceivablesRepository.kt:1384`).
    These are demo-only (`useMockData`, `NeoAppDi.kt:258-262, 282-286`) and never the real gate. See finding 8.

### 6. INFO: no request field changed
- All DTO changes in `origin/develop...bf09036df` are new optional **response** fields on read DTOs: `JournalRowDto` / `JournalPageDto`
  `authorisedBy`, and `createdBy`, `approvedBy`, `postedBy` and the `*At` times on `BillDetailDto`, `PaymentDetailDto`, `ReceiptDetailDto`,
  `RefundDetailDto`, `SalesDocumentDetailDto` and `SupplierRefundDetailDto`. All default to `null`, and `AccountsJson` has
  `ignoreUnknownKeys`.
- `AccountsA2Transport` / `AccountsA4Transport` change only how error `details` are read: names into `NeoPersonRef`.
- No `*Api.kt` and no repository implementation changed.
- No body builder, `ownerSelfApproval`, `confirmedBankDetails`, version or reason changed in any slice. Each slice review checked its own
  senders.

### 7. INFO: risk paths need no new pin
- The branch adds two main files: `P/data/mapper/PersonRefs.kt` (under the plain glob `…/accounts/data/mapper/**`) and
  `P/presentation/yearend/actions/YearPeople.kt` (under `new: …/presentation/yearend/**`; words only, it decides nothing; A2m-1b review
  finding 7).
- Every decider changed in the branch is already under a plain pin. Examples: the journals `route/**` and `state/**`,
  `PeriodCloseViewModel`, `YearActionController`, `YearEndWizardViewModel`, `PaymentDetailState`, `RefundDetail`, mappers, DTOs, domain.
- The unpinned files read in the slice reviews (`AccountsWording`, `SourceDocumentLinks`, `AllocationDocumentLinks`, `YearActionTexts`,
  `YearEndTexts`, `JournalImportWording`, `AccountsStepUpEnds`) are words only and send nothing.
- `docs/risk-paths.txt` and `scripts/risk-check.sh` are unchanged on the branch.
- `risk-check.sh` reports RISK, as stated in the brief (102 files). Two seats are needed at merge.

### 8. INFO: open items from my reviews (none blocks the merge)

| From | Item | Status |
|---|---|---|
| A2m-4 #1 | Period close name fallback | CLOSED (A2m-4 round 2) |
| A2m-4 #2 | `SupplierBank.askedByMe` | CLOSED (removed from the branch) |
| A2m-4 #3 / A2m-2 #2 | BE: the bank `change()` maps put names under `requestedBy` / `approvedBy` | OPEN, BackEnd row (define §3.4 #4). The App reads only the `*ByName` fields. Rename the keys before adding ids. |
| A2m-4 #7 | Mocks compare names for `OWN_BANK_CHANGE` | OPEN, demo-only (`useMockData`), not a production gate. Move to ids, as A2m-3 did for write-off undo, in a later mock pass. |
| A2m-1 L1–L3 | Approve step System, `isMine`, reverse re-read | CLOSED (round 2) |
| A2m-1b LOW 1 | No-time stored names on year lines | CLOSED (round 3) |
| A2m-1b note | Import notice could name the reader | CLOSED (round 3) |
| A2m-3 #3 note | Receipt approver under "Posted by" | CLOSED (A2m-5 `signer`) |
| A2m-5 | Leftover unused `actorName` parameters (finding 5) | OPEN, A2a.9; never read |
| Define §3.4 | BE gaps: no ids on timeline events, submitter, updater, reverser, list people and bank people | OPEN, BackEnd row. Until then the App shows names with no "(you)". It fails closed. |

## Verdict

**MERGE.** No HIGH, MEDIUM or LOW findings across A2m-5 and the whole branch:
- No "is it me" decision is left on a name.
- No request field changed.
- No stored name is hidden (BFL 5 kap.).
- No e-mail or cross-company person is shown.
- No new risk pin is needed.

The open items (BE id gaps and key names, demo-mock name compares, unused parameters for A2a.9) are tracked and none affects a
production gate.
