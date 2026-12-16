# DS-PERSON-1 B3 S2 (payables documents) and the S1 LOWs: security review

Seat: security (bank-detail fraud, separation of duties, tenant isolation, personal data). Read-only, no Gradle.
Range `393f344da..86065b3aa` on `origin/ds/person-1-b3`: `fc4a150a3` (S1 LOWs), `3ed5d05fd` (red), `995579424` (green),
`86065b3aa` (report `docs/agents/ds-person-1/b3-s2-report.md`). `acc/` =
`services/accounts-service/src/main/kotlin/com/neovatus/accounts/`; `T/` =
`services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/payables/`. Lines at 86065b3aa.

## Method

The whole main diff (`git diff 393f344da..86065b3aa -- 'services/**/main/**/*.kt'`, 20 files) read line by line; each
new id compared with the name beside it. Every `forUserId` writer and reader grepped in `acc/`. `ItemApprovalStep`
nullability checked. `T/PayablesPeopleIdsTest.kt`, `T/PersonIds.kt` and the changed `T/BankPeopleIdsTest.kt` read
(isolation, login, stand-in parts). Define D2 and the lead review read. `docs/risk-paths.txt` checked against every
changed main path.

## Part 1: S1 LOWs

| S1 LOW | Status | Evidence |
|---|---|---|
| 1. Isolation list checks without 200 | **CLOSED** | B gets its own supplier/customer, the list is asserted 200 and exactly B's row, and A's party id and people ids are absent (`T/BankPeopleIdsTest.kt:79-88, 135-145`). S2 uses the same pattern for bills, payments and supplier refunds (`T/PayablesPeopleIdsTest.kt:88-95, 178-184, 313-319`). |
| 2. Step-up header comment | **CLOSED** | `acc/delivery/http/stepup/AccountsStepUpFacts.kt:38-40` now says the only id shown is a person's user id beside the stored name (`requestedBy`), "shown, never bound". It matches `critical-actions.md`. |

## Part 2: S2 checks

1. **Who did what.** Each new id is taken from the same object as the name beside it:
   - bill list `BillJson.kt:40` (`createdBy`/`submittedBy`/`posting.approvedBy`); detail `:140-141`; allocations
     `:120-121`; timeline `:145` (`e.actor`);
   - payment list `PaymentJson.kt:51`, detail `:193-194`, reversal `:188` (`it.by`), allocations `:159-160`;
   - timeline `TimelineRow.actorId` (`:214`) filled from `it.actor` at `:207`, refunds `RefundController.kt:409`;
     `APPROVED_STEP` from the same step row (`SubledgerApprovals.kt:608-609` `decidedByName`/`decidedByUserId`,
     `JournalReadService.kt:281-282`);
   - stand-in `forName`/`forUserId` from the same step (`SubledgerApprovals.kt:593, 616-617`,
     `PaymentApprovalService.kt:364`);
   - supplier refunds `SupplierRefundController.kt:244, 321, 326-328`;
   - refusals: `ALREADY_APPROVED` (`ApDocumentApprovalService.kt:321` `posting.approvedBy`, `PaymentApprovalService.kt:675`
     `by`), `ALREADY_REVERSED` (`:688` `r.by`), `ALREADY_POSTED`/`ALREADY_REVERSED` on supplier refunds
     (`SupplierRefundPostingService.kt:344, 353`), `VERSION_CONFLICT` (`ApDocumentModels.kt:224`, `PaymentModels.kt:167`,
     `SupplierRefundDraftService.kt:171`, all `updatedBy`), `NOT_SUBMITTER` (`SubledgerWithdraw.kt:56-57`: `(submittedBy ?:
     createdBy)` for both), `BANK_DETAILS_NOT_CONFIRMED` (`PaymentApprovalService.kt:256`, `PaymentStepApprovalService.kt:183`
     `changed.changedBy`), `PAYEE_CHANGED_DURING_APPROVAL` (`bank.changedBy` both), `APPROVAL_STEP_TAKEN`
     (`SubledgerApprovals.kt:729` `atStep`), `ALLOCATION_UNDONE` (`ApAllocationService.kt:220` `undoneBy`).
   No swap. `ItemApprovalStep.decidedByUserId` is a non-null `UUID` (`acc/domain/approvallimits/ItemApprovals.kt:79`),
   so `decidedByUserId.toString()` can never send the text `"null"`. `forUserId?.toString()` keeps a real null.
