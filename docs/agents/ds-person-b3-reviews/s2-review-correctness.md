# DS-PERSON-1 B3 S2 (payables documents) and the S1 LOW fixes: correctness review

Seat: correctness. Range `393f344da..86065b3aa` on `origin/ds/person-1-b3` (NeoERP-BackEnd). I worked read-only: no
Gradle, no checkout, and I read files with `git show 86065b3aa:<path>`. Sources: `b3-define.md`, `b3-s2-report.md`, my S1
review, workspace `docs/PRINCIPLES.md`.

Path shorthands: `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`. `T/` =
`services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/payables/`. `PP` =
`T/PayablesPeopleIdsTest.kt`.

## 1. The S1 LOWs

| S1 finding | Status | Evidence |
|---|---|---|
| 2: explicit null vs a missing key | **CLOSED** | `PersonIds.sent` asserts `key in block` before it reads the key (`T/PersonIds.kt:28`). Every person pair in `BankPeopleIdsTest` and in S2 reads through it. The one legitimate absence (a payee snapshot stored before B3) is now asserted as absent. |
| 3: login, e-mail and job subjects beyond supplier/payment | **CLOSED** | `aLoginOrJobSubjectOnCustomerSideIsNeverSentAsAnId` covers customer `bankDetailsChanged`/`bankChange`, the refund payee on `/refunds/sources`, the 409 details and the customer step-up summary. `aLoginRequesterOnAWaitingSupplierRequestIsNeverSent` covers the supplier 409, `pendingBankChange` and the step-up summary. Each uses `PersonIds.absent`. |
| 4: isolation checked against an empty company B | **CLOSED** | Company B now creates its own supplier or customer. The test asserts the 200 answer, that the list is exactly B's own row, and that A's party id and people ids are absent. The same pattern is used in all S2 tests (`PP:88-95, 177-184, 313-319`). |
| 5: no API test for a person with an id and no name | **CLOSED** | `aNamelessRequesterReadsNullNameBesideTheId`: the pending block, the one-request read, the 409 details and the step-up summary each send a null name beside the id. S2 adds a nameless reverser (`PP:151-156`). |
| 7 (INFO): `requestedBySubject` had a default | **CLOSED** | The default is gone (`acc/application/service/payables/supplier/SupplierBankChangeService.kt:150`). |

## 2. Slice S2

### Rows
Every S2 row is present with the §3.1 key names. I checked each site at C3:
- bills (`BillJson.kt`): list `:40`, detail `:140-141`, allocations `:120-121`, timeline `:145`;
- payments (`PaymentJson.kt`): list `:51`, allocations `:159-160`, reversal `:188`, detail `:193-194`, timeline `:207/214/230/234`;
- supplier refunds: list, reversal, detail and timeline (`SupplierRefundController.kt:244, 321, 326-328`);
- `ApprovalTimelineEntry.actorId` (`JournalModels.kt:294`);
- stand-in `forUserId` at read time and stored (`SubledgerApprovals.kt:593, 617`; `PaymentApprovalService.kt:364`);
- the a44 refusals (`ApDocumentApprovalService.kt:321`, `PaymentApprovalService.kt:256, 675, 688`, `PaymentStepApprovalService.kt:183`, `ApDocumentModels.kt:224`, `PaymentModels.kt:167`, `SubledgerWithdraw.kt:57`, `SubledgerApprovals.kt:749`, `ApAllocationService.kt:220`).

Notes on the values:
- Values come from `JournalActor.userId`, or from a non-null `UUID` column for step rows: `ItemApprovalStep.decidedByUserId: UUID` (`acc/domain/approvallimits/ItemApprovals.kt:79`). `.toString()` therefore never yields the string `"null"`.
- `NOT_SUBMITTER.submittedBy` takes the same actor as the name, `submittedBy ?: createdBy` (`SubledgerWithdraw.kt:56-57`).
- Define a44's "PAYEE_CHANGED" lines (255 and 182) are in fact `BANK_DETAILS_NOT_CONFIRMED`. Using `changedBy` there is the right reading of the Define.
- A grep of payables and subledger code for remaining `*Name" to` entries finds only:
  - pairs that already have their id;
  - supplier master names (D6);
  - opening-import `APPROVAL_RUN_ACTIVE.startedByName`, which is in no B3 row.

