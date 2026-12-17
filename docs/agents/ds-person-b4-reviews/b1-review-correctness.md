# DS-PERSON-1 B4 slice B1: correctness seat review

**Verdict: MERGE**

Reviewed: BE `origin/ds/person-1-b4-define`, `git diff e8e778622..3c5013191` (red `31dc496b4`, green `15f7269b4`,
report `3c5013191`). Spec: `docs/agents/ds-person-1/b4-define.md` at `e8e778622`. Rules: workspace `docs/PRINCIPLES.md`
9–12; BE `docs/api/accounts-c.md` "Person ids beside stored names" (D2′). Read only, no Gradle (the builder's run is the
gate: red 6/6 failed for the reason under test, green 28 classes / 188 tests and `:architecture-tests` 132 tests, 0 failed).

`acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`, `acct/` = `services/accounts-service/src/test/kotlin/com/neovatus/accounts/`.
Line numbers are at `3c5013191` unless marked.

## Findings

No HIGH or MEDIUM.

### LOW-1: contract names too few answers for the run object's `startedBy`

- **Where:** `docs/api/accounts-opening-items-import.md:41` ("`approvalRun` on the detail, the approve and batch answers").
- **Fact:** the cancel answer `POST …/approval-runs/{runId}/cancel` also builds the run object
  (`acc/delivery/http/openingimport/OpeningImportControllers.kt:189`, `OpeningImportJson.run`), so it also sends `startedBy`.
- **Failure scenario:** an App or a reviewer reading the contract assumes the cancel answer has no `startedBy` and keeps
  a name-only path there; harmless today (additive key), but the contract is not exact.
- **Fix:** say "every answer that carries the run object (`approvalRun` on the detail, the approve/batch and cancel
  answers)". Docs only; can ride with A1 or the next BE docs commit.

### INFO-1: the `PersonIds.canonical` guard does not cover `writers[].id`

- **Where:** `acct/delivery/http/payables/PersonIds.kt:19-30` (`ID_KEYS`); writers key is the generic `id`.
- **Fact:** `canonical` walks by key name, and `id` cannot join `ID_KEYS` (every document id would be walked). The writers
  rule is pinned only by the direct assertion in `SpreadingPeopleIdsTest.kt:35-60` (detail and editor).
- **Scenario:** a later answer that embeds people as `{id, name}` with a raw subject would not be caught by the general walk.
- **Fix (optional, later):** a path-aware check (`writers[*].id`) in `PersonIds`, or accept the direct test as the pin.
  Not needed for this merge.

### INFO-2: `system` and e-mail are not exercised under every new key

- `system` is not used in the three new tests; e-mail only in the Owner's-own test (`OwnerSelfPeopleIdsTest.kt:61-66`).
  All five keys take their value from the one helper `personIdOf` / `JournalActor.userId` (`acc/domain/journal/Journal.kt:71-75`),
  whose unit test `acct/domain/journal/PersonIdOfTest.kt` covers the value classes, so per-key repetition adds little.
  No fix needed.

### INFO-3: pre-existing doc gaps left as they were (not B4)

- The 201 upload example (`docs/api/accounts-opening-items-import.md:236-259`) omits `approvalRun` and `confirm`, which the
  code always sends; step 4 (`:345-346`) lists a short run shape. Both predate B4; B4 correctly added the new keys to the
  example and the run shape (`:348`, `:376`). Leave to a docs sweep.

## What I checked

### 1. Every Define item, every writer of each key (`git grep` at `3c5013191`, main + tests + docs + fixtures)

| Key | Writers found | Result |
|---|---|---|
| `ownerUserId` | only `acc/delivery/http/approvallimits/ApprovalLimitJson.kt:149` (`personIdOf(r.ownerUserId)`); port field `OwnerSelfApprovalPorts.kt:31` stays the stored subject (D9); CSV has no id column (`OwnerSelfPeopleIdsTest.kt:68-70`) | done |
| `writers[].id` | `SpreadPersonJson` built at one place only, `SpreadingJsonMapper.kt:94` (`personIdOf(it.subject)`); type `String?` `SpreadingJson.kt:27`; domain writers stay subjects for the two-person checks (`SpreadingApprovalService.kt:102, 138-139, 171, 242`; untouched) | done |
| `change.proposedById` | only `SpreadingJsonMapper.kt:264` (`personIdOf(w.submittedBy)`, the `?: ""` gone); type `String?` `SpreadingChangeJson.kt:165`; no fixture holds `""` or a non-UUID (grep) | done |
| `confirmedBy` / `withdrawnBy` (opening import) | `OpeningImportJson.kt:67-68` (`?.userId`, sent as null before the act); other `confirmedBy` / `withdrawnBy` writers in journal import, SIE import and spreading versions already use `personIdOf` / `userId` (B3) or are stored fields | done |
| `approvalRun.startedBy` | `OpeningImportJson.kt:123`; reaches detail, approve/batch (`:135`) and cancel (`OpeningImportControllers.kt:189`) answers | done (doc LOW-1) |
| `APPROVAL_RUN_ACTIVE.details.startedBy` | `OpeningItemImportService.kt:742`, the only `APPROVAL_RUN_ACTIVE` with a starter; `:893`, `:921`, `:1068` carry no person | done; only an added map entry, no condition line changed (diff checked) |
| other `"startedBy"` writers | `OpeningItemImportService.kt:808` (APPROVAL_PAUSE audit, D1 kept); `shared/actions/…/ActionRuns.kt:138` is the action-finished **event** payload (record, read by realtime as recipient), not an answer; `ActionViews.status` sends no `startedBy` | out of scope by D1, correct |

