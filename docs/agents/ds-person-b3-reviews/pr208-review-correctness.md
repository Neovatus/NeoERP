# PR #208 · DS-PERSON-1 B3 App read · whole-PR correctness seat

NeoERP-FrontEnd PR #208, `ds/person-1-b3-app-read` → `develop`, head `f37e36127`. Diff `origin/develop...origin/ds/person-1-b3-app-read`
(390 files). BE contract: NeoERP-BackEnd `ed95c8013` (`docs/api/accounts-*.md`, `accounts-c.md#person-ids`,
`docs/api/fixtures/app/accounts/`). Read only: no Gradle, no checkout, no commit. Every line below checked with `grep`/`sed`
on the PR head. The slice reviews were read only after this view was formed.

## Verdict: FIX

One MEDIUM (the opening-import starter and withdrawer: the App reads, tests and documents an id the BE contract says is
not sent). The rest is LOW / INFO. The fix is small and docs-heavy; no money, rights or "is it me" decision is affected
(every gap fails closed: no false "(you)").

## Findings

### MEDIUM-1 · Opening-import starter and withdrawer: an id the BE never sends is read, tested and promised to users

- Code: `OpeningImportDtos.kt:75` adds `OpeningRunDto.startedBy`; `OpeningImportMapper.kt:106` builds the starter from it;
  `AccountsA2Transport.kt:809` reads `startedBy` in `APPROVAL_RUN_ACTIVE` details (sweep leftover 2, `d64024985`).
- Contract: `accounts-opening-items-import.md:37` (BE `ed95c8013`): "The other people on an import (`confirmedByName`,
  `withdrawnByName`, `startedByName`) stay name-only." BE code agrees: the run JSON sends only `startedByName`
  (`OpeningImportJson.kt:121`) and `APPROVAL_RUN_ACTIVE` sends only `startedByName` (`OpeningItemImportService.kt:741`).
  `startedBy` appears only in the audit record (`:807`).
- Withdrawer: `OpeningImportMapper.kt:57` is still `of(null, dto.withdrawnByName)`, so `OpeningImportWording.withdrawn(…, viewer)`
  (C11, S6b) can never say "(you)". `B3ReadS6bTest.kt:226-230` builds `ApprovalCard.Withdrawn` with an id by hand, and
  `B3SweepLeftoverStarterTest` feeds an invented `startedBy` key, so both pass on a shape the server never produces. The S6
  correctness review (`app-read-s6-review-correctness.md:26`) accepted the C11 row on that test.
- Failure scenario: the reader starts an approval run or withdraws an import; the card shows their name without "(you)",
  while the user guide (`docs/user-guide/accounts/opening-balance-import.md:65`, "The withdrawn notice says "(you)" when it
  was you, decided by your user id") and building-blocks (`docs/design/specs/building-blocks.md:1091`, "the opening import's
  withdrawn card say "(you)" by the ids") promise it. The sweep report's "the paused card … now says "(you)"" is not true.
  If the BE later sends a different key name, the App's guessed `startedBy` silently stays null. Fail-closed, so no false
  "(you)".
- Fix: either (a) remove the `startedBy` reads (DTO, mapper, transport) and the starter test, or keep them only with a BE
  backlog row; and in any case (b) correct the user-guide sentence and the building-blocks S6b line to "name only (the BE
  sends no id for the starter, confirmer or withdrawer)", (c) rename/rewrite `openingImportWithdrawnSaysYouByIdOnly` to pin
  the real shape (name only, never "(you)"), and (d) add one backlog row: "BE: send `startedBy` / `confirmedBy` /
  `withdrawnBy` beside the names on the opening-items import (B3 follow-up), then the App reads them".

### LOW-1 · building-blocks still says the B3 gaps "never say (you)"

- `docs/design/specs/building-blocks.md:1048-1049`: "the Period close names are names only (no ids, except the period history)
  and never say "(you)"", contradicted by S6b (period `statusChangedBy`, check journals' `createdBy` now read ids, :1088-1091).
