# A2m-1 round 3 and A2m-2 (payables) security review

- Range: `2961d1327..a680d4911` on `origin/ds/person-1-a2-money` (NeoERP-App).
  - A2m-1 round 3: `7f150a0de` (red), `1f5ac942f` (green).
  - A2m-2: `1420754a1` (red), `50a47b839` (green).
  - Reports: `a680d4911`.
- Seat: security (money and rights: bill and payment approve, the approval steps, the step-up end, supplier refunds, payee bank
  details, separation of duties, audit "who did it").
- Sources:
  - `docs/agents/ds-person-1/a2m-1-report.md` (round 3) and `a2m-2-report.md`;
  - `a2-money-define.md` §3.3 (C9 rows `PaymentDetailState.kt:459, 469`, the bill contributor row) and §3.4 #3–#4;
  - my earlier `a2m-1b-review-security.md`;
  - `scripts/risk-check.sh 2961d1327..a680d4911` (RISK) and `docs/risk-paths.txt`.
- Read only. No Gradle run. Line numbers are at `a680d4911`. `P` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts`.

## Earlier finding

| # | Was | Now | Evidence |
|---|---|---|---|
| A2m-1b LOW 1 | A stored closer, locker or reopener name with no time was status-only (BFL 5 kap.) | **CLOSED** | `P/presentation/yearend/actions/YearActionTexts.kt`: `YearChanged` with a name and no time → "{year} · Closed/Locked/Reopened by {name}" (`noTimeBy`). The card's closed, locked and reopened lines show "… by {name}" when there is no time (`noTimePerson`). `P/presentation/yearend/wizard/YearEndTexts.kt` does the same for the done line, and never formats a null time as a date. "(you)" appears only when `byYou` (three-way Own) is true; otherwise the flag is stripped. Test: `YearNoTimeNameTest.kt` (jvmTest, new). |
| A2m-1b note (import notice) | "Only {name}, who uploaded the file …" could name the reader | **CLOSED** | `JournalImportWording.ownReadOnly` / `readOnlyNotice`: when the server's `yours` is set (`creator.viewerMatch(null) == Own`, flag only), the notice gives the missing right: no right / Neovatus, feature off, books not live. If the gate is open, the unnamed sentence. Another or Unknown keeps the named sentence. The read-only reason in `JournalImportWizardState` uses the same rule. Tests: `ImportReadOnlyNoticeGuardTest.kt`, `JournalImportOwnReadOnlyNoticeTest.kt`. |

## Summary (A2m-2)

The old Mac's flagged risk is closed. The payment approval step no longer compares names:
- `actorName` is deleted from `PaymentDetailState`.
- Every "is it me" on a step is `stepMatch` = `NeoPersonRef.of(decided.byUserId, null).viewerMatch(actorId)`
  (`P/presentation/payables/PaymentDetailState.kt:269-270`). This is the raw id, as in journals (A2m-1 L1). A blank id on either side is
  Unknown.

At each site:
- Step-up end (`:464-469`): done only on Own. Unknown and Another read "not done / still open", and the settle words name nobody.
- Unclear answer (`:473-489`):
  - Own → success toast.
  - Another → `taken(decider…)`, with "(you)" impossible because the case is Another.
  - Unknown → `ReceiptWording.uncertain`, with no success and no "taken by".
- Bill contributor note (`P/presentation/payables/BillEditor.kt`, `contributorNotice(viewerId)`): only for an existing draft whose
  `createdBy` id is Another (`viewerMatch`). Own and Unknown show no note. The reader id is `LocalNeoViewerUserId`, never a name.

The server still decides every approve:
- `approveStep.allowed`, `ownerSelfApproval`;
- `TWO_PERSON_RULE` incl. `BANK_DETAILS_EDITOR`;
- `NOT_SUBMITTER`, `ALREADY_APPROVED`.

No request body changed.

Counts: HIGH 0, MEDIUM 0, LOW 0, INFO 6.

## Findings

### 1. INFO: "you approved", "someone else approved" and "you wrote this" are proven by ids or the server flag
- "(you)" on the bill and payment writer and approver comes from the ids. Those ids were App gaps (define §3.4): `createdBy`, `approvedBy`,
  `approvedAt` are added to `PayablesDtos.kt` / `PaymentDtos.kt` / `SupplierRefundDtos.kt` and read by the mappers
  (`PayablesMapper.kt`, `PaymentMapper.kt`, `SupplierRefundMapper.kt`: `NeoPersonRef.of(dto.createdBy, …)`,
  `of(dto.approvedBy, …).actedAt(dto.approvedAt)`).
- They are worded by `resolveText()` (`designsystem/.../NeoPerson.kt:35`, the shell's viewer id). `isViewer` needs a non-null id on both
  sides, so the submitter, updater, poster, reverser, undoer, timeline actor and list people (names only, B3 gap) can never read
  "(you)".
- `ALREADY_APPROVED` / `ALREADY_POSTED` (`P/presentation/payables/PaymentWording.kt:134-138`) and `NOT_SUBMITTER` (`:153-155`) name the
  server's stored person with `text(null, …)`: never "(you)". With no name they say "Unknown person" (was "Someone") or use the sentence
  that names nobody. They report what the server answered. Neither claims "someone else" from a guess.
- The approval-steps line "You approved step n" (`ApprovalStepsRules.kt:209`) rests on the server's `blockedBy = ALREADY_APPROVED`, and
  the step number comes from `mineOf` (raw ids). This is unchanged.

### 2. INFO: payee bank-change people cannot mislead an approver about who changed the bank details
- The App reads only the name fields for bank changes:
  - `PaymentMapper.kt:66-67` (`bankDetailsChangedByName`);
  - `:72-73` (`bankChange.requestedByName` / `approvedByName`);
  - `PayablesMapper.kt:195` (`bankDetailsChanged.byName`);
  - the payment warning `details.byName`.
- No App DTO in these paths reads the BE's `requestedBy` / `approvedBy` keys (names under id-like words, define §3.4 #4). So a name is
  never taken as an id and can never give a false "(you)". `PaymentDtos.kt:166` `approvedBy` is the payment's own approver id, not the
  bank map.
- Every bank-change person is `of(null, name)`. "(you)" is impossible, and a nameless change reads "an unknown person"
  (`PaymentWording.bankDetailsChanged`, `:250-259`) instead of no name. That is more caution for the approver, not less.
- `PaymentBankChange.requester` / `approver` and the payee's `bankChanger` have no presentation reader yet (grep). The approver's
  bank-editor refusal (`TWO_PERSON_RULE` / `BANK_DETAILS_EDITOR`) and `BANK_DETAILS_NOT_CONFIRMED` stay server-decided.
- For the BE row (carried from earlier reviews): when the BE adds ids to the `change()` maps, rename the keys first, so that no future
  mapper reads `requestedBy` / `approvedBy` as ids.

### 3. INFO: stored names (BFL 5 kap.) are kept
- `actedAt` / `named()` drop a person only when there is no id, no name and no time:
  - submitter, approver (`actedAt` on `submittedAt` / `approvedAt`);
  - updater (`named`);
  - allocation creator (`named`) and undoer (`actedAt(undoneOn)`);
  - payee bank changer (`actedAt(bankDetailsChangedAt)`);
  - warning person (`actedAt(at)`).
- A reversal and a supplier-refund post always carry a person (`ReceiptReversal.of`, `poster.actedAt(postedAt)`). The reversal line now
  always shows the reverser (`PaymentDetailScreen`, `SupplierRefundsScreen`); before, it fell back to "Reversed on {date}" without a
  name. That is more audit detail, not less.
- Timeline actors are kept by name. Blank becomes "Unknown person".

### 4. INFO: deprecated getters and the deleted name pipe
- `actorName` is gone from `PaymentDetailState`, `BillEditor`, `BillEditorScreen`, `PaymentEditorScreen` and `PaymentsHost`.
- Left on purpose (report, F8 / §1.2 lines; A2m-5 removes them): the unused, defaulted `actorName` parameters in `SupplierBank.kt:256, 269`
  and `SupplierQuickAdd.kt:53`; the old-Mac `SuppliersScreen` and `PayablesHost` pass-through; `SupplierBank.askedByMe` (always false,
  result unused; earlier A2m-4 review finding 2).
- None of these decides anything.
- New deprecated getters: `BankDetailsChange.byName`, `PayablesErrorDetails.submittedByName`, `ReceiptReversal.reversedByName`, and the
  `DocumentAllocation` / `TimelineEntry` names. The decisions in this range read none of them.

### 5. INFO: PII and company scope
- Every new display goes through `NeoPersonRef.text()` / `resolveText()`: a name, "(you)" or "Unknown person".
- `emailWhenNameless` / e-mail have 0 hits in the changed payables files.
- No new person source: bill, payment and refund reads are company-scoped as before.
- The new ids (`createdBy`, `approvedBy`) are compared only, never shown.

### 6. INFO: pins
- `risk-check.sh 2961d1327..a680d4911`: RISK (payables mappers, DTOs, domain, `PaymentDetailState`, the bill and payment screens,
  transport). Two seats are needed.
- The range adds only test files and a report (`git diff --name-status`). No new main file and no `new:` glob hit, so no new line is
  needed in `docs/risk-paths.txt`.
- `AllocationDocumentLinks.kt`, `YearActionTexts.kt`, `YearEndTexts.kt` and `JournalImportWording.kt` are outside the plain pins. They
  were read: words only, and they send nothing.

## Verdict

**MERGE.** No HIGH, MEDIUM or LOW findings. The A2m-1b LOW 1 and the import-notice note are CLOSED. In A2m-2 the payment-step name
compare the old Mac flagged is gone: every "is it me" uses the raw ids and fails closed on Unknown. The bill contributor note shows only
for another writer by id. Bank-change people are names only and never "(you)". No stored name is dropped.
