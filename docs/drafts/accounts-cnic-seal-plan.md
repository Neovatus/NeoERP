# Accounts: seal the Pakistani CNIC (D-130 E5): plan

Planner: BE planner · Opus · cnic-seal, 2026-12-04. Read-only plan against BackEnd `main` (`dbd8a922`); the step-up work on
`accounts/be-step-up` was read only where named. No Gradle, no stack: **no row counts from a live database** (see Q6).
Flow (inbox `docs/inbox/erp-lead.md`, 2026-12-04 reply): `accounts/be-cnic-seal`, cut from `main` after BE #67 (step-up,
V94) merges; migrations **V95** and **V96** reserved. Sources: D-130 (`.review-channel/lead-decisions.md:1104`), E5
(`docs/drafts/encryption-inventory.md:67,165`), D-115/D-129, `docs/PRINCIPLES.md`. `docs/domain/RULES.md` has no rule on
parties or tax ids (grep `cnic|national|tax.id|ntn` → no hit), so nothing there constrains this.

All BackEnd paths below are relative to `NeoERP-BackEnd/`; `A/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`,
`M/` = `services/accounts-service/src/main/resources/db/migration/`. Greps were run as `git grep -n -i <pattern> main -- <path>`.

---

## 1. The plaintext columns

Grep `cnic|national_id|nationalid` over `M/` → only three hits: `V26:51`, `V31:49`, `V31:291` (comment).

| Column | Definition | Constraints / indexes | Writers | Readers |
|---|---|---|---|---|
| `accounts.customers.cnic` | `VARCHAR(15)` null, `M/V26__b_receivables.sql:51` | **none**: the table's constraints (`V26:91-98`) and indexes (`V26:101-104`) name `code`, `tax_id_norm`, `status`, `name` only | Body `A/delivery/http/receivables/ReceivablesBodies.kt:70-71` (strips `-`, must be 13 digits, `CNIC` regex `:518`) → `CustomerInput.cnic` (`A/application/service/receivables/customer/CustomerService.kt:51`) → `Receivables.clean` `:412` → `A/infrastructure/persistence/jdbc/CustomerJdbcAdapter.kt:44` (insert), `:91` (update), `:169` (param) | Adapter `:205,:252`; domain `A/domain/receivables/Receivables.kt:87`; detail JSON `A/delivery/http/receivables/ReceivablesJson.kt:54` (**full value to every `CUSTOMER.READ` holder**); list item `:38-44` has no CNIC; `changedFields` `CustomerService.kt:480` (name only into audit) |
| `accounts.suppliers.cnic` | `VARCHAR(15)` null, `M/V31__c_payables.sql:49` | **none** (`V31:97-112`, indexes `V31:115-118`) | `A/delivery/http/payables/supplier/SupplierBodies.kt:49-50` (regex `:28`) → `SupplierService.kt:53,408` → `SupplierJdbcAdapter.kt:45,95,167` | Adapter `:194,:241`; domain `A/domain/payables/Payables.kt:84`; detail JSON `A/delivery/http/payables/supplier/SupplierJson.kt:38` (full value to every `SUPPLIER.READ` holder); list `:19-28` none; `changedFields` `SupplierService.kt:500` |

Contract drift: `docs/api/accounts-b.md:650` says the CNIC is "masked to the last 4 in lists for people without
`CUSTOMER.UPDATE`"; the code shows it in full on the detail and not at all in lists. This plan replaces that line.

**Search and uniqueness on CNIC today: none.** Customer/supplier search matches `code`, `lower(name)`, `tax_id_norm`
(`A/infrastructure/persistence/jdbc/ReceivablesReadJdbcAdapter.kt:56`, `PayablesReadJdbcAdapter.kt:40`); duplicate checks use
`tax_id_norm` and `vat_number` (`CustomerService.kt:455-460`; unique index `uq_customers_active_tax_id` `V26:101-102`,
`uq_suppliers_active_tax_id` `V31:115-116`). Grep `cnic` over `A/` returns no query, index or duplicate check.

