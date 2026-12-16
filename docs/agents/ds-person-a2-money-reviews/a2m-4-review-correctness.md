# A2m-4 (bank and period close) · correctness seat

Range `3f770da17..1affe53fa` on `ds/person-1-a2-money` (NeoERP-App), read only with `git show` / `git diff`; no Gradle run.
Commits: `33b53ecff` red (tests only), `d90418da0` green, `1affe53fa` report. Spec: `docs/agents/ds-person-1/a2-money-define.md`
§3, §4, §6 (A2m-4). Report: `docs/agents/ds-person-1/a2m-4-report.md`. All line numbers are at `1affe53fa` unless marked.

## Summary

The display sites match the Define. Every name-only field (bank asker and decider, period status changer, refusal
changer, check-journal writer) is built with `NeoPersonRef.of(null, name)`. So it reads the name or "Unknown person" and
can never be "(you)": `isViewer()` needs a non-null id or the flag (`core/.../model/NeoPersonRef.kt:64-66`). The one place
where the BE sends an id, the period history, reads `actorId` and `byYou` (`PeriodsMapper.kt:52`). Absent vs nameless
follows §3.1. The bank-change and period-close flows behave the same apart from the wording. The open "is it me" site
was deferred on purpose (F1).

## Findings

1. **MEDIUM (carried, not introduced here)**: `PeriodCloseViewModel.kt:499-516` `doneByMe` still falls back to a name
   compare (`:511` `context.actorName != null && last.actorName == context.actorName`).
   - Evidence: Define §3.3 row `PeriodCloseViewModel.kt:507` wants three answers. When it is Unknown (no flag, a blank
     id), the sheet keeps the uncertain words. Today, if `byYou` is absent and either id is blank, a colleague with the
     same name who closed, reopened or locked the month with the same reason shows *this* reader the success toast
     (`:486`, `:530-531`).
   - Why it is open: the builder stopped here on purpose. Lead note L-417 (`docs/inbox/leads.md:4964`) says it waits for
     `viewerMatch` (#200) to reach develop. The behaviour is the same as before. The only change is that `byYou` is read
     once into a local (`:505`).
   - Fix: once #200 is on develop, apply `last.actor.viewerMatch(context.actorId)`:
     - Own → `succeed`.
     - Another → the "changed" notice.
     - Unknown → the uncertain words, with the sheet kept.
     - Then delete `PeriodCloseContext.actorName` (`PeriodCloseState.kt:47`).
     - Add the red tests the Define lists in §4 under "C9 period close".
   - This must land before the flow PR to develop. It does not block this slice on the flow branch.
2. **LOW**: red proof covers 8 of the 12 new tests. `d90418da0` added 4 tests that were never run on the old code
   (diff `33b53ecff..d90418da0`):
   - `BankPersonDisplayTest.kt:90-100`
   - `PeriodPersonDisplayTest.kt:123-137`, `:141-153`
   - `:155-165` (`aNamelessPeriodStateRefusalSaysAnUnknownPerson`)

   The mapper tests cannot compile on the old API, so red does not apply to them. `:155-165` is a behaviour test of
   `onPeriodState` (`PeriodCloseViewModel.kt:548-558`). On the old code `who` would be the empty `changedByName` from the
   mock refusal (old `MockPeriodsRepository` `wrongState`), which gives "is now closed — , …". So it would be red, but
   that was only shown by reading, not by a run. The report's "7 of 8 failed" (`a2m-4-report.md:72`) does not say that 4
   more tests came later.
   - Fix: one line in the report. No code change.
3. **LOW**: test gaps on "(you)".
   - (a) `BankPersonDisplayTest.kt:53-61` "never (you) by name" passes no viewer (`historyLine(h)` with
     `viewer = null`), so "(you)" was impossible anyway. Call `historyLine(h, "usr-anna")` with asker "Anna" to make the
     test meaningful.
   - (b) At the period site there is no test that the flag wins over the ids:
     - `byYou=false` with equal ids shows no "(you)";
     - `byYou=true` with no reader id shows "(you)".

     The mock never sends `byYou` (`MockPeriodsRepository.kt:153`, `:161`). Today only the mapper carries the flag
     (`PeriodPersonDisplayTest.kt:134-136`).
   - (c) There is no test with a blank reader id (`Fx.context(actorId = "")`). The core covers it
     (`NeoPersonRef.kt:65` `!viewerUserId.isNullOrBlank()`), but the site passes `context.actorId` raw
     (`PeriodCloseState.kt:518, 658`).
   - The null-id case is covered (`PeriodPersonDisplayTest.kt:77-80`). Mixed cases are covered in the mapper
     (`:130-136`: a blank id becomes null, and the flag rides on the ref).
   - Fix: add (a)–(c). These are cheap and display-only.
4. **LOW**: `PayablesMapper.kt:210-220` was edited outside this slice (Define F5 gives `:212` to A2m-2).
   - This was needed. `BankChangeRequest` changed its field types (`PayablesModels.kt:335-361`), so the mapper had to
     change in the same commit to compile.
   - The `PayablesMapper.kt#2` baseline row went from 27 to 23 (`person-display-baseline.txt:27`), and no line in the
     mapper's other rows changed.
   - Risk: the A2m-2 brief still counts 27 and lists `:212`.
   - Fix: the lead notes in Define §6 / the A2m-2 brief that `:212` is done and the row starts at 23.
5. **LOW**: `PeriodModels.kt:113-123` adds the extension `CalendarPeriod.statusChanger` and `withStatusOf` on an old-Mac
   model (`AccountsSetupModels.kt:299`).
   - This is correct today. The status cell uses it (`PeriodCloseState.kt:518`), and the nameless-with-date case is tested
     through `PeriodCloseFixtures.kt` (now `statusChanger?.name`) and `PeriodPersonDisplayTest.kt:51-58`.
   - Risk: Define F5 has the old Mac add a `NeoPersonRef` member to the calendar model. A member called `statusChanger`
     would quietly shadow this extension; Kotlin gives only a warning. If the member had different null rules, the
     Status cell would change without notice.
   - Fix: post a leads note so the old Mac names it `statusChanger` with the same null rule, or tell the new Mac to delete
     the extension in the same merge. `CalendarTabHolder.kt:174` still reads the name (old Mac).
6. **LOW**: `docs/user-guide/accounts/bank-details-reveal.md:32-33` says customer *and* supplier history show "an
   unknown person".
   - The supplier page is still old-Mac code that reads the name. `SuppliersScreen.kt:544` falls back to "someone", and
     `SuppliersScreen.kt:607-608` drops the asker or decider when the name is missing.
   - Fix: say "customer" until the old Mac moves `SuppliersScreen`, or note the gap.
7. **INFO**: `SupplierBank.askedByMe` (`SupplierBank.kt:197-199`) now always returns false.
   - No decision uses it. Its only caller in main code is `SuppliersScreen.kt:543` (`val mine = …`), and `mine` appears
     nowhere else in that file (grep count 1). The Define confirms this: `a2-money-define.md:396` says "nothing (`mine`
     unused)".
   - Its other users are the two test lines `SuppliersAndBankTest.kt:258, 273`. Both are now trivial.
   - The Define said "mark `@Deprecated` and stop nothing else" (`:234`). Changing the body goes past that, but it is
     harmless and the report lists it (`a2m-4-report.md:113`).
   - The asker's own refusal is still checked against the server (`SuppliersAndBankTest.kt:260-265`,
     `MockPayablesRepository.kt:355-356`).
