# Advice: one system rule for what modules and add-ons need, and whose data they use

**Status: advice for Jabran, 2026-12-17.** Written by the system advisor seat (Fable, high). Not committed. It is advice, not a
verdict: the final READY on the principle text comes cross-lead (PRINCIPLES 12).

**Read:** workspace `master` `8b02b676` (`docs/PRINCIPLES.md`, `docs/VISION.md`, `docs/domain/RULES.md`,
`docs/drafts/ADR-016-shared-data-areas-v2.md` v2.1, `docs/agents/adr-016-v2/verdict-oldmac.md`, `.review-channel/lead-decisions.md`
D-82, D-209, D-210). BE `origin/develop` `d44c33336` (2026-12-17), read only. The catalogue and org entitlement files are
unchanged since `c4ca5cd6c`, the commit ADR-016 v2 cites (`git diff --stat`, empty). The App repo was **not** read for this advice.

In this page `cat/` = `shared/entitlement-catalog/src/main/kotlin/com/neovatus/entitlement/catalog/`, `org/` =
`services/org-service/src/main/kotlin/com/neovatus/org/`. An **entry** is a module or a feature in the catalogue. An **add-on** is
a feature of kind `ADD_ON` (`cat/CatalogModel.kt:18`). A **dependant** is an entry that needs another.

---

## 1. The principle

It is a new principle, **number 14**. It does not fit an existing one: 9 is about outside services, 10 about code design, 11 about
where rules live. This one says how the parts of the product depend on each other. Proposed text, in the style of 9 to 13:

> 14. **Every module and add-on states what it needs and whose data it uses. The system keeps that true.**
>     - **Needs.** Each module and each feature states, in the catalogue, the modules and features it cannot work without, or
>       "none". All of them are needed: "and", never "or". No circles. The system never sells or switches on a thing without what
>       it needs, for the company and at each branch.
>     - **Removal.** Switching off or removing something that others still need is refused: the dependants go first, or together.
>       Only a Neovatus Super Admin may override, with a reason. The dependent module then becomes read-only, keeps its data and
>       shows "needs missing" until it is put right. A legal duty is never overridden.
>     - **One owner for shared data.** Data that more than one module uses is kept and changed only by its owner module. Others
>       pick and read it. If the owner is off, the field is not offered and the screen says what is needed.
>     - **Areas are the approved exception.** When Jabran decides that companies without the owner must still use some data, that
>       data becomes an area (ADR-016). "Any one of these modules" exists only in areas.
>     - **One answer per use.** For each use of another module's data, a module picks exactly one: it needs the owner, it uses
>       an area, or the use is optional ("no owner, no values").
>     - **Stated once, checked by tests.** The statements live in the entitlement catalogue. org enforces them at the agreement,
>       at every switch and at every branch override, and works out the answer once; every service and the App read org's answer.
>       Automatic tests fail an entry with no statement, a circle, a released entry that needs an unreleased one, and a call
>       between modules with no statement behind it.
>
>     This rule is system-wide: a module never gets its own. Jabran 2026-12-17. *Design: ADR-016 (areas) and the needs ADR.*

**Where the rest goes.** The principle stays this short. The rule set in §2 becomes a system ADR in the workspace (next free ADR
number; the leads check all three repos). `RULES.md` §3 and §4 each gain one paragraph that points to it, because the rule changes
what an agreement may contain.

---

## 2. The rule set behind it

### 2.1 What may need what

| From → to | Allowed | Examples | Note |
|---|---|---|---|
| module → module | Yes | SALES → FINANCE, PURCHASING → FINANCE, PAYROLL → HRMS, MANUFACTURING → INVENTORY (J-1, decided) | The main case |
| feature → its own module | Always, never stated | — | Built: "A feature cannot outlive its module" (`org/domain/model/entitlement/EntitlementResolution.kt:426-429`) |
| feature → another module | Yes | `PAYROLL.PAY_POSTING` → FINANCE; `PAYROLL.PERSONNEL_COST_BUDGET` → FINANCE (candidates, §5 L-a) | Add-ons and included features alike |
| feature → feature (same or other module) | Yes | `FINANCE.BUDGET_CONTROL` → `FINANCE.BUDGETS`; `PERSONNEL_COST_BUDGET` → `FINANCE.BUDGETS` (candidates). One exists today, written by hand: a statutory invoicing duty keeps `FINANCE.DOCUMENT_OUTPUT` on (`EntitlementResolution.kt:232-237`, `:398-411`; `org/application/service/entitlement/EntitlementService.kt:549-553`, `:582-586`) | The hand-written one moves into the stated needs, with no change in behaviour |
| module → a feature of another module | Yes, sparingly | SALES → `FINANCE.RECEIVABLES`, PURCHASING → `FINANCE.PAYABLES` (candidates) | Needed because an included feature can be switched off while the module stays on |
| anything → a platform module (CORE, ORG, IAM) | No | — | Always on; a statement would mean nothing |
| anything → an area | No | — | An area is worked out, never sold. Using one is stated as `areas` (ADR-016 v2 §2.3) |
| anything → a connector, a setting, a limit, existing data | No | — | These are configuration, not what was agreed (RULES §2). Country is already `region` / `countries` (`cat/CatalogModel.kt:65-68`) |
| "any of" (A **or** B) | **No** | — | §2.2 |

