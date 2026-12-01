# HR-2 plan check (L40 + L41) — 2026-12-01

This is a paper check for HR's second App flow: sensitive employee data and the remaining record tabs (Pay, Personal, Documents,
Activity), plus `NeoApprovalCard`. It involved no code, no Gradle and no stack.

**Read against:**
- BackEnd `main` `5b4ab0a0`: `docs/api/hrms-v2-h1.md` (BE-1a block 2026-11-30, BE-1b block 2026-12-01, §3.1, §3.5, §4, §5.6–5.8,
  §6.1, §6.5–6.7, §8, §9, §10, §14, §16, §17), `hrms-v2-h4.md` H4-26, `hrms-v2-h0.md` H0-20/H0-24,
  `docs/security/*`, `docs/agents/hr-be-1a|hr-be-1b|hr-enter-company-scope`, and the hr/user/audit/accounts code.
- App `main` `6460ecbf3`: `docs/design/specs/hr-h1.md` (§4, §5, §7, §9, §12.6, §12.17), `approval-card.md`, `ess.md`,
  `hr-h2-h3.md` §17, `feature/hr`, `core/common` `NeoFeatureNetwork`, and `docs/agents/hr-1a|hr-1b`.
- Workspace: `RULES.md`, `PRINCIPLES.md`, `backlog.md`, and `.review-channel/lead-decisions.md` (D-59 and its addendum, D-97,
  D-105, D-112).

## 1. Findings that change the plan (read first)

1. **Bank changes can't ship without H4-26's approve path.**
   - J-3 (Jabran, 2026-10-10) says a second person approves every bank change. Contract §6.1 stores HR's direct bank change as a
     `WAITING` pay-details version.
   - The only endpoints that decide it are H4's: `/pay-details/{versionId}/approve · reject · withdraw · reveal` (CP-H4.0).
   - If BE-2b builds `POST /pay-details` alone, every HR bank change waits for ever.
   - So: **BE-2b builds H4-26's pay-details decision path**, with `approval_status`, `approved_*`, `requested_by_user_id` and
     `owner_self_approval` in V14 from the start (D9 "new tables per slice": no ALTER later).
   - The approvals-inbox item (`PAY_DETAILS_CHANGE`) stays with H2's inbox.
2. **`NeoApprovalCard` belongs to HR-2, ESS change requests to HR-3.**
   - The Pay tab's waiting card (hr-h1 §5 "Waiting change requests"; HR-1 and HR-7 in the review map) is the first user of the card.
   - ESS `hr.change_requests` (V15), `/me`, the change-request card on the record, app access and the `auth_time` re-sign-in are
     BE-3 / HR-3 (contract §6.9 slice list; D-59 OQ-6).
   - HR-2 draws the card for pay-details versions only. HR-3 reuses it for change requests and the ESS "own request" state
     (`NotYours` + Withdraw).
3. **No shared field cipher exists; the template is Accounts' `BankDetailsCrypto`.** It lives at
   `accounts-service/.../infrastructure/crypto/BankDetailsCrypto.kt` and has these parts:
   - Tink `AesGcmJce`;
   - a key ring with an active id;
   - AAD binding (service, company, table, row, purpose, owner);
   - a separate, never-rotated HMAC fingerprint key;
   - an "ephemeral → writes refused" local mode;
   - a re-encryption job (`BankDetailsReencryption`).

   hr-h1 §12.6 and D-59 OQ-2 say this scheme moves into `shared/field-cipher` (BE-2a), with Accounts moving later. That replaces
   H1-13's own AES-GCM text. Contract §3.1-7 still describes the old design: amend it in BE-2a.
4. **The Enter-company read-only grant lets `HR.EMPLOYEE.SENSITIVE.READ` and `HR.EMPLOYEE.EXPORT` through.**
   - `PlatformCompanyAccessService.isRead` admits any code ending in `READ`, `VIEW`, `LIST` or `EXPORT`
     (`user-service/.../platform/PlatformCompanyAccessService.kt:154,207`).
   - H0-24 and §4.3 require 403 `SENSITIVE_NOT_GRANTED` and `sensitive.view = NONE` for every Enter-company session.
   - BE-2b must refuse on `HrActor.platform` in every sensitive handler (reveal, pay details, sensitive documents, export), with
     one test per endpoint. Lead option: also exclude `.SENSITIVE.` codes in user-service (defence in depth).
