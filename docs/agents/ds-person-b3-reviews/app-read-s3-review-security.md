# DS-PERSON-1 B3 App read, S3 and the S1–S2 fix round: security review (money, rights, data exposure)

Range: `NeoERP-App` `cecafe7e7..2fd0cb1f2` on `ds/person-1-b3-app-read`. It holds the S3 red and green commits (`64ce8786a`, `78486522e`) and the fix round (`c30c1dcc3..35135951d`).

I read `b3-app-read-s3-report.md`, the fix-round section of `b3-app-read-s2-report.md`, and the code diff. This was read only: no Gradle, no checkout, no commit. Unless a path says otherwise, it is relative to `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`.

## Checks

| Check | Result |
|---|---|
| Do the new ids reach a request body? | No. The new fields are all `String? = null` on response DTOs: bill/payment list `createdBy`/`submittedBy`/`approvedBy`, bill detail `updatedBy`/`submittedBy`, payment detail `submittedBy`, supplier refund `postedBy`, reversal `reversedBy`, allocation `createdBy`/`undoneBy`. The refusal-detail keys `submittedBy`, `postedBy` and `approvedBy` are read only in `data/remote/AccountsA2Transport.kt`, and only into the `NeoPersonRef` people. |
| Do approve/post/undo enablement or "is it me" decisions read the new ids? | No. There is no new `viewerMatch` or `isViewer(` on any `+` line under `commonMain` (count 0). The new people (`creator`, `submitter`, `approver`, `updater`, `poster`, reversal and allocation people, refusal `poster`/`approver`/`submitter`) are only passed to `text(viewer, …)` or `resolveText()`. That covers `presentation/payables/PaymentWording.kt` (`ALREADY_APPROVED`/`ALREADY_POSTED`, `NOT_SUBMITTER`) and `presentation/receivables/RefundWording.kt` (`NOT_SUBMITTER`). The new `PaymentContext.viewerId` is read only by those words. |
| C10 approver fix | `ALREADY_APPROVED` now names `approver` = `of(approvedBy, approvedByName)` instead of the poster's keys. A wrong name was shown before; the fix removes it. Wording only. |
| Step-up `// person-ok:` marker (fix 1) | Justified. `presentation/AccountsStepUpWords.kt:77` `val requestedById = text("requestedBy") // person-ok: …`. Here `text` is the summary-value lookup (`:69`), which returns `String?`. It is not a UI text call. The marker covers only that line (`OPT_OUT` is checked per line, `build-rules/.../PersonDisplayRuleTest.kt:213`). The value is used only as `NeoPersonRef.of(requestedById, …)` at `:109`. Rule 3 is otherwise intact: the old hidden `REQUESTER_ID_KEY` is gone, and the name `requestedById` matches the rule's `\w*ById` pattern, so any later use inside `raw`/`text`/`stringResource` or a template is flagged. `build-rules` has no diff in this range. |
| Detail hosts' viewer and `remember` key (fix 2) | Correct. `presentation/payables/PayablesHost.kt` (around `:395`), `presentation/payables/SupplierRefundsScreen.kt` (around `:170`) and `presentation/receivables/ReceivablesHost.kt` (around `:286`) each read `LocalNeoViewerUserId.current` and use `remember(p, viewer)`. A user switch therefore builds a new view model, and no stale id stays. The value is `session.userId`, provided at `ui/shell/NeoEnterpriseShell.kt:155`. That is the same id the other hosts get as `actorId` (`ui/shell/routing/NeoSmartContentArea.kt:455`). |
| Required viewer parameters (fix 3) | They now have no default (`ApprovalStepsRules.refusal`, `RefundRefusals.of`, `RefundEditorRules.view`, `RefundEditorViewModel`, `SupplierBankViewModel`, `PaymentContext`). Callers without a reader id pass `null` explicitly (`PaymentAllocate`, `PaymentEditor`). Those refusal lines show the name and never "(you)". |
| Mock persona ids (C14, fix 6) | Contained. Only `data/mock/MockPayablesRepository.kt` and `MockReceivablesRepository.kt` changed. They read the mock repository's own `var actorId` (`MockPayablesRepository.kt:39`), so non-mock code gains no persona id or constant. The rule exempts mock files under `data/mock/` by design. |
| Masking and bank data | No masking, reveal or request changes in this range. |
| build-rules, baselines, pins, risk-paths | Unchanged. `git diff --stat cecafe7e7..2fd0cb1f2 -- build-rules docs/risk-paths.txt scripts` is empty. `scripts/risk-check.sh cecafe7e7..2fd0cb1f2` reports **RISK** with 27 paths (mappers, DTOs, domain models, payment/refund/supplier presentation, hosts). That is the set this range should hit. |

