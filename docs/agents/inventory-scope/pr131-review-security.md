# PR #131 (LOC-AUTHZ): security and rights seat

**Verdict: FIX.** One MEDIUM finding: changing a role's `fits` away from LOCATION gets around the new stock-code rule. The fix is small and needs one regression test. No HIGH finding. No caller can get branch or company rights at a location that has not been proved. I found no cross-company oracle. Every failure path ends in a refusal: 422, 503 or 500, never an answer.

Reviewed: `git diff origin/develop...origin/inv/loc-authz` at head `3429a5cc8`. I also read `docs/agents/inventory/loc-authz-define.md` (§7 lead decisions included), `docs/agents/inventory/loc-authz-report.md` and the `standard-roles.md` and contract doc diffs. The neighbours were read at the branch: `UserScopeResolver`, `UserAdminAuthorization`, `OrgModuleAccessClient`, `AccessPreviewService`, `OnboardingService`, `AccessChangeService`, `EmployeeLinkService`, `GrantReplayer` and `EffectivePermissions`. This was a read-only review with no Gradle run. Only the risk scripts were run, from a `--shared` clone in the scratchpad. `usr/` = `services/user-service/src/main/kotlin/com/neovatus/user/`. Line numbers are at `3429a5cc8`.

## Findings

### MEDIUM-1: a fits change away from LOCATION lets a role already held at a stock location take stock codes

- **Where.** `usr/application/service/rbac/role/RoleService.kt:448-469` (`saveWrite`) and `:944-949` (`requireNoStockCodesOnLocationRole`). The seed gate's query has the same blind spot: `LocAuthzGateDatabaseTest.kt:109`, `:126` (`WHERE r.fits = 'LOCATION'`).
- **Scenario.**
  1. A company's own role R has `fits = LOCATION` and is held on location memberships (or open location invitations).
  2. An admin saves R with `fits = BRANCH` and `ITEMS.X` added, either in one save or in two.
  3. `saveWrite` allows a fits change on a role of the company's own (`:449-453`). `requireCodesFitRole(updated, …)` then judges the new `BRANCH`, so `LocationStockRule.appliesTo` is false and the codes pass. Nothing checks that R is still held where BRANCH does not fit, because `requireFits` only judges roles being *added* (`AccessGrantRules.requireFits`).
  4. The location memberships keep R. A proven-location read (`AuthzService.kt:45-99`, the location layer) now unions `ITEMS.X` at the stock location.
  5. That is exactly what the rule says can't happen until INV-2 (Define §3.2: "a company role built now would become live at INV-2 without INV-2's rules"). The seed gate does not catch it either, because it only looks at roles whose `fits` is still LOCATION.
- **Severity.** It is latent today: there are no `ITEMS.`/`INVENTORY.` codes in user-service migrations. It becomes reachable as soon as INV-1 adds item codes, and a Finance company entitles `ITEMS` (Define F24). INV-1 merges before INV-2 lifts the rule.
- **Fix.**
  - In `saveWrite`, when `fits` changes, refuse with 422 `ROLE_DOES_NOT_FIT` (or `LOCATION_ROLE_STOCK_CODES`) if R is held on any membership or open invitation whose scope the new fits does not allow. This at least covers LOCATION memberships and location invitations.
  - Simpler alternative: run `requireNoStockCodesOnLocationRole` when `existing.fits == LOCATION` *or* R is held at any location membership or invitation.
  - Add a regression test in `RoleServiceRulesTest`: "a fits change away from LOCATION on a role held at a location refuses an Items code". It must fail on the current head and pass after the fix.
  - Optionally extend the DB gate with a second query: no stock code is reachable through a role assigned to a membership with `warehouse_id IS NOT NULL`.

### LOW-1: Employee (fits SELF) can land on a location membership, and the stock rule does not cover it

