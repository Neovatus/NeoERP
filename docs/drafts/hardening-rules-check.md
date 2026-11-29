# Rules check: Accounts hardening (BackEnd) — B2–B16, J2–J4

Written 2026-11-29 (paper only: no code, no Gradle, no stack). Code read at NeoERP-BackEnd `origin/main` `e4d60d7f`
(`git show origin/main:<path>`); budgets at `origin/accounts/budgets` `af2e2c26` (BE#27, 35 commits ahead, 207 files).
Paths below: `S` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts`, `T` = the same under `src/test`,
`M` = `services/accounts-service/src/main/resources/db/migration`. Inputs: `docs/PRINCIPLES.md`,
`docs/drafts/brief-accounts-hardening.md`, `docs/accounts-close-list.md`, `.review-channel/lead-decisions.md`
(D-99..D-111), `.review-channel/v2-trial-measures.md` lessons.

## 0. Up front

**Stack blockers (settle at G1):**
1. **Cut the branch only after BE#27 merges.** Budgets touches files this flow edits: `docs/database/db-design.md`
   (+39, V90 section), `T/delivery/http/journal/ChartReplaceWithJournalsTest.kt`, `T/delivery/http/journal/JournalApiHarness.kt`,
   `S/application/service/report/export/job/ExportJobWorker.kt`, `S/application/service/approvallimits/OwnerOwnPaths.kt`.
   Budgets does **not** touch `AuditOutboxJdbcAdapter` / `AuditOutboxDispatcher` (it only adds audit rows through
   `AccountsAuditWriter`, so more volume for B3, no file overlap) and does not use `StepAuthority` (no B5 overlap).
2. **Migration numbers:** accounts **0**; user-service **1** (J3 only). Ask the old-Mac lead for one user-service
   number after budgets' user V56 (the spare "user V57" is held for budgets; do not assume it).
3. **Release flags:** nothing new is released. B4's stack test needs the Allocations add-on on in the test company
   (the allocations seed runs Kystgruppe and Sialkot); budgets' `FINANCE.BUDGETS` is irrelevant here.
4. **Demo data the API tests need (write it in the engineer stage and run it there, lesson approval-limits-s5 #1):**
   B4 a rule whose journal passes 1 000 lines (targets × posting groups); B5 one submitted journal whose open steps
   need more distinct free people than exist (contributors excluded); B15 overdue AR/AP items (no seed sets a past
   `dueDate` today: `scripts/seed-demo-accounts.sh:328` sends `dueDate: null`); J2 an opening-items file larger than
   one batch (`APPROVAL_BATCH = 200`, `S/.../subledger/openingimport/OpeningItemImportService.kt:1082`; the demo CSVs
   have 8 and 6 rows), so ≥ 450 rows; B10 an invoice with a posted credit note (the `DEMO-DR CREDIT NOTE` seed,
   `seed-demo-accounts.sh:386`, may do; check).
5. **B3 on the stack** needs a way to make sends fail: stop the audit-service container and run with a low
   `accounts.audit.outbox.max-attempts` (new property). Check the compose file passes an env override to
   accounts-service before the engineer starts; if not, the stack test uses the default N and a poison row instead.

**Already fixed (proof, no change):** B13 (whole row), B6 part 2, B8 `HAS_JOURNALS details.count`, B15 free-value
slot check and export-job lock eviction. **Move out of this flow (not Accounts):** B8 "S0 REPEATABLE READ snapshot"
(org-service V29, `docs/backlog.md:17,20`), B15 company-deleted event (org → accounts, `backlog.md:23`).

**Points for Fable (judgement, money/rights):** J2 (background approval under the starter's authority), J4 (split
rule, rounding, no zero-balancing yet), B3 (parking an audit event: N and outage behaviour). **Points for Jabran:**
none required. J4 goes to him only if the lead or Fable wants inter-branch zero-balancing lines now (I propose not).

**Suggested shape:** B2–B16 + J2 + J3 fit one direct flow in two passes (A: B2–B9, B14, B15 money/audit/tests;
B: B10–B12, B16, J2, J3 contract). **J4 is size L and touches every settlement builder: run it as its own flow**
(lesson be-fixes #1: a change across every path is its own flow; own-journal-switch #2: one shared rule + one
table-driven test).

## 1. Rows

### B2 Bank-evidence uploads run `requireLive` outside a transaction — OPEN
- **Today:** `S/application/service/payables/supplier/SupplierBankEvidenceService.kt:78` and
  `S/application/service/receivables/customer/CustomerBankEvidenceService.kt:68` call `AccountsWrites.requireLive`
  bare; it calls `setups.findForShare` (`S/application/service/accounts/AccountsWriteSupport.kt:84-95`), which is
  `@Transactional(MANDATORY)` (`S/infrastructure/persistence/jdbc/AccountsSetupJdbcAdapter.kt:29-31`) → 500 on the
  real service. The spreading twin was fixed in `6a29e6fb` (`tx.execute { requireLive }`, plus test wiring
  `T/support/TxMandatorySetups.kt`). Where-else sweep: the only three evidence services are these two and the fixed
  spreading one; the other 119 `requireLive` callers sit in `@Transactional` / `tx.execute` code (files without
  either are helpers called from transactions: `AccountsWriteSupport`, `AllocationRunCore`, `NewAccountRules`).
- **Why tests missed it:** `T/delivery/http/payables/BankEvidenceFileTest.kt:84-85` and the harnesses
  (`PayablesApiHarness.kt:172`, `ReceivablesApiHarness.kt:145`, `OpeningImportApiHarness.kt:188`) pass the bare
  `h.setups`.
- **Fix:** wrap the early check in `tx.execute` (as spreading), and re-check inside `insertRow`'s transaction so a
  chart replacement can't slip between check and insert (the doc comment of `requireLive` says "inside the write's
  transaction"). Wire `TxMandatorySetups` into the four harness spots.
- **Test (red first):** supplier and customer upload with `TxMandatorySetups` wiring → today
  `IllegalTransactionStateException` (500), after 201. **Size S:** 2 main + 4 test files. **Migration:** 0.

### B3 Audit outbox claim never counts attempts; no parking — OPEN
- **Today:** `S/infrastructure/persistence/jdbc/AuditOutboxJdbcAdapter.kt:63-90` claim only moves `next_attempt_at`;
  only `markFailed` adds (`:115`). A crash during a send (lease expires, `AuditOutboxDispatcher.kt:46-47`) is never
  counted, so a poison row loops for ever. Dispatcher: `S/application/service/audit/AuditOutboxDispatcher.kt`
  (backoff 5 s → cap 5 min, "never dropped"). Sender returns false for every failure
  (`S/configuration/audit/AuditEventHttpSender.kt:84-89`). Table: `M/V6__a0_baseline.sql:327-349`, `status
  VARCHAR(20)`, **no CHECK** on status → `PARKED` needs no migration; index `(status, next_attempt_at)` serves it.
- **Pattern to copy (the backlog's "like the domain-events feed"):** producer counts at claim
  (`shared/domain-events/.../producer/jdbc/JdbcFeedStore.kt:64`), parks (`:92`), gauge
  `neoerp.events.delivery.parked` (`ProducerMetrics.kt:72`), operator replay (`ProducerPorts.kt:93`); consumer
  `MAX_ATTEMPTS = 10` (`InboxProcessor.kt:183`).
- **Decision (proposed):** count at claim (`attempts = attempts + 1` in the claim UPDATE; `markFailed` stops adding);
  at claim time a row with `attempts >= max` is set `PARKED` instead of leased, with `log.error` naming the event id
  (never the payload) and a gauge `accounts.audit.outbox{status=pending|parked}`; `max` =
  `accounts.audit.outbox.max-attempts`, default **20** (≈ 1 h 40 m of the existing backoff), so an ordinary
  audit-service restart never parks. A parked row is **never deleted**: the outbox row is the durable record; replay
  is an operator step (runbook SQL `status='PENDING', attempts=0` in `docs/operations`; an endpoint later). Sources:
  dead-letter after N deliveries (Azure Service Bus MaxDeliveryCount, SQS redrive maxReceiveCount — concept only);
  NO bokføringsforskriften / SE BFL behandlingshistorik and PK record-keeping want a complete change trail, which
  parking-not-dropping keeps; the alert (G2/G3) is what makes it safe. **Fable:** confirm N and that a long outage
  parking rows (then replayed) is acceptable vs. counting only lease expiries (would need a second counter column =
  1 migration).
- **Test (red first):** `T/application/service/audit/AuditOutboxTest.kt`: claim twice without a result → attempts 2
  (today 0); a row at max is parked, not returned, gauge 1; a failed send counts once, not twice. Fakes of the port:
  `AuditOutboxTest.kt`, `SetupTestHarness.kt`; context: `AccountsServiceContextTest.kt` (run it, it wires the
  dispatcher). Stack: blocker 5. **Size S–M:** port + adapter + dispatcher + 1 metrics class + runbook + go-live row;
  ~3 main, 3 test files. **Migration:** 0. **Overlap:** budgets adds audit volume only.

### B4 Allocation journals: 1 000-line ceiling — OPEN
- **Today:** one limit in three places: `JournalDraftService.MAX_LINES = 1000` (`S/application/service/journal/JournalDraftService.kt:925`,
  check `:844`); the engine reads `journal_types.max_lines` (`S/application/service/posting/PostingValidator.kt:164-167`,
  `DEFAULT_MAX_LINES = 1000` `:896`; JV row 1000 in `M/V10__a1_journals.sql:35`, column CHECK 2..100 000 `:28`);
  allocations reuse it (`S/application/service/costallocation/AllocationSupport.kt:93`, refusal
  `AllocationComputer.kt:69-72`, contract value `maxLines` in `delivery/http/costallocation/AllocationJson.kt:645`,
  flow read `AllocationFlowService.kt:387`). AD-34 says "a higher limit for this origin".
- **Decision (proposed):** a per-origin limit in code, not a new journal type and not a DB change: allocation-origin
  journals (the draft carries `AllocationDraftOrigin`, `AllocationRunCore.kt:258`) get **5 000**; every other JV stays
  1 000. The draft check and the engine both take the origin's limit (engine: `max(type.maxLines, originLimit)` only
  for the allocation origin). 5 000 not 10 000 because A1 posting is already slow (G1: p95 251 ms vs 150) and one
  posting holds its locks for all lines; the engineer measures a 5 000-line post on the stack before review
  (lesson approval-limits-s5 #2) and lowers it if lock time is bad. Concept: SAP's classic FI document stops at
  999 items and splits; we keep AD-34's one journal per rule and month and raise the cap instead.
- **Test (red first):** a rule producing 1 001 lines previews/runs (today `ALLOCATION_TOO_MANY_LINES`), 5 001 refused
  with `max: 5000`; a manual JV of 1 001 lines still refused. Check the journal detail/list and export read paths
  with 5 000 lines (no paging on lines today: note for the App). **Size M:** ~6 main (draft service, validator +
  caller, AllocationSupport, Computer, Json), contract `docs/api/accounts-allocations.md` examples, tests in
  `T/.../costallocation`. **Migration:** 0.

### B5 "Nobody can finish this approval" across steps — OPEN (read only)
- **Today:** the per-step read `StepAuthority.gaps` (`shared/approval-model/src/main/kotlin/com/neovatus/approval/StepAuthority.kt:191-205`)
  checks each open step alone; readers `S/application/service/journal/JournalReadService.kt:187-231`,
  `S/application/service/subledger/SubledgerApprovals.kt:514-547`, `S/application/service/spreading/SpreadingApprovals.kt:335,384`.
  The joint search already exists: `KeepLaterStepSolver.canFill` (`shared/approval-model/.../KeepLaterStepSolver.kt`,
  exact search, bands ≤ 3 steps; distinct people incl. stand-in "for" person, one Owner's-own at most).
- **Decided, keep:** AL-6 is **not** switched off when a later step is stuck (contract
  `docs/api/accounts-approval-limits.md:107-112`, API test F2/T2 2026-11-28). So the free approver still gets
  `APPROVAL_KEEP_LATER_STEP`; B5 only adds the early read.
- **Fix:** `StepAuthority.canFinish(approval, deciders, rules, onDate, ownerSelfAllowed)` =
  `canFill(open steps' allOptions, taken = used set, ownerSelfTaken = approval.ownerSelfUsed)`, plus the largest
  number of steps fillable at once (for "add n people"). Additive field on every `approval` read, e.g.
  `approval.finish: {possible: false, code: "NOBODY_CAN_FINISH", openSteps: 3, fillableAtOnce: 2}` — counts only,
  never names (SR-M3). Journals, payments/refunds/bills/invoices (subledger), spreading.
- **Test (red first):** table-driven in `shared/approval-model` (3 steps, 2 free holders, contributor excluded,
  stand-in pair, Owner's own once) + one API test per reader family. **Size M:** 1 shared + 3 readers + 3 DTO
  mappers, contract §10.6, fixtures. **Migration:** 0. Budgets has no step model (no overlap).

### B6 Spreading audit gaps — PART FIXED
- **SKIP for a move that starts skipped — FIXED:** `auditSkippedAtApproval` at first approval
  (`S/application/service/spreading/SpreadingApprovalService.kt:176`) and change approval (`:372`, FC-49); dimension
  fix writes SKIP on the new id (`SpreadingActionsService.kt:525`, `SpreadingScheduleService.kt:448-467`
  `skippedOnInsert`); catalogue `docs/security/audit-catalogue.md:140`.
- **Dimension fix / reversal re-insert of a `WAITING_POST_AGAIN` run without a row for the new id — OPEN:** dimension
  fix `SpreadingActionsService.kt:505-523` re-inserts failed and already-waiting runs on new ids; only SKIP statuses
  get a row (`:525`), `DIMENSION_FIX` lists run numbers only (`:533`). Reversal `:291-297` inserts the waiting run;
  the `REVERSE` row (`:302-309`) carries only the old `runId`.
  **Decision (proposed):** "REVERSE" is the wrong verb at the fix (nothing is reversed there). Write a run row on
  each new `WAITING_POST_AGAIN` id with the existing "a run waits" action `SKIP`, `runStatus: WAITING_POST_AGAIN`,
  `atDimensionFix: true` (widen `skippedOnInsert`'s filter for this call); on the reversal add `newRunId` to the
  REVERSE payload. Catalogue row updated.
- **History `POSTED_AGAIN` lacks `laterFiscalYear` — OPEN:** the audit row has it (`:395`), the History event map
  does not (`:401-402`). Add it (additive, D-99 style).
- **Tests (red first):** dimension fix on a failed run → one SPREADING_RUN row with the new id; reversal payload has
  `newRunId`; History item carries `laterFiscalYear`. **Size S:** 2 main files + catalogue + contract
  `docs/api/accounts-spreading.md` History example. **Migration:** 0.

### B7 Draft journal lines get a new id on every save — OPEN
- **Today:** `JournalDraftService.kt:786-815` (`Checked.lines`: `id = UUID.randomUUID()`, `lineNo = i + 1`); the
  adapter deletes and re-inserts all lines (`S/infrastructure/persistence/jdbc/JournalJdbcAdapter.kt:235-237`). Input
  `DraftLineInput` (`S/application/service/journal/JournalModels.kt:50-59`) has no `id`. `UNIQUE (journal_id, line_no)`
  (`V10:185`); nothing references `journal_lines.id` by FK.
- **Decision (proposed):** the PUT line takes an optional `id`; an id that belongs to this draft is kept, an unknown
  id is treated as a new line, a repeated id in one body is 400 `VALIDATION`. `lineNo` = the line's position (1..n,
  as today), so it is stable while the order is; identity is the id. Keep delete + insert (same ids), no migration.
  Concept: BC keeps a line's Line No. across edits; we keep the id. Other draft makers (allocations, recurring, SIE,
  import: 7 call sites) pass null → unchanged.
- **Test (red first):** create a draft, PUT the same lines echoing ids → same ids (today new); reorder → ids follow
  the lines, `lineNo` follows position. **Size S–M:** model, `JournalBodies`, service, adapter (`updateDraft` keeps
  ids), contract `docs/api/accounts-a1.md` PUT, App follow-up. **Migration:** 0.

### B8 Missing tests and examples — MIXED
| Item | State | Proof / fix |
|---|---|---|
| `BOOKS_NOT_LIVE` hint order | OPEN | `T/delivery/http/journal/JournalReadApiTest.kt:244-273` covers PLATFORM, PERMISSION, JOURNAL_STATE, CONTRIBUTOR, CONTROL_POSTING, not BOOKS_NOT_LIVE; needs a not-live books fixture in `JournalApiHarness` (budgets edits that file: after merge). |
| `HAS_JOURNALS details.count` | **FIXED** | `T/delivery/http/journal/ChartReplaceWithJournalsTest.kt:48` asserts `{count: 2}` and `:55` 1. |
| Invoice `LINE_INCOMPLETE` taxCode HTTP test | PART | `T/delivery/http/receivables/InvoiceDraftApiTest.kt:119-120` asserts the code only; add `details.lines == [{index 0, missing [taxCode]}]` and a fixture. |
| `OB_ACKNOWLEDGE_REQUIRED` example | OPEN | only text (`docs/api/accounts-ob-import.md:214,320`) and `ObImportApiTest.kt:151`; no fixture under `docs/api/fixtures/app/accounts/`. Add an exact real answer (FC-41). |
| Add-account `dimensionRules` fixture | OPEN | no `POST /accounts` fixture (fixture folders: actions, allocations, approval-limits, dimension-rules, journals, payments, refunds, spreading, strict); App compares to doc text. |
| S0 REPEATABLE READ snapshot | **MOVE** | `backlog.md:17,20`: org-service V29 company facts, not Accounts. Move to core/org. |
Size S (tests + 3 fixtures). Migration 0.

### B9 Flaky `DimensionSetConcurrencyTest` — OPEN
- **Today:** `T/infrastructure/persistence/dimension/DimensionSetConcurrencyTest.kt:48` waits 30 s per future; 8
  threads × 100 rounds; barrier 10 s inside the transaction (`:43`).
- **Fix:** a real deadlock surfaces as a Postgres error within `deadlock_timeout` (1 s default), not a hang, so a
  generous per-round wait (e.g. 120 s) hides nothing; keep the barrier outside the transaction or give it the same
  wait; keep 8 threads ≤ pool. Test-only; proof = the targeted run passes 5 times in one job (no "red first").
  **Size S**, 1 file. **Migration:** 0.

### B10 Sales-invoice list `creditedTotal` — OPEN
- **Today:** detail only (`S/delivery/http/receivables/ReceivablesJson.kt:148`); list `documents` (`:72-96`) has
  `writtenOff` from a subquery (`S/infrastructure/persistence/jdbc/ReceivablesReadJdbcAdapter.kt:169-173`,
  `ArDocumentRow` `S/application/port/outbound/receivables/ReceivablesReadRepositories.kt:72-78`).
- **Decision:** send it (the contract accounts-b §7.5 shows it on every row; BC/NetSuite lists show applied credit):
  same subquery shape as `writtenOff` (posted credit notes against the document), no N+1. Where-else: check the
  bill list vs accounts-c (debit notes) and list it, don't widen silently.
- **Test (red first):** list row of an invoice with a posted credit note has `creditedTotal` (today missing). **Size
  S:** 4 files + contract example + fixture. **Migration:** 0.

### B11 Periods as ISO beside the name — OPEN (largest contract row)
- **Today:** names are built in English at year creation (`S/domain/calendar/FiscalCalendar.kt:112`, `"Jan 2026"`).
  Partly there already: journal `PeriodDto` has `number` and `fiscalYearCode` (detail only,
  `S/delivery/http/journal/dto/JournalDtos.kt:29-40`); the fiscal-year endpoint has `number`, `startDate`, `endDate`,
  `isAdjustment` (`S/delivery/http/fiscalyear/FiscalYearController.kt:28-40`). Name-only strings elsewhere: spreading
  `lastDetail`/`postedIn`/History (`SpreadingActionsService.kt:311,401`, `SpreadingRunPoster.kt:248-253`), allocations
  (`AllocationComputer.kt:156-159` own English months), recurring (`RecurringMonthFormat.kt:50-51`), scheduled
  reversals, year-end, receivables period controller (~40 files mention a period name).
- **Decision (proposed):** "ISO" = ISO-8601 dates. Every period object gets `startDate`, `endDate`, `isAdjustment`
  (+ `number`, `fiscalYearCode`) beside `name`; every name-only string gets a sibling `…PeriodStart` (`YYYY-MM-DD`).
  The App words a regular period from `startDate` (localised month + year) and an adjustment period from `number` +
  `fiscalYearCode`. Works for non-calendar fiscal years (period 1 = July). Concept: SAP and D365 key a posting period
  by fiscal year + period number and the UI localises; we add the date so the App needs no calendar. Stored history
  rows (spreading events' details JSON) keep their English name; new rows carry the date.
- **Test:** one table-driven contract test over the endpoints that send a period (shared `PeriodRefJson`), red today
  on the missing keys. **Size L:** ~12–15 files + contract docs + fixtures. **Migration:** 0. Do it in pass B; if the
  plan shows > 15 files, cut to journals, periods, spreading, allocations and list the rest as a row.

### B12 Journal detail: caller's roles on `actions.post` — OPEN
- **Today:** the detail sends only `youCreated` (`S/application/service/journal/JournalReadService.kt:122`,
  `JournalDtos.kt:625,744`); the per-role words exist only on the refusal (`JournalPostingService.kt:153-161`,
  `JournalApprovals.kt:460-466`, roles from `JournalPolicy.contributorRoles` `JournalPolicy.kt:63`).
- **Fix:** add `roles` (same values as the refusal's `details.roles`) to `actions.post` and `actions.approve` when
  `blockedBy` is `CONTRIBUTOR`; absent otherwise. One helper shared with the refusal.
- **Test (red first):** writer+submitter's detail shows `actions.post.roles = [WRITER, SUBMITTER]` (today absent).
  **Size S:** 3 files + contract `accounts-a1.md` + fixtures `journals/detail/200-submitted-own.json` etc. **Migration:** 0.

### B13 Company default sales and purchase tax code — FIXED (BE)
- `e637ea0a` (AC418 BE-1..BE-3, on `main`): `tax_codes.default_for` + `tax_pack_defaults` (Java migration "V78",
  `S/infrastructure/persistence/pack/Pack2026_5TaxDefaults.kt:6-40`), rule `S/domain/tax/CompanyTaxDefaults.kt`,
  seeded from the pack's standard domestic code (`BooksCreator.kt:149-152`, `packs/2026.5/tax-defaults/adoption.sql`),
  PATCH `defaultFor` (`TaxCodeService.kt:488-505`), contract `docs/api/accounts-a0.md:692-702`, tests
  `T/delivery/http/taxcode/TaxCodeApiTest.kt`. Only the App side remains (close list A9). Close-list row stale: mark
  done. Size 0.

### B14 `approval.periodNotice` — DECIDE: drop
- **Today:** set only in `JournalReadService.kt:234-235` (open approval and period not OPEN); always `null` for
  subledger and spreading (`SubledgerApprovals.kt:555`, `SpreadingApprovals.kt:396`); every fixture has `null`; the
  only test sets the period by SQL (`T/.../journal/JournalApprovalStepsTest.kt:226`). No real path reaches it: close
  is blocked by waiting journals (`S/application/service/period/check/A2CloseChecks.kt:56-68`, BLOCK 10
  `SUBMITTED_IN_PERIOD`), and lock follows close. The App builds its notice from `period.status`.
- **Decision (proposed):** drop it from the DTO, contracts (`accounts-a1.md:796,817`, `accounts-approval-limits.md:829`),
  fixtures and `index.json`; the test asserts `period.status` instead. One source for one fact; App has no field
  (dropping a key it ignores is safe). **Size S.** **Migration:** 0.

### B15 Small tidy batch — MIXED
| Item | State | Proof / fix |
|---|---|---|
| Report `branchId`/`costCentreId` params | OPEN | `S/delivery/http/report/ReportController.kt:47-48,84-85` still declare them though filters read the map (`:55-63`). Remove the params (keep the names in the map). |
| Free-value slot check | **FIXED** | `S/application/service/report/ReportReadModel.kt:728-733` (SB2d-4 L6: other slot's value → 404). |
| Chart-preview `journals` count | OPEN | `S/delivery/http/setup/dto/SetupDtos.kt:329-336` has no count; `ChartReplaceService.kt:94` already counts. Add `journals` (non-blocking). |
| Company-deleted event | **MOVE** | org-service emits none (`backlog.md:23`); cross-service, core/org row. |
| Export-job lock eviction | **FIXED** | `S/infrastructure/persistence/jdbc/ExportJobJdbcAdapter.kt:296-334` discards the connection when unlock fails. |
| Demo data with overdue buckets | OPEN | no seed sets a past due date (blocker 4). Add dated items (or an opening-items CSV with old due dates) to the demo seed; run it on the stack in the engineer stage. |
Size S. Migration 0.

### B16 Docs — OPEN
- **db-design:** Accounts headings exist for V65, V70/V71, V72, V74, V76, V79, V80, V82, V83, V88, V89
  (`docs/database/db-design.md`); **missing: V63, V64, V66 (inline line 925 only), V67, V68, V69, V81, V84, V85,
  V86, V87** (11). V90 is written by budgets (`+### Accounts V90 budgets`): don't touch it.
- **Contract headers still "draft / not built" though built:** `accounts-a3.md:3-4`, `accounts-h-se.md:3-4`,
  `accounts-b.md:3-4`, `accounts-c.md:3-4`, `accounts-opening-items-import.md:5` ("app not built"),
  `accounts-packs-2026-2.md`, `accounts-packs-2026-3.md` (roadmap rows 4, 6, 8 in `docs/drafts/accounts-roadmap.md:57-61`).
- **Go-live rows** (`docs/operations/hosting-and-go-live-requirements.md`): none for A1 speed, audit lag or AR/AP
  control-difference alerts (only ERP-Q3 invariants, `:135`). Add three rows (G1, G2 with B3's gauge, G3).
- **Size M (docs only).** Migration 0. Sonnet-sized.

## 2. Lead decisions J2–J4 (proposed, with sources)

### J2 Opening items "Approve all" as a server-driven background run — YES (Fable check)
- **What exists:** the run row has everything a worker needs: status incl. `PAUSED_NO_RIGHT`, counters, cursor
  `last_row_no`, failed/skipped lists (`M/V34__opening_item_imports.sql:103-137`), a claim lease `claim_id` /
  `claimed_until` (`M/V38__opening_import_run_claim.sql`), one active run per company and side, an action id for
  status/realtime (`OpeningItemImportService.kt:747`, `OpeningImportJson.kt:125-126`). Today the App sends each batch
  of ≤ 200 (`:1082`).
- **Decision:** the start call answers at once with the run and its `actionId`; a scheduled worker (the allocations
  bulk/job pattern) claims RUNNING runs whose lease is free and posts the next batch through the same per-item
  approval, then releases. The "next batch" call stays (idempotent: returns the run; a live claim is 409
  `APPROVAL_RUN_ACTIVE`, as today) so older Apps keep working. **Authority:** items post as the person who started;
  before each batch the worker re-reads that person's right and membership from user-service (the existing
  decide-roles read) — lost right → `PAUSED_NO_RIGHT` (existing status), never a system approval; the two-person rule
  per item is unchanged. Sources: SAP background jobs and BC job queue run under the scheduling user's identity and
  re-check authorisation at run time; D365 batch jobs likewise (concepts). **Migration:** 0 (a cross-company scan of a
  small table; no new index needed). **Size M:** worker + service split + contract `accounts-opening-items-import.md`
  + App follow-up. **Fable:** confirm the per-batch right re-check is enough vs. a stored delegation.

### J3 Split `ACCOUNTS.DIMENSIONS.MANAGE` — YES
- **Today:** one code for projects and free dimensions (`S/configuration/security/AccountsPermissions.kt:151`; 15
  endpoints in `S/delivery/http/dimension/DimensionControllers.kt`), granted to Owner and Finance Manager only
  (`services/user-service/src/main/resources/db/migration/V44__accounts_dimensions_codes.sql:4-8,42`). Spec AC-DIM §2
  (approved) wants Accountants to create projects.
- **Decision:** new `ACCOUNTS.PROJECTS.MANAGE` (add, edit, deactivate, reactivate project values) for Owner,
  Finance Manager **and Accountant**; project endpoints accept either code (`anyOf`). `DIMENSIONS.MANAGE` keeps free
  dimension definitions, slots and cost centres (cost centres carry budget and approval meaning, D-111/budget rights
  per cost centre). Sources: D365 separates "maintain financial dimensions" from dimension values; SAP separates
  project creation (PS) from controlling master data (cost centres); BC has separate Dimension and Dimension Value
  permissions; NetSuite has a Projects permission apart from accounting lists (concepts). **Migration:** 1
  user-service (code + grants + `role_versions` rows, the V41/V43/V44 pattern; edited role copies show "update
  available"). **Tests:** `UserRouteRuleParityTest`, `ModuleFeatureCatalogTest` pin, `AccountsAuthorizationTest`,
  a role-template migration test (lesson allocations #4: name the packages owning cross-cutting coverage tests in
  the merge set). **Size M.** Not Jabran's: the spec already approved the right.

### J4 Branch and dimensions on clearing control lines — YES, own flow (Fable check)
- **Today:** a settlement's control line takes the header's branch (`ReceiptPostingService.kt:193`
  `defaultBranchId = locked.branchId`; payments `PaymentRules.kt:415-423`) and copies the open item's dimensions only
  when exactly one item is cleared in full (FC-55, `PaymentRules.kt:418,478-489`, `BillRules.kt:76,514`,
  `RefundDimensions.openItem`). A receipt in branch A clearing a branch-B invoice leaves AR by branch not netting to
  zero; a payment clearing several invoices drops their projects (`backlog.md:470,641`).
- **Decision (proposed):** one shared rule for every settlement (receipt, payment, customer/supplier refund, credit
  and debit note allocation, write-off, advance deduction): **one control line per cleared open item**, amount = the
  amount allocated, carrying that item's own control line's branch and dimension set (if the item's control line was
  itself split, split proportionally with largest-remainder rounding to the minor unit, remainder to the largest
  part); the on-account rest takes the header's branch and dimensions; the bank/cash line keeps the header's branch
  (where the money moved); settlement P&L lines (discount, write-off, later FX) follow their item proportionally.
  **No inter-branch zero-balancing lines now:** in our model a branch is a dimension of one legal entity (RULES §7/§8:
  a franchise with its own agreement is its own company), and no NO/SE/DK/PK rule requires a balance sheet per
  branch; zero-balancing (SAP document splitting's zero-balance clearing, D365 "balancing financial dimension") stays a
  later company setting. Concepts: SAP New GL document splitting (passive split of clearing lines by the invoice's
  segment); D365/BC settlement keeps the open entry's dimensions. Money invariant added: per (party, open item) the
  control lines net to the item's open amount per branch and set. **Migration:** 0 (lines already carry branch and
  set). **Size L:** ~6 posting builders + shared rule + refund/advance paths + invariants + table-driven test
  (one per settlement kind × {one item, many items, partial, on-account rest, split item}). **Fable:** rounding rule,
  bank line not split, no zero-balancing. **Jabran:** only if zero-balancing lines are wanted now.

## 3. Summary
| Row | State | Size | Migration |
|---|---|---|---|
| B2 | open | S | 0 |
| B3 | open | S–M | 0 (1 only if Fable wants a separate crash counter) |
| B4 | open | M | 0 |
| B5 | open | M | 0 |
| B6 | part fixed (SKIP at approval) | S | 0 |
| B7 | open | S–M | 0 |
| B8 | part fixed (HAS_JOURNALS); S0 moved | S | 0 |
| B9 | open | S | 0 |
| B10 | open | S | 0 |
| B11 | open | L | 0 |
| B12 | open | S | 0 |
| B13 | **fixed** (e637ea0a) | — | — |
| B14 | decide drop | S | 0 |
| B15 | part fixed (slot check, lock eviction); company-deleted moved | S | 0 |
| B16 | open | M (docs) | 0 |
| J2 | yes | M | 0 |
| J3 | yes | M | 1 user-service |
| J4 | yes, own flow | L | 0 |

Brief: unclear or missing — the brief lists B13 and part of B6/B8/B15 as open though they are fixed on `main`; the
"S0" test and the company-deleted event belong to org-service; J4 is larger than a fix batch.