5. **Activity needs an audit-service change.**
   - `audit_events` has no subject column (audit V1–V9).
   - The only read is the person-facing `GET /api/audit` (page/size, no subject filter, no machine read).
   - D-59 OQ-3 (lead) puts "internal audit read by company + service + subject" in BE-2. That means audit **V10** (subject type and
     id + index), `GET /api/internal/audit/events?companyId&service&subjectId&before&size`, and scope `audit.event.read` for the
     hr client in auth-service's catalogue.
6. **The Activity response must carry codes, not English sentences.**
   - Contract §8.3 returns `sentence`, which breaks four languages and the "copy from codes, never server text" rule.
   - It should return `{ at, actorName, kind, resource, action, params, reason, changes[] }`, and `:feature:hr` words it.
   - The App's `AuditWording` lives in `:composeApp` and can't be imported by a feature.
7. **Documents go to `:shared:file-store`, not `hr.document_blobs`.** Q6 was closed 2026-11-30 and hr-h1 §12.6 agrees. V14 holds
   only `employee_documents` metadata (with `file_id`). §3.1-10 still names `document_blobs`: amend it.
8. **Owner's own bank approval needs the holder count.** `/api/internal/iam/companies/{cid}/permission-holders/exists` exists, but
   `allowedClients` is Accounts and Payroll only. BE-2b adds the hr client there and the scope in auth-service.
9. **The App's network contract is too small for HR-2.**
   - `NeoFeatureNetwork` has GET, POST and PUT only. HR-2 needs:
     - DELETE (emergency contacts, documents);
     - multipart upload (documents, bank-change attachment, OQ-9); the runtime already has `NeoUpload`;
     - binary download into `NeoDownloadStore` / `NeoFileSaver`.
   - These are `:core:common` growth: one reviewed commit, as in HR-1a.
10. **Shared UI pieces are missing:**
    - `NeoApprovalCard` (spec approved 2026-10-09, never built);
    - a masked value with Reveal and a 30 s hide;
    - structured bank fields;
    - `NeoFileDownload`.

    Accounts has the bank pieces inside `:composeApp` (`SupplierBank.kt` `BankChangeSource`, `CustomerBank.kt`). HR can't import
    them. **Lift them into `:designsystem`** (shared components first), and keep Accounts on them by a later move or an adapter.
11. **D-59 OQ-A3 hid Pay/Time/Leave until each area ships.** HR-2 un-hides Pay, Personal, Documents and Activity. Time and Leave
    stay hidden (H2/H3, ADR-035).

## 2. Proposed scope of HR-2

**HR-2 = "Personal, pay details and documents on the employee record"** in `:feature:hr`, on the BE-2b/2c endpoints.