- `:1080-1081`: "The server sends names only for import, recurring, automatic reversals and the suspense override (B3 gaps),
  so those never say "(you)"", contradicted by S5b / S6a / S6b in the same section.
- `:1111`: the receipt's approver is "(name only)"; since S4 (4.5) `ReceiptDetailDto.approvedBy` is read.
- The Define (§5 "Docs per slice") asked to remove these phrases as each slice landed.
- Failure scenario: the next builder reads the design-system page as the source of truth and treats these people as name-only.
- Fix: delete or reword the three phrases.

### LOW-2 · Journal import "discarded by" still drops an id-only discarder

- `presentation/journalimport/JournalImportWording.kt:375`: `import.discarder?.takeIf { it.name != null }`. R2 of the Define
  ("id or name": an act that happened is a person) applies to the discarder, which the mapper now reads with its id.
- Failure scenario: the server sends `discardedBy` with a `null` name, for example a former member with no stored name. The
  notice falls back to the sentence that names nobody, instead of "an unknown person". When that id is the reader, the
  "(you)" is lost.
- Fix: `takeIf { it.name != null || it.userId != null }`, as `CalendarTabHolder.statusTip` now does, plus one test.

### LOW-3 · The required-viewer sweep left defaults on the journal person words

- `presentation/journals/state/JournalWording.kt:504, 518, 527`: `who`, `postedBy` and `writer` keep `viewer: String? = null`.
  Every B3 site passes the viewer today (checked with grep). Two leftovers still rely on the default:
  `AccountsWording.timelineLine` (`AccountsWording.kt:546`) and `AccountsWording.versionConflict` (`:814`). Neither has a
  production caller; only `JournalWordingTest` and `AccountsWordingTest` call them.
- Failure scenario: a new caller forgets the viewer and compiles. That is the drift the sweep's PRINCIPLES 11 change exists
  to prevent.
- Fix: make `viewer` required on the three `JournalWording` functions and pass `null` explicitly where no reader is held.
  Delete the two test-only `AccountsWording` helpers, or give them a viewer. A backlog row is enough if the call-site churn
  is too large for this PR.

### INFO-1 · Stale KDoc

`JournalImportWording.kt:354-355` says "the import sends no uploader id". Since S6a `createdBy` is read. The decision stays
correct, because the server's `yours` flag decides "is it mine?" (R3, C9). Only the comment is stale.

### INFO-2 · Example copies: correct

All 73 App copies changed by the PR have the same blob as BE `ed95c8013:docs/api/fixtures/app/<same path>`, checked with
`git rev-parse` for each file. The BE's PR #113 changed 75 example files (`git diff 7dbabf660 ed95c8013`). The other two,
`accounts/setup/replace/200-{replay,success}.json`, are not kept by the App. The two `source.txt` files are App provenance.

### INFO-3 · BE id keys vs App DTOs: no other unread pair

A script paired every `*ByName` / `actorName` / `forName` / `byName` DTO field with its id sibling. The unpaired ones are:
- the opening import (MEDIUM-1);
- A2 reports `GeneralLedgerJournalDto`, `ListedJournalDto`;
- `TaxRateVersionDto`, `SieSettingsDto`;
- approval-limits proposals and stand-ins;
- the spreading DTOs.

For each of these the BE amendments (`accounts-a0/a2/a3/a4/b/c/h-se/approval-limits.md`) add no id key, or the key is out of
scope (spreading). Refusal readers in `AccountsA2Transport.kt:726-839`, `AccountsA4Transport.kt:125, 137` and
`JournalsMapper.kt:351-358` read each id beside its name. The C6 keys stay unread on purpose.

### INFO-4 · Null-viewer callers: the sweep list holds

Each `viewer = null` call (sweep report §1) was traced. None can word a person from a code the BE sends on that path:
- `PayablesSupport.kt:169, 234` falls through to `ReceiptRefusals` `ALREADY_POSTED`. The contract sends that only for receipts
  (`accounts-b.md:59`) and supplier refunds (`accounts-c.md:74`), and the supplier refund words it plainly
  (`SupplierRefunds.kt:577`).
