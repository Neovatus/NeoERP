# DS-PERSON-1 B3 App read lane, S3 and the S1–S2 fix round · correctness seat

Range: NeoERP-App `cecafe7e7..2fd0cb1f2` on `ds/person-1-b3-app-read`.
- S3: red `64ce8786a`, green `78486522e`, report `5ed4332f7`.
- Fix round: `c30c1dcc3..35135951d`, plus the S2 report's "Fix round" section (`2fd0cb1f2`).

This was a read-only review: no Gradle run and no checkout; the working tree is at `2fd0cb1f2`. Every line number below was
checked with grep. `A/` stands for `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`.

## S3 against the Define

| Row | Built | Where |
|---|---|---|
| 3.1 bill list `createdBy`, `approvedBy` | yes | DTO `PayablesDtos.kt` `BillListItemDto`; `PayablesMapper` `of(dto.createdBy, …)`, `of(dto.approvedBy, …).named()` |
| 3.2 payment list `createdBy`, `submittedBy`, `approvedBy` | yes | `PaymentListItemDto`; `PayablesMapper.payment` |
| 3.3 bill detail `updatedBy`, `submittedBy` | yes | `BillDetailDto`; `PayablesMapper.toDomain(BillDetailDto)` (`.named()` / `.actedAt(submittedAt)`) |
| 3.4 payment detail `submittedBy` | yes | `PaymentDetailDto`; `PaymentMapper` |
| 3.5 supplier-refund detail `postedBy` | yes | `SupplierRefundDtos.kt:134-135`; `SupplierRefundMapper` `of(dto.postedBy, dto.postedByName).actedAt(dto.postedAt)` |
| 3.6 reversal `reversedBy` (shared DTO) | yes | `ReceiptDtos.kt:88-96` (`ReceiptReversalDto.reversedBy`); read in all four mappers: `PaymentMapper`, `SupplierRefundMapper`, `ReceiptMapper`, `RefundMapper` (`of(it.reversedBy, it.reversedByName)`) |
| 3.7 allocations `createdBy`, `undoneBy` | yes | `PaymentAllocationDto`, `DocumentAllocationDto` (bills and invoices); `PaymentMapper`, `PayablesMapper` (bill), `SalesDocumentMapper` (invoice): `of(it.createdBy, it.createdByName).named()`, `of(it.undoneBy, it.undoneByName).actedAt(it.undoneOn)` |
| 3.8 refusal people | yes | `AccountsA2Transport`: `poster = of(postedBy, postedByName)`, new `approver = of(approvedBy, approvedByName)`, `submitter = of(submittedBy, submittedByName)` (kept when it has an id or a name). `PaymentWording.kt:134-139` words them; `RefundWording` `NOT_SUBMITTER` uses `viewer`. |

Every new DTO field is `String? = null` (14 fields). Each id is paired with the same role's name key.

At BE `ed95c8013`, `ALREADY_APPROVED` is sent only from `PaymentApprovalService.kt:674-675` and
`ApDocumentApprovalService.kt:319-321`, with `approvedByName` / `approvedBy`. The App now reads exactly those keys.

No `viewerMatch` / `isViewer(` call was added. No string, token or component was added.

The red commit `64ce8786a` contains `B3ReadS3Test.kt` only. Its tests decode JSON through the real transport and mappers.
On the old code they fail because the id key is ignored, and the C10 test fails with "Unknown person already approved
it". All 26 `@Test` functions in `B3ReadS3Test` and all 4 in `B3ReadFixRoundTest` declare `: Unit`. The only `fun`s
without it are the nested helpers at `B3ReadS3Test.kt:292, 312`.

**C10 and the corrected older tests.** The corrections are right.
- `PaymentRefusalsAndDtoTest` and `PayablesPeopleA2m2Test.alreadyApprovedWithNoNameSaysUnknownPersonNotSomeone` built the
  domain `ReceiptErrorDetails(poster = …)` for an `ALREADY_APPROVED` error. That only worked because the old wording read
  the poster for both codes, which is the C10 bug itself.
- Both now set `approver = …` and keep the same expected sentences ("Ayesha Khan already approved it as PAY-2026-000040…",
  "Unknown person already approved it…"). Those sentences describe what the BE sends.
- The new red test `alreadyApprovedNamesTheStoredApproverNotUnknownPerson` proves the same thing from wire JSON with
  `approvedByName`.
- `alreadyPostedStillNamesThePoster` guards the other code.
- `ReceiptErrorDetails.approver` defaults to `of(null, null)` and the transport always sets it, so an
  `ALREADY_APPROVED` with neither key still reads "Unknown person": the act happened.

## Fix round: the S1–S2 findings

