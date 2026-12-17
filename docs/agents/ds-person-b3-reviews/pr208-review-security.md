# PR #208 review · security seat (money, rights, data exposure)

NeoERP-FrontEnd PR #208, `ds/person-1-b3-app-read` → `develop`, head `f37e36127`. Whole diff
`origin/develop...origin/ds/person-1-b3-app-read` (390 files, +5485 / −1267). Read only: no Gradle, no checkout, no commit, no
PR comment. Line numbers are at `f37e36127`, checked with `git grep` / `git show`. `P/` =
`composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/presentation/`.

Read first: `docs/PRINCIPLES.md`, the Define `docs/agents/ds-person-1/b3-app-read-define.md`, the sweep report
`docs/agents/ds-person-1/b3-app-read-sweep-report.md`. Slice security reviews (`app-read-*-security.md`) read last.

## Checks

| Question | Result | Evidence |
|---|---|---|
| Request bodies read a new id? | No | Every new key is on a response DTO (`String? = null`); none of the 44 changed DTO classes is used in `encodeToString` / `setBody` / a `*BodyDto`. No added or removed line in `commonMain` mentions `BodyDto`, `setBody`, a digest, a binding or an idempotency key. |
| Enablement (approve/post/reverse/close/lock/confirm/withdraw/allocate) reads a new id? | No | `PaymentDetailRules.buttons` / `RefundDetailRules.buttons` gain `viewerId` (`P/payables/PaymentDetailState.kt:86`, `P/receivables/RefundDetail.kt:69`), but it only reaches `approveNote` → `stepLine` → `ApprovalStepsRules.line` → `blockedLine` (`P/approvalsteps/ApprovalStepsRules.kt:192-216`), i.e. words. Which button shows is still `a.approve.allowed`, `access.*` and the server's `blockedBy`. |
| Step-up digest / binding / completeness | Unchanged | `AccountsStepUp.incomplete` checks the server's summary keys (`P/AccountsStepUpWords.kt:55-57`), not the rows; `BANK_KEYS` unchanged (`:295-298`). The new `requestedBy` arm (`:112`) only adds a display row when no name was sent; it never becomes "Other detail". `NeoStepUpHost.kt` untouched. |
| "Is it me" decisions | No new call; one input change, see INFO-1 | `.viewerMatch(` call sites: 33 on develop, 33 on the branch, textually identical (line numbers aside). The persons those calls read (`JournalEditorViewModel.kt:883` detail `poster`; `BillEditor.kt:318` / `InvoiceEditor.kt:255` detail `creator`; `YearActionController.kt:253`, `PeriodCloseViewModel.kt:510`, year-end history actors; `CalendarYearLines.kt:57` `lastReopen`; `JournalEditorRules.kt` `creatorId`; `PaymentDetailState.kt:271`, `RefundDetail.kt:279` raw `byUserId`) are all mapped from keys that existed before B3; the mapper diffs touch none of them. `SieImportStamp.isBy` (`P/sie/imports/result/SieResultState.kt:35`) now also keeps a time-only stamp, which is `Unknown`, so `isBy` stays false. `JournalImportWording.kt:359` still decides by `yours` only (`viewerMatch(null)`). |
| "(you)" fail-closed, never by name | Yes | Core unchanged: `isViewer` = server flag, else non-null id equal to a non-blank viewer (`core/common/.../core/model/NeoPersonRef.kt:106-107`); `viewerMatch` blank/null on either side → `Unknown` (`:128-133`); `NeoPersonRef.of` drops a "name" that equals the id or looks like a UUID (`:49-55`). No added line compares names. History grouping folds only on a non-null equal id (`P/journals/state/JournalDetailState.kt:560`). |
| User id rendered as text? | No | No added `raw(…)` / `NeoText(…)` takes an id. Four new `// person-ok:` markers, each justified: `P/AccountsStepUpWords.kt:77` (summary lookup → `NeoPersonRef.userId` only) and `P/journals/state/AutoReversalCard.kt` (3 lines; `ctx.actorId` passed as `viewer`). The S1/S2 LOW-1 sidestep is gone (variable now `requestedById`, matched by rule 3's `\w*ById`). No `build-rules/**` file changed. |
| Viewer = signed-in `session.userId`; `remember` rebuilds on user switch | Yes | `LocalNeoViewerUserId provides session.userId` (`composeApp/.../ui/shell/NeoEnterpriseShell.kt:155`); `actorId = session.userId` (`ui/shell/routing/NeoSmartContentArea.kt:455`). Every new capture is in its `remember` / `rememberNeoViewModel` keys: `PayablesHost.kt:398`, `SupplierRefundsScreen.kt:173`, `ReceivablesHost.kt:292` (+ invoice editor, detail, receipt), `ReceiptsHost.kt`, `RefundsHost.kt`, `PaymentAllocate.kt`, `AllocateSheet.kt`, `PaymentEditorScreen.kt`, `ReceiptEditorScreen.kt`, `RefundEditorScreen.kt`, `SuppliersScreen.kt` / `CustomersScreen.kt` bank VMs, `JournalsHost.kt` (list + context), `JournalImportBranch.kt`, `RecurringBranch.kt`. |
| Mock ids stay in `data/mock` | Yes | No added line outside `A/data/mock/**` mentions `MockAccountsIds`, `Mock*` or `usr-`. |
| Bank-detail masking | Unchanged | Only person args change on masked rows (`PaymentMapper` `bank(it.oldMasked)` / `bank(it.newMasked)` kept; mocks still `mask(…)` / `maskBank(…)`); reveal timer untouched. |
| Gate files | Unchanged | No change to `docs/risk-paths.txt`, `build-rules/**`, baselines or `scripts/**`. `fixtures/app/SOURCES.md` changes with the refreshed example copies (Define C12, test resources). Risk-check: see below. |

## Findings

**INFO-1. Three detail pages now feed the reader's id into an existing "is it me" decision**
(`P/payables/PayablesHost.kt:398`, `P/payables/SupplierRefundsScreen.kt:173`, `P/receivables/ReceivablesHost.kt:292`).
- What changed: these `PaymentDetailViewModel` / `RefundDetailViewModel` constructions passed no `actorId` on develop (default
  `null`); they now pass `LocalNeoViewerUserId.current`. That id also reaches `stepMatch` (`PaymentDetailState.kt:271`,
  `RefundDetail.kt:279`), which decides the step-up end (`:468` / `:466`) and the unclear-approve outcome (`:478` / `:476`):
  success toast (Own), "taken by …" (Another) or uncertain words (Unknown). On develop these three routes always fell to
  Unknown.
- Why it is safe: the comparison reads the pre-B3 raw `byUserId`, never a new B3 key and never a name; blank on either side
  stays Unknown; the action itself is never sent again and no button changes. It aligns these routes with `PaymentsHost`,
  `RefundsHost` and `ReceiptsHost`, which already passed `actorId`. The S3 security seat recorded the same (S3 INFO-2).
- Failure scenario: none for money or rights. Only the claim "display only / no decision input changes" (Define §0) is
  slightly too strong for these three routes.
- Fix: none in code. One line in the PR body: "the payable/supplier-refund/refund detail routes now also get the reader's id
  for the existing unclear-approve and step-up checks (raw `byUserId`, fail-closed)".

**INFO-2. A few word helpers keep a `viewer = null` default** (`P/journals/state/JournalWording.kt:504, 527`,
`P/receivables/CustomerBank.kt:102, 137`, `P/sie/imports/result/SieResultTexts.kt:398`, spreading helpers). A caller that
omits it gets the name without "(you)": fail-closed, display only. The sweep made the refusal paths required; these are
out of its list. Fix: next touch, as the sweep did.

**INFO-3. The step-up `requestedBy` arm draws "Unknown person" when only the id is sent** (`P/AccountsStepUpWords.kt:112`).
The completeness check still reads the server's keys, so a missing `requestedByName` still marks a bank summary
incomplete (`:55-57`, `BANK_KEYS` `:295-298`). No id is shown. No fix.

No HIGH, MEDIUM or LOW findings.

## Risk-check

`scripts/risk-check.sh origin/develop..origin/ds/person-1-b3-app-read` → **RISK**, 115 paths, exit 0 (matches the sweep
report's 115). All hits are the expected Accounts globs (`data/mapper/**`, `data/remote/**`, `domain/**`, `data/mock/**`,
journals / recurring / payables / receivables / allocations / budgets / spreading presentation) plus the named guard tests
`ZM2ApproveGuardsTest.kt`, `ZM2Fakes.kt`, `ZM2GateCallersUiTest.kt`, `FormsFooterAndLeaveTest.kt`,
`TouchNumberKeyboardTest.kt`, `AllocationsContractTest.kt`. The guard-test diffs only add the newly required
`viewerId = null` constructor argument; no assertion is removed or weakened. No risk-paths, pin or baseline file changed.

## Verdict

**MERGE.** The PR reads the new person ids into display only. No request body, enablement, step-up digest/binding/completeness
or "is it me" decision reads a B3 key; the one decision input that moves (INFO-1) is the signed-in id against the pre-B3
step id, fail-closed. "(you)" goes through the unchanged core (flag first, else non-blank equal ids, never names). No id is
rendered; the four new `// person-ok:` markers are justified. Viewer ids come from `session.userId` and are in every new
`remember` key. Mock ids stay in `data/mock`; masking and gate files are unchanged.
