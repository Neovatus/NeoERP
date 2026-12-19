# PR #155 INV-1.4 — security / gates review

Seat: security and gates (read only). Branch `inv/inv-1-4`, head `cce398a62`, base `develop`. Reviewed with
`git diff origin/develop...origin/inv/inv-1-4` and `git show origin/inv/inv-1-4:<path>`. Every claim below was checked
against the code, not the builder report. Nothing was checked out, built or run. Date 2026-12-19.

## Verdict: **MERGE**

No HIGH or MEDIUM findings. The five LOW findings below can go to a fix-lane row. L1 and L2 are the same class of upload
hardening that the SIE and tax-card imports already have, so they should land before go-live. Log them as a release-gate
row if they are not fixed in this lane.

## Checks

### 1. Step-up: the tier comes from server-side data

- **Import confirm.** `ItemImportConfirmTierRule`
  (`services/inventory-service/src/main/kotlin/com/neovatus/inventory/configuration/stepup/InventoryStepUpRules.kt:91-101`)
  reads only the path id and the stored `carries_money` (`ItemImportService.carriesMoney`, `ItemImportService.kt:166-169`).
  It never reads the body. An unknown scope, an unknown id or an unknown import gives T2 (fail closed).
- **How `carries_money` is set.** It is computed once at stage from the same non-blank `values` keys that are stored
  (`ItemImportService.kt:120`, `:139`). The confirm rebuilds each body only from those stored values (`:234`, `:289-308`).
- **Staged values cannot change.** After the insert, the stored values are never written again:
  `updateRows` sets only `refusals` and `item_id` (`ItemImportJdbcAdapter.kt:127-131`). `updateHead` rewrites
  `carries_money` only from the row it just read (`ItemImportService.kt:193`, `:242`). So the tier and the write always
  see the same rows, and a client has no field it can under-declare.
- **Money columns.** `ItemImportColumns.MONEY` (`ItemImport.kt:82`) matches the fields that `MoneyFactsOfBody` treats as
  money (`InventoryStepUpRules.kt:147-166`): base price, tax class, excise, retail price, sale type, SRO schedule and SRO
  serial. The import confirm is T1, raised to T2 when money is present. That is stricter than a single create (T0, raised
  to T1). A category's default tax class is copied at create (`ItemService.prepare`) the same way for a single create and
  an import, so the import adds no new path.
- **Role slots on import rows.** Any role-slot column refuses the row (`ItemImportService.kt:264`, M5). Role slots are
  never mapped into a body.
- **Starter-set apply.** `StarterSetApplyTierRule` (`InventoryStepUpRules.kt:110-135`) and the service
  (`CategoryStarterSetService.kt:75-81`, `:93`) use the same predicate, `writes()`. It is built from:
  - the body flags, parsed the same way in the rule (`:129-134`) and in the controller
    (`CategoryStarterSetController.kt:86-94`);
  - the server-side set (`hasSlots`, `hasTaxClasses`);
  - the caller's permissions, from the same `ServiceCall` request attribute (`InventoryEndpoint.kt:42-44`) that the
    controller's `call.holds` reads (`Calls.kt:35`).

  Sending a flag as `false` makes the service write less, never more. Slots are written only when `writes.slots` is true
  (`CategoryStarterSetService.kt:107-114`). Tax classes are written only when `writes.taxClasses` is true and the company
  has a country (`:96`, `:133`). An unreadable body or an unknown set gives T2.
- **Tests.** `ItemImportTest.theConfirmAsksForStepUp` (T1 and T2). `StarterSetTest.aFinanceManagerApplyAsksForStepUp`
  (T2), `theTaxClassesAskForStepUp` (T1) and `anApplyWithoutTaxClassesAsksForNoStepUp` (T0).

### 2. Row-level security (RLS) on the three V5 tables

- **All three tables.** `V5__inventory_item_imports.sql` has ENABLE and FORCE on each table (`:62-63`, `:78-79`,
  `:108-109`), `owner_migration` on each, and `REVOKE ALL` from PUBLIC and from the app role.
- **Starter-set applications.** `category_starter_applications` is append-only (SELECT and INSERT only, `:119`).
- **`item_imports`.** This is a system-job table on `neoerp_current_company()`, the same shape as `idempotency_keys`.
  The cleanup job's SELECT and DELETE policies reach expired rows only (`:67-70`).
- **`item_import_rows`.** This table is company-only on `neoerp_required_company()` (`:80-82`). Expired imports remove
  their rows through the foreign key's `ON DELETE CASCADE`.
