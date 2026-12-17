# PR #128 (INV-0b, the Items any-of area): correctness seat review

**Verdict: MERGE.** There are no HIGH or MEDIUM findings. Items 1–3 are correct and fail closed, and the tests would catch wrong code. For item 4, the pins are real at the service layer and no half-built library code ships. The three LOWs are docs and test-depth items. They can be fixed on the branch before merge (LOW-1 is a five-line docs edit) or carried as rows.

Reviewed `git diff origin/develop...origin/inv/inv-0b-any-of` (red `f971c541b`, green `436913fc7`, report `3b9f9359a`)
against `docs/agents/inventory/inv-0-define.md` §3.2 and `docs/agents/inventory/inv-0b-report.md`. This was a read-only review after `git fetch`. I ran no Gradle. All line numbers are at `origin/inv/inv-0b-any-of`.

## 1. The rule lives only in `EntitlementCatalog.modulesSatisfying`: holds

- **The catalogue.** `EntitlementCatalog.kt:266` `modulesSatisfying` returns the area's modules for an area code and `setOf(code)` (trimmed, upper case) for anything else. `areas` (`:225-228`) is declared before the `init` block, so `checkAreas(areas, moduleCodes)` (`:240`) sees it initialised. `CatalogArea` (`CatalogModel.kt:200-211`) checks the code is upper case, there is at least one module, and no module repeats. `checkAreas` checks that modules exist, an area code is never a module code, and area codes are unique.
- **The library.** `EntitlementGate.checkArea` (`EntitlementGate.kt:87-104`) reads `modulesSatisfying`. No other any-of logic exists in `shared/` or `services/` (the architecture test `noSecondAnyOfRuleOutsideTheCatalogue` passes).
- **user-service.** `EffectiveAccess.isModuleEntitled` (`EffectiveAccess.kt:127-131`) is the one caller. `RoleService` (`:336`, `:690`, `:911-914`, `:945`) and `PermissionService` (`:81`, `:105`) now call `EffectiveAccess`. Their private `entitlementModuleOf` and `entitledIn` are deleted. Every other user-service path already went through `EffectiveAccess.isEntitled`: `AccessGrantRules:422` (Extras, and onboarding via `requireEntitled`), `AccessPreviewService:130`, `MembershipAccessService:143`, and `EffectiveAccess:194`. `AppBootstrapService` only passes the module list through and judges no permission.
- **No behaviour change for single-module codes.**
  - The old `RoleService.entitledIn` was `module in enabled` over a set that was already trimmed and upper case.
  - The old `PermissionService` test was `entitlement == null || enabled == null || entitlement in enabled`.
  - The new `isModuleEntitled(m, set)` is `m == null || set == null || setOf(m) ∩ upper(set) ≠ ∅`. That is the same for any code that is not an area code.
  - No stored permission has `module`/`entitlement_module = 'ITEMS'` today (`git grep ITEMS services/user-service/src/main/resources` finds none). So the only codes whose answer changes are the INV-1 rows still to come.

## 2. `checkArea`: company level, any-of, fail closed: holds

- `ServiceAuthorization.kt:116-118` uses the area path only when `rule.moduleCheck && moduleCode != null && rule.area != null`. The permission check (`:113`) runs first and is unchanged.
- `checkArea` makes one `source.effective(companyId, null, read)` call. So it reads at company level, and a branch override is never consulted. No answer gives 503. Any module `on` passes. If none is on and one is missing, it logs and answers 503. If all answered and none is on, it answers 403 `areaNotEnabled`.
- The cache semantics are the module check's own. Reads may use a stale answer only after a transport failure. Writes need an answer ≤30 s old.
- The `cause` value is the shared off-cause, or null when the causes differ. In org's resolver `statusCause` takes precedence over `NOT_AVAILABLE` (`EntitlementResolution.kt:321-328`). So for a suspended company all four modules carry `COMPANY_SUSPENDED`, and the documented example is accurate.
- An unknown area at runtime throws `IllegalStateException` (500, not a pass). Start-up prevents that case.

## 3. The 503 → 403 correction: true in code, and the contract matches

- org's machine read `POST /api/internal/org/facts/resolve` returns, for each entitlement set, `effective(companyId, branchId)` (`OrgFactsService.kt:91-98`).
- The resolver maps `CompanyModuleEntitlement.commercialCatalog()` (`EntitlementResolution.kt:246-252`). That is `EntitlementCatalog.modules` filtered to COMMERCIAL (`CompanyModuleEntitlement.kt:40-51`, `:100`), whether implemented or not.
- Unimplemented modules resolve with `effective = false` and `offCause NOT_AVAILABLE` (`:299`, `:324`).
- The library's `HttpEntitlementClient.SetBody.toModel` keeps every module it is given.
- So INVENTORY, SALES and PURCHASING are always present. A company with none of the four on gets **403**, not 503. 503 stays the answer for real skew or a partial answer.
- The contract row (`docs/api/inventory.md` §4.3 table) was already written conditionally: 403 when "org answered for all four and none is on", 503 when one is "missing from org's answer". It is consistent with this.
- INV-0d's `EffectiveEntitlementsWebTest.demoCompanyEffectiveReadListsTheEightInventoryFeaturesOff` pins that INVENTORY appears (member read, same resolver). No test pins SALES/PURCHASING on the machine path (INFO-1).

