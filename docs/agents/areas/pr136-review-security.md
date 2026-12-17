# PR #136 security and rights seat: AREA-1/AREA-2 (shared-data areas, ADR-016 v2.1 / D-211)

**MERGE.** No HIGH and no MEDIUM. Five LOWs and five INFOs follow. None of them opens a code, a module or an area today,
because no area endpoint exists and no ITEMS row is seeded. L1 and L2 should land with INV-1 at the latest, since INV-1
adds the first area endpoint and seeds the first area rows.

- **Reviewed:** BE `a046ddee8` (PR head, `area/area-1-2`). It is based on `origin/develop` `7662409f8`, and the
  merge-base is the same SHA.
- **Diff read:** `git diff origin/develop...a046ddee8`.
- **Other inputs:**
  - the Define `docs/agents/areas/area-1-2-define.md` (`1a9ff33f`);
  - the report;
  - the workspace verdict, including M1 and M2 and their re-check;
  - ADR-016's 2026-12-17 amendment (BE `docs/adr/ADR-016-security-model-and-scopes.md:201-283`).
- **Read only, no Gradle.** I ran two shell gates myself:
  - `scripts/risk-check.sh origin/develop..a046ddee8`;
  - `scripts/risk-check-test.sh` (results under "Pins and gates").
  Neither changed the checkout; both write only to temp folders.

## Threat checks

### 1. Widening through areas: holds

- **An area cannot carry a feature.** The start-up check refuses an area endpoint that declares anything but
  `["*MODULE"]` (`NeoErpSecurityStartupCheck.kt:215-218`).
- **No approve, confirm or reveal code.** Catalogue construction refuses a code whose last segment is `APPROVE`,
  `CONFIRM` or `REVEAL` (`CatalogModel.kt:164`).
- **`OWNER_ONLY` areas.** An `OWNER_ONLY` area holding anything other than `READ` or `PICK` is refused
  (`CatalogModel.kt:165-167`). `CatalogAreaTest.anOwnerOnlyAreaWithAManageCodeIsRefused` covers it.
- **ITEMS codes.** They are the nine J4 codes and are pinned by a test.
- **A module the company never bought.** An area is on only through a module's `effective`
  (`EntitlementAreas.kt:36`). `effective` is `switchedOn && statusCause == null` and needs `definition.implemented`
  (`EntitlementResolution.kt` `resolveModule`). This gives the following cases:
  - INVENTORY, SALES and PURCHASING are `implemented = false`, so they never turn ITEMS on (INV-G1).
    `anUnimplementedModuleSwitchedOnAtABranchNeverTurnsAnAreaOn` covers this.
  - Outside the agreement, a company may switch a branch on only inside its agreement. Above the agreement it gets
    `MODULE_NOT_IN_AGREEMENT` (`EntitlementService.kt:317-325`). A platform extension above the agreement needs an
    amendment reference (`:331-332`).
  - So an area opens only where the module itself is already open. The area adds no new route around the agreement.
- **A suspended or inactive branch or company.** Every branch resolution copies the company inputs, including
  `companyStatus`, and sets `branchStatus`. `statusCause` turns anything other than ACTIVE off. `RecordStatus` has only
  ACTIVE, INACTIVE and SUSPENDED, and there is no soft delete for branches. Tests `anInactiveBranchNeverTurnsAnAreaOn`
  and `aSuspendedCompanyHasTheAreaOffWhateverItsBranchesSay` cover this.
- **A branch-level module opens an area at a branch where the person has no rights.** This is by design: D-211 item 1
  and ADR §2.4 ("for the company or at any of its branches"). Three things still apply:
  - the area is company-level master data;
  - the person must still hold the code;
  - module endpoints at the other branch stay off, because they read the branch answer (`AreaEntitlementTest`
    `theServicesOwnModuleEndpointStillNeedsItsModule`).
- **Old-Mac answer 3 (addendum).** A RULES §8 arrangement 2 addendum turns the area on company-wide. This matches the
  ADR, as old-Mac check 3 recorded.

### 2. Fail open: holds

- **Library.** No answer gives 503. An answer without the area also gives 503 (`EntitlementGate.kt:95-101`):
  - an older org's `areas` field is null, so the map is empty and the result is 503;
  - `AreaBody.on` defaults to `false` (`HttpEntitlementClient.kt`).
  Tests 15-20 cover this, including `anAnswerWithoutTheAreaIsOrgUnavailable` and `noAnswerFromOrgIsUnavailable`.