- **Expected lists and re-grants.** `InventoryRlsPolicies.kt` diff lists every policy and grant. The
  `afterMigrate__inventory_outbox_grants.sql:74-84` block re-grants exactly what V5 grants.
- **Contract tests.** `InventoryRlsContractTest` covers all three tables (fixtures added, and the company-table list
  updated). `InventoryMigrationTest` lists them.
- **Cleanup test.** `ItemImportTest.theCleanupDeletesOnlyExpiredImports` proves the cascade, across companies.
- **Adapter queries.** Every query in `ItemImportJdbcAdapter.kt` also filters on `company_id = :c`.

### 3. Upload route

- **Size cap.** `ItemImportLimits.MAX_BYTES` is 5 MiB (`ItemImportService.kt:49`).
  - `Content-Length` over cap + 16 KiB is refused before the body is read (`ItemImportFileReader.kt:41`).
  - The stream reader is capped at cap + 16 KiB (`:44`), with a part header limit of 1 KiB (`:45`).
  - The file part is read with `readNBytes(limit+1)` and refused when over (`:88-89`).
  - Any second part, or any other part, is refused (`:55`, `:65`).
  - Servlet multipart is off (inventory `application.properties`), so nothing is spooled to disk.
- **Gateway.** Route `inventory-item-import-upload` is placed before the general inventory route and limited to
  POST on the two exact paths. `RequestSize` is 5 MiB + 64 KiB, with a 90 s timeout. It is in all three properties
  files. `GatewayUploadRouteTest` proves the 413 at the gateway and that the upload is not proxied.
- **XLSX.** Read by the shared `XlsxSheet`:
  - DTD, external entities and entity replacement are off (`shared/xlsx-reader/.../XlsxSheet.kt:73-77`), so no XXE.
  - ZIP limits: 2,000 entries, 50 MB uncompressed, a ratio of 100, 1M strings, 1M rows, 200 columns and 1,000 characters
    per cell (`:54-70`), so a zip bomb is refused.
  - The format is detected from the file's first bytes, not from its declared content type.
- **CSV.** Strict UTF-8 decoding and a NUL refusal. The row count is capped. The column count and cell length are not
  capped (L2).
- **Formula injection.** There is no CSV or XLSX export back from these endpoints; values are returned only as JSON. If
  an error-report export is added later, it must neutralise cells starting with `= + - @`. Not a finding today.
- **No 408 read deadline** (builder open question 4): judged LOW (L1). The report says "the gateway's 90 s timeout
  bound[s] it". I do not accept that claim as proven. The route timeout is a *response* timeout, and in Spring Cloud
  Gateway / Reactor Netty it most likely only counts while waiting for the response, not while the client is still
  sending the body. A slow upload by someone holding `ITEM.IMPORT` can therefore hold an inventory request thread until
  Tomcat's per-read idle timeout. No database connection is held while the body is read (the read happens before any
  transaction, `ItemImportController.kt:55`). This is low risk because it needs an authenticated person with a privileged
  code, and every upload is audited.

### 4. Rights

- **Write and upload endpoints** are gated on `INVENTORY.ITEM.IMPORT`, with area ITEMS: stage, confirm and discard
  (`ItemImportController.kt:50`, `:68`, `:82`).
- **Read endpoints.** The import read takes `ITEM.IMPORT` or `ITEM.READ` (`:61`). The starter-set list takes
  `ITEM.READ` (`CategoryStarterSetController.kt:34`).
- **Starter-set apply** takes `CATEGORY.CREATE`. Role slots are written only when the caller also holds
  `CATEGORY_ACCOUNTS.UPDATE` (`:63`, `:75`).
- **Read-code test.** `ReadEndpointReadCodeTest` is not touched by this PR, so no new `KNOWN_VIOLATORS` pin. Both GET
  endpoints carry a READ code.
- **Allow lists and counts.** `AreaEndpointAllowListArchitectureTest` gets the six new handlers.
  `CriticalActionCoverageArchitectureTest` now counts 6 critical and 9 reviewed handlers. `InventoryNotCritical` gets
  upload and discard with reasons.
- **Tests.** `aPersonWithoutTheImportCodeIsRefused`, `aReaderSeesAnImportButCannotConfirmOrDiscardIt`, and the
  cross-company cases for all six routes in `cross-company-cases.txt`.
