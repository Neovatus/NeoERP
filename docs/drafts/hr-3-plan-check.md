# HR-3 plan check (L40 + L41) — 2026-12-02

This is a paper check for HR's third flow: employee self-service (ESS) in the App, the BackEnd `/me` endpoints, the links between a
person's login and their employee record, change requests with the `NeoApprovalCard` on the HR record, the employee's own bank change
with step-up and HR approval, and the notices. It involved no code, no Gradle and no stack.

**Read against:**
- BackEnd `main` `c578d866` (PR #43 merged): `docs/api/hrms-v2-h1.md` (every amendment block to 2026-12-02, H1-14, H1-16, H1-17,
  H1-18, H1-21, §3.1-11, §4, §5.7, §5.8, §6.1, §6.6, §6.7, §7, §8.2, §10, §14, §15, §16, §17 CP-H1.6/A2/S4), `hrms-v2-h0.md` H0-7,
  H0-11, `hrms-v2-h4.md` H4-25/H4-26, `docs/agents/hr-stepup/*`, `docs/agents/hr-be-2b/decisions.md` (D14, D21, D23),
  `docs/security/critical-actions.md`, `docs/operations/hosting-and-go-live-requirements.md`; code: hr-service (V13–V16, controllers,
  `configuration/stepup`), `shared/step-up` (`StepUpProofVerifier`, `StepUpNotifier`), user-service (`HrEmployeeLinkClient`,
  `EmployeeLinkRequestDispatcher`, `EmployeeLinkInternalController`, V59/V60), audit-service (`NotificationService`,
  `WorkflowController`), auth-service `MachineClientCatalog`, `EntitlementCatalog`.
- App `main` `bdfdb5ae3` (PR #71 merged): `docs/design/specs/ess.md`, `hr-h1.md` §5/§7, `bottom-tab-bar-and-phone-sheet.md`,
  `approval-card.md`, `DESIGN.md`, `docs/agents/hr-stepup/*`, `feature/hr`, `:designsystem` components, `NeoSelfServiceRebuilding`,
  `features/inbox`, `features/people` (`LinkEmployeeSheet`, `HrEntryPointsHiddenTest`).
- Workspace `master` `27fb33c`: `RULES.md`, `PRINCIPLES.md`, `product/mastery-and-precision.md` (MP), `backlog.md` HR rows,
  `.review-channel/lead-decisions.md` (D-59 + addendum, D-111, D-113 to D-123), `docs/drafts/hr-1-plan-check.md`,
  `hr-2-plan-check.md`, `sec-1-plan-check.md` §4 and §6, `neoid-plan-check.md` §2.5, `mastery-precision-audit.md` (HR rows).

## 1. Findings that change the plan (read first)

1. **The login ↔ employee link is broken on `main` today.** user-service still calls hr-service's old internal endpoints
   `GET /api/internal/hr/employees/{id}` and `POST /api/internal/hr/employees/{id}/link` (`HrEmployeeLinkClient.kt:68,92`), used by
   invitations tied to an employee (`OnboardingService`) and by `EmployeeLinkRequestDispatcher`. H0 deleted them and hr-service has no
   `/api/internal/**` endpoint at all. An invitation for an employee now ends `FAILED` after 10 attempts. hr-service also has no push
   to `PUT /api/internal/iam/employee-links/{employeeId}`, quick add refuses `userId` (`EmployeeController.kt:474`), and nothing sets
   `employees.user_id`. **Without links, `/me` (H0-7: employee = `(company_id, user_id)`) finds nobody.** So links come first (BE-3a).
2. **Step-up is ready; the ESS bank change only declares itself.** SEC-1 and the HR adoption (V16, D-123) are merged. HR-3 adds
   `POST /me/change-requests` with a `tierRule` on `kind` (BANK_ACCOUNT → T2; a P0 employee without a second factor enrols inline,
   J-S1/J-S6) and `PUT /me/contact` at T2. `REAUTH_REQUIRED` is retired (contract §15 amendment). The NeoID phone proof plugs in later
   behind `StepUpProofVerifier` (only `OidcSignInProof` today, sec-1a B23) with no HR change.
3. **Two models for one bank change in the contract.** H1-17/§6.6 store the ESS bank request in `hr.change_requests` with its own
   approve/reveal endpoints, while HR's bank change is a WAITING `employee_pay_details` version (H4-26, D21, D23). Two waiting paths
   mean two approve paths, two T3 fact beans, two "at most one waiting" rules and a Payroll fact that ORs them (`payDetailsWaiting`).
   V14 already has `source = CHANGE_REQUEST` and `change_request_id` on pay details. **Recommend one model (L2):** the ESS bank request
   *is* a WAITING bank version with `source = CHANGE_REQUEST`, decided through the merged `/pay-details/{v}/approve` (T3, already
   built and reviewed).
4. **Notices have no sender and e-mail/SMS are simulated.** No `StepUpNotifier` bean exists in any service; the HR tier table declares
   `notify` (S, O, A) that nothing delivers. audit-service stores IN_APP for real but marks EMAIL/SMS/PUSH as `SIMULATED_*`
   (`NotificationService.kt:104-115`). It dedups by `eventId`, so an hr outbox dispatcher gives exactly-once storage (better than
   Accounts' ACC-R15). ess.md decision 11 already says ESS bank changes serve a customer only once the notice is really sent: that is
   a **go-live row HR-R1** beside ACC-R15 (no HR row exists yet).
5. **Shared components missing:** `NeoBottomTabBar` and `NeoPhoneSheet` (spec approved 2026-10-09, never built). `NeoApprovalCard`
   (with `NotYours(whoCan)` + `extraAction` for Withdraw), `NeoBankFields`, `NeoMaskedValue`, `NeoFilePickerField`, `NeoStepUpSheet`
   and `NeoReasonGate` exist.
6. **ESS shell placement.** `NeoDestination.Ess` exists in `:core:common` (feature ref `HRMS/ESS`, released, default on). The
   employee-only landing still shows `NeoSelfServiceRebuilding`. ADR-028 forbids feature → feature dependencies, and ess.md §6.3 wants
   one section composable per fact shared by ESS and the HR record. **Recommend ESS inside `:feature:hr`** as a second registry entry
   (L8).
7. **The App inbox can't decide HR items.** audit-service's person-facing `/api/workflows/items` is read-only (SEC-1); services decide
   through internal paths. The App's `InboxRepositoryImpl.approveWorkflow` posts to a person path that no longer decides. HR
   change-request items must open the record (decide there, with the hr rules and step-up), never approve inline (RULES §15, L9).
8. **Jabran's ESS answer and D-123 differ on the private phone.** ess.md open point 1 (Jabran 2026-10-30): re-auth for a private-email
   change only, "phone stays one step". D-123 Q4 (lead) and the HR step-up plan §3: the employee's own private contact edit at **T2**
   (both fields), with a notice to the previous contact. The contract also sends the bank notice by SMS to the private phone. This
   changes an approved answer, so it goes to Jabran (J1).
9. **MP audit items that land in HR-3's screens:** F2-3 (HR receives `blockedBy` but shows no reason line), F3-4 (the
   "someone changed it first" pattern keeps typing), F6-1 (check as you type). HR-3's new screens apply them from the start.

## 2. Scope: built now vs later features

**HR-3 = "Self-service and change requests"**: complete for the Me side of ESS and for every change an employee can ask for. No
version words (D-114): what is not built here is a later feature with a backlog row and its trigger.

**Built now**
- **Links:** HR's App access tab (state, give app access by invitation, link an existing login, other employments where the viewer may
  read HR, H1-21), the rebuilt internal link path for user-service, the link push (position, branch, status) to IAM, People's "Link to
  employee" back, `employments[]` on `/api/users/me` and bootstrap, directory filter App access Linked · Invited · None.
