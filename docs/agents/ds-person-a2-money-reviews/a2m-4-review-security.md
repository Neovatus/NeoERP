# A2m-4 security review (bank and period close)

- Range: `3f770da17..1affe53fa` on `ds/person-1-a2-money` (NeoERP-App), commits `33b53ecff` (red), `d90418da0` (green), `1affe53fa` (report).
- Seat: security (money and rights: bank-detail changes, separation of duties, period close, step-up).
- Sources: `docs/agents/ds-person-1/a2-money-define.md` (A2m-4 row :486, §3.4 gaps :411, "is it me" table :393), `docs/agents/ds-person-1/a2m-4-report.md`, `scripts/risk-check.sh origin/develop..1affe53fa` (RISK), `docs/risk-paths.txt`.
- Read only. No Gradle run. Line numbers are at `1affe53fa`; `P` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts`.

## Summary

No path in this range sends a decision or a right based on a person compare. The approve gate stays the server's
(`approval.allowed`, `approval.ownerSelfApproval`, `OWN_BANK_CHANGE`). Every person built from bank and period data that has
no id is `NeoPersonRef.of(null, name)` with `isViewer = null`, so it can never read "(you)". A blank id or name is normalised to
null (`core/common/.../core/model/NeoPersonRef.kt` `of()`), and `isViewer()` needs a non-null id on both sides
(`NeoPersonRef.kt`, `isViewer` extension). Nothing claims "another person did this" without a person: the one "someone else"
sentence on the bank step-up path is no longer reached for a decided request (finding 4).

Counts: HIGH 0, MEDIUM 0, LOW 1, INFO 6.

## Findings

### 1. LOW: the "is it me" name fallback in period close is carried, and no worse than before
- File: `P/presentation/periods/PeriodCloseViewModel.kt:499-516` (`doneByMe`), name compare at `:511`.
- Evidence: the order is unchanged: the server's `byYou` (`:505-507`), else both ids (`:508-509`), else
  `context.actorName != null && last.actorName == context.actorName` (`:511`). `last.actorName`/`actorId`/`byYou` are now getters over
  `actor` (`P/domain/model/PeriodModels.kt` deprecated getters), built by `NeoPersonRef.of(dto.actorId, dto.actorName, isViewer = dto.byYou)`
  (`P/data/mapper/PeriodsMapper.kt:52`). Before, a blank history name `""` equalled a blank `context.actorName` `""` and counted as
  "mine"; now a blank name is null and never matches, so the site is stricter. The only looser case is surrounding spaces in the
  server's name (now trimmed). The result only picks the success toast, the "changed" notice or the "not done, try again" words
  (`:485-489`, `succeed` `:438-445` sends nothing); the server decides the close, reopen or lock.
- Fix: none in this slice. Carried to the shared `viewerMatch` (define :393, :509): Own / Another / Unknown, with Unknown keeping
  the sheet and the uncertain words. Delete `PeriodCloseState.actorName` there.

### 2. INFO: `SupplierBank.askedByMe` is always false; nothing gates or sends on it
- Files: `P/presentation/payables/SupplierBank.kt:197-199`; only caller `P/presentation/payables/SuppliersScreen.kt:543`.
- Evidence: `val mine = s.askedByMe(actorName)` is never read after `:543`, at the base `3f770da17` too (same line, no other
  `mine` use). Approve is enabled by `canOpenApproval` = `approval?.allowed == true` (`SupplierBank.kt:97`) and sent with
  `ownerSelfApproval = s.ownerOwn` (`:563`), which needs the server's `approval.ownerSelfApproval` (`:99-102`). The server refuses the
  asker with `OWN_BANK_CHANGE`. So the always-false value cannot help an asker approve their own request; the server's answer
  is the only gate, as before.
- Fix: none here. The supplier page's own slice drops the call; A2m-5 deletes the function (define :486).

### 3. INFO: bank "who asked / who decided" cannot show a wrong person from the BE's id-named keys
- Evidence: the App reads only `requestedByName` and `decidedByName` (`P/data/remote/dto/PayablesDtos.kt:202, 204`) and the payment
  `bankChange` `requestedByName`/`approvedByName` (`P/data/remote/dto/PaymentDtos.kt:77-78`, untouched here). No App DTO in
  the bank path reads `requestedBy` or `approvedBy`. The mapper builds `requester = NeoPersonRef.of(null, …)` and `decider` only
  once decided (`P/data/mapper/PayablesMapper.kt:211-219`), so neither has an id and neither can be "(you)". A pending request has
  no decider, so the history line never names a decider for it (`P/presentation/receivables/CustomerBank.kt:137-142`).
- Fix: none in the App. Keep the BE row from define :411: when the BE adds ids, a mapper must not read the `change()` map's
  `requestedBy`/`approvedBy` (names today, `SupplierJson.kt:68`, `CustomerBankController.kt:210`) as user ids.

### 4. INFO: step-up ending: same flow, only the person argument changed
- File: `P/presentation/AccountsStepUpEnds.kt:80-81`; caller `P/presentation/payables/SupplierBank.kt:598` (inside `rejectedMeanwhile`,
  reached only when the re-read is `Rejected`, `:617`).
- Evidence: the diff changes the parameter from a name to `NeoPersonRef?` and the words only. `decider.text(null, Inline)`: no reader
  id is passed, so "(you)" is impossible; `Hidden` falls back to the generic sentence. Because a rejected request always has a
  decider (`PayablesMapper.kt:211-219`), a nameless rejecter now reads "Rejected by an unknown person." instead of "Rejected by
  someone else." (`strings_accounts_stepup.xml:102-103`). That removes an unproven "someone else" claim (the reader may have
  rejected it in another tab). The re-read, the state reset and what is sent are unchanged.
- Fix: none.

### 5. INFO: "(you)" in period history: server flag first, then ids; blank never counts
- Files: `P/data/mapper/PeriodsMapper.kt:52`; `P/presentation/periods/PeriodCloseWording.kt:284`; `P/presentation/periods/PeriodCloseState.kt:735`
  (viewer = `context.actorId`).
- Evidence: `isViewer()` returns the server's `byYou` when sent, else `userId != null && viewer not blank && equal`. The status
  changer, refusal changer and check-journal writer have no id (`PeriodsMapper.kt:42`; `P/data/remote/AccountsA2Transport.kt:477, 716`
  and the `creator = NeoPersonRef.of(null, …)` lines), so they never read "(you)". The code notes that the JWT subject may not be
  the session id; with no server flag that gives a missing "(you)", not a false one. Test `PeriodPersonDisplayTest.kt:66`
  covers "by id, not by a same name".
- Fix: none.

### 6. INFO: PII
- Evidence: words come only from `NeoPersonRef.text()` (`core/common/.../core/text/NeoPersonText.kt`), which shows a name, "(you)" or a
  fallback, never an id or an e-mail. `emailWhenNameless` is not used anywhere in the range (0 hits in the diff).
  `NeoPersonRef.User.toString()` is redacted. The names shown are the ones the server already sent to the same screens; no new
  source of people, so no person outside the company is added.
- Fix: none.

### 7. INFO: risk pins and mocks
- `scripts/risk-check.sh origin/develop..1affe53fa` says RISK on the mappers, transport, domain models, `SupplierBank`, `CustomerBank`,
  `PeriodCloseState`, `PeriodCloseViewModel`, `YearCard`, the person-display baseline, `ZM2Fakes`, `PeriodCloseStateTest`. The range
  does not change `docs/risk-paths.txt` and needs no new line: no new file lands under a `new:` glob (the new tests are in
  `commonTest/.../accounts/payables` and `.../accounts/periods`, not `presentation/**`). `AccountsStepUpEnds.kt` and
  `PeriodCloseWording.kt` are outside RISK; read here (findings 4, 5) and found to decide nothing.
- `YearCard.kt` `YearActorRef` loses its name (`P/presentation/periods/YearCard.kt` `YearActorRef(id, serverByYou)`); `isYou` never used it.
- The mocks still compare names for `OWN_BANK_CHANGE` (`P/data/mock/MockPayablesRepository.kt:355`, `MockReceivablesRepository.kt:1368`).
  Mock only, not the real gate; acceptable for the demo, noted so nobody copies it.

## Verdict

**MERGE.** No HIGH or MEDIUM. Finding 1 is carried to `viewerMatch` (define :393, :509); findings 2 and 3 are carried to the
supplier page slice / A2m-5 and the BE ids row.