| Finding | Closed? | Evidence |
|---|---|---|
| LOW-1 rule-3 sidestep | yes | `A/presentation/AccountsStepUpWords.kt:77` `val requestedById = text("requestedBy") // person-ok: …`. The constant is gone. The `…ById` name keeps rule 3 watching any later text use of the variable. |
| LOW-2 untested sites | yes | `B3ReadFixRoundTest` (4 tests): the refund editor's pending-by line and recent-change hint, and the supplier history's asker and decider, each with own / another / `null` id. `historyLine` became `internal` (`SuppliersScreen.kt`). These tests are green-only, which is fine for tests added after the code. |
| LOW-3 building-blocks claim | yes | `docs/design/specs/building-blocks.md:1107`: "read with its id, but no screen shows it yet". |
| LOW-4 mock people (C14) | yes for payables | `MockPayablesRepository.kt` has 0 `of(null, actorName)` left. On the receivables side, bank, invoice allocation and receipt reversal now carry ids. The ones left (`MockReceivablesRepository.kt:279, 582, 782, 1034, 1193`: fiscal registration, invoice and receipt submitter/updater, receipt-allocation undoer) are S4 rows, and the report lists them as left. |
| INFO-1 hosts with no reader id | yes | `PayablesHost.kt:395`, `SupplierRefundsScreen.kt:170` and `ReceivablesHost.kt:286` now pass `LocalNeoViewerUserId.current` as `actorId`, keyed in `remember`. This is the same session `userId` the other hosts pass (`NeoSmartContentArea.kt:455`). See the note under INFO-1 below. |
| INFO-2 viewer defaults | yes | Required, with no default: `ApprovalStepsRules.refusal(…, viewerId)`, `RefundRefusals.of(…, viewer)`, `RefundEditorRules.view(…, viewer)`, `RefundEditorViewModel(viewerId)`, `SupplierBankViewModel(viewerId)` (both constructors) and `PaymentContext.viewerId` (`PaymentWording.kt:20`). |

**The 85 call sites: does any pass `null` while a reader id is at hand?** In `commonMain` the commit adds exactly two
explicit `null`s:
- `PaymentEditor.kt:713`
- `PaymentAllocate.kt:185`

The rest of the 85 lines are signature changes and tests.

The reader id is at hand one level up: `PaymentEditorScreen.kt:58-60` builds the view model inside a composable, where
`LocalNeoViewerUserId` is available. The allocate host is the same. So strictly, yes, a viewer could be plumbed there.

It makes no difference today. Those pages send only `createPayment` / `updatePayment` / `submitPayment` / `allocate`. The
only person-naming codes in `PaymentRefusals` are `ALREADY_APPROVED` (approve only: `PaymentApprovalService.kt:674`,
`ApDocumentApprovalService.kt:319`), `ALREADY_POSTED` (supplier-refund post: `SupplierRefundPostingService.kt:343`) and
`NOT_SUBMITTER` (withdraw/read: `PaymentReadService.kt:366`, `ApDocument*`). None of them comes back from those calls,
so no "(you)" can be missing. That is INFO-2 below.

Every other production caller passes the page's reader:
- `PaymentDetailState.kt:291, 373, 504, 548, 569` through `context()`, which carries `actorId`.
- `RefundDetail` / `RefundEditor` through `actorId` / `viewerId`.
- `refusal()` at its 5 callers.
- `SupplierBankViewModel` at its 2 callers.

## Builder's open items

1. **`PaymentRefusals.of` keeps a default `context = PaymentContext(viewerId = null)`** (`PaymentWording.kt:76, 83`).
   - The callers that use the default are `PaymentEditor.kt:315, 327` (load and open-items reads) and
     `SupplierStatement.kt:148, 163` (statement reads), plus tests.
   - None of these reaches a person-naming code. The default fails closed.
   - Making it required would touch about 45 lines and change nothing for the reader. Accept as is.
2. **The A2 defaults in `ApprovalStepsRules`** (`taken` `:349`, `payeeChanged` `:356`, `card`, `next`, `line`,
   `blockedLine`) are outside this lane.
   - The lane's own entry point, `refusal()`, now requires the viewer and passes it into `taken` / `payeeChanged`.
   - The only default-using caller left on a person path is `SpreadingDetailViewModel.kt:455`
     `taken(null as NeoPersonRef?, null, formats)`. It has no person, so the viewer is irrelevant.
   - Leave them to A2's owner. A backlog row is optional.
3. **The payment editor and allocate pages have no reader id.** This is correct for now (see above). If a later slice
   makes those pages show a person-naming refusal, they must plumb `LocalNeoViewerUserId` as `RefundPanelHost` does
   (`RefundEditorScreen.kt:53-54`).

## Findings

**INFO-1 · Fix round 2 also changes a decision on three routes.** `PayablesHost.kt:395`, `SupplierRefundsScreen.kt:170`
and `ReceivablesHost.kt:286` now give the payment and refund detail view model an `actorId`. Before, these routes had none.
- That id also feeds the D-48 "is it me" check after an unclear step Approve: `PaymentDetailState.kt:268-269`
  `stepMatch`, and the matching check in `RefundDetail`.
- Effect: these routes now show the success words, where before they showed the uncertain words.
- This matches `PaymentsHost.kt:125` and `ReceiptsHost.kt:184`, which already pass the same session user id. It is the
  intended behaviour, and the id fails closed on blank.
- No action, but the lead should know that the fix round touched a decision input on those routes, not only words.
  Worth one line in the lane-ready.

**INFO-2 · Two explicit `viewerId = null` calls where a reader id is one level up.** `PaymentEditor.kt:713` and
`PaymentAllocate.kt:185`. No person-naming refusal can come back from those calls today (see above). The builder records
this as open item 3. No action.

No HIGH, MEDIUM or LOW findings.

## Verdict

**MERGE.**
- All S3 Define rows are built. DTO fields are nullable with default `null`. Each id is paired with its own name.
- C10 is fixed from the wire keys the BE actually sends. The two corrected older test inputs were wrong, and the fix is
  right.
- Reversal and allocation people read their ids in every mapper.
- The S1–S2 LOW-1 to LOW-4 and INFO-1/INFO-2 are closed. The only open receivables mocks are S4 rows.
- No production call passes `null` where a person-naming refusal could need the reader.
