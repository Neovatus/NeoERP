# DS-PERSON-1 B3 S5 (import, recurring, periods, year-end) and the extra D2′ keys: correctness review

Seat: correctness. Range `3f4b2907f..bca9a1b07` on `origin/ds/person-1-b3` (NeoERP-BackEnd). I worked read-only: no Gradle, no checkout, and I read files with `git show bca9a1b07:<path>`.

Sources:
- `b3-define.md` rows a17–a26, b6 and D2′;
- `b3-s5-report.md`;
- my S4 review;
- the App at `origin/develop` **072069064**.

I read the green commit 755ec69e9 in two groups: S5a (the Define rows) and S5b (the extra D2′ keys).

Path shorthands:
- `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`
- `T/` = `services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/`
- `app/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`

## 1. My S4 findings

| S4 finding | Status | Evidence |
|---|---|---|
| 2: Define a11 named `confirmed_by` | **CLOSED** | Fixed in 1fb510c12. |
| 3: `authorisedBy` exception not written down | **CLOSED** | Fixed in 1fb510c12 (Define §3.1, `accounts-a1.md`) and in `accounts-c.md` (269769453). |
| 5: App DTOs had to be nullable before S5 | **CLOSED** | `app/data/remote/dto/AccountsSieImportDtos.kt:72-89` and `AccountsA4Dtos.kt:157` are all `String? = null`. |

## 2. S5a: Define rows a17–a26 and b6

In every row, the id comes from the same stored subject as the name beside it.

| Row | Key | Where |
|---|---|---|
| a17, a18 | journal import list and summary: `createdBy`, `confirmedBy`, `discardedBy` | `acc/delivery/http/journalimport/JournalImportController.kt:200-204, 231-239` |
| a17 refusal | `IMPORT_QUEUE_FULL` | `JournalImportService.kt:219` |
| b6 | warning `importedBy` | Comes from `personIdOf(confirmed_by)` (`JournalImportValidator.kt:473`). The adapter now selects `confirmed_by` (`JournalImportJdbcAdapter.kt:121, 126`), the same row as `confirmed_by_name`. |
| a19 | recurring keys | `RecurringDtos.kt:150, 331-337` |
| a20 | recurring run `resolvedBy` | `resolvedBy` is a new field on the read view `RecurringRun` (`RecurringJournal.kt:151`). The write record `RecurringRunRecord` is untouched, so no write path changed. |
| a21 | recurring refusals | `RecurringSupport.kt:32, 46` |
| a22 | period `statusChangedBy` | `PeriodDtos.kt:90` and the calendar (`FiscalYearController.kt:100`) |
| a23 | period refusals | `PeriodControlService.kt:265, 280` |
| a24 | waiting journals | `A2CloseChecks.kt:45` and `YearEndService.kt:146`. The adapters read `j.created_by` (`PeriodControlJdbcAdapter.kt:162, 186`; `YearEndJdbcAdapter.kt:65-66`). |
| a25 | year `closedById`, `lockedById` | `YearEndDtos.kt:725` |
| a25 refusal | `FISCAL_YEAR_STATE` | `YearEndService.kt:172` (see finding 7) |
| a26 | `suspenseOverride.byId` = `personIdOf(close.by)` | Correct: the override's `byName` is the stored `closed_by_name` (`FiscalCalendarJdbcAdapter.kt:150`; `YearEndService.kt:71` uses the closer's `actorName`). |

**Service files.** They gain:
- map entries;
- defaulted port fields (`PeriodControlRepository.kt:56`, `JournalImportRepositories.kt:117`);
- one more selected column per adapter.

The only changed values are the D2′ ones: `SetupReadService.kt:171` `actorId`, and `GoLiveView.actorId` becomes `String?`. No condition changed:
- `byYou`, `confirmedByYou` and `changedAt` still compare the stored subject (`SetupReadService.kt:177`, `SieImportDtos.kt:688`, `FiscalYearController.kt:386`, `RoleMappingController.kt:640`);
- `.actorId` is read nowhere in main code (grep: none).

No migration was added.