- **`onCodes`** (`OrgModuleAccessClient.kt:78-110`) makes its own request and does not reuse `effectiveEntitlementsOf`.
  - Every path inside one `runCatching` throws `OrgUnavailableException`:
    - no token;
    - a 5xx answer;
    - org unreachable;
    - an unreadable body;
    - no body;
    - no company-level set (also `COMPANY_NOT_FOUND` with `entitlements: null`);
    - `areas` null;
    - a catalogue area missing.
  - Tests 23a-i in `OrgModuleAccessClientOutageTest:158-216` each assert a typed throw, and there is a
    "never an empty set" case.
  - The module part matches the old `listByCompany`. Both read the same company-level `effective` resolution
    (`OrgFactsService.kt:74-76, 91-93`), so module behaviour does not change.
- **`isModuleEntitled(code, on: Set<String>)`** (`EffectiveAccess.kt:126`) takes a non-null set. I grepped every
  caller:
  - `AccessChangeService:212, 473`;
  - `AccessPreviewService:98, 131`;
  - `MembershipAccessService:109, 144`;
  - `OnboardingService:1238`;
  - `RoleService:337, 693, 917, 979`;
  - `PermissionService:107`;
  - `AccessGrantRules:423`.

  Each gets its set from `onCodes`, and a missing port throws `OrgUnavailableException`. The only "entitled without a
  set" path is `PermissionService:107` `enabled == null`, which is the no-company platform catalogue (I-2).
- **The guard.** `OrgModuleOutageArchitectureTest.CALLS` holds `.onCodes(` (`:100`). There is a planted
  `runCatching { port.onCodes(scope) }.getOrDefault(emptySet())` case. None of the six `onCodes` callers sits inside a
  `runCatching` or a broad `catch`; I grepped each file.

### 3. Second source of truth: holds, with a bypass (L3)

- `modulesSatisfying(` is called only in the catalogue and in `EntitlementAreas.kt`. `git grep` shows no call in
  `EntitlementGate`, `EffectiveAccess` or any other main source.
- The report's planted copy failed the test as it should.
- The test fake `testsupport/OrgOnCodes.kt` calls it, but that file is test code and outside the scan by design.

### 4. Owner-only start-up: holds

- `module != catalogArea.owner` is refused (`NeoErpSecurityStartupCheck.kt:212-213`).
- `AreaEndpointAllowListArchitectureTest.allowed` is unchanged and empty (`:29`). The file is not in the diff.
- An `OWNER_ONLY` area with a manage code is refused at construction (see 1).

### 5. Pins and gates

- **Pins.** The only file in `KNOWN_FILES` that changed is `OnboardingService.kt`. Its pin `14a9bddad` equals
  `git rev-parse a046ddee8:…/OnboardingService.kt`. No other changed file is pinned, and no rule line in
  `risk-check.sh` changed (a one-line diff).
- **`risk-check.sh`.** On the range it prints RISK with 36 paths. The three new globs match:
  - `EntitlementAreas.kt` and `EntitlementResolution.kt`, by `org/domain/model/entitlement/**`;
  - `OrgFactsService.kt`, by `org/application/service/facts/**`;
  - `OrgModuleAccessClient.kt`, by its exact path.
- **`risk-check-test.sh`.** Run at `a046ddee8` on a clean checkout: **all 171 cases passed, 0 FAIL** (rc 0). The
  checkout was still clean afterwards.
- **Outage-scan floor recount.** I ran `git grep -l` with the five CALLS strings over `user-service/src/main` at
  `a046ddee8`. It finds **13 files**, the same 13 the report lists. `.onCodes(` alone hits 6 files. The floor of 12
  is honest and was not lowered.

## Findings

### LOW

**L1. The start-up check does not tie an area endpoint's permission codes to the area's `codes` list.**
- **Where:** `NeoErpSecurityStartupCheck.kt:201-221` and `AreaEndpointAllowListArchitectureTest.kt:29`.
- **Scenario.** INV-1 (or a later slice) adds `@ServiceEndpoint(anyOf = [INVENTORY.STOCK.ADJUST], area = "ITEMS")`, or
  an `…ITEM.APPROVE_PRICE` code. Start-up accepts it, and the area gate opens it for a Finance-only company. Today the
  only stop is a human reading the allow-list diff. A person reaching it would still need the code. Granting it is
  refused while INVENTORY is off, but a role kept from before a downgrade still holds it.
- **Fix:** now that the catalogue holds `codes`, make start-up refuse an area endpoint whose `anyOf` (or `allOf`) names
  a code outside `catalogArea.codes`. Add one test in `AreaStartupCheckTest`, with INV-1 at the latest.

**L2. The code rule is a deny-list, while the ADR states an allow-list.**
- **Where:** `CatalogModel.kt:164-173`.
- **Scenario.** `NEVER_IN_AN_AREA` matches only a last segment of exactly `APPROVE`, `CONFIRM` or `REVEAL`. A SHARED
  area could list any of these:
  - `INVENTORY.ITEM.APPROVE_PRICE`;
  - `INVENTORY.STOCK.ADJUST`;
  - `INVENTORY.SETTINGS.UPDATE`;
  - a `…POST` code.

  ADR `:248-255` allows only read, picker-read, create, change, deactivate or import codes of the base record, plus a
  named settings code. Every such edit is a RISK catalogue diff with a pinned list, so this is defence in depth.
