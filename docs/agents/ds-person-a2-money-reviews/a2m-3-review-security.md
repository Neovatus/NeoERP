# A2m-3 (receivables) security review

- Range: `a680d4911..76198c62f` on `origin/ds/person-1-a2-money` (NeoERP-App): `7017aa33a` (red), `2313a0a31` (green), `aa771c2cf`
  (test fix), `76198c62f` (report).
- Seat: security (money and rights): refund approve and step-up, invoice writer note, write-off undo asker and confirmer (two-person
  rule), receipt post, customer refund payee bank details, separation of duties, audit "who did it".
- Sources:
  - `docs/agents/ds-person-1/a2m-3-report.md`;
  - `a2-money-define.md` §3.3 (C9 rows `RefundDetail.kt:456, 466`, the invoice contributor row) and §3.4;
  - my earlier `a2m-2-review-security.md`;
  - `scripts/risk-check.sh a680d4911..76198c62f` (RISK) and `docs/risk-paths.txt`.
- Read only. No Gradle run. Line numbers are at `76198c62f`. `P` = `composeApp/src/commonMain/kotlin/com/neovatus/neoerp/app/features/accounts`.

## Summary

The refund step's name compare is gone: `actorName` is deleted from `RefundDetail`, `RefundsHost`, `ReceiptsHost` and `ReceivablesHost`.
Every "is it me" on a refund step is `stepMatch` = `NeoPersonRef.of(decided.byUserId, null).viewerMatch(actorId)`
(`P/presentation/receivables/RefundDetail.kt`), the same raw-id rule as payments and journals.

How each claim is now decided:
- **Refund step-up end:** done only on Own.
- **Refund unclear answer:** Own → success; Another → `taken(decider…)`; Unknown → `accounts_common_error_result_uncertain`. Unknown
  never shows success and never says "taken by".
- **Invoice writer note:** only when the writer's `createdBy` id is Another (`InvoiceEditor.contributorNotice(viewerId)`, viewer from
  `LocalNeoViewerUserId`).
- **"(you)":** comes only from the ids:
  - writer: `createdBy` on invoices, credit notes, receipts and refunds;
  - approver: `approvedBy` on invoices;
  - receipt poster: `postedBy`;
  - write-off undo asker and confirmer: the server's `subject`, which since ID-1 is the user id.
- **Everything else:** submitter, refund approver, receipt approver, changer, reverser, undoer, timeline actor, list people and refund
  bank people are names only, so they can never read "(you)".

The server still decides every action, and no request body changed:
- `approveStep.allowed` and `ownerSelfApproval`;
- `TWO_PERSON_RULE`, `NOT_SUBMITTER`, `BANK_DETAILS_NOT_CONFIRMED`;
- the write-off undo two-person rule.

Counts: HIGH 0, MEDIUM 0, LOW 0, INFO 7.

## Findings

### 1. INFO: write-off undo: asker and confirmer by the server's subject; the App decides nothing from them
- `SalesDocumentMapper.kt`: `reverseRequester = NeoPersonRef.of(it.subject, it.name)`, `recoveryConfirmer = NeoPersonRef.of(it.subject, it.name)`.
  `WriteOffPerson` is removed.
- The App reads the asker only as "an undo was asked" (`SalesDocumentDetail.kt:163, 330`, `reverseRequester != null`) and for the words
  (`SalesDocumentDetailScreen.kt:141-150`, the facts and the gate fact). "(you)" comes from the subject id.
- `git grep '\.subject'` in receivables presentation at the base (`a680d4911`) finds nothing. No offer and no `ownerSelfApproval` was, or
  is, derived in the App from "asker == me". The confirm offer and the two-person refusal stay the server's.
- Behaviour change: an asker or confirmer with no name now reads "Unknown person" (was blank).

### 2. INFO: refund payee bank-change displays cannot mislead an approver about who changed the bank details
- The mappers read only the name fields: `bankDetailsChangedByName`, `bankDetailsApprovedByName` (`RefundMapper.kt`), warning
  `details.byName`, and `BANK_DETAILS_NOT_CONFIRMED` `changedByName` (`AccountsA2Transport.kt`). They never read an id-like
  `requestedBy` / `approvedBy` key.