2. **Stored `forUserId` on the payment `APPROVED` event** (`PaymentApprovalService.kt:364`). The value is built on the
   server from `lastStep`, the step row just recorded in the same transaction. No request field feeds it. Stand-in,
   two-person, owner-self and approval-limit decisions read `item_approval_steps.for_user_id` through `ItemApprovalStep` /
   `StepDecision` (`ItemApprovals.kt:81, 91`; `ItemApprovalJdbcAdapter.kt:350`) and the policy (`verdict.option.forUserId`,
   `SubledgerApprovals.kt:363`). Nothing in `acc/` reads `details["forUserId"]` or `details["forName"]` from a timeline
   event (grep: only writers, plus `ApproveRefusalWords.kt:54`, an unrelated refusal word). On read, `PaymentJson.kt:229`
   lays the live step's `approvedDetails` over the stored details, so for a multi-step approval even the display comes
   from the step row. A forged or wrong stored value could at most mislabel an old, display-only timeline entry. It
   cannot grant or deny an approval. Writing to the events table already needs database access, which is outside this threat.
3. **Four calls with a trailing `byId`.** `PaymentApprovalService.kt:390`, `PaymentStepApprovalService.kt:195`,
   `RefundApprovalService.kt:322`, `RefundStepApprovalService.kt:219` only pass `result.byId` into
   `SubledgerApprovalSteps.payeeChanged` (`SubledgerApprovals.kt:744-749`), which builds the refusal map. The four
   `PayeeChangedDuringApproval(...)` constructors (`PaymentApprovalService.kt:496`, `PaymentStepApprovalService.kt:176`,
   `RefundApprovalService.kt:404`, `RefundStepApprovalService.kt:199`) gain the third argument after the payee-change
   decision has already been taken. The `when` branches, the `payeeVersion` test, the cancel, `REJECTED` timeline and
   audit lines are untouched. No condition changed. The same holds for `SubledgerWithdraw.kt:55`: the `refusal(kind, mine(...))` test is unchanged, and only the thrown map grows.
4. **Customer refunds.** They gain only output: timeline `actorId` (`RefundController.kt:409`), read-time `forUserId`
   (shared overlay), and the `NOT_SUBMITTER`, `PAYEE_CHANGED_DURING_APPROVAL` and `APPROVAL_STEP_TAKEN` id keys. No refund
   gate (`mine`, contributor, payee frozen (SR-H4), PAY-6 confirm, stand-in) reads any of them. The neighbour set covers
   `RefundApprovalStepsTest`, `RefundConcurrencyTest` and `ReceivablesStepUpT3Test` (report, green).
5. **Tenant isolation.** There is no new endpoint, parameter or lookup by id. Every id comes from a row or step already
   read under the caller's scope. Tests: B (with its own data) gets 404 on A's bill, payment and supplier refund, and B's
   list is exactly B's row without A's ids (`T/PayablesPeopleIdsTest.kt:88-95, 178-184, 313-319`).
6. **Personal data and stored names.** New keys go through `personIdOf` (UUID or null) or are a stored `UUID`. A login
   or `system` subject on bill and payment rows and events reads null under every new key (`T/PayablesPeopleIdsTest.kt:99-117,
   188-204`). Names stay the stored snapshots, there is no lookup by id, and rename and nameless cases are covered (report I3).
7. **Pins.** Every changed main path is a risk path (`docs/risk-paths.txt:12, 26, 30, 43-45, 47`, delivery glob `:171`).
   `docs/risk-paths.txt` and `scripts/` are untouched. No new KNOWN_FILES pin is needed.

## Findings

1. **LOW** (existing, Define D2) `acc/delivery/http/payables/bill/BillJson.kt:139, 142` and
   `acc/delivery/http/payables/payment/PaymentJson.kt:192, 195`: the bill and payment **detail** `createdBy` / `approvedBy`
   still send the raw stored subject. A row stored under a login or e-mail subject (before ID-1) sends that text under an
   id word, while the **list** row now sends `null` under the same key name for the same document. S2 did not cause
   this, and D2 (lead-confirmed) keeps it. Two effects:
   - (a) a legacy e-mail subject can still leave on the detail. `billLoginOrJobSubjectsAreNeverSentAsIds` sets
     `approved_by = 'akhan.login'` and does not check the detail's `approvedBy` (`T/PayablesPeopleIdsTest.kt:105, 115`).
   - (b) the App must not compare list and detail values.

   Not a merge blocker. Recommend a `docs/backlog.md` row to move those two detail keys to the `personIdOf` rule in a
   later slice (an App `isMine` check first, per the lead's note on D2), and a line in the App-lane notes.
2. **INFO** `SubledgerWithdraw.kt:57`: the 403 `NOT_SUBMITTER` now carries the submitter's id. The refused caller is a
   member of the same company, already gets the name, and can read `submittedBy` on the list. Nothing new is disclosed.
3. **INFO** The stored `forUserId` is display only (check 2). Older `APPROVED` events have no key. The read overlay
   fills it for multi-step approvals, and the App must default it to null (report "For the App lane").
4. **INFO** As in S1: user ids are global IAM ids (cross-company correlation, not a capability; Define §4.1).

## Verdict

**MERGE.** Both S1 LOWs are CLOSED. S2 has no HIGH or MEDIUM. Finding 1 is an existing, lead-accepted state (D2). It
should get a backlog row, not a fix in this slice.