## 4. Start-up refusals; is a stricter refusal needed?

`NeoErpSecurityStartupCheck.kt:187-208` refuses all three of the Define's cases. It also refuses an area with `gateReads = true` and an area on `moduleCheck = false` (`:154`), and an area in a service without `module-code` (`:318`). An area endpoint counts as module-checked (`:112`), so the "no usable machine client" check still applies. All five cases are tested by message in `AreaStartupCheckTest`.

**My view: no stricter refusal is needed for correctness or security.** I considered one: a check that every `anyOf` code on an area endpoint is written with `entitlement_module = <area>`. Both mismatches fail closed:

- An area endpoint whose code is gated by INVENTORY: a Finance-only role loses the code, so the answer is 403 `PERMISSION_DENIED`.
- A module endpoint whose code is gated by ITEMS: org says INVENTORY is off, so the answer is 403 `MODULE_NOT_ENABLED`.

The library cannot see user-service's permission rows at start-up anyway. The right home is INV-0c's code manifest or INV-1's migration test (INFO-2), not this library.

## 5. `MODULE_LABELS` / `MODULE_ORDER`: confirmed

`PermissionService.kt:148` lists `ORG, IAM, HR, PAYROLL, ACCOUNTS, ITEMS, INVENTORY`, and `:156-157` adds the labels Items and Inventory. This matches Define §3.2 item 3 and C6. BE docs document no App expectation for group order: `docs/api/roles-rl1.md:119` says only "Order follows `sort_order`", which applies within a group. C6 says the App reads the group's `entitled` flag unchanged. Putting Items before Inventory, both after Accounts, is a reasonable presentation choice. Confirmed. The contract could name the group order (INFO-3).

## 6. Docs

- **ADR-016.** The amendment heading is "Amendment 2026-12-17 (INV-0b) … Proposed (INV-0b), awaiting Jabran". Its content matches the code (company level, any-of, 503/403, start-up rules, user-service). Merging inert code before acceptance is low risk, because no endpoint uses `area` until INV-1. INV-1 must not ship an area endpoint before Jabran accepts.
- **`security-tiers.md`.** The annotation row, step 5, "Catalogue areas", the start-up list and the test table all match the code.
- **`entitlements-modules.md`.** Matches.
- **`inventory.md` §4.3.** Matches items 1–3.
- **`inventory.md` §4.4 is stale against the lead's decision.** See LOW-1.

## 7. Would the tests fail on wrong code? Yes, for items 1–3

| Wrong code | Caught by |
|---|---|
| All-of instead of any-of, or only the service's own module (FINANCE) | `AreaEntitlementTest.salesOnlyCompanyWrites`, `.purchasingOnlyCompanyWrites` (the test app's module is FINANCE, so the Finance-only tests alone would not catch it; these two do) |
| Read at the person's branch | `.theAreaIsReadAtCompanyLevelOnly` (asserts that only `(company, null)` is asked), `.aBranchOverrideOffDoesNotTurnItemsOff` |
| A missing module treated as off (403) | `.noneOnAndOneMissingIsUnavailable` / `…OrgUnavailable` |
| A missing module refusing even when one is on | `.oneOnPassesEvenWhenAnotherIsMissingFromOrgsAnswer` |
| Wrong `details` or `cause` | `.noneOfTheFourNamesTheAreaAndItsModules` (exact map) |
| Module check before the permission check | `.withoutTheCodeThePersonIsRefusedBeforeOrgIsAsked` |
| user-service ignoring the catalogue | Seven reds named in the report (role save, Extra, `isEntitled` Finance/Sales, group Finance/Purchasing, order) |
| A second copy of the rule | `EntitlementRuleArchitectureTest`; the planted copy failed 3 of 6 (report). The matcher self-test pins what is caught |

The gaps are narrow: LOW-3, and the grep's name-based reach (INFO-4).

## 8. Item 4: pins real, nothing half-built ships

- **Nothing half-built ships.** The diff adds no `warehouseId` to the library, no `ServiceCall` location target and no location role. `EffectivePermissions` still sends company and branch only. Since the library never names a location, the widening fallback in `AuthzService.kt:40-60` cannot be reached from any `@ServiceEndpoint`.
- **The pins are real at the service layer.** The six `AuthzServiceTest` "a location-only member …" tests (`:177-212`) exercise `AuthzService` logic on these points:
  - a location membership counts only when its id is named;
  - a branch mismatch gives nothing;
  - an unknown id gives nothing to a location-only member.