## 2. Every copy

Grep `cnic` over `main` (all paths): 26 code/resource files; accounts hits are listed below, HR/payroll/user hits are out of
scope. Grep `customer_snapshot|supplier_snapshot|payee_snapshot|legalSnapshot|customerSnapshot|supplierSnapshot|payeeSnapshot`
over `A/` found the readers. Grep `taxId|tax_id` over `A/application/service/report` and `…/sie` → no hit (exports carry no
party ids).

| # | Location | What is stored / shown | Action | Reason |
|---|---|---|---|---|
| 1 | `customers.cnic` (`V26:51`) | plain 13 digits | **Seal** → `cnic_ct` + `cnic_last4`; drop plaintext in V96 | E5 |
| 2 | `suppliers.cnic` (`V31:49`) | plain | **Seal** as row 1 | E5 |
| 3 | `ar_documents.customer_snapshot` (`V26:250`), written at approval `A/application/service/receivables/document/ArDocumentApprovalService.kt:230,392` | `"cnic"` in JSON, frozen by `ar_documents_guard_update` (`M/V53__m5_write_off_reversal.sql:38-57`) | **Mask** in JSON (`cnicMasked`); full value **sealed** in a side table (§3.3) | C-32 legal content is frozen at approval (`docs/api/accounts-b.md:358`); a future print/FBR send needs the value as it was |
| 4 | `ap_documents.supplier_snapshot` (`V31:423`), `A/application/service/payables/bill/ApDocumentApprovalService.kt:222,357` | `"cnic"` in JSON; guard `V31:976-996` | **Mask** + side-table seal | C-20 (`docs/api/accounts-c.md:213`) |
| 5 | `ap_payments.payee_snapshot` (`V31:291-293`), `A/application/service/payables/payment/PaymentRules.kt:528-555` (`"cnic"` `:542`); taken at draft `PaymentDraftService.kt:206` and approval `PaymentApprovalService.kt:273`; guard `V31:1143-1146` | `"cnic"` in JSON | **Mask** + side-table seal | D-24 / LR-C10: payee NTN/CNIC kept for s.165 statements (`accounts-c.md:1629,1694`) |
| 6 | `ar_receipt_events.details.legalSnapshot.customer.cnic` (ADVANCE receipts) `A/application/service/receivables/receipt/ReceiptPostingService.kt:261-274` (`:268`); table `V26:561-575`, insert-only `V26:902-904` | `"cnic"` in event JSON | **Mask** in JSON + side-table seal keyed by the receipt | Advance is a legal document (seller + buyer snapshot) |
| 7 | `fiscal_outbox.payload.buyer.cnic` `A/application/service/fiscal/FiscalHook.kt:111-116` (read from row 3's JSON `:91`); payload immutable and equal across retries (`M/V59__m5_fiscal_state_integrity.sql:167-176`) | `"cnic"` in JSON | **Keep out** of the payload (`cnic: null`, `cnicSealed: true`); `FiscalSubmission` opens the side-table seal in memory and passes it to the provider (§3.4) | FBR DI needs the full buyer NTN/CNIC on the wire (PRAL DI API spec v1.12 `buyerNTNCNIC`); the store must not hold it. Provider is `NoopFiscalProvider` today |
| 8 | API answers: customer detail `ReceivablesJson.kt:54`, supplier detail `SupplierJson.kt:38`, invoice detail `ReceivablesJson.kt:132` (whole snapshot), bill detail `A/delivery/http/payables/bill/BillJson.kt:77`, payment detail `A/delivery/http/payables/payment/PaymentJson.kt:63,157` (`supplierBankSnapshot`), advance receipt detail `A/delivery/http/receivables/receipt/ReceiptJson.kt:86` | full CNIC | **Mask** (`cnicMasked`, no `cnic` key) | Masks by default (field-cipher.md, H1-13 parity) |
| 9 | Fixtures `docs/api/fixtures/app/accounts/payments/detail/200-submitted-draft-allocations.json:55`, `…/payments/withdraw/200-success.json:45` | `"cnic": null` | **Update** to `"cnicMasked": null` | Contract fixtures follow the wire |
| 10 | Domain classes `Customer` (`Receivables.kt:76-120`), `Supplier` (`Payables.kt:73-120`): Kotlin `data class` `toString` prints every field, `cnic` included (no override; grep `toString()` in both files → only bank types `:42,:49,:72`) | plain in any `"$customer"` | **Mask**: domain holds a `SealedCnic(ct, last4)` whose `toString` is the mask; plain only in the write input | No log line prints a party today (grep `log\.(info|warn|error|debug).*(customer|supplier|payee|snapshot|buyer)` → only `BankDetailsReencryption.kt:94`, counts); defence in depth |
| 11 | Audit payloads: customer/supplier CREATE (`CustomerService.kt:227-229`, `SupplierService.kt:230-233`), UPDATE (`changed` = field names, `:266`), receipt audit (`ReceiptPayloads.receipt`, `ReceiptPostingService.kt:279-281`; grep `cnic` → none) | no value | **Keep**; add masks before/after on a CNIC change (HR §8.2 parity) and `CNIC_REVEALED` for reveals | No value today |
| 12 | Domain events / outbox: `CUSTOMER_CHANGED` payload `CustomerService.kt:498-502` (id, code, status, change) | no value | **Keep**; `shared/domain-events/.../SensitiveFields.kt:13` already bans the `cnic` key (`PayloadScanTest.kt:13`) | Covered |
| 13 | Idempotency storage: `request_hash` only (`V26:305-306`, `V10:94-95`), no stored response | none | Keep | — |
| 14 | Exports (GL, journal listing, trial balance, statements, SIE 4, budget, CSV/XLSX/PDF writers under `A/application/service/report/export/`) | none (grep `cnic`, `taxId` → no hit) | Keep; a future party/register export (e.g. IRIS Annex-C sales register, `docs/api/accounts-h-design.md:216`) must take the CNIC from the seal by an audited, T1+ path | Not built |
| 15 | Issued documents (invoice PDF, credit note, payment advice, withholding certificates, s.165 statements) | not built (no docout/print/certificate class in `A/`, `git ls-tree` grep `issued|print|docout|certificate|annex` → none) | Future: render from the side-table seal server-side; file is envelope-encrypted (ADR-020) | `docs/adr/ADR-020-file-store.md:106`: the FBR DI request/response pair (holds the buyer CNIC) is an `ISSUED_DOCUMENT`, never downloadable |
| 16 | Logs of outside errors | not built; `docs/api/accounts-docout.md:228,621` already require stripping CNIC/NTN from stored error text and a log filter | Keep the rule; test it when the FBR client is built | — |
| 17 | Seeds / demo data / tests | No accounts seed or test sets a CNIC (grep `cnic` over `scripts/` → HR seeds only; over accounts `src/test` → only `CountryPackDataTest.kt:252-253`, a pack rule) | Nothing to scrub; the new tests use a made-up value like `00000-0000000-0` | — |
| 18 | Pack rule `M/../packs/2026.2/invoice-content-rules.csv:25,61` (`customer.cnic` REQUIRED for unregistered buyers above the threshold, `UNCHECKED`) | rule data, no value | Keep; when C-33 is enforced it checks **presence** via `cnic_last4`/`cnic_ct`, never the value. Note: no code calls `invoiceContentRules` today (grep `invoiceContentRules(` → port + adapter only) | C-33 not wired (finding, out of scope) |
| 19 | `tax_id` holding an individual's CNIC (PK individuals' NTN is their 13-digit CNIC; contract `accounts-b.md:426` "PK NTN / CNIC") | plain in `customers/suppliers.tax_id` + `tax_id_norm` (unique index, search `LIKE`), copied as `taxId` into rows 3–7 and into `ap_documents` duplicate check (`ApDocumentReadJdbcAdapter.kt:234-239`) | **Judgement Q1** | The same number in another column is the same risk |