Docs: `accounts-approval-limits.md:434-436`, `accounts-spreading.md:11-17` and `:362-363`, `app-flows/accounts-spreading.md:75`,
`accounts-opening-items-import.md:39-45`, `:256-258`, `:261-262`, `:348`, `:376`, `:465`, `:564`, leftovers
`accounts-budgets.md:37-38`, `accounts-a4.md:36` (matches `JournalImportValidator.kt:472-473`), `accounts-c.md:34-37`.
Types (`string|null`), "sent explicitly", which endpoints and the D1 sentence all match the code, except LOW-1.

### 2. D7 fold

The removed private `personId` (`SpreadingJsonMapper.kt:235-236` at `ef98c8130`) and `personIdOf` (`Journal.kt:71-72`)
are the same expression character for character (`UUID.fromString`, `toString`, `takeIf { it == s.lowercase() }`), so
history `actorId` is unchanged for UUID, upper-case UUID, `system`, null and login subjects. Builder also ran
`SpreadingHistoryMarksTest`.

### 3. D1 kept and pinned

`OpeningItemImportService.kt:808` unchanged (`run.startedBy.subject`). `OpeningImportPeopleIdsTest.kt:116-131` runs the
worker with a denying authority, reads `accounts.audit_outbox` and asserts the payload `startedBy == "fm-1"` (a login
subject, so it tells the subject from the id: a switch to `userId` would give `null` and fail), while the read beside it
sends `startedBy: null`.

### 4. Tests

- **Rule:** UUID → id (`OwnerSelfPeopleIdsTest:60`, `SpreadingPeopleIdsTest:44, 52, 68`, `OpeningImportPeopleIdsTest:67-87, 90-101`);
  login → null (all three files); e-mail → null (owner-self); absent proposer (`submitted_by = NULL`) → null, not `""`
  (`SpreadingPeopleIdsTest:78-81`); not-yet-acted confirmer / withdrawer → sent as null (`OpeningImportPeopleIdsTest:68-69, 75`).
  `PersonIds.pair` uses `sent`, so a missing key fails, not only a wrong value.
- **Fail on old code:** yes, by reading the old lines: old `ownerUserId` / `writers` / `proposedById` sent `akhan.login`;
  old opening JSON had no `confirmedBy` / `withdrawnBy` / `startedBy`. Matches the builder's red table (6/6).
- **Neighbours:** names asserted beside every id (`pair`); opening `createdBy` re-checked (UUID and login); detail and
  editor both checked for writers; login / e-mail text `absent` from the whole answer; `PersonIds.canonical` over every
  answer; company B gets 404 for A's import and schedule, and B's owner row is not in A's report (`totalElements` 3).
  Not asserted: unrelated keys in the same answers (acceptable: the code diff touches only the five keys; the neighbour
  contract tests cover shapes).

### 5. `PersonIds.ID_KEYS`

`+ ownerUserId, proposedById, startedBy` (`PersonIds.kt:28-29`). No answer in Accounts sends those names with a raw
subject any more (grep above); the event payload `startedBy` is never walked by `canonical` (the 11 users of
`canonical` read HTTP answers, and `OpeningImportPeopleIdsTest` reads the audit payload directly). The builder ran every
`*PeopleIdsTest` against the widened set. `writers[].id`: see INFO-1.

### 6. Pins and baselines

No changed file appears in `scripts/risk-check.sh` (grep of every changed basename: no hit); no change under
`scripts/` or `architecture-tests/`; no migration.

### 7. PRINCIPLES 12: Define citations re-checked at `ef98c8130`

All matched the cited text:
`ApprovalLimitJson.kt:147` (`"ownerUserId" to r.ownerUserId`); `SpreadingJsonMapper.kt:93` (writers raw subject), `:227`
and `:235-236` (private `personId`), `:269` (`w.submittedBy ?: ""`); `SpreadingChangeJson.kt:164` (`proposedById: String`);
`SpreadingJson.kt:25-28` (`id: String`); `Journal.kt:71-75` (`personIdOf`, `userId`); `OpeningImportJson.kt:64-66` and `:121`
(names only); `OpeningItemImportService.kt:741` (refusal without id) and `:804-812` (APPROVAL_PAUSE audit);
`OwnerSelfApprovalJdbcAdapter.kt:78`; `OwnerSelfApprovalPorts.kt:31`; `PersonIds.kt:19-28`;
`JournalImportValidator.kt:472-473`; `docs/api/accounts-opening-items-import.md:248` (`kc-sub-1f3a…`); `accounts-c.md:30-35`.
