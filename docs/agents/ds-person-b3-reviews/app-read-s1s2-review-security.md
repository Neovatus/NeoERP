# DS-PERSON-1 B3 App read, S1 + S2: security review (money, rights, data exposure)

Range: `NeoERP-App` `origin/develop..cecafe7e7` on `ds/person-1-b3-app-read`, without the Define commit `09e335cb2`.
Read: `docs/PRINCIPLES.md`, `b3-app-read-define.md`, `b3-app-read-s1-report.md`, `b3-app-read-s2-report.md`, and the code diff.
Read only: no Gradle, no checkout, no commit. Paths below are under
`composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/` unless they say otherwise.

## Checks

| Check | Result |
|---|---|
| New ids reach a request body? | No. The new fields are only on response DTOs: `ItemStepDecisionDto`, `TimelineEntryDto`, `ReceiptTimelineDto`, `RefundTimelineDto`, `PaymentWarningDetailsDto`, `BankChangeRequestDto`, `BankDetailsChangedDto`, `PayeeSnapshotDto`, `PaymentBankChangeDto`, `RefundPayeeDto` and `RefundWarningDetailsDto`. A grep for each type name finds them only as response fields or mapper inputs. The bank request sends its own `BankChangeBodyDto` (`data/remote/PayablesApi.kt:107-108`, `ReceivablesApi.kt:142-145`). |
| A bank rule, the step-up digest or binding, the expected keys, or approve/confirm enablement reads the new ids? | No. `BANK_KEYS` is unchanged (`presentation/AccountsStepUpWords.kt:298-299`), and so is `incomplete()`/`expectedKeys` (`:55-58`). The App computes no digest from the summary rows; those rows are display only. The diff adds no line with `digest`, `bind`, `Body(`, `enabled`, `can…`, `ownerOwn` or `OWN_BANK` (grep of the `+` lines). |
| "Is it me" decisions read the new ids? | No. There is no new `viewerMatch` or `isViewer` call in `commonMain`. Every existing call (grep: 37 sites) reads ids that existed before B3: `byUserId`, `proposedByUserId`, `awayUserId`, `writer`, `poster`, `creator` and so on. No decision reads `.userId` of the new people: `requester`, `decider`, `changer`, `approver`, `standIn`, `forPerson`, `by`, `actor`. The only `actor.userId` read is in journals (`JournalDetailState.kt:556`, not in this range). |
| "(you)" fails closed | Yes. All new sites go through `NeoPersonRef.text(viewer, …)` or `resolveText()` → `isViewer` (`core/common/.../core/model/NeoPersonRef.kt:106-108`). That check needs a non-null person id and a non-blank viewer id, and the ids must be equal; it never compares names. It returns the same answer as `viewerMatch == Own`, which `NeoViewerMatchTest.kt:53` checks. `NeoPersonRef.of` turns a blank id into null (`:49-51`). A nameless person shows "Unknown person" and never "(you)" (`NeoPersonText.kt:35-36`). |
| An id rendered as text? | No. Ids go only into the `userId` slot of `NeoPersonRef.of`. `NeoPersonRef.of` also drops a "name" that equals the id, contains `@`, or is shaped like a UUID (`NeoPersonRef.kt:54-55`). `toString` is redacted (`:26`). |
| Step-up summary (2.9) | The **Requested by** row shows the stored name, the name with "(you)", or "Unknown person": `AccountsStepUpWords.kt:109` for the name, `:112` when only the id is sent. The id itself is read at `:77` into `requesterId` and used only as the `userId` of `NeoPersonRef.of`. The `requestedBy` key now has its own arm (`:112`), so it never reaches the "Other detail" fallback. When both keys are present the arm adds nothing, so there is one row. A blank or UUID-shaped name reads "Unknown person". |
| Masking | Unchanged. The diff has no `+`/`-` line about masking, reveal, IBAN or account other than unchanged context (`PaymentMapper` still passes `oldMasked`/`newMasked` through `bank(…)`). The reveal timer and the `sink` wiring in `SupplierBank.kt` are unchanged. Adding `viewer` to the `remember` keys (`payables/SuppliersScreen.kt:219-221`) rebuilds the bank view model, which hides any revealed account again when the user changes. That is safer, not weaker. |
| Old snapshots without ids (C5) | Safe. Every new DTO field is `String? = null`, so `NeoPersonRef.of(null, name)` gives the name only and never "(you)". The guards `aPayeeSnapshotFromBeforeB3KeepsTheNameAndNeverSaysYou` and `aNullIdShowsTheStoredNameOnly` passed in the red run (S2 report). |
| `build-rules`, baselines, pins, risk paths | Unchanged. `git diff --stat origin/develop..cecafe7e7 -- build-rules docs/risk-paths.txt` is empty, and no changed path matches `baseline\|pin\|risk\|scripts/`. `scripts/risk-check.sh origin/develop..cecafe7e7` gives **RISK** with 28 paths (mappers, DTOs, domain, payment, refund and supplier/customer bank screens, journal and spreading state). That is the expected set and matches both reports. |