Counts: **2** plaintext columns; **19** rows in the copy table (6 to seal or mask with a side-table seal: rows 1–7 minus the
outbox, which stays value-free; 1 API row group of 6 endpoints; 2 fixtures; 1 open question, row 19).

## 3. Seal design

### 3.1 Master rows
- `customers` and `suppliers` gain `cnic_ct BYTEA` and `cnic_last4 VARCHAR(4)`; CHECK `(cnic_ct IS NULL) = (cnic_last4 IS NULL)`
  (a CNIC is always 13 digits, so it always has a last 4) and, until V96, `cnic IS NULL OR cnic_ct IS NULL`.
- Cipher: the **existing accounts ring** (`BankCryptoKeys`, `A/configuration/bank/BankCryptoConfig.kt:130-152`; env
  `NEOERP_ACCOUNTS_BANK_CRYPTO_*`) and `BankDetailsCrypto.SCHEME` (`A/infrastructure/crypto/BankDetailsCrypto.kt:211-219`). One ring
  per service (D-130 point 2); the scheme's labels are fixed and only labels (`field-cipher.md` "A scheme never changes").
  A new small class `PartyIdCrypto` (accounts `infrastructure/crypto/`) wraps `FieldCipher(ring, SCHEME)` with
  `sealText`/`openText` and maps the kit's failures to 503 (codes: Q5). The `BankDetailsCrypto` bean's ring is shared by
  exposing the ring as its own bean (touches pinned `BankCryptoConfig.kt`, §7.4).