The candidates above are mine from reading the catalogue. Only J-1's four pairs are decided. Each other line is confirmed against
the code and the approved scopes when the rule is defined (§5 L-a). Every need is a product decision: it narrows what can be sold.

### 2.2 Why "and" only, never "or"

1. The system already has exactly one "any of" rule: an area (`EntitlementCatalog.modulesSatisfying`, `cat/EntitlementCatalog.kt:257-260`,
   "The one any-of rule (PRINCIPLES 11)"). A second one in needs would be a second place for the same idea.
2. With "or", removal has no clear answer ("Finance may go if a connector is set up, unless…"), a circle is harder to detect, and
   the refusal can no longer name one thing to do.
3. A connector is set up by the customer; it is not on the agreement. A need must be answerable from what was agreed and switched
   (RULES §2, §3). A connector that is configured but failing would otherwise decide what is sold.
4. The vendor pages read for §4 list prerequisites; none shows an "or" (that none exists anywhere is not verified).

When "either would do" is the real requirement, the answer is one of two existing tools:
- it is about **data** → an area (the data is usable when any of several modules is on);
- it is about **function** → two features, each with its own need. Example: "Posting to Accounts" needs FINANCE; a payroll
  "journal export for outside books" needs nothing outside Payroll.

### 2.3 Three strengths, one per use

