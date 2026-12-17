# App PR #210 (DS-PERSON-1 B4 A1): whole-PR correctness review

**Verdict: MERGE**

No HIGH or MEDIUM. One LOW (a user-guide line, older than this PR, that the PR edits but leaves false), four INFO.

- Head: `origin/ds/person-1-b4-app` at `5701a0b53`. It includes `origin/develop` `b17a996a9` (#209) through the merge
  `99853f012` (`git merge-base --is-ancestor` is true; the two-dot and three-dot diffs are the same 16 files).
- Diff: `git diff origin/develop...origin/ds/person-1-b4-app`.
- Spec: BE `origin/develop` `docs/agents/ds-person-1/b4-define.md` §1-§5, §7 A1.
- Contract: BE `origin/develop` `docs/api/`.
- Read only. No Gradle run.
- I formed my own view first, then compared it with `a1-review-correctness.md` and `a1-review-security.md`.

`app/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/`.

## 1. The merge of develop

The merge `99853f012` has no conflict hunks (`git show --cc` is empty). The only #209 surfaces the PR touches are read-only
calls to `MockAccountsIds.me()` and `MockAccountsIds.myName()`. These read `MockEnterpriseData.signedIn`, whose one writer
is the per-app DI `SignedInPublisher` (`app/di/NeoAppDi.kt`, with `onClose { publish(null) }`). Nothing in the PR writes
`signedIn`, constructs a `SignedInPublisher` or calls `MockAuthRepositoryImpl`.

## 2. The mock fix `5701a0b53`: no new process-global state

- The mock adds `actor()` and `starter()` at `app/data/mock/MockOpeningImportRepository.kt:483` and `:486-487`.
  - Both are pure functions evaluated at the time of the act.
  - `actor()` is `NeoPersonRef.of(MockAccountsIds.me(), MockAccountsIds.myName())`.
  - `starter()` returns `actor()` when the existing instance flag `actorStartedRun` (`:28`) is true.
  - Otherwise `starter()` returns `NeoPersonRef.of(MockAccountsIds.of("Sara Lind"), "Sara Lind")`.
- There is no new `object`, companion `var` or top-level state. `OTHER_STARTER` is a private `const`. The hard-coded
  `STARTER_ID` is gone (PRINCIPLES 11).
- The #209 leak cannot come back through this PR:
  - The PR adds no writer of the mock "me".
  - The new test reads `me()` itself and does not assume "Mock Owner" (`B4A1PeopleIdsTest.kt:103-108`).
  - So the test also holds if an earlier class in the same JVM left a signed-in session behind.
- The demo is now consistent with the viewer. The shell's `LocalNeoViewerUserId` is the signed-in session's `userId`, which
  is the same value as `me()`. So the withdrawn card, and a paused card the person started, say "(you)", as the real server
  would.

## 3. "(you)" by id only, fail-closed

All new readers build the person in the data layer with `NeoPersonRef.of(id, name)`. Presentation decides "you" only through
`text(viewer)` / `isViewer` / `viewerMatch` (`core/common/.../NeoPersonRef.kt:106-109, 128-136`). These compare ids, never
names, and give Unknown (never Own) for a null or blank id on either side.

| Key | Reader (branch) | Check |
|---|---|---|
| `writers[].id` | `app/data/remote/dto/SpreadingDtos.kt:27, 124` (new `SpreadingPersonRefDto`, `id: String?`); `app/data/mapper/SpreadingMapper.kt:185`; domain `SpreadingModels.kt:406`; `presentation/spreading/state/SpreadingDetailState.kt:166, 264` | ok. The writer check moved from raw `it.id == viewerId` to `viewerMatch == Own`. The old check failed open for a `""` writer id (the `flow` reader coerces `null` to `""`) against a `""` reader. Branches keep `SpreadingNamedRefDto` (D3). |
| `confirmedBy` | `OpeningImportDtos.kt:125`; `OpeningImportMapper.kt:56` (`actedAt`, same as `JournalImportMapper.kt:41, 96`) | ok (seat deviation 1; superset of the Define's `takeIf`) |
| `withdrawnBy` | `OpeningImportDtos.kt:129`; `OpeningImportMapper.kt:58` (`named()`) | ok |
| `approvalRun.startedBy` | `OpeningImportDtos.kt:75`; `OpeningImportMapper.kt:107` (`named()`). The cancel answer goes through the same `run()` mapper. | ok |
| `APPROVAL_RUN_ACTIVE.details.startedBy` | `app/data/remote/AccountsA2Transport.kt:811`. `text()` at `:791` drops `JsonNull`; `NeoPersonRef` is imported at `:5`. | ok. Nothing draws it (F10). |
| `change.proposedById`, `ownerUserId` | `SpreadingChangeMapper.kt:143`, `ApprovalLimitsMapper.kt:207`, both `String?` and read through `NeoPersonRef.of` | no App change needed (F7, F8); confirmed |

**Contract match.** The BE `origin/develop` contract has the same keys and nullability:

- `accounts-opening-items-import.md:40-44, 257-262, 348, 376, 465`;
- `app-flows/accounts-spreading.md:75`;
- `accounts-spreading.md:14-16, 358-362`;
- `accounts-approval-limits.md:428, 434`.

## 4. Every reader swept (`git grep` on the branch head)

- **Opening-import people.** `startedBy`, `startedByName`, `confirmedBy`, `withdrawnBy` and `withdrawnByName` are read only
  in the DTO, the two mapper lines and the transport line above.
  - The same key names in the SIE, journal-import and approval-limits code are separate DTOs. The approval-limits refusal's
    name-only `confirmedByName` (`ApprovalLimitsMapper.kt:316`) is out of scope.
  - The screen reaches these people only through `ApprovalCard.Paused` / `Withdrawn`:
    - `OpeningImportPageScreen.kt:191` (`resolveText` with `LocalNeoViewerUserId`);
    - the withdrawn wording, with the viewer passed at `:215`.
- **`writers`.** One DTO field, one mapper line, two state functions. `SpreadingNamedRef` and `SpreadingNamedRefDto` remain
  only for branches (`SpreadingMapper.kt:181, 357`; `SpreadingChangeMapper.kt:127`; `SpreadingChangeDtos.kt:118`).
- **Test readers.** `SpreadingContractTest.kt:217` (`.name` on a `NeoPersonRef.User`) still compiles and holds.
- **Mock-dependent tests.** No other test pins the mock's withdrawer or starter by name ("Sara Lind", "withdrawn by"):
  - `OpeningImportPageTest` checks behaviour and codes only.
  - `Phase4FixesSizeTest.openingImportPausedRun` uses `actorStartedRun = true`, so the card already read `msg_paused_yours`
    before and still does.

## 5. Tests would fail on the old code

| Test | Fails on `origin/develop` because |
|---|---|
| `B3SweepLeftoverStarterTest` (run and refusal starter), `B3ReadS6bTest.openingImportWithdrawnIsReadById`, `B4A1PeopleIdsTest.openingConfirmerIsReadById` | old `NeoPersonRef.of(null, …)`: the own-id case reads Unknown and shows no "(you)"; an id with no name is dropped by the old `takeIf { name != null }` |
| `B4A1PeopleIdsTest.strictReaderTakesANullWriterId` | the strict decode of `"id": null` into `String = ""` throws |
| `B4A1PeopleIdsTest.theWriterLineNeverFiresOnANullOrBlankId` | old raw `==` matches writer `""` against reader `""` |
| `B4A1PeopleIdsTest.theMocksOpeningPeopleAreThePersonActingByTheirIds` | the old mock withdrawer and starter have no id (develop), or a fixed id other than `me()` (pre-LOW head `6719f8114`) |
| `B4A1OpeningCardsUiTest` paused and withdrawn "(you)" cases | the old mapper reads no id, so no "(you)" |

These are pins, not reds, and that is acceptable because the reds above cover the change:

- `theStarterWhoMayContinueReadsTheServersOwnSentence`;
- the "another / null / absent" cases;
- `spreadingWritersAreReadById` (the own-id case already worked through `flow`).

## 6. Docs against behaviour

- **`docs/design/specs/building-blocks.md:1093-1097`**: correct for the opening import. See INFO-1 for the writer-line wording.
- **`docs/user-guide/accounts/opening-balance-import.md:65`**: correct. The starter's name is shown only on the paused card
  when the reader may not continue; the seat's INFO-3 still stands and is optional.
- **`docs/user-guide/accounts/spreading.md:261`**: see LOW-1.

## Findings

### LOW-1: `spreading.md:261` promises "(you)" for people the App reads by name only

- **Where:** `docs/user-guide/accounts/spreading.md:261`: "Who wrote, proposed, paused, ended, reversed or approved a
  schedule reads as their name; your own reads 'Name (you)'".
- **Behaviour:** only the writers (this PR) and the proposer (`SpreadingChangeMapper.kt:143`) carry an id. These people are
  name-only (`NeoPersonRef.of(null, …)`) and can never read "(you)":
  - the pauser (`SpreadingChangeMapper.kt:76`);
  - the ender (`:83`);
  - the reverser (`:100`);
  - the last rejection (`SpreadingMapper.kt:255`);
  - the one-step approver (`SpreadingMapper.kt:478`).
- The Define puts these out of scope and proposes a backlog row (§1 "Not in scope", D10).
- **Scenario:** a user who paused a schedule sees "Paused by Ayesha Khan" without "(you)", but the guide says their own name
  reads "Name (you)".
- **Note:** the over-claim predates this PR. The PR edits this exact line, adding "wrote", and leaves it false.
- **Fix (docs only, one line):** "Who wrote or proposed a change reads 'Name (you)' when it is you, decided by your user id.
  Who paused, ended, reversed or approved shows the name only for now." Alternatively, keep the line and link the D10
  backlog row. This can ride with this PR or with the D10 row; it does not block the merge.

### INFO-1: building-blocks says the writer line fires "by `viewerMatch` only"

- **Where:** `building-blocks.md:1096-1097`.
- The App's own "reader is a writer" check is `viewerMatch` only.
- The line still also shows when the server answers `blockedBy = WRITER_CANNOT_APPROVE`, whatever the ids
  (`SpreadingDetailState.kt:271`). That is right: the server decides.
- **Optional rewording:** "the App's own writer check uses `viewerMatch` only; the server's `WRITER_CANNOT_APPROVE` still
  shows the line".

### INFO-2: the mock confirmer is still the uploader, not the person acting

- **Where:** `MockOpeningImportRepository.kt:365` (`confirmer = it.creator`, `usr-kari-nilsen`).
- After the LOW-1 round, the withdrawer and starter follow the person acting, but the confirmer does not.
- No screen draws the confirmer (D6, F12), so nothing visible changes.
- If a confirmer card is ever added, use `actor()` here too.

### INFO-3: the LOW-round mock change had JVM runs only

- The iOS and Android compiles in the report (`b4-app-a1-report.md:70-71`) predate `5701a0b53`.
- The change is plain `commonMain` Kotlin with no platform API, so the risk is negligible.
- Per L36, the next device or full run covers it.

### INFO-4: the test rig's page actor and the mock "me" are different people

- **Where:** `B4A1PeopleIdsTest.kt:104` withdraws through `rig.page(id, actor = KARI)`, while the mock records the withdrawer
  as `me()` ("Mock Owner").
- This is how the rig works: the mock "me" is the DI session, and the rig's actor is only the page's viewer.
- The assertion correctly uses `me`, not `KARI`. No action.

## Comparison with the slice seats

- I agree with both seats' MERGE and with their reader sweeps and red analysis.
- Their LOW-1 (mock fidelity) is closed by `5701a0b53`, with no new global state.
- Their INFO-4 (UI pin for `canContinue = true`) is closed by `B4A1OpeningCardsUiTest.kt:93-98`.
- New here:
  - LOW-1 (the spreading guide line, which the seats called correct);
  - INFO-1 (building-blocks wording);
  - INFO-2 (the mock confirmer);
  - the post-merge checks in §1 and §2.
