# DS-PERSON-1 B3 S4 (journals), D2′ journal keys and S3 follow-ups: security review

Seat: security (bank-detail fraud, separation of duties, tenant isolation, personal data). Read-only, no Gradle.
Range `0a0fbfe21..3f4b2907f` on `origin/ds/person-1-b3`: `52e66fc67` (red), `3f13ab528` (risk paths), `e35a36077`
(green), `3656fda9e` (docs), `c3a198fd1` (spreading examples), `3f4b2907f` (report `docs/agents/ds-person-1/b3-s4-report.md`).
`acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`; `TJ/` =
`services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/journal/`. Lines at 3f4b2907f.

## Method

The whole main diff plus `docs/risk-paths.txt` (577 lines) read line by line. Every removed line under
`application/service/**` listed (`git diff … -- 'services/**/application/service/**' | grep '^-'`: 10 lines, each
re-added with appended entries or the `.subject` → `.userId` value). Remaining `.subject` outputs in journal, reversal,
receivables and payables delivery grepped. The machine evidence source (`MachinePostingDtos.kt:146, 185`) traced.
Every `class *Caller` in `acc/` listed against `docs/risk-paths.txt`. App #207 checked on NeoERP-App `origin/develop`
(merge `072069064`): `WriteOffPersonDto(val subject: String? = null, …)` (`SalesDocumentDtos.kt:525`) and
`JournalRowDto.createdBy: String? = null` (`AccountsA1Dtos.kt:121`). `TJ/JournalPeopleIdsTest.kt` read for isolation,
login and producer-subject cases.

## Checks

1. **No condition or rights check changed.** The 10 removed service lines are all refusal or view maps / constructors that
   return with one more entry: `JournalApprovalSteps.kt:73` (`byId`), `JournalPostingService.kt:180` (`postedBy`),
   `JournalReadService.kt:136, 263, 395` (import `importedBy`, `forUserId`, `JournalRejection.byId`), `JournalSupport.kt:42`
   (`updatedBy`), `PostingEngine.kt:1335, 1510` (`reversedBy`, `postedBy`), and the two `OWN_BANK_CHANGE` maps
   (`SupplierBankChangeService.kt:310`, `CustomerBankChangeService.kt:220`: `.subject` → `.userId`). The added lines are
   map entries, nullable data-class fields with `= null` defaults (`JournalModels.kt:312-314, 369-370, 412-413`), imports, and
   `AutoReversalCancelService.kt:104` (`cancelledBy` in a refusal map). The guards before each throw are untouched,
   including `n != approval.currentStep`, the version test, `requestedBy.subject == caller.subject` for `OWN_BANK_CHANGE` and the replay tests. The domain
   `JournalActor.subject` stays what the two-person, `mine` and `youCreated` logic reads. Only DTO outputs changed.
   `OWN_BANK_CHANGE.requestedBy` is thrown only when the requester is the caller, so it echoes the caller's own id. Its value
   is the same UUID as before and nothing leaks.
2. **No raw login, e-mail or `system` where `personIdOf` applies.**
   - Journal list and detail `createdBy` (`JournalDtos.kt:152, 862`), `postedBy` (`:160, 872`: null for a job post,
     where name and `postedBySource` name the job), `authorisedBy` (`:183, 896` `personIdOf`), `updatedBy`/`submittedBy`,
     timeline `actorId` (`:913, 920`), `lastRejection.byId` (`:169`), source `requestedBy`/`approvedBy` (`:845, 847`),
     import `importedBy`, auto-reversal and scheduled-reversal `authorisedBy`/`cancelledBy`
     (`ScheduledReversalController.kt:169, 174`).
   - Write-off undo `subject` (`ReceivablesJson.kt:161, 164`) now `userId`. This closes my S3 finding 1, and the App DTO is nullable on develop.
   - Grep: no `.subject` output remains in `acc/delivery/http/{journal,reversal,receivables,payables}/**` apart from
     comparisons (`JournalDtos.kt:442, 916`, `== SYSTEM_ACTOR`).
   - Tests: login, e-mail and `system` stored on journals, events and scheduled reversals read null and the texts are absent
     (`TJ/JournalPeopleIdsTest.kt:103-132, 254-274`). The producer subject `kc-222` never leaves (`:138-156`).
3. **`eventDetails` now maps only `REVERSED`** (`ReceivablesJson.kt:242-250`). Any other kind is sent as stored, so the
   S3 INFO 3 concern is closed. No other sales-document event stores a subject under `requestedBy`/`approvedBy`. The only
   writer of those keys into `ar_document_events` is `WriteOffService.kt:186-188` (S3 grep, unchanged here). So the
   filter leaks nothing: an invoice or credit-note event of kind `REVERSED` without those keys passes through unchanged.
