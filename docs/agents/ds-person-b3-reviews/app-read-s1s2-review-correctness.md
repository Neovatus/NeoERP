# DS-PERSON-1 B3 App read lane, S1 + S2 · correctness seat

Range: NeoERP-App `origin/develop..cecafe7e7` on `ds/person-1-b3-app-read`, without the Define commit `09e335cb2`.
S1 `5112f4807` (red) → `f02d6c6a7` (green); S2 `156cde51e` (red) → `b6c20d94c` (green); reports `74a535e76`, `cecafe7e7`.
Read only: no Gradle, no checkout. Line numbers are at `cecafe7e7` (the working tree is at that commit), checked with grep.
Path abbreviation: `A/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`.

## What was checked, and the result

| Check | Result |
|---|---|
| Every S1/S2 Define row built or its deviation recorded | Rows 1.1–1.4, 2.1–2.9 built. Deviations recorded in the reports: 1.3 `refusal()` had no viewer (Define said "already viewer"); 1.4 the spreading hash lists; 2.1 the supplier `bankDetailsChanged` is drawn by no screen; C14 `MockRefundBook` left for S4. |
| DTO fields `String? = null` | All 15 new keys: `ItemStepDecisionDto.forUserId`, `TimelineEntryDto` / `ReceiptTimelineDto` / `RefundTimelineDto.actorId`, `PaymentWarningDetailsDto.byId`, `BankChangeRequestDto.requestedBy` / `decidedBy`, `BankDetailsChangedDto.byId`, `PayeeSnapshotDto.bankDetailsChangedBy`, `PaymentBankChangeDto.requestedBy` / `approvedBy`, `RefundPayeeDto.bankDetailsChangedBy` / `bankDetailsApprovedBy`, `RefundWarningDetailsDto.byId`. Each has the B3 KDoc. |
| Name and id from the same person | Each `NeoPersonRef.of(id, name)` pairs one role's id key with that role's own name key: `forUserId`/`forName`, `actorId`/`actorName`, `byId`/`byName`, `requestedBy`/`requestedByName`, `decidedBy`/`decidedByName`, `approvedBy`/`approvedByName`, `bankDetailsChangedBy`/`…ByName`, `bankDetailsApprovedBy`/`…ByName`, refund `changedBy`/`changedByName`. The BE sends those exact pairs (`PaymentRules.kt:594, 618`, `RefundRules.kt:267, 279`, `SubledgerApprovals.kt:729, 749`, `RefundApprovalService.kt:241`, `RefundStepApprovalService.kt:207` at BE `ed95c8013`). |
| "(you)" only by id, fail-closed | Every new site words the person through `NeoPersonRef.text(viewer, …)` / `resolveText()`. `isViewer()` (= `viewerMatch == Own`) needs a non-null id on both sides; `of()` turns a blank id into `null`. None of these S1/S2 reads has a server flag. No `viewerMatch` / `isViewer(` added in `commonMain` (`git diff … -- composeApp/src/commonMain \| grep '^+' \| grep -c 'viewerMatch\|isViewer('` = 0). `B3PersonReaders` asserts `Unknown` for a `null`, blank or missing id against the viewer `""` and `null`. |
| Stored names always shown | Name keys are still read. A name is dropped only by the existing `usableName` (e-mail, UUID, the id itself). An id with no name stays a person ("Unknown person"). The old `.takeIf { it.name != null }` became "id or name" (`ItemApprovalMapper.kt:74, 108, 132`; `SalesDocumentModels.kt` `TimelineEntry.of` / `person`). `RefundEditor.kt:204` still needs a name for the "pending by" sentence; that is the old A2m-3 rule and is unchanged. |
| Red commits | `5112f4807` and `156cde51e` hold tests and test resources only. Every red test decodes JSON through the real `AccountsJson` / transport / mapper, so it compiles on old code. It fails there because the id key is ignored (`expected:<Own> but was:<Unknown>`, `(you)` missing). The guards that pass on red (missing key keeps the name, C5, null id) are the right way round. |
| `@Test … : Unit` | All 43 `@Test` functions in `b3/B3ReadS1Test.kt` (21), `B3ReadS2Test.kt` (18) and `B3ReadS2StepUpUiTest.kt` (4) declare `: Unit`. The only `fun` without one is the nested helper `words` at `B3ReadS2Test.kt:253`. |
| 73 example copies | For all 73 changed `fixtures/app/accounts/**.json` files, `git rev-parse cecafe7e7:<app>` = `git rev-parse ed95c8013:docs/api/fixtures/app/<same>` in NeoERP-BackEnd: 0 differ. The 73 `SOURCES.md` rows name `ed95c8013` and the right blob (0 bad). They are exactly the App's rows among the 75 fixture files PR #113 changed (`git diff ed95c8013^1 ed95c8013`). |
| Spreading hash lists | Every `.json` line of `spreading/schedule/source.txt` and `spreading/change/source.txt` equals `shasum -a 256` of the copy at `cecafe7e7` (0 bad). The 1 + 22 changed lines and one provenance note per list are correct. |
| Neighbours | `ItemApprovalMapper.timeline` (all 6 callers pass `of(actorId, actorName)`), `documentTimeline` (2 production callers, both `LocalNeoViewerUserId.current`), `refusal()` (5 production callers, all pass the page reader id: `JournalDetailViewModel.kt:622` `context.actorId`, `PaymentDetailState.kt:395, 493`, `RefundDetail.kt:390, 491` `actorId`, `SpreadingDetailViewModel.kt:454` `viewerId`), the shared `SupplierBankViewModel` (supplier `SuppliersScreen.kt:221` and customer `CustomersScreen.kt:215` both pass the viewer), `RefundRefusals.of` (all 7 callers pass the viewer). The 4 edited older tests only gained the new `null` argument. The guard tests that pin "never (you)" (`PayablesPeopleA2m2GuardTest:102`, `ReceivablesPeopleA2m3GuardTest:50-116`) cover S3/S4 fields this range does not touch. |
| Design system | No string resource, token or component changed (no `composeResources` / `neoerp-tokens.json` in the diff). Every line uses existing strings (`core_fmt_name_you`, `core_label_person_unknown*`, existing sentence formats). |

