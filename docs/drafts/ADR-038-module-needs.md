# ADR-038: What modules and add-ons need (system-wide)

**Status: Accepted (D-212, Jabran 2026-12-18).** Cross-lead READY by the old Mac (L-612, re-check in
`docs/agents/adr-038/verdict-oldmac.md`). Jabran accepted all three §3.3/§7.2 recommendations: **J-1 no** (Inventory
works alone; only valuation, P6, needs FINANCE), **J-4 yes** (read-only for 90 days after a module ends, then a full
export is handed over and the module goes off; the 90 days are checked per country against bookkeeping law before the
build that adds it), **J-5 A** (a Super Admin override is refused while the dependent module carries a released statutory
duty that is on; with BE #138 that is Pakistan only today). Written 2026-12-18 by the system architect seat; first draft
`8cc68810`. Settles D-211 lead items (b), (c) and (d).

### Changes after verdict

| Finding | What changed | Where |
|---|---|---|
| M1 duties forced on; C-3 is new behaviour | Legal-duty row split in two; C-3 marked open; J-5 rewritten with cost, three options and a recommendation | §1.6, §3.3 J-5, §6.2 C-3, §7 |
| M2 read-only-safe list could let money or filings out | Never-safe sentence; list test with a security-seat review; listing changes only the state check | §2.1, §2.2, §1.10 tests |
| M3 the gate's `read` means fresh or stale | Separate READ/WRITE operation class; every call site listed with its class; arch guard | §1.1, §1.10, §2.2 |
| M4 jobs, relays, held events, writes going out | Three job classes; "held" defined; new "Outbound writes" row; tests | §2.1, §2.4, §1.10 tests |
| M5 read-only area not carried fail-closed | Area carried as `on: false` plus `state`; NEEDS-1 builds it | §1.8, §2.2, §2.4, §4 |
| M6 data protection | J-4 names both sides and a bounded window; Art. 28(3)(g) and 5(1)(e) verified at EUR-Lex (re-check N2); access and erasure while HR is off; L-5 as a named list with owners | §2.1, §2.3, §3.3, §6.1, §6.3 L-5 |
| L1 `released = false` claimed twice | One owner: the old Mac's (5) slice, widened to the HR and Payroll list, before NEEDS-1; NEEDS-1 only pins the result | §1.9, §4, §6.3 L-7 |
| L2 J-2, J-3 are deferrals | Moved to the leads' "decided at its Define" row | §3.3 |
| L3 P5 source is Proposed | Header and P5 worded accordingly | §3.2 |
| L4 P3/P4 company level; posting not built | Company-level reading; "contracted, not built"; P2 Define mapping | §1.6, §3.2, §6.3 L-8 |
| L5 graph edges | Edges defined; P3 with P4 pinned as no circle | §1.5, §1.10 tests |
| L6 inter-company rows missing | `SALES.INTERCOMPANY_SALES` and Purchase PO24 added beside P7 | §3.2 |
| L7 `onCodes` wording; outage | Grant rule stated; 503 `ORG_UNAVAILABLE` on unknown state; own-data read codes at Define | §1.10, §2.2 |
| L8 risk-paths | Additions named | §4 |
| L9 reason gate order in agreements | Agreement-side checks go before `validate` | §1.6 |
| L10 Payroll part owner | Old Mac reviews the payroll diff; NEEDS-1 after #135 | §4 |
| L11 Trondheim fix | Add the HRMS company row | §1.11, §4 |
| L12 missing-need data | Not shown ("no owner, no values") | §2.1 |

**Number.** ADR-038 is free: `git grep -F ADR-038` over every local and remote branch of the workspace (12 refs), BE (121
refs) and App (77 refs) finds nothing. ADR-037 exists in BE `docs/adr/`; ADR-036 is reserved by the Items work
(BE `docs/agents/inventory/inv-0-define.md:77`). Home: the workspace, as a system ADR (D-211 (d); memory "System ADRs in
workspace").

**Decided inputs (not reopened).**
- `.review-channel/lead-decisions.md` **D-211** (lines 1259-1272): J-1 yes, principle 14, the `COST_CENTRES` area, a
  payroll journal export for outside books on the plan.
- `docs/PRINCIPLES.md` **14** (lines 103-121).
- Fable advice `docs/agents/adr-016-v2/fable-dependency-principle.md` §2 (the rule set, used as the base) and §5.
- `docs/domain/RULES.md` §2 (agreements), §3 (the chain and areas), §4 (soft ceiling), §5 (reason gate), §7 (books
  belong to companies), §8 (franchise arrangements).
- BE `docs/adr/ADR-016-security-model-and-scopes.md`, amendment 2026-12-17 v2 (lines 201-283); areas built in #136.

**Code read** (read only, `git show` / `git grep`): BE `origin/develop` `2751980b9` (the #136 merge); App `origin/develop`
`40e8525cc`. Short names in this page:
- `cat/` = `shared/entitlement-catalog/src/main/kotlin/com/neovatus/entitlement/catalog/`
- `org/` = `services/org-service/src/main/kotlin/com/neovatus/org/`
- `sec/` = `shared/neoerp-security/src/main/kotlin/com/neovatus/security/`
- `acc/` = `services/accounts-service/src/main/kotlin/com/neovatus/accounts/`

Words: an **entry** is a module or a feature. A **dependant** is an entry that needs another. An **add-on** is a feature
of kind `ADD_ON` (`cat/CatalogModel.kt:18`). A **place** is the company, or one branch of it.

---

## 1. Context and decision

### 1.1 Context: what the code does today

- The catalogue has modules (`cat/CatalogModel.kt:29-46`) with a required `areas` statement (`:40-45`) and features with
  `kind`, `scope`, `region`, `statutory`, `countries` and `released` (`:88-125`). There is no `needs`.
- org resolves the four-level chain per place (`org/domain/model/entitlement/EntitlementResolution.kt:252-268`, module
  `:291-337`, features `:339-468`). The only dependency between entries is hand-written: a statutory invoicing duty keeps
  `FINANCE.DOCUMENT_OUTPUT` on (`:243`, second pass `:404-417`; switch refusals
  `org/application/service/entitlement/EntitlementService.kt:563-568`, `:588-602`).
- A feature never outlives its module (`EntitlementResolution.kt:423`, `:432-435`).
- Selling is checked only for "sellable" (`org/application/service/agreement/AgreementService.kt:820-831`, called at
  create `:186`, renew `:238`, add module `:541`, addendum `:659`). Switching is checked for implemented
  (`EntitlementService.kt:534-539`), released (`:542-546`), country and statutory (`:548-603`).
- The security library has two states only: a module that is not on refuses reads and writes alike
  (`sec/web/entitlement/EntitlementGate.kt:48`). For human endpoints, reads and writes are told apart by HTTP method
  (`sec/web/authz/ServiceAuthorization.kt:84`; `sec/web/NeoErpSecurityProperties.kt:193`). Inside the gate, though, `read`
  means **"a bounded-stale answer may serve"** (`EntitlementGate.kt:29-31`), not "this is a read": hr's machine reads for
  payroll pass `read = false` (`services/hr-service/.../payroll/EmployeeFactsReadService.kt:458`,
  `PayrollEmployeeFactsService.kt:111`), and accounts' approval-limits check inside submit paths passes `read = true`
  (`acc/configuration/approvallimits/ApprovalLimitsConfiguration.kt:79`). Read-only therefore cannot key on `read` (§2.2).
- Areas (ADR-016 v2): the one "any of" rule is `EntitlementCatalog.modulesSatisfying` (`cat/EntitlementCatalog.kt:279-282`);
  org computes an area as "any of its modules effective at any place" (`org/domain/model/entitlement/EntitlementAreas.kt:37`).

### 1.2 Decision

Every catalogue entry states what it **needs**. org keeps that true on paper (agreements) and in use (every place), and
works the answer out once. A Super Admin may override a refused removal with a reason; the dependent module then becomes
**read-only** (§2), with one meaning in the whole system. The rules below are Fable §2, tightened against the code.

### 1.3 What may need what

| From → to | Allowed | Note |
|---|---|---|
| module → module | Yes | The main case (J-1's four pairs) |
| feature → its own module | Always; never stated | Built (`EntitlementResolution.kt:432-435`) |
| feature → another module | Yes | e.g. `INVENTORY.INVENTORY_VALUATION` → FINANCE (§3) |
| feature → feature (same or other module) | Yes | e.g. `PAYROLL.PERSONNEL_COST_BUDGET` → `FINANCE.BUDGETS` (decided) |
| module → a feature of another module | Yes, sparingly | Needed because an included feature can be switched off while its module stays on, e.g. SALES → `FINANCE.RECEIVABLES` (§3) |
| anything → CORE, ORG, IAM | No | Platform, always on (`cat/EntitlementCatalog.kt:22-24`) |
| anything → an area | No | An area is derived, never sold (ADR-016 v2 "Agreements") |
| anything → a connector, setting, limit, country, data | No | Configuration, not what was agreed (RULES §2). Country is already `region` / `countries` (`cat/CatalogModel.kt:94-97`) |

A need on a feature means the feature **and** its module. The stored statement names the narrowest entry
(`FINANCE.BUDGETS`, not `FINANCE` + `FINANCE.BUDGETS`); the closure adds the module. The catalogue refuses a statement that
names both a feature and its own module (one way to say it).

### 1.4 "And" only, never "or"

All stated needs are needed together. There is no "any of" in needs: the only "any of" stays in areas
(`cat/EntitlementCatalog.kt:274-282`, "The one any-of rule (PRINCIPLES 11)"). When "either would do" is real, it becomes:
- **data** → an area (Jabran's decision per area);
- **function** → two features, each with its own needs;
- a **nice-to-have** → an `optional` use ("no owner, no values", ADR-016 v2).

Example resolved in this ADR: Sales commissions are paid "by Payroll (employees) or Accounts C (agents)" (sales scope
§2.16, commission row). That is not a need: SALES already needs FINANCE; Payroll is an `optional` use.

### 1.5 No circles, and the other list rules

Checked when the catalogue loads, in the same way the areas are (`cat/CatalogModel.kt:212-246`; `cat/EntitlementCatalog.kt:260-267`).
The catalogue object fails to initialise, so every service fails to start:
- no unknown target; no self-need; no circle (also across features and modules). The graph's edges are the stated
  needs plus "a feature → its own module"; there is **no** edge "a module → its features". So `PAYROLL.PAY_POSTING` →
  `FINANCE.PAYROLL_POSTING` → PAYROLL (P3 with P4) is not a circle, and a test pins that it passes;
- no need on a platform module or an area code;
- **released follows the list:** a released feature may not need an unreleased one; an implemented module may not need an
  unimplemented one; a released feature in an unimplemented module is already never on (`EntitlementResolution.kt:305`, `:454`);
- **countries fit:** an entry may need only something that applies in every country the entry applies in
  (`CatalogFeature.appliesIn`, `cat/CatalogModel.kt:112-117`);
- **level fits:** a need on a module or a `BRANCH` feature is read at the same place; a need on a `COMPANY` feature
  (`cat/CatalogModel.kt:27`) is read at company level; a `COMPANY` feature may not need a `BRANCH` feature;
- **legal duties:** a statutory feature never needs an add-on (a duty is not sold, `cat/CatalogModel.kt:104-106`); what a
  duty needs is **held on**, as document output is today;
- **every commercial module states `needs`** (`Needs.None` or a list), required with no default, like `areas`
  (`cat/CatalogModel.kt:40-45`). Features default to none;
- a snapshot test pins the whole list. A change is a reviewed diff that goes to Jabran (§3 "for Jabran" items).

Needs carry through: A needs B and B needs C means A needs C. One catalogue function works out the closure; refusals name
the nearest missing entry.

### 1.6 Selling, switching on, removing, overriding

Two things are kept true:
- **On paper:** an agreement, or a group agreement plus a company's addendum, never lists a dependant without what it needs.
- **In use:** at every place, nothing is on unless everything it needs is on at that place.

| Act | Result | Where today (the check goes beside it) |
|---|---|---|
| Agreement create, manual renew, add module, addendum, buy an add-on, without what it needs | **Refused** (409). Both in one step is fine. No override | `AgreementService.kt:186`, `:238`, `:541`, `:659`; add-on `:581` onward |
| Switch a dependant on at a place (company module or feature, branch module or feature override, a Super Admin extension outside the agreement, RULES §4) while a need is off there | **Refused** (409). No override | `EntitlementService.kt:207`, `:254`, `:312`, `:386`; request pre-checks `:435-449` |
| An **included** feature whose need is not met (e.g. "Posting to Accounts" in an HR + Payroll company) | **Not a refusal.** It resolves off with cause `NEED_OFF`. The module works | The contracted behaviour (posting is not built yet: `catalog.md:117` "Planned phase 4"): payroll runs end `NOT_APPLICABLE` (BE `docs/api/payroll-v2-p2.md:510`) |
| Switch off or remove something that a **module** or an **add-on that is on** needs (company switch, branch "off", agreement remove module or add-on, manual renewal without it) | **Refused** (409), naming the dependants and, at a branch, the branch. Dependants first, or both in one step | `EntitlementService.kt:199-242`, `:304-372`; `AgreementService.kt:229-238`, `:531-579` |
| The same, where the only dependants are **included** features | **Allowed.** They go off with `NEED_OFF` (tightening of Fable §2.5: an included feature never blocks removal, or FINANCE.`PAYROLL_POSTING` would pin PAYROLL on) | — |
| The same, by a **Neovatus Super Admin with a reason** | **Allowed (J-1).** Reason gate as RULES §5 (`EntitlementService.kt:639-642`), audit action `OVERRIDE_NEEDS`. A dependent module becomes **read-only** at that place; a dependent feature goes off. No new table: the resolver derives read-only from what is stored | — |
| (a) The same, where the dependant is itself a **statutory feature** (FBR digital invoicing or Norwegian e-invoicing → document output, D7) | **Refused for everyone**, as today (`STATUTORY_FEATURE_REQUIRED`, `EntitlementService.kt:560-568`, `:588-602`) | — |
| (b) The same, where the dependant is a **module that carries a legal duty in effect** there (e.g. PAYROLL with `STATUTORY_PK` on) | **Open: Jabran's J-5** (§3.3). This is new behaviour: today no module removal is refused for a duty. Note: the resolver forces every statutory feature on in its country (`EntitlementResolution.kt:388-389`), and all six Payroll duties are released (`cat/EntitlementCatalog.kt:156-163`) | — |
| A company owner (`byCompany`) | Never overrides. The owner may switch a module off at a branch (`EntitlementService.kt:317-326`), so the removal refusal applies to owners | — |
| Suspended or inactive company, inactive branch | Everything at that place is off together (`EntitlementResolution.kt:276-282`); no need is broken | — |
| An agreement or addendum runs out | Nothing switches off by itself; modules stay on as "Outside agreement" (`EntitlementResolution.kt:310`; RULES §4). No need breaks by the calendar. A lapsed addendum stops covering (`AgreementService.kt:78-83`), which changes "on paper" only | — |
| Automatic renewal | Carries the modules unchanged (`AgreementService.kt:346`). **Never refuses** | — |
| Clearing a stored row (back to `inherit`) | Judged like a switch (narrowed 2026-12-18, NEEDS-1.2 sec M-1, lead decision, new-Mac ack L-656): a clear that breaks nothing passes, so old rows can still be tidied; a clear that newly breaks a need gets the same 409s, the same Super Admin override and the same J-5 refusal | — |

All needs refusals run **before the reason gate**: in `EntitlementService` beside the other refusals (`:530`); in
`AgreementService`, where today `validate` runs first (`:184` before `:186`, `:236` before `:238`), the needs checks go
**before** `validate`, so nobody is asked for a reason for a change that cannot happen. A read-only
module cannot be switched on at a new place (its need is off there, so the switch-on refusal applies).

### 1.7 Branches, groups and franchises

- **Per place.** The check runs for the company and for each branch, on that branch's values after its overrides (RULES §3
  level 3). "Sales on, Finance off" at a branch is refused exactly as for the company (J-1).
- **A company change can break a branch.** Switching Finance off at company level while one branch has Sales on by override
  is refused and names that branch. org already resolves every branch from one gather (`EntitlementService.kt:99-148`).
- **A branch that gets a dependant gets its need too.** A branch "on" override of SALES at a branch where FINANCE is off is
  refused; the operator switches FINANCE on there first, or both in one step.
- **Groups and franchises (RULES §8).** A franchise is its own company (RULES §7) and is checked on its own:
  covered by the group → the group's modules count; group agreement plus addendum → the combined list
  (`AgreementService.kt:66-97`, `entitledModules`); own agreement → its own list. A change to a **group agreement** that
  would break a child company's need (for example removing HRMS while a franchise holds PAYROLL by addendum) is refused
  and names the child company.
- **Never across companies.** A need is never met by another company's module (RULES §7; ADR-018 §2 "No sharing of
  parties across companies").
- Code note: the addendum is keyed to a beneficiary **company** (`AgreementService.kt:652-653`, `:666`); RULES §8 says
  "scoped to that branch". The needs check follows the code (the beneficiary company's combined list). §6 L-13.

### 1.8 Needs versus areas

- Same question, two answers. If a module **needs** the owner, it states no area of that owner (Manufacturing needs
  Inventory, so it states no `ITEMS`). If it must work **without** the owner, the data is an area (Jabran's decision).
- A need never names an area; an area never meets a need (§1.3).
- Today's areas are consistent: SALES and PURCHASING state `ITEMS` (`cat/EntitlementCatalog.kt:31-32`) and do **not** need
  INVENTORY (sales scope DL2, `docs/drafts/sales-scope.md:260`; purchase scope GR3, `docs/drafts/purchase-scope.md:240`).
  FINANCE states `ITEMS` (`:27`) and needs nothing.
- `COST_CENTRES` (D-211 J-2): owner FINANCE; HRMS and PAYROLL state it. It is added by the slice that first serves it
  (`cat/EntitlementCatalog.kt:232`; ADR-016 amendment line 283). It is not a need of anything.
- **Read-only in an area.** An area takes the best state of its modules at any place: on, else read-only, else off
  (refines `EntitlementAreas.kt:37`, which reads `effective` only). A read-only area passes area **reads and picks** and
  refuses area **writes** (in a `SHARED` area, create, change, deactivate, import, `cat/CatalogModel.kt:182`). It is
  carried fail-closed exactly as a module is (§2.2): `on: false`, `state: READ_ONLY`. Today `AreaEntitlement` has only
  `on` (`sec/web/entitlement/EffectiveEntitlements.kt:44-48`) and `checkArea` passes on `answer.on`
  (`EntitlementGate.kt:101`), so reporting a read-only area as `on: true` would let an older library allow every
  `SHARED` write. NEEDS-1 builds this part (the AREA-1/2 Define left "areas[] gains state" to this rule).
- An area's owner's own needs never reach a company that only uses the area.
- `needs` sits beside `areas` on `CatalogModule` (`cat/CatalogModel.kt:29-46`): one constructor change.

### 1.9 `released` and `implemented`

- An unimplemented module and an unreleased feature are never on (`EntitlementResolution.kt:305`, `:385`, `:422`), so they
  never meet a need. Selling is refused for an unimplemented **module** (`AgreementService.kt:820-831`), but **not** for
  an unreleased **add-on**: an agreement can still list one (`Agreement.kt:291-306`; BE #138 security LOW-2, L-619).
  NEEDS-1 adds the refusal at agreement time (create, renew, add-on, addendum).
- The gate trusts org's answer alone and never checks `released` (`EntitlementGate.kt:53-66`; #138 security LOW-3), so
  a deploy out of step could let an unbuilt feature pass. NEEDS-1's library work adds a catalogue `released` check in
  the gate that fails closed.
- Release order follows the list (§1.5).
- **D-211 sets `PAY_COST_SPLIT` and `PERSONNEL_COST_BUDGET` to `released = false`; at `2751980b9` both are still released**
  (`cat/EntitlementCatalog.kt:167`, `:171`; default `released = true`, `cat/CatalogModel.kt:98`).
- **One owner for `released = false`:** the old Mac's slice (5), NORMAL, after #135 and before NEEDS-1, widened to the
  whole HR and Payroll list, each feature checked against the code (the rule is Jabran's 2026-11-15 "Coming later",
  `cat/EntitlementCatalog.kt:71`). The `hr()` and `pay()` helpers take no `released` argument today (`:125`, `:149`); (5)
  adds it. FINANCE's candidates go to the new Mac. **NEEDS-1 does not flip any flag; it only pins the result** in its
  snapshot.
- **"Released" should mean built.** A word search (`git grep -w -F <code>` over `services/` and
  `shared/neoerp-security/src/main`, tests and migrations excluded) finds 45 released FINANCE, HRMS and PAYROLL features
  that no service code names. The search is **not good enough to act on**: it also lists built features (e.g. `DOCUMENT_VAULT`).
  The old Mac's hand check (slice (5), BE #138) set 31 HR and Payroll features `released = false`, including `HR_GDPR`
  (no GDPR export or erasure code exists in any service at develop `7298cf7d`), and kept 8 released. NEEDS-1 pins that
  list; FINANCE's unnamed features are checked by hand by the new Mac. §6 L-7.

### 1.10 Where it is enforced

| Layer | What | Where (BE `2751980b9`) |
|---|---|---|
| Catalogue | `needs` on every module (required), on features (default none); `optional` on modules (a plain list, no enforcement beyond the tests); the §1.5 checks at load; the closure function | `cat/CatalogModel.kt:29-46`, `:88-125`; `cat/EntitlementCatalog.kt:260-267` |
| org, agreements | create, manual renew, add or remove a module, add or remove an add-on, addendum, group-agreement change against child companies | `AgreementService.kt:177-186`, `:229-238`, `:531-579`, `:581` on, `:639-659`, beside `:820-831` |
| org, switches | company module and feature, branch module and feature override, request pre-checks; Super Admin override with reason | `EntitlementService.kt:199`, `:245`, `:304`, `:375`, `:435`, `:439` |
| org, the answer | The resolver applies the rule whatever is stored: a module whose need is off at a place resolves **read-only**; a feature whose need is off resolves off with `NEED_OFF`. The moved statutory rule keeps its behaviour | `EntitlementResolution.kt:291-337`, `:339-468`; `OffCause` `:63-75` |
| Security library | The read-only state (§2) for modules and areas; a fail-closed catalogue `released` check in the gate (§1.9); a new explicit **operation class** (READ or WRITE) on `check`, `require` and `checkArea`, separate from `read` (freshness) | `sec/web/entitlement/EntitlementGate.kt:33-118`; `EffectiveEntitlements.kt:31-48` |
| user-service | The grant rule: for a READ_ONLY module or area, only read-class codes may be granted or previewed as usable. `onCodes` (`services/user-service/.../configuration/org/OrgModuleAccessClient.kt:78`) returns module and area codes; its callers use it for what may be granted and for previews (`RoleService.kt:973`, `AccessChangeService.kt:1130`, `AccessPreviewService.kt:208`, `MembershipAccessService.kt:228`, `PermissionService.kt:76`, `OnboardingService.kt:1237`, per the old Mac's verdict), not for run-time permissions; the gate does that | as left |
| Owner endpoints taking a dependant's machine write | Check the dependant's module state as a WRITE (the `MachinePostingService.kt:214`, `:307` pattern) | §2.1 "Outbound writes" |

**Gate call sites in service code and their class** (BE `2751980b9`; human endpoints take the class from the HTTP method,
`ServiceAuthorization.kt:84`, `:122`):

| Call site | Today's `read` | Class |
|---|---|---|
| `acc/configuration/security/AccountsEntitlementConfig.kt:40`, `:45`, `:57` (feature for a write) | false | WRITE |
| `AccountsEntitlementConfig.kt:51` (`requireModuleForMachine`, used by jobs and machine posting) | caller's | caller states it: jobs and posting WRITE; `RoleAccountsReadService` READ |
| `acc/configuration/approvallimits/ApprovalLimitsConfiguration.kt:79` (inside submit paths) | true | WRITE |
| `acc/application/service/posting/MachinePostingService.kt:214`, `:307` | false | WRITE |
| `acc/application/service/recurring/RecurringJournalJob.kt:218` (and the allocation, reversal, spreading jobs) | false | WRITE |
| hr `EmployeeFactsReadService.kt:458`, `PayrollEmployeeFactsService.kt:111` (machine reads for payroll) | false | READ |
| payroll `PayrollHrMachineReads.kt:92`, `PayslipsGate.kt:22`, `EmployeePayController.kt:142`, `PayRunController.kt:181` | true | READ (each confirmed at NEEDS-1 Define) |

An architecture test fails any new call site that does not state its class.
| App | Reads org's answer; never holds a list of needs | §4.2 |
| Start-up and tests | Catalogue load refuses a bad list; tests below | — |

**Tests (names are proposals):**

| Test | Fails when |
|---|---|
| `NeedsDeclarationTest` (catalogue) | a module has no statement; unknown target; self-need or circle; P3 with P4 is wrongly reported as a circle; need on a platform module or area; feature plus its own module named; released or implemented order broken; countries or levels do not fit; a statutory feature needs an add-on; the list differs from the pinned snapshot |
| `NeedsRuleTest` (org) | each row of the §1.6 table, for the company and for a branch; a company change that breaks one branch; group, addendum and own-agreement cases; a group change that breaks a child; automatic renewal never refuses; clearing is never refused |
| `NeedsResolutionTest` (org) | stored rows that break a need do not resolve read-only (module) or `NEED_OFF` (feature); document output behaves exactly as before (existing tests stay green, unchanged) |
| `ReadOnlyModuleGateTest` (library) | a WRITE passes in a read-only module or area; a READ, a pick or a listed read-only-safe POST is refused; a machine WRITE passes; an unknown state is answered with anything but 503 `ORG_UNAVAILABLE`; an area write passes on `state: READ_ONLY` |
| `ReadOnlySafeListTest` (library) | a listed endpoint instructs a payment, reaches an authority or a counterparty (§2.1 "never safe"); listing changes `read`, freshness or the operation kind. Each entry is reviewed by the security seat |
| `GateOperationClassArchitectureTest` | a gate call site in service code does not state READ or WRITE |
| `OutboundWriteTest` (per owner endpoint) | an owner endpoint accepts a machine write from a read-only dependant (posting today; ACC-SAL-API invoices and Purchasing bills when built) |
| `EntitlementRuleArchitectureTest` (exists, extended) | any service other than org's resolver works out needs |
| `DeclaredCrossModuleCallsTest` | a service calls another commercial module with no `needs`, `areas` or `optional` statement behind it. Feasibility open (§6 L-9) |
| App gate test | a screen offers a write in a read-only module, or keeps its own list of needs |

### 1.11 Existing data

- No real agreement can hold SALES, PURCHASING, INVENTORY or MANUFACTURING: they are unimplemented
  (`cat/EntitlementCatalog.kt:30-33`) and not sellable (`AgreementService.kt:820-831`).
- **Demo data breaks a decided need today:** `scripts/seed-demo-tenants.sql` (BE `origin/develop`) gives Trondheim Detalj
  (`d3300000-…-013`) FINANCE and PAYROLL (extension `AMD-DEMO-NO-022`) and no HRMS row. With no row, HRMS resolves off
  (`EntitlementResolution.kt:299`), so PAYROLL runs without HRMS. The other demo companies fit the four pairs (Stavanger:
  group FINANCE + HRMS, PAYROLL by addendum; Bergen branch: PAYROLL on, HRMS on at company).
- Rule: before the refusals go live, one report lists every agreement, addendum, company switch and branch override that
  breaks a need, in every environment. Dev and demo rows are fixed by seed. For Trondheim Detalj the fix is to **add the
  HRMS company row** (the group agreement already covers HRMS), not to drop PAYROLL, so the franchise-payroll demo stays;
  the old Mac, as Payroll owner, agrees. **Nothing is switched off automatically.**
  Until fixed, such a row resolves as an overridden one: read-only, "Needs missing".
- No "kept as it was" path: there is no customer yet (VISION §2). Go-live gate row: no agreement or switch with an
  unexplained broken need.

### 1.12 The words a person sees

Built from the catalogue's display names, never typed per module; en, nb, sv, da (I18N). English, from Fable §2.11:

| Case | Text |
|---|---|
| Sell or switch on without the need | "Sales needs Finance. Add Finance first, or add both together." |
| At a branch | "Sales needs Finance at this branch. Switch Finance on here first." |
| An add-on | "Personnel-cost budget needs Budgets in Finance." |
| Switch off something still needed | "Finance can't be switched off while Sales and Purchasing are on. Switch them off first." |
| Naming a branch | "Finance can't be switched off: Sales is on at Lahore North. Switch it off there first." |
| Extra line, Super Admin only | "You can override with a reason. Sales and Purchasing then become read-only until Finance is back on." |
| A write in a read-only module | "Sales is read-only because Finance is off. Nothing is lost. Ask your administrator." |
| An included feature off for this reason | "Off because Finance isn't used at {companyName}." |
| Module grid badge | "Needs missing: Finance" |
| Before anyone clicks (RULES design rule "Explain consequential choices inline", `RULES.md:296`) | "Needs Finance" beside the control |

Codes (final names at Define): 409 `NEEDS_NOT_MET {entry, missing[], branchId}`; 409 `NEEDED_BY_OTHERS {entry, neededBy[],
branchId, companyId}`; 403 `MODULE_READ_ONLY {moduleCode, missing[], branchId}`; off-cause `NEED_OFF`; module state
`READ_ONLY`. One name for the module: the catalogue says "Finance" (`cat/EntitlementCatalog.kt:27`), built payroll copy says
"Accounts" (`payroll-v2-p2.md:510`); §6 L-6.

---

## 2. Read-only: one meaning, system-wide (D-211 (b))

### 2.1 Definition

A module is **read-only** at a place when it is configured on there but cannot work. While read-only:

| | Rule |
|---|---|
| **Allowed** | Open, search, list, report, print and **export** everything the module holds, for the people who hold the read codes. Exports and reports that use POST are allowed when the endpoint is on a reviewed **read-only-safe** list (they are POST today: `acc/delivery/http/export/ExportJobController.kt:67`, `acc/delivery/http/budget/BudgetReportController.kt:65`). The pattern exists: `isReadOnlyWriteExempt` (`sec/web/filter/UserLifecycleFilter.kt:100`) |
| **Refused** | Create, change, approve, confirm, post, reverse, submit to an authority, send, import, delete. 403 `MODULE_READ_ONLY`. **Never read-only-safe, whatever the HTTP method:** output that instructs a payment, reaches an authority or is sent to a counterparty: bank and payment files (`PAYROLL.PAY_BANK_FILES` "Bank files, mark as paid", `catalog.md:116`; `FINANCE.PAYMENT_FILES`), e-invoice sending, statutory submissions (A-melding, FBR), mark as paid |
| **Missing-need data** | Data a read-only module reads live from its missing need is not shown ("no owner, no values"). Example: Payroll read-only with HRMS off, where hr's reads for payroll are refused (`PayrollEmployeeFactsService.kt:111`). Payroll's screens are checked at the NEEDS-1 Define |
| **Jobs** | Three classes. **(a) Business jobs pause:** a job that creates, changes or posts the module's records does no work at that place. Jobs that check the module as a WRITE pause by themselves once the gate refuses writes (e.g. `acc/application/service/recurring/RecurringJournalJob.kt:218`). **(b) Relays and housekeeping keep running:** relays of facts already committed (audit, workflow, link and notice outboxes: payroll `PayrollOutboxDispatchers.kt:119`, `:203`; hr `HrOutboxDispatchers.kt:102`) and housekeeping (idempotency cleanup `PayrollCommon.kt:275`, the step-up sweep). Audit is a security control: the trail of the module's own reads, exports and of the override itself must keep flowing. **(c) Retention purges and erasure** (e.g. hr `DocumentPurgeJob.kt:35`) follow L-5's list (§6.3) |
| **Inbound writes** | No other service writes into it. Machine writes through the gate are refused. Events from owners about the module's own records (for example an invoice status from Accounts, org facts into payroll) are **held**: stored in the module's inbox, acked to the feed, not processed, and **never purged while held**; processed in order when the module is on again. Builders must not pause the poll (payroll's org feed is leased across companies, `PayrollOrgEvents.kt:72-80`) and retention keeps deleting only DONE rows (`:243-259`) |
| **Outbound writes** | A read-only module writes into no owner. Every owner endpoint that takes a machine write for a dependant checks the dependant's module state as a WRITE, the `MachinePostingService.kt:214`, `:307` pattern (a reversal already checks FINANCE and the source module, `accounts-a1.md:1594`). This binds the next owner endpoints too: ACC-SAL-API invoices from Sales and bills from Purchasing. Tested by `OutboundWriteTest` (§1.10) and on the per-module checklist (§2.4) |
| **Data** | Nothing is deleted, archived or changed, **except a legal duty on L-5's list** (§6.3). Industry anchor: Business Central keeps an uninstalled app's data unless the admin asks to delete it (§5) |
| **Ends** | The moment the need is on again at that place. No step is needed |
| **New places** | A read-only module cannot be switched on at a new place |
| **Areas** | §1.8: a read-only module gives area reads and picks, never area writes |

### 2.2 How it is carried (fail closed)

- org's effective answer gains a `state` for each module **and each area**: `ON`, `READ_ONLY` or `OFF`. For a read-only
  module or area **`on` stays `false`** and `offCause` is `NEEDS_MISSING`, with `missing[]`. An older library or App that
  reads only `on` refuses reads too: safe. A new library allows READ operations when `state = READ_ONLY`
  (`sec/web/entitlement/EffectiveEntitlements.kt:31-48` gains the field on `ModuleEntitlement` and `AreaEntitlement`;
  `EntitlementGate.kt:48` and `checkArea` `:101` read it).
- **The operation class, not `read`, decides.** NEEDS-1 adds an explicit READ or WRITE class to the gate's `check`,
  `require` and `checkArea`, separate from `read`, which keeps meaning "a bounded-stale answer may serve"
  (`EntitlementGate.kt:29-31`). Human endpoints take the class from the HTTP method, as `ServiceAuthorization.kt:84` does
  today. Every service call site states its class (§1.10 table), guarded by an architecture test.
- **A read-only-safe POST changes only the module-state check.** It stays a POST for everything else: its `read` value,
  its freshness and its operation kind (`TenantOperationKind.MUTATION`, `ServiceAuthorization.kt:140`) are unchanged;
  export jobs still insert their own rows (`ExportJobController.kt:66-68`, a `@CriticalAction`).
- Features of a read-only module answer as they would if the module were on, so a READ gated on a feature still works;
  the module state refuses WRITEs.
- **Org outage and unknown values.** No answer from org: 503 `ORG_UNAVAILABLE`, as today (`EntitlementGate.kt:42`). An
  unknown `state` value: 503 `ORG_UNAVAILABLE` in the library, never widened; in user-service's `onCodes`, an unknown
  `state` throws `OrgUnavailableException` (503, the #133 guard). An older org that sends no `state`: today's `on` decides.
- **Grant rule (user-service).** For a READ_ONLY module or area only read-class codes may be granted or previewed as
  usable: the area allow-list (`READ`, `PICK`, `cat/CatalogModel.kt:175`) plus the reviewed report, export and own-data
  read codes. The READ/PICK list misses own-data reads (for example ESS payslips); the HR and Payroll read codes are
  listed at the NEEDS-1 Define.

### 2.3 When a module simply ends

Today an ended module (removed from the agreement and switched off, or switched off) is **off**: no reads at all
(`EntitlementGate.kt:48`). RULES §4 "remembers" is about the extension signal, not data; the data is kept (rows are never
deleted on switch-off). This ADR gives read-only **one meaning**, so if Jabran decides an ended module keeps read access,
it is the same state, stored as a company or branch value `READ_ONLY` beside on and off.

Two sides pull against each other (§3.3 J-4):
- **Keep:** the customer's own bookkeeping and payroll records must stay reachable for years under bookkeeping law (not
  verified per country); "nothing is lost".
- **Let go:** HR and Payroll hold personal data. Storage limitation and the processor's duty to delete or return
  personal data at the end of the service argue against open-ended access. **Verified 2026-12-18** at the official
  EUR-Lex text (`eur-lex.europa.eu/eli/reg/2016/679/oj/eng`): Art. 5(1)(e) keeps personal data identifiable "for no
  longer than is necessary"; Art. 28(3)(g) has the processor, at the controller's choice, delete or return all personal
  data after the end of the services, unless Union or Member State law requires storage. Every member who still holds read codes
  would keep reading.

So the **J-4 recommendation** is read access after the end with a **fixed end date**, then a full export handed over
and the module off; what then happens to personal data follows the processor terms (delete or return, Art. 28(3)(g)).
Q2 still offers Jabran the other options.

### 2.4 Built in NEEDS-1, and later

| Part | When |
|---|---|
| The state in org's answer for modules **and areas** (resolver and `EntitlementAreas.kt:37`), the library gate with the operation class and `checkArea`, the read-only-safe list (first entries: the export and report POSTs of the dependant modules that exist, none of the never-safe kind), user-service's grant rule; `ReadOnlyModuleGateTest` cases for an area | NEEDS-1 |
| Business jobs that go through the gate (accounts jobs) | NEEDS-1, by the gate |
| Payroll's jobs and inbox: classify each `@Scheduled` (3 files) into (a), (b), (c); "held" for the org feed | NEEDS-1, after #135 (which changes payroll's outbox); the old Mac reviews the payroll diff as Payroll owner |
| hr's jobs (5 `@Scheduled` files) and every later dependant's jobs, inboxes and owner endpoints (outbound writes) | Per module, in its next slice, on a checklist: job class, held events, outbound WRITE check |
| "Ended module keeps read access" | Only after J-4; small change on top of NEEDS-1 |
| Legal-duty exemptions | L-5's named list (§6.3) |

---

## 3. The full needs list (Fable L-a)

Checked against the catalogue at `2751980b9` and the approved scopes: `docs/drafts/items-inventory-scope.md` (approved
2026-11-21), `docs/drafts/purchase-scope.md` (decided), `docs/drafts/sales-scope.md` (decided 2026-12-17), the approved
feature catalogue `docs/agents/feature-catalog/catalog.md` (Jabran 2026-11-03), BE ADR-018 (accepted, amended D-210),
BE ADR-022 (stage 1 accepted, stage 2 **Proposed**, `ADR-022:6-7`), BE payroll contracts.

### 3.1 Decided

| # | Need | Source |
|---|---|---|
| D1 | SALES → FINANCE | D-211 J-1 |
| D2 | PURCHASING → FINANCE | D-211 J-1 |
| D3 | PAYROLL → HRMS | D-211 J-1 |
| D4 | MANUFACTURING → INVENTORY | D-211 J-1 |
| D5 | `PAYROLL.PERSONNEL_COST_BUDGET` → `FINANCE.BUDGETS` (FINANCE follows) | D-211 J-2 |
| D6 | `PAYROLL.PAY_COST_SPLIT` → nothing outside Payroll (uses the `COST_CENTRES` area) | D-211 J-2 |
| D7 | `FINANCE.FBR_DIGITAL_INVOICING_PK` and `FINANCE.EINVOICE_SEND_NO` → `FINANCE.DOCUMENT_OUTPUT`, held on | Built (FE plan §13; `EntitlementResolution.kt:243`, `:404-417`). Moves into `needs` with no change in behaviour |

### 3.2 Proposed with source (the leads can settle)

Each row follows from an approved design, except where the row says its source is still Proposed (P5) or its Define is
still to come (P7 group). Nothing is sold under an unreleased row.

| # | Need | Source | Effect |
|---|---|---|---|
| P1 | SALES → `FINANCE.RECEIVABLES` | ADR-018 §1: customers and invoices are Accounts B's; customer endpoints are gated by `RECEIVABLES` (`acc/delivery/http/receivables/ReceivablesControllers.kt:59-103`) | Receivables cannot be switched off while Sales is on |
| P2 | PURCHASING → `FINANCE.PAYABLES` | ADR-018 §1: suppliers and bills are Accounts C's; `SupplierController.kt:47` is gated by `PAYABLES` | Same for Payables |
| P3 | `PAYROLL.PAY_POSTING` → `FINANCE.PAYROLL_POSTING` | Approved catalogue `catalog.md:117` ("needs FINANCE"); the contracted posting gate needs both (`accounts-a1.md:1592`; `MachinePostingService.kt:300-311`) | Included: off with `NEED_OFF`, never a refusal. Posting is **contracted, not built** (`catalog.md:117` "Planned phase 4"). Payroll's P2 Define maps `NEED_OFF` to `NOT_APPLICABLE` (`payroll-v2-p2.md:510`, posted when Finance comes on), never to "posting switched off" |
| P4 | `FINANCE.PAYROLL_POSTING` → PAYROLL | Source-module map (`MachinePostingService.kt:42`); `accounts-a1.md:1592` | Included: off when Payroll is off. Never blocks Payroll's removal (§1.6). A COMPANY feature, so read at **company level**, as Accounts reads every payroll posting gate today (`MachinePostingService.kt:300-311`): a company with Payroll on only at a branch cannot post, today or after (§6.3 L-8) |
| P5 | `FINANCE.BUDGET_CONTROL` → `FINANCE.BUDGETS` | Follows from what the feature is (ADR-022 D11, "available = official budget − actuals − open commitments"); ADR-022 stage 2 is still **Proposed** (`ADR-022:6-7`), so it is confirmed at the `BUDGET_CONTROL` Define | Unreleased today (`cat/EntitlementCatalog.kt:110`) |
| P6 | `INVENTORY.INVENTORY_VALUATION` → FINANCE | ADR-018 §1 (stock value, COGS, GRNI journals by the Accounts engine); Inventory scope §8.1 ("Every call checks module FINANCE and INVENTORY") | Unreleased today (`:187`). Inventory without Finance = quantities only (J-1, C-4) |
| P7 | `INVENTORY.INTERCOMPANY_TRANSFERS` → FINANCE | Inventory scope S3c-1 (`items-inventory-scope.md:486`: each company posts its own books, needs Accounts PR-9) | Unreleased (`:192`) |
| P7b | `SALES.INTERCOMPANY_SALES` (new row, sales L3, `sales-scope.md:753`) and Purchase PO24 inter-company orders (`purchase-scope.md:218`, "needs PR-9") | Both already need FINANCE through D1, D2 | PR-9 is `linkedCompanyId` on parties (`accounts-f-design.md:47`), not the `FINANCE.INTERCOMPANY` feature (released, named by no service code). For P7 and P7b: "`FINANCE.INTERCOMPANY` or none", settled at the Accounts F / PR-9 Define |
| P8 | `SALES.DROP_SHIP_SPECIAL_ORDERS` (new row, sales scope L3) → PURCHASING | Sales scope §2.16 and §5.6 (Purchase side PUR-3) | Added with the catalogue row |
| P9 | **None** for FINANCE and HRMS | Both are sold alone today (demo agreements, `seed-demo-tenants.sql`); ADR-022:56 (budgets need nothing outside Finance); VISION §3 (b) back office | — |
| P10 | **No** SALES → INVENTORY, **no** PURCHASING → INVENTORY | Sales DL2 (`sales-scope.md:260`); Purchase GR3 and §4 (`purchase-scope.md:240`, `:533`). Stock lines need INVENTORY: an `optional` use | — |
| P11 | **None** for `PURCHASING.PURCHASE_APPROVALS` | Amount bands work alone; budget check points join with PUR-8 (`purchase-scope.md:521`, `:528`) and are offered only when `FINANCE.BUDGET_CONTROL` is on: an `optional` use | Avoids an "or" (ADR-022:185 "one of those modules") |
| P12 | **None** beyond P1 for `SALES.SALES_BUDGET_CONTROL` (to be "Credit checks") | Sales scope `:76`, L3; ADR-022 D16 (Sales: "Revenue is reported, not blocked") | — |
| P13 | **None** for `SALES.COMMISSIONS` (new row) | §1.4; Payroll is `optional` | — |
| P14 | **None** for every other feature not named above (HRMS and PAYROLL included and add-ons, INVENTORY `GROUP_CATALOGUE`, `STOCK_APPROVAL_LIMITS`, the other FINANCE features) until its own Define says otherwise | No approved design states one | The snapshot shows "none" |

Optional uses to state (not needs): SALES and PURCHASING → INVENTORY (stock lines); PURCHASING → `FINANCE.BUDGET_CONTROL`;
SALES → PAYROLL (commissions). Area uses already stated or decided: FINANCE, SALES, PURCHASING → `ITEMS`; HRMS, PAYROLL →
`COST_CENTRES`.

### 3.3 Product-narrowing and money calls: for Jabran

Three questions; §7 puts them in plain words.

| # | Question | Recommended | Why |
|---|---|---|---|
| J-1 | Does INVENTORY (the module) need FINANCE? | **No.** Only valuation needs it (P6) | A warehouse or stock-only company keeps quantities; no approved scope says Inventory needs Finance |
| J-4 | Does a module that simply ends keep read access (§2.3), and for how long? | **Yes, read-only for a fixed window (proposed 90 days), then a full export is handed over and the module goes off**; personal data then follows the processor terms | Both sides, §2.3: records must stay reachable, but personal data must not stay open-ended (Art. 5(1)(e), 28(3)(g): verified). The window length is a commercial call and is checked against the official texts before it is final |
| J-5 | May a Super Admin still override (HRMS removed, Payroll read-only) when the dependent module carries a legal duty in effect? | **A, refused**, with "in effect" meaning a statutory feature that is **released** and on. Once slice (5) marks the unbuilt duties not released, A blocks only where the duty is really performed (today Pakistan), which is what C would give | Effect of A today: all six Payroll duties are released (`cat/EntitlementCatalog.kt:156-163`) and forced on in their country (`EntitlementResolution.kt:388-389`), so there would be **no override for any Payroll company in PK, NO, SE, DK, FI or IS**; five of the six are not built (no service code names `STATUTORY_NO/SE/DK/FI/IS`; `catalog.md:119` "not authorised to build"). B, allowed: the override dialog says the duty now rests with the company, outside the system. C, refused only where the duty's feature is built and released. Switching Payroll off stays allowed under every option |

**Deferred by the leads to each Define** (not Jabran's now; their needs go to Jabran at that Define if they narrow sales):
- `PERSONNEL_COST_BUDGET` also needing `HRMS.HR_POSITIONS` and `PAYROLL.SALARY_GRADES` (ADR-022 D16 formula; stage 2
  Proposed): at the add-on's Define. Until then D5 only.
- `HRMS.EXPENSE_CLAIMS` → FINANCE, and Payroll for the taxable part (`catalog.md:102`): at its Define. Its
  `released = false` is in slice (5).
- Manufacturing features (e.g. `PRODUCTION_COSTING` → FINANCE) and POS (`SALES.POINT_OF_SALE` → INVENTORY?): at the
  Manufacturing Define and the POS slices. Both unimplemented.
- `FINANCE.INTERCOMPANY` for P7 and P7b: at the Accounts F / PR-9 Define.

---

## 4. Build slices

No running work is stopped for this (PRINCIPLES 13). All before the first agreement outside dev.

| Slice | Repo | Contents | Risk |
|---|---|---|---|
| **(5) released** (old Mac) | BE | `released` argument on `hr()` and `pay()`; `released = false` for the HR and Payroll features not built, each checked by hand against the code (incl. `PAY_COST_SPLIT`, `PERSONNEL_COST_BUDGET`, `EXPENSE_CLAIMS`, and the unbuilt statutory duties if their owner agrees). After #135, before NEEDS-1. FINANCE's candidates: the new Mac, same rule | NORMAL (catalogue is RISK-path: the script decides) |
| **NEEDS-1** | BE | Catalogue: `needs` (required on modules), `optional`, closure, load checks, snapshot that pins (5)'s result; D1-D7 and the P-rows the verdict accepts. org: refusals at agreement (before `validate`), add-on, addendum, group change, every switch and the pre-checks; the Super Admin override with reason; resolver `READ_ONLY` and `NEED_OFF` for modules and areas (`EntitlementAreas.kt`); document-output rule moved; effective answer `state` and `missing[]` (contract `docs/api/org-entitlements-effective.md`). Library: operation class, read-only gate, `checkArea` on state, read-only-safe list. user-service: grant rule, unknown-state 503. Payroll: job classes and held inbox (old Mac reviews that diff; NEEDS-1 takes develop after #135 and (5)). Tests §1.10. Can be built in steps (catalogue, org, gate) inside one flow | **RISK**, two seats. **risk-paths:** the catalogue, org entitlement/agreement/facts/resolver, the library, user-service's org client and payroll-service are already RISK (`docs/risk-paths.txt:93`, `:113`, `:147-160`). NEEDS-1 adds, as #136 sec L4 did: `NeedsDeclarationTest`, `ReadOnlyModuleGateTest`, `ReadOnlySafeListTest`, `GateOperationClassArchitectureTest`, `OutboundWriteTest`, `DeclaredCrossModuleCallsTest`, the `EntitlementRuleArchitectureTest` extension (`architecture-tests/` is RISK already), the read-only-safe list's file, and org's delivery code for the override if it sits outside the globs |
| **NEEDS-2 (App)** | App | Module grid: "Needs Finance" inline, refusal texts, Super Admin override dialog with reason, "Needs missing" badge and count; read-only banner and no write controls; `NeoOffCause` gains `NeedOff` and the module and area state (`core/common/.../core/model/NeoEntitlements.kt:8-58`; `designsystem/.../NeoFeatureOffNotice.kt:65-94`); four languages; App gate test | NORMAL (the App never enforces) |
| **NEEDS-3 (data)** | BE scripts | Report of broken needs per environment; Trondheim Detalj: add the HRMS company row; go-live gate row in `docs/operations/hosting-and-go-live-requirements.md` | NORMAL, GATE-LITE (no migration; a data migration would be RISK) |
| Later | BE | `DeclaredCrossModuleCallsTest` if feasible (L-9); per-module job, held-event and outbound-write checklist as each dependant is built; `COST_CENTRES` area with its first user; J-4 (accepted: 90 days) | Per slice |

Order: NEEDS-3's report first (cheap, tells what NEEDS-1 will hit) and (5) after #135; then NEEDS-1; then NEEDS-2.
Agreement migration: none is needed for real data (§1.11); dev and demo are fixed by seed.

---

## 5. Industry practice

Concepts from several systems, none copied (D-82). Pages read by this seat on 2026-12-18.

**Verified**

| Concept | Source, short quote | What we take |
|---|---|---|
| Removal blocked unless the dependants go too | Business Central, "Install and uninstall apps": "You can't uninstall an app unless you also uninstall its dependents." (learn.microsoft.com/en-us/dynamics365/business-central/ui-extensions-install-uninstall) | Removal refused; dependants first, or both in one step |
| Data stays after removal | Same page: "your data isn't deleted" when uninstalling (delete is a separate toggle) | Nothing deleted; read-only keeps it reachable |
| Prerequisites listed, all needed | NetSuite: "Prerequisite features must be enabled before you can enable the Warehouse Management feature:" followed by a list (docs.oracle.com/en/cloud/saas/netsuite/ns-online-help/section_156399385061.html) | Switch-on refused, naming what is missing; the list on that page is all "and" |
| Dependencies come first | Odoo 17: "When a module is installed, all of its dependencies are installed before it." (odoo.com/documentation/17.0/developer/reference/backend/module.html) | The order only. We do not add a needed module automatically: each module is a contract event (RULES §5) |

**Not taken:** deleting dependants' data (Business Central offers it); installing needs automatically (Odoo).

**Not verified** (by this seat): SAP Switch Framework (stated prerequisites, irreversible activation); Dynamics AX 2012
configuration keys (parent off, child off); Business Central "Entitlements always have higher priority over permissions";
NetSuite classifications on employee records. Fable read these on 2026-12-17 (advice §4); not re-read here. Also not
verified: that no vendor has an "or" prerequisite; any law on how long records must stay reachable after a module ends
(matters for J-4); SuccessFactors and Visma cost-centre handling.

---

## 6. Not verified, conflicts resolved, open questions

### 6.1 Not verified (ours)

- ~~GDPR Art. 5(1)(e) and Art. 28(3)(g)~~: **verified** 2026-12-18 at EUR-Lex (ELI HTML), see §2.3.
- Bookkeeping retention periods per country (matters for J-4).
- The 45 "released but unnamed" features (§1.9): a word search only, and known to over-report.
- hr's `@Scheduled` jobs and every event inbox other than payroll's org feed: their class (a), (b) or (c).
- Whether each payroll READ call site (§1.10) is truly a read: confirmed at the NEEDS-1 Define.
- Finance-internal pairs not designed anywhere (`PAYMENT_FILES` → `PAYABLES`?, `STATEMENT_IMPORT` → `BANK_RECONCILIATION`?,
  `DIMENSION_REPORTING` → `FREE_DIMENSIONS`?, `CONSOLIDATION`): left "none" (P14) until their Define.
- Other environments than the BE demo seeds (staging data): the NEEDS-3 report answers it.
- App screens beyond the entitlement model and the off notice.

### 6.2 Conflicts resolved

| # | Conflict | Resolved as | Whose |
|---|---|---|---|
| C-1 | Fable §2.5 refuses any removal a switched-on dependant needs; an included feature (`FINANCE.PAYROLL_POSTING`, P4) would then pin PAYROLL on | Only modules and add-ons that are on block removal; included features go off with `NEED_OFF` (§1.6) | Leads |
| C-2 | Read-only by HTTP method would block exports and reports, which are POST | A reviewed read-only-safe list that never carries payment, authority or counterparty output and changes only the state check (§2.1, §2.2) | Leads |
| C-3 | Override makes a module read-only; a module with a legal duty in effect could then not meet it | **Open: J-5** (§3.3). New behaviour, not today's | Jabran |
| C-4 | P6 makes valuation follow Finance; Inventory decision 6 lets valuation change only at a period start with a tie-out journal | When Finance comes on mid-period, valuation stays off until the next period start and its tie-out; the Inventory Define writes it | Leads (Inventory owner) |
| C-5 | ADR-022:185 shows budget control when "one of those modules" is on: an "or" | Not a need: `BUDGET_CONTROL` needs only `BUDGETS`; each consumer states an `optional` use (P11) | Leads |
| C-6 | An old library or App reading `on: true` for a read-only module or area would allow writes | Carried as `on: false` plus `state: READ_ONLY` for modules and areas (§2.2) | Leads |
| C-7 | Events from owners into a read-only module: refusing them loses status changes | Held: stored, acked, not processed, never purged while held (§2.1) | Leads |
| C-8 | The gate's `read` means freshness, not read vs write | A separate operation class; call sites listed; arch guard (§1.10, §2.2) | Leads |
| C-9 | "Jobs pause" would stall audit relays | Three job classes; relays and housekeeping keep running (§2.1) | Leads |

### 6.3 Open questions

**Jabran's:** J-1, J-4, J-5 (§3.3, in plain words in §7).

**The leads':**
- L-1 Cross-lead verdict on the P-rows (P1-P14) before they enter the snapshot.
- **L-5 Legal-duty exemptions inside read-only and off**, each with an owner and a reviewer (the security seat reviews all):

  | Item | Owner | Reviewer |
  |---|---|---|
  | Data-subject access and erasure while a module is off or read-only. In the needs case HRMS is **off**, so its data cannot be read at all (`EntitlementGate.kt:48`) and Payroll's live HR reads are refused (`PayrollEmployeeFactsService.kt:111`): an access or erasure request for HR data needs an exempt path | Old Mac (HR and Payroll) | Security seat |
  | Statutory corrections inside their legal windows: A-melding corrections, EOBI and PESSI corrections | Old Mac (Payroll) | Security seat; country check per PRINCIPLES 12 |
  | Statutory corrections: FBR credit or debit notes within 180 days and e-invoice changes within 72 hours (`sales-scope.md:309`, `:311`) | New Mac (Accounts, Sales) | Security seat |
  | Retention purges (`services/hr-service/.../document/purge/DocumentPurgeJob.kt:35`): run or hold in a read-only module | Old Mac (HR) | Security seat |
  | Delete-or-return at the end of the service (Art. 28(3)(g), verified) and the J-4 window | Both leads, after J-4 | Security seat |

- L-6 One name, "Finance" or "Accounts", in every text.
- L-7 `released` for unbuilt features: slice (5), the old Mac's for HR and Payroll; FINANCE's the new Mac's (§1.9, §4).
- L-8 A branch with FINANCE on only there while the company has it off (books are the company's, RULES §7); demo Bergen
  (`seed-demo-tenants.sql`, Kystgruppe branch `…-012`) is such a case, and also has PAYROLL on only there: payroll
  posting is read at company level (P4), so Bergen cannot post, today or after. Check Accounts behaves; J-1 makes it
  likelier.
- L-9 Whether `DeclaredCrossModuleCallsTest` can be written from the pinned machine clients; if not, what replaces it (it
  is also the natural guard for outbound writes).
- L-10 NEEDS-3: Trondheim Detalj gets its HRMS company row.
- L-11 Group-agreement changes checked against child companies: cost and the query (new in org).
- L-12 D-211 (a) who keeps cost centres without Finance: separate item, not this ADR.
- L-13 RULES §8 says an addendum is "scoped to that branch"; the code keys it to a beneficiary company. Align the words.
- RULES §3 and §4 each gain one sentence pointing here (Fable §1); the BE ADR-016 amendment's "needs ADR" pointer gets
  this number.

---

## 7. For Jabran

### 7.1 Plain summary (6 lines)

1. Every module and add-on now lists what it needs; the system refuses to sell or switch on anything without it, for the company, each branch and each franchise.
2. Your four pairs and the two Payroll add-on rules are in; the leads add a few that follow from approved designs (Sales needs Receivables, Purchasing needs Payables, payroll posting needs Accounts).
3. Removing something still needed is refused; a Super Admin may override with a reason, and the module that lost its need turns read-only.
4. Read-only means the same everywhere: people can see, report and export; nothing new, changed, approved, posted, paid or filed; business jobs wait; nothing is deleted.
5. Three questions are yours (below).
6. One demo company already breaks a rule (Payroll without HR); it is fixed in data, never by switching anything off.

### 7.2 Your three questions

**Q1. Does Inventory need Accounts?**
- Facts: Inventory's stock values and cost of sales are booked through Accounts. Nothing in the approved Inventory plan says a company must have Accounts to count stock.
- Options: (a) Inventory needs Accounts, so no stock-only customers; (b) Inventory works alone, and only stock valuation needs Accounts.
- Recommended: **(b).** A warehouse or a business that keeps books elsewhere can still count stock; the money side switches on when Accounts does.

**Q2. When a customer stops a module, can they still look at its data, and for how long?**
- Facts: today a stopped module shows nothing at all, but nothing is deleted. Customers must keep their records for years under bookkeeping law. HR and Payroll hold personal data, which data-protection law says must not be kept open without limit, and which we must delete or return, at the customer's choice, when the service ends (GDPR Art. 28(3)(g), checked at the official text).
- Options: (a) as today: off means no access; (b) read-only with no end; (c) read-only for a fixed time, then a full export is handed over and the module is switched off.
- Recommended: **(c), 90 days**, with the length checked against the law before it is final.

**Q3. Can a Super Admin still force through "remove HR" when Payroll carries a legal duty (for example EOBI in Pakistan)?**
- Facts: forcing it makes Payroll read-only, so the legal payroll work stops. The system treats every country's payroll duty as switched on, so today every Payroll company in Pakistan and the five Nordic countries carries one, though only Pakistan's is partly built. The customer can always switch Payroll off instead.
- Options: (A) refused wherever a duty is on; (B) allowed, and the screen says the duty is now the company's to meet outside the system; (C) refused only where we really perform the duty.
- Recommended: **(A)**, together with marking the unbuilt Nordic duties as "coming later". Then (A) blocks only where we really do the work (today Pakistan), the same result as (C) with one simple rule.