8. **INFO**: the one Accounts assertion changed after the whole run (`SuppliersAndBankTest.kt:258`).
   - Risk: very low. The diff of that file is one line. Re-running that class compiles the whole `jvmTest` source set, and
     it passed (16 / 0). No production file has a later commit than the 4710-test run (the green commit holds all of them).
     A test-only assertion edit cannot change another test.
   - The next merge-batch run covers it. No separate rerun is needed.
9. **INFO**: `YearActorRef` no longer has a name (`YearCard.kt:80`).
   - No main code read `.name`. The grep finds only `YearCard.kt:141-147, 161-163`, and its one test reader was moved to
     `card.closed?.closedByName` (`PeriodCloseStateTest.kt` diff).
   - `isYou` (`:82`) did not change. A blank id `""` compares not-equal, so it is never "you".
   - The card still keeps its own "is it me" check instead of `NeoPersonRef`. A2m-1 (year-end) should fold it in.
10. **INFO**: `doneByMe` behaves slightly differently now that the getters are normalised (`PeriodModels.kt:448-456` over
    `NeoPersonRef.of`, `NeoPersonRef.kt:46-47`).
    - Blank names are now null, so `""` no longer equals `""`. Before, a session with a blank name could take another
      person's nameless entry as its own. This is safer (fail-closed).
    - A name with spaces round it now matches after trimming. This is very slightly looser.
    - Neither is tested. Both go away with F1.
