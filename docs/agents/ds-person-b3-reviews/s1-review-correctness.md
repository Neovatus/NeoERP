# DS-PERSON-1 B3 S1 (bank people): correctness review

Seat: correctness. Range `f20fffe5d..393f344da` on `origin/ds/person-1-b3` (NeoERP-BackEnd). Read-only: no Gradle, no
checkout, files read with `git show 393f344da:<path>`. Sources: `docs/agents/ds-person-1/b3-define.md` (incl. Lead review),
`docs/agents/ds-person-1/b3-s1-report.md`, workspace `docs/PRINCIPLES.md`. App facts at App `origin/develop` 8884982a8.

`acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`; `T` =
`services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/payables/BankPeopleIdsTest.kt`.

## Check results

**1. Define rows.** All 12 S1 rows are present, with the §3.1 key names and the `personIdOf` value rule:
- a37: `acc/application/service/payables/payment/PaymentRules.kt:525`
- a38: `PaymentRules.kt:594`
- a39: `acc/delivery/http/payables/supplier/SupplierJson.kt:52` (detail) and `:102` (reveal)
- a40: `SupplierJson.kt:83-84`
- a41: `SupplierJson.kt:72-73`
- a42: `acc/delivery/http/stepup/AccountsStepUpFacts.kt:75`
- a51: `acc/application/service/receivables/refund/RefundReadService.kt:314-315` and `RefundRules.kt:267`
- a52: `acc/delivery/http/receivables/ReceivablesJson.kt:72-76`, `CustomerBankController.kt:211-212, 222-223, 239`
- b1: `PaymentRules.kt:554`
- b2: `PaymentRules.kt:618`
- b3: `RefundRules.kt:243-244`
- b4: `RefundRules.kt:279`

The helper is at `acc/domain/journal/Journal.kt:71-75`. Its test is the same as `JournalApprovals.kt:552` and
`SubledgerApprovals.kt:687`: parse the UUID, then compare it with the lower-cased text. Every key is a
`linkedMapOf`/`mapOf` entry, so a null is sent as an explicit null. The examples prove this for the snapshot and payee keys
(`"bankDetailsChangedBy" : null`).

**2. §3.4 rename, then the ids.**
- C2 (f4b5a07f9) renames the keys and C4 (a69b67665) adds the ids. No name is left under `requestedBy` or `approvedBy`.
  A grep of main code for `(requestedBy|approvedBy|decidedBy|changedBy)?.name` finds only `*Name` keys or S2/S3 rows
  (a44/a53 `PAYEE_CHANGED`, `BANK_DETAILS_NOT_CONFIRMED`).
- The App has no reader of the old meaning. App `origin/develop` has no `val requestedBy|approvedBy|decidedBy|byId` and no
  `@SerialName` for them. The only `bankChange` DTO it has is the payment's (`PaymentDtos.kt:155`), and the mapper reads
  `requestedByName`/`approvedByName` (`PaymentMapper.kt:73`).
- Docs match: `accounts-c.md:754`, `accounts-b.md:1391`, both amendments, and `critical-actions.md:383`. The remaining
  `requestedBy, approvedBy` mentions are domain events, which carry subjects (`accounts-c.md:1328`, `accounts-b.md:2777`).
  The only test `["approvedBy"]` outside T is an event (`SupplierBankRequestTest.kt:104`, subject).

**3. The three Define gaps the builder handled.**
- (a) `SupplierApiTest.kt:117` moved to `approvedByName`. **Right**: §3.4 makes this change necessary. It was red at C1.
- (b) `requestedBy` was added to the 409 `BANK_CHANGE_PENDING` details (`SupplierBankChangeService.kt:243`,
  `CustomerBankChangeService.kt:154`). **Right**: it is in Define §1 scope ("refusal `details` that name a person"),
  it is a bank refusal, and it only adds a key. The other `BANK_CHANGE_PENDING` sites (`:638`, `:558`,
  `CustomerService.kt:552`) name nobody.
- (c) Snapshots taken before B3 are shown as stored, and the warnings send `byId: null`. **Right**: this follows D4 and
  rows b1–b4 ("name only"), and the shape is documented. The App lane needs a default, though: see finding 6.

**4. Service changes only add map entries.**
- `git diff … -- 'services/**/application/service/**' | grep '^-'` gives exactly 6 lines. Each one comes back with the
  same entries plus one appended key.
- `BankApprovalFacts.requestedBySubject` (`SupplierBankChangeService.kt:150`) is read only at `AccountsStepUpFacts.kt:75`
  (grep finds 3 code hits). It is not in `bankDigest` (`:81-86`), and no gate or condition reads it.

**5. Test strength.** See findings 2–5.
- Guard-only tests: `aLoginOrJobSubjectIsNeverSentAsAnId` (`T:224`), the two `…HoldsNoNameUnderAnIdWord` tests once
  C2 lands, the I2 404 checks, and `PersonIdOfTest`.
