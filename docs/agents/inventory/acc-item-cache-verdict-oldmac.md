# ACC-ITEM-CACHE Define: cross-lead verdict (old Mac)

Define read: BE `origin/docs/acc-item-cache-define:docs/agents/inventory/acc-item-cache-define.md`. Code and docs checked at
BE `origin/develop`, App `origin/develop` (`docs/design/specs/items.md`), workspace `docs/PRINCIPLES.md`,
`docs/process/workflow.md`. Read 2026-12-19. RISK (money paths: B/C save, submit, approval; accounts V100).

**Verdict: GAPS** (0 HIGH, 2 MEDIUM, 7 LOW). The design is sound; the two MEDIUMs are missing red tests for rules the
Define itself lists as done rows on a RISK slice. Both are Define edits (add tests to §5), no design change. After they
are added, READY without a second full read: only §5 needs re-checking.

## Questions 1–5

1. **No RLS:** claim verified. `git grep -il "ROW LEVEL SECURITY|ENABLE ROW|FORCE ROW|CREATE POLICY"` over
   `services/accounts-service` at `origin/develop`: no hit. Company scoping alone is safe here under D-16a's condition
   (every read via a tenant-owned repository, system repositories only list ids): PK `(company_id, item_id)`, FK to
   `accounts_setups`, save/approval reads from the caller scope, handler company from the envelope with the library's
   `check(scope.companyId == event.companyId)` (`InboxProcessor.kt:114-115`). Company-first everywhere except that H8's
   reader has no red test (M1).
2. **C4:** consistent with IT-5.4 (phasing out stays on new documents), IT-5.4a ("can't be **put** on bills / invoices"),
   IT-5.4b ("Saved documents keep it"), IT-7.3 (STOCK refused on B/C until INV-3, which names this Define) and ADR-018
   amendment item 4 (approval never depends on inventory-service: H7 is cache-only). STOCK cannot slip in: edit and
   copy go through the checked writers (A4/A5; STOCK refused always, also at submit/approval); recurring is journal-only
   and refuses `itemId` (`RecurringBodies.kt:125`); no import (journal CSV, SIE, OB, opening items) writes `item_id`;
   no B/C internal API exists (A22). The only path is a credit/debit line copying a posted source line (C5), with no
   money effect today. Blocks-at-approval is a lead reading, see L2.
3. **C5:** no bypass found. A client cannot name a free `creditedLineId`: the source is found with the caller scope,
   must be POSTED and of the same kind (`ArDocumentDraftService.kt:258-264`, `DebitNoteDraftService.kt` `createFromBill`),
   the line must be on that document (`NOT_ON_INVOICE` / `LINE_INVALID`), and `prepare` re-checks POSTED, same customer /
   supplier and line membership (`ArDocumentRules.kt:496-506`, `BillRules.kt:649-663`). `itemId` is refused on those
   lines (`ArDocumentRules.kt:641`, `BillRules.kt:938`), so the item is always the posted source's. Another company's
   line, a draft line or an unposted line is refused before the skip can apply.
4. **Old unknown ids:** safe. `item_id` is on no posting line (A2); posted documents are not changed; drafts are refused
   at save (H6) or at submit/approval (H7), so an unchecked id never reaches a new posting; credits against posted lines
   keep working (C5). One leak risk on display only: an old line may carry **another company's** item id (A24,
   hand-typed), which H8 must not name (M1).
5. **Fail closed:** yes. Save: a cache miss with inventory down is 503 before the save transaction, nothing stored
   (H6, done row 7, red test listed). Submit and approval never call inventory; a missing row is 422 `UNKNOWN`, so an
   id that was never checked cannot pass. Inventory down does not block approval of cached items (ADR-018 item 4).

## Findings

### MEDIUM