- Binding (associated data): `FieldBinding(companyId, table = "customers" | "suppliers", column = "cnic", rowId = party id)`.
  A blob copied to another party, company or column does not open.
- Key id/version: in the blob (`0x01 | len | keyId | ciphertext`), no key-id column (HR BE-2a amendment point 1,
  `docs/api/hrms-v2-h1.md:47`). Start-up key checks: the existing `bank_key_checks` already verifies this ring
  (`BankKeyChecks.validate`, `BankCryptoConfig.kt:148-150`), so no new check table.
- Rotation: `BankDetailsReencryption` (`A/infrastructure/persistence/jdbc/BankDetailsReencryption.kt`) also reseals `cnic_ct`
  (masters and §3.3) where `needsReseal`; procedure stays `docs/operations/bank-key-rotation.md`.
- Mask: normalise (`FieldMasks.normalise`), store `FieldMasks.nationalIdLast4("PK_CNIC", n)`; answers show
  `FieldMasks.nationalIdMasked` → `••••1234` (`shared/field-cipher/.../FieldMasks.kt:31-43`, HR D16 parity). See Q7 on the
  last digit.
- **Blind index: no.** Nothing searches or de-duplicates by CNIC today (§1, last paragraph). If a "same CNIC on another
  customer" warning is wanted later, add `cnic_fp` with `FieldCipher.fingerprint(companyId, "pk-cnic", n)`; that needs no
  re-seal, only a fingerprint backfill (Q8).

### 3.2 Writes and reads
- `POST`: `cnic` sealed in the same transaction; the plaintext column gets NULL from V95 on.
- `PUT` (today the full body: an absent `cnic` would clear the stored one once the App only holds a mask): **absent =
  unchanged, `null` = clear, string = replace**, for `cnic` only (Q4).
- Detail answers: `cnicMasked` (`••••1234` or null) instead of `cnic`. Lists unchanged (no CNIC).
- Reveal (§5): `GET /customers/{id}/cnic?reveal=true`, `GET /suppliers/{id}/cnic?reveal=true` → `{ cnic, revealSeconds: 30 }`.

