# HR close-out list (built 2026-12-03, read-only sweep)

Goal: everything still open for HR (HR-1..HR-3b, ESS, employees, app access/link/invite, HR change requests, HR Inbox, HR seeds, HR i18n/a11y/reports) so HR can be declared complete before Payroll.
Format: item, source `file:line`, repo, size (S/M/L). Paths are relative to the workspace; `App` = NeoERP-App, `BE` = NeoERP-BackEnd, `WS` = workspace.
Sources: `docs/backlog.md`, `.review-channel/handoff-overseer.md:12`, App `docs/agents/hr-3a/` and `hr-3b/` tester results, hr* agent folders, git state on 2026-12-03 after BE #57 and App #85. HR-3b tester run 5 is not included (being written).

## Status now (2026-12-03 evening, lead) — read this first

**HR declared COMPLETE 2026-12-03 ~20:10 (lead's part done; S4/S5 = Jabran's device acceptance row).**

**Jabran 2026-12-05:** the open device row is only the Touch ID passkey (S4, F19 / step 24); it is **not a blocker**
for Payroll or any other lane. Do it when Jabran has time.

Everything below this block is the original sweep and its history; many lines there are done. Only this list is open.

| # | Open item | Who | State |
|---|---|---|---|
| S1 | HR-3a steps 11 + 18 (bank sheet cancel paths; nb at largest text) | Lead (simulator) | **DONE: PASS** (run 9b, App #95) |
| S2 | HR-3a step 16 (Erik, Stockholm Handel, self-service off) | Lead (simulator) | **DONE: PASS** (run 9b, App #95) |
| S3 | D-b: HR app-access invite with no roles gives Employee self-service | — | **DONE already**: BE #58 (`OnboardingService.kt:235`, `actions.chooseRoles`), App #87 (`PeopleViewModel.kt:1274`); builder check 2026-12-03 found nothing to build |
| S4 | F19 passkey (BE PR #64, reviewed ACCEPT x2): Jabran registers a Touch ID passkey, runs HR-3b step 24 and Enter company; then one whole suite + merge | Jabran device, then lead | held for Jabran |
| S5 | Device session: HR-3a step 12 (airplane mode), step 20 + tab selected trait (VoiceOver), Android + desktop smoke, App #85 Link return | Jabran | when he has time; tracked as one acceptance row after HR complete |

Decided today: D-b, D-d, D-j, D-k (section 3). Team-manager chips (1A item 4): accepted by rights (only Bilal-type rights see them). Merged today: BE #60/#61, App #92/#93/#94.
**HR complete = S1-S2 done** (lead's part, Jabran 2026-12-03); S4 and S5 stay as one tracked acceptance row; Payroll waits for S4/S5.

## 1. Must do before HR complete

### 1A. Tests not yet passed (device and data)
Order follows the handoff (`.review-channel/handoff-overseer.md:12`).
1. **Jabran runs the seeds**: `make-demo-tokens` + plain `scripts/seed-demo-hr-ess.sh` (typed passwords, recreates the HR-made bank change and a waiting request) + `--d16` from `NeoERP-worktrees/seed-d16` (the worktree is now merged, so run it from BE main). Unblocks the tests below. handoff:12; App `docs/agents/hr-3b/tester-results-2026-12-03-retest.md:75` (step 5). BE. S (Jabran)
2. **HR-3b step 5** (HR-made bank change shown in Pay) and **sv/da change card** (step 22 waiting request): need item 1. retest.md:75, :80. App. S
3. **HR-3b D16** (cross-company Inbox Open, Bilal in Lahore + Sialkot): needs item 1; `docs/backlog.md:773`. App. S
4. **HR-3b "chips" check** ("N employees" aligned with branches/users): company page chips are only reachable as Bilal on the iPad (Swedish run 2 saw them; run 4 as Ayesha could not). retest.md:92. App. S
5. **HR-3b step 21 leftovers**: team manager and Enter company on iPad (Enter company needs Neovatus support, which needs a passkey). retest.md:51, :30. App. S
6. **HR-3b step 22 nb: steps 7 and 13 now PASS; sv/da lists PASS**; remaining is only the sv/da change card (item 2). retest.md:59. App. (in item 2)
7. **HR-3b steps 6, 11, 12, 14, 17, 18**: first run marked NOT RUN (Nadia / Ayesha sign-in). Runs 2-4 re-did 14, 15, 16, 19, 21 (partly), 22, 23. Still no PASS recorded for 6, 11, 12, 17, 18 (Nadia/Ayesha personas, People link/unlink-less paths). Re-check against run 5 when it lands. hr-3b/tester-results-2026-12-03.md:15, :20, :21, :26, :27. App. M
8. **HR-3b step 24 + passkey** (Neovatus support sign-in, LoA3): cannot be done on a simulator; Jabran with a real device. retest.md:30; handoff:12. App+BE. M (Jabran)
9. **HR-3a leftovers** (run 9, 2026-12-03: steps 3 and 4 PASS, App #94; 11 and 18 wait for the reseed because Omar has a bank change waiting for HR; 12 and 20 on Jabran's device): steps 3, 4, 11 (sign-in cancel paths, only reachable after the 5-minute step-up window lapses; F8 LOW), 12 (offline, simulator has no airplane mode: stop the stack instead), 18 (nb bank sheet at largest text), 20 (VoiceOver + axe: first run found doubled "Home, Home" labels and no selected trait on the tab bar; re-verify after the fix with `axe describe-ui`, then real VoiceOver). hr-3a/tester-results-2026-12-03b.md:12, :13, :20, :21, :27, :29, :51; backlog:770. App. M
10. **HR-3a step 1 / 2 / Pay tab and 14-17 were FAIL/BLOCKED in the first run** (empty page body, no Self-service in menu); `b` run shows later steps passing and F1/F2 fixed (App #79/#80). Confirm steps 14 (Waqas no-access state) and 16 (Erik, Stockholm) now pass; both were FAIL/BLOCKED because Self-service was not in the menu. hr-3a/tester-results-2026-12-03b.md:23, :25. App. S
11. **Android + desktop smoke** for HR/ESS (handoff step after the iPad/iPhone retest). handoff:12. App. M
12. **App #85 device check of Link return** (the Link returns to the employee tab). handoff:12; hr3b-run3-lows/done.md:5. App. S
13. **Re-check the HR-3a F2 "selected" tab state with `axe describe-ui`** (tab bar selected trait). backlog:770. App. S

### 1B. "Before HR closes" rows and review findings tied to HR
Batches are sized for one builder.

**Batch BE-A: seed and demo tokens (S, 1 builder, light list)**
- BE #57 review LOWs: header lines 31-32 of `scripts/seed-demo-hr-ess.sh` still say a re-run puts Saima's link back; `docs/agents/seed-d16/done.md` Proof says "not live"; D16 Inbox check passes on any 200 (require a waiting item in both companies); `--d16` is one-way (Bilal keeps HR Admin at Sialkot), document it; DB error inside `for $(q ...)` loop passes silently. `docs/backlog.md:774`; `NeoERP-BackEnd/docs/agents/seed-d16/review-opus.md:30-51`. BE. S
- Security LOW: `scripts/make-demo-tokens.sh` does not check that `NEOERP_AUTH_BASE_URL` is local (add the seeders' localhost guard). `docs/backlog.md:776`. BE. S (marked "before HR closes")
- HR demo seed LOWs (BE #49 review): Ayesha's link and Waqas's end are raw SQL with no audit rows; Bilal's docs rows list Lahore only; seed refreshes shared token files; garbled header; silent wait loop (LOW-6, `scripts/seed-demo-hr-ess.sh:329-334`). `docs/backlog.md:763`; `NeoERP-BackEnd/docs/agents/hr-demo-seed/review.md:27`. BE. S
- HR demo seed: the upcoming job change has no Reports-to part (seed-demo-hr.sql). `docs/backlog.md:707`. BE. S
- Add `scripts/seed-demo-*.sh` and `scripts/make-demo-tokens.sh` to `LIGHT_GLOBS` in `scripts/risk-check.sh` (Jabran OK given; gate change: builder + review + one whole suite, ship with the next BE batch that needs a suite run). `docs/backlog.md:775`. BE. S

**BE-A status (2026-12-03): built as BE #60 (hr/closeout-be-a, code head 22607f45), reviews ACCEPT (security + re-check, second Opus), risk-check REVIEWS OK. **Merged 2026-12-03 inside #61** (whole suite 6845 tests, 1 failure not HR: accounts DatabaseGuardCatalogueTest, red on main since J4 f64d95d3, sent to accounts-lead inbox).** Not built: item 15 in-team readers (needs a cross-service team read, later feature: today only ALL_TEAMS readers see "Also an employee at"); item 7 seed Reports-to change not yet run on a DB (runs at the reseed). LOWs left: late INVITED dropped leaves an open invitation hr does not know (L2/S3, backlog); risk-check-test caller filter misses `echo "$(bash seed...)"` (L5); `requesterLinkedAt` not on pay-details (bank change) approvals (S1: add before the App shows the hint); V21 backfill can date a hand-relinked login to an older invitation (S2, pre-V21 data only). Stale KNOWN_FILES pin for OnboardingService.kt: done on main by 015b4c0f.

**BE-C status (2026-12-03): built as BE #61 (hr/closeout-be-c, stacked on #60; code head b1517199, migration hr V22, next free hr V23). Reviews: security ACCEPT + re-check ACCEPT; second review FIX (M1 contactChangedAt on the bank-change card) → fixed → re-check ACCEPT. Main taken in (90fe90d2), main-merge re-checks ACCEPT x2 (Opus 5.5, Opus 5.5 Security), REVIEWS OK; **merged 2026-12-03 as BE main 3f0f2087**; user guide updated (App #93).** Not built: item 13 step-up L2 sweep and L4 401 audit (backlog rows). LOWs left: `contactChangedAt` (time only) visible to any company-wide `HR.EMPLOYEE.READ` holder and Enter-company sessions on `GET /employees/{id}/change-requests` (set only for deciders outside Enter company, `ofEmployee`); fixed client list in user-service askable codes (L9, noted in user-iam.md). Item 6 already done (company zone).

**Batch BE-B: HR link/invite correctness: DONE, BE #58 merged 2026-12-03 (f4b447a0); App side in App #87**
- Push link and invite state at save time (outbox kick) instead of 5 s / 30 s polling (`EmployeeLinkDispatcher.kt:52`). `docs/backlog.md:772`. BE. M
- Two open invitations for one employee under different e-mails: refuse the second or key the hr projection per invitation. `docs/backlog.md:788`; `NeoERP-BackEnd/docs/agents/hr-be3a/review-opus.md:80`. BE. S
- HR cannot undo a wrong link (only PUT `/api/hr/employees/{id}/user`); Saima to EMP-0115 left over from testing. Decide (see section 3), then build Unlink (T1, audit, notice, END push) or a dev-only reset. `docs/backlog.md:777, :782`; `hr-be3a/done.md:32`. BE+App. M
- Link LOWs from BE-3a: position rename not pushed to IAM (L8); "Also an employee at" ignores viewer team scope (security L5); approval hints for a recently linked login (L1 second half); midnight clock-skew push. `docs/backlog.md:782`; `hr-be3a/done.md:33-35`. BE. M
- HR admin without `IAM.ROLE.READ` cannot pick a role, so the app-access invite cannot be completed (LOW-B product; the BE B3 question). `docs/backlog.md:771`. BE+App. S after decision

**Batch BE-C: HR change requests / ESS writes (M, 1 BE builder)**
- Queue capped count on `GET /change-requests`; `LEGAL_NAME_CHANGE` audit still holds full names; dead duplicate-key fallback in `ChangeRequestJdbcAdapter.insert`; notice language for N2/N3/N5/N6 needs language stored on the request; `/me/profile` opens every sealed request value to list waiting ids; `retroactive` flag (company day vs UTC day); N1/N2 after a just-changed private contact (product call); no cap on unattached `/me/documents` uploads; per-field action hint for own-record refusal. `docs/backlog.md:783`; `NeoERP-BackEnd/docs/agents/hr-be3b/fix-report.md` (Leftovers). BE. M
- Same-key replay only on quick add (job-change and department/position retries get 409, contract item 10 says stored answer). `docs/backlog.md:696`. BE. S
- HR cost-centre picker 403 for custom roles holding only `HR.EMPLOYEE.CHANGE_JOB` or `HR.ORG.MANAGE`; widen gate on `/api/hr/cost-centres`. `docs/backlog.md:697`. BE. S
- Enter-company read-only session: employee page no longer shows `TEAM_SCOPE`-blocked actions (reason shows as missing write codes) and no look-alike-code negative test (`ACCOUNTS.X.ALL_TEAMS`). `NeoERP-BackEnd/docs/agents/hr-enter-company-scope/review.md:21-22`. BE. S
- Step-up LOWs not fixed and not in the backlog: L2 (challenge rows purged only on next issue in the same company, needs a sweep job), L4 (privilege-baseline 401s have no hr audit row), L5 (document reach oracle, negligible). `NeoERP-BackEnd/docs/agents/hr-stepup/done.md:71-73`. BE. S (add backlog rows or accept)
- CSV export: "Contract form" column holds raw codes (write worded labels or document codes). `docs/backlog.md:740`. BE. S
- Cancel an approved future bank change must need a second person; PayDetailsService.inForce needs an access check when Payroll calls it; D23 refusal shows later account's last 4. `docs/backlog.md:718-719`. BE+App. M (Payroll boundary: can move to Payroll)
- Permission-holder count: per-client list of askable codes; confirm branch-level grants never approve HR bank changes. `docs/backlog.md:717`. BE (user-service). S
- hr `department.changed` relay (D7) not built (no relay yet). `NeoERP-BackEnd/docs/agents/hr-be-1b/decisions.md:14`. BE. M (waits for ADR-019 relay, `docs/backlog.md:204`)

**Batch App-A: shell/Link/step-up LOWs from the HR-3 reviews (M, 1 App builder)**
- `AppShellState.selectDestinationNow` (`AppShellState.kt:137`, used at `NeoOpenRequestRouter.kt:45`) is a public guard-free move: narrow it; `LinkLoginSheet.kt:105` Back on the failure state drops a picked login without asking. `docs/backlog.md:779`; `NeoERP-App/docs/agents/hr3b-run3-lows/review-opus.md:30-36`. App. S
- HR App access view model not closed when the HR graph is dropped (~63 s), a record still shown after `recordClosed` can keep a dead view model so Link does nothing. `docs/backlog.md:778`; `NeoERP-App/docs/agents/hr3b-retest-fixes/recheck2-opus.md:50`. App. S
- After Link, tab still offered Give app access next to a pending invite (fixed by #85); verify with the device check (1A item 12). App. (in 1A)
- HR-3b leftovers (#75): People "Link a login" sheet reads only People's loaded page and leaves People search filtered (needs a server filter for logins without an employee, or Load more); a parked record for a destination the new company does not permit is never dropped; a switch failing within one frame can leave a record parked; Inbox Open checks the current company's HR rights, not the item's company. `docs/backlog.md:787`. App (+BE filter). M
- HR-3b F8 tab-entry re-read has no test (`HrRequestsUiTest` fake repo can count calls). `docs/backlog.md:771`. App. S
- ESS host LOWs (#79): no shell-host test for the ESS wide side-list branch; ScreenSizes `ownsScroll = true` frame should fail if the page never claims `NeoPageOwnsScroll`; fully qualified `kotlinx.coroutines.delay` at `NeoStepUpHost.kt:91`. `docs/backlog.md:769`. App. S
- Owner step-up re-asked right after Cancel (show "sign-in needed" with Try again instead of auto retry); "sign-in cancelled" live region stays announced (`NeoStepUpHost.kt:319`). `docs/backlog.md:770`, backlog line "Shell: sign-in cancelled live region". App. S
- HR-3b retest LOWs seen on device, not logged as fixed: search placeholder truncated at nb/sv largest text ("Søk på navn, kode el..." accepted LOW), "asked to change" line layout in Inbox row (run 3 F14 note), avatar initials fixed. retest.md:59, :60. App. S
- SEC-1 round-3 leftovers with HR step-up adoption: LOW-A Keycloak re-auth page "Not you?" link (BE), LOW-B login_hint subject match, LOW-C Cancel squeeze at large text, LOW-D raw ids in unlabelled T3 summary keys. `docs/backlog.md:759`. BE+App. M
- HR export with sensitive columns needs an App T2 path test when that option is added (not needed while App sends `includeSensitive=false`). `docs/backlog.md:781`. App. S (later if no option is added)

- **App #87 security review LOWs** (2026-12-03, `NeoERP-App/docs/agents/hr-unlink-app/review-security.md`): L1 `NeoStepUp.kt:394` `declinedGeneration = generation` races `cancelAll` (use `asked`); L2 chooseRoles defaults `true` fail open (`NeoOpenRequest.kt:19`, `HrRecordHost.kt:198, :245`; server still refuses); L3 pending People request not dropped on company switch (`NeoSmartContentArea.kt:207`, pre-existing); L4 cross-company record checked against current company pages, can stay parked (pre-existing, same as the #75 item above); L5 link() and unlink() can cancel each other's job and leave tab buttons disabled. App. S
- App #87 merged 2026-12-03 (16fab5a7c): Unlink UI, chooseRoles, Withdraw on EMPLOYEE_ALREADY_INVITED, F17 Cancel, F18 Inbox company, #85 LOWs (selectDestinationNow, LinkLoginSheet Back), view-model leftovers, F8 test, ESS host LOWs. Device retest pending.

**App-A status (2026-12-03): merged as App #88 (f497836df), two ACCEPTs (security + second Opus), risk-check REVIEWS OK. LOWs moved into App-B:** second review 1 race test passes on old code / `generation` not @Volatile; 2 failed Load more hides read rows and Try again restarts page 1; 3 switch-landing check role-only, feature-off company lands on feature-off page with no toast; 4 third company picked mid-switch shows a wrong "Couldn't switch" toast; 5 Link sheet rows not lazy; 6 tag LinkLoginSheet Close + Cancel and add the Load more size scene. Security L1 hidden id rows can make an empty T3 summary skip the "full details could not be shown" warning (`NeoStepUpHost.kt:273, :295`); L2 `settle` `permitted` defaults `{ true }` and landing check role-only (`NeoSmartContentArea.kt:229`, `NeoOpenRequestRouter.kt:112`): use the permitted set, make it required; L3 People pick during an unlink dropped silently (`HrAppAccessViewModel.kt:135`). BE need: server filter for logins without an employee record (App filters client-side today).

**App-B status (2026-12-03): merged as App #89 (a2539bb85).** Security FIX (M1 Link sheet crash on a repeated user id) → fixed → both re-checks ACCEPT, risk-check REVIEWS OK, iOS build OK. Item 15 (iOS dev-session after Sign out) skipped: code already re-reads the file on next launch when the store is empty. LOWs left: HR mock change-job write has no PERMISSION/SELF refusal (screens gate on `changeJob.allowed`); BE branch page query unsorted (backlog row).

**Batch App-B: HR design-system and string housekeeping (S, 1 App builder)**
- `NeoTabs` per-tab tags; `NeoFilePickerField` chosen-name cut at 200 % on 320 phone; shrink the baselines (HR-2a/2b). `docs/backlog.md:735`. App. S
- Move HR-2a/2b strings into core (`strings_core_req_hr2a.xml`, `strings_core_req_hr2b.xml`). `docs/backlog.md:736`. App. S
- HR-3a re-check: orphan comment in the four `hr_ess_*` string files. `docs/backlog.md:786` (the other two items there are done in HR-3b, `hr-3b/done.md:8`). App. S
- One shared IBAN check (HR `NeoBankChecks` vs Accounts `ibanValid`). `docs/backlog.md:733`. App. S
- HR mock: `cancel` ignores the `changeJob` block (screen tests pass on a path BE refuses). `docs/backlog.md:757`. App. S
- iOS debug app ignores the dev-session file after Sign out (dev tooling). `docs/backlog.md:741`. App. S
- iOS: Xcode build in every simulator stage (avoid Kotlin names equal to C macros). `docs/backlog.md:708`. App. S (process rule)
- Org branch list paging in the App (default page 20; check every Org list caller). `docs/backlog.md:699`. App. S

**Other must-do HR items**
- **HR user guide does not exist** (`NeoERP-App/docs/user-guide/` has self-service, people-access, roles but no `hr/` pages); HR-3b done row 22 says "none: no HR user-guide pages yet; HR backlog row", but no such backlog row exists. Add pages (employees, change requests, pay details, documents, app access, export) before declaring HR complete. `NeoERP-App/docs/agents/hr-3b/done.md:48`. App (docs). M
- **HR in the app developer docs / `APP-DOCUMENTATION.md`**: confirm HR-1..3b entries are current (done.md says ~113-115 added for HR-3b). `NeoERP-App/docs/agents/hr-3b/done.md:22`. App. S
- **HR demo data**: Data left behind by testing (Ali Hassan to EMP-0110, Kamran Iqbal to EMP-0111, Saima to EMP-0115, invite to retest.person@lhrtex.local, EMP-0118) and no unlink: reset the local DB or reseed before the final acceptance run. retest.md:62, :99. BE (local). S

### Added from HR-3b run 5 (2026-12-03)
- **F17 MEDIUM (App):** "Stronger sign-in needed" dialog cannot be cancelled; Cancel re-shows it at once (Bilal, Ayesha, Zainab). Source: NeoERP-App/docs/agents/hr-3b/tester-results-2026-12-03-retest.md Run 5. Size M.
- **F18 LOW (App/BE):** two Sara Malik Inbox rows look identical and name no company; no Inbox row for an HR-made bank change. Size S-M.
- Run 5 PASS: step 5, sv/da change card, D16, step 21 chips (Bilal), Give/Link hidden while invited. Still open: #85 return after a real Link, step 21 team-manager case (blocked by F17), step 24 passkey.
- **Run 6 (passkey on simulator): NOT POSSIBLE.** Keycloak sends superadmin to Mobile Authenticator (TOTP) setup, no passkey option; step 24 not run. **F19 LOW:** superadmin needs a passkey-registration required action (or a dev software passkey). Step 24 → Jabran's Touch ID session, together with the desktop smoke. **F19 built and reviewed (2026-12-03):** BE PR #64 (hr/f19-passkey), security + second review ACCEPT after a fix round (live check: a password alone cannot reach passkey registration), risk-check REVIEWS OK; go-live row F19-1. Branch realm already applied to the local Keycloak. Held open until Jabran's device test (he tests when he has time): lead runs the branch seeding for superadmin first, then Jabran registers a Touch ID passkey and runs step 24; then one whole-suite run and merge.
- **BE #58 (BE-B) LOWs left** (review-security + recheck2, 2026-12-03): internal link accepts no `inviteId` (make it required); a late INVITED after a manual link can block unlink up to 7 days and INVITE_OPEN names no invitation; `employee_invite_uses.user_id` kept forever (retention); guard-test name says V19 but checks 20; V20 backfill has no test. Left from item 4: "Also an employee at" team scope; approval hints for a recently linked login. Size S-M, BE.

## 2. Cleanup

**Done 2026-12-03:** merged HR/sec branches deleted (App local 2 + remote 14; BE local 7 + remote 19); App `phase/hrp-v2`, `-h0-app`, `-specs` (unmerged) archived as tags `archive/phase-hrp-v2*` then deleted (D-g); tester result files committed via App #90 (screenshots stay local). Left: `seed-d16` worktree (keep until the device retest is done, it holds the demo TOTP secrets); non-HR branches (accounts/*, mp/*, ds/*, fix/*, dev/*) belong to the new Mac and were left.

**Worktrees**
- `NeoERP-worktrees/seed-d16` (BE branch `hr/seed-d16-two-company`, merged as BE #57 `5cab2fcd`): remove worktree and delete local + remote branch. Its `.local-secrets/demo-passwords` shows modified (not opened): drop or discard with the worktree. `git -C NeoERP-BackEnd worktree list`. BE. S
- `NeoERP-worktrees/mod-m1` (App, detached HEAD `d06147da8`): not HR; check merged and remove. App. S
- `NeoERP-worktrees/brand-arc` (App, `brand/itqan-arc-logo`, draft PR #74): not HR; keep until brand decision. App. -

**Local branches**
- App: `phase/hrp-v2` (local behind 13, last commit 2026-11-22; remote `origin/phase/hrp-v2` and `-h0-app`, `-specs` are not merged into main), `core/modules/m2-designsystem` [gone] and `sec/1-app-test-fixes-3` (both merged): delete. App. S
- BE: merged and deletable: `hr/be-1a`, `hr/be-1b`, `hr/be-2a`, `hr/be-2b`, `hr/be-2c`, `hr/be-enter-company-scope`, `hr/seed-d16-two-company`, `phase/hrp-v2`; `phase/4-b2-demo-fm2-be` [gone]. BE. S
- Remote branches already merged into origin/main, deletable (standing OK for worktree/branch cleanup): App `hr/app-hr-1-test-fixes`, `app-hr-1a`, `app-hr-1b`, `app-hr-2-test-fixes`, `app-hr-2a`, `app-hr-2b`, `hr3b-followups`, `hr3b-retest-fixes`, `hr3b-run3-lows`, `stepup-app`; BE `hr/be-1a`, `be-1b`, `be-2-test-fixes`, `be-2a`, `be-2b`, `be-2b-owner-own-fix`, `be-2c`, `be-3a`, `be-enter-company-scope`, `change-request-routing`, `seed-d16-two-company`, `stepup-plan`, `phase/hrp-v2`, `phase/hrp-v2-h0-be`. App `origin/phase/hrp-v2*` (3 branches) are NOT merged: decide (section 3). S

**Open PRs**
- App (Neovatus/NeoERP-FrontEnd): #74 DRAFT "brand: Itqan Arc logo" (not HR). BE (Neovatus/NeoERP-BackEnd): none open. (Handoff line 12 still calls BE #57 an open draft; it merged.)

**Uncommitted files**
- App (main): modified `docs/agents/hr-3b/tester-results-2026-12-03-retest.md`; untracked `docs/agents/hr-3a/shots/`, `hr-3a/tester-results-2026-12-03.md`, `tester-results-2026-12-03b.md`, `docs/agents/hr-3b/shots/`, `hr-3b/tester-results-2026-12-03.md`. Commit with the HR close-out docs (run 5 is being written into the same folder). App. S
- BE (main): clean. Workspace: untracked `docs/brand/concepts/` (brand, not HR).

**Stale docs**
- `.review-channel/handoff-overseer.md:12` says BE #57 is an open draft and the `light list` question is open; BE #57 merged (`5cab2fcd`); light-list row remains in backlog:775. WS. S
- `docs/backlog.md:774` still says "merges with the next BE suite batch"; update to merged with one-time suite exception. WS. S
- `NeoERP-BackEnd/docs/agents/seed-d16/done.md` Proof says not live (see BE-A). BE. S
- `PROJECT-STATE.md` has no HR-3 row (HR-1 row 23 still says "HR starts as `:feature:hr` after M2"; last update 2026-11-27, line 3). WS. S
- Backlog rows to add (BE-3a done.md R4 says to add them; most are in 782/788): hr-stepup L2/L4/L5 (`hr-stepup/done.md:71-73`). WS. S
- `docs/backlog.md:716` "Drop v2 from names (D-114)" is triggered right after the old HR/Payroll/ESS code is deleted; check whether that deletion is done before Payroll starts. WS. M
- Go-live rows P-30 (`HR_LIST_CURSOR_KEY`) and P-33 (hr file KEK ring, malware scanner, export job above 20 000 rows), ACC-R6 (HR document retention) stay as go-live gates, not HR-complete blockers: `NeoERP-BackEnd/docs/operations/hosting-and-go-live-requirements.md:54, :57, :85`. BE. -

## 3. Decisions needed

| # | Decision | Who | Source |
|---|---|---|---|
| D-a | **DECIDED Jabran 2026-12-03: Unlink in HR** (critical action, step-up, audit, notice), built in batch BE-B + App. Was: Does HR get an **Unlink** action (critical action, T1, audit, notice) now, or only a dev reset script? Product call; today a wrong link cannot be undone. | Jabran (product) | backlog:777, :782 |
| D-b | **DECIDED lead 2026-12-03: BE gives the HR app-access invite with no roles Employee self-service only (no new grant); already built in BE #58 + App #87 (checked 2026-12-03).** Was: HR admin without `IAM.ROLE.READ` cannot finish an invite: give HR invite a role-read grant, or BE picks a default role (BE B3 question). | Lead (Jabran if it widens a grant) | backlog:771 |
| D-c | **DECIDED lead 2026-12-03: notify the previous contact too (changed in the last 14 days) and add `contactChangedAt` to the read; built in BE-C.** Was: N1/N2 notices after a just-changed private contact: also notify the previous contact or show `contactChangedAt` on the T3 card. | Lead | backlog:783 |
| D-d | **DECIDED lead 2026-12-03: move to Payroll P0.** Was: Payroll boundary: do the pay-details follow-ups (cancel approved future bank change needing a second person, `PayDetailsService.inForce` access check) close in HR or move to Payroll P0? | Lead | backlog:718-719 |
| D-e | **DECIDED Jabran 2026-12-03: required for HR complete.** Was: Is passkey (LoA3) + step 24 required for "HR complete", or can it ship as a tracked gate row? | Jabran | handoff:12; retest.md:30 |
| D-f | **DECIDED Jabran 2026-12-03: required for HR complete.** Was: Is the Android + desktop smoke and the VoiceOver check required for HR complete, or tracked as gate rows? | Jabran | handoff:12; hr-3a tester b:29 |
| D-g | **DONE lead 2026-12-03: archived as tags, branches deleted.** Was: Remote `origin/phase/hrp-v2`, `-h0-app`, `-specs` (App) are unmerged old phase branches: delete or archive. | Lead | git branch -r --no-merged |
| D-h | Is HR user guide part of "HR complete" (recommended yes) and who writes it. | Lead | hr-3b/done.md:48 |
| D-i | Add dev seed scripts to `LIGHT_GLOBS` (Jabran already OK'd 2026-12-03); lead only schedules the whole suite run (needs Jabran yes per "ask before whole suite"). | Jabran (suite run) | backlog:775 |
| D-j | **DECIDED lead 2026-12-03: not an HR item. D-122 is an IAM second-person approval for Owner/admin grants; stays an IAM backlog item (docs/backlog.md:788, App screens), does not block HR complete.** Was: Run the **D-122 App screens plan** before HR complete (handoff lists it between passkey and "HR complete"). | Lead | handoff:12 |
| D-k | **DECIDED lead 2026-12-03: no. Demo data stays the standard seed; the `--d16` decider persona is not permanent seed state.** Was: Whether to keep a "decider in two companies" demo user (Bilal as HR Admin at Sialkot) as permanent seed state after `--d16` (one-way). | Lead | backlog:774 |

## 4. Later features (backlog, not blocking)
- ESS bell count (R15); atomic reorder of emergency contacts (needs BE endpoint, R11); upcoming job changes on Me (H4-25, R5); employee documents in ESS; "seen" flag for answers. backlog:784
- Remember the last company per device. backlog:767
- Enrollment wizard server-side drafts. backlog:756
- Company grant: Neovatus support sees HR sensitive data (D-113). backlog:711
- KYC / eID verification (BankID, MitID, NADRA). backlog:710
- Read-only Enter company still gets Owner's `PAYROLL.*.READ` codes (apply D-113 when Payroll builds reads). backlog:712
- Four-eyes for Owner/admin grants (D-122, SEC lane). backlog:780 and 768
- NeoERP mobile authenticator (SEC-1 later). backlog:732
- BE department value list for Accounts readers (budget report department filter). backlog:737
- Drop "v2" from names after old code is deleted (D-114). backlog:716
- Gate: READ_EDGES row for the hr-service link contract test (gate file, two reviews). backlog:785
- Shared dashboard by role; mobile push RT-7 with HR/ESS rebuild; ORG-FACTS-2 / E8 shared components for Payroll. backlog:331, :352, :209, :212
- Accounts-owned "department" dimension needing HR read (AC-DIM). backlog:320
- Untrack local secret files before non-dev use. backlog:745

## Counts
Section 1: 13 test/device items + 6 batches (BE-A 5 items, BE-B 5, BE-C 10, App-A 10, App-B 8) + 3 other (HR user guide, docs check, demo data reset). Section 2: 3 worktrees, ~30 branches (local + remote), 1 open PR (not HR), 6 uncommitted App files, 6 stale-doc items. Section 3: 11 decisions. Section 4: 14 titles.