**M1 · §3 H8, §4 done row 10, §5: the cross-company case of the line answer's item name has no red test.**
Scenario: company B's draft or posted line carries company A's item id (possible today, A24: unchecked, hand-typed
values; H9 keeps them). If `DimensionNameReader` reads `item_cache` by `item_id` alone, B's answer shows A's item
number and name: a cross-company read on a new table in a RISK slice. H8's text says "for the response's company", but
nothing in §5 would fail if the builder writes it otherwise (`anotherCompanysItemIdIsRefusedLikeAnUnknownOne` covers
the save check, not the reader).
Fix: add `ItemLineCheckApiTest.aLineCarryingAnotherCompanysItemIdShowsNoName` (seed A's cache row, insert B's line with
A's id through the repository, read B's document: `dimensionNames.itemId` null; red today only if it asserts the
own-company case alongside it, e.g. B's own cached item named on another line). Also state in H8 that the reader is a
`@TenantOwnedRepository` method `(company_id, item_id = ANY(...))`.

**M2 · §3 H7, §4 done row 9, §5: the approval-time rules have no red tests on a normal (non-credit) draft.**
Done row 9 lists four rules; §5 tests only "uncached id refused at submit", "approval with inventory down", and the
credit-note case. Missing: (a) a draft saved with a NON_STOCK item whose type then changes to STOCK (allowed with
INVENTORY on, `inventory.md:933-937`) is refused `STOCK_ITEM` at submit **and** at approval; (b) a draft saved with an
ACTIVE item that is then deactivated, and one then side-blocked, still submits and approves (the C4 choice, which a
builder could easily "fix" the other way); (c) the AP side of C5 (debit note against a posted bill line approves after the
item changed). These are the rules the author asked to be checked most; without red tests the review cannot prove them.
Fix: add `ItemApprovalCheckApiTest.aDraftWhoseItemBecameStockIsRefusedAtSubmitAndApproval`,
`…aLaterDeactivationOrBlockDoesNotRefuseSubmitOrApproval` (guard: assert the name in the answer, as the others),
`…aDebitNoteAgainstAPostedBillLineApprovesAfterTheItemChanged`; add `ItemApprovalCheckApiTest` to the floor (it is).

### LOW

**L1 · §2 A20 / §8 C2: ref count.** V100 is free: every `refs/remotes/origin/*` (37 refs on this Mac after
`git fetch`) has accounts versions up to 99 only, SQL and Kotlin folders, no `V100__`. The Define says "100 refs"; fix the
number or say "every origin ref at <date>". H1's re-check at write time stays.

**L2 · §8 C4, §11: "not re-checking a later block at approval" is presented as settled by IT-5.4b, but IT-5.4b is about
deactivation only.** IT-5.4a says a blocked item "can't be put on" bills/invoices: entering, which supports the Define's
reading, and ADR-018 item 4 forbids an inventory **call**, not a cache check of `*_blocked`. So this is a lead decision
with a reason (a bill for goods already received must still be payable; the block stops new use), not a spec fact. Fix:
reword C4 to "lead decision, reason …, from IT-5.4a 'put on' + IT-5.4b by analogy", and keep the "BC re-check at posting
not verified" note. Not Jabran's: it changes no amount and follows the approved spec's wording.

**L3 · §3 H6 phase 2: the "already on the stored draft" exemption is keyed by item id, not by line.** A person can add a
**new** line with an INACTIVE or blocked item if another line of the same draft already carries it. Fix: either key the
exemption by stored line (lines keep ids on update?) or state that a draft already holding the item may take it again,
as a lead decision with a test.

**L4 · §3 H6 / H3: port and adapter not named.** PRINCIPLES 9–10 and the accounts pattern (`application/port/outbound/hr/
DepartmentDirectory` + `infrastructure/hr/HrDepartmentsHttpClient`) need `ItemLineCheck` to depend on an outbound port
(e.g. `application/port/outbound/inventory/ItemDirectory` with `InventoryUnavailable`) and the HTTP client to be its
adapter in `infrastructure/inventory/`. Fix: one sentence in H6 naming the port; add the port path to the risk-path row.

**L5 · §3 H4 / §10: a parked or lagging item event leaves the cache stale with no signal.** A parked
`ITEM_EVENT_INVALID` or a feed backlog lets a STOCK or INACTIVE change be missed: a line is accepted, and (for STOCK)
approved. No money effect today (item off posting lines), but INV-3 / ACC-STOCK-LINES must not rely on this cache alone.
Fix: one line in §9 for the window and the operator re-sync (clear `filled_at`), and an §10 row "INV-3 re-checks item
type at approval from its own source".

**L6 · §3 H1/H4: no tombstone.** Correct for now (INV-1 has no delete, spec IT-5.4b "never deleted"), but say so in H4:
a future delete event needs a contract change (a `DELETED` change value mapped to a refusing state), never a row delete.

**L7 · §5: small test gaps.** No purchase-blocked-on-a-bill case (only sale-blocked), and no `PHASE_OUT accepted on a new
line` case (done row 6 says it). Add both to `ItemLineCheckApiTest`.

## Other checks (no finding)

- **Feed:** library ack after inbox commit; H2 one upsert with `version <` guard makes feed/fill/miss-read order irrelevant
  (seq is insert order, A16); equal version is STALE; `itemId` = subject id checked; category events SKIPPED, not
  PARKED; no-books company SKIPPED and covered by the fill. Retention deletes only fully acked events (A15).
- **Tenant on events:** envelope company, system scope checked by the library; payload carries no company to trust.
- **Migration grants:** no DELETE/TRUNCATE, key columns not updatable; `DatabaseRoleTest` row listed.
- **Step-up and audit:** no new endpoint or person path, so no step-up row; cache writes are not business records; 503 save
  writes no audit or timeline row (done row 7). Fine.
- **Approval routes:** every B/C submit/approve path goes through the one `prepare` per side (`ArDocumentApprovalService`
  `:191,:384`, `ArDocumentDraftService:467`, `ApDocumentApprovalService:188,:368`, `ApDocumentWorkflowService:106`); H7
  must sit after the `WRITE_OFF` early return in `ArDocumentRules.kt:343` or skip write-offs (no lines with items).
- **Needs (P14):** Finance uses the ITEMS area (A23); the FINANCE → INVENTORY edge is pinned (A14). Fine.
- **Docs:** §7 list complete for BE; App words handed to the INV-1 App slice. Fine.
- **Jabran's decisions:** none treated as settled that is his; STOCK refusal is in the approved spec (IT-7.3, D-212);
  fail-closed save is inv-1-define L11; L2 is a lead call.