- The `B3SweepLeftoverViewersTest` invoice and credit-note `ALREADY_POSTED` case is defensive: the contract does not list it.

### INFO-5 · Checks with no finding

- **History grouping.** It folds only by one job or one non-null user id (`JournalDetailState.kt:557-560`), never by name.
- **Mocks.** Journals, payables, receivables, refunds, periods and recurring now carry the persona's id. The calendar mock's
  seeded changers (`MockAccountsSetupRepository.kt:249`) are other people, name only: harmless.
- **Tests.** Every new `@Test` declares `: Unit` (149 added `@Test`; awk check on the diff).
- **Backlog row.** `docs/backlog.md:68` keeps spreading `writers[].id`, `change.proposedById` and the owner report
  `ownerUserId`. The PR does not touch `SpreadingDtos.kt` or `ApprovalLimitsDtos.kt`, and the existing
  `proposedById` / `ownerUserId` reads predate it.
- **Neighbour screens.** Hosts pass `LocalNeoViewerUserId` or the context `actorId` (`JournalsHost.kt:347`,
  `JournalImportBranch.kt:75`, `RecurringBranch.kt:263`, `ReceivablesHost.kt:332`), and the `remember` keys include the
  viewer.
- **"Is it me" decisions.** No new `viewerMatch` call.

## Re-check (fix round f37e36127..d492e5f6d)

Read only. I checked only this range, with `git diff` and `git grep` on `origin/ds/person-1-b3-app-read` at `d492e5f6d`.

### Verdict: MERGE

**MEDIUM-1: closed.**
- `OpeningRunDto.startedBy` is gone; `git grep "startedBy\b"` finds only the UI field `ApprovalCard.Paused.startedBy`.
- `OpeningImportMapper` and the `APPROVAL_RUN_ACTIVE` reader (`AccountsA2Transport.kt`) are back to `of(null, startedByName).takeIf { it.name != null }`. That is the develop behaviour, and it matches `accounts-opening-items-import.md:37`.
- `B3SweepLeftoverStarterTest` pins name-only for each of `VIEWER`, `OTHER`, `null` and an absent key, and pins "no name, no starter".
- The S6b withdrawn test now decodes through the mapper instead of a hand-built card.
- The user guide (`opening-balance-import.md:65`) and building-blocks now say the starter, confirmer and withdrawer are name only, never "(you)".

**LOW-1: closed.** The three building-blocks phrases are reworded, and no "never say (you)", "(B3 gaps)" or "(name only)" remains for these people.

**LOW-2: closed.**
- `JournalImportWording.discarded` keeps a discarder that has an id or a name, so an id-only discarder reads "Unknown person".
- No id and no name keeps the plain sentence.
- The red test is `B3Pr208FixTest`.
- INFO-1 is fixed too: the `ownReadOnly` KDoc is current.

**LOW-3: closed.**
- `viewer` / `viewerId` defaults are removed from the `JournalWording`, `CustomerBank`, SIE, spreading, budget and report helpers, and from the two spreading view models.
- The production diff touches only signatures and the three call sites below, so every other production caller already passed its viewer. Behaviour is unchanged.
- The three production calls that pass `null` are justified:
  - `JournalWording.who(name)` (`JournalWording.kt:496`): a bare name with no id.
  - `JournalImportWording.notYours` (`:343`): someone else's check by definition, with `isViewer` already cleared.
  - `JournalListingState.kt:199`: `ListedJournalDto` has no id keys, and the BE A2 amendment adds none.
- No caller that holds a reader id passes `null`. Checked with `git grep -E '(viewer|viewerId) = null'`: beyond the three above, only the null callers already accepted in INFO-4 remain.
- `AccountsWording.timelineLine` and `versionConflict` now take a viewer.

**Tests.** Every new or renamed `@Test` in the range declares `: Unit`.
