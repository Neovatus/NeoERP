# DS-PERSON-1 B3 S3 (receivables), D2′ and the flaky-fixture fix: correctness review

Seat: correctness. Range `86065b3aa..0a0fbfe21` on `origin/ds/person-1-b3` (NeoERP-BackEnd). I worked read-only: no
Gradle, no checkout, files read with `git show 0a0fbfe21:<path>`.

Sources:
- `b3-define.md`, including "Lead decision D2′" (commit 77248b6aa);
- `b3-s3-report.md`;
- my S2 review;
- the App at `origin/develop` **4fe4b6cec**, which is newer than the 8884982a8 the builder checked. The App lines below are at 4fe4b6cec.

Path shorthands:
- `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`
- `RP` = `services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/receivables/ReceivablesPeopleIdsTest.kt`
- `app/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/data/remote/dto/`

## 1. Status of my S2 findings

| S2 finding | Status | Evidence |
|---|---|---|
| 1: customer refunds had no test for the shared keys | **CLOSED** | `refundStepsAndStandInsCarryTheirIds` (`RP:374-411`) covers `APPROVAL_STEP_TAKEN.byId`, `APPROVED_STEP` and `APPROVED` `forUserId`, and the stored `forUserId` (checked in the DB). `refundBankRefusalsNameTheChangerById` (`RP:414-440`) covers `BANK_DETAILS_NOT_CONFIRMED.changedBy` and `PAYEE_CHANGED_DURING_APPROVAL.byId`. `refundPeopleCarryTheirIds` covers `NOT_SUBMITTER.submittedBy` and the timeline `actorId`. All of these go through `PersonIds.sent`. |
| 2: one key name with two value rules | **CLOSED** for payables and receivables | D2′ applied: bill, payment and supplier-refund detail (`BillJson.kt:140, 143`; `PaymentJson.kt:193, 196`; `SupplierRefundController.kt:326`). The bill, payment and supplier-refund login tests now walk the detail and assert `akhan.login` is absent. Journals, periods, year-end, import and recurring stay in S4/S5 by plan. The exceptions are findings 3 and 4. |
| 3: `ID_KEYS` held D2 keys | **CLOSED** | After D2′, `canonical()` walks lists and details in every login test with no exception (header at `T/payables/PersonIds.kt:14-18`). Exception: the write-off `subject` key is not in `ID_KEYS` (finding 3). |
| 4: "four lines" (INFO) | **CLOSED** | Corrected in the report. |
| 5: mark what S2 delivered in the Define | **CLOSED** | Define rows a15, a50 and a53 updated, and the §3.1 text rewritten (95b79edcd). |

## 2. Slice S3

**Rows.**
- a45: `ReceivablesJson.kt:106`
- a46: `ReceivablesJson.kt:218-221`
- a47: `ReceivablesJson.kt:188-189, 226`
- a48 and a49: `ReceiptJson.kt:38, 135-136, 144, 149-154, 157`
- a50: `RefundController.kt:292, 399, 403-407`
- b5 refunds: `RefundApprovalService.kt:307`
- a53:
  - `ArDocumentApprovalService.kt:336`
  - `ReceiptPostingService.kt:436, 449`
  - `RefundApprovalService.kt:241, 615, 624, 662`
  - `RefundStepApprovalService.kt:207`
  - `ReceivablesSupport.kt:131`
  - `ReceiptDraftService.kt:308`
  - `AllocationService.kt:211`
- a54: `FiscalRegistrationController.kt:108-109`

All are present with the §3.1 key names, as map entries, so null is always sent. The S2-delivered refund parts are not redone.

**Service files.** Every removed line in `application/service/**` comes back identical plus one appended `"<key>" to …` entry. The one line holding a condition, `if (itemApproval.stepsCount > 1) putAll(…)` at `RefundApprovalService.kt:307`, keeps that condition unchanged. No migration, baseline or KNOWN_FILES harness was touched.

**b5 refunds (stored `forUserId`).** The new value is written after the step row and used only by `timeline.append` (`:304-307`), the same as payments in S2. No check reads it.

**Examples.** All three are additive only (`updatedBy`, `submittedBy`, `approvedBy`, `actorId`). D2′ leaves the published `createdBy` values unchanged, because every published subject is already a UUID.

**Tests.**
- 11 tests in `RP`, all `: Unit`.
- I1: `canonical` runs on every answer.
- I2: company B has its own data, the read is 200, and B's list holds exactly its own rows.
- I3: a renamed person, and a nameless reverser.
- The write-off login test proves the stored record keeps `akhan.login` while the read sends `null` (`RP:166-181`).
- The red proof is 14 of 19 failing on a missing key or a raw subject. The guard-only parts are named in the report.

