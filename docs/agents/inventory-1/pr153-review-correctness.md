# PR #153 review — correctness / money seat (ACC-ITEM-CACHE)

BackEnd draft PR #153, branch `acc/acc-item-cache`, head `6a8ff4549`, base `develop`. Read-only review (`git diff
origin/develop...origin/acc/acc-item-cache`, `git show`); no Gradle run (the builder's whole accounts run, 4247/0, and
the architecture run, 232/0, are the gate per the no-double-runs rule). Spec: `docs/agents/inventory/acc-item-cache-define.md`
(cross-lead READY, N1/N2 folded). `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`,
`acc-test/` = `services/accounts-service/src/test/kotlin/com/neovatus/accounts/`.

## Verdict: MERGE

0 HIGH, 0 MEDIUM, 6 LOW. No money arithmetic changes; the item check fails closed on every writer; company isolation
holds on every cache statement. The LOWs can go in a follow-up commit on this branch or as backlog rows (each says which).

## Checks asked

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Holds, Done rows, red tests built and asserting what they say | Yes. All 32 §5 tests exist; asserts are exact bodies (`refusal(...)` equals `details`), exact cache rows (`number\|name\|status\|type\|version\|source`), inbox `status\|last_error`, fake-directory call lists. `refused()` also asserts "a refusal writes nothing" (`ReceivablesApiHarness.kt:412-421`), which covers Done row 7's no-draft/no-timeline half; the audit count is asserted directly (`ItemLineCheckApiTest.kt:191-196`). Gaps: L3 | `acc-test/delivery/http/item/ItemLineCheckApiTest.kt`, `ItemApprovalCheckApiTest.kt`, `acc-test/application/service/item/ItemCacheConsumerTest.kt`, `acc-test/application/service/sync/item/ItemCacheFillTest.kt`, `acc-test/infrastructure/persistence/ItemCacheMigrationTest.kt:73-122` |
| 2a | Save refuses unknown / other company / inactive / side-blocked / STOCK on new lines | Yes. Phase 2 sits inside `priceNormalLines` of both sides (`ArDocumentRules.kt:158`, `BillRules.kt:165`), so **every** writer that prices typed lines is checked even if it forgot phase 1 (it would then fail closed `UNKNOWN`, never pass). The only `priceLines` callers are the 3 AR + 2 AP writers, each preceded by `prepareItems` (`ArDocumentDraftService.kt:102,171,288,320`; `BillDraftService.kt:82,155`; `DebitNoteDraftService.kt:99,131`); copy goes through create (`ArDocumentDraftService.kt` `copyInvoice` → `createInvoice`; `BillDraftService.kt:119`) | `acc/application/service/item/ItemLineCheck.kt:71-120` |
| 2b | N1 per-line-by-count cannot be gamed | Holds. `kept` is counted from the **stored** draft read under its lock (`BillDraftService.kt:160`, `DebitNoteDraftService.kt:143`, `ArDocumentDraftService.kt:178,330` via `storedItems` `:625-628`), only NORMAL lines with no `creditedLineId` (`ArDocumentRules.kt:601-602`, `BillRules.kt:580-581`). Budget is spent in request order and only by lines with a changed reason (`ItemLineCheck.kt:85`, `spend` `:123-131`), so refused lines are the last ones. Split (X,X) → line 2 refused; reorder keeps one; drop-then-re-add → k=0 refused (tested `ItemLineCheckApiTest.kt:153-162`). A new document (create, copy) always has k=0. UNKNOWN/STOCK never consume budget. A kept line may change quantity/price: by design (lines carry no id, Define L3) | as cited |
| 2c | `creditedLineId` lines skip only when source is a posted line of the same company | Holds. `creditedLineId` is accepted only in credit/debit-line bodies (`ReceivablesBodies.kt:48,238`; `BillBodies.kt:36,103`), invoice/bill line inputs have none; the stored value is set from the source line (`ArDocumentRules.kt:289` `creditedLineId = invoiceLine.id`; `BillRules.kt:353`), source read through the company scope and required POSTED (`ArDocumentDraftService.kt:251-257`; `DebitNoteDraftService.kt:66`); those writers do not call `priceLines` and the credit-line dimension check refuses a sent item | as cited |
| 2d | Miss + inventory down → 503, nothing stored | Holds. Phase 1 runs before `creating{}` / `tx.execute{}`; any `InventoryUnavailable` (token, timeout, 4xx/5xx, unreadable, unasked id) → `AccountsRefusal(UNAVAILABLE, INVENTORY_UNAVAILABLE)` before any upsert (`ItemLineCheck.kt:61-66`; client `InventoryItemsHttpClient.kt:57,74-98`). Test `aCacheMissWithInventoryDownIs503AndStoresNothing` | as cited |
| 3 | Submit/approval cache only, UNKNOWN / STOCK_ITEM, later deactivation/block no refusal, all entry points | Holds. `requireAtApproval` reads `cache.find` only (`ItemLineCheck.kt:91-100`), checks only `fixedReason` (`:103-108`). Placed after the incomplete check / WRITE_OFF return in both `prepare`s (`ArDocumentRules.kt:378`, `BillRules.kt:482`). Every caller of the two `prepare`s: AR submit `ArDocumentDraftService.kt:479`, approve `ArDocumentApprovalService.kt:191`, preview `:384`; AP submit `ApDocumentWorkflowService.kt:106`, approve `ApDocumentApprovalService.kt:188`, preview `:368`. No other posting path for B/C documents (recurring, journal, opening import refuse `itemId`, Define A1; no B/C internal API exists, A22). No inventory call: asserted (`ItemApprovalCheckApiTest.kt:47,62`) | as cited |
| 4 | Consumer | Shared library `InboxProcessor` / `JdbcInboxStore` / `ConsumerPoller` (`AccountsItemCacheConfiguration.kt:64-77`); feed token `inventory.events.read` only, producer `inventory` only (`:37-54`). Monotonic upsert `WHERE accounts.item_cache.version < EXCLUDED.version` (`ItemCacheJdbcAdapter.kt:67`) shared by feed, fill and miss read, so an older event or an equal-version SNAPSHOT is STALE (tests `ItemCacheConsumerTest.kt:68-94`, `ItemCacheFillTest.kt:109-119`). Redelivery stored once (`ItemCacheConsumerTest.kt:61-63`). Unknown `change` (incl. `DELETED`) parks; no row is ever deleted (no DELETE statement; grant revoked V100 `:83`): tombstone handling per H4.4. Every statement takes `scope.companyId` (`ItemCacheJdbcAdapter.kt:35,70,78`); PK `(company_id, item_id)` (V100 `:22`); names read through the same `find` (`DimensionNames.kt:36-38`), kept apart from other kinds (`:47-56`); A24 red `aLineCarryingAnotherCompanysItemIdShowsNoName` (`ItemLineCheckApiTest.kt:166-183`) | as cited |
| 5 | V100 | Correct and additive: three new tables, no existing table touched; CHECKs, FKs to `accounts_setups`, REVOKE then column GRANT order right (`V100__item_cache.sql:79-90`), mirrored in `infra/postgres/initdb/accounts-runtime-role.psql` (last block). Inbox is the plain template, parity pinned by `ItemCacheMigrationTest.kt:54-69`. `base_unit VARCHAR(10)`: **acceptable and correct** — inventory's column is `VARCHAR(10)` (`services/inventory-service/.../V3__inventory_items.sql:51`); 8 would refuse valid items, and `CachedItem` (`domain/item/CachedItem.kt:37`) refuses >10 so an oversized value is unreadable/parked, never a 500. See L5 for the status/type width | as cited |
| 6 | Open question 1 (two instances, same company first fill) | Harmless for money: see L6. Recommend **backlog + a release-gate row**, not now | — |
| 7 | H9 "0 item lines on the local stack" | Obtained by read-only SQL counts against the running local stack Postgres (`neoerp_accounts`, schema at V97, 9 companies, 490 AR / 36 AP lines) plus a `grep` of `scripts/` and `infra/postgres` for seed writes (report "H9 existing lines"). The exact query and the connection used are not in the report. Since 0 lines carry any `item_id`, "lines with no cache row after the first fill" is trivially 0 too. Not a blocker | `docs/agents/inventory/acc-item-cache-report.md` §H9 |

## Findings

### L1 — "Copy as new" fails whole when the source line's item is no longer usable (LOW)

- **Where:** `acc/application/service/subledger/DocumentCopy.kt:158` ("The item is kept"), `:187` (`itemId = itemId`);
  `InvoiceCopy.kt:50`, `BillCopy.kt:41`; then `ItemLineCheck.kt:85`.
- **Scenario:** invoice INV-1 posted with item X; X is later deactivated, sale-blocked or turned STOCK (or the line holds
  an A24 stray id). "Copy as new" on INV-1 → 422 `DIMENSION_INVALID` (`INACTIVE`/`BLOCKED`/`STOCK_ITEM`/`UNKNOWN`) and no
  draft, while the copy contract (accounts-be-close row 5, `ArDocumentRules.copyUnusable` KDoc) is "a value no longer
  usable that day is emptied and named". No money effect; the Define (A4) chose "copy goes through create", so the
  builder followed it.
- **Fix:** in the copy, treat an item whose cache row is missing, STOCK, INACTIVE or side-blocked as unusable: empty it
  and add `CopyWarning(i, "dimensions.itemId", DIMENSION_NOT_USABLE, id)` (cache read only, as approval). Or a backlog
  row for the INV-1 App slice. Either is fine; not a merge blocker.

### L2 — Phase 1 runs before the books check: a company without books can get a 500 (LOW)

- **Where:** `ItemLineCheck.kt:68` (upsert into `item_cache`, FK `accounts_setups`, V100 `:9`), called before
  `requireLive`: `ArDocumentDraftService.kt:102` vs `:104`; `BillDraftService.kt:82` vs `:84`; same on the update paths
  and `DebitNoteDraftService.kt:99`.
- **Scenario:** a company with Inventory items but no `accounts_setups` row posts an invoice/bill with a real `itemId`.
  The miss read answers, the upsert hits the FK → `DataIntegrityViolationException` → 500, instead of the books-not-set-up
  refusal the save would give. Nothing stored; no money effect. (Reachable unless an earlier guard refuses a company
  without books; I found none in the create path.)
- **Fix:** in `prepareForSave`, return without reading or writing when `setups.find(scope) == null` (the save then
  refuses as today), or call `prepareItems` after a cheap setup check. One test: no-books company + item → the usual
  refusal, no inventory call.

### L3 — Test gaps on the mirrored writers (LOW)

- **Where:** kept-lines (N1) is tested only on the AR invoice update (`ItemLineCheckApiTest.kt:139-164`). No test for
  the AP bill update (`BillDraftService.kt:160`), the AP on-account debit note update (`DebitNoteDraftService.kt:143`) or
  the AR on-account credit note create/update (`ArDocumentDraftService.kt:288,320,330`). M2b "later deactivation or block
  does not refuse" is AR only (`ItemApprovalCheckApiTest.kt:115-130`); Define M2b named one draft per case, not per side,
  so this meets the letter.
- **Scenario:** a later edit to one of those writers (e.g. reading `kept` after `updateDraft`, or passing `emptyMap()`)
  would make every kept INACTIVE/blocked line refuse, or never refuse, with no red test. The code today is a correct
  mirror (read under the lock, before the write).
- **Fix:** one AP case in `aNewLineCannotReuseAnInactiveItemTheDraftAlreadyHolds` (bill X purchase-blocked: X,X → line 1
  `BLOCKED`; X → 200) and one AR on-account credit note line check (unknown → `UNKNOWN`). Can ride with L1/L2.

### L4 — Orphaned KDoc in `ArDocumentRules` (LOW, cosmetic)

- **Where:** `ArDocumentRules.kt:592` — "M5-B4 H1 for the draft save: credit lines may not reach into an active
  write-off's share." now sits directly above the new `prepareItems` KDoc (`:593-597`); `requireNotWrittenOff` (`:604`)
  lost its doc.
- **Fix:** move the line back above `requireNotWrittenOff`.

### L5 — `status` / `item_type` are VARCHAR(16), Define says 12 (LOW, informational)

- **Where:** `V100__item_cache.sql:13-14`; Define H1 table.
- **Scenario:** none; the CHECKs pin the values (longest `PHASE_OUT`/`NON_STOCK`, 9). The Define table was updated for
  `base_unit` only, so the two now disagree on paper.
- **Fix:** none in code (V100 is not yet applied anywhere shared, but changing it buys nothing). Either note it in the
  Define "Build" section beside `base_unit`, or leave it.

### L6 — Open question 1: two instances filling the same company (LOW, backlog)

- **Where:** `ItemCacheFillJob.kt:58-87`; `ItemCacheJdbcAdapter.kt:87-102` (`fillAdvanced` sets `after_id` and
  `filled_at` unconditionally), `:128-143` (`due` has no claim).
- **Scenario:** instances A and B both pick company C. Cache rows: harmless — every write is the monotonic upsert
  (`:67`), so no row ever goes to a lower version or another company; rows are written in id order (`:55`), so the two
  transactions cannot deadlock on each other. Fill row: a slower instance can write an older `after_id`, or write
  `filled_at = NULL` after the other set it (`:97`), so C is paged again on a later tick. Cost only (double reads of
  Inventory); no line check, amount or posting changes. Money: **truly harmless**.
- **Recommendation:** backlog row (e.g. ACC-ITEM-CACHE-FILL-CLAIM) plus a row in
  `docs/operations/hosting-and-go-live-requirements.md` gated on "more than one accounts instance": claim due rows with
  `SELECT … FOR UPDATE SKIP LOCKED` (or a lease column), and make `fillAdvanced` conditional
  (`WHERE item_cache_fills.filled_at IS NULL`) so a late writer cannot un-fill. Not needed for this merge.

## Not findings (checked)

- Phase 1 writes in `REQUIRES_NEW` (`ItemLineCheck.kt:48`): a later save refusal leaves a correct cache row (Inventory's
  real state), never a document.
- Client: answers naming an id not asked for → unreadable/503 (`InventoryItemsHttpClient.kt:57`); path company comes from
  the scope / `accounts_setups`, never a request (`ItemLineCheck.kt:63`, `ItemCacheFillJob.kt:59,67`); token scope pinned
  (`:134`).
- Handler parses before the books check, so a malformed event for a company without books parks rather than skips:
  stricter than the Define order, acceptable.
- Approval-time `index` is the stored line index including advance deductions (nulls), consistent with the incomplete
  check's indices.

## Re-check 1 (head `31535af74`, red `6080b0092`; read `git diff 6a8ff4549..origin/acc/acc-item-cache`)

### Verdict: MERGE

L1–L5 are closed honestly, and so are security LOW-1 and LOW-2. The fix adds no new problem. L6 stays a backlog row, as
agreed.

| Finding | Closed? | Evidence |
|---|---|---|
| L1 copy as new | **Yes** | `ItemLineCheck.unusableForCopy` (`ItemLineCheck.kt:111-120`) reads the cache only and marks an id unusable if it has no row or is STOCK (`fixedReason`), or is INACTIVE or blocked on the side (`changedReason`). `getValue` runs only after `fixedReason` is null, so the row exists. It feeds `Unusable.items` (`DocumentCopy.kt:103`) from both `copyUnusable`s: `ArDocumentRules.kt:642` (SALES) and `BillRules.kt:945` (PURCHASES). Both copy callers use them (`ArDocumentDraftService.kt:150`, `BillDraftService.kt:132`). `DocumentCopy.kt:189` `keep("itemId", …)` empties the item and adds `CopyWarning(line, "dimensions.itemId", DIMENSION_NOT_USABLE, id)`, so the removed item is **named**. **It cannot carry an unusable item:** the copy then goes through the normal create, where `requireOnSave` (`ArDocumentRules.kt:158`, `BillRules.kt:165`) still refuses UNKNOWN, STOCK, INACTIVE and BLOCKED with k=0. If the item changes between the copy check and the save, or the cache is behind, the result is a 422, never a stored line. Tests: `copyAsNewEmptiesAndNamesAnInvoiceItemNoLongerUsable` covers inactive, sales-blocked, STOCK and a stray (no row) id, each emptied and named with its line index; a usable item is kept and named; no inventory call is made. `copyAsNewEmptiesAndNamesABillItemNoLongerUsable` covers purchase-blocked and inactive being emptied, while a sales-blocked item stays on a purchase line. Both were red as a 422 at `6080b0092` (report). |
| L2 phase 1 without books | **Yes** | `ItemLineCheck.kt:64` returns before the inventory read and the upsert when `setups.find(scope) == null`; the save then refuses as before. The builder found that over HTTP `@AccountsEndpoint(books = LIVE)` already answers 409 `BOOKS_NOT_CREATED` first, so the 500 was not reachable through the API. The guard closes the gap below the endpoint. Tests: `aCompanyWithoutBooksGetsTheBooksRefusalAndNoItemRead` (API, AR and AP, no inventory call) and `phaseOneForACompanyWithoutBooksReadsAndWritesNothing` (red on the FK error). |
| L3 test gaps | **Yes** | `keptLinesAreCountedOnABillAnOnAccountDebitNoteAndAnOnAccountCreditNote` covers: bill purchase-blocked with X,X refused on line 1 and X alone giving 200; debit note INACTIVE, same; on-account credit note UNKNOWN on create and sales-blocked X,X refused on line 1 and X alone giving 200. Exact refusal bodies and names are asserted. |
| L4 KDoc | **Yes** | `ArDocumentRules.kt:603` is back above `requireNotWrittenOff`. |
| L5 widths | **Yes** | The Define table and "Build" note now say VARCHAR(16). V100 is unchanged (correct: no migration edit). |
| Security LOW-2 | **Yes** | `everyMalformedItemEventIsParkedAndWritesNoRow`: 11 malformed cases, each PARKED with `ITEM_EVENT_INVALID` and no cache row; no default fallback. |

**No new problem:**
- The `ItemLineCheck` constructor gained `setups`. It is wired by Spring (the whole accounts run covers the context: 4253/0 at `eeb45cd4e`) and by the test fixture.
- `Unusable.items` defaults to empty, so other copy users are unchanged.
- The copy check reads the cache only and makes no inventory call (asserted in the test).
- No migration change. The risk-check pins were reported unchanged (171/171; scope FULL, no pin complaint).
- One edge, accepted: a cache that is behind can let a copy keep an item Inventory has just deactivated. This is the same stale window as any save (Define §9; backlog ACC-ITEM-CACHE-LAG), not a new gap.
