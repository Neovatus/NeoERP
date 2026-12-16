# DS-PERSON-1 B3 S5 (import, recurring, periods, year-end, extra D2′ keys): security review

Seat: security (bank-detail fraud, separation of duties, tenant isolation, personal data). Read-only, no Gradle.
Range `3f4b2907f..bca9a1b07` on `origin/ds/person-1-b3`: `7482015d1` (risk paths), `1fb510c12` (Define), `785d258d5`,
`f70074858`, `2d86e3983` (red), `755ec69e9` (green), `269769453` (docs), `bca9a1b07` (report
`docs/agents/ds-person-1/b3-s5-report.md`). `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`.
Lines at bca9a1b07.

## Method

Read the whole main diff plus `docs/risk-paths.txt` (833 lines, 29 files). Listed every removed line under
`application/**`, `infrastructure/**` and `domain/**`. Grepped `.actorId` and the changed DTOs for any use outside
serialisation. Traced the override and close actors (`YearEndService.kt:71-72`, `domain/calendar/YearEnd.kt:15-16`). Traced
`CostCentreCaller` / `RulePageCaller` to every caller, and the budget module subject (`BudgetInputs.kt:72-73`). Read the
four new `*PeopleIdsTest` classes for login, `system` and isolation cases.

## Checks

1. **No condition or rights check changed.**
   - **Services:** map entries only: `JournalImportService.kt:219`, `JournalImportValidator.kt:473`,
     `PeriodControlService.kt:265, 280`, `A2CloseChecks.kt:45`, `RecurringSupport.kt:32, 46`, `YearEndService.kt:146, 172`. `SetupReadService.kt:171` changes only the value of the display field `actorId` (`personIdOf`).
   - **Ports and domain:** nullable fields with `= null` defaults (`PeriodControlRepository.kt:55-56`,
     `JournalImportRepositories.kt:116-117`, `RecurringJournal.kt:150-151`), plus `GoLiveView.actorId` widened to
     `String?` (`SetupModels.kt:84`).
   - **Adapters:** each reads one more column in the same SELECT, under the same `company_id` filter
     (`JournalImportJdbcAdapter.kt:121, 126`, `PeriodControlJdbcAdapter.kt:162, 186`, `RecurringJournalJdbcAdapter.kt:848`,
     `YearEndJdbcAdapter.kt:65-66`).
   - **"Is it me" comparisons:** they all still compare the stored subject, never the new id: `byYou = g.by == viewer` (`SetupReadService.kt:177`),
     `it.by == me` (`FiscalYearController.kt:84`, `YearEndDtos.kt:740, 749`), `e.actor == me` (`PeriodDtos.kt:51`),
     `confirmedByYou = i.confirmedBy == me` (`SieImportDtos.kt:703`).
   - **Rights objects:** none touched (`YearEndRights.owner/code`, `YearEndService.kt:169-170`, unchanged). No main code
     reads the new DTO values (`.actorId` grep: only `scope.actorId` rights and audit uses, unchanged).
2. **No raw login, e-mail or `system` under an id key.** Every new or changed id goes through `personIdOf` or `.userId`.
   - **`suspenseOverride.byId`** (`YearEndDtos.kt:740`) is `personIdOf(year.close?.by)`. That is the right person: the
     override is written only in the close call, with `byName = actorName` (`YearEndService.kt:71`), and that same call
     stores `close.by = caller.subject` (`:72`). The adapter rebuilds the override from `closed_by_name`
     (`FiscalCalendarJdbcAdapter.kt:150`), so name and id belong to the closer.
   - **`FISCAL_YEAR_STATE.changedBy`** (`YearEndService.kt:172`) takes the lock's subject when `lock.byName != null`,
     else the close's, which is the same branch as `changedByName` (`lock?.byName ?: close?.byName`). The pair always names one
     person.
   - **Recurring:** `RECURRING_STATE.changedBy` and `VERSION_CONFLICT.current.updatedBy` (`RecurringSupport.kt:32, 46`) use `.userId`.
   - **Periods:** `PERIOD_STATE` / version details (`PeriodControlService.kt:265, 280`) use `personIdOf(statusChangedBy)`.
   - **Other keys:** waiting journals (`A2CloseChecks.kt:45`, `YearEndService.kt:146`), import queue, warning, list and detail
     (`JournalImportController.kt:200-204, 231-239`), SIE (`SieImportDtos.kt:696-715`), opening import `createdBy`
     (`OpeningImportJson.kt:64, 82`), calendar (`FiscalYearController.kt:81-84, 100`), role mapping, chart, range rule,
     budget and allocation `subject` all use `personIdOf`.
   - **Tests:** `akhan.login`, `ann@example.com`, `acc-anna` and `"system"` are absent (e.g.
     `RecurringPeopleIdsTest.kt:91-92`, `SieImportPeopleIdsTest.kt:92-94`, `JournalImportPeopleIdsTest.kt:83-84`).