### 3.3 Document copies: one side table (Q2)
`accounts.document_party_ids` (V95):
`company_id, source_type ('AR_DOCUMENT' | 'AP_DOCUMENT' | 'AP_PAYMENT' | 'AR_RECEIPT'), source_id, party_id, cnic_ct BYTEA NOT NULL,
cnic_last4 VARCHAR(4) NOT NULL, created_at`, PK `(company_id, source_type, source_id)`. Binding:
`FieldBinding(companyId, "document_party_ids", source_type.lowercase(), source_id, ownerId = party_id)`.
Written in the same transaction as the snapshot it belongs to (rows 3–6), replaced while the source is DRAFT/SUBMITTED
(payments re-take the snapshot at approval), frozen after: a guard trigger refuses UPDATE except `cnic_ct` alone
(rotation, both non-null, as `V72:58-60`) and DELETE except with a draft parent. The JSON snapshots keep `cnicMasked`.
Why a side table: the money tables' posted-immutable guards (`V53:38-57`, `V31:976-996`, `V31:1143`, `V26:902-904`) stay
untouched; one reseal path; one grant.

### 3.4 Fiscal send
`FiscalHook.payload` (`FiscalHook.kt:111-116`) writes `"cnic": null, "cnicSealed": <bool>`; `FiscalSubmission` (`:65-73`)
opens the `AR_DOCUMENT` seal after the claim, outside a transaction, and passes it on a new `FiscalDocument.buyerCnic`
field (redacted `toString`) to `FiscalProvider.submit` (`…/port/outbound/fiscal/FiscalProvider.kt:22`). The payload stays
equal across retries (`V59:167-171`), and nothing stored holds the value. Noop ignores it; the FBR adapter (Phase 5) puts
it in `buyerNTNCNIC`.

## 4. Migrations

### V95 `V95__cnic_sealed.sql` (additive)
1. `customers`, `suppliers`: `cnic_ct`, `cnic_last4`, the two CHECKs of §3.1.
2. `document_party_ids` + its guard trigger (raises `ACCOUNTS_POSTED_IMMUTABLE`, already catalogued) + grants in the
   role script (runtime role: SELECT, INSERT, DELETE, `UPDATE (cnic_ct)` only; the V94 pattern, step-up plan §2.1).
3. Value-free JSON from now on: `CHECK (… ->> 'cnic' IS NULL) NOT VALID` on `ar_documents.customer_snapshot`,
   `ap_documents.supplier_snapshot`, `ap_payments.payee_snapshot #>> '{supplier,cnic}'`, `ar_receipt_events.details #>>
   '{legalSnapshot,customer,cnic}'`, `fiscal_outbox.payload #>> '{buyer,cnic}'`. `NOT VALID` checks new and updated rows
   only, so V95 never fails on old data and the guards are not touched.

**Backfill (masters only), the ACC-R13/V35 pattern:** a start-up job `CnicBackfill` (like the deleted
`BankDetailsBackfill`, `git show 057af4bb^:A/infrastructure/persistence/jdbc/BankDetailsBackfill.kt:10-46`): system job,
all companies, batches `FOR UPDATE SKIP LOCKED`, refuses an ephemeral ring, idempotent. Per row it seals, **opens the blob
again and compares with the normalised plaintext (the decrypt test)**, and only then writes `cnic_ct`, `cnic_last4` and
`cnic = NULL` in one statement; a mismatch stops the job with a count, nothing changed. Logs counts only, plus
`remaining()` (the health and gate read). A migration cannot seal: the keys are not in the database.
**Snapshots are not backfilled** (Q3): rewriting posted JSON needs backfill branches in four money guards and the
fiscal-outbox guard.

### V96 `V96__cnic_drop_plaintext.sql`
1. `DO $$` refusal, as `V72:11-39`: counts plaintext in `customers.cnic`, `suppliers.cnic` and the five JSON places of V95
   step 3; any > 0 → `RAISE EXCEPTION 'ACCOUNTS_CNIC_PLAINTEXT_REMAINS: …'` (counts only, never values). Flyway stays at V95.