## Where the viewer ids come from (`SupplierBankViewModel`, `RefundEditorViewModel`)

- Source: `LocalNeoViewerUserId`, which the shell provides from `session.userId` (`composeApp/.../ui/shell/NeoEnterpriseShell.kt:155`). It defaults to `null` (`core/common/.../core/presentation/NeoViewer.kt:11`). The step-up host is inside that provider (`NeoEnterpriseShell.kt:355`).
- `SupplierBankViewModel(viewerId)` (`presentation/payables/SupplierBank.kt:260, 271-272`) gets it from `SuppliersScreen.kt:219-221` and `receivables/CustomersScreen.kt` (around `:212-216`). It is used only in `bankRejected(fresh.decider, viewerId)` (`SupplierBank.kt:586`), which is words.
- `RefundEditorViewModel(viewerId)` (`presentation/receivables/RefundEditor.kt:269`) gets it from `RefundEditorScreen.kt` (around `:53-54`). It is used only in `RefundEditorRules.view` (`:204, 211, 284`) and `RefundRefusals.of(…, viewer)` (`:324, 519, 531`), all words.
- Can it be wrong? Only if the session id itself were wrong. Both view models key `remember` on `viewer`, so a user switch rebuilds them and no stale id stays behind. The comparison is exact string equality, so a difference in case or format gives no "(you)". That fails closed. A wrong id here could at most add or drop the "(you)" display suffix. It cannot change an offer, an enablement or a request.

## Findings

**LOW-1. Person-display rule 3 is sidestepped rather than opted out** (`presentation/AccountsStepUpWords.kt:77, 296`).
- What happened: rule 3 (`build-rules/.../PersonDisplayRuleTest.kt:28-30, 175-176, 318-320`) flagged `text("requestedBy")`. The builder moved the wire key into `REQUESTER_ID_KEY` and the value into `requesterId`. Neither name matches the rule's `ID` regex (`\w*(UserId|ById|Subject)` or `requestedBy|…`), so the rule now sees nothing on this line or on any later use of `requesterId`.
- Today this is safe: here `text` is the summary lookup returning `String?`, and the value only becomes `NeoPersonRef.User.userId`. The screen shows a name, the name with "(you)", or "Unknown person", never the id. `B3ReadS2StepUpUiTest` checks that no raw id is shown.
- Failure scenario: a later edit such as `add("requestedBy", label, requesterId)` or `raw(requesterId)` would draw a user UUID in the step-up sheet, and rule 3 would not catch it.
- Fix (non-blocking, next touch): keep the literal key and mark the line with the rule's documented opt-out, `// person-ok: summary key lookup; the id only becomes NeoPersonRef.userId` (`OPT_OUT`, `PersonDisplayRuleTest.kt:190`; already used at 15 sites). Or rename the variable to `requestedById`, so `\w*ById` still catches it inside a text call. Optionally, teach rule 3 that the `text(` local in `AccountsStepUp.rows` is a lookup.

**INFO-1. Some detail pages still pass no reader id.** `PaymentDetailViewModel(…)` at `presentation/payables/PayablesHost.kt:395` and `SupplierRefundsScreen.kt:170`, and `RefundDetailViewModel(…)` at `presentation/receivables/ReceivablesHost.kt:286`, are built without `actorId`. Refusal words there never say "(you)". This fails closed, is display only and predates this range. It is not a security issue; the correctness seat may want to note it.

**INFO-2.** Timeline entries, stand-ins and refusal `by` that have an id but no name are now kept and read "Unknown person" (`domain/model/SalesDocumentModels.kt`, `data/mapper/PersonRefs.kt:13`). Before, they were dropped. This exposes no data: no id or e-mail is shown.

**INFO-3.** Supplier `bankDetailsChanged.byId` (2.1) is mapped but not drawn anywhere. This is harmless.

## Verdict

**MERGE.** S1 and S2 only change what is displayed. No request body, bank rule, step-up key set or binding, enablement or "is it me" decision reads the new ids. "(you)" fails closed. No id is rendered. Masking and old snapshots are safe. Baselines, pins and risk paths are untouched. LOW-1 is a guard-hardening item for the next time this file is touched.
