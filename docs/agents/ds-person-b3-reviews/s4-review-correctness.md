# DS-PERSON-1 B3 S4 (journals), D2′ on the journal keys and the S3 follow-ups: correctness review

Seat: correctness. Range `0a0fbfe21..3f4b2907f` on `origin/ds/person-1-b3` (NeoERP-BackEnd). I worked read-only: no
Gradle, no checkout, and I read files with `git show 3f4b2907f:<path>`.

Sources:
- `b3-define.md`, incl. "Lead decision D2′";
- `b3-s4-report.md`;
- my S3 review;
- the App at `origin/develop` **072069064**, which is the merge of #207.

Path shorthands:
- `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`
- `JD` = `acc/delivery/http/journal/dto/JournalDtos.kt`
- `JP` = `services/accounts-service/src/test/kotlin/com/neovatus/accounts/delivery/http/journal/JournalPeopleIdsTest.kt`
- `app/` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts/data/remote/dto/`

## 1. My S3 findings

| S3 finding | Status | Evidence |
|---|---|---|
| 2: App DTOs had to become nullable before S4 | **CLOSED** for S4 | At App 072069064, journal list `createdBy`, journal detail `createdBy` and write-off `subject` are all `String? = null` (`app/AccountsA1Dtos.kt:121, 346`, `app/SalesDocumentDtos.kt:525`). Rows 4 and 5 of my S3 table (SIE import `createdBy`, recurring contributor `subject`) are still open for S5. |
| 3: write-off `subject` sent raw | **CLOSED** | `ReceivablesJson.kt:161, 164` now send `.userId`. A red-proven test covers it (`writeOffUndoPeopleSendTheirIdsUnderSubject`): a login or `system` subject reads as `null` and never leaves. |
| 4: `OWN_BANK_CHANGE.requestedBy` | **CLOSED** | `.userId` in `CustomerBankChangeService.kt:220` and `SupplierBankChangeService.kt:310`. The value is unchanged. |
| 6: `eventDetails` mapped every event kind | **CLOSED** | Only `REVERSED` is mapped now (`ReceivablesJson.kt:238-252`), and the KDoc explains why. |

## 2. Slice S4 rows

Every row is present. The id always comes from the same actor as the name:

| Row | What | Where |
|---|---|---|
| a1, a2 | list `submittedBy`, `postedBy` | `JD:270, 274` |
| a3 | `lastRejection.byId` | `JournalReadService.kt:395`. It uses its own `JournalLastRejectionDto` (`JD:304-309`), so spreading's `LastRejectionDto` keeps its shape. |
| a4, a5 | detail `updatedBy`, `submittedBy` | `JD:430, 433` |
| a6, a7 | timeline `actorId` | `JD:462, 470` |
| a8 | `APPROVED_STEP` and `POSTED` `forUserId` | `JournalReadService.kt:263, 291` |
| a9 | `decided.forUserId` | `JD:555, 631` |
| a10 | source `requestedBy`, `approvedBy` | `JD:415, 417`. Machine facts, else the in-process approval: the same branch as the name. |
| a11 | import link `importedBy` | `JournalReadService.kt:136` |
| a12 | auto-reversal `authorisedBy`, `cancelledBy` | `JournalReadService.kt:316-317` |
| a13 | `ALREADY_POSTED` | `JournalPostingService.kt:180` |
| a14 | `VERSION_CONFLICT` | `JournalSupport.kt:42` |
| a15, journal half | `APPROVAL_STEP_TAKEN` | `JournalApprovalSteps.kt:73`. `decidedByUserId` is a non-null `UUID`. |
| a16 | scheduled reversals | `ScheduledReversalController.kt:168, 173` |

A grep of the journal, posting and reversal services and of the journal and reversal delivery code for `*Name" to` without an id beside it finds nothing.

**Service files.**
- `application/service/**` gains only map entries, read-model fields with `= null` defaults, and imports. Two existing values change: `OWN_BANK_CHANGE` `.subject` → `.userId`.
- No condition changed. The `last?.let` guard on `postedDetails` is unchanged.
- No migration, baseline or KNOWN_FILES pin was touched. `docs/risk-paths.txt` was changed in its own commit (3f13ab528).

**Null is sent.** The new fields are plain `String?` in data classes with no `NON_NULL` annotation. Every `JP` test reads them through `PersonIds.sent`, which asserts the key is present. `authorisedBy` is the one exception (see §3 and finding 4).

**Tests.**
- 7 new tests, all `: Unit`.
- I1: `canonical` runs on lists, details and refusals. `ID_KEYS` gained `authorisedBy`, `cancelledBy` and `importedBy`.
- I2: company B has its own posted journal (`JP:92-99`).
- I3: a renamed person.
- Login, e-mail, `system` and producer-subject cases: `JP:103-156, 254-278`.
- Red proof: 11 of 41 failed, each on a missing key or a raw subject.
- The guard-only parts are named in the report: the engine's defensive `ALREADY_POSTED`, and the spreading job's `authorisedBy`, which is a UUID in every rig.

**Examples.** All changes are additive. A diff normalised for ids shows only `+` key lines; the few `-` lines are trailing-comma moves. No existing value changed, and no published journal example held `"system"` under an id key (grep: none). The 43 journal files are `ContractExamples` output.

## 3. The four calls beyond the Define