### The builder's calls beyond the Define
All are **right**. They are additive, use the same rule, and live in shared code that S2 already had to touch:
- **Customer refunds get the shared parts now.** `TimelineRow` and the `SubledgerApprovals` overlay are shared code (Define §6 orders S2 before S3 for this reason), and `SubledgerWithdraw` and `SubledgerApprovalSteps.payeeChanged` are shared too. Leaving refunds out would have meant forking the shared code.
- **Extra supplier-refund refusals** (`SupplierRefundDraftService.kt:171`, `SupplierRefundPostingService.kt:344, 353`). They belong to the same document family as a43, and §1 scope covers "refusal details that name a person".
- **The payments half of a15** (`SubledgerApprovals.kt:729`). Its function is shared by payments and refunds. The journal half (`JournalApprovalSteps.kt:73`) stays in S4.

The scope left for S3 is clean, but the Define should record what moved (finding 5).

### `forUserId` stored on the payment `APPROVED` event
This is a **write change**, and the Define allows it. Define b5 names `forUserId` on the stored `APPROVED` (`PaymentApprovalService.kt:363`) for new writes, and D4 forbids only a backfill. Nothing old is rewritten.

The stored copy cannot change what a check reads:
- `approvedDetails` is built after `recordStepInTransaction` (`:351-354`). Its only use is `timeline.append` (`:366`): `grep approvedDetails` finds 2 hits.
- No main code reads stored event `details` for decisions. A grep of `details[...]` and `details.get(` in main code finds only refusal-wording and validator maps.
- The two-person, stand-in and keep-later rules read step rows (`ApprovalTypes.kt:225` `usedSet`, `StepAuthority.kt:288`), never timeline events.
- At read time, the overlay replaces the stored value with the same value taken from the step row (`PaymentJson.kt:230`).

### Calls that gain a trailing `byId`
`git diff … -- 'services/**/application/service/**' | grep '^-'` shows 27 removed lines. Each comes back unchanged except for appended `"<key>" to …` entries or one appended `byId` argument. The report says "four lines", but there are **eight**:
- 4 `PayeeChangedDuringApproval(…)` constructions (`PaymentApprovalService.kt:496`, `PaymentStepApprovalService.kt:176`, `RefundApprovalService.kt:404`, `RefundStepApprovalService.kt:199`);
- 4 `payeeChanged(…, result.byId)` throws.

No condition changed. The two `stepsCount > 1` guard lines are carried over unchanged.

### `SubledgerWithdrawTest:106-107`
**Right.** The exact-map pin gains `"submittedBy" to preparer.subject`. It stays an exact equality, so it still pins the whole map, and it was red on C3 before the update.

### `T/PersonIds.kt`
It **really asserts presence**:
- `sent()` (`:24-30`) asserts `it in block` for every key. `pair()` and `timeline()` both go through it.
- The 7 red failures on C2 all fail with "'<key>' is not sent", which proves it bites.
- `canonical()` stays a guard. It passes when a key is absent; presence is the job of `sent`.

### Examples
**Additive only.** The 5 files gain `updatedBy`, `submittedBy`, `actorId`, `forUserId` and `submittedBy`. The one `-` line is the trailing-comma change in `403-NOT_SUBMITTER.json`.

### Test strength
- Every `@Test` in `PP` is declared `: Unit` (7).
- I1–I5 are asserted, including I3 (renamed people, and nameless) and I2 with B's own data.
- The stored `forUserId` is checked in the database (`PP:240-243`).
- Guard-only parts: the C1 additions to `BankPeopleIdsTest`, the `canonical` walks and the 404 checks.