4. **Risk paths** (`docs/risk-paths.txt:53-55`, own commit `3f13ab528`). The two lines are exact repo-relative paths of the
   files that hold `ReceivablesCaller` (`acc/application/service/receivables/ReceivablesSupport.kt:20`) and its alias
   (`acc/application/service/payables/PayablesSupport.kt:10`). Literal paths with no wildcards are valid globs under the
   header rules (`:4-7`). Correct and complete for the AP/AR rights object that S3 LOW 2 named. Wider sweep: see finding 1.
5. **Spreading `forUserId` through the shared `ApprovalDto`** (`JournalDtos.kt:563`, examples `c3a198fd1`). The block
   already sends `byUserId` (the decider's UUID) and `forName` (the absent person's stored name) to the same readers,
   behind the same spreading read rights. `forUserId` is the stored `item_approval_steps.for_user_id` of the same step,
   a UUID of a company member the reader already sees by name. It is display only and no decision reads the DTO. It
   discloses nothing new. All spreading examples carry `null` (no stand-in decision in any).
6. **Machine source ids** (`JournalDtos.kt:845, 847`). The producer supplies `requestedBy`/`approvedBy` in the internal
   posting request (`MachinePostingDtos.kt:146, 185`), and `personIdOf` passes only canonical UUIDs (`kc-222` → null,
   tested). See finding 2.
7. **Tenant isolation.** There is no new endpoint, parameter or lookup by id. The import link uses the existing
   tenant-scoped `journalImports.find(scope, …)` (`JournalReadService.kt:135`), and only a new field of the same row is read.
   Company B gets 404 on A's journal, and B's list holds none of A's journal or people ids (`TJ/JournalPeopleIdsTest.kt:92-99`).
8. **Stored names.** Names are unchanged snapshots, and renames keep the stored name beside the id (`TJ/JournalPeopleIdsTest.kt:302`
   `rename`). No name lookup is added.

## Findings

1. **LOW** (an existing gap; the risk-path sweep is wider than S3 LOW 2) other rights objects in Accounts are not risk
   paths. `YearEndCaller` (`acc/application/port/inbound/yearend/YearEndUseCases.kt:8`: `permissions`, `platform`,
   `companyOwner`) and the dimension callers `CostCentreCaller` (`acc/application/service/dimension/CostCentreBranchDefaults.kt:61`)
   and `RulePageCaller` (`…/dimension/rules/AccountRulesPageReader.kt:51`) match no line. `ExportCaller`
   (`…/report/export/ReportExportService.kt:25`) is not covered either (only `job/ExportJobWorker.kt` and
   `FileJobExporter.kt` are, `:318-319`). `JournalCaller`, `PeriodCaller` and `LimitsCaller` are covered by their folder
   globs (`:12, 70, 78`). Not S4's code, and not a blocker. Recommend one lead commit adding at least `YearEndUseCases.kt`
   (it carries `platform` / `companyOwner`, which feed year-end rights) and `ReportExportService.kt`.
2. **INFO** The machine source `requestedBy`/`approvedBy` ids are asserted by the producer, as the names were before. A
   trusted internal producer (service token, its own company scope) could in principle send any UUID, and the App would
   then show "(you)" for that viewer. The id carries no rights and no decision reads it. The trust is the same as for the
   stored name, so nothing new opens. Noted for the producer-contract docs.
3. **INFO** The job post `postedBy: null` (`JournalDtos.kt:160, 872`) and the stored `system` are kept apart. The test asserts
   `system` never appears under `postedBy` (`TJ/JournalPeopleIdsTest.kt:250`).

## S3 findings (my seat)

| S3 finding | Status |
|---|---|
| 1. write-off `subject` raw | **CLOSED** (`ReceivablesJson.kt:161, 164`; App #207 merged) |
| 2. `ReceivablesSupport.kt` / `PayablesSupport.kt` not risk paths | **CLOSED** (`docs/risk-paths.txt:53-55`) |
| 3. `eventDetails` maps every event | **CLOSED** (`ReceivablesJson.kt:247`, kind filter) |
| 4. `OWN_BANK_CHANGE.requestedBy` raw | **CLOSED** (`.userId`; same value, self-echo) |

## Verdict

**MERGE.** S4 has no HIGH or MEDIUM. All four of my S3 items are closed. Finding 1 is an existing risk-path gap outside
the slice and goes to the lead.