- **Note (no finding).** The confirm creates items under `ITEM.IMPORT` alone, without also needing `ITEM.CREATE`. The
  default holders of both codes are identical (V69 `:84` against V71 `:75`), and this matches the contract. A custom role
  could hold IMPORT without CREATE. That is by design, as long as `inventory.md` §5 states it.

### 5. V71 user migration

- **What it grants.** It seeds `INVENTORY.ITEM.IMPORT`, tagged ITEMS (`V71__inventory_item_import_code.sql:17-35`). It
  grants the code to `IAM.ORG_ADMIN`, `IAM.INVENTORY_MANAGER`, `IAM.ACCOUNTS_ADMIN` and `IAM.ACCOUNTANT` only (`:72-77`).
  These are the same four roles that got the item writes in V69, and they match `standard-roles.md`.
- **Add-only.** The DELETE at `:80-85` reaches only the new code (`p.code IN inv_v71_default`), and only on standard roles
  that the table does not name. Nothing already held is removed.
- **Versions and copies.** These follow the V69 pattern: edited copies are kept, and copies never edited follow their
  standard role.
- **Order.** `UserMigrationOrderTest` expects 71 last, after 70. `AreaCodesDatabaseTest` now has an empty `PENDING`
  list. `InventoryItemsCodesMigrationTest` covers the code, its holders and the new versions, and is added to the test
  floor.

### 6. Risk-check

- **Re-pinned files.** The two re-pinned KNOWN_FILES entries match the branch blobs:
  `GatewayPropertiesTest.kt` at `6566a0a2…` and `GatewayUploadRouteTest.kt` at `6a408ed1…`
  (`git rev-parse` = `git hash-object`).
- **What changed in them.** Their diffs only add inventory route assertions and an inventory stub server. They read no
  new files.
- **`risk-paths.txt`** only adds paths: `CriticalActionInventory.kt`, the upload route test and the V71 test.
- **`verify-test-floor.txt`** only adds classes: `ItemImportTest`, `StarterSetTest` and `InventoryItemsCodesMigrationTest`.
- Nothing was removed or lowered.

### 7. Audit and logs

- **Item import.** `inventory-item-import` STAGE, CONFIRM (with `itemIds`) and DISCARD are written in the same
  transaction as the change (`ItemImportService.kt:155`, `:195`, `:214`). Each created item also has its own
  `inventory-item CREATE`.
- **Starter-set apply.** Writes one `inventory-category CREATE` per category with reason `starter-set`, plus one
  `STARTER_SET_APPLY` with the flags, the slot values and the tax-class values (`CategoryStarterSetService.kt:138-141`,
  `:159-172`).
- **Catalogue.** All of these are listed in `audit-catalogue.md`.
- **Logs.** The only log lines are the cleanup's count and the exception class name (`ItemImportService.kt:438`, `:442`).
  No row values, file contents or secrets are logged.
- **Payloads.** The audit payload holds the file name and its SHA-256, not the file contents.

## Findings