## Findings

1. **LOW**: `PP` has no test that a **customer refund** sends the new shared keys.
   - Missing: refund `APPROVAL_STEP_TAKEN.byId`, refund `PAYEE_CHANGED_DURING_APPROVAL.byId`, and the refund `APPROVED_STEP`/`APPROVED` `forUserId`.
   - What is covered: refund timeline `actorId` presence only through the regenerated `refunds/withdraw/200-success.json`, and refund `NOT_SUBMITTER` through `SubledgerWithdrawTest[R]`.
   - The code is shared and proven on payments, so the risk is low. S3's red tests should cover these refund paths, using `PersonIds.sent`.
2. **LOW**: Same key name, two value rules. This is wider than Define §3.1 says.
   - List `createdBy`/`approvedBy` (new) follow `personIdOf`. Detail `createdBy`/`approvedBy` stay the raw subject (D2): bill `BillJson.kt:139`, payment `PaymentJson.kt:192`, supplier refund `SupplierRefundController.kt:325`.
   - For a non-UUID subject, the list says `null` and the detail says the raw text. `billLoginOrJobSubjectsAreNeverSentAsIds` sets `approved_by = 'akhan.login'` (`PP:105`), so the bill detail then sends `approvedBy: "akhan.login"`. The test asserts absence only for `ann@example.com`, and never calls `canonical` on that detail (`PP:115`).
   - This is not a regression: D2 chose it, and accounts-c states it for bill and payment. Define §3.1 calls the journal `postedBy` pair "the one same-named pair", which is inaccurate.
   - Fix: the lead updates §3.1. The accounts-c S2 note should also name supplier-refund detail `createdBy`, and say the values differ only for a non-UUID subject.
3. **LOW**: `PersonIds.ID_KEYS` (`T/PersonIds.kt:15-19`) now includes the D2 keys `createdBy` and `approvedBy`. A `canonical()` walk over a detail with a non-UUID stored subject would therefore fail on a legitimate D2 value. The login tests avoid this by not walking the detail. Either document that `canonical` assumes UUID subjects, or have the walk skip the D2 detail keys, so the S3/S4 builders don't trip on it.
4. **INFO**: The report says the `byId` argument was added on "four lines"; it is eight (see above). This is a report wording error only.
5. **INFO, for the lead and the Define**: S2 already delivered parts of later rows:
   - a50: refund timeline `actorId`;
   - a53: refund `NOT_SUBMITTER`, `PAYEE_CHANGED_DURING_APPROVAL`, `APPROVAL_STEP_TAKEN`;
   - a36: refund read-time `forUserId`;
   - a15: the sub-ledger half.

   Mark these on rows a50/a53 (S3) and a15 (S4) so S3/S4 neither redo nor miss them. What S3 still owns:
   - refund list, detail and reversal;
   - stored `forUserId` (b5 refunds, `RefundApprovalService.kt:306`);
   - `BANK_DETAILS_NOT_CONFIRMED` on refunds (`RefundApprovalService.kt:240`, `RefundStepApprovalService.kt:206`);
   - the other a53 refusals.
6. **INFO**: The payment and refund `approval` block (`ApprovalDecisionDto.forName`, a9) still has no `forUserId` until S4. The App lane should not expect it before S4.
7. **INFO**: Journals: `ApprovalTimelineEntry.actorId` is filled (`JournalReadService.kt:282`) but not serialised yet. The journal examples are unchanged, which confirms `JournalDtos` maps the field explicitly. S4 must wire it.

No HIGH or MEDIUM findings. No condition changed, no two-person or stand-in input changed, and there is no migration and no backfill.

## Verdict

**MERGE**. Take findings 1 and 3 into S3's red tests and test helper. Finding 2 and finding 5 are Define and doc updates for the lead.

Brief: unclear or missing — none.