3. **S4 LOW: `CostCentreCaller` and `RulePageCaller` left out.** **Agreed.**
   - `CostCentreCaller` (`acc/application/service/dimension/CostCentreBranchDefaults.kt:61-66`) is built only by GET
     reads (`CostCentreController.kt:100-118` `deactivate-check`, `BranchDefaultsFlowController.kt:25` via
     `BranchDefaultsOpenFlow.kt:17`). Its flags only choose hint words (`PLATFORM_READ_ONLY`, `NO_RIGHT`).
   - `RulePageCaller` (`…/dimension/rules/AccountRulesPageReader.kt:51`) is built only by `AccountRulesFlowController.kt:25`
     for `open` (`AccountRulesOpenFlow.kt:40`, a page read).
   - Neither reaches a write; the writes decide with their own endpoint permissions and services. A wrong hint could
     mislead a button but cannot grant an act.
   - The two added lines (`docs/risk-paths.txt:56-59`) are exact paths of the files that define `YearEndCaller`
     (`YearEndUseCases.kt:8`) and `ExportCaller` (`ReportExportService.kt:25`). They are correct, and my S4 LOW is CLOSED.
     See INFO 3 for the condition under which the two dimension callers would need adding.
4. **Nulling `module:PURCHASING` and `system`: does an auditor lose anything?** No.
   - The budget module contributor's `name` is the module code itself (`BudgetStamp(subject, sourceModule, …)`,
     `BudgetInputs.kt:72-73`), and its reason `MODULE_INPUT` stays. The lines keep `source = MODULE` / `sourceModule`.
   - The allocation `ranBy` keeps `name` and `ranBySchedule`.
   - The stored rows, audit records and domain events keep the raw subjects (D2′; the report §3 "left as they are"), and
     nothing is rewritten. The evidence an auditor relies on (who did what, from the books and audit trail) is unchanged.
   - Only the display id, which was never a person for these actors, is null. That removes a non-person value from an
     id key. It does not hide a fact: the actor is still named.
5. **Tenant isolation.** No new endpoint, parameter or lookup by id. Every added column is read in the same row as its
   name, under the existing `company_id` filter (adapter lines above). The report cites `IsolationTest` green (I2). See finding 1.
6. **Stored names.** The names are unchanged snapshots, and no name lookup is added. The `FILE_ALREADY_IMPORTED` warnings stored
   before S5 keep the name and read `importedBy` as missing, so the App treats it as null (report §3).

## Findings

1. **LOW** (test gap, Define §4.1 "test per slice") The four new S5 test classes (`JournalImportPeopleIdsTest`,
   `RecurringPeopleIdsTest`, `PeriodYearEndPeopleIdsTest`, `SieImportPeopleIdsTest`) have no "company B never sees A's
   ids" case like S1–S4 have. `SieImportPeopleIdsTest.kt:34, 55` uploads in a second company but does not assert absence
   across companies. The code risk is nil: every new value is a column of a row already read under `company_id`. I2 rests on
   the existing `IsolationTest`. Fix optionally: one test with company B's own import, recurring template and period,
   asserting A's people ids are absent from B's lists. It may ride with the next commit; not a merge blocker.
2. **INFO** `YearEndService.kt:172` and `YearEndDtos.kt:740` (`suspenseOverride.byId`) rely on "the override is written
   only at close". If a later change lets someone other than the closer record an override, `SuspenseOverride` needs its
   own `by` column. A KDoc line on `SuspenseOverride` (`domain/calendar/YearEnd.kt:15`) would pin the assumption.
3. **INFO** `CostCentreCaller` and `RulePageCaller` stay out of the risk paths as hint-only objects. Add them in the same
   commit that lets either one decide a write.
4. **INFO** Budget `changedBySubject` and the name-only keys (SIE settings, opening import `confirmedByName` etc.) are left as
   documented (report §3). They have no id beside them and no second value rule. Agreed.

## Verdict

**MERGE.** S5 has no HIGH or MEDIUM. My S4 LOW is CLOSED, and I agree with the two callers being left out. Nulling the module
and job subjects loses nothing an auditor needs. Finding 1 is a test gap only.
