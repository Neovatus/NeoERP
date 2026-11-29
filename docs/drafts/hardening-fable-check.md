# Fable check: Accounts hardening — J2, J4, B3

Written 2026-11-29 (paper only: no code, no Gradle, no stack). Judges three points of
`docs/drafts/hardening-rules-check.md` (commit `bd16e50`). Code read at NeoERP-BackEnd `origin/main` with `git show`.
`S` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts`.

| Point | Verdict | Key change |
|---|---|---|
| J2 background "Approve all" | **APPROVE WITH CHANGES** | Three-way right check (yes / no / can't tell); resume is a human act; the worker builds a full caller, no bypass path |
| J4 clearing control lines | **APPROVE WITH CHANGES** | Split by remaining open amount per part; manual allocation and undo must post a reclass journal (changes contract C-23); per-part data must be readable from posted lines |
| B3 audit outbox parking | **APPROVE WITH CHANGES** | Count at claim, no migration, but park only when attempts ≥ 20 **and** the row is older than 72 h; alert separately from parking |

**Needs Jabran:** one item, J4 §2.3: a manual allocation between different branches or dimension sets will post a
small journal, which changes the decided rule C-23 ("allocation posts nothing in the base currency"). Nothing else.

Law section numbers below are from memory; check the section text before quoting them in a contract or a user guide.

---

## 1. J2 — background worker approves under the starter's authority

**Verdict: APPROVE WITH CHANGES.** No stored delegation.

### 1.1 Why the concept is right
- **It is the design already approved.** Contract `docs/api/accounts-opening-items-import.md` C-26 and C-28 (★ D-162,
  D-167) say: the run is executed by the approval job, it acts as the person who started it, "rights are read fresh at
  every batch", and a lost right pauses the run. The synchronous loop (row B-1) was a build shortcut. `PAUSED_NO_RIGHT`
  exists in the schema and the enum but no code sets it today.
- **Industry concept.** SAP background jobs run under a step user and authorisations are checked for that user when the
  job runs. D365 batch jobs run as the "run by" user with that user's security. BC job queue entries run with the
  permissions of the user who set them ready. Oracle scheduled processes run as the submitter. In all of them a job
  never gains rights the person lacks, and it fails or stops when the right is gone.
- **Segregation of duties is kept.** Each item still goes through the ordinary approval in its own transaction, so
  the two-person rule, contributor skip, period checks and numbering are unchanged. The approver is a named person on
  every document (C-28: never `system`).
- **Per-batch re-check vs stored delegation.** A stored delegation is a copy of a right. It can outlive the right, it
  needs its own revoke path, and auditors treat standing delegations as a control weakness. The run row is already a
  narrow, one-time mandate (who, when, which import, how many items, the difference and its reason). A live re-read
  before each batch of ≤ 200 items takes away a lost right within about one batch, which is at least as fresh as an
  access token today. Per-batch is enough; per-item would add one user-service call per item for no real gain.

### 1.2 Changes (all required)
1. **The worker builds a full caller, no bypass path.** `ReceivablesCaller` (and the payables twin) is built from a
   fresh user-service answer: the codes held, the user id (`actorUserId`), `platform = false`. The item approval then
   runs the ordinary code and every `caller.require(...)` inside it tests real, current codes. No "worker may do
   anything" caller. The Company Owner check keeps using `CompanyOwnerLookup` per batch, as `approve()` does today
   (`S/application/service/subledger/openingimport/OpeningItemImportService.kt:691-693`).
2. **The re-check covers what a request passes before it reaches the service,** because the worker skips the gateway:
   user enabled, membership active in the run's company, the approve code, company active and Accounts entitled
   (RULES §3 chain), and for an Owner's-own run that the starter is still Company Owner. The Owner's-own switch itself
   stays "checked at the start only" (decided, OJ-13).
3. **Three outcomes, not two.** Right confirmed → post the batch. Definite "no" → `PAUSED_NO_RIGHT` with
   `paused_reason` naming which check. **Cannot tell** (user-service down, timeout, 5xx) → post nothing, leave the run
   `RUNNING`, try again next tick. Never pause on an outage (it states something untrue) and never post on one.
4. **Resume is a human act.** The worker never moves `PAUSED_NO_RIGHT` back to `RUNNING`. A right that comes back
   weeks later must not start postings by itself. The starter calls approve again (the existing call), the request
   guard checks the right, the run goes back to `RUNNING`. Anyone holding the approve code can cancel (already so,
   `:886-893`); nobody else can take over a run.
5. **The start call carries every session-bound check,** because the worker has no session: a platform or
   Enter-company session can never start a run (D-90: an impersonated session can never approve), plus version,
   difference reason and Owner's-own confirmation as today. Check the platform refusal exists at start; today it may
   only exist per item.
6. **The mandate covers what the approver saw.** `total` is counted at start, but the cursor (`items.next(...,
   "SUBMITTED", lastRowNo, ...)`) would also post items submitted after the start if their row number is higher.
   Recommended: refuse `submit-all` on an import while it has an active run (409 `IMPORT_STATE`). Decide and test.
7. **The audit must show both the person and the job.** Per item: `approvedBy` = the starter, origin
   `OPENING_IMPORT_BULK` with the run id (exists), and a marker that the job executed it, so the trail does not claim
   the person was at the screen at 03:00. Correlation id `oi-run:<runId>`, not a made-up request id. New audit rows
   `APPROVAL_PAUSE` (with the reason) and `APPROVAL_RESUME`; add both to `docs/security/audit-catalogue.md`.
8. **Company isolation.** The cross-company scan is a machine path. The scope for each run comes only from the run
   row's `company_id`. This is a tier-2 review point (PRINCIPLES 3).

### 1.3 Edge cases the builder must test
- Right removed between batch 1 and 2 → batch 2 posts nothing, run `PAUSED_NO_RIGHT`, reason set, audit row written.
- User-service unreachable → nothing posted, run stays `RUNNING`, next tick continues from the cursor.
- Right restored while paused → the worker does nothing; the starter's call resumes.
- Membership deactivated, user disabled, company suspended or Accounts switched off: each pauses.
- Owner's-own run and the starter stops being Company Owner mid-run → pause.
- Start from a platform / Enter-company session → refused; no run row.
- Cancel during a batch → stops before the next item (the per-item `owned()` check), counters correct.
- Old App "next batch" call while the worker holds the claim → 409 `APPROVAL_RUN_ACTIVE`, no item posted twice.
- Worker dies mid-batch → the lease lapses, the next tick continues, no double posting, counters match the items.
- Two companies with runs in one tick → each item posts in its own company only.
- `submit-all` during a run (change 6).
- A paused run blocks other imports on that side (one active run per company and side): the read shows who can cancel.

### 1.4 Sources
Contract C-26, C-28, B-1 (`accounts-opening-items-import.md:114,116,682`); D-90 (impersonated session never approves);
D-111 (Owner's-own). Concepts: SAP background job step user and run-time authorisation checks; D365 batch "run by"
user; BC job queue user context; Oracle scheduled process submitter. Control practice: segregation of duties and
named-person approval (COSO, ISA 315 general IT controls); no standing delegations.

---

## 2. J4 — clearing control lines carry the cleared item's branch and dimensions

**Verdict: APPROVE WITH CHANGES.** The direction is right: one control line per cleared item, the bank line stays
single on the header's branch, no inter-branch zero-balancing lines now. Run it as its own flow.

### 2.1 Why the direction is right
- **Sub-ledger must equal the control account by branch and set.** Today a receipt in branch A that clears a branch-B
  invoice leaves AR +100 on B and −100 on A for ever. Each branch looks balanced but both are wrong. Large customers
  reconcile and chase receivables per branch, so wrong AR by branch is the worse error.
- **Industry concept.** SAP document splitting: the clearing line inherits the assignments of the item it clears
  (passive split). D365 settlement posts balancing entries on the summary account when invoice and payment
  dimensions differ. BC keeps the applied entry's dimensions. Open-item accounting clears item by item.
- **One line per item, not one per (branch, set):** the general ledger alone then shows which item each control line
  cleared. An auditor can follow invoice → clearing line → bank line without the allocation table. Cost: more lines.
  `AllocationCore.MAX_TARGETS = 200`, so at most 200 × parts control lines; check that against the journal type's
  `max_lines` and refuse clearly, never merge silently.
- **Bank line not split:** one bank movement is one bank line. Bank reconciliation needs it, and the code keeps one
  `bankJournalLineId` per receipt (`S/application/service/receivables/receipt/ReceiptPostingService.kt`, line 1 of
  the journal). Splitting cash by the invoices' branches would misstate where the money is.

### 2.2 Rounding — where the cent goes (change the proposed wording)
The rules check says "largest-remainder rounding, remainder to the largest part". Those are two different methods.
Use this rule:
1. **Between items there is no rounding.** The amount per cleared item is the allocation amount, exact.
2. **Inside one item, only when its own control posting has more than one part** (different branch or set):
   - weights are each part's **remaining open amount** (posted amount minus what earlier settlements cleared on that
     part), not the original amounts;
   - if the settlement clears the item's whole open amount, each part gets exactly its remaining amount, no arithmetic;
   - otherwise: exact share = amount × remaining part ÷ remaining total, rounded **down** to the currency's minor unit
     (the currency's scale: 0, 2 or 3 decimals, never a fixed 2); the leftover units go one each to the parts with the
     largest cut-off fraction; ties: larger remaining amount first, then the lower line number of the original line.
   Result: parts always add up to the allocated amount, no part is cleared beyond what is open, and the last
   settlement closes every part to zero. With original-amount weights, repeated part payments leave cents on single
   parts and the "nets to zero per branch and set" check fails.
3. **Two amounts per line later.** Multi-currency is off today (C-38), so only base amounts exist. Write the rule so
   it runs once per amount column (transaction, base) with the same weights; when FX is switched on, the base
   difference of the last clearing goes to the FX line with that part's branch and set.
4. **Discounts, bank charges, withholding.** Payment adjustments carry branch and cost centre entered by the person
   (`PaymentRules.kt`, adjustment lines). Keep entered values. Only a line tied to one item (a write-off, later FX on
   an item) follows that item. Do not spread a bank charge over invoices.

### 2.3 Gap in the proposal: allocation after posting (needs Jabran's yes)
Manual allocation and its undo post nothing today ("Nothing is posted", `S/application/service/receivables/allocation/AllocationService.kt:35-38`;
contract `accounts-b.md` C-23). So the common path "receipt posted on account in branch A, allocated to a branch-B
invoice the next day" would keep the old error, and the new money invariant would fail on it.
- **Change:** when source and target control lines differ in branch or set, the allocation posts a reclass journal
  inside the control account in the same transaction (DR control with the source's values, CR control with the
  target's values, same party, net zero on the account). Undo posts its reversal. Date: the existing allocation date
  rule (`AllocationCore.kt:82`), in an open period. Same branch and set → still nothing posted.
- This is the same slot C-38 already reserves for the FX journal of an allocation. SAP posts a clearing document in
  this case; D365 posts settlement vouchers.
- It changes a decided rule (C-23), so **Jabran confirms**. If he says no, J4 must state that AR/AP by branch is only
  right for allocations made at posting, and the invariant must leave manual allocations out. I advise against that.

### 2.4 Is "Migration: 0" safe?
Only if the per-part remaining amount of an item can be read from posted data. That needs each clearing control line
to say which item it clears. I found no such column on `journal_lines` in the migrations I read; `LineOrigin` may hold
it elsewhere. **Settle at G1:** if a clearing line cannot be tied to its item from stored data, J4 needs one additive
column or a small allocation-parts table (one migration). Do not rebuild it by re-running the proportion: it must be
read, not recomputed.

### 2.5 No zero-balancing now — does it break branch balance sheets?
**No, because none exist.** The balance sheet refuses a branch or cost-centre filter today ("Balance sheet is company
level only", `FILTER_NOT_SUPPORTED`, statement read service line 88). A branch is a tag inside one legal entity
(RULES §7: branch P&L comes from the tag; a franchise is its own company).
- **Law:** Norwegian, Swedish and Danish bookkeeping law puts the duty on the legal entity; none asks for a balanced
  balance sheet per internal branch. A registered branch of a foreign company (NUF, filial) has its own bookkeeping
  duty, and in NeoERP that is its own company. Pakistan asks that branch transactions are recorded and traceable, not
  a branch balance sheet. IFRS 8 asks for segment profit; segment assets and liabilities only when management gets them.
- **Industry:** balancing by dimension is an optional setting in tier-1 systems (SAP zero-balance clearing per
  splitting characteristic, D365 balancing financial dimension with interunit accounts, Oracle intracompany
  balancing, NetSuite balancing segments). BC and the Nordic systems (Visma, Tripletex, Fortnox) treat department and
  project as analysis only.
- **Nothing is lost by waiting.** The position between branches is always the negative of the sum of a branch's
  lines. A later "balanced branches" setting can post an opening inter-branch journal from history on its start date.
- **Conditions:**
  1. Keep the balance sheet's branch refusal until the zero-balancing setting exists. Add a backlog row and a
     release-gate row: "branch balance sheet only together with inter-branch balancing".
  2. The trial balance does take a branch filter. After J4 debit ≠ credit per branch is normal. The answer must carry
     the difference as a labelled figure ("net position with other branches") and the App must not show it as an
     error. Write the App follow-up.
  3. Build the rule so one function returns the journal's net per branch. Zero-balancing lines later are then an
     addition, not a rewrite.

### 2.6 Edge cases the builder must test
(one table-driven test: settlement kind × case)
- One item in full; several items; part payment; part payment then final payment of a two-part item (every part ends
  at exactly 0); three equal parts with 0.01 to share; amount 0.01 on a two-part item; currency with 0 and with 3 decimals.
- On-account rest takes the header's branch; later manual allocation to another branch posts the reclass; undo
  reverses it; same branch and set posts nothing.
- The cleared item's branch is deactivated since the invoice (owners may deactivate branches, RULES §6) → the control
  line still carries it; not refused, not replaced by the header's branch.
- The cleared item carries a dimension value the control account no longer takes → kept (FC-55 `copiedDimensions`).
- The person has rights only in branch A and the derived line is in branch B → allowed; the right is checked where
  the item is picked.
- Reversal of a receipt or payment mirrors every control line exactly, values included.
- Credit note, debit note, write-off, refund, advance deduction: the same shared rule.
- Line order kept: the receipt's bank line stays line 1 (`bankJournalLineId`); `LineOrigins` mapping still names
  every line.
- 200 targets × parts against the journal type's line limit → a clear refusal.
- Money invariant: per party and open item, control lines net to the open amount per branch and set, manual
  allocations included; widen `CONTROL_DIMENSION_SETTLED` (`scripts/money-invariants.sql`) and add a tamper test.

### 2.7 Sources
FC-55 and `RefundDimensions.openItem`; contract `accounts-b.md` C-23, C-38; RULES §7–§8. Concepts: SAP New GL
document splitting (passive split, zero-balance clearing); D365 settlement by dimension, balancing dimension and
interunit accounts; BC applied-entry dimensions; Oracle intracompany balancing; NetSuite balancing segments. Law:
NO bokføringsloven §§ 4, 6, 10 and bokføringsforskriften ch. 3 (customer and supplier specification); SE BFL ch. 5
and lag (1992:160) om utländska filialer; DK bogføringsloven 2022 (transaction and control trail); PK Companies Act
2017 s. 220; IFRS 8.

---

## 3. B3 — parking an audit event

**Verdict: APPROVE WITH CHANGES.** Count every attempt at claim, one column, **no migration**. Do not add a
crash-only counter. Do not park on the count alone.

### 3.1 The judgement
- Parking turns automatic recovery into a manual step. With "park at 20 attempts" and the present backoff (5, 10, 20,
  40, 80, 160 s, then 5 min) a row parks after about **75 minutes** (the rules check says 1 h 40 m; the builder should
  compute it in a test). So any audit-service outage longer than that, such as a bad deploy overnight, parks **every**
  event written in it. Each then waits for an operator to run SQL in production. Until then the audit log has a hole
  that the audit log itself cannot show. A routine outage should heal by itself, as it does today.
- A crash-only counter (the migration option) fixes that but parks almost nothing real. The likely poison row is one
  audit-service rejects every time; that is a failed send, not a crash. It would loop for ever unseen.
- So the two jobs must be separated: **alert early, park late.**
  - **Park rule:** at claim, a row with `attempts >= max-attempts` (default 20) **and** `created_at` older than
    `accounts.audit.outbox.park-after` (default **PT72H**) becomes `PARKED`. An outage shorter than 72 h (a weekend)
    parks nothing. A poison row costs one call per 5 minutes until then, which is harmless, and it never blocks other
    rows (claim order is by `next_attempt_at`).
  - **Alert rule, independent of parking:** gauges for pending count, parked count and **oldest pending age**.
    Go-live row: oldest pending over 15 min warns, over 1 h pages, parked above 0 pages.
- **What auditors expect:** a complete trail, no silent gaps, monitoring that finds a gap, and a recorded fix. They do
  not expect zero delay. The outbox row is written in the same transaction as the business change and is never
  deleted, so nothing is lost; what must be proven is that delay and parking are detected and resolved. Large
  customers will ask for this as a control in an ISAE 3402 / SOC 1 report.

### 3.2 Other changes
1. **A late success must win.** `markPublished` only updates `status = 'PENDING'`
   (`S/infrastructure/persistence/jdbc/AuditOutboxJdbcAdapter.kt`). If a slow send's lease lapses, another instance
   parks the row and the first send then succeeds, the row stays `PARKED` although delivered. Let `markPublished`
   accept `PENDING` and `PARKED`.
2. **Backoff off by one.** With the count moved into the claim, `backoff(pending.attempts + 1)` in
   `AuditOutboxDispatcher.dispatchDue` doubles the first wait. Use the claimed value.
3. **Parked rows are never deleted or edited.** `replacePayload` already requires `PENDING`. Any later purge of the
   outbox must skip everything that is not `PUBLISHED`.
4. **Replay must leave a trace.** Runbook SQL (`status = 'PENDING'`, `attempts = 0`) is acceptable in development,
   with a ticket reference in the runbook. Add a go-live gate row: replay through a platform endpoint that writes its
   own audit event. Hand-edited audit tables in production are a finding in any IT controls review.
5. **Found while reading — event time (lead decides where it goes, not Jabran).** audit-service stamps
   `createdAt = Instant.now()` when it receives an event
   (`services/audit-service/src/main/kotlin/com/neovatus/audit/application/service/AuditService.kt:57`), and the
   sender does not send the outbox row's `created_at` (`S/configuration/audit/AuditEventHttpSender.kt`, body fields).
   A delayed or replayed event therefore shows the delivery time as the time of the act, and events can appear in the
   wrong order. Retrying for 72 h makes this visible. Fix: additive `occurredAt` in the internal contract, stored
   beside the received time (audit-service change, probably one audit-service migration). If it does not fit this
   flow, add a backlog row and a go-live gate row "audit event time is the time of the act"; it must land before the
   first customer.

### 3.3 Edge cases the builder must test
- Claim twice with no result → attempts 2 (today 0). A failed send counts once, not twice.
- 20 attempts, row 1 hour old → not parked, still retried at the 5-minute cap.
- 20 attempts, row older than 72 h → parked at claim, not sent, parked gauge 1, error log has the id and no payload.
- Row older than 72 h with 3 attempts → not parked (both conditions needed).
- Outage test with the clock: 500 rows fail for 3 hours, the service returns → all published, none parked, in
  `created_at` order.
- One poison row among good rows → the good rows publish every tick; only the poison row waits.
- Late success on a parked row → `PUBLISHED`.
- Replay (`PENDING`, attempts 0) of an old row → 20 new attempts, then parked again; a repeat of the same event id is
  stored once by audit-service (exists: `producerEventId`).
- Two dispatcher instances → a row is never parked while its lease is live.
- Oldest-pending-age gauge is 0 with no pending rows and grows during an outage.

### 3.4 Sources
`AuditOutboxJdbcAdapter.kt` (claim, `markFailed`, `markPublished`), `AuditOutboxDispatcher.kt` (backoff, "never
dropped"), `V6__a0_baseline.sql:327-349` (no CHECK on status), `shared/domain-events` `JdbcFeedStore` (count at
claim, park). Concepts: count-based dead-lettering (Azure Service Bus MaxDeliveryCount, SQS maxReceiveCount) fits a
bad message; time-window retry (EventBridge 24 h, Stripe webhooks about 3 days) fits a destination that is down; an
audit feed needs the second with the first as a backstop. Law and audit: NO bokføringsloven § 4 (completeness,
traceability, securing) and § 13; SE BFL ch. 5 § 11 (behandlingshistorik); DK bogføringsloven 2022 and the rules for
digital bookkeeping systems (control trail, logging); ISA 315 (Revised 2019) general IT controls; ISAE 3402.

---

Brief: unclear or missing — the rules check lists J4 at migration 0 without showing how a clearing line is tied to
its item, and does not mention that manual allocation posts nothing today (C-23); B3's "1 h 40 m" does not match the
backoff in the code.