| Strength | Meaning | Stated as | What the system does |
|---|---|---|---|
| **Needs** | The dependant cannot work without it | `needs` on the module or feature | Refuses the sale or switch; refuses removal (§2.5) |
| **Uses an area** | The data must be usable without its owner (Jabran's decision per area) | `areas` on the module (ADR-016 v2 §2.3) | The owner's area endpoints pass when any module of the area is on |
| **Optional** | Nice to have: an extra field or link | `optional` on the module (new, a plain list) | "No owner, no values": the field is not offered and the screen says what is needed (ADR-016 v2 §1) |

Every call from one commercial module's service to another's is behind exactly one of these three statements. That is what the
last test in §2.9 checks, and it is what keeps the statements from going stale.

### 2.4 Rules on the list of needs itself

- **No self-need, no circle.** The catalogue refuses to load one (an `init` check, as it already does for duplicates,
  `cat/EntitlementCatalog.kt:238-245`), and a test pins it.
- **Needs carry through.** If A needs B and B needs C, A needs C. The full set is worked out in one function in the catalogue
  (as `modulesSatisfying` is for areas). Refusals name the nearest missing thing.
- **Released follows the list.** A released feature may not need an unreleased feature or an unimplemented module; an implemented
  module may not need an unimplemented one. Otherwise we sell something that can never switch on (§2.8).
- **Countries fit.** An entry may only need something that applies in every country the entry applies in.
- **Level fits.** A need on a module or a per-branch feature is read at the same place (company or branch). A need on a
  company-wide feature (`FeatureScope.COMPANY`, `cat/CatalogModel.kt:27`) is read at company level. A company-wide feature may not
  need a per-branch feature.
- **Legal duties.** A statutory feature never needs an add-on (a duty is not sold, `cat/CatalogModel.kt:48-49`). What a duty needs
  is held on, as document output is today.
- **Changing the list is a product change.** A test pins the whole list as a snapshot; a change shows up as a reviewed diff that
  goes to Jabran, the same way ADR-016 v2 pins the area list.

### 2.5 What happens: selling, switching on, removing, overriding

Two things are kept true:

- **On paper:** an agreement (a company's own, or the group's plus that company's addendum) never lists a module without the
  modules it needs, and never an add-on without what it needs.
- **In use:** at every place (the company, each branch), nothing is on unless everything it needs is on at that place.

| Act | Result |
|---|---|
| Put a dependant on an agreement, addendum or renewal without what it needs | **Refused.** Add the needed module too (both in one step is fine). No override |
| Switch a dependant on (company, branch, or a Super Admin extension outside the agreement, RULES §4) while a need is off there | **Refused.** Switch the needed one on first. No override |
| An **included, default-on** feature whose need is not met (e.g. "Posting to Accounts" in an HR + Payroll company) | **Not a refusal.** It is simply off, with the reason "needs Finance". The module is sold and works. This is what Payroll already does today: "Accounts isn't used at {companyName}, so this run isn't posted" (BE `docs/api/payroll-v2-p2.md:84`, `:510`) |
| Switch off or remove something a switched-on dependant needs (company switch, branch "off", agreement change, renewal without it) | **Refused**, naming the dependants. Switch them off first, or remove both together |
| The same, by a **Super Admin with a reason** | Allowed (J-1). The dependent **module** becomes **read-only**; a dependent **feature** goes off. Reason gate as RULES §5; logged; the module shows a "Needs missing" badge and the summary counts it, as a signal separate from on/off (the RULES §4 pattern) |
| The same, where the dependant is a **legal duty** | Refused for everyone, as today (`STATUTORY_FEATURE_REQUIRED`, `EntitlementService.kt:547-553`) |
| A tenant (company owner) | Never overrides. The owner already may switch a module off at a branch (`EntitlementService.kt:304-311`), so the refusal applies to owners too |
| Suspension, a deactivated company or branch | Everything at that place is off together; no need is broken |
| An agreement or addendum that runs out | Nothing switches off by itself: a module that is on stays on and shows "Outside agreement" (`EntitlementResolution.kt:302-304`; RULES §4). So no need breaks by the calendar |
| Automatic renewal | Carries the modules as they are (`org/application/service/agreement/AgreementService.kt:316-346`). It never refuses |

**Read-only means:** people can open, search, report, export and print everything the module holds. Nothing new can be created,
changed, approved or posted; the module's scheduled jobs do not run; other services cannot write into it. Nothing is deleted. It
ends the moment the needed module is on again. A read-only module cannot be switched on anywhere new.

### 2.6 Branches, groups and franchises

- **Per place.** The rule is checked for the company and again for each branch, using what is on at that branch after its
  overrides (RULES §3 level 3). "Sales on, Finance off" is refused at a branch exactly as for the company (J-1).
- **A company change can break a branch.** If the company switches Finance off while one branch has Sales on by override, the
  change is refused and names that branch. org already works out every branch of a company in one pass
  (`EntitlementService.kt:85-108`), so the check costs nothing new.
- **A branch that gets a dependant must get its need too.** A branch addendum for Sales (RULES §8 arrangement 2) must include
  Finance unless the company already has it.
- **Franchises.** A franchise is its own company (RULES §7), so it is checked on its own. Covered by the group: the group's
  modules count. Group plus addendum: both together. Own agreement: its own list.
- **Never across companies.** A need is never met by another company's module.

### 2.7 How needs and areas (ADR-016) fit together

- They answer the same question two ways. If Sales **needs** Finance, no `PARTIES` area is required (ADR-016 v2 §5.3 J-1 "yes").
  If a module must work **without** the owner, that data needs an area. A module never states both for the same owner: one that
  needs an area's owner does not also state the area (Manufacturing needs Inventory, so it states no `ITEMS`).
- A need never names an area, and an area never meets a need.
- **Read-only counts as read-only.** An area takes the best state among its modules: on, else read-only, else off. This refines
  ADR-016 v2 §2.4 and belongs in AREA-2.
- An area's owner's own needs do not reach a company that only uses the area.
- Same place, same slice: `needs` sits beside `areas` on `CatalogModule` (`cat/CatalogModel.kt:29-40`), which AREA-1 already
  changes. One change to the constructor, not two.
- Same pattern: org works the answer out once; nobody else recomputes it (ADR-016 v2 §2.4 "One computation").

### 2.8 How it fits `released` and `implemented`

- An unimplemented module and an unreleased feature are never on (`EntitlementResolution.kt:298-299`, `:379`), so they never meet a
  need.
- A released entry may not need an unreleased one (§2.4). Release order follows the list.
- **"Released" must mean built.** Both Payroll add-ons in J-2 are released by default (`cat/EntitlementCatalog.kt:167`, `:171`;
  default `released = true`, `cat/CatalogModel.kt:69`), yet no service code names either: `git grep` for the two codes over
  `services/` and `shared/` at `d44c33336` finds only org's seed rows (`V41__fe_upgrade_entitlement_rows.sql:109`, `:113`), the
  catalogue and its test. The verdict found this for `PAY_COST_SPLIT` (L7); it is equally true of `PERSONNEL_COST_BUDGET`.
  Both should be `released = false` until built.
- Proposed general check (feasibility is the leads', §5 L-i): every released feature is named by at least one endpoint or gate
  call in its module's service, or is on a short reviewed list of label-only features.

### 2.9 Where it is enforced

| Layer | What | Where (BE `d44c33336`) |
|---|---|---|
| Catalogue | `needs` on every module (required, no default) and on features; `optional` on modules; the checks of §2.4 when the catalogue loads | `cat/CatalogModel.kt:29-40`, `:59-70`; `cat/EntitlementCatalog.kt:238-245` |
| org, agreements | create, renew, add or remove a module, buy an add-on, addendum: refuse a list that breaks a need | `AgreementService.kt:177-186`, `:229-238`, `:531-557`, `:581`, `:639-659`, beside `requireSellableModules` (`:820-830`) |
| org, switches | company module, company feature, branch module override, branch feature override, and the two pre-checks that requests use | `EntitlementService.kt:185`, `:231`, `:290`, `:361`, `:421`, `:425`. Checked "before the reason gate" as the other refusals are (`:516`) |
| org, the answer | The resolver applies the rule whatever is stored: a module whose need is off resolves read-only; a feature whose need is off resolves off with its own cause. The effective answer carries it | `EntitlementResolution.kt:285-331`, `:333-462` |
| Security library | A read-only state. **New:** today a module that is not on refuses reads and writes alike (`shared/neoerp-security/.../web/entitlement/EntitlementGate.kt:48`). Unknown state → 503, never "on" | `EntitlementGate.kt:33-78` |
| user-service, App | Read org's answer; never hold a list of needs | as for areas, ADR-016 v2 §2.7 |

**Tests (names are proposals):**

| Test | Fails when |
|---|---|
| `NeedsDeclarationTest` (catalogue) | a module has no statement; an unknown target; a self-need or circle; a need on a platform module or an area; a released entry needs an unreleased one; countries or levels do not fit; the list differs from the pinned snapshot |
| `EntitlementRuleArchitectureTest` (exists, extended) | any service other than org's resolver works out needs for itself |
| `NeedsRuleTest` (org) | each row of the §2.5 table, for the company and for a branch; a company change that breaks one branch; group, addendum and own-agreement cases; automatic renewal never refuses |
| `ReadOnlyModuleGateTest` (security library) | a write passes in a read-only module; a read is refused; an unknown state is treated as on |
| `DeclaredCrossModuleCallsTest` (architecture tests) | a service calls another commercial module's service with no `needs`, `areas` or `optional` statement behind it |
| App gate test | a screen offers a write in a read-only module, or keeps its own list of needs |

### 2.10 Existing data

- No real agreement can hold SALES, PURCHASING, INVENTORY or MANUFACTURING today: all four are unimplemented
  (`cat/EntitlementCatalog.kt:30-33`) and org refuses them (`EntitlementService.kt:520-525`; `AgreementService.kt:820-830`).
- PAYROLL without HRMS may exist in dev or demo data (not verified).
- Rule: before the refusals go live, one report lists every agreement and switch that breaks a need, in every environment. Dev
  and demo rows are fixed by hand or by seed. **Nothing is ever switched off automatically.** Until fixed, such a row resolves
  like an overridden one (read-only, "Needs missing").
- No "kept as it was" path is built: there is no customer yet (VISION §2). A go-live gate row: no agreement with an unexplained
  broken need.

### 2.11 Words the person sees

Texts are built from the catalogue's display names, never typed per module, in en, nb, sv and da. English:

| Case | Text |
|---|---|
| Sell or switch on without the need (Super Admin) | "Sales needs Finance. Add Finance first, or add both together." |
| The same at a branch | "Sales needs Finance at this branch. Switch Finance on here first." |
| An add-on | "Personnel-cost budget needs Budgets in Finance." |
| Switch off something still needed | "Finance can't be switched off while Sales and Purchasing are on. Switch them off first." |
| The same, naming a branch | "Finance can't be switched off: Sales is on at Lahore North. Switch it off there first." |
| Extra line for a Super Admin | "You can override with a reason. Sales and Purchasing then become read-only until Finance is back on." |
| A write in a read-only module | "Sales is read-only because Finance is off. Nothing is lost. Ask your administrator." |
| An included feature that is off for this reason | "Off because Finance isn't used at {companyName}." |
| Badge on the module grid | "Needs missing: Finance" |

The module grid shows "Needs Finance" next to the control before anyone clicks (RULES design rule "Explain consequential choices
inline"). One naming point for the leads: the catalogue calls the module "Finance" (`cat/EntitlementCatalog.kt:27`) while built
copy says "Accounts" (`payroll-v2-p2.md:510`). The texts must take one name from one place.

Proposed codes (final names at Define): 409 `NEEDS_NOT_MET` `{entry, missing[]}`; 409 `NEEDED_BY_OTHERS` `{entry, neededBy[],
branchId}`; 403 `MODULE_READ_ONLY` `{moduleCode, missing[]}`; feature off-cause `NEED_OFF`.

---

## 3. J-2: cost centres and projects without Finance

### 3.1 Recommendation

**Not (a) alone. A narrowed (b), with (a) for the one add-on that truly needs Finance. No (c). Not (d).**

1. **Cost centres: yes, as an area, decided now.** `COST_CENTRES`: owner FINANCE; used by HRMS and PAYROLL; keeping the base
   record is shared (code, name, active, dates, parent). A company with HR or Payroll and no Finance keeps a cost-centre list.
2. **`PAY_COST_SPLIT` then needs nothing outside Payroll.** It splits pay cost over cost centres; the cost centres come from the
   area. It works for a back-office customer.
3. **`PERSONNEL_COST_BUDGET` needs FINANCE and `FINANCE.BUDGETS`.** A budget is Finance's own function: Payroll feeds "into a
   Draft version" through `accounts.budget.input.write` (BE `docs/adr/ADR-022-budget-control.md:264`, `:278`). This is option (a),
   for this add-on only.
4. **Both add-ons `released = false` until built** (§2.8).
5. **Projects: the same principle, decided when Projects and Time is defined.** Their owner changes then (ADR-021 Q3, "takes
   ownership with the same ids", `docs/adr/ADR-021-shared-dimensions.md:224`), and an area has one owner. Until then the approved
   "an HR-only company gets no project mode" stands. Nothing sold today is blocked: the module that needs it is not built.
6. **Outside books feed the area; they are not a need.** A cost-centre import (and later a connector, PRINCIPLES 9) fills the
   same list. That is the useful half of option (c), without the "or".

### 3.2 Reasons

1. **Payroll without Finance is an approved, built customer type.** VISION §3 (b) sells "HR, Payroll" to customers who keep
   their own systems. Payroll already handles it: a company "that has not enabled Accounts" gets `NOT_APPLICABLE` and the text
   "Accounts isn't used at {companyName}" (`payroll-v2-p2.md:84`, `:510`). So "the add-on needs Finance" does not describe a rare
   case; it cuts across a decided target.
2. **HR and Payroll already carry cost centres everywhere.** Jobs hold "a cost centre that is an Accounts id" (ADR-021 `:22`);
   payroll totals come `by=BRANCH|COST_CENTRE` (`docs/api/payroll-v2-p1.md:1152`); the journal is summed by "branch × cost centre"
   (`payroll-v2-p2.md:43`, `:73`). Without a list, all of that is empty for exactly the customers who most need cost per site,
   ward or contract.
3. **"Buy Finance to hold a list" is the wrong sale.** Finance brings a ledger nobody keeps and, by country, legal duties that
   switch on by themselves (for a PK company `FBR_DIGITAL_INVOICING_PK` is default-on and statutory, `cat/EntitlementCatalog.kt:88`;
   the resolver forces a duty on, `EntitlementResolution.kt:382-383`). The cost-centre screens also ask for books to exist first
   (`books = BooksRequirement.CREATED`, `services/accounts-service/.../delivery/http/costcentre/CostCentreController.kt:43`).
4. **One owner stays.** Same store, same ids, same codes (`ACCOUNTS.COST_CENTER.*`). The day the company buys Finance, nothing
   moves. A list of Payroll's own would be a second owner and a merge later; that is what ADR-021 D2 forbids ("one owner per
   dimension; others hold ids only", `:49-55`).
5. **No new machinery.** It is the Items pattern a second time (ADR-016 v2 §3). A second area is also the first proof that the
   rule is open-ended.
6. **It follows the product's own line.** "Core design, not add-ons: shared dimensions (ADR-021)" (VISION §4, decided 2026-11-03).
7. **Industry practice points the same way** (§4): NetSuite and Business Central treat such classifications as base data that
   people records use too; a payroll product run on its own still hands its books an accounting file.

**Why narrower than a `DIMENSIONS` area.** Areas are named for the data and have one owner (ADR-016 v2 §2.3). Projects will
change owner. Free dimensions are a Finance add-on (`FREE_DIMENSIONS`, `cat/EntitlementCatalog.kt:107`), and an area carries no
feature (ADR-016 v2 §2.2). Departments are already HR's.

### 3.3 The alternatives

| Option | Keeps the bar | Blocks a real customer type | Verdict |
|---|---|---|---|
| (a) both add-ons need FINANCE, no area | One rule, simple | **Yes:** back-office HR and Payroll customers get no cost centres at all, not only no add-on. Payroll bureaus and shift-based employers are the clearest cases | Right for the budget add-on only |
| (b) an area now | Yes: one owner, same ids, tested like Items | No | **Recommended**, narrowed to cost centres |
| (c) "needs FINANCE **or** an outside-books connector" | No: a second "any of" rule; a need that depends on configuration; and it still does not say where the values live | No, but at the cost of the rule | Rejected. Its useful half is the import into the area |
| (d) defer | No: two add-ons stay on sale that do nothing, and Jabran asked for one system answer | Not yet, later yes | Rejected. Deciding now is not the same as building now (§3.5) |

### 3.4 Tested against the targets

| Target (VISION §3) | With Finance | Back office only (HR and Payroll, books elsewhere) |
|---|---|---|
| 1 Groups and franchises | Unchanged | A franchise or group company whose books are elsewhere keeps cost centres. Works |
| 2 Retail and restaurant chains | Unchanged | Pay cost per shop is the branch (built); per kitchen, floor or department is the cost centre. Works with the area; empty under (a) |
| 3 Service and trading | Unchanged | Not a typical case |
| 4 Service and project companies | Works today (projects in Accounts) | Cost centres work. Project hours wait for the Projects and Time Define (item 5). Not built yet, so nothing sold is blocked |
| 5 Shift-based workforces | Unchanged | **The main case.** Pay cost per ward, site or contract. Works with the area; fails under (a) |
| 6 Accounting firms | Unchanged | A payroll bureau running only payroll for clients works with the area; fails under (a) |
| Future: construction, healthcare | Unchanged | Cost centres work; construction sites as projects follow item 5 |
| Future: NGOs | Grants are free dimensions, a Finance add-on | A payroll-only NGO gets cost centres but not grants. Small gap, named in §5 |

One gap is **not** closed by J-2 either way: nothing in the plans exports a payroll journal to outside books (searched the
workspace and BE docs for it; no hit). Today such a company's runs end at "not posted". See §5, J-d.

### 3.5 What "decided now" costs later

Deciding the area now changes no running work. It is built with whichever comes first: the cost-split add-on, the payroll export
for outside books, or the first HR or Payroll-only agreement outside dev. The work, for the leads:

- accounts-service must serve cost centres to a company with no books: the eight endpoints in `CostCentreController.kt:43-122`
  require books created, and what else a cost centre hangs on in Accounts is not verified;
- the machine read HR uses (`CostCentresInternalController.kt:41`) must pass for an area-only company. ADR-016 v2 §2.6 says areas
  govern human endpoints, so this is a stated extension;
- who may keep cost centres in a company without Finance roles is a rights decision (§5, J-c);
- the App needs a "Cost centres" place reachable from HR and Payroll when only the area is on (ADR-016 v2 §2.7 item 3);
- HR's wording "null until Accounts has values" (H1-10) becomes "until the company has cost centres". HR is the old Mac's.

---

## 4. Industry practice

Concepts from several systems, none copied (D-82). Pages read 2026-12-17; quotes are short and exact.

### Verified

| Concept | Source and quote | What we take |
|---|---|---|
| A part states what it depends on | Business Central `app.json`, `dependencies`: "List of dependencies for the extension package." (learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files) | Every entry states its needs in one manifest: our catalogue |
| Removing something others depend on is blocked unless the dependants go too | Business Central: "You can't uninstall an app unless you also uninstall its dependents." (learn.microsoft.com/en-us/dynamics365/business-central/ui-extensions-install-uninstall) | Removal refused; dependants first or together |
| A feature cannot be switched on before its prerequisites | NetSuite: "Prerequisite features must be enabled before you can enable the Warehouse Management feature:" (docs.oracle.com/en/cloud/saas/netsuite/ns-online-help/section_156399385061.html) | Switch-on refused, naming what is missing |
| Required functions are stated per function; switching off is the exception | SAP Switch Framework: "you can specify if there are any conflicts with other business functions or business functions which are required"; "Only reversible business functions can be switched off." (help.sap.com, SAP Library, Switch Framework, "Creating Business Functions", SNC 7.0 EHP1 edition); "In most cases, it is not possible to revert the changes made by the activation of the Switch Framework settings." ("Switching on Business Functions", SNC 7.0 edition). Older releases | Stated prerequisites. We do **not** take the no-way-back: RULES §3 lets modules go off |
| Parent off, child off | Dynamics AX 2012 (archived): "Some configuration keys have a parent key. If the parent key is disabled, the child keys are also disabled." (learn.microsoft.com/en-us/dynamicsax-2012/appuser-itpro/configure-application-functionality) | A feature never outlives its module (built). For a dependent **module** we choose read-only over off, so data stays reachable |
| Dependencies come first on install | Odoo: "When a module is installed, all of its dependencies are installed before it." (odoo.com/documentation/17.0/developer/reference/backend/module.html) | The order only. We do **not** add the needed module automatically: every module is a contract event with a reason (RULES §5) |
| What is bought limits what rights allow | Business Central: "Entitlements always have higher priority over permissions." (learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/deployment/licensing) | Needs act on what is bought, above roles (ADR-016 step 4) |
| Cost-centre-like classifications are base data, used on people records too | NetSuite: "Departments, Classes, and Locations are classifications that users with the Administrator role can use to identify and categorize records in their NetSuite accounts."; "You can select a department on each employee record or select a location on each sales order." (docs.oracle.com/en/cloud/saas/netsuite/ns-online-help/section_N261486.html) | Cost centres must be usable without the ledger: the `COST_CENTRES` area |
| Dimensions open to the whole company; values changed at their source | Carried from ADR-016 v2 §4 and the old Mac's check, not re-read here: Business Central "everyone in your company can use them"; D365 Finance values changed "from the source entity" | One owner; others pick |

**Not taken:** deleting dependants' data on removal (Business Central offers it; RULES §4 "remembers"); adding a needed module
automatically (Odoo); activation with no way back (SAP).

### Not verified

- SAP SuccessFactors Employee Central receiving cost centres from S/4HANA finance. A search listed help.sap.com guides titled
  "Replicating Cost Centers from SAP S/4HANA to Employee Central"; the pages did not load as text. If true, it supports "one
  owner in finance, a copy where HR runs alone".
- Visma Lön Smart run on its own with an SIE export of the payroll journal, and whether that file carries cost centres.
  help.visma.net could not be reached; only a search summary was seen.
- Tripletex, Xledger, Fortnox, Visma.net Payroll, Workday: nothing read on cost centres without the ledger.
- That no vendor has an "or" prerequisite.
- Current D365 Finance rules for configuration keys and feature management (only the AX 2012 archive page was read).
- What Business Central Essentials and Premium each contain (the licensing page read points to a guide that was not read).
- NetSuite's general behaviour on the Enable Features page (only the WMS prerequisite page was read).
- Any law on how long a company must reach its records after a module ends (matters for read-only, §5 J-e).
- Ours: whether dev or demo data holds PAYROLL without HRMS.
- Ours: what else a cost centre depends on inside accounts-service besides the books requirement.
- Ours: every candidate need in §2.1 other than J-1's four pairs.
- Ours: how many released features no service code names (only the two Payroll add-ons were checked).
- Ours: the App side. It was not read for this advice.
- Ours: ADR-035 draft lines, taken from ADR-016 v2, not re-read.

---

## 5. Risks and open points

### Jabran's

- **J-a. The principle text** (§1): accept, or change the words.
- **J-b. J-2:** cost centres as an area for HR and Payroll companies without Finance. Recommended: yes.
- **J-c. Who keeps cost centres in such a company** (rights). Recommended: the Owner and the HR and Payroll manager roles; the
  leads propose the exact roles. Two seats, because it grants Accounts codes outside Finance.
- **J-d. A payroll journal export for outside books.** Not planned anywhere today. Without it a back-office payroll customer has
  no hand-over to their accountant, whatever J-2 says. Scope and timing are a product call.
- **J-e. What read-only means** (§2.5): confirm. A wider question sits behind it: what does a company see after a module simply
  ends? Today off means no reads at all (`EntitlementGate.kt:48`), while RULES §4 says the system "remembers". The read-only state
  built for this rule is the natural tool; the answer should be one for the whole system.
- **J-f. `PERSONNEL_COST_BUDGET` needs Finance and Budgets:** confirm (it is what we sell).
- **J-g. Projects for HR-only companies wait** for the Projects and Time Define: confirm that waiting is acceptable.
- **J-h. A payroll-only NGO gets no grant dimension** (free dimensions are a Finance add-on). Accept, or note it for later.

### The leads'

- **L-a. The full list of needs.** Only J-1's four pairs are decided. Confirm each candidate in §2.1 against code and approved
  scopes; each one narrows what can be sold, so the final list goes to Jabran as the pinned snapshot.
- **L-b. Move the hand-written rule** (statutory invoicing keeps document output on) into stated needs with no change in
  behaviour; prove it with the existing tests.
- **L-c. The read-only state is new** in `shared/neoerp-security` and in org's answer. RISK, two seats. Watch machine writes and
  scheduled jobs: they are where a read-only module would leak writes.
- **L-d. `released = false`** for `PAY_COST_SPLIT` and `PERSONNEL_COST_BUDGET`. The backlog row (`docs/backlog.md:1277`) names the
  first in its title only.
- **L-e. ADR-016 v2 gains:** the `COST_CENTRES` row if J-b is yes; "an area takes the best state of its modules"; machine reads
  of an area; `needs` in AREA-1's constructor change.
- **L-f. accounts-service without books** for cost centres (§3.5): size it before promising a date.
- **L-g. Records:** a D-number (grep all three repos first), the ADR number, and the ADR's home in the workspace.
- **L-h. HR's side** (H1-10 wording, the kept proxy picker K5) is the old Mac's.
- **L-i. Can the "every call between modules has a statement" test be written** from where machine clients are pinned? If not,
  say what replaces it; without it the statements go stale. Same for the "released means named in code" check.
- **L-j. A branch with Finance on only there** (for a Sales branch, where the company has Finance off): books belong to the
  company (RULES §7). Check that Accounts behaves sensibly; J-1 makes this case more likely.
- **L-k. One name for the module** in texts ("Finance" or "Accounts").
- **L-l. Order.** No running work is stopped for this (PRINCIPLES 13). Suggested slices: NEEDS-1 (catalogue and tests, with
  AREA-1); NEEDS-2 (org refusals, resolver, answer); NEEDS-3 (read-only in the gate); the App. All before the first agreement
  outside dev.

### Risks

- **Too many needs.** Each one removes a combination from sale. The snapshot shown to Jabran is the guard.
- **Friction at branches.** Owners must switch things off in order. The texts name the next step; a later "switch both" action is
  a design item, not a rule change.
- **A second copy of the rule.** If a service or the App keeps its own list, the answers drift. The architecture test is the guard.
- **The area decided but never built.** Guard: `PAY_COST_SPLIT` stays unreleased until `COST_CENTRES` exists.

---

## 6. Plain summary for Jabran (6 lines)

1. New principle 14: every module and add-on states what it needs and whose data it uses; the system refuses to sell, switch on
   or remove anything that breaks that, for the company and at each branch.
2. Needs are always "and", never "or". "Any one of these" exists only in areas, which stay your approved exception.
3. Removal is refused unless a Super Admin overrides with a reason; the dependent module then turns read-only and shows "needs
   missing". Legal duties are never overridden; nothing is ever deleted or switched off by itself.
4. J-2: yes for cost centres. Make them an area (owner Finance; HR and Payroll use and keep them), so customers with books
   elsewhere are not blocked. Projects wait for the Projects and Time module.
5. "Cost allocation splits" then needs nothing outside Payroll; "Personnel-cost budget" needs Finance with Budgets. Both are
   marked not released until built: today neither is built.
6. Yours to decide: the principle text, the cost-centre area and who keeps cost centres there, a payroll export for outside
   books (not planned today), and what read-only means.
