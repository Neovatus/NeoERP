# DS-PERSON-1 B3 App read lane, S4 (receivables documents) · correctness seat

Range: NeoERP-App `2fd0cb1f2..cf2b917e7` on `ds/person-1-b3-app-read`.
- Red: `c1e295bfc`. Green: `c80568d61`. Report: `cf2b917e7`.
- Read only: no Gradle run, no checkout. The working tree is at `cf2b917e7`.
- Every line number below was checked with grep.
- `A/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`.

## Rows 4.1–4.9

All new DTO fields are `String? = null`. Each id is paired with its own role's name key.

| Row | DTO (+id) | Mapper (checked) |
|---|---|---|
| 4.1 | `SalesDocumentListItemDto.createdBy`, `submittedBy`, `approvedBy` | `ReceivablesMapper.kt:105-107` `of(dto.xBy, dto.xByName)` |
| 4.2 | `ReceiptListItemDto.postedBy` | `ReceivablesMapper.kt:133` |
| 4.3 | `RefundListItemDto.approvedBy` | `RefundMapper.kt:38` |
| 4.4 | `SalesDocumentDetailDto.updatedBy`, `submittedBy` | `SalesDocumentMapper.kt:74-75` |
| 4.5 | `ReceiptDetailDto.submittedBy`, `approvedBy` (`ReceiptDtos.kt:171, 177`) | `ReceiptMapper.kt:67, 69` (`postedBy` at `:68` was already read) |
| 4.6 | `RefundDetailDto.submittedBy`, `approvedBy` | `RefundMapper.kt:116-117` |
| 4.7 | `ReceiptAllocationDto.createdBy`, `undoneBy` | `ReceiptMapper.kt:58` |
| 4.8 | `FiscalRegistrationDto.createdBy`, `updatedBy` | `SalesDocumentMapper.kt:121-122` (the changer is kept when it has an id, a name or `updatedAt`) |
| 4.9 | — (`postedBy` read since S3) | `ReceiptWording.kt` `ALREADY_POSTED` → `poster.text(viewer, …)`; `ReceivablesRefusals.of(…, viewer)` passes it through |

**Name-only people left in the receivables mappers: none.**
- `grep "of(null,"` finds no hits in `ReceivablesMapper`, `ReceiptMapper`, `RefundMapper` or `SalesDocumentMapper`.
- Every `ByName` field in `ReceivablesDtos`, `ReceiptDtos`, `RefundDtos` and `SalesDocumentDtos` that the App reads now has
  its id key beside it.
- Hits remain in other mappers. The journal, recurring, import, period and year-end ones (`JournalsMapper`,
  `RecurringMapper`, `JournalImportMapper`, `PeriodsMapper`, `AccountsSetupMapper:202`, `YearEndMapper:167`,
  `AccountsA2Transport:468, 478, 707, 717`) are S5/S6 rows. The rest (approval limits, spreading, dimension rules, reports,
  opening import) are outside this lane by the Define.

**Red tests.**
- `c1e295bfc` holds `B3ReadS4Test.kt` only.
- 15 tests decode JSON (the refreshed `receivables/copy/201-success.json`, `refunds/withdraw/200-success.json`, or DTO
  JSON) through the real mappers.
- On the old code each fails with "the reader's own id is Own expected:<Own> but was:<Unknown>". That is the right
  reason: the old mapper ignored the id key.
- `receiptAlreadyPostedSaysYouByIdOnly` is green-only, because the wording signature changed in green.
- All 16 `@Test` functions declare `: Unit` (`B3ReadS4Test.kt:60-204`).

## Required `viewerId` on the five view models

`PaymentEditorViewModel`, `ApAllocateViewModel`, `ReceiptEditorViewModel`, `AllocateViewModel` and
`ReceiptDetailViewModel` now take `viewerId: String?` with no default. These are all their creation sites in
`commonMain`:

| Host | Viewer | `remember` keys |
|---|---|---|
| `PaymentEditorScreen.kt:58-60` | `LocalNeoViewerUserId.current` | `…, kind, viewer` |
| `PaymentAllocate.kt:213-214` | same | `repository, companyId, source.id, viewer` |
| `ReceiptEditorScreen.kt` (`:60-61`) | same | `…, kind, viewer` |
| `AllocateSheet.kt:37-38` | same | `repository, companyId, source.id, viewer` |
| `ReceiptsHost.kt:124-127` | same | `p, viewer` |
| `ReceivablesHost.kt:271-272` | same (`receiptViewer`) | `p, receiptViewer` |
| `RefundsHost.kt:134-135` | same | `p, viewer` |

The viewer reaches every refusal call in those view models:
- `PaymentEditor.kt` `:315, 327, 713` through `PaymentContext(…, viewerId)`;
- `PaymentAllocate.kt:185`;
- `Allocate.kt`, `ReceiptEditor.kt` and the four `ReceiptDetailState.kt` calls through `viewer = viewerId`.

This closes S3 INFO-2: no `viewerId = null` is left in `commonMain`.

The `ReceiptRefusals.of` / `ReceivablesRefusals.of` defaults (`viewer: String? = null`) stay until the final sweep, as the
lead decided. A caller that leaves them out fails closed.

## Mocks (C14)

The records the mock writes now carry the persona id:
- `MockReceivablesRepository`: fiscal registration, submitters, receipt allocations and approver.
- `MockRefundBook`: the new `actorId` supplier (`:17`), used for its creator, submitter, approver and timeline (`:123-217`).

One gap is left: the list rows (LOW-1).

## Docs

- `building-blocks.md`: A2m-3 now says no receivables person is name-only. The B3 entry gains an S4 sentence listing the
  rows, the editors and the allocate sheets. This is accurate.
- `refunds-and-write-offs.md`: every receivables person, and the "already posted" and "only {name} can take it back"
  messages, say "(you)" by your user. This matches the code. No string, token or component was added.

## Findings

**LOW-1 · The mock list rows still strip the id, and a guard test pins it.**
- Where:
  - `A/data/mock/MockPayablesRepository.kt:46-47` `listed(p) = NeoPersonRef.of(null, p.name)`, used at `:467` and `:965`.
  - `A/data/mock/MockReceivablesRepository.kt:312-313`, used at `:502`.
  - `A/data/mock/MockRefundBook.kt:54`: the list approver is `of(null, it.name)`.
- Their KDoc still says "the server's lists send names only (a B3 gap)". Since S3/S4 that is false: the BE lists send
  `createdBy` / `submittedBy` / `approvedBy` / `postedBy`, and the App reads them.
- `ReceivablesPeopleA2m3GuardTest.kt:109-120` `theMocksInvoiceListRowsCarryNoPersonIds` and
  `PayablesPeopleA2m3LowsTest.kt:60` `theMocksListRowsCarryNoPersonIds` pin the old contract.
- Failure scenario: in the demo, bill, payment, invoice, receipt and refund list rows never say "(you)", while the same
  person on the detail page does. The guard tests would also fail anyone who fixes the mock.
- This is mock-only, with no effect on the live app.
- Fix:
  - Make `listed()` keep the id (`NeoPersonRef.of(p.userId, p.name)`), or drop it.
  - Use `of(it.userId, it.name)` in `MockRefundBook.kt:54`.
  - Turn the two guard tests into "list rows carry the persona id".
  - Fix the KDoc.

**INFO-1 · Stale "names only (B3)" messages in passing guard tests.**
- `ReceivablesPeopleA2m3GuardTest.kt:50, 57, 81` and `PayablesPeopleA2m2GuardTest.kt:102`.
- These still pass because their JSON leaves the id key out, so they now test the C5 "missing key keeps the name" case.
- Reword the messages when LOW-1 is fixed. No behaviour change.

## Verdict

**MERGE.**
- Rows 4.1–4.9 are built, with each id paired to its own name.
- The red tests fail for the right reason, and every `@Test` declares `: Unit`.
- All 7 hosts pass `LocalNeoViewerUserId` with the viewer as a `remember` key.
- No name-only person is left in the receivables mappers.
- The docs are accurate.
- LOW-1 is mock and test only: fix it in S5 or in the final sweep.