## Rulings on the builder's calls

**(1) Step-up summary, rule 3 and `REQUESTER_ID_KEY`.** The screen shows a name there, never an id. `text(…)` in
`A/presentation/AccountsStepUpWords.kt:68` is the local summary lookup, which returns the value as a `String`. The id goes
only into `NeoPersonRef.of(requesterId, t)` at `:109` and `NeoPersonRef.of(t, null)` at `:112`. It reaches the screen only
through `resolveText()`, which gives the stored name, "Name (you)" or "Unknown person". `B3ReadS2StepUpUiTest`
(`noIdNoOtherRow`) proves that neither UUID is in the sheet text and that no `requestedBy` row or "Other detail" row
appears.

So the rule-3 hit was a false positive: the rule reads text, not types (`PersonDisplayRuleTest.kt:310-313` `idInText`
over `strippedLines`). The constant `REQUESTER_ID_KEY` (`:296`) is not a fix of a real leak. It is a way around the regex:
`ID` (`PersonDisplayRuleTest.kt:182`) does not match `REQUESTER_ID_KEY`. The outcome is correct, but the way it was done
hides the key from the rule for good. The rule has a reviewed opt-out for exactly this case (`// person-ok: <reason>`,
`PersonDisplayRuleTest.kt:41-42, 213`). See LOW-1. The baseline stays empty either way.

**(2) Supplier `bankDetailsChanged` id with no screen.** Correct to read it. `PayablesModels.kt:428`
`SupplierDetail.bankDetailsChanged` is set at `PayablesMapper.kt:195` and read by no presentation file (grep:
`bankDetailsChanged` in `presentation/` hits only the payment and refund warnings). The name was already mapped there
before B3. Pairing the id keeps the domain person whole (R2, PRINCIPLES 11). No screen and no rule reads it, so it changes
no behaviour. The Define's "supplier page (auto)" was a wrong fact, and the S2 report records it. The building-blocks
line claims it now says "(you)" (LOW-3).

**(3) Viewer added to `refusal()`, `SupplierBankViewModel` and `RefundEditorViewModel`.** Sound.
- `refusal(…, viewerId: String? = null)` (`ApprovalStepsRules.kt:304`) uses the id only for words (`taken`,
  `payeeChanged`). `reread`, `ownerOwn` and `submitFirst` do not depend on it. The Define marked these sites "already
  viewer"; they were not, so closing that inside 1.3's scope was right and it is recorded in the report.
- `SupplierBankViewModel.viewerId` (`SupplierBank.kt:259-260, 271`) is used only at `:586` `bankRejected(fresh.decider,
  viewerId)`.