| ID | Severity | File:line | Problem | Fix | Test that proves it |
|---|---|---|---|---|---|
| L1 | LOW | `services/inventory-service/src/main/kotlin/com/neovatus/inventory/delivery/http/item/ItemImportFileReader.kt:38-72` | No read deadline on the upload, unlike the SIE, payroll comparison and tax-card imports (408 `REQUEST_TIMEOUT`). The gateway route's 90 s `response-timeout` most likely does not bound a slow request body. A person with `ITEM.IMPORT` sending bytes slowly holds an inventory request thread. | Add a deadline for reading the whole body (for example `neoerp.inventory.item-import.read-deadline=PT60S`, below the gateway's 90 s), answer 408 `REQUEST_TIMEOUT`, and add a row to `deployment-settings.md`. This is the same pattern as payroll's comparison import. | `ItemImportTest.aSlowUploadIsRefused408`: send a multipart body that stops sending partway with a short test deadline, and expect 408 with no `item_imports` row. Old code: the request hangs until the idle timeout. New code: 408. |
| L2 | LOW | `ItemImportFileReader.kt:130-172` (CSV parser); echoed back at `ItemImportService.kt:349` | The CSV path has no column cap per row and no cell-length cap. The XLSX path keeps 200 columns and 1,000 characters per cell (`XlsxSheet.kt:58`, `:68`). A 5 MiB file of one line of separators makes millions of cells, and the copies at `:78-79` double that, so a few uploads at once use hundreds of MB of heap. An unknown header column of up to 5 MiB is also echoed back as a key of the 400 body. | Cap cells per row at `XlsxSheet.MAX_COLUMNS` (200), refusing with 400 `file too_many_columns`, and cap each cell at 1,000 characters, either refusing or truncating the same way as the XLSX reader. | `ItemImportTest.aCsvWithTooManyColumnsIsRefused` (a 201-column header gives 400 `too_many_columns`), and a parser unit test that a 2,000-character cell is refused or cut at 1,000. |
| L3 | LOW | `services/inventory-service/src/main/kotlin/com/neovatus/inventory/domain/model/item/ItemImport.kt:82` against `InventoryStepUpRules.kt:147-166` | The import's money columns are a separate list from the money facts the single-create rule reads. They match today, but no test ties them together, and only `baseSalesPrice` is tested to raise T2 (`ItemImportTest.kt:163-170`). A money fact added to the single create later would make an import that sets it confirm at T1, which is too low. | Add a parity test, and test each money column on its own. | `ItemImportTest.everyMoneyColumnAloneAsksT2` (parameterised over `ItemImportColumns.MONEY`, each gives 401 `T2`), plus a unit test that `MONEY` equals the field names `MoneyFactsOfBody.read` reads. |
| L4 | LOW | `ItemImportFileReader.kt:75`; stored and audited at `ItemImportService.kt:133`, `:378` | The client's file name is stored, audited and returned with only a length cut. It is not checked for control, bidi or invisible characters, which is the Trojan Source rule of `shared/readable-text`, applied to audit causes and party names. | Refuse the name with `ReadableText.hasControl` (400 `file invalid_name`), or strip those characters before storing. | `ItemImportTest.aFileNameWithABidiCharacterIsRefused`: upload `items‮csv.exe` and expect 400 `invalid_name` (or the stored name without U+202E). |
| L5 | LOW | `services/inventory-service/src/test/kotlin/com/neovatus/inventory/delivery/ItemImportTest.kt:229-237` | The DISCARD audit row (`ItemImportService.kt:214`) is not checked by any test. `theConfirmIsAudited` covers STAGE and CONFIRM only. | Add the audit check to the discard test. | `aDiscardedImportIsClosedAndFreesItsPlace` also checks that exactly one `inventory-item-import DISCARD` row exists in `audit_outbox` for the import. |

## Gates checked, no finding

- Step-up tiers come from server-side data, and every rule fails high: checked.
- RLS: FORCE on every table, policies, exact grants, re-grants, the contract kit and the cleanup cascade: checked.
- Every endpoint is gated, the read endpoints take a READ code, there is no new pin, and the write codes are right:
  checked.
- V71: additive only, the four intended roles, after V70, with an order test and a seed test: checked.
- Risk-check pins match the branch blobs, the pinned files read no new files, and `risk-paths.txt` and the test floor
  only add: checked.
- Audit for stage, confirm, discard and apply, and no secrets or personal data in logs: checked.

## Re-check (fix round, head `fbbbc5e03`, 2026-12-19)

**Verdict: MERGE.** All five LOW findings are fixed, each with a test. The correctness fixes add no new security finding.
Read only, checked against `git diff cce398a62 origin/inv/inv-1-4` and `git show origin/inv/inv-1-4:<path>`. No Gradle
run.

| ID | Status | Evidence |
|---|---|---|
| L1 | Fixed | The upload body is read through `DeadlineInput` (`ItemImportFileReader.kt`, the `JakartaServletRequestContext` override and the `DeadlineInput` class), which checks the deadline before and after every `read`/`skip`. Running out of time answers 408 `REQUEST_TIMEOUT`: `DeadlineExpired` is caught directly, and when fileupload2 wraps it in an `IOException` the `timer.expired` fallback still gives 408. The deadline is `neoerp.inventory.item-import.read-deadline=PT60S`, below the gateway's 90 s (inventory `application.properties`). `ItemImportErrorAdvice` maps 408. Test: `ItemImportDeadlineTest.aBodyNotReadInTimeIs408`. One limit remains: a single read that is blocked still waits for Tomcat's idle timeout before the deadline is checked. That is the same as payroll's pattern and acceptable. |
| L2 | Fixed | `Csv.parse` refuses a row over `XlsxSheet.MAX_COLUMNS` (200) cells with 400 `too_many_columns`, checked at each separator, and a cell over `MAX_CELL` (1,000) characters with 400 `cell_too_long`, checked on every character, quoted cells included. The row cap now counts only non-blank rows, and one row over the cap is kept so the stage answers `too_many_rows` instead of trimming the file. Tests: `aCsvPastTheXlsxLimitsIsRefused` and `blankLinesDoNotHideRowsPastTheCap`. |
| L3 | Fixed | `everyMoneyColumnAloneAsksT2` runs over every money column: each gives T2, and no money column gives T1. `theImportMoneyColumnsAreTheSingleCreateMoneyFields` sends every other column through a single create and checks that only the import's money columns raise its step-up. |
| L4 | Fixed | The file name is refused when `ReadableText.hasControl(name)` is true (400 `file invalid_name`, `ItemImportFileReader.kt`, just after the name is cut to 200 characters). Test: `aFileNameWithABidiCharacterIsRefused`. |
| L5 | Fixed | `aDiscardedImportIsClosedAndFreesItsPlace` now also checks that there is exactly one `inventory-item-import DISCARD` audit row (`ItemImportTest.kt:238-240`). |