- **ESS shell** (phone first; 560 column on desktop): bottom tabs Home · Pay · Leave · Time · Me, employer switcher, bell, all page
  states (not linked, module off, offline, ended banner from the record's status, error with reference).
- **Me / My profile:** profile column (`/me/job`, NOW/PAST rows plus H4-25's decided upcoming rows when H4 has them), contact (direct,
  T2), emergency contacts (direct, ≤ 5, "Make first" through `sortOrder`), personal details (legal name, address requests; ID number
  "contact HR"), bank and tax (bank change with step-up, tax residence request), My requests with Withdraw, attachments.
- **Home:** greeting, "My requests" (waiting and answered in the last 14 days). Pay, Leave and Time tabs show their calm "not used yet"
  states (ess.md §3) until P3/H2/H3 ship.
- **HR side:** change-request cards inside the section they change (ess.md §6.3: address and legal name on Personal, tax residence and
  the ESS bank change on Pay), approve (note) / reject (reason) / Owner's own, conflict refusals with a way to the request, the waiting
  card's `source` "Employee's change request".
- **Notices** N1–N7 (§6) in-app for real, e-mail/SMS through audit-service (simulated until P-9).
- **Org headcount** on the Company page (cross-area slot; HR-1 plan moved it here).

**Later features (backlog rows, each with its trigger)**
- Payslips in ESS Pay (P3), Leave (H2), Time/clock (H3), the approvals inbox with decisions (H2), ending withdrawing waiting requests
  and the leaver access window (H4 / P3-21; HR-3 provides the service method and its test).
- Employee documents in ESS (ess.md open point 4), photo, education/experience (left out on purpose).
- Real e-mail/SMS delivery (P-9, HR-R1), push (RT-7 / NeoID-1b), NeoID phone T3 proof (NeoID-1a).
- A "seen" flag for answered requests (ess.md point 14; 14 days client-side now), cancelling an approved future bank change (backlog
  D23 row), cooling-off (J-S5, company setting, default off).

## 3. BE slices, endpoints and tiers

One BE flow, two commit batches (as BE-2b/2c), one hr migration **V17** written in batch 1 (§4). Base `/api/hr`, `companyId` on every
call (H0), `@HrEndpoint` on every handler, `sensitive = true` where the HR side touches bank or decides.

**BE-3a — links, `/me` reads, IAM (hr + user + auth).** Size M–L, ≈45 files.

| Method + path | Code | Tier (action id) | Notes |
|---|---|---|---|
| `GET /api/internal/hr/employees/{id}` | machine `hr.employee-link` (user client) | — | Rebuilt for user-service's existing client shape (`HrEmployeeSnapshot`); 404 for another company |
| `POST /api/internal/hr/employees/{id}/link` | machine `hr.employee-link` | — | Idempotent; 409 `ALREADY_LINKED` / `USER_ALREADY_LINKED` (non-retryable); sets `user_id`, outbox push |
| `GET /employees/{id}/app-access` | `HR.EMPLOYEE.READ` (T) | none | §10.2 shape + `invite { sentAt, expiresAt }` from the projection; `otherEmployments` via user-service (`degraded` when down) |
| `PUT /employees/{id}/user` | `HR.EMPLOYEE.UPDATE` + `IAM.USER.UPDATE` | **T1** `hr.employee.link` (L16) | Link an existing login; own login 403 `SELF_DECISION_NOT_ALLOWED` (Owner's own with reason); notice N7 |
| `DELETE /employees/{id}/user` | People's internal path only (H0) | T1 | Unlink stays in People (hr-h1 §5) |
| `POST /employees` (quick add) | as BE-1b | none | Lifts `userId` `not_accepted`; "Give app access after saving" = user-service invite with `employeeId` |
| `GET /me/profile`, `GET /me/job` | `HR.ESS.READ` | none | Masks even to the owner; `waitingRequests`; no EOBI/PESSI (H1-27) |
| `GET /me/emergency-contacts` | `HR.ESS.READ` | none | |
| hr → user `PUT /api/internal/iam/employee-links/{employeeId}` | outbox, scope as PA-1 | — | `positionName`, branch, status on link, job change effective today, upcoming row becoming current |
| user `GET /api/users/me` + bootstrap `employments[]` | person | none | ACTIVE memberships only (§10.2-2) |
| user `GET /api/internal/iam/users/{userId}/employee-links?viewerUserId=` | machine `iam.employee-links.read` (hr) | — | Only companies where the viewer holds `HR.EMPLOYEE.READ` (H1-21) |
| user invite events → hr `POST /api/internal/hr/employees/{id}/invite-state` | machine `hr.employee-link` | — | Feeds the `employee_app_invites` projection (L10) |
| user **U-h1** `HR.ESS.PROFILE` on the Employee role | migration | — | Next free user number at commit (V61 unless the D-122 lane takes it first) |

`/me` for a platform (Enter company) session: 403 `NO_EMPLOYEE_RECORD` before any read (a platform person is never the
employee; RULES §13). No employee for the caller in that company: 403 `NO_EMPLOYEE_RECORD` (H0-7).

**BE-3b — change requests, ESS writes, notices (hr).** Size L, ≈55 files. Two security seats (L12).

| Method + path | Code | Tier (action id) | Notes |
|---|---|---|---|
| `PUT /me/contact` | `HR.ESS.PROFILE` | **T2** `hr.me.contact` (J1) | Direct; notice N4 to the **previous** e-mail/phone + in-app |
| `POST /me/emergency-contacts`, `PUT/DELETE …/{contactId}` | `HR.ESS.PROFILE` | none | `PUT` takes `sortOrder` (Make first) |
| `POST /me/documents` (multipart) | `HR.ESS.PROFILE` | none | Attachment for a request only; kind from the request (L5); unlinked purged after 24 h (OQ-9) |
| `POST /me/change-requests` | `HR.ESS.PROFILE` | none, **raised to T2** when `kind = BANK_ACCOUNT` (`hr.me.change-request`) | One waiting per kind; BANK_ACCOUNT → WAITING bank version (L2) + notice N1 |
| `GET /me/change-requests` | `HR.ESS.READ` | none | Own requests incl. own bank versions and HR-made waiting bank changes (masked, L6) |
| `POST /me/change-requests/{id}/withdraw` | `HR.ESS.PROFILE` | none (it keeps what is in force) | WAITING only; own only (404) |
| `GET /employees/{id}/change-requests`, `GET /change-requests?status=&kind=&cursor=` | as §6.1 (per kind, CA-4) | none | Masked; `actions` with `blockedBy` |
| `POST /change-requests/{id}/approve` | `HR.CHANGE_REQUEST.DECIDE`, `sensitive` | **T1** `hr.change-request.approve` | ADDRESS, TAX_RESIDENCE, LEGAL_NAME only; `{ version, note?, ownerSelfApproval?, reason? }` |
| `POST /change-requests/{id}/reject` | same | **T1** | Reason 6–500 |
| `POST /employees/{id}/pay-details/{v}/approve · reject · reveal` | existing (H4-26) | T3 / T1 / T1 (merged) | Decide the ESS bank change; summary `source = CHANGE_REQUEST` |

Removed from the contract by L2: `POST /change-requests/{id}/reveal` and BANK_ACCOUNT on `/change-requests/{id}/approve|reject`.
All refusals come before the challenge (hr-stepup plan §3), and 403 before 401.

## 4. Data model and hr V17

**hr V17 `hr_self_service_links`** (one file, batch 1; new tables, RLS kit ENABLE + FORCE, `company_isolation` + `owner_migration`
policies, column grants, `ExpectedRlsPolicy` / `ExpectedTableGrants` rows, two-company adapter tests per repository):

| Table | Columns (main) | Notes |
|---|---|---|
| `change_requests` | as §3.1-11, **kinds `ADDRESS`, `TAX_RESIDENCE`, `LEGAL_NAME`** (L2), `effective_from DATE NULL` (TAX_RESIDENCE only, L4), `new_value_cipher` (field cipher, AAD company + table + row), `new_value_masked`, `old_value_masked`, `note`, `document_id`, submit/decide/withdraw columns, `owner_self_approval`, `version` | Partial unique `(company_id, employee_id, kind) WHERE status = 'WAITING'`; CHECK kind/status; idempotency hash per D14 |
| `employee_link_outbox` | id, company, employee, payload (ids, position name, branch id, status), attempts, next_attempt_at, sent_at | Claim/purge with the batch limit (main `2bfc90c2` rule) |
| `notice_outbox` | id (= `eventId` for audit-service), company, employee, notice code, channel (IN_APP · EMAIL · SMS), recipient user id **or** sealed address (`recipient_cipher`, purpose `notice`), params (codes, no digits), language, attempts, sent_at, purge_after | Addresses sealed, never in logs or diagnostics; purged 30 days after sending |
| `employee_app_invites` | company, employee, invite id, state INVITED · EXPIRED · ACCEPTED, sent_at, expires_at | Projection fed by user-service (L10); keyset filter `appAccess=INVITED` |

The ESS bank change needs no new column: V14 already allows `source = 'CHANGE_REQUEST'` with `requested_by_*` (L2), and
`employee_pay_details.change_request_id` stays null for bank. No ALTER of V14/V15 is needed. **Reservation:** hr V17 is free on every
remote branch (checked 2026-12-02); if the lead splits the migration per batch, batch 2 takes V18. user U-h1: next free (grep at
commit; D-122 also wants the next user number).

## 5. Rules per change type

| Kind | Who asks | Who decides | Step-up | Applies | Conflicts with HR edits | Owner's own |
|---|---|---|---|---|---|---|
| **Private phone / e-mail** | employee (direct) | nobody (audited `PERSONAL_UPDATE channel=ESS`) | T2 (J1) | at once | none (HR's own edit is T1 and notifies the previous contact too) | n/a |
| **Emergency contacts** | employee (direct) | nobody | none | at once | last write wins on `version` (409 keeps typing, MP-3) | n/a |
| **Address** | employee (request) | `HR.CHANGE_REQUEST.DECIDE`, not the employee or submitter | T1 for the decider | at approval; no date | HR's direct address edit while one waits: **409 `CHANGE_REQUEST_WAITING`** `details.requestId` → "Decide Omar's request first" + Open (L3) | sole holder only: reason + T1 |
| **Legal name** | employee (request; optional ID document) | as address | T1 | at approval; IAM display name untouched (§5.7) | same 409 for a `legalName` edit | same |
| **Tax residence** | employee (request, with `effectiveFrom`, L4) | as address | T1 | APPROVED non-bank pay version from that date; past date → retroactive flag for Payroll | same 409 for a `taxResidence` change; D21 `PAY_DETAILS_LATER_VERSION` → 422 `CHANGE_REQUEST_INVALID` on approve | same |
| **Bank account (ESS)** | employee, T2 + second factor (P0 enrols inline) | `HR.PAY_DETAILS.APPROVE`, not the employee; tick `confirmedWithEmployee` | T3 bound to version, masked account, effective date (built) | from max(approval day, today) (§5.7, D21); "Applies to bank files made on or after {date}" | one WAITING bank version per employee: HR change while it waits → 409 `PAY_DETAILS_ALREADY_WAITING`; ESS while HR's waits → 409 `CHANGE_REQUEST_ALREADY_WAITING` worded "HR is already changing your account" (the employee sees HR's masked waiting change) | sole holder only, T3 + reason (H4-26/D-111 shape), notice still sent |
| **National id, DOB, legal sex** | not in ESS ("To change your ID number, contact HR", CA-14) | HR direct T2 (built) | — | — | — | — |

Common rules: one waiting request per kind (409 with `details.requestId` and "Open"); the employee withdraws while WAITING; a decision
re-validates the new value (422 `CHANGE_REQUEST_INVALID`, stays WAITING); the same person repeating a decision gets 200 `repeated`;
ended employment: ESS writes 422 `EMPLOYEE_NOT_ACTIVE`; Enter company: decisions 403 `SENSITIVE_NOT_GRANTED`, reads masked (§4.4).
Owner's own = H0-11 holder count (excluding the Owner and the employee), as BE-2b; no Accounts switch read (L13).

## 6. Notices

| # | Event | To | Channels | Text (codes → words in the person's language) |
|---|---|---|---|---|
| N1 | ESS bank change submitted | employee | private e-mail + SMS on file **before** the request, in-app | "A change to your bank account was requested. If this wasn't you, contact HR." No digits |
| N2 | Bank change approved / rejected / withdrawn (ESS or HR-made) | employee | in-app + private e-mail | approved: "applies to bank files made on or after {date}"; rejected with HR's reason |
| N3 | HR-made bank change created (row 17 notify S) | employee | in-app + private e-mail + SMS | "HR asked to change the account your pay goes to. If you didn't expect this, contact HR." |
| N4 | Private e-mail/phone changed (ESS or HR) | the **previous** address/phone + in-app | e-mail/SMS | "Your private contact details were changed." |
| N5 | Sensitive update by HR (row 16 notify S) | employee | in-app | "HR updated your identity details." |
| N6 | Address / legal name / tax residence decided | employee | in-app | decision + reason |
| N7 | Login linked to the employee record | employee | in-app | "Your login is now linked to your employee record at {company}." |
| — | New request waiting | DECIDE / APPROVE holders | workflow item (inbox count, bell) | opens the record (L9) |

Rules: `notice_outbox` in the same transaction; dispatcher → `POST /api/internal/audit/notifications` with `eventId` (stored once);
audit `hr-change-request NOTICE_SENT` (channels, never addresses or digits). No private contact on file: work e-mail as fallback and the
approval card shows where the notice went or "No notice could be sent" (L7). Language: the person's language setting, else the
company's (L6). Delivery: in-app real; e-mail/SMS simulated until P-9 → go-live row **HR-R1** (ESS bank changes serve a customer only
when N1 is really sent, ess.md decision 11).

## 7. App slices (`:feature:hr`, after the BE merges, D-97)

| Slice | Content | Size |
|---|---|---|
| **HR-3a** ESS shell and Me | `:designsystem`: `NeoBottomTabBar` (BT rules), `NeoPhoneSheet` (PS rules; `NeoSelectSheet` merged in) with screenshot tests at QA sizes, Larger Text and 667×375. Registry: `NeoDestination.Ess` entry (employee-only landing replaces `NeoSelfServiceRebuilding` and its size test; "Self-service" menu entry for people who also hold other rights). Employer switcher (`employments[]`, remembered per device, fallback to the first). Home (greeting, My requests). Pay/Leave/Time calm states. Me sections (§2), request sheets (bank: one step, the kit's sheet is the sign-in, L14), Withdraw, attachments, every page state, offline writes paused. Data: `/me` DTOs, fakes per BE examples, `HrMockStepUp` raises for `PUT /me/contact` and BANK_ACCOUNT. Strings `hr_ess_*` en/nb/sv/da. | L, ≈55 files |
| **HR-3b** HR side and links | Change-request cards on Personal/Pay (`NeoApprovalCard` decide / `NotYours`; ESS bank change on the existing waiting card with `source`), approve note / reject reason, Owner's own, conflict refusal lines with Open (MP-2, F2-3 `blockedBy` lines), App access tab (state, give access via `PaAccessSheet`, link existing, other employments), directory App access filter incl. Invited, quick add "Give app access after saving", People `LinkEmployeeSheet` back on the HR list (`appAccess=NONE`, LC-10) and `HrEntryPointsHiddenTest` retired, Org headcount slot, inbox items open the record. | M, ≈30 files |

## 8. Top tasks (MP-1; taps from the start screen, F = fields, + sign-in = the kit's sheet and the browser)

| Task | Steps | Note |
|---|---|---|
| ESS: change bank account | Me (1) → Bank "Ask to change" (2) → holder, bank code, IBAN/account, reason (4F, file optional) → Send (3) → sheet Continue (4) + sign-in with second factor | Same 4 taps as the accepted exception (ess.md point 2); the kit's sheet replaces "Step 2 of 2 · Sign in again" |
| ESS: update private e-mail or phone | Me (1) → Contact Edit (2) → 1–2F → Save (3) → sheet (4) + sign-in | 3 taps today; +1 if J1 = T2 for both |
| ESS: change address | Me (1) → Address "Ask to change" (2) → form prefilled, change 1–3F → Send (3) | No step-up |
| ESS: change tax residence | Me (1) → "Ask to change" (2) → country + from date (2F, date defaults to the 1st of next month) → Send (3) | |
| ESS: withdraw a request | Home "My requests" Withdraw (1) | No dialog (low risk, §18); "Ask again" prefills a new one |
| ESS: switch employer | header (1) → employer (2) | |
| HR: decide an address/legal-name request | Inbox item (1) → record opens on the card → Approve (2) [+ sign-in if older than 5 min] | Reject: + reason (1F) |
| HR: approve an ESS bank change | Inbox item (1) → Reveal (optional, 2) → tick confirmed (3) → Approve (4) → T3 sheet with summary (5) + sign-in | As HR-2's flow |
| HR: give an employee app access | record → App access (1) → Give app access (2) → e-mail prefilled from work e-mail, Employee role preset → Send (3) | |

## 9. Old claims vs today's code

| Claim | Today | Verdict |
|---|---|---|
| H1-1: hr V15 `hrv2_change_requests` (BE-3) | V15 = documents (BE-2c), V16 = step-up (D-123) | **Changed**: hr **V17** |
| H1-17 / §15: `REAUTH_REQUIRED`, `max-sign-in-age` PT5M | Retired (SEC-1a amendment); kit T2 + second factor | **Changed** |
| H1-17 / §6.6: ESS bank request in `change_requests` with its own approve/reveal | WAITING bank version with H4-26 decisions built (BE-2b, T3 in V16 adoption) | **Change proposed** (L2) |
| §6.7: "app keeps the typed value until the answer" | Kit retries the same body after step-up; drafts survive (MP-S1) | **Holds** |
| ess.md §6.1: bank "Step 2 of 2 · Sign in again" | The kit's sheet is that step | **Changed** (L14) |
| ess.md point 1: phone one step | D-123 Q4: T2 for private contact | **Open** (J1) |
| PA-1 internal link endpoints in hr | Deleted in H0; user-service still calls them | **Broken**: rebuilt in BE-3a (finding 1) |
| §10.2 `employments[]`, `otherEmployments` read | Not on `main` | **Pending**: BE-3a |
| `appAccess=INVITED` "matches nobody until BE-3" | No invite data in hr | **Pending**: projection (L10) |
| §7 bank notice by `EMAIL`/`SMS` | audit-service simulates them | **Holds with go-live row HR-R1** |
| CP-H1.S4 `NeoBottomTabBar`, `NeoPhoneSheet` "built before H1's ESS build" | Not built | **Pending**: HR-3a |
| hr-h1 §7 ESS shell "ended banner" | Ending is H4 | **Holds**: banner reads the record's status; H4 fills it |
| D-59 OQ-6: ESS bank request fails closed until `auth_time` | `auth_time`/`acr`/`amr` issued (SEC-1a) | **Lifted** |
| user V59 seeds `HR.ESS.READ` but not `HR.ESS.PROFILE` | Yes | **Holds**: U-h1 in BE-3a |

## 10. Open decisions

### Lead can settle (sources named)

| # | Decision | Recommendation | Sources |
|---|---|---|---|
| **L1** | Scope and slices | §2–§3, §7: BE-3a links + `/me` reads → BE-3b requests + notices → App HR-3a → HR-3b. Links first, because `/me` needs them. | Finding 1; H0-7; PRINCIPLES #5; D-97 |
| **L2** | ESS bank change model | One model: a WAITING bank version (`source = CHANGE_REQUEST`, `requested_by` = the employee), decided by the merged `/pay-details/{v}/approve · reject · reveal`; `change_requests` holds ADDRESS, TAX_RESIDENCE, LEGAL_NAME. `GET /me/change-requests` lists both. Contract H1-16/H1-17/§6.6/§7 amended in BE-3b; Payroll's `payDetailsWaiting` becomes one read. | D21, D23, H4-26, row 18 T3 facts (built), MP-8 "one way to do each thing" |
| **L3** | HR edit vs a waiting request | Refuse the conflicting field (409 `CHANGE_REQUEST_WAITING` + requestId); the App says why and opens the request. Other fields save. | Pending-workflow field lock concept (SAP SuccessFactors, Workday business processes; TV); MP-2, MP-6; GDPR Art. 5(1)(d) accuracy |
| **L4** | Tax residence date | The request carries `effectiveFrom` (default the 1st of next month; not before employment start or the start of the current tax year: calendar year NO/SE/DK, 1 July PK; ≤ 366 days ahead); HR approves or rejects as asked (no edit on approve); a past date sets Payroll's retroactive flag. | NO skatteloven §2-1, SE IL 3 kap. 3 §, DK kildeskatteloven §1, PK ITO 2001 s.82 (all TV); payroll follows the tax card (NO skattekort, SE skattetabell/SINK, DK eSkattekort; TV) |
| **L5** | Attachments | One `employee_documents` row with the request's kind (BANK for bank, IDENTITY for legal name, OTHER otherwise), linked by `change_requests.document_id` / `pay_details_version_id`; scan before HR opens; the employee sees only the file name on their request; 24 h purge of unlinked uploads. | D-59 OQ-9 (Jabran), BE-2c D14 (evidence lock), ADR-020 |
| **L6** | Notices | N1–N7 as §6; outbox + `eventId` (exactly once); addresses sealed; words from codes in the person's language (en/nb/sv/da), else the company's; HR-made bank changes notify the employee too and ESS shows them masked. | sec-1 §6.1 rows 17–20 notify S; ASVS 4.0.3 V2.2.3 (notify on contact changes, V); Workday payment-election notice (TV); FBI IC3 payroll-diversion PSA I-091818-PSA (TV) |
| **L7** | No private contact on file | Fall back to the work e-mail and show the notice channels on the approval card ("Notice sent to work e-mail" / "No notice could be sent: call {name} before approving"). | MP-7; call-back concept (the `confirmedWithEmployee` tick); contract §7 said private only (changed) |
| **L8** | Module | ESS lives in `:feature:hr` (second registry entry, its own routes); section composables shared with the record by viewer and `actions`. | ess.md §6.3 build note; ADR-028 (no feature → feature) |
| **L9** | Inbox | The workflow item is created (§7) and the inbox opens the record; no inline decide. H2 builds the approvals inbox. | RULES §15; audit `WorkflowController` read-only (SEC-1) |
| **L10** | Invited filter | hr projection `employee_app_invites` fed by user-service's invite events; filter in SQL with keyset paging. | ADR-024 F4/F5 (no cross-service list join); MP-2 (no dead filter) |
| **L11** | Migrations | hr V17 holds all HR-3 tables (batch 1); split only if the lead wants per-batch files (then V18). user U-h1 at the next free number. | D-123 Q1; H1-1 D9 |
| **L12** | Reviews | BE-3b (bank path, notices, step-up rows): Opus high + an independent `/security-review` seat on diff + brief. BE-3a (identity linking decides whose data ESS shows): Opus high + `/security-review` on the link and `/me` resolution only. App: one Opus review + real-stack simulator run on iOS, Android, desktop. | PRINCIPLES #3; money/security guardrails; HR-2 L8 |
| **L13** | Owner's own | Keep H0-11's holder count (as BE-2b); no read of Accounts' Owner's-own switch. A company-wide switch across modules is a later decision if Jabran wants one. | H0-11, H4-26, D-111 (budgets) |
| **L14** | Bank sheet steps | Drop "Step 2 of 2 · Sign in again" from ess.md; the kit's sheet is that step (dated amendment in ess.md). | SEC-1b, MP-1, MP-8 |
| **L15** | Tiers | Address/tax/legal-name decisions T1; ESS withdraw none; ESS request create none except BANK_ACCOUNT T2; emergency contacts none. | hr-stepup plan §3; sec-1 L6 (raise only with a source) |
| **L16** | Link tier and safety | `PUT /employees/{id}/user` T1; self-link refused; link only to an ACTIVE member of the company; N7 to the employee; audit before/after user ids. Wrong link = another person's pay data in ESS. | sec-1 §6.4 (access changes), GDPR Art. 32, RULES §13 |

### Jabran only

- **J1 (changes your 2026-10-30 answer):** the employee's own private **phone** change. You said "phone stays one step, re-auth for
  e-mail only" (ess.md point 1). Since then the bank notice also goes by SMS to that phone (H1-17) and D-123 put the whole private
  contact at T2.
  - **Recommendation: T2 for both e-mail and phone**, with a notice to the previous contact. Why: swapping the phone silences the SMS
    warning before a bank change (the takeover chain); ASVS V2.2.3 and NIST 800-63B notify-on-change only work if the channel can't
    be swapped quietly. Cost: one more tap and a second-factor sign-in (an employee without one enrols once, which they need for a
    bank change anyway).
  - Option b: keep your answer (phone one step, e-mail T2); then the SMS notice is weaker and HR's call-back tick carries more.
- Not questions: HR-R1 go-live row (already decided, ess.md decision 11); money rules decided (J-3, D-116); codes seeded except U-h1.

## 11. Rules check (L41)

- **§3 entitlement:** ESS follows HRMS + feature `ESS` (released, default on); off → "Self-service isn't on for {company}". HR cards
  follow `EMPLOYEE_REGISTER`.
- **§8 franchise:** each employer is separate: `employments[]` per company, one `/me` call per company, the switcher never mixes data
  (Sara Malik: Lahore Textiles and Sialkot Mills); `otherEmployments` only where the viewer may read HR (H1-21).
- **§13 Enter company:** never the employee (no `/me`), never decides (SENSITIVE_NOT_GRANTED), masked reads only; D-113.
- **§15 one inbox:** requests appear in the one inbox and open the record.
- **Separation of duties:** the employee and the submitter never decide; Owner's own only as sole holder, with reason and audit.
- **Personal data:** masks even to the owner; `new_value` sealed; addresses never in logs, audit or outbox payloads.

## 12. Industry and law (concepts, not copies)

V = read on the page; TV = to verify.

| Topic | What it says | Source | State |
|---|---|---|---|
| GDPR Art. 15, 16, 12(3) | Access and rectification of own data "without undue delay", answered within one month | https://gdpr-info.eu/art-16-gdpr/ · /art-12-gdpr/ | V (known) |
| GDPR Art. 5(1)(c),(d), 25, 32 | Minimisation, accuracy, by design, security by risk | https://gdpr-info.eu/art-5-gdpr/ | V (known) |
| GDPR Art. 88 | Member-state employment rules | https://gdpr-info.eu/art-88-gdpr/ | V |
| OWASP ASVS 4.0.3 V2.2.3 | Notify the user after changes to authentication details such as e-mail or address | https://github.com/OWASP/ASVS/blob/v4.0.3/4.0/en/0x11-V2-Authentication.md | V (search summary) |
| OWASP ASVS V3.7.1 / Transaction Authorization | Re-authenticate for account modifications; what you see is what you sign | sec-1 S5, S7 | as there |
| FBI IC3 | Payroll diversion through compromised employee self-service logins | https://www.ic3.gov/Media/Y2018/PSA180918 | TV |
| Workday / SAP SuccessFactors / Personio | Payment-election change notifies the worker; pending workflow locks the field; bank fields "Propose + approval" | vendor docs (behind logins) | TV |
| NO / SE / DK / PK tax residence | Residence tests decided by the tax authority; employer withholds per the tax card | NO skatteloven §2-1; SE IL 3:3; DK KSL §1; PK ITO 2001 s.82 | TV |
| NO / SE / DK name law; PK NADRA | Legal name follows the population register (Folkeregisteret, folkbokföring, CPR) or the CNIC | Navneloven 2002; Lag (2016:1013) om personnamn; DK navneloven; NADRA Ordinance 2000 | TV |
| Pakistan | No data-protection act in force; same controls as the EU (HR-2 L7) | hr-2 §8 | TV |

## 13. Risks

1. **Wrong link discloses another person's pay data.** Mitigation: L16, two-company tests, link only through invite acceptance or HR
   with both codes, N7.
2. **Payroll diversion through a taken-over login.** T2 + second factor, out-of-band N1, second person at T3 with the call-back tick,
   HR-R1 before customers.
3. **Notice channel hijack.** T2 on contact changes and N4 to the previous contact (J1).
4. **Second-factor enrolment on a phone browser** (Keycloak required action inside `ASWebAuthenticationSession` / Custom Tabs).
   Real-device check in the simulator stage; recovery codes shown once.
5. **Cross-service consistency** (link push, invite projection, notices): outboxes with retries and idempotent receivers; the
   dispatcher claim/purge keeps the batch-limit rule.
6. **Shell change** (`NeoBottomTabBar`, landing rules) touches `:designsystem` and the shell: one reviewed commit; size tests at 320 pt
   and 200 % text (D-121 Cancel rule in sheets).
7. **Empty tabs look unfinished** until P3/H2/H3: calm states with the company name (ess.md §3).

## 14. Tests

- **BE-3a:** internal link read/link (idempotent, 409s, other company 404), push outbox (claim/purge limit), app-access (+ degraded),
  quick add with `userId`, `/me` resolution (no record 403, platform 403, two employers two companies), `employments[]` only ACTIVE,
  `otherEmployments` viewer filter, U-h1 migration test, RLS catalog + two-company adapter tests for each V17 table.
- **BE-3b:** `ChangeRequestFlowTest` (create, one waiting per kind, withdraw, approve applies, reject needs reason, decider = employee
  403, Owner's own sole holder vs `OTHER_APPROVER_EXISTS`, repeat 200, invalid on approve 422 stays WAITING), ESS bank: LoA1 → 401
  T2 nothing written, LoA2 → 201 WAITING version + N1 outbox rows with no digits, retry with the same key = one version, T3 approve by
  another holder, the employee cannot approve, HR waiting ↔ ESS waiting 409s; `PUT /me/contact` T2 + N4 to the previous address;
  conflict 409 `CHANGE_REQUEST_WAITING`; tax residence date bounds and D21 refusal; architecture `CriticalActionCoverage` lists the new
  writes; notice dispatcher exactly once by `eventId`; Enter company refusals; each HIGH/MEDIUM review fix with a test that fails first.
- **App:** component screenshot tests (bar, sheet), ESS size tests at QA sizes in en and nb, employer switch remembered, offline
  writes paused, step-up paths in the mock (bank T2, contact T2, cancel keeps the form), approval card states (decide, NotYours with
  Withdraw, Owner's own), conflict lines, App access tab states; iOS Xcode build; real-stack flow (§15).

## 15. Size, order, migrations, test data, review seats

| Step | Repo | Size | After |
|---|---|---|---|
| 1. **BE-3a** links, internal hr endpoints, push, app access, `/me` reads, U-h1, `employments[]`, `otherEmployments`, invite projection, hr **V17**, contract amendments (H1-1, §10, §15) | BE (hr + user + auth) | M–L, ≈45 files | now |
| 2. **BE-3b** change requests, ESS writes, bank via pay-details (L2), notices + dispatcher, go-live row HR-R1, contract (H1-16, H1-17, §5.7, §6.6, §6.7, §7, §8.2) | BE (hr) | L, ≈55 files | 1 merged (or batch 2 of the same flow) |
| 3. App plan refresh (D-97) against the merged contract | App | XS | 2 merged |
| 4. **HR-3a** ESS shell + Me (+ bar, sheet) | App | L, ≈55 files | 3 |
| 5. **HR-3b** HR side + links + People + headcount | App | M, ≈30 files | 4 |
| 6. Real-stack test: Omar (ESS) changes bank with TOTP, Ayesha approves at T3, notices in the bell and the simulated mail log; address request approved; tax residence past date; Sara switches employers; HR links a login; Enter company refused; iOS/Android/desktop | App + BE stack | S–M | 2 and 5 merged |

**Migrations:** hr **V17** (all HR-3 tables); user **U-h1** next free (V61 if still free at commit). No audit or auth migration
(scope `iam.employee-links.read` is catalogue code).
**Test data:** demo employees linked to demo logins (Omar Farooq ESS-only P0 with TOTP via `scripts/demo-totp-code.sh`, D-119; Sara
Malik linked in Lahore Textiles and Sialkot Mills); one waiting ADDRESS request; one approved LEGAL_NAME; one employee with no private
contact (L7 path); synthetic IBANs as HR-2. Seed through the API (ciphertext needs the key).
**Stack blockers (L44):** none new; field keys already set for HR-2. P0 demo TOTP is seeded locally, never printed.
**Review seats:** L12.

**Questions for Jabran:** J1 only.

Brief: unclear or missing — none. The task named all sources; "private contact" is a direct edit in the contract, not a change request
(handled in §5 and J1).

## Answers (D-124, 2026-12-02)
J1 answered by Jabran: second factor (T2) for private phone and private e-mail changes, no HR approval. L1–L16 decided by the lead, all as recommended.