- All bank people are `of(null, name)` and are worded with `text(null, …)`, so "(you)" is impossible:
  `RefundDetail.kt` warning line, `RefundEditor.kt` hint, `RefundWording.kt` refusal.
- A dated change with no name now says "an unknown person" (was a blank, which read like "changed by ."). That is clearer for an approver,
  not weaker.
- The pending sentence "someone other than {name} must approve" (`RefundEditor.kt`) shows only with a stored name. Otherwise it uses the
  plain sentence, so it never says "someone other than an unknown person".
- The bank-editor two-person rule and `BANK_DETAILS_NOT_CONFIRMED` stay server-decided.

### 3. INFO: receipt `postedBy` and the ALREADY_POSTED words
- `ReceiptMapper.kt`: `poster = NeoPersonRef.of(dto.postedBy, dto.postedByName).actedAt(dto.postedAt)` (new DTO fields `createdBy`,
  `postedBy`, `postedAt`, `submittedAt`, `approvedAt`), so "(you)" on the receipt's poster is by id.
- `ReceiptWording.kt` ALREADY_POSTED names the refusal's stored person with `text(null, …)`: never "(you)". No name gives "Unknown person"
  (was "Someone"). It reports what the server answered and makes no "another" guess.
- Note (pre-existing, not a security issue): `ReceiptDetailScreen` puts `d.approver` under the label "Posted by" when the receipt is not
  two-person (unchanged logic, only the type moved).

### 4. INFO: the mock `actorId = mock-actor-<name>` cannot reach a live server
- `MockPayablesRepository.kt:39` and `MockReceivablesRepository.kt:305` derive the id from `actorName` unless a test sets it.
- The mock repositories are built only when `NeoErpEnvironment.useMockData` is set (`P/../../app/di/NeoAppDi.kt:258-262, 282-286`); the
  live branch builds `ReceivablesRepositoryImpl` / `PayablesRepositoryImpl`. The same flag turns off session bootstrap and realtime
  (`NeoAppRuntime.kt:54`, `NeoRealtimeWiring.kt:16`).
- No mock id is sent or stored anywhere real. Even in demo mode it only feeds the mock's own two-person checks, which now compare ids
  instead of names (`MockReceivablesRepository.kt:416-440`). That is stricter than before.
- At worst a demo shows no "(you)", because the shell's viewer id differs from `mock-actor-…`. That is cosmetic.

### 5. INFO: stored names (BFL 5 kap.) are kept, including the removed key
- `accounts_receipt_title_reversed_on` ("Reversed on {date}") lost its last caller because a reversal now always names its person:
  "Reversed by {name or an unknown person} on {date}" (`ReceiptDetailScreen`, `RefundDetailScreen`). It is deleted in all four
  locales. This adds the person to the line; no name is dropped.
- `actedAt` / `named()` drop a person only when there is no id, no name and no time: submitter, approver, poster, undoer, changer, warning
  person, e-invoice registration changer.
- Timeline actors are kept by name.
- The list columns hide "Written by" only when no row names a writer (R-5). The bill column check is fixed from a dead null check to
  `name == null` (report LOW 1).

### 6. INFO: PII and company scope
- Every new display goes through `NeoPersonRef.text()` / `resolveText()`: a name, "(you)" or "Unknown person".
- There is no e-mail in the changed receivables files.
- No new person source: invoice, receipt, refund and write-off reads are company-scoped as before.
- The new ids (`createdBy`, `approvedBy`, `postedBy`, `subject`) are compared only, never shown.

### 7. INFO: pins and leftovers
- `risk-check.sh a680d4911..76198c62f`: RISK (receivables mappers, DTOs, domain, `RefundDetail`, transport, the mocks). Two seats are
  needed.
- The range adds only tests and a report, and no file under a `new:` glob. No new line is needed in `docs/risk-paths.txt`.
- `ReceiptEditorScreen` drops our `actorName` argument, and the other half's host defaults it. The remaining `actorName` parameters are
  A2m-5's. None decides anything.

## Verdict

**MERGE.** No HIGH, MEDIUM or LOW findings.
- The refund step decides on raw ids and fails closed on Unknown.
- The invoice writer note shows only for another writer by id.
- Write-off undo people use the server's subject, and the App decides nothing from them.
- Refund bank people are names only and never "(you)".
- No stored name is lost, and the mock ids stay in demo mode.
