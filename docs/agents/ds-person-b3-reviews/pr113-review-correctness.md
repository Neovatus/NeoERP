# PR #113 (BE, `ds/person-1-b3` → `develop`, head d67b41ec9): whole-PR correctness seat

Read only. Diff `origin/develop...origin/ds/person-1-b3` (206 files). App checked at `origin/develop` 072069064 (#207).
Abbreviations: `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`; `App/` =
`NeoERP-App/composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`. Line numbers are at the PR head.
I formed my view from the code first and read the slice reviews last. Then I checked that nothing they left open was lost.

**Counts: 0 HIGH, 0 MEDIUM, 1 LOW, 5 INFO. Verdict: MERGE.**

## What I checked

1. **Define rows (a1–a54, b1–b6): all built, with no unrecorded deviation.** Spot evidence:
   - **Journals.**
     - a1/a5: `JournalDtos.kt:156, 869`. a2: `:160`. a3: `:169`. a4: `:866`. a6: `:913`.
     - a7: `JournalReadService.kt:283`. a8: `:291`. a9: `JournalDtos.kt:563`. a10: `:845`. a11: `:890` (corrected after S4 to the uploader). a12: `JournalReadService.kt:316`.
     - a13: `JournalPostingService.kt:180`. a14: `JournalSupport.kt:42`. a15: `JournalApprovalSteps.kt:73`. a16: `ScheduledReversalController.kt:168`.
   - **Imports, recurring, periods, year-end.**
     - a17/a18: `JournalImportController.kt:201, 234`. a19: `RecurringDtos.kt:340`. a20: `:88`. a21: `RecurringSupport.kt:32`.
     - a22: `PeriodDtos.kt:90`. a23: `PeriodControlService.kt:265, 280`. a24: `A2CloseChecks.kt:45`, plus the year-end twin.
     - a25/a26: `YearEndDtos.kt:19`.
   - **Stored JSON.**
     - b1/b2: `PaymentRules.kt:554, 618`. b3/b4: `RefundRules.kt:243, 279`.
     - b5: `PaymentApprovalService.kt:364`, `RefundApprovalService.kt:307`. b6: `JournalImportValidator.kt:473`.
   - **a27–a54.** Each payables and receivables key named in the Define is present in the diff, and so is every refusal listed in a44 and a53.
   - **Recorded deviations.** The S2 and S3 rows are marked as delivered early. a11 is corrected. The `authorisedBy` NON_NULL exception is in Define §3.1 and `accounts-a1.md`. D2′ widened the scope; this is recorded in the Define D2′ "Built" note.
2. **Value rule.**
   - Every new or moved key goes through `personIdOf` (`acc/domain/journal/Journal.kt`) or `JournalActor.userId`.
   - Exception: the step-row keys `byId`, `actorId` and `forUserId`, which come from a `UUID` column through `toString()` and are canonical by construction.
   - **Delivery grep:** no `"<id key>" to ….subject` or `….by` without `personIdOf`/`userId` remains in `acc/delivery/`.
   - **Application grep:** the remaining raw `.subject` hits in `acc/application/service/` are all audit, domain-event or posting-hash payloads, which are records, not reads.
   - **Exceptions found:** three remain outside B3's scope. See LOW 1.
3. **Name and id from the same person.**
   - Every pair reads both values from one actor, row or step. Examples:
     - job post: `postedBy` is null exactly when `postedByName` is the job's name (`JournalDtos.kt:160, 869`);
     - source: the name and id come from the same evidence (`:845`);
     - `NOT_SUBMITTER`: `(submittedBy ?: createdBy)` is used for both (`SubledgerWithdraw.kt:57`);
     - `suspenseOverride`: the closer, as the KDoc says (`YearEnd.kt:17-21`).
   - One edge case is INFO 2.
4. **Contract examples: keys only.**
   - The fixture diff removes only three things:
     - `"actorId": "fixture-user"` → `null` (go-live, D2′: the intended value change);
     - two `cnicMasked` lines that moved position inside the supplier block (key order only);
     - trailing-comma rewrites where a key was appended.
   - No other value changed.
5. **Docs.**
   - Every amendment (A0, A1, A2, A3, A4, B, C, approval limits, H-SE, opening import, dimension rules, allocations, budgets) links the one rule at `accounts-c.md#person-ids`.
   - The `authorisedBy` exception reads the same in `accounts-a1.md` and `accounts-c.md`.
   - Small gaps: INFO 3 and INFO 4.
6. **Tests.** 51 new `@Test` methods. All declare `: Unit` except two block-body tests (INFO 1).
7. **App (read only, no `coerceInputValues` on `AccountsJson`).** Every key that can now be `null` is `String?` in the App DTO, or the App does not read it:
   - `App/data/remote/dto/AccountsA0Dtos.kt:102, 266, 339, 393, 400`; `AccountsA1Dtos.kt:121, 131, 346, 359, 365`; `AccountsA2Dtos.kt:432`; `AccountsA3Dtos.kt:204, 227, 233, 305`; `AccountsA4Dtos.kt:157`; `AccountsSieImportDtos.kt:72-89`; `DimensionDtos.kt:149, 152`; `OpeningImportDtos.kt:118, 141`;
   - the payables and receivables detail `createdBy`/`approvedBy`/`postedBy` (`PayablesDtos.kt:467, 472`; `PaymentDtos.kt:162, 166`; `ReceiptDtos.kt:160, 164`; `RefundDtos.kt:194`; `SalesDocumentDtos.kt:257, 262, 525`; `SupplierRefundDtos.kt:132`);
   - `allocations/data/AllocationsDtos.kt:46, 255`; `budgets/data/BudgetsDtos.kt:78`.
   - A regex sweep for non-null `String` person-id properties in `composeApp/src/commonMain` finds only `byUserId: String = ""` (`ItemApprovalDtos.kt:27`). The BE always fills it from a UUID column.
8. **Half-done across slices.** None found:
   - the S1 rename and the ids are both in;
   - the S2 leftovers (a9, `forUserId` on refunds) were closed in S3/S4;
   - the S3 leftovers (write-off `subject`, `OWN_BANK_CHANGE.requestedBy`) were closed in S4;
   - the S4 follow-ups (risk paths, a11, `authorisedBy`) were closed in S5;
   - the S5 fix round closed `withdrawnBy` and the budget docs.

## Findings

1. **LOW: three raw-subject id keys remain in Accounts reads, so the "every id key" claim is wider than what was built.**
   - **The keys.**
     - `ownerUserId` on the Owner's-own report: `acc/delivery/http/approvallimits/ApprovalLimitJson.kt:147`, filled from `CAST(... posted_by / approved_by / decided_by ... AS text)`, `acc/infrastructure/persistence/jdbc/OwnerSelfApprovalJdbcAdapter.kt:104` and the UNION arms below it.
     - Spreading `writers[].id`: `acc/delivery/http/spreading/SpreadingJsonMapper.kt:93`, `SpreadPersonJson(it.subject, …)`.
     - Spreading `change.proposedById`: `SpreadingJsonMapper.kt:269`, `w.submittedBy ?: ""`; `SpreadingChangeJson.kt:164` is a non-null `String`.
   - **Where it was missed.** Spreading is out of scope by Define §1 and D6 (D-99). `ownerUserId` is in no Define row and in no slice review. The S5 sweep text says it "finds only audit/event details…" (`docs/agents/ds-person-1/b3-s5-report.md:99`).
   - **Failure scenario.** A pre-ID-1 login subject (for example `acc-1`), or an e-mail-style subject, that approved its own journal is sent as `"ownerUserId": "acc-1"` under an id word. That is the leak D2′ was written to remove. A missing spreading proposer is sent as `""`, not `null`. The App reads both as Unknown (`App/data/remote/dto/ApprovalLimitsDtos.kt:215`, `SpreadingChangeDtos.kt:145` are `String?`), so nobody sees a false "(you)". No key name carries two rules, so `accounts-c.md:34` is literally true. The PR goal ("every person shown by an Accounts answer") is not.
   - **Fix (not blocking, a backlog / fix-lane row):**
     - route the three keys through `personIdOf`;
     - **change the App first:** `SpreadingNamedRefDto.id` is `String = ""` (`App/data/remote/dto/SpreadingDtos.kt:18`), and a `null` would fail the strict reader;
     - fold `SpreadingJsonMapper.personId` (`:235`) into `personIdOf`;
     - until then, add one line to the `accounts-c.md` D2′ paragraph naming these three as not yet on the rule.

2. **INFO: `FISCAL_YEAR_STATE.changedBy` picks the locker only if the lock has a stored name.**
   - Code: `YearEndService.kt:172`, `if (year.lock?.byName != null) year.lock.by else year.close?.by`. The name uses `lock?.byName ?: close?.byName`.
   - **Scenario.** A lock with a null stored name (a V98 nameless person) gives the closer's name and the closer's id. That pair is consistent, but `accounts-a3.md:42` says "the locker when locked".
   - **Where it was raised.** The S5 correctness review raised this (finding 7). It is still open.
   - **Fix.** Branch on `year.lock != null` for both the name and the id.

3. **INFO: budget `createdBySubject` / `updatedBySubject` keep raw subjects and are not listed as own-name keys.**
   - Code: `acc/delivery/http/budget/BudgetJson.kt:77, 232-233`.
   - The list of own-name keys kept on purpose (`docs/api/accounts-budgets.md:37`) names only `bySubject` and `changedBySubject`.
   - **Fix.** Add the two keys to that list, or to the proposed budget `byId` backlog line.

4. **INFO: `importedBy` names the uploader on the journal detail and the confirmer in `FILE_ALREADY_IMPORTED`.**
   - Code: `JournalDtos.kt:375`/`:890` versus `JournalImportValidator.kt:472-473`.
   - Each id matches the name beside it, and the two meanings predate B3. `accounts-a4.md` names the uploader only.
   - **Where it was raised.** S5 correctness review, finding 4. Still open.
   - **Fix.** One docs line in the A4 amendment.

5. **INFO: two new tests do not declare `: Unit`.**
   - Code: `services/accounts-service/src/test/kotlin/com/neovatus/accounts/domain/journal/PersonIdOfTest.kt:15, 23`.
   - They are block bodies, so they return `Unit` and run. Only the letter of the rule is missed.
   - **Fix.** Add `: Unit` for uniformity.

6. **INFO: people on the opening-items import are still shown without an id.**
   - The keys are `confirmedByName`, `withdrawnByName` and `startedByName` (`acc/delivery/http/openingimport/OpeningImportJson.kt:65-66, 121`), and the `APPROVAL_RUN_ACTIVE.startedByName` refusal.
   - These are outside the Define rows and are documented as name-only (`docs/api/accounts-opening-items-import.md` S5 amendment). Recorded so the App lane knows.

## Cross-check with the slice reviews (read last)

Items the slice reviews left open:
- `FISCAL_YEAR_STATE`: S5 finding 7 → INFO 2 here.
- `importedBy` two meanings: S5 finding 4 → INFO 4.
- Budget raw keys: S5 finding 3. Partly closed; the remainder is INFO 3.
- Spreading: out of scope under D-99 per the S5 review → part of LOW 1.

None of the slice reviews flagged `ownerUserId`. Every other open item was closed in a later slice (checked above).

## Verdict

**MERGE.** LOW 1 goes to a backlog or fix-lane row: App DTO first, then BE. The INFO items are docs or test-tidy lines.

Brief: unclear or missing — none.
