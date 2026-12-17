# DS-PERSON-1 B3 App read S4 (receivables documents): security review (money, rights, data exposure)

Range: `NeoERP-App` `2fd0cb1f2..cf2b917e7` on `ds/person-1-b3-app-read`. Commits: `c1e295bfc` (red tests), `c80568d61` (green), report `b3-app-read-s4-report.md`. This review is read only: no Gradle, no checkout, no commit. Paths are relative to `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/` unless stated.

## Checks

| Check | Result |
|---|---|
| Request bodies | Not affected. Every new field is a `String? = null` on a response DTO: receipt allocation `createdBy`/`undoneBy`, receipt `submittedBy`/`approvedBy`, receivables list `createdBy`/`submittedBy`/`approvedBy`/`postedBy`, refund `approvedBy`/`submittedBy`, sales document `createdBy`/`updatedBy`/`submittedBy`. Every added mapper line (excluding comments) is a `NeoPersonRef.of(id, name)` construction (grep of the `data/mapper/*` diff). |
| Post/approve/allocate/undo enablement and "is it me" decisions | No new id reaches them. No `+` line under `commonMain` adds `viewerMatch` or `isViewer(` (count 0). |
| New `viewerId` on the editors, allocate pages and receipt detail | Used for wording only. Each view model reads `viewerId` only to pass it into the refusal words: `PaymentRefusals.of(…, PaymentContext(…, viewerId))` or `ReceivablesRefusals.of(…, viewer = viewerId)`. Sites: `presentation/payables/PaymentAllocate.kt:92, 188`; `presentation/payables/PaymentEditor.kt:202, 317, 329, 715`; `presentation/receivables/Allocate.kt:72, 167`; `presentation/receivables/ReceiptDetailState.kt:203, 225, 253, 322, 343`; `presentation/receivables/ReceiptEditor.kt:236, 350, 362, 735`. |
| Where `viewerId` comes from, and user switch | Always `LocalNeoViewerUserId.current`, which holds `session.userId` (`ui/shell/NeoEnterpriseShell.kt:155`). It is part of each `remember` key, so a user switch builds a new view model. Hosts: `PaymentAllocate.kt:214`, `PaymentEditorScreen.kt`, `AllocateSheet.kt`, `ReceiptEditorScreen.kt`, `ReceiptsHost.kt`, `ReceivablesHost.kt` (`receiptViewer`), `RefundsHost.kt`. |
| Receipt "Already posted" | Shows "(you)" by id only, and fails closed. `presentation/receivables/ReceiptWording.kt`: `d?.poster?.text(viewer, Standalone) ?: "Unknown person"`. The `poster` is `of(postedBy, postedByName)` from S3 (`data/remote/AccountsA2Transport.kt`). `text` → `isViewer` returns false when either id is null or blank, or when the ids differ (`core/common/.../core/model/NeoPersonRef.kt:106-108`). The comparison never uses the name. |
| Mock persona ids (C14) | They stay in `data/mock/`. `MockRefundBook` gains `actorId: () -> String?` and is built only by `data/mock/MockReceivablesRepository.kt:1425`. No non-mock file references a mock persona id. |
| Masking, bank data | Not touched in this range. |
| build-rules, baselines, pins, risk-paths | None changed. `git diff --stat 2fd0cb1f2..cf2b917e7 -- build-rules docs/risk-paths.txt scripts '*baseline*'` is empty. `scripts/risk-check.sh 2fd0cb1f2..cf2b917e7` gives **RISK** with 31 paths (mappers, DTOs, domain models, the receivables and payables presentation files above). That is the set this range should hit. |

## Findings

**INFO-1.** `ReceiptRefusals.of` and `ReceivablesRefusals.of` still give `viewer: String? = null` a default (`presentation/receivables/ReceiptWording.kt`, `ReceivablesSupport.kt`). The fix round made the viewer parameter required in the other wording functions. A new caller that leaves it out shows the name without "(you)". That fails closed and only affects display. Make it required at the next change, as `PaymentContext` was (PRINCIPLES 11).

No HIGH, MEDIUM or LOW findings.

## Verdict

**MERGE.** S4 only changes what is displayed. No request body, enablement or "is it me" decision reads the new ids. The new viewer ids come from `session.userId`, are part of the `remember` keys, and only feed wording. "Already posted" shows "(you)" by id only and fails closed. Mock ids stay in the mocks. No build-rules, baselines, pins or risk-paths changed.