- **The DB half is not pinned by them.** See LOW-2. The fixture's `findActiveMembership` returns `null` unconditionally (`:228`). The real guarantee that a location-only member has no company or branch membership sits in `AuthzQueryRepositoryAdapter.findActiveMembership`:
  - `…BranchIdAndWarehouseIdIsNull…` for the exact match;
  - `…BranchIdIsNull…` for the root, which is safe only because of `V28__membership_location_scope.sql:23` `CHECK (warehouse_id IS NULL OR branch_id IS NOT NULL)`.
- **Scope of LOC-AUTHZ.** The WS backlog row `docs/backlog.md:1268` matches the deferral. It says LOC-AUTHZ must merge before INV-2 and before any location role is seeded.

## Findings

### HIGH

None.

### MEDIUM

None.

### LOW

**LOW-1. `inventory.md` §4.4 still says "open for a decision", and its "Decided" paragraph still reads as INV-0b's work.**
`docs/api/inventory.md:237-258`.

- `:250` says "the library half is not built; open for a decision", and `:247` says "INV-0b records its fail-closed test here … when it merges".
- The lead has since deferred item 4 to backlog row LOC-AUTHZ (option A proposed, L-570), to merge before INV-2 and before any location role is seeded.
- As written, the contract leaves an INV-2 builder unsure whether the Q-B shape is still the plan and who owns it.

*Fix:* change the `:250` status to:

> Deferred to LOC-AUTHZ (WS `docs/backlog.md`, 2026-12-17): option A proposed (user-service validates the location through org and refuses an unknown or foreign id); merges before INV-2 and before any location role is seeded.

Keep the pin list. Replace "INV-0b records its fail-closed test here" with "LOC-AUTHZ records …".

**LOW-2. The G2 pins do not cover the repository query that actually keeps a location-only member out of company and branch answers.**
`services/user-service/src/test/.../authz/AuthzServiceTest.kt:228`.

- The fixture hard-codes `findActiveMembership(...) = null` ("the real query never returns a location row here").
- If someone dropped `WarehouseIdIsNull` from `AuthzQueryRepositoryAdapter.findActiveMembership` or `V28`'s CHECK, all six pins would stay green.

*Fix:* add one adapter-level test next to `AccessChangeIntegrationTest`'s existing `findActiveMembership` use (`:255`). Seed a single location membership, then assert that `findActiveMembership(user, org, null)` and `findActiveMembership(user, org, branch)` both return null. Do it now, or make it an explicit item in the LOC-AUTHZ row.

**LOW-3. Nothing proves the catalogue's `init` actually calls `checkAreas`.**
`EntitlementCatalog.kt:240`.

- `CatalogAreaTest` calls `checkAreas(...)` directly with bad input.
- If someone deleted the `checkAreas(areas, moduleCodes)` line from `init` (Define §3.2 item 1: "The `init` block checks …"), every test would still pass. A later area with a typo'd module would then load silently.
- The library side would still fail closed (missing module → 503), but user-service would treat the typo as "never entitled" without any error.

*Fix:* either add a one-line source assertion in `EntitlementRuleArchitectureTest` (the catalogue file contains `checkAreas(areas, moduleCodes)` inside `init`), or have `everyAreaModuleIsACatalogModule` exercise `checkAreas(EntitlementCatalog.areas, moduleCodes)` and also assert `init` ran.

### INFO

- **INFO-1.** No test pins that org's machine read lists SALES and PURCHASING (only INVENTORY, via INV-0d's member-read test). If one were ever dropped, a company with none of the four would get 503 instead of 403. That still fails closed. A one-line assertion in an org facts test would lock in the 403 the contract describes. Define §8.2 (`inv-0-define.md:966`) still carries the "if left out, 503" uncertainty; the report's correction 4 settles it.
- **INFO-2.** The future guard for a code/endpoint area mismatch belongs in INV-0c's manifest or INV-1's migration test, not the library (see §4). Both mismatches fail closed.
- **INFO-3.** `docs/api/roles-rl1.md:119` documents no group order. A line saying "groups: ORG, IAM, HR, PAYROLL, ACCOUNTS, ITEMS, INVENTORY, then the rest alphabetically" would make the App expectation explicit.
- **INFO-4.** `EntitlementRuleArchitectureTest` catches copies by name (`entitlementModuleOf|entitledIn|isEntitled|isModuleEntitled`) and by `.entitlementModule` reads. A renamed copy that uses only `ModuleCodes.moduleForPermission` would slip through. This is acceptable for a grep check; reviewers remain the backstop.
- **INFO-5.** Area endpoints return `FeatureDeclaration.MODULE_ONLY`, so start-up logs them under "module-only endpoints (module FINANCE, no feature)" (`NeoErpSecurityStartupCheck.kt:123`). That is slightly misleading for an area endpoint. A separate "area endpoints" log line would help operators. Cosmetic.
- **INFO-6.** The ADR-016 amendment is Proposed while the code merges. This is fine because no endpoint uses `area` before INV-1. INV-1's Define should list Jabran's acceptance as a precondition.