11. **INFO**: other readers of the new deprecated getters also changed, for the better.
    - `YearActionController.kt:300` and `YearEndWizardViewModel.kt:386` (`details?.changedByName ?: …`) now go on to
      their fallback when the name is blank. Before, they showed an empty name.
    - `YearEndTexts.kt:296` drops a blank writer.
    - These are A2m-1 files, and none of them makes a decision.
12. **INFO**: `onPeriodState` now picks the person from the refusal when it has a name, else from the re-read
    (`PeriodCloseViewModel.kt:555`). The time still comes from the refusal first (`:556`). So the person can come from the
    re-read while the time comes from the refusal. The old code mixed them the same way, so this is not a regression.
13. **INFO**: the rules are met:
    - No Koin, `androidx.compose` or Koin import was added. The VM files have 0 such imports (`PeriodCloseViewModel.kt`,
      `SupplierBank.kt`, `PeriodCloseWording.kt`, `AccountsStepUpEnds.kt`).
    - `LocalNeoViewerUserId` is read only in composables (`CustomerBank.kt:143, 156` of the diff, inside
      `CustomerBankSection` / `CustomerPendingChange`).
    - No string key was added or removed. `accounts_stepup_msg_bank_rejected` is still used (`AccountsStepUpEnds.kt:81`).
      `accounts_customer_label_someone` is still used by `SuppliersScreen.kt:544`.
    - `NeoResult` is not touched (the feature keeps `AccountsResult`).
    - Docs changed: the three user-guide pages and `building-blocks.md:1040-1045`.
14. **INFO**: the baselines only shrank.
    - Only `person-display-baseline.txt` changed (`git diff --stat` for `*baseline*`, `*.xml`, `i18n/**` and
      `risk-paths`).
    - The row changes add up to −42: PayablesMapper −4, PeriodsMapper −4, A2Transport −6, StepUpEnds −2, SupplierBank −5
      and −1, PeriodCloseState −3, PeriodCloseViewModel#1 −6, YearCard −6, CustomerBank −5. That matches 812 → 770.
    - No row grew. `PeriodCloseViewModel.kt#7|1` did not change (it is the deferred site).
15. **INFO**: `PayablesMapper.decided()` (`PayablesMapper.kt:211-212`) is safe. The status enum has only
    PENDING/APPROVED/REJECTED (`PayablesModels.kt:312-315`), and an unknown status is already unreadable (`:215`). So a
    decider is never made up for a status nobody decided. Because a REJECTED request always gets a decider now, the
    "Rejected by someone else" branch (`AccountsStepUpEnds.kt:81`) can only be reached in theory.

## Checks asked for

| Check | Result |
|---|---|
| Each site matches the Define; ids read where sent; names never give "(you)" | Yes. `of(null, name)` everywhere a name comes alone; history `of(actorId, actorName, isViewer = byYou)` (`PeriodsMapper.kt:52`). The open site is F1 |
| No hidden change on the bank-change and period-close flows | None found. The only changes are words (nameless → "an unknown person") and the small `doneByMe` effect in F10. `canApprove`, `OWN_BANK_CHANGE` and the request and approve paths did not change. `actorName` was never read in `SupplierBankViewModel` or `CustomerPendingChange` before either (`3f770da17` `SupplierBank.kt:255-274`; `CustomerBank.kt:225` only passed it on) |
| `askedByMe` always false, no caller decides on it | Confirmed (F7) |
| `PayablesMapper:212` outside the slice | Needed; F4 |
| Calendar `statusChanger` extension | Correct; shadow risk F5 |
| `YearActorRef` without a name | Safe; F9 |
| Red proves each change; missing cases | 7 of the 8 red tests failed on the old code as claimed; 4 later tests were never run red (F2); gaps in F3 |
| Baseline shrank only; no other baseline grew | Yes (F14) |
| One Accounts assertion changed without a full rerun | Low risk (F8) |
| Strings, docs, architecture | OK (F13); one doc slip (F6) |

## Verdict

**MERGE** (into `ds/person-1-a2-money`).
- This diff adds no MEDIUM or HIGH.
- F1 is a MEDIUM carried over. The lead deferred it in L-417, and the behaviour has not changed. It must close, with
  red tests, before the flow PR to develop.
- F2–F6 can be done in the follow-up that closes F1.