2. `VALIDATE CONSTRAINT` on the five NOT VALID checks; drop the "plain or sealed" CHECK; `DROP COLUMN cnic` on both tables.
3. `DatabaseGuards` catalogue: `migration("CNIC_PLAINTEXT_REMAINS")` (`A/delivery/http/error/DatabaseGuards.kt:105-113`).

**Order and rollback (Q6):** V95 + job merge first; every stack (both Macs, any shared stage) starts once and reports
`remaining = 0` and zero JSON counts; then V96 merges. Wrong order fails closed (V96 refuses, no data lost). Rollback of
V95 = forward fix (applied migrations are frozen); before V96 the plaintext is still there, so a bad seal loses nothing.
After V96 the value lives only in `cnic_ct`; the restore proof of the sealed copy is ACC-R13's remaining part (E8, hosted
stage), not this flow.

## 5. Law and reveal

**Must tax documents print the full CNIC? To confirm with an accountant.** What the repo and public sources say:
- Sales tax invoice to an **unregistered** buyer above the threshold needs the buyer's CNIC: pack rule
  `invoice-content-rules.csv:25` cites "STA 1990 s.23; STR 2006 Chapter XIV r.150R(13); ITO 2001", marked `UNCHECKED`;
  contract C-33 example (`accounts-b.md:359,1020`). Public: the 2019 rule making CNIC mandatory for sales to unregistered
  buyers above Rs 50,000 (Dawn, 2019-07, "CNIC mandatory for purchases over Rs50,000"); the current threshold is to confirm.
- FBR Digital Invoicing sends the buyer's 7- or 13-digit NTN/CNIC (`buyerNTNCNIC`, PRAL DI API technical spec v1.12, 2025).
- Withholding certificates and s.165 statements carry the withholdee's NTN/CNIC (D-24, `accounts-c.md:1629`); the
  certificate form and whether it prints the full CNIC: **to confirm with an accountant** (Income Tax Rules 2002).
So the full value is needed server-side for issued documents and FBR, never in lists or API reads: the seal design keeps it.

**Reveal rights and tier:**
- `GET /customers/{id}/cnic?reveal=true`: `ACCOUNTS.CUSTOMER.UPDATE` (who corrects the master; matches the contract's
  `CUSTOMER.UPDATE` line `accounts-b.md:650`); suppliers `ACCOUNTS.SUPPLIER.UPDATE` (`A/configuration/security/AccountsPermissions.kt:68,111`).
  Platform (Enter company) sessions 403 like the bank reveal (`SupplierBankChangeService.kt:508`, D-113). Q9.
- **T1** (`accounts.customer-cnic.reveal`, `accounts.supplier-cnic.reveal`), as bank reveal A93/A96
  (`NeoERP-BackEnd/docs/agents/accounts-be-step-up/plan.md:190,193`), sec-1 plan check §6.1/§6.5 "reveal of one record T1"
  (`docs/drafts/sec-1-plan-check.md:166,301,382`), HR `hr.employee.sensitive-reveal` T1 (`critical-actions.md`). Tiers only raised (L6).
- `PUT /customers|suppliers/{id}` with a `cnic` key: raised to **T1** by a tier rule (A103/A104 already raise on contact
  edits, step-up plan `:200-201`). Q4.
- Audit: `CUSTOMER`/`SUPPLIER` `CNIC_REVEALED` `{id, code}` (no value) in the same transaction, after the shared reveal
  limiter (`revealLimiter`, 60/h, ACC-R16); `Cache-Control: no-store` on the reveal and on refusals. Step-up challenges are
  audited by the kit (`security.step_up`).
- Not in this flow: reveal of a document's frozen copy (support tooling only, ADR-020:106 style) and personal-data erasure (T3, future).

## 6. API and App

