# PR #131 (LOC-AUTHZ): correctness seat

**Verdict: MERGE.** There is no HIGH or MEDIUM finding. The seven LOWs are docs, comments, ordering and test-coverage
gaps. None lets a location be widened or a stock code through. They can be fixed in the same branch before merge or in a
follow-up row; none blocks.

Read-only, no Gradle. BE `origin/inv/loc-authz` head `3429a5cc8` against `origin/develop` (`git diff origin/develop...origin/inv/loc-authz`,
29 files). Sources: `docs/agents/inventory/loc-authz-define.md` (incl. §7 lead decisions at `7e5790f9e`),
`docs/agents/inventory/loc-authz-report.md`, workspace `docs/inbox/leads.md` L-573/L-574. Paths below: `usr/` =
`services/user-service/src/main/kotlin/com/neovatus/user/`, `usrT/` = `services/user-service/src/test/kotlin/com/neovatus/user/`.
Every `file:line` below is at the head.

## Checks

| # | Check | Result |
|---|---|---|
| 1a | Proof sits in `AuthzService`, covers all five callers | OK. `usr/application/service/authz/AuthzService.kt:45` runs before any membership read, and the 3-arg overload delegates (`:31`). The callers are the controller (`AuthzController.kt:66`), `UserScopeResolver.kt:397` and `UserAdminAuthorization.kt:424`, `:623` (via `grantAt` for `:229-231`, `:448-450`). Bootstrap (`AppBootstrapService.kt:77`, `:167`) passes no location. |
| 1b | Order | OK. Null `warehouseId` skips the proof and makes no org call (`AuthzService.kt:45`). Then `branchId == null` is refused (`StockLocationProof.kt:57`). Then `ownCompanyRead` runs, with no org call and outside the try (`:58`). Then `requireActiveScope` (`:60`). `ownCompanyRead` → `isMemberOrSession`/`mint` makes no `AuthzUseCases` call and stores nothing on the request (`UserScopeResolver.kt:293-299`, `:406-409`, `:423-448`), so there is no recursion and no clobbered issued scope. |
| 1c | 422 / 503, never 500 | OK. A `ClientRequestException` (incl. `UnprocessableException`, `ClientRequestExceptions.kt:36`) is answered 422 `LOCATION_NOT_IN_BRANCH`. Any other `RuntimeException` (the adapter's `IllegalStateException`, `OrgModuleAccessClient.kt:170`, `:189`) is answered `NeoErpRefusal(UNAVAILABLE, ORG_UNAVAILABLE)` (`StockLocationProof.kt:61-66`). In-process gates: SpEL rethrows a bean method's `RuntimeException` unwrapped, and `tryIssue` has no catch, so 422/503 reach the caller as on the HTTP path (Define Q4, accepted). |
| 1d | No oracle | OK. Unknown, other-branch, other-company, inactive, branchless and non-member cases all give the same code and the same message (`RoleRuleException.kt:224-225`). A non-member never reaches org. org is asked with the caller's own company only (`scope.companyId == orgId`), so another company's location reads as unknown. |
| 1e | Default fails closed | OK. `StockLocationProof.REFUSE_ALL` (`StockLocationProof.kt:33`) is the constructor default (`AuthzService.kt:25`). `LocAuthzGateDatabaseTest` "the wired proof asks org …" proves the Spring context injects `OrgStockLocationProof`, not the default. |
| 2a | One predicate | OK. `usr/domain/model/rbac/LocationStockRule.kt:16-25` is the one predicate, read by `RoleService.kt:947` and `AccessGrantRules.kt:434`. It matches the SQL gate: `entitlementModuleOf` falls back to the code prefix (`ModuleCodes.kt:59-62`), which the prefix test already covers. |
| 2b | Nine write paths, one wrapper | OK. `requireCodesFitRole` (`RoleService.kt:934-937`) replaces all nine `requireNoAdminCodesOnSelfService` calls: `:190`, `:217`, `:269`, `:422`, `:459`, `:464`, `:524`, `:577`, `:696`. No direct call remains. A copy cannot change fits (`RoleService.kt:449-453`), and a standard role cannot change fits (`:175`), so reset and the catalogue follow-up cannot produce a LOCATION copy with stock codes. `createStandard` writes no codes (`:119-147`). |
| 2c | Before `requireEntitled` | Holds at create (`:422` < `:424`), save and permissions (`:464`/`:524` < `:526`), Change access (`AccessChangeService.kt:452` < `:473`) and invite create (`OnboardingService.kt:240` judgePlace < `:242`). It does **not** hold at customise or Add access (LOW-1). |
| 2d | Extras rule in `AccessGrantRules`; `OnboardingService.kt` | OK and justified. The rule is `AccessGrantRules.kt:427-436`. `OnboardingService.kt` changes by one call in `judgePlace` (`:1205-1209`). The Define's §6 Q1 promise of "no re-pin" was corrected by the lead's §7 Q1 decision (`7e5790f9e`), because `requireEntitled` carries no place and judgePlace is where the invitation's place is known. The re-pin `scripts/risk-check.sh:432` → `a46779ac5` equals `git rev-parse origin/inv/loc-authz:…/OnboardingService.kt` (INFO-1). On an edit, `judgePlace` gets new ALLOWs only (`OnboardingService.kt:545-551`), so held Extras stay, as the docs say. `newExtras` includes DENY→ALLOW changes (`AccessGrantRules.kt:157`). All membership-override writes go through `AccessChangeService` (`:250`, `:485`, `:1010`). |
| 3a | `AuthzServiceTest` → refused, one assertion each | OK in substance. The three location cases left `AuthzServiceTest` and now sit in `usrT/application/service/authz/AuthzLocationProofTest.kt` as refusals: `:116-176` (incl. "their own location named under another branch" `:136` and "a location-only member … org does not know" `:174`). The hierarchy is in `:181-215`. Each test has one assertion (INFO-2). |
| 3b | Gate message reworded | OK. `LocAuthzGateDatabaseTest.kt` `GATE_MESSAGE` names INV-2 and `LOCATION_ROLE_STOCK_CODES`, with no "falls back". |
| 3c | DB case on real wiring | OK. The real `AuthzService`, `OrgStockLocationProof` and `UserScopeResolver`, plus migrations. Only `OrgCompanyFactsPort` is a `@Primary` fake (the `GrantSecondApproverIntegrationTest` pattern). The refusal case passes under REFUSE_ALL too; the wiring pin closes that gap. |
| 3d | Reds | OK. The `AuthzLocationProofTest` red is a compile red (new API, two errors in that file only). The DB case and seven role-editor, two Add/Change access and one invitation cases are assertion reds ("nothing was thrown"). The `859a57615` fix is right: the standard-permissions case first threw `ConflictException` because the fixture was a system role (`requireMutableTenantRole`). It now uses a non-system LOCATION standard role, so the red is the rule's. The wiring pin (`642877f7d`) was added after green and has no red of its own. On old code or REFUSE_ALL it fails because org is not asked. |
| 4 | hr dead code | OK. `HrIamAuthzClient.kt:37-70` is one overload with the old body, minus `warehouseId` and its log field. `HrPermissionSnapshotKey` drops `warehouseId` (`HrPermissionSnapshotCache.kt:9-13`). No caller or subclass uses either (`git grep` over `services/hr-service`). There is no behaviour change. This matches L-573. |
| 5 | `0d99c48ba`, `642877f7d` | OK. `0d99c48ba` routes the entitlement module through `EffectiveAccess.entitlementModuleOf` and removes `LocationStockRule.isStock(Permission)`. `EntitlementRuleArchitectureTest` is not edited, so the rule is not weakened. The only architecture-test edit is `TenantRepositoryArchitectureTest.kt:652-658`, which adds `OrgStockLocationProof` to the `OwnCompanyScopes` pin as planned in Define §3.1. `642877f7d` is test-only. |
| 6 | Docs | Mostly accurate, and "until INV-2" appears in `inventory.md` §4.4, `people-access.md:67-69`, `user-iam.md:1451` and `standard-roles.md:393-397`. Gaps: LOW-3 and LOW-4. |

## Findings

**LOW-1: the stock rule runs after `requireEntitled` on two paths.**
- In customise, `RoleService.kt:573` (`requireEntitled`, and `requireWithinOwnRights` at `:574`) runs before `requireCodesFitRole` at `:577`.
- In Add access, `AccessChangeService.kt:207-208` runs before the per-place `requireNoStockExtrasAtLocation` at `:220-223`.

An `INVENTORY.*` code (not entitled anywhere yet) is still refused, but as `MODULE_NOT_ENTITLED` (or `ABOVE_OWN_RIGHTS`), not `LOCATION_ROLE_STOCK_CODES`. This contradicts Define §3.2 ("before `requireEntitled`"). It is safe: still a refusal. *Fix:* in customise, call `requireCodesFitRole(standard, requested…)` inside the `else` branch before `:573`. In Add access, run the Extras rule over `places` before `:207`. Or record the order as accepted.

**LOW-2: a D-122 KDoc is orphaned.** `RoleService.kt:927-932` (the D-122 "self-service never carries P3" KDoc) now sits directly above the new wrapper's KDoc (`:933`), not above `requireNoAdminCodesOnSelfService` (`:951`). *Fix:* move the block to `:951`.

**LOW-3: the INV-2 library note is missing from `inventory.md` §4.4.** Define §3.5 and §4.5 (D9) ask §4.4 to record that the library client (`EffectivePermissions.kt:89-111`) turns any non-200 into "no answer". When INV-2 adds the location, it must tell 422 (refused → 403) from 503 (unavailable). §4.4 (`docs/api/inventory.md:247-281`) has no such line, and the report's "For INV-2" note does not carry it either. *Fix:* add one bullet to §4.4.

**LOW-4: two contract lines still describe the fallback without the proof.**
- `docs/api/user-iam.md:696` (`warehouseId` param row) still reads "falling back to the branch, then the company", with no proof, 422 or 503.
- `docs/modules/iam-people-roles/effective-permissions.md:30` and decision row `:68` read "a location with none falls back to its branch" with no "proven".

*Fix:* add "once proven (LOC-AUTHZ; else 422 / 503)" to all three. Mark `:68` as narrowed by the 2026-12-17 row.

**LOW-5: a stale count in the gate test's KDoc.** `usrT/application/service/authz/LocAuthzGateDatabaseTest.kt:52` says "`AuthzServiceTest`'s six 'a location-only member …' pins". Three remain there; the rest moved to `AuthzLocationProofTest`. *Fix:* reword.

**LOW-6: some covered write paths have no test of their own.** The report states the first gap itself.
- `saveStandard` with codes (`RoleService.kt:190`) and `applyUpdateWrite` (`:696`) have no test.
- The invitation *edit* path (`OnboardingService.kt:545-551` → `judgePlace`) has no test; only create is tested.
- The predicate's `INVENTORY.` prefix and `module`/`entitlement_module`-only variants have no test; every case uses an `ITEMS`-tagged or `INVENTORY.ITEM.CREATE` code.

*Fix:* add a small `LocationStockRuleTest` (prefix ×2, module, entitlement module, negative) and one apply-update case. Or log a backlog row.

**LOW-7: a wiring failure would answer 500.** `StockLocationProof.kt:58`: `ownCompanyScopes.getObject()` is outside the try, so a missing `OwnCompanyScopes` bean would be a 500, not a refusal. It only happens on misconfiguration (`UserScopeResolver` is always wired) and still fails closed. *Fix (optional):* `getIfAvailable() ?: throw RoleRuleException.locationNotInBranch()`.

**INFO-1: the re-pin also absorbs a develop change.** The pin moves from `83d62b1e` to `a46779ac5`. That also takes in develop's `e72c60602` one-line change to `OnboardingService.kt` (`staffMarks.staffAmong(listOf(granterId))`, display only). That change was the known develop red, and it adds no file or data read.

**INFO-2: tests moved rather than flipped.** The Define said the `AuthzServiceTest` cases would flip in place. The builder moved them into a new `AuthzLocationProofTest` with its own org fake and kept the G2 equivalents. Coverage is equal or better. The report does not name this as a deviation.

**INFO-3: Q4 cost holds as the Define said.** Every location-named people-admin gate now makes one own-companies read, one session read and one org call, twice per act (`grantAt`, then `verified`). There is no cache; Define §6 accepted this.