| Batch | Content | Contract / spec |
|---|---|---|
| **HR-2a** (App) | **Contract growth** in `:core:common` + `:core:network`: DELETE, multipart, download (one reviewed commit). **Shared components** in `:designsystem`: `NeoApprovalCard` (approval-card.md AC-1…AC-8; bank variant with `confirmTick`, `canReveal`), masked value + Reveal (30 s, hidden on background), structured bank fields (lifted from Accounts). **Personal tab** (FULL / WORK_ONLY, legal name with reason, preferred name, nationality, address, private contact, emergency contacts ≤ 5). **Pay tab** (sensitive block masked + Reveal, national id type/label, DOB masked year, tax residence, pension, union IS, holiday-pay route DK, PK EOBI/PESSI refs; direct sensitive edit with reason; bank change = WAITING version with reason + optional document; waiting card with Approve (tick) / Reject (reason) / Withdraw (maker) / Reveal new account; Owner's own; dated history; "Set in Payroll" salary note). **Add employee** gains national id + DOB (+ legal sex where the pack asks) for `SENSITIVE.UPDATE` holders. | H1 §4.4, §5.6, §6.1, §6.5; H4-26; hr-h1 §4, §5 Pay/Personal |
| **HR-2b** (App) | **Documents tab** (list, kinds, `hiddenCount`, upload ≤ 10 MB PDF/JPEG/PNG, download, soft delete with reason; IDENTITY/BANK only with sensitive codes). **Activity tab** (day groups, kind filter Job · Pay details · Personal; team-only sees Job only; wording in `HrRes` from codes). **Directory Export CSV** (`HR.EMPLOYEE.EXPORT`, no sensitive columns). | H1 §6.1, §8.2, §8.3; hr-h1 §4, §5 |

**Out of HR-2:**
- HR-3: ESS shell, `/me`, change requests (address, tax residence, legal name, ESS bank), the change-request card on the record,
  App access tab, `auth_time` re-sign-in, bank-change notice, `NeoBottomTabBar` / `NeoPhoneSheet`.
- H2: approvals inbox (`PAY_DETAILS_CHANGE` item).
- H4: hire wizard (bank at hire = first request).
- P1: the employee-facts sensitive block (D-59 OQ-7).
- P2: the salary line on Pay (Q18).

## 3. BE prerequisites (status today)

| # | Item | Status | Notes |
|---|---|---|---|
| B0 | BE-1a, BE-1b, Enter-company scope (PR #31) | **merged** (`5b4ab0a0`) | user V59 already seeds `HR.EMPLOYEE.SENSITIVE.READ/UPDATE`, `HR.CHANGE_REQUEST.DECIDE`, `HR.PAY_DETAILS.APPROVE` (Owner, HR Admin). No new user codes are needed for HR-2. |
| B1 | **BE-2a** `shared/field-cipher` | not started | See the list below this table. |
| B2 | **BE-2b** hr **V14** `hrv2_personal_sensitive` | not started | See the list below this table. |
| B3 | **BE-2c** documents, export, Activity | not started | See the list below this table. |
| — | Not needed | — | BE-3 (V15, `/me`, links, U-h1), `auth_time`, real e-mail/SMS notice. |

**BE-2a: `shared/field-cipher`.** It is security tier: second reviewer per the money/security guardrails.
- **Scope:** extract Accounts' scheme into a library: key ring, `key_id`, AAD binding, fingerprint/blind index (HMAC-SHA-256,
  separate key, company in the input), masks/`last4`, re-encryption reader, and "ephemeral → writes refused" outside local/test.
- **Config:** keys from config only (H0-20), with a start-up failure outside local/test.
- **Tests:** CP-H1.2 tests: `FieldCipherTest` (round trip, unique nonce, wrong AAD fails, old `key_id` reads),
  `SensitiveNeverLoggedTest`.
- **Accounts compatibility:** a compatibility test proving Accounts' ciphertexts open with the shared reader. Accounts' own move is a
  later lane (D-59 OQ-2).
- **Contract:** amend H1-13 and §3.1-7.

**BE-2b: hr V14 `hrv2_personal_sensitive`.**
- **Tables:** `employee_personal`, `emergency_contacts`, `employee_sensitive` (+ national-id claims, partial unique on the blind
  index among non-ended employees, H1-23), `employee_pay_details` with H4-26 approval columns, and `employee_documents` metadata.
  Each table gets the RLS kit and two-company adapter tests.
- **Rules:** `NationalIdRules` + `national-id-rules.csv` (§9, all UNVERIFIED), IBAN mod-97 + NO kontonr mod-11 (to verify).
- **Endpoints:** personal + emergency contacts; sensitive read / reveal / update; pay-details read / create + **approve / reject /
  withdraw / reveal** (H4-26). Quick add accepts `nationalId`, `nationalIdType`, `dateOfBirth`, `legalSex` (lifts BE-1b D4).
- **Reveal:** limit 60/h, `Cache-Control: no-store`.
- **Enter company:** refusal on `platform` (finding 4).
- **Holder count:** hr client on the holder-count read (finding 8).
- **Audit:** rows of §8.2 (masks only). `OutboxPayloadRules.SENSITIVE` already refuses sensitive names in outbox payloads; extend
  the list to the new fields.
- **Seed:** sensitive seed through the API or a dev seeder (finding in §8).

**BE-2c: documents, export, Activity.**
- Documents on `:shared:file-store`: scan hook, sniffed type, 413/415, download audit for sensitive kinds, 30-day purge, OQ-9
  attachment on an HR bank change.
- `GET /employees/export`.
- **audit V10** + internal subject read + `audit.event.read` scope (finding 5).
- `GET /employees/{id}/activity` returning codes (finding 6).

BE-2b and BE-2c may be one BE flow in two commit batches (as HR-1a/1b). The split keeps the audit-service change (another service,
ERP-lead area) out of the sensitive-storage review.

**Stack blockers (L44), each with an owner:**
- **HR field-cipher keys in the local `.env`** (AEAD key ring + fingerprint key; `HR_LIST_CURSOR_KEY` is already set). Owner:
  **Jabran** (secret values, never printed). Go-live row: managed keys before the first real data (Q9), plus a new P-row beside P-30.
- **File-store key on the dev stack** (backlog row "Local file-store key on the dev stack"). Owner: platform/ops, before the BE-2c
  API test.
- **auth-service machine scopes** for the hr client: `audit.event.read` and the permission-holders scope. Owner: BE-2b/2c builder,
  reviewed.
- **L41:** pull BE `main`, rebuild DBs (hr V14, audit V10), run `seed-demo-hr.sh`, then start all services. Owner: lead / tester.

## 4. App module steps (inside `:feature:hr`; registry already done in HR-1a)

1. **Contract growth** (`:core:common`, one reviewed commit; the root rebuild is expected once):
   - `NeoFeatureHttpMethod.Delete`;
   - `NeoFeatureNetwork.upload(pathSegments, file, fields)` over `NeoUpload`, refusals as `NeoFeatureRefusal` (413/415 codes);
   - `download(pathSegments) → NeoDownloadTarget`.
   - `:core:network` adapters pass through. Reveal answers are never cached or logged (`tag` without body logging).
2. **`:designsystem`:** `NeoApprovalCard` (+ `NeoApprovalCopy`), `NeoMaskedValue` (Reveal, countdown, hide on lifecycle pause and
   tab change), `NeoBankFields` (structured: holder, BIC/bank code, IBAN or local account with a checksum hint), `NeoFileDownload`
   (compact). Screenshot tests at the QA sizes, Larger Text and 667×375 (hr-h1 §12.17). Add a short dated UX-1 amendment in
   `approval-card.md`.
3. **Data:** DTOs and repositories for personal, emergency contacts, sensitive (+ reveal state held in memory only, cleared on
   `close()` and company switch), pay details + versions, documents, activity and export. Fakes follow the BE examples (D-85): masks
   in every fake response, reveal counting toward a 429 like the Accounts mocks.
4. **Record tabs:** `HrRecordTab` gains Pay, Personal, Documents and Activity.
   - Pay is drawn only for holders of `SENSITIVE.READ`.
   - A company-wide reader without the code sees the in-tab notice.
   - Managers get no Pay tab (HR-8).
   - Enter company gets the notice plus "Not shared with Neovatus" (J2).
   - Draw by `actions` only (`reveal`, `edit`, `approve`, `reject`, `withdraw`); `blockedBy` gives the "Only {role} can …" line.
5. **Strings:** `HrRes` keys `hr_pay_*`, `hr_personal_*`, `hr_doc_*`, `hr_activity_*` in en/nb/sv/da in the same commit. Country id
   labels (Fødselsnummer, Personnummer, CPR-nummer, CNIC …) come from `nationalIdType`, not from server text.
6. **Size tests** in `:composeApp` jvmTest for the public screens. L43 checks plus the iOS Xcode build (backlog 2026-12-01).
   Acceptance on iOS sim, Android and desktop in `en` and `nb`.

## 5. Old claims vs today's code

| Claim | Today | Verdict |
|---|---|---|
| H1-13: own AES-256-GCM, `key_id`, HMAC blind index in hr | hr-h1 §12.6 / D-59 OQ-2: shared cipher from Accounts' Tink scheme; none exists yet | **Changed**: BE-2a builds it; amend H1-13 and §3.1-7 |
| §3.1-10 `hr.document_blobs` behind `HrDocumentStore` | Q6 closed: `:shared:file-store` (exists: `FileStore`, `EnvelopeCrypto`, Postgres/S3/FS adapters) | **Changed** |
| §6.1 HR bank change → WAITING version, decided "through H4-26" | H4-26 endpoints scheduled at CP-H4.0 | **Changed**: pulled into BE-2b (finding 1) |
| §8.3 "ERP-lead ask if the internal query lacks the subject filter" | It lacks it (no column, no machine read) | **Holds (ask is due)**: BE-2c, audit V10 |
| §8.3 returns `sentence` | Breaks four languages / "copy from codes" | **Changed**: codes + params (finding 6) |
| H0-24 / §4.3: Enter company gets no sensitive data | user-service grants `.READ`/`.EXPORT` codes in READ_ONLY sessions | **Holds only if** hr refuses on `platform` (finding 4) |
| H4-26 Owner's own "per ERP-4 count read" | Holder count exists, hr client not allowed | **Changed**: add the client (finding 8) |
| approval-card.md: "built in the HR design-system checkpoint, before H1's screen build" | Not built; `NeoApprovalSteps` only | **Pending**: HR-2a |
| hr-h1 §5 Pay "Salary: the effective Payroll salary line where granted" | Q18 deferred to P2; BE returns `salaryNote: SET_IN_PAYROLL` | **Changed**: show "Set in Payroll" |
| hr-h1 §12.17 `NeoFileDownload` component | Not in `:designsystem`; `NeoFileSaver`/`NeoDownloadStore` exist in core | **Pending**: HR-2b |
| BE-1b D4: sensitive quick-add fields refused (`not_accepted`) | Still refused on `main` (`EmployeeController.kt:388`) | **Lifted in BE-2b**; App draws them in HR-2a |
| Contract §3.5 "synthetic test numbers" | `seed-demo-hr.sql` is SQL; ciphertext needs the key at seed time | **Changed**: API/dev seeder (§8) |
| hr-h1 §7 ESS edits, change requests in "H1" | BE-3 / HR-3 (D-59 OQ-6; §6.9 slices) | **Moved** to HR-3 |
| user V59 has `HR.PAY_DETAILS.APPROVE` for Owner, HR Admin | Yes (`V59__hr_v2_permission_split_defaults.sql`) | **Holds** |

## 6. Open decisions

### Lead can settle (sources named)

| # | Decision | Recommendation | Sources |
|---|---|---|---|
| **L1** | Scope | §2 (HR-2a/2b; ESS and change requests to HR-3). | Contract §6.9 slice list, D-59 OQ-6/OQ-A3, PRINCIPLES #5 |
| **L2** | H4-26 decision path in BE-2b | Approve, reject, withdraw, reveal + approval columns in V14; inbox item stays H2. | J-3 (Jabran 2026-10-10), H4-26, ERP-82; Personio "Propose + approval" for bank fields (TV) |
| **L3** | Field cipher design | Accounts' Tink key ring + AAD binding + separate never-rotated fingerprint key, per-field on top of disk encryption, masks by default. | GDPR Art. 32(1)(a); Workday encrypted national ids; Sympa key vaults |
| **L4** | Enter-company refusal in hr-service | Mandatory, with one test per endpoint. Also exclude `*.SENSITIVE.*` from `isRead` in user-service, with an explicit list (same rule style as `READ_SCOPE_CODES`). | RULES §13, H0-24, `docs/agents/hr-enter-company-scope` D3 |
| **L5** | Activity source | Keep D-59 OQ-3: audit-service is the system of record. The response carries codes. | D-59 OQ-3; SAP SuccessFactors keeps change audit and read audit apart |
| **L6** | Reveal | 30 s on screen, 60/h per person per company; config values. Reveal events logged as field names only. | Q15; SuccessFactors Read Audit |
| **L7** | Pakistan | Same controls as the EU countries (encryption, masks, audited reveal). | No PK data law yet; PECA 2016 s.16 identity information; large-customer direction |
| **L8** | Review | BE-2a and BE-2b reviewed by Opus high + an independent second seat (`/security-review` on diff + brief). BE-2c and the App get one Opus review. | PRINCIPLES #3; money/security guardrails (memory 2026-11-20); D-97 for the rest |
| **L9** | Shared UI | Lift the bank pieces from Accounts into `:designsystem`. Accounts moves onto them later (backlog row). | screen-standard "shared components first"; D-59 OQ-A2 |
| **L10** | Retention / erasure of ended employees' sensitive data | Not in HR-2. A go-live row (H4 ending). | §8 law table; go-live doc retention rows |

### Jabran only

- **J1 (blocker, not a decision):** HR field-cipher keys (AEAD ring + fingerprint key) in the local `.env` before BE-2b's API test.
  Values are never printed. You'll get the variable names and the generation command.
- **J2 (product):** hr-h1 §5 says Enter company sees "Not shared with Neovatus **unless the company grants it**". No such grant
  exists or is designed.
  - **Recommendation:** no grant in v2. Neovatus support never sees HR sensitive data, and the copy reads "Not shared with
    Neovatus."
  - **Why:**
    - GDPR Art. 32 and data minimisation; RULES §13 "the most dangerous permission".
    - Industry: Workday's government-ID security domains and SuccessFactors' role permissions never give vendor support default
      access (TV).
    - A grant can be a later, audited feature if a customer asks.

  Option b: build a company-side grant now. That is more scope, plus a new consent flow.
- **J3 (noted, HR-3, not HR-2):** `auth_time` sign-in change for ESS bank requests (D-59 OQ-6), and real e-mail for the bank-change
  notice (ess.md decision 11).
- Nothing else in HR-2 needs Jabran:
  - money rules are already decided (J-3);
  - codes are seeded (V59);
  - HRMS and `EMPLOYEE_REGISTER` are released;
  - standing merge per D-112 until the baton goes back.

## 7. Rules check (L41) for HR-2

- **RULES §3:** the Pay, Personal, Documents and Activity tabs follow the company's HRMS + `EMPLOYEE_REGISTER`. No new entitlement:
  `HR_POSITIONS` stays reserved.
- **§8 franchise / D4:** sensitive data is per employment (per company). The same person in Sialkot Mills has a separate record and
  separate ciphertext (AAD binds company + row). National-id uniqueness is per company only (H1-23).
- **§13 Enter company:** no sensitive values, no masks (`sensitive.view = NONE`), no export, no decisions (finding 4). Reads are
  double-logged as today.
- **§15 one inbox:** the bank-approval item joins the shared inbox in H2. HR-2 shows it on the record only.
- **Separation of duties:** the maker and the employee never approve; nobody edits their own pay details (H1-16, H4-26). Owner's own
  only when no other active holder exists (holder count).
- **Personal data:** masks by default; field names only in audit/outbox; managers see work contact only (H1-19); export never carries
  sensitive columns.

## 8. Industry and law (concepts, not copies)

V = read on the page by the research helper (2026-12-01); TV = to verify.

| Topic | What it says | Source | State |
|---|---|---|---|
| SAP SuccessFactors | Read Audit (Read Access Logging) is configured per sensitive field; change audit is a separate feature | https://userapps.support.sap.com/sap/support/knowledge/en/2921353 | V |
| SuccessFactors | Read audit doesn't cover API reads | https://userapps.support.sap.com/sap/support/knowledge/en/2978918 | TV |
| Workday | National ids stored encrypted; full masking is the default, partial masking is opt-in | https://doc.workday.com/admin-guide/en-us/human-capital-management/worker-information/contact-and-personal-information/ids/pdm1658345484494.html · https://doc.workday.com/admin-guide/en-us/workday-feature-descriptions/workday-human-capital-management/future--core-human-capital-management.html | V |
| Workday | Government-ID security domains plus a separate audit domain | https://doc.workday.com/admin-guide/en-us/human-capital-management/worker-information/contact-and-personal-information/ids/mar1444242050198.html | TV |
| Personio | Per-attribute View / Propose / Edit; bank fields: Propose + approval; Propose without an approval rule auto-approves (avoid that) | https://support.personio.de/hc/en-us/articles/360000038205-Permissions | TV |
| Sympa (Nordic) | Role access along the hierarchy, tamper-protected audit logs, key vaults; integrations get only the fields they need | https://www.sympa.com/about/trust-center/data-protection-practices | TV |
| Visma / Tripletex | No public docs on masking found | — | TV |
| GDPR Art. 32 | Pseudonymisation and encryption are named security measures | https://gdpr-info.eu/art-32-gdpr/ | V |
| GDPR Art. 87 | National ids only "under appropriate safeguards" (member-state conditions) | https://gdpr-info.eu/art-87-gdpr/ | V |
| GDPR Art. 88 | Member-state employment rules | https://gdpr-info.eu/art-88-gdpr/ | V |
| GDPR Art. 9 | Special categories (health, union membership): union code (IS) and any sick-leave data are Art. 9; national id and bank are not | https://gdpr-info.eu/art-9-gdpr/ | TV |
| Norway | Personopplysningsloven §12: fødselsnummer only with a genuine need for secure identification and when necessary | https://lovdata.no/dokument/NL/lov/2018-06-15-38/%C2%A712 | V |
| Norway | Datatilsynet: employers use it for income reporting; it is not proof of identity; keep it out of envelopes; prefer encrypted mail | https://www.datatilsynet.no/rettigheter-og-plikter/personopplysninger/fodselsnummer/ | V |
| Norway | Practitioner advice: mask, limit roles, mask in test environments, don't log it, never use it as a secret | https://www.legiscope.com/blog/fodselsnummer-nodvendighet-kontroll.html | V (blog) |
| Sweden | Dataskyddslagen 3 kap. 10 §: personnummer only when clearly justified (purpose, secure identification, weighty reason) | https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/lag-2018218-med-kompletterande-bestammelser-till_sfs-2018-218/ | V |
| Sweden | IMY: not a username, not in staff lists | https://www.legiscope.com/blog/personnummer-samordningsnummer-behov.html | TV |
| Denmark | Databeskyttelsesloven §11 stk. 2: private parties process CPR when law requires it (tax/pension reporting), with consent, or per §7; no publication | https://danskelove.dk/databeskyttelsesloven/11 (official: https://www.retsinformation.dk/eli/lta/2018/502) | V (§ text), TV (employer reading) |
| Denmark | Datatilsynet employment guide | https://cdn.datatilsynet.dk/datatilsynet/Media/0/8/Vejledning%20om%20databeskyttelse%20i%20forbindelse%20med%20ans%C3%A6ttelsesforhold.pdf | TV |
| Pakistan | No comprehensive data-protection law: PDP Bill 2023 cabinet-approved, not enacted (late-2026 op-ed still urges it) | https://www.recordinglaw.com/world-laws/world-data-privacy-laws/pakistan-data-privacy-laws/ · https://tribune.com.pk/story/2625470/pakistan-can-no-longer-wait-for-personal-data-protection-law | TV (re-check na.gov.pk) |
| Pakistan | PECA 2016 s.16 unauthorised use of identity information | https://rm.coe.int/octocom-legal-profile-pakistan/16809ebe79 | TV |
| Pakistan | CNIC format (13 digits, no check digit) | NADRA | TV (contract §9) |
| Retention | NO bokføringsloven 5 y; SE 7 y; PK 10 y | NO: https://www.stortinget.no/globalassets/pdf/lovvedtak/2013-2014/vedtak-201314-015.pdf (TV); SE/PK: go-live doc rows | as there |

**What this means for HR-2:**
- Our lawful basis for national ids is income reporting (A-melding, AGI, eIndkomst) and the employer's identification need, which
  matches all three Nordic rules.
- The controls in H1-13/H1-14 match the common industry pattern: field encryption, masked by default, audited reveal, bank changes
  with a second person, no ids in logs or test data.
- **Union membership (IS) is Art. 9:** keep it behind `SENSITIVE.READ` as the contract does. Hide it outside IS (§6.5 omits fields
  not used in the country).

## 9. Size estimate, order, migrations, test data

| Step | Repo | Size | After |
|---|---|---|---|
| 1. **BE-2a** `shared/field-cipher` + Accounts compatibility test + contract amendment (H1-13, §3.1-7, §3.1-10, §8.3 codes, H4-26 pulled forward) | BE | S–M, ≈15 files (Opus high; 2 seats) | now (BE lane) |
| 2. **BE-2b** V14, rules, personal/sensitive/pay details + H4-26 path, Enter-company refusal, holder-count client, quick-add fields, dev seeder | BE | L, ≈60–70 files (Opus high; 2 seats) | 1 merged |
| 3. **BE-2c** file-store documents, export, audit V10 + internal read + scope, Activity codes | BE (hr + audit + auth) | M, ≈30 files (Opus high; one seat) | 2 merged (may run as batch 2 of the same flow) |
| 4. App plan refresh (D-97) against the merged contract | App | XS | 2 (and 3) merged |
| 5. **HR-2a** contract growth + 4 shared components + Personal + Pay + Add-employee sensitive fields | App | L, ≈50–60 files (Opus) | 4 |
| 6. **HR-2b** Documents + Activity + Export | App | M, ≈25–30 files (Opus/Sonnet high) | 5 |
| 7. L41 real-stack flow test (Owner, HR Admin, HR officer, manager, Enter company; reveal + 429; bank change by Ayesha approved by Bilal; own-record refusal; doc upload/download; activity per kind), iOS Xcode build, fixes, merge | App + BE stack | S–M | 3 and 6 merged |

**Order:** BE-2a → BE-2b → BE-2c → App HR-2a → HR-2b. The BE path is critical. App steps can be prepared (plan, component specs)
but not built before BE-2b merges (D-97).

**Migration numbers to reserve** (pull + grep again at each commit):

| Repo | Number | Use |
|---|---|---|
| hr | **V14** | `hrv2_personal_sensitive` (BE-2b; next free, confirmed on all remote branches) |
| hr | V15 | stays BE-3 (change requests) |
| audit | **V10** | `audit_events_subject` (BE-2c; next free after V9) |
| user | **V60** | next free (V57 is the budgets spare, V58/V59 used). HR-2 needs **no** user migration unless the lead chooses the user-service `.SENSITIVE.` exclusion as data. U-h1 (BE-3) takes the next free number then. |

**Test data:**
- **Synthetic national ids that pass §9 checks:**
  - NO: Skatteetaten/Tenor synthetic fødselsnummer (TV which range);
  - SE: Skatteverket's published test personnummer (TV);
  - DK: CPR numbers with no mod-11 enforcement (any valid date);
  - PK: made-up 13-digit CNICs.
  - Never real people's numbers.
- **Synthetic IBANs** with valid mod-97 (NO 15, SE 24, DK 18, PK 24; TV lengths) and an NO kontonr with mod-11.
- **Seeding through the API** (the key is needed to write ciphertext):
  - Omar Farooq has a WAITING bank version made by Ayesha (HR Admin).
  - One APPROVED history row is used as the bank-change example.
  - Kystgruppe Danmark holds the FerieKonto route.
  - PK employees hold EOBI/PESSI refs.
  - One sensitive document (IDENTITY) and one non-sensitive document.
- **Users:** an HR officer without sensitive codes (Hina Javed) and a sole-holder Owner company for the Owner's-own path (Sialkot
  Mills after HRMS is added there, HR-1 plan §4). Demo passwords stay in `docs/local-demo-data.md`, never in reports.