- `docs/api/accounts-b.md`: §3.1a `cnic` row `:650` → `cnic_ct`/`cnic_last4`, masks, reveal; `:426` note on Q1; C-32 `:358`
  and `:461` (`customer_snapshot` holds `cnicMasked`, full value in `document_party_ids`); `:1228` body rule incl. PUT semantics;
  §6.5 fiscal payload `:2190`. `docs/api/accounts-c.md:189,213,316,357`. New endpoint rows for the two reveals.
  Fixtures row 9. `docs/modules/shared/field-cipher.md` "Users" (accounts CNIC). `docs/database/db-design.md` (V95/V96
  paragraph). `docs/security/critical-actions.md` (two reveal rows, PUT raise). Go-live row: the inventory's "ACC-R22" is
  already Norway SAF-T on main (`hosting-and-go-live-requirements.md:101`; last is ACC-R30): the old-Mac lead takes the
  next free ACC-R number when adding D-130 rows.
- Wire: `cnic` → `cnicMasked` on customer, supplier, invoice/bill/payment/advance snapshots; reveal answers `{ cnic, revealSeconds }`.
- **App batch (App on `main`, grep `cnic` in `features/accounts`):** only `PayeeSupplierDto.cnic`
  (`composeApp/.../accounts/data/remote/dto/PaymentDtos.kt:56`), never displayed; customer and supplier forms have **no
  CNIC field today**. Needs: DTO rename to `cnicMasked`; a PK-only CNIC field on customer/supplier forms (shows the mask,
  "Show" → reveal with the step-up sheet, hides after `revealSeconds`, `FLAG_SECURE`/snapshot cover per E11); edit sends
  `cnic` only when typed (absent = unchanged); snapshot cards show the mask.

## 7. Tests (red first, one per item)

1. `CnicAtRestTest`: create/update with a CNIC → `cnic` column NULL, `cnic_ct` set, `cnic_last4` = last 4; the row's text
   (`to_jsonb(row)::text`) never contains the 13 digits.
2. Masked reads: customer/supplier detail has `cnicMasked`, no `cnic` key; lists have neither.
3. Reveal: no `*.UPDATE` → 403; platform session → 403; stale sign-in → step-up challenge (T1); fresh → value, one audit
   `CNIC_REVEALED` without the value; 61st in an hour → 429; `Cache-Control: no-store`.
4. PUT: absent keeps, `null` clears, value replaces; T1 raise only when the key is present; audit masks before/after.
5. Snapshots: approve invoice, bill, payment, advance receipt → JSON has `cnicMasked`, no digits; one
   `document_party_ids` row opens to the value; the blob under another source id does not open.
6. Fiscal: outbox payload has no CNIC; a capturing fake provider receives `buyerCnic`; a retry's payload equals the first.
7. No CNIC in `audit` payloads, the domain-event outbox, error `details` (a 400 on a bad CNIC does not echo it), or log
   lines (capture appender); `Customer`/`Supplier` `toString` show the mask.
8. `CnicBackfill`: rows written at V94 with plaintext → sealed, decrypt-checked, plaintext NULL; idempotent; ephemeral ring
   refused; a forced mismatch leaves the row unchanged.
9. `PlaintextCnicColumnsMigrationTest` (as `PlaintextBankColumnsMigrationTest`): fresh DB has no `cnic` column; sealed data
   upgrades V95→V96 keeping values; plaintext in a master or any of the five JSON places → `ACCOUNTS_CNIC_PLAINTEXT_REMAINS`,
   version stays 95.
10. Rotation: `BankDetailsReencryption` reseals `cnic_ct` in masters and `document_party_ids`.
11. `DatabaseGuardCatalogueTest` (L46): new `CNIC_PLAINTEXT_REMAINS` is MIGRATION_ONLY (raised only in a `DO` block).
12. `DatabaseRoleTest`: grants on `document_party_ids`.
13. Step-up: `AccountsStepUpCoverageApiTest`, `CriticalActionCoverageArchitectureTest` (+ `AccountsNotCritical.kt`) with
    the two reveal rows; tier-rule test for the PUT raise.