## Addendum: fix 2 also feeds the "is it me" check after an unclear step approval

The three hosts above used to build `PaymentDetailViewModel` / `RefundDetailViewModel` without `actorId`. That `actorId` also drives `stepMatch` (`presentation/payables/PaymentDetailState.kt:269-270`, `presentation/receivables/RefundDetail.kt:278`). `stepMatch` is used after a step-up end (`PaymentDetailState.kt:465-468`, `RefundDetail.kt:465`) and after an unclear answer to an approve (`PaymentDetailState.kt:472-487`, `RefundDetail.kt:475-482`). Before the fix those three routes always got `Unknown` and showed the "uncertain" notice. Now they can get `Own` (approved toast) or `Another` (the "taken by …" notice), the same as `PaymentsHost`, `RefundsHost` and `ReceiptsHost`.

1. **Can it say Own wrongly?** No. It compares the server's step decider id `decided.byUserId`, which existed before B3 and is not a new id, with `session.userId` through `NeoPersonRef.viewerMatch` (`core/common/.../core/model/NeoPersonRef.kt:128-134`). The comparison is exact and never uses the name. `Own` happens only when the server's fresh re-read says this same user decided that step, and then it is true.
2. **Fail-closed on null or blank?** Yes. A null or blank id on either side gives `Unknown` (`NeoPersonRef.kt:131`, tested in `NeoViewerMatchTest.kt:19-25`). `Unknown` keeps the old "uncertain" notice (`PaymentDetailState.kt:486`), and the step-up `done` check needs `== Own` (`:467`).
3. **Wording only, or could it enable or skip an action?** Wording, a toast and a list refresh only. In every branch the page takes `detail` from the server's fresh re-read (`again` / `after.value`, `PaymentDetailState.kt:337-342, 478-486`). It sends no request, and the enablement on the page comes from that server detail. On the step-up path, `Own` → `After.Done` (toast plus `Changed`, so the list re-reads). Otherwise it is `After.Open` with the server's words. Neither path skips a check or sends a second approve. The worst wrong outcome would be a wrong toast, and point 1 excludes that.

This makes the three routes behave like the main hosts. It removes an inconsistency and is not a new risk.

## Findings

**INFO-1.** The `PaymentRefusals.of(…, context = PaymentContext(viewerId = null))` default remains (`presentation/payables/PaymentWording.kt`, both `of` overloads). A new caller that forgets the context gets name-only words: it fails closed, display only. This was already in the report as left on purpose.

**INFO-2.** Fix 2's side effect on the unclear-approval and step-up checks (addendum) is safe and matches the other hosts. The S2 report's fix-round table describes fix 2 only as refusal wording. The lead may add one line saying it also enables the existing success and "taken" wording on those routes.

No HIGH, MEDIUM or LOW findings.

## Verdict

**MERGE.** S3 and the fix round change wording only. No request body, enablement or "is it me" decision reads a new id. The one decision path the fix round touched compares the pre-B3 server step id, fails closed, and changes only words, a toast and a list refresh. The person-ok marker is justified and rule 3 still catches the id variable. Mock ids stay in the mocks. build-rules, baselines, pins and risk-paths are unchanged.