**Questions for Jabran:**
- J2 (Neovatus never sees HR sensitive data; recommended "no grant").
- J1 is a blocker step, not a question.

Brief: unclear or missing — none. The task named all sources. The `hr-be-1b` brief already reserves "user V60 next free".

## Lead decisions (Team seat, 2026-12-01, D-112 period)
- **L1–L10 taken as recommended** (sources in §6): scope HR-2a/2b with ESS and change requests in HR-3; H4 approve/reject/withdraw/reveal in BE-2b with approval columns in V14; Tink key ring + AAD + separate fingerprint key; Enter-company refusal in hr-service with a test per endpoint **and** `*.SENSITIVE.*` excluded from read-only Enter company in user-service (explicit list); Activity from audit-service with codes; reveal 30 s / 60 per hour (config); Pakistan same controls; BE-2a/2b two review seats (Opus high + `/security-review`); bank UI pieces lifted to `:designsystem`; retention/erasure a go-live row.
- **Order:** BE-2a → BE-2b → BE-2c → App plan refresh → HR-2a → HR-2b → real-stack test. Migrations reserved: hr V14, audit V10; user V60 only if needed.
- **J1** asked when BE-2b reaches its API test. **J2** asked now (recommendation: no grant in v2).
- **J2 answered (Jabran 2026-12-01): no grant.** Neovatus support (Enter company, any mode) never sees HR sensitive data; the App reads "Not shared with Neovatus". A company-side audited grant and KYC/eID verification are later, separate product decisions (backlog).
- **Migration re-reservation (lead, 2026-12-01 22:55):** BE-2c takes hr **V15** (documents/file store/purge queue); **BE-3 moves to hr V16** (Flyway refuses an out-of-order lower number once a higher one is applied).