- **Fix:** for SHARED, allow only `READ`, `PICK`, `CREATE`, `UPDATE`, `DEACTIVATE` and `IMPORT`, plus an explicit
  per-area exception list tied to the decision line. That list would hold `CATEGORY_ACCOUNTS.UPDATE`, or would record
  it as the J4 exception. Add one refusal test, for example `ITEM.APPROVE_PRICE`.

**L3. The N1 arch test can be bypassed through `CatalogArea.modules`.**
- **Where:** `EntitlementRuleArchitectureTest.kt:36, 74-80` and `CatalogModel.kt:183-185`.
- **Scenario.** A reader recomputes an area with `EntitlementCatalog.area("ITEMS")!!.modules.any { it in on }`, or with
  `EntitlementCatalog::modulesSatisfying`. Neither form matches `\bmodulesSatisfying\s*\(`, so a second source of
  truth comes back silently. `CatalogArea.modules` is public. Its only main reader outside org is the start-up log line
  (`NeoErpSecurityStartupCheck.kt:135`).
- **Fix:** make the matcher also catch `::modulesSatisfying` and `.modules` reads on a `CatalogArea`
  (`area(`…`)`/`areas`) outside the catalogue and `EntitlementAreas.kt`, with the log line allowed by name. Add both
  forms to the matcher self-test.

**L4. The guard tests for this slice's rules are not RISK paths.**
- **Where:** `docs/risk-paths.txt:155-160`.
- **Scenario.** The following files are NORMAL, so a later one-seat change could weaken them:
  - `services/user-service/src/test/.../architecture/OrgModuleOutageArchitectureTest.kt`, the #133 and M1 guard: drop
    `.onCodes(` from CALLS or lower the floor;
  - `.../rbac/AreaCodesDatabaseTest.kt`, the seeds-against-list and company-fit-only check;
  - `.../configuration/OrgModuleAccessClientOutageTest.kt`.

  `risk-check.sh` on this range does not list them. The verdict's M2(b) named the guard for the seat's scope only.
- **Fix:** add the three test paths, or `services/user-service/src/test/kotlin/com/neovatus/user/architecture/**`
  plus the two files, under the PRINCIPLES 11 comment.

**L5. The allow-list test's KDoc states the old rule.**
- **Where:** `AreaEndpointAllowListArchitectureTest.kt:8-11`.
- **Scenario.** It still says "Start-up accepts an area on any endpoint of a service whose module is in the area" and
  "passes when ANY of the area's modules is on". INV-1's reviewer reads the wrong rule from the one file that gates the
  first area endpoint.
- **Fix:** reword it to say "only the owner's service" and "on when org's answer says so (any module, company or any
  active branch)".

### INFO

- **I-1. Deploy order.** org-service must go first. With an older org, every user-service caller of `onCodes` answers
  503:
  - role writes;
  - access changes;
  - the preview;
  - membership access;
  - the company permission catalogue;
  - invitation Extras.

  This fails closed as intended. The report's deploy note says so, and it should be in the promotion notes.
- **I-2. The platform catalogue.** `PermissionService.kt:107` `enabled == null` treats every group as "entitled" when
  no company is asked (`PermissionController.kt:73`, with `companyId` optional). It is display only, it is not a write,
  and the Define allows it.
- **I-3. Narrow guard bypasses.** `.onCodes(` with its dot misses `with(port) { onCodes(scope) }`, `port::onCodes`, and
  a `runCatching` around the private helpers (`enabledModules(…)`, `entitledModules(…)`). The helper gap is older than
  this PR, as with `listByCompany`. None exists today.
- **I-4. `AreaCodesDatabaseTest` is skipped without Docker.** It is `@Testcontainers(disabledWithoutDocker = true)`
  (`:36`). The report says Testcontainers ran. A gate run without Docker would skip it silently.
- **I-5. Cost.** The person endpoint (`EntitlementService.kt:73`) now does a full company-with-branches gather on
  every call. That is two override queries plus one resolve per branch. The library caches this for 30 s, and facts
  memoise it per company. This is not a security issue, but it is worth measuring on a company with many branches (the
  Define's own open item).

## Not verified

- No Gradle or Docker run. The test results are the report's.
- Jackson behaviour for a missing non-null `on` in user-service's `EffectiveAreaPayload` is inferred. It is either a
  parse failure, which gives 503, or `false`. Neither path can read as on.
- The App side (INV-1 App, `NeoAreaGateTest`) is out of scope.