**Tests.**
- 9 new tests, all declared `: Unit` (grep of the added `@Test` functions: none without it).
- `PersonIds.ID_KEYS` has 9 more keys, including `subject` (`T/payables/PersonIds.kt:26-27`).
- Login, `system` and e-mail subjects are proven absent, and stored-id replica steps prove each value is passed through.

## 3. The seven questions

1. **S5b widened D2′ beyond the Define: each change is right.**
   - Go-live `actorId` and role mapping `changedBy` (`RoleMappingController.kt:637`).
   - Chart `addedBy` (`AccountDtos.kt:97`).
   - Range rule `createdBy` and `updatedBy`, the latter still only when edited (`DimensionRuleDtos.kt:156-159`).
   - Allocation `subject` (`AllocationJson.kt:293, 302-308, 316, 326`) and budget `subject` (`BudgetJson.kt:212`).
     - Both group by the **raw** subject before mapping, so two login people never merge into one null entry.

   This closes the "one key name, two value rules" gap: after S5 every `subject` output (write-off, recurring, allocation, budget) and every `…By` / `actorId` / `…ById` key sends `personIdOf`. My grep of `delivery/` and `application/service/` for id keys built from a raw `.subject` / `.by` without `personIdOf` / `userId` finds only:
   - stored or hashed data, which D2′ keeps as recorded: audit details, domain events, the posting request hash, and the posting evidence (`PostingEngine.kt:493, 1128`, `PostingAudit.kt`, `PostingRequestHash.kt:113-114`, bank-change audit);
   - spreading, which is out of scope under D-99.

   The budget keys `bySubject` (`BudgetJson.kt:63, 65, 67`) and `changedBySubject` (`:138`) still send raw subjects. Each has its own key name and one rule, but each still carries login or e-mail text. The report names only `changedBySubject` (finding 3).
2. **Non-person values that now read null: acceptable, and no new key is needed now.**
   - The allocation schedule's `ranBy` is still identified by `ranBySchedule`, which is unchanged (`AllocationJson.kt:305`).
   - A budget module contributor keeps `name: "PURCHASING"` and reason `MODULE_INPUT`, so the module is still named.
   - The App reads neither `subject` (grep of `app/budgets/**` and `app/allocations/**` for `.subject`: none).
   - If a client ever needs a machine-readable module code, add a new key such as `moduleCode`. Do not give `subject` a second rule.
   - The budget doc still describes the contributor as `module:<MODULE>` (finding 3).
3. **`FILE_ALREADY_IMPORTED` warnings stored before S5: acceptable.**
   - Warnings are stored with the import (`JournalImportJdbcAdapter.kt:282, 313`) and echoed as stored. In older ones the key is **absent**, not null.
   - This is the same stored-JSON exception as the payee snapshots (D4, no backfill), and `accounts-a4.md:36` says so.
   - New uploads compared against old imports do get the id, because it is read from the `confirmed_by` column.
   - The App reads `details` as a `JsonObject` and only reads `importedByName` / `confirmedByName` (`app/presentation/journalimport/JournalImportWording.kt:159`).
4. **SIE `withdrawnBy` has no stored-id test: LOW, not blocking (finding 2).**
   - The line is the same `personIdOf` call as the four keys that are proven, and the null-and-present case is asserted (`T/sie/SieImportPeopleIdsTest.kt:58`).
   - The builder's reason ("needs the whole history path") is weaker than stated: `T/sie/SieImportHistoryApiTest.kt:108` already performs a real withdrawal, so one pair assertion there would prove the value. A swap such as `withdrawnBy = personIdOf(i.discardedBy)` would currently pass.
5. **`closedById` / `lockedById` equal the calendar's: the test is sound.**
   - `T/yearend/PeriodYearEndPeopleIdsTest.kt:86-117` runs the check twice:
     - with login subjects (null = null);
     - after replica writes give two **different** ids (`omar` closer, `kari` locker).
   - Each pass asserts the pair against the expected id and the year-end values against `GET /fiscal-years`, so a swap or a raw value would fail.
   - It also covers the history timeline and `FISCAL_YEAR_STATE` (locker).