- I1, I2, I4 and I5 are asserted. I3 is asserted by renaming the people, which works as well as a name source that fails
  when called.
- No test is skipped silently. Every T method is declared `: Unit`. The edited tests in `SupplierApiTest`,
  `CustomerBankRequestTest` and both `*StepUpT3Test` were red at C1 or C3, which proves they run.

**6. Examples.** The 3 JSON changes add only the new keys. The moved `cnicMasked` matches Postgres jsonb key order:
shorter keys first, and keys of equal length sorted by bytes. That is the generator's output. `ContractExamples.kt:14`
compares maps, so key order is not part of the contract. I see no hand edits.

**7. `AllocationLineLimitTest`.** It is unrelated to S1.
- The range touches no file on its path: no costallocation, dimension or support file. The only shared file is
  `Journal.kt`, and S1 only adds new top-level functions there that the allocation code never calls.
- Root cause: `DimensionFixtures.value()` makes the code `"V" + 6 hex` of a random UUID
  (`support/DimensionFixtures.kt:70-71`). The test creates about 600 cost centres in one company (`AllocationPreviewTests.kt:150, 168, 174`).
  The chance of a collision is about n²/2N = 600²/(2·16⁶), roughly 1 % per run. That matches `uq_cost_centres_company_code`.

## Findings

1. **INFO**: `Journal.kt:71-75`. `personIdOf` is correct. It returns null for null, `system`, an e-mail, a padded UUID, a
   non-canonical UUID like `1-2-3-4-5`, and `{uuid}`. An upper-case UUID comes back lower-case, the same as the
   existing private copies. `PersonIdOfTest.kt:23-34` covers these cases.
2. **LOW**: `T:71, 124, 238`. The tests read `map[key]`, so they cannot tell an explicit `null` from a missing key. The
   "sent as null" rule (§3.1) is pinned only for the snapshot/payee keys in the 3 examples. It is not pinned for
   `pendingBankChange.decidedBy`, `bankChange`, `bankDetailsChanged` or the warnings. The code is right by construction
   (`linkedMapOf`). Suggestion: add `assertTrue(key in block)` to `idWordHoldsNoName` and to the list assertions in S2 onwards.
3. **LOW**: `T:224-247`. The login/job subject case (§4.2: `ann@example.com` answers null, and no `@` leaves) is tested
   on the supplier detail, bank history and payment only. It is not tested on the customer, refund payee, the 409 details
   or the step-up summary. Those use the same `userId` or `personIdOf` call, so the risk is low. `idsAreCanonical`
   (`T:305-319`) is a guard: it passes trivially when a key is absent.
4. **LOW**: `T:85-86, 138-139`. The I2 "no A id in B's list" check runs on a company B that has no suppliers or customers,
   so it would pass even if the scoping were removed. The 404 checks (`T:83-84, 136-137, 174, 218`) are the real
   isolation guards, and they are unchanged behaviour (guards only, not red-proven). This is acceptable for a slice that
   adds no query.
5. **LOW**: Define §6.1 asks for "a nameless person (V98) → id set, name null". This is unit-tested only, through
   `JournalActor(ann, null).userId` (`PersonIdOfTest.kt:20`). No API read shows a null name next to a set id.
6. **INFO, for the App lane**: `accounts-c.md` and `accounts-b.md` amendments. In a payment or refund snapshot taken
   before B3, `bankDetailsChangedBy` / `bankDetailsApprovedBy` are **absent**, not null. The App's `AccountsJson`
   (`ignoreUnknownKeys = true`, explicit nulls on) throws on a missing key unless the DTO field has `= null`. The App
   DTOs for these keys must declare `= null`.
7. **INFO**: `SupplierBankChangeService.kt:150`. `requestedBySubject: String? = null` has a default, so a future third
   builder of `BankApprovalFacts` could leave it out without notice. Both current builders fill it (`:558`,
   `CustomerBankChangeService.kt:445`). A required parameter would be safer, but this is not blocking.
8. **INFO**: About 133 expression-bodied `@Test` functions in accounts tests have no `: Unit`. The ones I sampled
   return Unit, so they run: the `NordicListSortApiTest` neighbours use `eachLanguage(...)`, which returns Unit
   (`NordicListSortApiTest.kt:117`). The JUnit trap the builder hit is a system-wide risk (Principle 11). It is worth a
   build rule or detekt check as a backlog row, and it is not an S1 defect.
9. **INFO**: The flaky `AllocationLineLimitTest` is already in the workspace backlog (3ee4d4d). Its root cause (check 7,
   a 6-hex random code) should go into that row. The fix is a wider code or a sequence in `DimensionFixtures.value()`.

No HIGH or MEDIUM findings. Two-person rules, digests and write paths are untouched. The rename has no reader of the old
meaning, and every S1 row is in place.

## Verdict

**MERGE** (into the slice branch). Findings 2–5 are test-strength LOWs: take them into S2's test helper (an explicit-key
assertion and an e-mail case per read family). Finding 6 goes to the App lane brief.

Brief: unclear or missing — none.
