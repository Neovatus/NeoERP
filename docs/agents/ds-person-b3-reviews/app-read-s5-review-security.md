# DS-PERSON-1 B3 App read S5 (journals): security review (money, rights, data exposure)

Range: `NeoERP-App` `cf2b917e7..f367b625b` on `ds/person-1-b3-app-read`. The range has five commits:

- S5a red `efaa00ea3` and green `2be92bdb1`
- S5b red `1f53243d7` and green `9f98b5743`
- rule fix `65d03534c`

Reports: `b3-app-read-s5a-report.md`, `b3-app-read-s5b-report.md`.

This review is read only: no Gradle, no checkout, no commit. Paths are relative to `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/` unless stated.

## Checks

| Check | Result |
|---|---|
| Request bodies | Not affected. The new ids are response DTO fields (`AccountsA1Dtos`, `AccountsA4Dtos`) and refusal-detail keys. Every non-comment line added to the mappers is a `NeoPersonRef.of(id, name)` construction (`data/mapper/JournalsMapper.kt`, `ScheduledReversalMapper.kt`). |
| Do post, approve, reverse, cancel or "Post my own journal" enablement, or any "is it me" decision, read a new id? | No. The diff adds no `viewerMatch` or `isViewer(`. The existing journal decisions all read the **detail** poster: `presentation/journals/state/JournalDetailViewModel.kt:684` and `:723` (`d.poster` / `rv.value.poster`, both via `repository.journal`), and `JournalEditorViewModel.kt:883`. That poster was already built from `dto.postedBy` before this range (`JournalsMapper.kt:128`, unchanged; the same line is at `cf2b917e7`). The poster that S5 adds ids to is the **list row** poster (`JournalsMapper.kt:49`), used only in list wording (`JournalsListState`). The other new people (submitter, updater, rejecter, importer, source requester/approver, authoriser, canceller, refusal poster/reverser, timeline actor and stand-in) only reach `who(…, viewer)`, `text(viewer)` or `approvedStep(…, viewer)`. Enablement still comes from the server's `JournalActions` (`allowed`/`blockedBy`). |
| History grouping | Folds by id only, and never with a null or blank id. `JournalDetailState.kt:557-560` `sameActor`: if either event has a job source, the sources must be equal. Otherwise the two events merge only when `a.actor.userId != null && a.actor.userId == b.actor.userId`. `NeoPersonRef.of` turns a blank id into null (`core/common/.../core/model/NeoPersonRef.kt:50`), so a blank id never folds. Names are never compared, so two people with the same name stay apart. A job event and a person event never merge (`null == source` is false). Grouping only collapses consecutive `UPDATED` rows into "{n} changes" (`:540-543`). It is display only. |
| `JournalsHost` reader id | `actorId` comes from `AccountsRoute.kt:1213` (`actorId.orEmpty()`), which is `session.userId` (`ui/shell/routing/NeoSmartContentArea.kt:455`). The list view model's `remember` now includes `actorId` (`presentation/journals/route/JournalsHost.kt:155`). Detail and editor contexts already had it as a key (`:437`, `:554`). A user switch therefore rebuilds all three. A blank id becomes null at `JournalContexts.list` (`viewerId?.takeIf { it.isNotBlank() }`) and in `RecurringBranch` (`actorId.takeIf { it.isNotBlank() }`). |
| Rule fix `65d03534c` (AutoReversalCard) | No id is shown. `presentation/journals/state/AutoReversalCard.kt:65` `val reader = ctx.actorId`. `reader` is used only as `JournalWording.who(it, viewer = reader)` (`:67, :110, :116`), which passes it to `NeoPersonRef.text(viewer)`; that function never renders the viewer id. Rule 3 had flagged `ctx.actorId` inside `text(…)`. This was a false positive: the id was an argument to `who()`, not text. See LOW-1 for the rule's coverage. |
| Mock persona ids | Stay in mock code. Only `data/mock/MockJournalsRepository.kt` and `MockScheduledReversalsRepository.kt` changed. They use the mock's own `caller.ref`. |
| build-rules, baselines, pins, risk-paths | Unchanged. `git diff --stat cf2b917e7..f367b625b -- build-rules docs/risk-paths.txt scripts '*baseline*'` is empty. `scripts/risk-check.sh cf2b917e7..f367b625b` → **RISK**, 17 paths (journal mappers, DTOs, domain, journal state and route files). That is the set this range should hit. |

## Findings

**LOW-1. The rule fix sidesteps rule 3 instead of opting out** (`presentation/journals/state/AutoReversalCard.kt:65`).

- What changed: rule 3 matches `actorId` but not `reader`. The S1–S2 fix round settled this same pattern with a `…ById` or `…UserId` name or a `// person-ok:` marker.
- Today this is safe, because `reader` only becomes a viewer argument.
- Failure scenario: a later `text(Res.string.…, reader)` or `"$reader"` in this file would show the user id, and `build-rules` would not catch it.
- Fix (non-blocking, next touch): rename the local to `readerUserId` so `\w*UserId` keeps it under rule 3. Calling it as `who(it, viewer = readerUserId)` is not inside a text call, so it is not flagged. Or keep `ctx.actorId` inline with a `// person-ok:` marker on the line, as `AccountsStepUpWords.kt:77` does.
- Optionally, teach rule 3 that a named `viewer =` argument is not text.

**INFO-1.** `AccountsWording.JournalWordsContext.viewer` keeps a `null` default (the KDoc says it "joins the lead's required-viewer sweep"). A caller that leaves it out gets name-only refusal words: fail-closed, display only.

## Verdict

**MERGE.** S5 is display only. No request body, enablement or "is it me" decision reads a new id; the journal post and reverse decisions read the detail poster id, which already existed before this range. History grouping folds by a non-null id only. `JournalsHost` passes `session.userId` with the right `remember` keys. No id is shown as text. Mock ids stay in the mocks. Build-rules, baselines, pins and risk-paths are unchanged. LOW-1 is guard hardening for the next touch.
