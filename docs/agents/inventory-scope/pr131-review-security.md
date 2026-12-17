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
