# DS-PERSON-1 B3 S1 (bank people): security review

Seat: security (bank-detail fraud, separation of duties, tenant isolation, personal data). Read-only.
Range `f20fffe5d..393f344da` on `origin/ds/person-1-b3` (5 commits). Spec: `b3-define.md` §3, §4. Report: `b3-s1-report.md`.
`acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`. All line numbers at 393f344da.

## Method

`git diff f20fffe5d..393f344da -- 'services/**/main/**/*.kt'` read in full (11 main files); every added id key compared
with the name key next to it; `BankApprovalFacts` / `requestedBySubject` grepped for every reader; payee-snapshot readers
(`payeeChanged`, `payeeVersion`, `shown`) grepped for whole-snapshot comparison; `BankPeopleIdsTest` read in full;
Accounts grepped for any name lookup by id; `docs/risk-paths.txt` and `KNOWN_FILES` in `scripts/risk-check.sh` read.

## Checks

1. **Who-did-what.** Every new id key is read from the same actor object as the name key beside it:
   - supplier `bankChange` `SupplierJson.kt:72-73` (`requestedBy.userId` / `decidedBy?.userId`); customer
     `CustomerBankController.kt:211-212`, same;
   - requests `SupplierJson.kt:83-84`, `CustomerBankController.kt:222-223` (`requestedBy` / `decidedBy`);
   - `bankDetailsChanged` detail `SupplierJson.kt:52`, `ReceivablesJson.kt:72-76` (`changedBy` / `approvedBy`); reveals
     `SupplierJson.kt:102`, `CustomerBankController.kt:239`;
   - payment `bankChange` `PaymentRules.kt:525` (`live.changedBy` / `live.approvedBy`), open warning `:594`, snapshot
     `:554`, posted warning `:618` (from the snapshot's own `bankDetailsChangedBy`);
   - refund live payee `RefundReadService.kt:314-315`, snapshot `RefundRules.kt:243-244`, open warning `:267`, posted `:279`;
   - step-up summary `AccountsStepUpFacts.kt:75` from `requestedBySubject`, filled from `request.requestedBy.subject`
     (`SupplierBankChangeService.kt:558`, `CustomerBankChangeService.kt:445`), the same request as `requestedByName`.
   No requester/decider swap. The §3.4 rename removes names from the id words (`SupplierJson.kt:72-73`,
   `CustomerBankController.kt:211-212`). `personIdOf` (`acc/domain/journal/Journal.kt:71-72`) returns only a
   `UUID.fromString` round-trip that equals the lower-cased input, so an e-mail, a login, `system` or a short-form UUID
   gives null. Proven by `BankPeopleIdsTest.kt:223-247`.
2. **Two-person / bank-editor / owner-self / step-up unchanged.** Service-layer diff: only appended `"<key>" to` entries
   (`PaymentRules.kt:525, 554, 594, 618`; `RefundReadService.kt:314-315`; `RefundRules.kt:243-244, 267, 279`; the two 409
   maps `SupplierBankChangeService.kt:243`, `CustomerBankChangeService.kt:154`), imports, one data-class field
   (`SupplierBankChangeService.kt:150`) and its two fills. `requestedBySubject` has exactly one reader,
   `AccountsStepUpFacts.kt:75` (summary display); `bankDigest` (`:80-85`) and `approvalGate` do not read it. No condition,
   `TWO_PERSON_RULE`, `BANK_DETAILS_EDITOR` or owner-self line changed. Payee-change detection uses
   `payeeVersion(requestId, routeFingerprint)` and `RefundRules.payeeChanged` (`:299-302`, request id + fingerprint), never
   the snapshot as a whole, so the new snapshot keys cannot void or mask a payee-change check.
3. **Tenant isolation.** No new endpoint, query parameter or lookup by id; each id comes from a row already read under
   the caller's `CompanyTenantScope`. Tests: company B gets 404 on A's supplier, supplier history, customer, customer
   history, payment and refund, and B's supplier and customer lists contain neither A id (`BankPeopleIdsTest.kt:81-86,
   135-139, 173-174, 217-218`).
4. **Personal data.** UUIDs or null only (`Journal.kt:71-72`); a stored `ann@example.com` never leaves
   (`BankPeopleIdsTest.kt:243-246`). No e-mail. Accounts has no name lookup by id on these reads (grep for name-source /
   directory lookups in `acc/` finds none); names stay the stored snapshots and the rename tests
   (`BankPeopleIdsTest.kt:62-69, 116-122, 161-164, 202-207`) show the stored name kept beside the id.
5. **409 `BANK_CHANGE_PENDING.requestedBy`.** Raised in `open()` after the caller's create/request path has passed its
   rights check and the party row is locked in the caller's scope; the same requester and id are already in that party's
   `pendingBankChange` on the detail read. Nothing new is disclosed.
6. **Pre-B3 snapshots.** Snapshots are server-built and server-stored; no client field writes them. A missing key reads
   `byId: null` (`PaymentRules.kt:618`, `RefundRules.kt:279`) and the stored name is kept. The id is display only and
   feeds no decision, so a missing or altered id cannot change who may approve or pay. No integrity concern added.
7. **Pins.** All 10 changed main paths are already risk paths (`docs/risk-paths.txt:13, 43, 47, 55, 171`). No new file
   hits the read scan; no KNOWN_FILES pin is needed for this slice.

## Findings

1. **LOW** `services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/payables/BankPeopleIdsTest.kt:85-86, 138-139`.
   The "B's list holds none of A's ids" checks read the response body without asserting 200. A 403 or 500 body would
   also pass. Fix: `a.expect(..., 200)` before the `!in` check (both tests). Not a defect in the code under test.
2. **LOW** `acc/delivery/http/stepup/AccountsStepUpFacts.kt:38-39`. The header still says the T3 summary holds "never an id
   the App would show"; the bank summary now shows `requestedBy` (`:75`). `critical-actions.md:383` is correct ("shown, not
   bound"). Fix the comment so a later reviewer does not read the id as a mistake or as bound.
3. **INFO** User ids are global IAM ids: a person who is a member of two companies has the same id in both. This is a
   cross-company correlation identifier, not a capability (Define §4.1); turning it into person data still needs the
   company-bound `IAM.USER.READ` read. Accepted by the Define; noted for the go-live privacy review.
4. **INFO** `requestedBy` in the step-up summary is not in `bankDigest` (`AccountsStepUpFacts.kt:80-85`). Correct: the
   requester is fixed by the bound `requestId` + `version`, so binding it adds nothing.
5. **INFO** The report's note that `AuditActorNamesTest.kt` (audit-service, already on develop) lacks a KNOWN_FILES row
   is outside this slice; leave it to the lead's pin round.

## Verdict

**MERGE.** No HIGH or MEDIUM. Findings 1-2 are LOW and may ride in the next S-slice commit.