14. Untouched and run once: `MoneyInvariantsTest` (no amounts change).

Pinned files to re-pin in the same BE commit (`scripts/risk-check.sh` KNOWN_FILES): `AccountsServiceContextTest.kt`
(head `"93"` at `:111` → 96 after step-up's 94), `BankCryptoConfig.kt` (ring bean), and `AccountsAuditWriter.kt` only if touched.

## 8. Questions for the G2 judge

1. **`tax_id` holding a CNIC** (row 19). Options: (a) leave it; (b) for PK, refuse a 13-digit `taxId` on a party with
   `buyerType = CONSUMER` or no STRN, with "enter it as CNIC" (the NTN field then holds 7-digit NTNs only); (c) seal
   `tax_id` too (breaks the unique index and `LIKE` search, needs a fingerprint). **Recommend (b)** with a follow-up row:
   smallest change that keeps a national id out of plain columns; registered persons' NTNs are public on FBR's ATL.
   Source: `accounts-b.md:426`, `ReceivablesReadJdbcAdapter.kt:56`, `V26:101-102`. To confirm with an accountant that a
   13-digit NTN of an individual is always the CNIC.
2. **Where document copies live.** (a) side table `document_party_ids` (§3.3); (b) `*_cnic_ct` columns on four money
   tables. **Recommend (a)**: no edits to posted-immutable guards, one reseal path. Source: `V53:38-57`, `V31:976-996,1143`.
3. **Snapshot backfill.** (a) refuse in V96 and reset any dev stack that has a posted CNIC (likely none: no seed writes
   one, §2 row 17); (b) backfill with temporary branches in five guards (V35 style), removed by V96. **Recommend (a)**: no
   real data exists (no pilot), money guards are not loosened. Source: `V72:6-8` precedent ("local stacks were reset").
4. **PUT semantics and tier.** `cnic` absent = unchanged / null = clear; raise to T1 when present. Alternative T2 (HR
   `sensitive-update` is T2). **Recommend T1**: a counterparty tax identity, not an employee record; same rule family as
   A103/A104. Source: step-up plan `:200-201`, `critical-actions.md` HR rows.
5. **503 codes when the ring is ephemeral or a blob does not open.** (a) reuse `BANK_DETAILS_KEY_UNAVAILABLE`; (b) HR's
   `FIELD_KEY_UNAVAILABLE` / `FIELD_CANNOT_OPEN`. **Recommend (b)**: correct name, same code across services. Source:
   `hrms-v2-h1.md:60` (BE-2b point 8), `BankDetailsCrypto.kt:207`.
6. **One merge or two.** (a) V95 + job, then V96 after both Macs report zero; (b) both in one merge, V96 refusing.
   **Recommend (a)**: the decrypt test runs on every stack before the drop, as ACC-R13 asks; costs one extra small merge.
   The planner could not count live rows (no stack); the lead runs the count query before the V96 merge.
7. **Mask digits.** CNIC's last digit is commonly read as the holder's sex (odd/even); last 4 shows it. (a) keep last 4
   (HR D16 parity); (b) last 3 + check digit hidden. **Recommend (a)** for one rule across HR and Accounts, flag to HR's
   lead; to confirm with a PK data-protection adviser. Source: `FieldMasks.kt:23-31`.
8. **Blind index.** None now (no search/uniqueness, §1). **Recommend no**; add `cnic_fp` only with a duplicate-CNIC
   warning feature.
9. **Reveal rights.** (a) `*.UPDATE` only; (b) also `INVOICE.APPROVE`/`PAYMENT.APPROVE` holders. **Recommend (a)**: those
   approvers see the mask and the frozen document; the full value is for correcting the master. Source: `accounts-b.md:650`.
10. **Reveal endpoint shape.** Accounts' `GET …?reveal=true` (bank pattern) vs HR's `POST …/reveal`. **Recommend the
    accounts GET pattern** (one style per service, step-up tier rules already handle it). Source: `SupplierController.kt:199-214`.