6. **f70074858 changed red tests after the red run: it was re-proven red, so it is fine.**
   - The change is tests only and fixes setup, not assertions:
     - the close-check reads the entry date's period instead of period 1;
     - the reopen runs as the owner, so the expected *name* becomes "Owner One";
     - the expected ids are unchanged.
   - The report's second red run at C4 shows 4/4 failing on the keys (`'statusChangedBy'`, `'closedById'`, `'createdBy'` missing; `actorId` `owner-1`).
7. **App at develop 072069064: every S5 key that can now be null is nullable or not read.**

   | Keys | App field |
   |---|---|
   | SIE `createdBy` … `discardedBy` | `AccountsSieImportDtos.kt:72, 75, 80, 85, 89` |
   | recurring contributor `subject` | `AccountsA4Dtos.kt:157` |
   | go-live `actorId` | `AccountsA0Dtos.kt:102` |
   | chart `addedBy` | `:266` |
   | role mapping `changedBy` | `:339` |
   | calendar `closedById`, `lockedById` | `:393, 400` |
   | `lastReopen.actorId` | `AccountsA3Dtos.kt:204` |
   | year `closedById`, `lockedById`; history `actorId` | `:227, 233, 305` |
   | period history `actorId` | `AccountsA2Dtos.kt:432` |
   | opening import `createdBy` | `OpeningImportDtos.kt:118, 141` |
   | range rule `createdBy`, `updatedBy` | `DimensionDtos.kt:149, 152` |
   | allocation and budget `subject` | `AllocationsDtos.kt:46, 255`, `BudgetsDtos.kt:78` |

   All of these are `String? = null`. The journal import DTOs carry only the `…ByName` keys (`AccountsA4Dtos.kt:387-419`), so the new id keys there are ignored (`ignoreUnknownKeys`). Other new keys (`statusChangedBy`, `resolvedBy`, refusal and waiting-journal ids, `suspenseOverride.byId`) are not read.

**Examples:** only the 2 setup examples changed, `goLive.actorId` `"fixture-user"` → `null`, both `ContractExamples` output.

## Findings

1. **INFO**: S5a rows a17–a26 and b6, plus S5b, are complete and correct. Each id matches the name beside it. Service files only gain entries. No write path or condition changed. My S4 findings 2, 3 and 5 are CLOSED.
2. **LOW (test)**: SIE `withdrawnBy` has no proof that it passes the stored value through. Add `PersonIds.pair(withdrawn, "withdrawnByName", "withdrawnBy", …)` at `T/sie/SieImportHistoryApiTest.kt:108`, with a UUID persona. This is a fix-lane row, not blocking.
3. **LOW (docs/Define)**:
   - The budget amendment (`docs/api/accounts-budgets.md`, S5 section) does not say that a module contributor now reads `subject: null`. Lines 285 and 383 still describe the contributor as `module:<MODULE>`.
   - The budget keys `bySubject` (`BudgetJson.kt:63, 65, 67`) and `changedBySubject` (`:138`) still send raw subjects. List them in the D2′ note as deliberate own-name keys, or give them a later id row.
4. **INFO**: `importedBy` names different people in two places: the uploader on the journal detail (S4 a11), the confirmer in the `FILE_ALREADY_IMPORTED` warning (b6). Each matches the name beside it, and the difference predates B3. A docs line would help the App.
5. **INFO**: In warnings stored before S5, `importedBy` is absent, not null (stored-JSON exception), and `accounts-a4.md:36` documents this.
6. **INFO**: The refusal re-run after f70074858 is valid; the expected ids did not change.
7. **INFO**: `FISCAL_YEAR_STATE` chooses the id's branch by `year.lock?.byName != null` (`YearEndService.kt:172`). If a lock exists with a null stored name, the id becomes the closer's while the change was the lock. Names are always written today, so this cannot happen in practice. Branching on `year.lock != null` for both name and id would make it structural. Not blocking.

No HIGH or MEDIUM findings.

## Verdict

**MERGE**. Findings 2 and 3 go to a fix-lane or docs row.

Brief: unclear or missing — none.