- `RefundEditorViewModel.viewerId` (`RefundEditor.kt:268-269`) is used only for words (`view` `:284`, `RefundRefusals.of`
  `:324, 519, 531`).
- Both view models get it from `LocalNeoViewerUserId` (session `userId`, `NeoEnterpriseShell.kt:155`), never a name. The
  `remember` keys now include it, so a different reader gets a fresh view model.
- No offer or "is it me" decision reads the new value. The default `null` fails closed (no "(you)").

## Findings

**LOW-1 · Rule-3 escape by a renamed key instead of the documented opt-out.**
`A/presentation/AccountsStepUpWords.kt:77, 296`.
- Scenario: a later edit writes `raw(text(REQUESTER_ID_KEY))` or puts `requesterId` into a string template, which would
  put a raw UUID on the step-up sheet. `PersonDisplayRuleTest` item 3 no longer sees the key. Today there is no leak (see
  ruling 1).
- Fix: read the key inline as `text("requestedBy")` on `:77`, with
  `// person-ok: summary lookup of the requester's id; only decides "(you)", never shown`, and drop the constant.
  Alternatively, keep the constant and add the same marker. Either way, the exception is visible to the rule's reviewers.

**LOW-2 · Two S2 wording sites have no test.** `A/presentation/receivables/RefundEditor.kt:150, 204, 211` (`view(…,
viewer)`: the pending-by and recent-change lines) and `A/presentation/payables/SuppliersScreen.kt:608-618` (supplier
history `historyLine(h, viewer)`, `inline(viewer)`).
- Scenario: a later edit passes `null` again or swaps the asker and the decider. Nothing fails, because the mapper-level
  four-reader tests and the customer `historyLine` test do not reach these call sites.
- Fix: add one test per site: viewer id → "Name (you)", another or `null` id → the name only. Define §7 done row 1 asks for
  a test per row. These can go in S3's red commit.

**LOW-3 · Building-blocks says the supplier's `bankDetailsChanged` says "(you)"; no screen shows it.**
`docs/design/specs/building-blocks.md:1108`.
- Scenario: a reader of the spec expects a supplier-page line that does not exist.
- Fix: drop "the supplier's `bankDetailsChanged`" from the S2 sentence, or say "read (no screen shows it yet)".

**LOW-4 · C14 not applied to the mock bank people.**
`A/data/mock/MockPayablesRepository.kt:331, 374, 378, 387` still build the requester, the decider and the supplier's
`bankDetailsChanged` as `NeoPersonRef.of(null, actorName)`. The S2 report does not list this as left.
- Scenario: in the demo, the reader's own bank request, decision and step-up "Rejected by …" never say "(you)". S1 gave
  the mock persona id to the timelines (`actorId`, `:40`).
- Fix: use `NeoPersonRef.of(actorId, actorName)` at those four sites (Define C14). Or list them as left in the report.

**INFO-1 · Three detail hosts give the view model no reader id** (this predates the lane).
`A/presentation/payables/PayablesHost.kt:395`, `A/presentation/payables/SupplierRefundsScreen.kt:170` (payment detail) and
`A/presentation/receivables/ReceivablesHost.kt:286` (refund detail) construct the view model without `actorId`. On those
routes, the step refusal words (`APPROVAL_STEP_TAKEN`, `PAYEE_CHANGED_DURING_APPROVAL`) and the refund refusals never say
"(you)". The composable lines on the same page do, through `LocalNeoViewerUserId`. This fails closed and is not a B3
regression; the D-48 step success on those routes has the same gap. Fix later, as one backlog row: pass the host's
`actorId` (as `PaymentsHost.kt:116-125` and `ReceiptsHost.kt:178-185` do).

**INFO-2 · `refusal(…, viewerId = null)` and `RefundEditorRules.view(…, viewer = null)` have defaults.** All production
callers pass the reader today. A new caller that forgets it fails closed (no "(you)"). Making the parameter required would
make the compiler enforce it. Optional.

## Verdict

**MERGE.** All S1/S2 Define rows are built, or their deviations are recorded. The DTOs are nullable with default `null`.
Each name/id pair comes from one person. "(you)" comes only from the id and fails closed. Stored names are kept. The red
commits fail for the right reason. All 73 copies and both hash lists match BE `ed95c8013` byte for byte. Neighbour callers
all pass the reader. LOW-1 to LOW-4 do not block: fix them in S3, or log them as fix-lane rows.
