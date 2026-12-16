# DS-PERSON-1 B3 S3 (receivables) and D2′: security review

Seat: security (bank-detail fraud, separation of duties, tenant isolation, personal data). Read-only, no Gradle.
Range `86065b3aa..0a0fbfe21` on `origin/ds/person-1-b3`: `77248b6aa` (Define D2′), `766179509` (fixture flake fix,
tests only), `3c3f2a2f0` (red), `c5c96f427` (green), `95b79edcd` (docs), `0a0fbfe21` (report
`docs/agents/ds-person-1/b3-s3-report.md`). `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`;
`TR/` = `services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/receivables/`; `T/` = the same
folder under `.../http/payables/`. Lines at 0a0fbfe21.

## Method

The whole main diff (17 files, 415 lines) read line by line, each id compared with the name beside it. Remaining
`"<x>By" to … .subject` sites in AR/AP/sub-ledger/fiscal grepped. Every `"requestedBy"`/`"approvedBy"` writer in
`receivables/**` grepped, to see what the read-time `eventDetails` mapping can touch. The write-off source
(`WriteOffService.kt:130-187`) and the D2′ decision (`b3-define.md:378-395`) read. The login, isolation and stand-in
tests in `TR/ReceivablesPeopleIdsTest.kt` and `PayablesPeopleIdsTest.kt` read. `docs/risk-paths.txt` checked against
every changed path.

## Part 1: S2 finding 1 (raw subject under detail id words): **CLOSED**

D2′ moves the detail keys to `userId`: bill `createdBy`/`approvedBy` (`acc/delivery/http/payables/bill/BillJson.kt:140,
143`), payment `createdBy`/`approvedBy` (`PaymentJson.kt:193, 196`), supplier refund `createdBy`
(`SupplierRefundController.kt:326`). The receivables details move too (`ReceivablesJson.kt:217, 220`, `ReceiptJson.kt:150,
153`, `RefundController.kt:409`). After S3, no AR/AP/fiscal **read** sends a raw subject under an id word except the
write-off `{subject, name}` pair (finding 1). `billLoginOrJobSubjectsAreNeverSentAsIds` now asserts that detail
`createdBy`/`approvedBy` are null and that `akhan.login` never appears (`T/PayablesPeopleIdsTest.kt:105-117`).

## Part 2: S3 checks

1. **Who did what.** Each new or moved id comes from the same object as its name:
   - sales document list `ReceivablesJson.kt:106` (`createdBy`, `submittedBy`, `posting.approvedBy`); detail `:217-220`;
     allocations `:189-190`; timeline `:224` (`e.actor`);
   - receipt list `ReceiptJson.kt:38`; allocations `:135-136`; reversal `:144` (`it.by`); detail `:150-154` (incl.
     `approvedBy` from `r.approvedBy`);
   - refund list `RefundController.kt:292`; reversal `:399`; detail `:409-412`;
   - fiscal registration `FiscalRegistrationController.kt:109-110` (`createdBy`, `updatedBy`);
   - refusals: `VERSION_CONFLICT` (`ReceivablesSupport.kt:132`, `ReceiptDraftService.kt:308`,
     `RefundApprovalService.kt:662`, all `updatedBy`); `ALREADY_APPROVED` (`ArDocumentApprovalService.kt:336`,
     `RefundApprovalService.kt:615`); `ALREADY_POSTED`/`ALREADY_REVERSED` (`ReceiptPostingService.kt:436, 449`,
     `RefundApprovalService.kt:624`); `BANK_DETAILS_NOT_CONFIRMED` (`RefundApprovalService.kt:241`,
     `RefundStepApprovalService.kt:207`, `changed.changedBy`); `ALLOCATION_UNDONE` (`AllocationService.kt:211`);
   - refund stored `forUserId` (`RefundApprovalService.kt:307`) from `lastStep`, the same step as `forName`.

   No swap.
2. **Refund stored `forUserId`.** The same pattern as the S2 payment review: the server builds it from the step row
   recorded in the same transaction, and no request field feeds it. Two-person, stand-in, owner-self and limit checks
   read `item_approval_steps.for_user_id` (`ItemApprovals.kt:81, 91`) and the policy verdict, never event `details`. It is
   display only. A wrong value could mislabel an old timeline entry but cannot change a decision.
3. **Write-off undo asker / confirmer `subject` left raw** (`ReceivablesJson.kt:161, 164`). They are written only as
   `caller.actor` on the user paths `reverse-request` (`WriteOffService.kt:135`) and `reverse` (`:184`). No job, import
   or machine producer writes them. Platform (staff) writes are refused in Accounts (Define §4.3). The token subject has
   been the IAM user UUID since ID-1, so every row written today holds a UUID, and the value equals what `personIdOf`
   would send. A non-UUID value exists only in rows written before ID-1, which means local dev data: no pilot and no
   deployed customer data (memory: no pilot decided). In such a row it shows the old login to a reader of the same
   company, who already sees the person's name. Nothing crosses a tenant boundary. The stop is reasoned (the App
   DTO `WriteOffPersonDto.subject: String` is non-null, and a null would break the whole sales-document read) and recorded
   in the report §2/§3. See finding 1.
