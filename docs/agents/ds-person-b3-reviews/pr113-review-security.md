# PR #113 (NeoERP-BackEnd, ds/person-1-b3 → develop): whole-PR security review

Reviewer: Claude (security seat: money, rights, data exposure)
Reviewed: d67b41ec9a513c2b228d68864959f3bea85c7662
Range: origin/develop...origin/ds/person-1-b3 (206 files, 71 under `src/main`, all in accounts-service)
Mode: read only. No Gradle run, no checkout, no commit. Slice reviews were read only after this view was formed.

Paths below are relative to `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`. Line numbers are at the head commit.

## What I checked

1. **Conditions, guards, rights checks, company filters, SQL WHERE.** I grepped every `+`/`-` line under `src/main` for
   `==`, `!=`, `if`, `when`, `filter`, `WHERE`, `holds`, `require` and `check(`. No condition changed. Services only add map
   entries (for example `"byId"`, `"postedBy"`, `"updatedBy"`). Ports only gain defaulted fields
   (`WaitingJournal.createdBy`, `ConfirmedImportRef.confirmedBy`, `RecurringRun.resolvedBy`). The one field added without a
   default is `BankApprovalFacts.requestedBySubject`, and both builders pass it. Each of the four adapters adds one column
   to the SELECT and leaves WHERE alone:
   - `JournalImportJdbcAdapter` adds `confirmed_by`;
   - `PeriodControlJdbcAdapter` and `YearEndJdbcAdapter` add `j.created_by`;
   - `RecurringJournalJdbcAdapter` already reads `r.*` and only maps `resolved_by`.
   Run writes use `RecurringRunRecord`, which this PR does not touch.
2. **"Is it me" checks.** The checks still compare stored subjects:
   - `by.subject == caller.subject` replay checks in the posting and approval services;
   - `SubledgerWithdraw.kt:55` `mine(createdBy.subject, …, caller.subject)`;
   - `FiscalYearController.kt:84` `it.by == me`;
   - `PeriodDtos.kt:51` `e.actor == me`;
   - `YearEndDtos.kt:19,33` `it.by==me`;
   - `SupplierBankChangeService.kt:302-306` owner-own and `isCompanyOwner(scope, caller.subject)`.
   No check moved to ids, and a new id gives no new action.
3. **Raw subjects under id keys.** Every new or re-valued id key goes through
   `personIdOf` / `JournalActor.userId` (`domain/journal/Journal.kt:71-75`). That function returns a value only for a
   canonical lower-case UUID; it returns null for `system`, `module:*`, logins and e-mail addresses, and never the raw text.
   I grepped `delivery/` for `.subject` and for `…By`, `…Id` and `actorId` keys that skip `personIdOf`. The only hits are
   budgets' `bySubject` and `changedBySubject`, which are pre-existing and documented (INFO 2), and UUID-typed
   approval-limit ids. The approval-step ids (`decidedByUserId`, `forUserId`) are already UUID-typed. Stored event
   `details` that hold subjects are handled as follows:
   - journal POSTED and REVERSED: the timeline never passes those details on; only AUTO_REVERSAL_CANCELLED's are sent
     (`JournalDtos.kt` `timeline()`);
   - the AR write-off REVERSED event: mapped through `ReceivablesJson.kt:242` `eventDetails`;
   - all other hits are audit or domain-event payloads, not answers.
4. **Refusal `details`.** Every new id in a refusal belongs to a person whose name the same refusal already sends. The
   record behind each one is loaded through the caller's company scope. `OWN_BANK_CHANGE` (`SupplierBankChangeService.kt:310`,
   and the customer twin at `:218`) used to send the raw stored subject. It now sends `userId`, so a login or e-mail can no
   longer leak there. This PR tightens that refusal.
5. **Step-up (T3).** `AccountsStepUpFacts.kt:76` adds `requestedBy` to the shown summary only. `bankDigest` (`:81`)
   overrides `digestFacts` (default = summary, `shared/step-up/.../CriticalAction.kt:77`) and is unchanged, so what the
   challenge binds is identical. `docs/security/critical-actions.md` is updated to match.
6. **Persisted data.** The payee snapshots gain `bankDetailsChangedBy` / `bankDetailsApprovedBy`
   (`PaymentRules.kt:554`, `RefundRules.kt:243`). Values are already `personIdOf` output, and reads apply `personIdOf`
   again. The payee-changed checks compare named keys only (`RefundRules.kt:299-302`, `PaymentReadService.kt:302`), so old
   snapshots without the key do not trigger a false PAYEE_CHANGED. There is no migration, no schema change and no backfill.
7. **risk-paths, pins, baselines.** `scripts/risk-check.sh origin/develop..origin/ds/person-1-b3` answers **RISK**, and
   every one of the 71 `src/main` files is matched by a glob (`comm` against the changed list gives an empty result). The
   PR adds the rights objects `ReceivablesSupport.kt` (touched here), `PayablesSupport.kt`, `YearEndUseCases.kt` and
   `ReportExportService.kt`. None of the 182 `KNOWN_FILES` pins is in the diff. `scripts/` is unchanged. There are no
   migrations, `.sql` files or baselines in the diff.

## Findings

1. **INFO: wire value change on existing keys (D2′), not a security issue.**
   - Where: `SupplierJson.kt:72` and `CustomerBankController.kt` `bankChange.requestedBy` / `approvedBy`, which were names
     and are now ids (names moved to `…Name`); the `createdBy`, `approvedBy`, `actorId` and `subject` keys across
     journals, SIE, period, year-end, budgets and allocations, which can now be null.
   - Scenario: an App build that still reads the old value shows a UUID or nothing where a name was. This is display
     only; no rights decision reads these keys on the server.
   - Fix: none in the BackEnd. The App lane consumes the D2′ contract, as the define requires.
2. **INFO: budgets keep raw subjects under own-name keys (pre-existing, out of B3 by decision).**
   - Where: `BudgetJson.kt:63-67` `bySubject` and `changedBySubject`.
   - Scenario: a login or e-mail subject stored before ID-1 reaches same-company budget readers. That is unchanged by this
     PR and documented in `docs/api/accounts-budgets.md:37` and b3-s5-report §4.
   - Fix: the backlog row proposed in the S5 report (add `byId` / `changedById` by `personIdOf`) when the App needs it.

No HIGH, MEDIUM or LOW findings.

## Verdict

**MERGE.** No guard, company filter, SQL WHERE or "is it me" check changed. No id key can carry a login, e-mail,
`system`, `module:*` or cross-company value. Refusal details name only people the caller already sees. The step-up digest
is unchanged. risk-paths covers every changed source file, and no pin, baseline or migration is touched. This view agrees
with the S1–S5 security seats, which also found no HIGH or MEDIUM.

Brief: unclear or missing: none.