1. **Shared `ApprovalDto.decided.forUserId`, which spreading answers now carry too: keep it.**
   - `ApprovalDecisionDto` is the one approval-block shape used by journals, payments, refunds and spreading (`JD:628-635`). Forking a spreading-only type would mean the same block with two shapes, against PRINCIPLES 11 and §3.1.
   - The change is additive, `null` in all 23 spreading examples (spreading has no stand-in decision in any of them), and the App reads with `ignoreUnknownKeys`.
   - D6 kept spreading's own *name* fields out of B3. It did not promise the shared block would stay frozen.
   - About the hand edits: the spreading examples are hand-written by design (fake ids, structural compare). Adding one key by script is therefore within their rules, and I5 ("no hand edits") applies to `ContractExamples` output.
   - The 6 spreading contract tests failed first and then passed (`delivery.http.spreading.*`: 255 tests, 0 failed), which proves the compare covers the new key.
2. **a11 `importedBy` follows `importedByName`, which is the import's `createdBy`: right.**
   - The name is built from `it.createdBy.name` (`JournalReadService.kt:136`), so the id must come from `it.createdBy.userId` to describe the same person. Taking `confirmed_by` would pair one person's name with another person's id.
   - The Define row a11 is what is wrong. It should say `journal_imports.created_by` (finding 2).
   - Whether "imported by" *should* mean the confirmer is a separate, pre-existing contract question, outside B3.
3. **Ids added to `ALREADY_REVERSED`, `AUTO_REVERSAL_STATE` and the engine's `ALREADY_POSTED`: right.**
   - These are the same family as a13: refusal details that name a person (Define §1 scope). The Define's inventory missed them.
   - Each id comes from the same actor as the name: `PostingEngine.kt:1335` reversal poster, `:1510` poster; `AutoReversalCancelService.kt:104` canceller.
   - `ALREADY_REVERSED` and `AUTO_REVERSAL_STATE` are asserted (`JP:61-62, 225-226`). The engine's `ALREADY_POSTED` cannot be reached by an API test, because the service refuses first. It is the same one-entry shape.
4. **`authorisedBy` still omitted when null (`NON_NULL`, `JD:128-129` and the detail twin): acceptable, keep it for B3, and record the exception.**
   - The key was already documented as "left out otherwise", and the App has `authorisedBy: String? = null` (`app/AccountsA1Dtos.kt:131, 365`). Leaving the key out and sending `null` read the same in the App.
   - Changing the inclusion rule would be a contract change outside B3.
   - Side effect of D2′: an authoriser whose subject is not a canonical UUID now makes the key **disappear** instead of carrying the raw text. That is the intended direction.
   - It is the only id key that breaks §3.1's "null keys are sent" rule, so name it in the Define and in `accounts-a1.md` (finding 3).

## 4. App #207: are all keys S4 can now null already nullable?

At App 072069064, these are the existing keys whose value can now be `null` and that the App reads:

| BE key that can now be `null` | App field |
|---|---|
| journal list `createdBy` | `String? = null` (`app/AccountsA1Dtos.kt:121`) |
| journal detail `createdBy` | `String? = null` (`:346`) |
| journal detail `postedBy` | `String? = null` (`:359`) |
| list and detail `authorisedBy` | `String? = null` (`:131, 365`) |
| write-off `reverseRequestedBy.subject` / `recoveryConfirmedBy.subject` | `WriteOffPersonDto(subject: String? = null)` (`app/SalesDocumentDtos.kt:525`) |
| `OWN_BANK_CHANGE.details.requestedBy` | not read. The App reads only the code (`PayablesSupport.kt:227`, `SupplierBank.kt:135`, `CustomerBank.kt:280`). |

All the other S4 keys are new, and the App does not read them yet (`ignoreUnknownKeys`).

A grep of `features/accounts/**` at 072069064 for non-null `String` fields with a person-id name finds only the approval UUID-column fields: `byUserId`, `userId`, `awayUserId` and `standInUserId` (`app/ItemApprovalDtos.kt:27, 37, 41, 118`, `app/ApprovalLimitsDtos.kt:85, 242, 244, 271, 276-277`). S4 still fills `byUserId` from `decidedByUserId.toString()` (`JD:555`), which is never null.

**So no key S4 sends as `null` falls outside the nullable set.**

## Findings

1. **INFO**: S4 rows a1–a16, D2′ on the journal keys and the S3 follow-ups are complete and correct. Service files only gain entries. The examples are additive. Every S3 finding addressed by S4 is CLOSED.
2. **LOW (Define)**: Define row a11 names `journal_imports.confirmed_by`. The pair actually built is `createdBy` (name and id, `JournalReadService.kt:136`). Correct the row. If "imported by" should mean the confirmer, open a separate contract row; it is not a B3 matter.
3. **LOW (Define/docs)**: `authorisedBy` (`JD:128-129` and the detail twin) is the one person-id key that is left out when `null` (`NON_NULL`), unlike §3.1. Keep it for B3, but name it as a known exception in the Define §3.1 and in `accounts-a1.md`. Optionally, move it to always-sent in a later contract round, together with the App.
4. **INFO**: Machine source: the name comes from `j.machine?.requestedByName ?: inProcess…`, while the id comes from `machine` whenever machine facts exist (`JD:413-417`). If a machine journal ever had a null `requestedByName`, the name would fall through to the in-process approval but the id would not. Machine and in-process sources are exclusive today, so the two cannot disagree. Aligning both on `j.machine != null` would make that structural. Not blocking.
5. **INFO (App, for S5)**: still open from S3: SIE import `createdBy: String = ""` (`app/AccountsSieImportDtos.kt:71`, read with the strict reader) and `RecurringContributorDto.subject: String = ""` (`app/AccountsA4Dtos.kt:156`). Both must become nullable before S5 nulls those keys.
6. **INFO**: The size is about 545 hand-written lines, above the 400 split mark, but only about 115 of them are main code. Not splitting is reasonable here. I read the code by row group as suggested.

No HIGH or MEDIUM findings.

## Verdict

**MERGE**. Findings 2 and 3 are Define and doc fixes for the lead. Finding 5 is the App precondition for S5.

Brief: unclear or missing — none.
