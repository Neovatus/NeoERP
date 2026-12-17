# PR #127 (INV-0d, Inventory catalogue rows "Coming later"): security and rights seat

**Verdict: MERGE.** No HIGH, MEDIUM or LOW finding in this PR. Three INFO notes are for the lead and later slices.

Reviewed: `git diff origin/develop...origin/inv/inv-0d-catalogue`. The branch tip is `f36d91366` and holds 3 commits (red `c3cdf6967`, green `0a54356c3`, report `f36d91366`). The merge base is `f9156b346`; `origin/develop` is now at `70066d4f3` (PR #126 merged since). `git merge-tree` shows the PR merges cleanly. I also read Define `docs/agents/inventory/inv-0-define.md` §3.4, `docs/agents/inventory/inv-0d-report.md`, and the go-live gate INV-G1 (`docs/operations/hosting-and-go-live-requirements.md:190`). This was a read-only review: no Gradle, no commit. I ran the shell gate `scripts/risk-check.sh` and checked the pins statically. All paths are on the branch unless marked otherwise.

## What holds (checked, no finding)

### Nothing of INVENTORY becomes effective or sellable

- **Every INVENTORY feature is `released = false`.**
  - The `inv()` helper now takes `released` as a required parameter with no default (`EntitlementCatalog.kt:181-182`), so every row states it. All eight rows pass `false` (`:183-195`).
  - `f()` keeps its default `released = true` (`:56`), but INVENTORY rows no longer rely on it.
  - The module stays `implemented = false` (`EntitlementCatalog.kt:30`), unchanged.
- **The resolver turns an unreleased feature off on four separate lines:**
  - `configuredOn` (`EntitlementResolution.kt:379`);
  - `override` set to INHERIT (`:392`);
  - `on = d.on && feature.released` (`:416`);
  - `offCause` NOT_AVAILABLE (`:448`).
- **Stored rows cannot turn it on.** `EntitlementResolverTest.everyInventoryFeatureResolvesOffAsComingLaterWhateverIsStored` (`:670`) is a fail-closed test. It puts INVENTORY in the agreement, switches it on, and stores every company row and branch override as on. All eight features still resolve `effective=false`.
- **Agreements are unchanged.**
  - `AgreementService.kt:816-829` refuses any module that `isSellable` rejects. `isSellable` requires `COMMERCIAL && implemented` (`CompanyModuleEntitlement.kt:116-117`).
  - All three new rows are `INCLUDED`, not `ADD_ON`, so they can never appear as an agreement feature line.
- **Switch writes stay refused.**
  - `checkFeatureWrite` runs `requireImplemented` first and answers `MODULE_NOT_IMPLEMENTED` (`EntitlementService.kt:429`, `:520-525`).
  - After INV-1, `requireReleased` answers `FEATURE_NOT_RELEASED` for staff too (`:528-531`, `:537`, `:566`).
- **The effective reads match.** The member read and the machine facts read (`OrgFactsService.kt:73-97`, `:228-229`) both take the same `ResolvedEntitlements`. `EffectiveEntitlementsWebTest.kt:228` pins the member read: eight rows, each `on=false offCause=NOT_AVAILABLE`.
- **Bootstrap and gateway are untouched.**
  - user-service `ModuleCodes.kt:41` lists implemented commercial modules only, so INVENTORY is not in it.
  - No gateway, `neoerp-security` or service code changed. New catalogue codes widen only the set of names an endpoint may declare (`Endpoints.kt` startup check). They grant nothing.

### The unreleased module stays out of agreements (INV-G1)

Agreements still refuse INVENTORY, because the module is not implemented. INV-G1 is still Open and still targets "before INV-1 merges". This PR does nothing that INV-G1 forbids. It sets up the part INV-G1 depends on: every unbuilt feature is `released = false` before INV-1 flips the module.

### No permission and no approval kind

- The diff has no migration, no user-service file, and no `iam.permissions`, `iam.approval_kinds` or role-default change.
- The four G9 kinds and their decide codes appear only in docs (`docs/api/inventory.md:511-514`). The "Registered by" column there says INV-3/5/6, which keeps standard-roles rule 2.
- `git grep` finds no `INVENTORY.APPROVAL_LIMITS` anywhere in the BE repo except the report's account of the rename.

### Uniqueness pin and gates are not weakened

- **The uniqueness test is untouched.** `ModuleFeatureCatalogTest.codesUniquePerModule` (`:72-79`) still refuses any bare feature code under two modules.
  - The rename to `STOCK_APPROVAL_LIMITS` is what keeps it green: `FINANCE.APPROVAL_LIMITS` exists at `EntitlementCatalog.kt:113`.
  - `GROUP_CATALOGUE` and `INTERCOMPANY_TRANSFERS` are distinct from FINANCE's `INTERCOMPANY`.
- **The catalogue tests are tighter, not looser.**
  - `matchesApprovedCatalog` moves from 108 to 111 features (23 old + 88 new).
  - `unreleasedFeaturesAreExactlyTheComingLaterList` (`:219`) gains all eight INVENTORY codes as an exact set.
  - New exact-row tests at `:243`, `:249` and `:272` fix scope, default, kind, released, region, statutory and countries.
- **The `risk-check.sh` diff is one line**, the re-pin at `:448`: `0dd7a80b` becomes `cb0be421`.
  - `cb0be4218b6c…` equals `git rev-parse origin/inv/inv-0d-catalogue:…/ModuleFeatureCatalogTest.kt`.
  - The kind stays `data`.
  - develop has not changed that file since the merge base, so the pin stays right after merge.
- **The gate classifies the PR as RISK.** `bash scripts/risk-check.sh f9156b346..HEAD` names the three expected paths: `scripts/risk-check*.sh`, `shared/entitlement-catalog/**` and the org `configuration/security/**` test.

### The 2 risk-check-test reds were already there

- **`scope_fix1_known_files_edges_belong_to_readers`, stale pin.**
  - Its check compares each pinned blob with `HEAD:<path>`. I re-ran that check statically on both refs.
  - On `origin/develop` it flags `OnboardingService.kt`: pinned `83d62b1e`, actual `a0a33f5d` since `e72c60602`. That blob is the same at the merge base and at the PR tip.
  - On the PR tip `OnboardingService.kt` is the only stale pin. The re-pinned `ModuleFeatureCatalogTest.kt` passes.
- **`scope_reads_the_real_graph`, unreadable graph.**
  - `RISK_REPO=$PWD bash scripts/risk-check.sh --scope HEAD..HEAD` gives `FULL` and `graph=none`, with "architecture-tests/build.gradle.kts near line 52: a project reference that is not a project() literal".
  - That file was last changed by `c29f572db` on develop, and the PR touches no Gradle file. The cause is `rootProject.subprojects.filter`, at develop `architecture-tests/build.gradle.kts:51-52`.
- **The PR adds no red.**

## Findings

None at HIGH, MEDIUM or LOW.

### INFO-1: develop now has 3 stale `KNOWN_FILES` pins, not 1 (not this PR)

- **Where:** `scripts/risk-check.sh` KNOWN_FILES on `origin/develop` `70066d4f3`.
- **What:** PR #126 (PERSON-ID-ALL) changed two pinned files and did not re-pin them:
  - `services/user-service/src/main/kotlin/com/neovatus/user/application/service/rbac/grant/AccessGrantRequestService.kt`;
  - `services/payroll-service/src/test/kotlin/com/neovatus/payroll/delivery/PayrollWorkflowCandidatesRereadTest.kt`.
- **Scenario:** after #127 merges, `risk-check-test.sh` still fails `scope_fix1…`, now for 3 files. Anyone who assumes "the known 2 reds" may miss a new stale pin that hides a changed reader edge.
- **Fix:** the lead opens one gate-fix slice outside INV-0d. It re-pins the 3 files after reading each diff for new read edges, and makes `architecture-tests/build.gradle.kts:51-52` readable to the graph parser (or teaches the parser this form).

### INFO-2: the old name `INVENTORY.APPROVAL_LIMITS` may still be used outside BE

- **What:** the BE repo is clean of the old name. The report says workspace D-209 text and the Sales docs "stay with the lead".
- **Scenario:** a later INV-3 migration copies `feature_code = 'INVENTORY.APPROVAL_LIMITS'` from a workspace doc. That code does not exist in the catalogue. Whether the kind would then fail closed or fail open depends on how the approval-kinds check treats an unknown feature code, and nobody has checked that here.
- **Fix:** the lead greps the workspace and App for `INVENTORY.APPROVAL_LIMITS` and renames it. INV-3's brief should require D-209 check 2 (kind ↔ `ApprovalKindRules`) and a test that every `iam.approval_kinds.feature_code` resolves to a catalogue row.

### INFO-3: INV-3 must add the new code to `PrivilegeClasses`

- **Where:** `shared/step-up/src/main/kotlin/com/neovatus/stepup/PrivilegeClasses.kt:24`.
- **What:** that line lists `FINANCE.APPROVAL_LIMITS` in `P3_CODES`; `INVENTORY.STOCK_APPROVAL_LIMITS` is not there.
- **Impact today:** none. The feature cannot be switched (unimplemented module, then unreleased).
- **Fix:** INV-3, when it releases the feature and adds `INVENTORY.APPROVAL_LIMIT.*` codes, gives them P3 as Accounts and Payroll have. Add a line to INV-3's brief.

## Not verified

- I ran no Gradle. Test results are the builder's (`inv-0d-report.md`).
- `risk-check-test.sh` was not run as a whole. I re-did its two failing checks by hand on both refs, as above.
- I did not check the App. The display name "Approval limits" is shared with FINANCE, and it is unique only together with its module.