4. **Write-off `REVERSED` ids computed at read time** (`ReceivablesJson.kt:236-246` `eventDetails`). The stored event, the
   audit record and the `WRITE_OFF_REVERSED` domain event keep the subjects (`WriteOffService.kt:186-190`). The test
   proves the stored row is unchanged after a read (`TR/ReceivablesPeopleIdsTest.kt:178-181`). The mapping is a pure
   projection: `personIdOf` of the stored text, so it cannot invent an id. It is not written back and no decision reads
   it. The undo's two-person check uses `reverseRequestedBy` on the document row (`WriteOffService.kt:151, 158`), not
   the event. The mapping applies to every AR document event that carries `requestedBy`/`approvedBy`. Today only the
   write-off `REVERSED` event stores those keys in a document timeline (grep of `receivables/**`: the other hits are
   bank-change domain events and refusals, not `ar_document_events`). No integrity concern; see finding 3.
5. **Service diff adds entries only.** Every changed service line is an existing refusal or timeline map with one
   appended `"<key>" to …` (`ReceivablesSupport.kt:132`, `AllocationService.kt:211`, `ArDocumentApprovalService.kt:336`,
   `ReceiptDraftService.kt:308`, `ReceiptPostingService.kt:436, 449`, `RefundApprovalService.kt:241, 307, 615, 624, 662`,
   `RefundStepApprovalService.kt:207`) plus imports. Every condition, `if (by.subject == caller.subject)` replay test,
   `mine`, PAY-6 and payee-frozen check is untouched.
6. **Tenant isolation.** There is no new endpoint, parameter or lookup by id. Company B, with its own data, gets 404 on A's
   sales invoice, receipt and refund, and B's list is exactly B's row without A's document or people ids
   (`TR/ReceivablesPeopleIdsTest.kt:94-101, 251-257, 337-343`). B's fiscal registrations list only B's row (`:472-474`).
7. **Personal data and stored names.** Every key goes through `personIdOf` (UUID or null). Login and `system` subjects read
   null and the raw text never leaves, for sales documents, write-offs (incl. `REVERSED` details), receipts, refunds and
   the D2′ payables details (the `*LoginOrJobSubjectsAreNeverSentAsIds` tests, e.g. `TR/ReceivablesPeopleIdsTest.kt:158-182`).
   Names stay stored snapshots, and no name lookup is added.
8. **Pins / risk paths.** All changed files but one are already risk paths (`docs/risk-paths.txt:31, 38, 46-48`, `payables/*`
   rows, delivery glob). The exception is `acc/application/service/receivables/ReceivablesSupport.kt` (finding 2).

## Findings

1. **LOW** `acc/delivery/http/receivables/ReceivablesJson.kt:161, 164`: the write-off `reverseRequestedBy.subject` /
   `recoveryConfirmedBy.subject` still send the raw stored subject under an id-like key. It is the last such read in
   AR/AP after S3. The risk today is nil in practice: since ID-1 every writer is a user token, so the value is a UUID
   equal to `personIdOf`, and non-UUID values exist only in pre-ID-1 local data inside one company. The stop is correct,
   because changing it before the App DTO is nullable would break the sales-document read. Need: an App-lane row (make
   `WriteOffPersonDto.subject` `String? = null`), then a BE follow-up to `personIdOf` with a login red test. Track it as
   a backlog / open-work row so D2′ ("one value rule") is not reported done while this pair is open.
2. **LOW** (an existing gap, surfaced by this slice) `acc/application/service/receivables/ReceivablesSupport.kt` is not a
   risk path, yet it defines `ReceivablesCaller` (`:20-46`: `holds`, `require`, `requireUserId`). Through
   `typealias PayablesCaller = ReceivablesCaller` (`acc/application/service/payables/PayablesSupport.kt:10`) it is the
   rights object for every AP and AR write. It also holds `ReceivablesAudit` (`:91`). The S3 change to it is one
   additive map entry (`:132`), harmless. A future edit to `holds`/`require` would not, by itself, mark a change RISK. Fix (lead, risk-paths
   owner): add `…/application/service/receivables/ReceivablesSupport.kt` and `…/application/service/payables/PayablesSupport.kt`
   to `docs/risk-paths.txt`, in the same BE commit that re-pins anything the scope check needs. Not a merge blocker for S3:
   this range is RISK through its other paths anyway.
3. **INFO** `ReceivablesJson.kt:236-246`: `eventDetails` maps `requestedBy`/`approvedBy` on **every** AR document event. That
   is correct today, since only the write-off `REVERSED` event stores those keys. If a later event stores a non-person
   value under either key, it would read null. A one-line KDoc or a kind filter (`REVERSED`) would make the intent
   explicit. Optional.
4. **INFO** `OWN_BANK_CHANGE.requestedBy` (`CustomerBankChangeService.kt:220`, `SupplierBankChangeService.kt:310`) stays
   raw. It is thrown only when `requestedBy.subject == caller.subject`, i.e. it echoes the caller's own token subject.
   Nothing leaks. Agreed with the report's choice.
5. **INFO** Domain-event and audit payloads keep subjects (`ArDocumentApprovalService.kt:514`, `WriteOffService.kt:186-190`,
   `PaymentApprovalService.kt:743`, bank-change events). These are records, not reads (Define §3.4). Unchanged.

## Verdict

**MERGE.** S2 finding 1 is CLOSED. S3 has no HIGH or MEDIUM. Finding 1 is a correctly reasoned stop that needs an
App-first follow-up row. Finding 2 is an existing risk-path gap for the lead to pin; it does not block this slice.