## 3. D2′ on the existing keys

**Keys moved to `personIdOf` (UUID or null), each verified in the diff:**
- sales document detail `createdBy`, `approvedBy` (`ReceivablesJson.kt:217, 220`);
- receipt detail `createdBy`, `postedBy` (`ReceiptJson.kt:150, 153`);
- refund detail `createdBy` (`RefundController.kt:404`);
- write-off `timeline[REVERSED].details.requestedBy` / `.approvedBy`, mapped at read time (`ReceivablesJson.kt:234-245`);
- bill detail `createdBy` / `approvedBy`, payment detail `createdBy` / `approvedBy`, and supplier-refund detail `createdBy`.

**What is left in payables and receivables.**
- A grep for `.subject` in `delivery/http/{payables,receivables,fiscal}` finds only:
  - `waitingFor = caller.subject` (a filter, not output);
  - the write-off `reverseRequestedBy` / `recoveryConfirmedBy` `{subject, name}` at `ReceivablesJson.kt:161, 164`. These were stopped on purpose; see finding 3.
- In service refusal details, the only raw subject under an id word is `OWN_BANK_CHANGE.requestedBy` (`CustomerBankChangeService.kt:220`, `SupplierBankChangeService.kt:310`; finding 4).
- The other `"requestedBy"/"approvedBy" to …subject` hits are domain-event or audit payloads, which are records, not reads (Define §3.4). Examples: `ArDocumentApprovalService.kt:514`, `WriteOffService.kt:186-191` (event plus audit), `OpeningItemImportService.kt:807` (audit).

**`canonical()`.** It holds for every key in `ID_KEYS`. The write-off `subject` key is outside `ID_KEYS`, and the login test does not set the `reverse_requested_by` or `recovery_confirmed_by` columns (`RP:167-171`). Its `absent(…)` check therefore cannot catch a raw `subject` there.

## 4. The builder's two calls

**(a) Leaving the write-off `subject` raw is right, for now.** App 4fe4b6cec still has
`data class WriteOffPersonDto(val subject: String, val name: String? = null)` (`app/SalesDocumentDtos.kt:524`). It is
non-null with no default, so a `null` would fail the whole sales-document read. This key needs the App change first,
then the BE change.

**(b) Mapping the `REVERSED` ids at read time is right.**
- Event rows are sealed and insert-only (Define §2.2). The same `details` map also feeds the audit record and the domain event (`WriteOffService.kt:186-191`), and those keep subjects by design (records, §3.4).
- So a read-time mapping is the only way to apply D2′ without rewriting a record. The test proves the stored record is untouched (`RP:178-181`).
- Side effect, harmless: `eventDetails` (`ReceivablesJson.kt:241-245`) maps `requestedBy` / `approvedBy` on **every** sales-document event kind. Today only the write-off `REVERSED` stores those keys (grep of receivables `timeline.append`). A future event storing a non-string under those words would read as `null`. See finding 6.

### App DTOs that break on a `null` person id (App `origin/develop` 4fe4b6cec)

`AccountsJson.instance` sets `ignoreUnknownKeys` and `encodeDefaults` but **not** `coerceInputValues`
(`…/accounts/data/remote/AccountsJson.kt:13-16`). So any **non-null `String` field, even one with a default `= ""`**,
fails on an explicit `null`. Only `AccountsJson.tolerant` and `AccountsJson.flow` turn `null` into the default.

| # | DTO field (file:line) | Reader | BE key, and the slice that would null it | Must change before |
|---|---|---|---|---|
| 1 | `WriteOffPersonDto.subject: String` (`app/SalesDocumentDtos.kt:524`) | instance | write-off `reverseRequestedBy` / `recoveryConfirmedBy.subject` (held back in S3) | the D2′ follow-up for this key |
| 2 | journal list `createdBy: String` (`app/AccountsA1Dtos.kt:120`) | instance | journal list `createdBy` (S4); `null` for a `system` or login subject | **S4** |
| 3 | journal detail `createdBy: String` (`app/AccountsA1Dtos.kt:344`) | instance | journal detail `createdBy` (S4) | **S4** |
| 4 | SIE import `createdBy: String = ""` (`app/AccountsSieImportDtos.kt:71`) | instance (`SieImportDtoTest.kt:44` reads it with `instance`) | SIE import `createdBy`, if D2′ reaches it. It is in no B3 row, but D2′ says "every existing id key" | **S5**, or wherever SIE import is moved |
| 5 | `RecurringContributorDto.subject: String = ""` (`app/AccountsA4Dtos.kt:156`) | tolerant, per `AccountsJson.kt:18-22` ("RecurringJournalsApi") | recurring contributors `subject` (S5) | **S5**, to be safe. `tolerant` coerces `null` to `""`, which reads as Unknown. Confirm the reader in S5, or make the field `String? = null`. |