- **Where.** `usr/application/service/employee/EmployeeLinkService.kt:186-190` (`active.minBy { it.createdAt }` can be a location-only person's location membership) and `RoleService.kt:944-949` (`appliesTo` = `fits == "LOCATION"` only).
- **Scenario.**
  1. A stock code is put on Employee through a catalogue edit, or through the company's Employee copy if it can be edited. The SELF rule only refuses P3 codes (`:950-955`).
  2. A location-only employee then holds that code at their stock location without any LOCATION-fit role.
- **Severity.** This needs a deliberate edit of a self-service role. There is no second approver on that placement path, though.
- **Fix.** Apply the stock rule to `isEmployeeRole` / `fits = SELF` roles as well (Employee has no use for item or stock codes), or document the case explicitly as accepted in `inventory.md` §4.4.

### INFO

- **I-1: a same-company existence probe (accepted).** A member, even a location-only or branch-only one, can tell an active (branch, location) pair of their *own* company from an unknown one: 200 versus 422 (`StockLocationProof.kt:55-65`). There is no cross-company oracle:
  - a caller with no ACTIVE membership or session in `orgId` gets 422 before any org call (`:57`);
  - unknown, other-branch, other-company and inactive locations all give the same 422 (`:60-62`; `OrgModuleAccessClient.kt:192-211` checks the company, then the branch, then the warehouse against the scope's company).

  If location names are ever meant to be hidden from branch-only members, the proof would also need the caller's reach at `branchId`. Not needed now.
- **I-2: the in-process gates fail closed (Define Q4).**
  - `UserAdminAuthorization.kt:612`/`:623` (`grantAt`/`effectiveCodes`), `:424` (`rolesGrantable`) and `UserScopeResolver.kt:397` (`verified`) call `effective(..., warehouseId)` with stored-row places.
  - The proof's 422 or 503 propagates: `tryIssue` catches nothing (`:161-184`), and SpEL rethrows runtime exceptions.
  - No `runCatching` turns a refusal into a wider grant. The only `runCatching` (`:242`) is a company-level call without a location.
  - Platform staff are judged by platform codes before the tenant read (`:610`).
- **I-3: fail-open check, clean.**
  - In `OrgStockLocationProof`, `ownCompanyRead` runs outside the `try` (`StockLocationProof.kt:57`), so a database failure gives 500, not an answer.
  - A `ClientRequestException` gives 422. Any other `RuntimeException` gives 503 `ORG_UNAVAILABLE`.
  - The adapter turns a missing token and any transport or HTTP error into `IllegalStateException` (`OrgModuleAccessClient.kt:170`, `:187-190`), so those give 503.
  - A non-runtime `Throwable` propagates as 500.
  - The unwired default `REFUSE_ALL` refuses. `LocAuthzGateDatabaseTest` "the wired proof asks org" proves the Spring context injects the real proof.
  - The Enter-company session path runs after the proof (`AuthzService.kt:45`, `:64`). A branch session still gets nothing at another branch (`:133`).
- **I-4: `CallerAccess.codesAt` and `AccessPreviewService` widen nothing.**
  - `codesAt` (`AccessGrantRules.kt:56-65`) still falls back from a location to its branch. Every request-supplied place is proven first: `AccessChangeService.kt:281-291`, `OnboardingService.kt:1275-1286`, and `AccessPreviewService.kt:56`.
  - With a baseline, `baselineOf` requires `warehouseId` to be the membership's own (`:161-168`).
  - Preview only reads, and its port is nullable ("absent: not checked"). It is wired in production by `OrgModuleAccessClient`.
- **I-5: the library client and the hr deletion.**
  - `EffectivePermissions.kt:89-119` sends no `warehouseId`, and any failure gives `null` (deny).
  - After the deletion, no hr main or test code sends `warehouseId`. `HrIamAuthzClient` has one overload, and `HrPermissionSnapshotKey` has 3 fields (`git grep` over `services/hr-service`).
  - No service sends `warehouseId` to `/api/authz/effective` today.
- **I-6: Extras.** `requireNoStockExtrasAtLocation` covers every write that adds Extras:
  - Add access per place (`AccessChangeService.kt:220`);
  - `applyChange` (`:452`), which serves change access, replace roles and replace overrides. `newExtras` includes a DENY changed to ALLOW (`AccessGrantRules.diffExceptions`);
  - invitation create and edit (`OnboardingService.kt:1206`; on an edit, the grant is filtered to new Extras and DENY at `:548`);
  - second-approver replays, which go back through the same use cases (`GrantReplayer.kt:60-77`).

  Move-to-role only removes exceptions. The machine invitation path (`inviter == null`, `:240`) skips `judgePlace`; it is org-service's enrollment, not a caller choice.
- **I-7: stock-code tagging.** `LocationStockRule` checks the code prefix, `module` and `EffectiveAccess.entitlementModuleOf`. The last one reads `entitlement_module` and falls back to `ModuleCodes.moduleForPermission`. So a code tagged only by `entitlement_module` is caught at runtime, and the runtime rule covers more than the seed gate's SQL.
  - Covered write paths: create, save (fits change *to* LOCATION judged with the current set), permissions, customise (`fits = standard.fits`), apply-update, standard save (its fits cannot change, `:175-176`), standard permissions, standard new version, and the copy follow-up (it takes the checked version set).
  - The one gap is MEDIUM-1.
- **I-8: the pins.**
  - The `KNOWN_FILES` re-pin `OnboardingService.kt` → `a46779ac5` (`scripts/risk-check.sh:432`) equals the head blob. The file has one scan hit, `service = "user-service"` at `:833` (kind `data`), the same as under the old pin.
  - From the old pin `83d62b1e0` to the head, the diff is this PR's 5 lines plus `e72c60602` (DS-PERSON-1 B2c, `granterName`). Neither change reads a file. So the re-pin is justified and scoped correctly.
  - It also accepts `e72c60602`'s change, which was reviewed in its own PR. The report says so.
  - The `TenantRepositoryArchitectureTest` pin adds exactly `OrgStockLocationProof` to the `OwnCompanyScopes` users, with a reason.
- **I-9: the risk checks.**
  - `risk-check.sh origin/develop..origin/inv/loc-authz` gives RISK, with 13 paths, as the report says.
  - `--scope` gives FULL, `graph=none`, for the two known reasons: the `architecture-tests/build.gradle.kts` line 52 project reference, and `scripts/risk-check.sh` itself being in the diff.
  - `risk-check-test.sh` (run at `3429a5cc8` in a scratchpad clone): 171 cases, 169 PASS, 2 FAIL. Both are the known `develop` reds:
    - `scope_fix1_known_files_edges_belong_to_readers` stops at the stale pin of `AccessGrantRequestService.kt`, from #126. That pin's blob `d3e5a0d` is not the head blob `84feb90`, and this PR does not touch the file.
    - `scope_reads_the_real_graph` fails on the graph line.

    No new red.

## Fix-round re-check (head `35b01702a`)

**Verdict: FIX.** MEDIUM-1 is closed for memberships, but there is still a gap through invitations. An expired invitation is not counted as "held", and a resend brings it back to life. The fix is one SQL condition and one test. Everything else is closed.

Read: the fix commits `83d64aaa2` (red), `87cec8bf3` (green) and `bd02cb3a1` (docs), the merge `942f163b8`, and the report's "Fix round" table. The workspace `pr131-review-correctness.md` LOWs 1-7 were read too. This was read-only, with no Gradle. The risk scripts were run from a scratchpad clone at `35b01702a`, and the clone was then deleted. `usr/` is as above.

### MEDIUM-1R: `heldScopes` ignores EXPIRED invitations, which a resend brings back

- **Where.** `usr/infrastructure/persistence/adapter/rbac/RoleUsageJdbcRepository.kt:114` (`i.status = 'PENDING'`).
- **Scenario.**
  1. Company role R (`fits = LOCATION`) is on an invitation at a stock location, and that invitation has lapsed to `EXPIRED`.
  2. The admin saves R with `fits = BRANCH`. `heldScopes` returns no LOCATION, so `requireStillFitsWhereHeld` (`RoleService.kt:453`, `:934`) passes.
  3. A second save adds `ITEMS.X`. A BRANCH role may take it.
  4. The admin resends the invitation. `OnboardingInvite.resend` takes EXPIRED back to PENDING (`persistResend`, `OnboardingService.kt:774-793`).
  5. The invitee accepts. Acceptance does not run `requireFits` again; the only `requireFits` calls are `OnboardingService.kt:1204` and `AccessChangeService.kt:222`, `:450`, `:999`.
  6. Result: a location membership holds R, and R holds `ITEMS.X`. This is the same two-save bypass as before, through an invitation.
- **The docs promise more.** They say "open invitations" (`inventory.md` §4.4, `people-access.md`, `standard-roles.md`). In this code, "open" means PENDING or EXPIRED and not withdrawn (`OnboardingService.kt:1132-1138`).
- **Severity.** Latent, like MEDIUM-1: there are no stock codes until INV-1.
- **Fix.**
  - Change the invitation half of the query to `i.status IN ('PENDING','EXPIRED') AND i.revoked_at IS NULL`. Any status other than ACCEPTED or REVOKED is also acceptable.
  - Add a DB pin for an EXPIRED invitation at a location next to the existing `LocAuthzGateDatabaseTest` "MEDIUM-1 - the levels …" test. It must be red on the current query.
  - (`RoleUsageJdbcRepository.kt:63`, `:72` and `:91` also use PENDING only. They were there before this PR and are out of scope.)

### LOW-2: the seed gate does not cover self-service roles

- **Where.** `LocAuthzGateDatabaseTest.kt:116`, `:133` (`WHERE r.fits = 'LOCATION'`).
- **Scenario.** LOW-1's runtime rule now also covers Employee and `fits = SELF` roles (`RoleService.kt:954`). The Flyway half still checks only LOCATION-fit roles. So a later seed that puts an Items code on `IAM.EMPLOYEE_SELF` (V27 seeds it as SELF) passes every gate.
- **Fix.** Use `r.fits IN ('LOCATION','SELF')` in both gate queries, and reword `GATE_MESSAGE`.

### Re-check items

1. **MEDIUM-1, except the gap above.**
   - `saveWrite` runs `requireStillFitsWhereHeld` before any write (`RoleService.kt:449-454`). It reads memberships of any status, scoped to the company (`ownsRole`, `m.org_id = :org`), and an unwired port refuses.
   - The reds fail for the right reasons:
     - the one-save form was already refused, with `LOCATION_ROLE_STOCK_CODES` from `applyPermissionChange` judging the old fits. The red asserts `ROLE_DOES_NOT_FIT`, which is the new rule.
     - the two-save form ("nothing thrown") was the real bypass.
   - The DB pin proves the query on memberships.
   - My first review's one-save scenario was wrong: that form was already caught. The two-save form stands.
2. **LOW-1 is sound.** `isEmployeeRole` = Employee code or `fits = SELF` (`AccessGrantRules.kt:210`).
   - Roles reach a location membership four ways:
     - by hand: `requireFits` allows only LOCATION there, since SELF fits nowhere;
     - through the employee link: Employee only;
     - through customise, reset or follow-up: the copy keeps its standard role's fits, and a standard role's fits cannot change;
     - through a fits change: refused where the role is held.
   - So, once MEDIUM-1R is fixed, every role on a location membership is either LOCATION-fit or self-service, and both are covered at runtime. Seeds are LOW-2.
   - No stock codes exist today, so the SELF rule breaks nothing.
3. **Correctness LOWs.**
   - LOW-1 is fixed: customise checks the role rules before `requireEntitled` on both branches (`RoleService.kt:566-579`). Add access runs the Extras rule over every place before `requireEntitled` (`AccessChangeService.kt:210-211`). Both reds failed with `MODULE_NOT_ENTITLED`.
   - LOW-2 and LOW-5 are fixed in comments.
   - LOW-3 is fixed: the `inventory.md` §4.4 INV-2 library bullet is there.
   - LOW-4 is fixed: the `user-iam.md` row and the `effective-permissions.md` text and 2026-10-03 row are reworded.
   - LOW-6 is fixed: new tests for standard save, apply-update, invitation edit and `LocationStockRuleTest`.
   - LOW-7 is fixed: a `BeansException` from `getObject()` gives 503 (`StockLocationProof.kt:62`), and `ownCompanyRead` stays outside the `try` (database failure → 500, still closed).
4. **The develop merge.**
   - `origin/develop` = `d44c33336`, which is an ancestor of the head.
   - `git diff d44c33336 35b01702a` touches only this PR's files, so no #116 change is lost.
   - `risk-check.sh` differs from develop by one line: `OnboardingService.kt` `8bff62c0` (develop's current blob) → `3550be1a1` (the head blob). That diff is this PR's 5 lines, and the only scan hit is still `service = "user-service"` (`:833`, data). No pin drift.
   - `risk-check.sh d44c33336..35b01702a` gives RISK (15 paths).
   - `--scope` gives FULL, `graph=04e7d60b…`; the only reason is `scripts/risk-check.sh` being in the diff.
   - **`risk-check-test.sh`: all 171 cases passed.**
5. **No new widening and no new fail-open.**
   - `heldScopes` returns only a set of levels for the caller's own company's role. It leaks nothing, and an unwired port gives 500.
   - The race between a fits change and a parallel role assignment is noted only (INFO); no lock was added.

## Second re-check (head `8552d7ffd`)

**Verdict: MERGE.** MEDIUM-1R and LOW-2 are closed. No other invitation path skips the fits check. I found no new widening and no new fail-open.

Read: commits `ddc5486c9` (red), `4dc3ee396` (green), `2ccc6e9d9` (docs), `45624c685` (a test actor rename) and `8552d7ffd` (report). This was read-only, with no Gradle. The risk scripts were run from a scratchpad clone, which was then deleted.

1. **MEDIUM-1R is closed.**
   - **The fix.** The invitation half of `heldScopes` is now `i.status IN ('PENDING','EXPIRED') AND i.revoked_at IS NULL` (`RoleUsageJdbcRepository.kt:111-116`). That is the code's own meaning of "open" (`OnboardingService.isOpenAt`, `OnboardingInvite.resend`). A REVOKED invitation always has `revoked_at` set, so it is excluded.
   - **The red failed for the right reason.** "MEDIUM-1R - an expired invitation at a location counts as held" inserts a real EXPIRED row. The old query returns `[]` against an expected `[LOCATION]`. The "withdrawn invitation" pin passes both before and after.
   - **Accept adds no role.** Create puts the roles on the invitation and on its pending membership (`OnboardingService.kt:404`, `:408`). Edit replaces both (`:583`, `:590`). Neither `OnboardingFirstLoginService` nor `InviteAcceptFollowUpProcessor` calls `replaceMembershipRoles`.
   - **The pending membership counts as held.** `heldScopes` reads memberships of any status, so the pending membership already counted. The invitation half now also covers an invitation without one.
2. **The enrollment path is fixed, and it was the only gap.**
   - **The fix.** `create` with `inviter == null` now runs `requireFits(grant.roles, place)` at each place, after `requireScope` (`OnboardingService.kt:238-246`). Its red was "nothing thrown"; after the fix it refuses with `ROLE_DOES_NOT_FIT`.
   - **Every other way a role reaches an invitation already checks fits.**
     - Invitation rows are written by create and edit only (`replaceInviteRoles` at `:404` and `:583`).
     - A person's create runs `judgePlace`, which runs `requireFits`.
     - A second-approver replay goes through `createInviteAs`, which has an inviter.
     - An edit runs `judgePlace` for added roles. Kept roles are protected by the where-held fits rule.
     - The enrollment replay (`replayInvite`) returns an existing invitation, after the loop.
     - Customise moves invitations to a copy, and the copy keeps its standard role's fits.
3. **LOW-2 is closed.** Both seed-gate queries now use `(r.fits IN ('LOCATION','SELF') OR r.code = 'IAM.EMPLOYEE_SELF')` (`GATED_ROLE`), the same set the runtime rule covers (`isEmployeeRole`). The message is reworded. No seed holds such a code today, so these tests were green before the change too.
4. **No new widening and no new fail-open.**
   - The machine path is only stricter, and the enrollment owner role is COMPANY-fit at company level.
   - `heldScopes` returns only a set of levels for the caller's own company's role.
   - **Pins.** `OnboardingService.kt` is re-pinned to `c54bc68aa`, which equals the head blob. The only scan hit is still `service = "user-service"`, now at `:838`. The machine test's actor was renamed so it no longer reads as a project name.
   - **Risk checks.** `risk-check.sh --scope d44c33336..8552d7ffd` gives FULL, `graph=04e7d60b…` (the graph reads); FULL only because `scripts/risk-check.sh` is in the diff. **`risk-check-test.sh` at `8552d7ffd`: all 171 cases passed.**
