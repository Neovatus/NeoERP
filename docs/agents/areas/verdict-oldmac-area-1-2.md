# Cross-lead verdict (old Mac): AREA-1/AREA-2 Define

**Verdict: GAPS.** There are 2 MEDIUM findings and 7 LOW findings. All of them are fixes to the Define. Nothing needs to go back to Jabran.
Once M1 and M2 are folded in, the old Mac re-checks only those two diffs. The LOWs fold in without a re-check.

**What was read**
- The Define: BE `origin/area/area-1-2` `849eccc8`, `docs/agents/areas/area-1-2-define.md`.
- The code: BE `origin/develop` `7662409f` (#134 merged; #133 `20ff5e4b` included) and App `origin/develop` `40e8525cc`.
- The workspace docs:
  - `docs/drafts/ADR-016-shared-data-areas-v2.md` §2.3 to §2.8, §3 and §6;
  - `docs/agents/adr-016-v2/verdict-oldmac.md` ("Re-check v2.1", N1 to N5);
  - `docs/inbox/leads.md` L-581, L-595 and L-596;
  - `docs/PRINCIPLES.md` 11 and 14;
  - `.review-channel/lead-decisions.md` D-209, D-210 and D-211;
  - `docs/backlog.md:1275-1301`.

**The new Mac's five answers.** Each holds, except where M1 below applies:
1. **One PR.** Holds. Today the library and user-service compute the any-of rule themselves (`EntitlementGate.kt:93`, `EffectiveAccess.kt:130`). The N1 arch item therefore cannot pass before AREA-2.
2. **`COST_CENTRES` later.** Holds. It fits D-211 item 4, which sets no timing, and backlog `:1301` ("its slice decided in the needs ADR or the HR/Payroll plan").
3. **`onCodes` beside `listByCompany`.** Holds. Bootstrap keeps `listByCompany` for its module list (`AppBootstrapService.kt:211-216`), so ITEMS never shows there as a module. M1 applies to the guard.
4. **C2: no read-only area state yet.** Holds. Org has no read-only state (`EntitlementResolution.kt:118-160`), and D-211 (b) and (d) leave read-only to the needs rule.
5. **Deploy order.** Holds. See check 5.

---

## Findings

### MEDIUM

**M1. `onCodes` is not covered by the ORG-FAILCLOSED guard, and the guard goes red without saying why.**
- **The guard's list.** `OrgModuleOutageArchitectureTest.kt:95` scans only `listByCompany(`, `checkLimit(`, `requireActiveScope(` and `requireActiveForEnter(`.
- **The floor breaks.** At develop, 13 main files contain one of those calls. After AREA-2 item 4, `RoleService.kt`, `MembershipAccessService.kt` and `PermissionService.kt` call only `onCodes`, which leaves 10. The floor `callers.size >= 12` (`:23`) then fails.
- **The risk.** A builder could "fix" that by lowering the floor. That would leave a `runCatching { onCodes(…) }` unguarded, the exact fail-open #133 closed.
- **The client tests.** `onCodes` is a new client path with its own `runCatching`. The Define names only two client tests (23, 24). `listByCompany` has one test per failure (`OrgModuleAccessClientOutageTest.kt:55-88`).
- **The null answer.** `effectiveEntitlementsOf` (`OrgModuleAccessClient.kt:345-401`) returns **null** on failure. That is fine for bootstrap but must not be reused for `onCodes`.

Fold into the Define:
- **(a)** Add `onCodes(` to `CALLS` in the AREA-2 red set and add one `theScanCatchesOffenders` case, `runCatching { port.onCodes(scope) }.getOrDefault(emptySet())`. Keep the floor at 12 or above, recounted on the green SHA.
- **(b)** Give `onCodes` its own outage tests, each answering `OrgUnavailableException` and never an empty set:
  - 5xx;
  - unreachable;
  - no machine token;
  - unreadable body;
  - no body;
  - no entitlement set for the company (`entitlements` null, `OrgFactsService.kt:97`);
  - a body without `areas` (already test 23);
  - a catalogue area missing.
- **(c)** State that `onCodes` does not reuse the fail-soft `effectiveEntitlementsOf`.

**M2. Some new or changed security paths are outside `docs/risk-paths.txt`, so the two-seat review does not have to cover them.**

`risk-check.sh --reviews` makes reviews cover only the RISK paths of the range. The Define's scope line (`:4-6`) says "org-service entitlement resolution", which is vague. Three files that carry the rule match no glob in `docs/risk-paths.txt` at develop:
- **The new area resolver**, under org `domain/model/entitlement/`. That folder also holds `EntitlementResolution.kt`, which is itself not RISK today.
- **`OrgFactsService.kt`**, which gets the one-area-pass-per-request rule (`application/service/facts/`).
- **user-service `OrgModuleAccessClient.kt`**, the fail-closed client (`configuration/org/`).

Also outside the list:
- `AppBootstrapService.kt` (`application/service/app/`);
- the guard `OrgModuleOutageArchitectureTest.kt` (a test file).

Already RISK:
- `EntitlementService.kt` (`:148`, `:314`);
- `OrgAccessPorts.kt` (`services/*/…/application/port/**`);
- rbac, onboarding and `shared/kernel/security`;
- both shared libraries;
- `architecture-tests/**`.

Fold into the Define:
- **(a)** Add `services/org-service/src/main/kotlin/com/neovatus/org/domain/model/entitlement/**`, `services/org-service/src/main/kotlin/com/neovatus/org/application/service/facts/**` and `services/user-service/src/main/kotlin/com/neovatus/user/configuration/org/**` to `docs/risk-paths.txt` in this PR, with one comment line (PRINCIPLES 11: the area rule's source is RISK wherever it lives).
- **(b)** Name these exact paths, plus `AppBootstrapService.kt` and `OrgModuleOutageArchitectureTest.kt`, in the security seat's scope.

### LOW (fold in; no re-check)

**L1. Tests 23 and 26 test nothing until INV-1.** No ITEMS row is seeded yet (F27). Test 27 plants a row only for test 22's matcher. Plant one fixture each:
- an `ITEMS`-listed code seeded under another `entitlement_module`, for test 23;
- an `INVENTORY.ITEM.CREATE` (`ITEMS`) row on a LOCATION-fit role, for test 26.

Each matcher is then proven on a real row, as test 27 does.

**L2. Bootstrap with an older org.** When org's answer has no `areas`, bootstrap `selectedContextEntitlements` must leave `areas` out (null), never send `[]`. An empty list reads as "every area off". The ADR §2.5 App row says a missing answer means the permissions stand in. Add the second case to test 25.

**L3. ADR text left over.** The accepted §6 step-4 bullet still names "none on and a module missing: 503" (BE ADR `:245`), and §2.5 names "or no branch part". After AREA-2 both are moot:
- org builds its modules from the catalogue (`CompanyModuleEntitlement.kt:41-51`), so an area's module is never missing at org;
- the library reads only the area entry.

Align the bullet in the same docs change, in the Define's ADR item (`:289`): "no answer, or the area missing from org's answer: 503". This is editorial, not a change of rule.

**L4. A null set still means "entitled".** `EffectiveAccess.isModuleEntitled(module, entitledModules: Set<String>?)` keeps "null: unknown, so entitled" (`EffectiveAccess.kt:119-131`). Four of the six callers hold `orgModuleAccessPort?` as nullable, so a missing port still yields null, which means "entitled" (`AccessChangeService.kt:1127`, `AccessPreviewService.kt:203`, `MembershipAccessService.kt:223`, `OnboardingService.kt:1236`). ADR §2.5 says there is "no `null → entitled` path for writes". Since AREA-2 rewrites `isModuleEntitled` anyway, make it `(code, on: Set<String>)`, never null, and state it in item 4.

**L5. OWNER_ONLY areas.** ADR §6 "Codes" allows manage codes only in a `SHARED` area. In an `OWNER_ONLY` area, only read and picker-read codes (plus a named settings code from the decision) are allowed. The Define's construction refusals (`:82-84`) do not enforce this. No `OWNER_ONLY` area exists yet. Even so, add one refusal and one test now (`anOwnerOnlyAreaWithAManageCodeIsRefused`), so the first one is checked at the source.

**L6. N5 and the `PAY_COST_SPLIT` link may get lost.** Define §5 carries N5: the owner-prefix map moves into the catalogue with the first FINANCE-owned area. Only the Define says so. Add it to backlog `docs/backlog.md:1301`, the `COST_CENTRES` row, in the workspace; the lead does this. Separately, §5's "`PAY_COST_SPLIT` is `released = false` in the meantime" is true only after the old Mac's change merges. Word it as "once the old Mac's change merges".

**L7. For the leads, not the builder.** ADR §2.8's Docs row wants the RULES §3 line "on when any of its modules is on, for the company or at any of its branches". `docs/domain/RULES.md` has no area wording yet (`grep -i area`: none in §3). The lead adds it when AREA-2 merges.

---

## The eight checks

**1. ADR §6 and §2.8 coverage for AREA-1/2, with a test named for each.**

Covered:
- owner, `SHARED` and decision: tests A1 2-4;
- required statements: A1 1;
- areas built from statements, never listed twice: A1 5, 9;
- owner prefix: A1 11, 13;
- no approve, confirm or reveal codes: A1 12, 14;
- the exact codes: A1 16, which match J4 at `inventory.md:329-333` and ADR §3;
- seeds against the list: A1 22-27;
- manage codes only on company-fit roles: A1 26 (see L1);
- start-up only in the owner's service: A1 19-21;
- company or any branch: A2 1-2;
- a branch "off" never turns an area off: A2 3;
- one answer per company: A2 10, 13;
- `areas[]` in the effective answer, facts and bootstrap: A2 11, 12, 14, 25;
- the library reads org's answer and fails closed: A2 15-20;
- user-service reads org's answer: A2 21-24;
- only the catalogue and org compute an area: A2 27, 28 plus a planted copy.

Gaps: M1 and L2-L5.

**The five L-581 LOWs:**
- N1: A2 27, 28 plus the planted copy;
- N2: A2 4, 5 and item 1;
- N3: `permission-actions.md` diff (Define `:90-93`);
- N4: the same paragraph;
- N5: §5 (see L6).

All five are covered.

**2. Fail-closed.** The client part holds: `onCodes` throws the typed `OrgUnavailableException` on any failure, a body without `areas`, or a missing catalogue area (Define `:122-125`). The guard does not cover it (**M1**).

The library side holds. A missing area means 503, never on or off (`:118`). An older org answer cached for 30 s, or up to 5 min stale on reads, has no `areas`, so it also gets 503. `HttpEntitlementClient` ignores unknown fields (`HttpEntitlementClient.kt:222-224`).

**3. The org computation.** It is built on data org already loads:
- `resolveForCompanyWithBranches` (`EntitlementService.kt:85-133`): one company gather, overrides by company in two queries, one `EntitlementResolver.resolve` per branch;
- `active` at `:101`;
- a non-ACTIVE branch or company resolves every module off (`EntitlementResolution.kt:270-276`);
- an "on" override counts only if the module is implemented (`:294-300`).

A RULES §8 arrangement 2 addendum is a branch module override with an amendment reference (`EntitlementService.kt:116-118`; source `ADDENDUM`, `EntitlementDtos.kt:28`). Such an addendum therefore turns the area on for the whole company. That is right: ADR §2.4 names this case, and D-211 item 1 accepted "for the company or at any branch". A §8 arrangement 3 franchise is its own company, so an area never crosses companies (ADR §2.6).

**4. The App contract.** It is additive:
- the library (`HttpEntitlementClient.kt:222-224`) and user-service (default `RestClient` Jackson) ignore unknown fields;
- the App's bootstrap reader (`AuthServiceImpl.kt:31`) and entitlements reader (`EntitlementServiceImpl.kt:19`) use `ignoreUnknownKeys = true` at App `40e8525cc`.

This settles the Define's first "Not verified" item for today's App. The App part is a following slice (INV-1 App, `NeoAreaGateTest`), stated at Define `:15-16` and `:287-288`. See L2 for the older-org case.

**5. The deploy order.**
- **Org first is safe:** older readers ignore `areas` (check 4).
- **New readers with an older org fail closed:**
  - the library answers 503 on area endpoints, and none exist before INV-1 (F26);
  - `onCodes` answers 503, so user-service role and access writes, the preview, membership access, the permission catalogue and invitation extras refuse while org is older. The Define says so at `:346-348`.
- **Bootstrap still signs in,** because `effectiveEntitlementsOf` is fail-soft.

**6. The overlap with the old Mac's catalogue change.** There is no conflict of meaning, only a merge:
- `released` is a `CatalogFeature` field (`CatalogModel.kt:69`). `PAY_COST_SPLIT` and `PERSONNEL_COST_BUDGET` are Payroll features (`EntitlementCatalog.kt:167`, `:171`);
- areas are module statements, and an area endpoint names no feature (start-up refuses one);
- line ranges differ: `:22-33` and `:224-260` against `:167` and `:171`;
- the Define's merge note covers the `ModuleFeatureCatalogTest.kt` `KNOWN_FILES` re-pin.

**7. Risk class and seats.** RISK with two seats is right. It touches `shared/neoerp-security/**`, `shared/entitlement-catalog/**`, rbac, `EntitlementService.kt` and `architecture-tests/**`, and it changes permissions and module access. The scope misses three rule-bearing files (**M2**).

**8. Jabran decisions.**
- **D-209:** approval-limit codes stay out; construction refuses `APPROVE`.
- **D-210 item 3:** Accounts reads items with Finance alone; FINANCE is in ITEMS.
- **D-211:**
  - item 1: matches;
  - item 4: `COST_CENTRES` deferral, consistent with backlog `:1301`;
  - (b) and (d): C2;
  - J-1 needs: not in this slice, as stated.
- **Inventory J1-J5:** the J4 nine codes match, and location roles hold only `ITEM.READ`.

No contradiction.

## RE-ASK

None.

## Not verified

- No Gradle or Docker run; red/green and the guard floor recount are left to the builder.
- I inferred from Spring's defaults that user-service's `RestClient` ignores unknown JSON fields. I did not run it.
- The cost of one company-with-branches pass on every effective and facts read for a company with many branches (the Define's own item).
- That inventory-service still starts once the owner rule is in (Define runs it whole).
- Fable `fable-dependency-principle.md` §2.7 and §3.5: not re-read.
- `docs/process/workflow.md`: only the RISK rule (`:20`) re-read.

---

## Re-check (Define `1a9ff33f`, 2026-12-18)

I re-checked only the sections listed in the Define's "Changes after verdict" table, plus workspace backlog commit `b12d752f`.

| Finding | Status | Evidence |
|---|---|---|
| M1 guard | **Closed** | §2 AREA-2 item 4: `onCodes(` is added to `CALLS` (`OrgModuleOutageArchitectureTest.kt:95`), with the planted `runCatching { port.onCodes(scope) }.getOrDefault(emptySet())` (test 29). A planted caller proves test 30. **The floor is honest:** with `onCodes(` scanned, RoleService, MembershipAccessService and PermissionService are still found, so the count stays 13 against the floor of 12. The report must record the recount, and the floor is never lowered. **Typed 503:** tests 23a-23i cover each failure, including no entitlement set (`OrgFactsService.kt:97`), no `areas`, a missing catalogue area, and never an empty set. **Separate path:** item 4 says `onCodes` has its own request and does not reuse the fail-soft `effectiveEntitlementsOf`. |
| M2 risk paths | **Closed** | §0: the first build commit adds `org/domain/model/entitlement/**`, `org/application/service/facts/**` and `user/configuration/org/OrgModuleAccessClient.kt` to `docs/risk-paths.txt`, under a PRINCIPLES 11 comment. The security seat's scope names those three files, plus `AppBootstrapService.kt` and `OrgModuleOutageArchitectureTest.kt`. The file glob is narrower than the folder; it is the only file in `configuration/org/` at develop, so this is acceptable. |
| L1 | Closed | Tests 27a and 27b plant real rows for the matchers of tests 23 and 26. |
| L2 | Closed | Item 2 and test 25b: `areas` is null and omitted, never `[]`. |
| L3 | Closed | §4 docs: the ADR `:245` bullet is reworded as editorial, with no change of rule. |
| L4 | Closed | **Null now refuses:** `isModuleEntitled(code: String?, on: Set<String>)` takes a non-null set. Test 22a: an empty set is not entitled. **Missing port:** a missing port throws `OrgUnavailableException` (test 22b). The five nullable ports are confirmed at develop (`AccessChangeService.kt:113`, `AccessPreviewService.kt:46`, `MembershipAccessService.kt:72`, `PermissionService.kt:33`, `OnboardingService.kt:128`). **Platform catalogue:** `PermissionService`'s platform catalogue (no company asked) gets an explicit "no company" branch. **Scope:** the change is bounded to the six callers and their fixtures. |
| L5 | Closed | AREA-1 item 1 refuses an `OWNER_ONLY` area with a manage code; test 15a. The named settings-code exception is deferred to the first area that needs one. |
| L6 | Closed | §5 is reworded to "once the old Mac's change merges". The backlog row `docs/backlog.md` (LOW-6, `b12d752f`) carries N5 and the `PAY_COST_SPLIT` link with the `COST_CENTRES` slice. |
| L7 | Closed (leads) | The backlog row (LOW-7, `b12d752f`) has the new Mac add the RULES §3 area line when AREA merges. |

**RE-ASK:** none.

**Not verified:** no Gradle or Docker run. The floor recount (13) is a count of develop files plus the planned moves; the builder confirms it on the green SHA.

### Final verdict: READY