Checked and **not** at risk:
- Period, year-end, journal-import and payables/receivables DTOs. No non-null field with a person-id name was found under `features/accounts/**` (grep `(closedById|lockedById|actorId|statusChangedBy|authorisedBy|cancelledBy|postedBy|confirmedBy|discardedBy|resolvedBy|updatedBy|approvedBy|requestedBy|submittedBy|createdBy)\s*:` without `String?`). Year-end `closedById` / `lockedById` and period `actorId` are all `String?`.
- The approval-limit and item-approval `userId` / `byUserId` / `awayUserId` / `standInUserId` `String = ""` fields (`app/ApprovalLimitsDtos.kt:85, 242, 244, 271, 276-277`; `app/ItemApprovalDtos.kt:27, 37, 41, 118`). They come from UUID columns, not subjects. B3 does not route them through `personIdOf`, and they are never null. Keep them out of D2′, or make them nullable first.
- Allocations and budgets `subject` fields are already `String?` (`AllocationsDtos.kt:46, 255`, `BudgetsDtos.kt:78`).

## 5. The fixture fix (766179509)

- **Safe under parallel tests.** The counter is one `AtomicLong` per test JVM (`support/DimensionFixtures.kt:84`), so it is safe across threads within a JVM. Accounts runs 3 forks (`services/accounts-service/build.gradle.kts:128`). Each fork restarts the counter, but the unique key is `(company_id, code)`, and every caller passes a company made inside its own test (`PostingHarness.company()`, random id). Two JVMs never write to the same company. No test writes a literal `V` plus 6 hex digits (grep `"V[0-9A-F]{6}"`: none).
- **Same shape.** `"V%06X"` is `V` plus 6 upper-case hex digits, the same as before. The two example normalisers (`\bV[0-9A-F]{6}\b`) still match. The shape would change only after 16.7 million values in one JVM.
- Codes now sort in creation order. The builder grepped about 50 callers for an order-by-code assumption, and the whole run is green.

## Findings

1. **INFO**: S3 rows, D2′ for payables and receivables, and b5 refunds are complete and correct. Service lines only append entries, the examples are additive, and every S2 finding is CLOSED.
2. **INFO, for the App lane (blocking for S4/S5)**: the App must make the DTO fields in the §4 table nullable (`String? = null`) before the BE sends `null` under the matching key. Rows 2 and 3 (journal `createdBy`) must change before S4 merges. Rows 4 and 5 before S5. Row 1 before the write-off `subject` moves. The builder's note covered rows 1–3. Rows 4 (SIE import, strict reader) and 5 are new here.
3. **LOW**: the write-off `writeOff.reverseRequestedBy.subject` / `recoveryConfirmedBy.subject` (`ReceivablesJson.kt:161, 164`) still sends the raw stored subject. This is the one D2′ exception left in payables and receivables. `subject` is not in `PersonIds.ID_KEYS`, and no test sets those columns to a login, so no check would catch a login leaking there. Two follow-ups:
   - open a backlog row: App first (row 1), then the BE (`personIdOf`), then add `subject` to that test's walk;
   - meanwhile, add one assertion that names the exception, so it is visible in the test.
4. **LOW**: `OWN_BANK_CHANGE.details.requestedBy` (`CustomerBankChangeService.kt:220`, `SupplierBankChangeService.kt:310`) still sends `request.requestedBy.subject`.
   - The builder is right that it equals the caller's own token subject, so today the value is the same.
   - But Principle 11 and D2′ ask for one helper at every id key. `.userId` is a one-word change with no behaviour difference.
   - It can be done without a red test, as a consistency edit, or left with a code comment. Not blocking.
5. **INFO**: The builder checked the App at 8884982a8. The App is now at 4fe4b6cec, and I re-checked there: `WriteOffPersonDto` and the journal `createdBy` fields are unchanged.
6. **INFO**: `eventDetails` (`ReceivablesJson.kt:241-245`) rewrites `requestedBy` / `approvedBy` on every sales-document event kind, not only `REVERSED`. Today only `REVERSED` stores them. Limiting it to `e.kind == "REVERSED"`, or documenting the rule "an id word in stored event details is always a subject", would stop a future event's non-string value turning into `null` without anyone noticing.

No HIGH or MEDIUM findings.

## Verdict

**MERGE**. Findings 3 and 4 go to a follow-up row. Finding 2 is a precondition the lead must set for the App lane before S4 and S5.

Brief: unclear or missing — none.