### Security side of the correctness fixes

- **V5 edited in place.** Both cleanup policies now also require `status = 'CHECKED' OR status = 'REFUSED'`
  (`V5__inventory_item_imports.sql:69-72`). The expected policies in `InventoryRlsPolicies` match: `OPEN_IMPORT` is added
  to the `item_imports_cleanup_select` and `_delete` entries. The adapter's DELETE adds the same `status IN` filter
  (`ItemImportJdbcAdapter.kt:209`). So the policy itself blocks the job from removing a confirmed or discarded import.
  Test: `theCleanupKeepsConfirmedAndDiscardedImports`.
  - Not a security finding, but a merge step: an in-place edit is only safe if no shared database (the new Mac's stack
    or the Funnel test stack) ran the old V5. If one did, Flyway will refuse to start on a checksum mismatch. Confirm
    this before the merge; the builder's statement is the only evidence.
  - Retention note (information only): a confirmed import's rows, which include staged prices, are now kept with no
    end date. A discarded import's rows are still deleted. Add an import retention row to the backlog if a retention
    rule is wanted.
- **`?importId=` item-list filter.** The list is gated on `ITEM_READ` (`ItemController.kt:51-52`), which is a read
  code. The filter is an `EXISTS` on `item_import_rows` with `r.company_id = i.company_id` (`ItemJdbcAdapter.kt`, list
  query), inside the list's own company filter, and the rows table is company-only under RLS. An id that is not a UUID
  answers 400 `importId invalid`.
  - Test: `theItemListFiltersByImport`. Another company gets 0 items. A reader with `ITEM_READ` sees only the items
    they could already list.
- **Tax classes.** The starter-set apply now writes default tax classes only when the caller holds
  `INVENTORY.CATEGORY.UPDATE`. That is the code that gates `PUT /categories/{id}/defaults`
  (`CategoryAccountsController.kt:53-54`).
  - The step-up rule and the controller read the same `ServiceCall` permissions, and both pass the same
    `holdsCategoryUpdate` to `writes()` (`InventoryStepUpRules.kt` `StarterSetApplyTierRule`;
    `CategoryStarterSetController.kt:75-76`). The rule and the write still use one predicate.
  - Tests: `aCreateOnlyRoleGetsNoTaxClasses`, `aSlotHolderWithRoleSlotsOffGetsNoSlotsAtT1` and
    `aSlotHolderWithRoleSlotsOnIsAskedT2`.
- **Empty-tree lock.** `treeIsStarterEmpty` now takes `FOR UPDATE` on the company's root categories first
  (`ItemCategoryJdbcAdapter.kt`), inside the apply's transaction and after `lockTree`. Creating an item or a child under
  General holds a foreign-key key share on General, which conflicts with `FOR UPDATE`. So the apply waits for that
  create to finish and then sees it, and a create that starts later waits for the apply.
  - The lock is company-scoped (`company_id = :c`, under RLS). Test: `aChildCreatedUnderGeneralDuringTheApplyRefusesIt`.
- **Risk-check.** No file changed in this round is a `KNOWN_FILES` entry in `scripts/risk-check.sh` (grep against the
  changed-file list: no hits), so no pin is needed and none was added. `risk-check.sh`, `risk-paths.txt` and
  `verify-test-floor.txt` are unchanged. Everything changed is under `services/inventory-service/**` and
  `services/**/migration/**`, both RISK.
  - Optional: add the new classes `ItemImportDeadlineTest` and `StarterSetPackLoaderTest` to the test floor.

**No new findings.** The only open items are the merge-time check that no shared database ran the old V5, and the
optional retention backlog row.
