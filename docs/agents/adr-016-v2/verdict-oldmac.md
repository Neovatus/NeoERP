# ADR-016 v2 (shared-data areas): old-Mac cross-lead final verdict

Draft: workspace `docs/drafts/ADR-016-shared-data-areas-v2.md` at master `4bed5053` (L-577). Fresh Opus read for the old-Mac lead,
2026-12-17. Code read only, at BE `origin/develop` `c4ca5cd6` and App `origin/develop` `40e8525cc`, the same SHAs as the draft (no
commits since). Sources: PRINCIPLES 9-13, RULES §2-§8, VISION §3-§4, `purchase-scope.md` §7.3, `sales-scope.md` §7.3 (decided L-543),
`inv-0-plan.md` §3.4 and §5 (J1-J5), `lead-decisions.md` D-209 and D-210, ADR-018 (with the INV-0e1 amendment), leads L-571 to L-577.

## Verdict: GAPS

The rule holds: one owner per kind of shared data, use vs manage, areas as the recorded exception, statements in every catalogue
row, the any-of rule only in `EntitlementCatalog.modulesSatisfying` (`EntitlementCatalog.kt:257-260`; callers
`EntitlementGate.kt:87-104`, `EffectiveAccess.kt:127-131`). The plan is buildable, and the order AREA-1, AREA-2, INV-1 has no cycle. No
Jabran decision is contradicted, so the RE-ASK list is empty. Most code facts hold. Six MEDIUM gaps remain: five need text fixes in
the draft, and one is a small security fix in user-service (L-2). None needs Jabran. When they are fixed, I re-check only the
changes. J-1 and J-2 go to Jabran after that READY (PRINCIPLES 12).

## Findings

### HIGH

None.

### MEDIUM

**M1. A branch can switch on a module whose items it then cannot create (fit break, RULES §3 level 3 and §8 arrangement 2).**
org lets a branch override turn a module **on** that the company has off: `EntitlementResolution.kt:294-297` says "it can
switch a module ON that the company has off". The draft resolves an area at company level only (§2.4, lines 180-182; §6 "Check
(step 4)"). Take a company with HRMS and PAYROLL whose warehouse branch gets INVENTORY by override or by a RULES §8
"addendum scoped to that branch". Its stock endpoints pass at that branch, but every item endpoint answers 403 `MODULE_NOT_ENABLED`
because none of the four modules is on at company level. That is stock without items, a dead end (product promise "no dead ends").
It fails closed, so nothing leaks.
*Fix (text):* compute an area as "on when any of its modules is on **at company level or at any branch of the company**". It is still
answered once per company and never per branch (items stay company data). Alternatively, org refuses a branch "on" for an area's
module when no area module is on at company level. Recommend the first, since the second makes a §8 addendum impossible. Add the case
to `EffectiveEntitlementsAreasTest` and to the fit table (row 1 and a franchise-addendum row).

**M2. The quick-add path in §2.2 and §6 differs from accepted ADR-018 §1 and §7.**
§2.2 (line 133) says "Quick add from a picker calls the owner's create with the owner's code". §6 (lines 399-405) has users
"pick it with the owner's read code on the owner's endpoint" and says "New pickers do not proxy". ADR-018 §1 (Accepted) instead
routes Sales and Purchasing quick add through the owner's **internal** edge on behalf of a person:
`POST /api/internal/accounts/receivables/customers` and `.../payables/suppliers`, with the person's `ACCOUNTS.CUSTOMER.CREATE` /
`.SUPPLIER.CREATE` checked by Accounts (ADR-018 §7). C-27 also lists "read suppliers and open items" for Purchasing
(`purchase-scope.md:97-98`), and B §7.19 lists customer reads (`sales-scope.md:103-105`). As written, a builder would read §6 as
forbidding the accepted ADR-018 path, or would treat ADR-018 as a second exception that is not listed.
*Fix (text):* §6 names the two allowed shapes. (a) The App calls the owner's human endpoint with the owner's code. (b) The user
module's service calls the owner's internal edge on behalf of a named person, and the owner checks that person's owner code
(ADR-018 §7, D-69 path). A **proxy** means only "the user module serves the owner's data under its own codes" (U2, HR
cost centres). Say whether the C-27 and B §7.19 supplier and customer **reads** are for document screens (shape b) or pickers.

**M3. "Use" needs an owner read code that self-service people do not hold.**
The draft has every user pick with the owner's **read** code (U1). Approved designs make the people who pick often self-service or
location staff. Project timesheets pick Accounts projects (App `hr-h2-h3.md:707-708`). Expense claims (`HRMS.EXPENSE_CLAIMS`, ADR-035)
and POS and counter staff pick items and customers. `ACCOUNTS.DIMENSIONS.READ` today sits only on Owner, Finance Manager,
Accountant, Accounts Viewer and Auditor (`V44__accounts_dimensions_codes.sql:5-8`). So every consultant who logs time would need an
Accounts code, granted one by one or put on Employee (SELF fit). The draft does not say which. This decides whether service and IT
companies (VISION §3 row 4) work out of the box.
*Fix (text):* add one rule. An owner may publish a **picker read**: id, code, name and active only, current values, no amounts. Its
read code is meant for wide grants, including SELF-fit and LOCATION-fit roles. The full read stays separate. Industry practice
supports this: BC dimensions, "everyone in your company can use them" (verified below). Name the first users: HR timesheets
(projects), ESS expenses (projects, cost centres), counter staff (items). Each owner's Define names its picker-read code.

**M4. The survey (§1) misses shared kinds that exist in approved documents.**
Each needs one owner and a kind in §1 and §3:
- **Work calendars and public holidays.** Owner HRMS (H3): "calendars, public holidays and company days off are owned and built by
  H3" (BE `docs/api/hrms-v2-h2.md:39`, H2-6 `:70`). Users: Payroll, Scheduling, Projects and Time, and FINANCE. ADR-022 spreads
  budgets by "working days" but this "waits for a holiday calendar" (`ADR-022-budget-control.md:98`). A Finance-only company has
  no HRMS, so it has no calendar. Proposed split: public holidays per country come from the pack (kind P); company calendars and
  days off belong to HRMS (kind O).
- **Budgets (ADR-022).** Owner FINANCE (`BUDGETS`, `EntitlementCatalog.kt:109`). Users: Purchasing (decisions 5 and 6),
  `SALES.SALES_BUDGET_CONTROL`, HR hiring and Expenses (ADR-022 stage 2, `:34`), and `PAYROLL.PERSONNEL_COST_BUDGET`
  (`EntitlementCatalog.kt:167`). A Payroll add-on that needs a Finance-owned record belongs in J-1 or J-2.
- **Fiscal years and periods (open and closed).** Owner FINANCE. Every machine poster depends on them: Payroll P2-14 "a machine
  post into a CLOSED or LOCKED month is refused" (`payroll-v2-p2.md:83`), and Inventory and Purchase accruals likewise.
- **Smaller ones, one line each:** fixed assets (FINANCE `FIXED_ASSETS`; Purchasing asset purchases), payment methods and tender
  types (Accounts B receipts, POS, Payroll `payment_accounts`), customer delivery addresses and contacts (Sales extension, E, SAL-1),
  and number series (kind C: each module's own, setup data, `building-blocks.md:345`).

**M5. Which codes are in ITEMS is not listed, and L-1 opens a door that §2.2 and §6 close.**
The contract says "Item **and category** codes" carry `entitlement_module = 'ITEMS'` (BE `docs/api/inventory.md:213`). The approved
J4 table has seven item and category codes plus `INVENTORY.CATEGORY_ACCOUNTS.UPDATE` and `INVENTORY.CATALOGUE.SHARE`
(`inv-0-plan.md` §3.4). The draft gives no list. `AreaCodesDatabaseTest` (§2.3, line 174) must then guess what an "approve, confirm,
reveal, limit or settings code" is.
- `CATEGORY_ACCOUNTS.UPDATE` (default posting accounts) matters most to a Finance-only company, yet it reads like a "settings" code.
- `CATALOGUE.SHARE` is under a feature (`GROUP_CATALOGUE`), so it must stay out.
- L-1 (lines 364-367) offers "named area settings" with a `SHARED` settings code. §2.2 (line 146) and §6 (line 431) say settings
  **never** travel.

*Fix (text):*
- §3's ITEMS row lists the exact codes in the area: `INVENTORY.ITEM.READ/CREATE/UPDATE/DEACTIVATE/IMPORT`,
  `INVENTORY.CATEGORY.CREATE/UPDATE/DEACTIVATE`, and `CATEGORY_ACCOUNTS.UPDATE`, stated as in or out. Recommend **in**: it is base
  data about Finance's own accounts, and only Owner and Finance Manager hold it.
- Every other code is out.
- `AreaCodesDatabaseTest` pins that list, not a word heuristic.
- Settle L-1 in §6's wording (my view below).

**M6. L-2 is not where the draft says, and the real gap fails open (security).** Details under "Views on L-1 and L-2". The §2.5 row
(line 206) and L-2 (lines 368-369) say role editing treats an unknown answer as entitled. In fact role editing fails **closed**, with
the wrong error. The one path that fails **open** is invitation Extras. *Fix:* a small BE RISK fix slice (below) before INV-1, and
correct the §2.5 row.

### LOW

- **L1.** §1 App bullet (lines 99-101) says "`INVENTORY.ITEM.READ` falls under Inventory". At App develop there is no
  `NeoModule.Inventory` (`NeoPermission.kt:6-19`), and `toModule` has no `INVENTORY` (`AuthSessionMapper.kt:406-417`). So the code is
  **dropped** (`:420-422`), as `inv-0-define.md:875` says. The conclusion, that the App needs the area gate, is unchanged.
- **L2.** Row 4 (line 46) writes `DIMENSIONS.READ`. The code is `ACCOUNTS.DIMENSIONS.READ` (`V44:20`, `AccountsPermissions.kt:148`).
- **L3.** K6 (lines 340-342), "Resolved already", holds at plan level only. The catalogue still has `CUSTOMER_RECORDS` and
  "Supplier records and portal" (`EntitlementCatalog.kt:204`, `:213`). The module descriptions also claim parties: PURCHASING
  "... and supplier records", SALES "... and customer records" (`:31-32`). Write it as "decided, pending in code" (Sales L3, Purchase
  item 12), and add the two descriptions to the rename.
- **L4.** An area code must never be a module code (`CatalogModel.kt:141`). The `PROJECTS` area in fit row 4 (line 378) would
  clash with a future PROJECTS module (ADR-021 Q3). Add the rule "areas are named for the data, never for a module" (e.g.
  `PROJECT_LIST`).
- **L5.** §6 (line 448) lists `AreaEntitlementTest`, which exists at `shared/neoerp-security/src/test/...`. §2.3's table omits it.
  Align the two lists.
- **L6.** "SALES-only company" (`sales-scope.md:260`, DL2) and "PURCHASING-only company" (`purchase-scope.md:94`;
  `inv-0-plan.md:237`, `:249`) mean "without Inventory". If J-1 is yes, those lines read "without Inventory". Name this in J-1's
  "Effect".
- **L7 (outside this ADR; backlog).** `PAYROLL.PAY_COST_SPLIT` (`EntitlementCatalog.kt:171`) is released by default, but no
  payroll-service code names it (`git grep` empty). An add-on that can be switched on but does nothing breaks the `released` rule
  (`CatalogModel.kt:55-57`). It also depends on FINANCE cost centres (J-2). Backlog row: `released = false` until built.
- **L8.** AREA-1 "after LOC-AUTHZ" (line 251) is only a merge order: both touch `shared/neoerp-security` and user-service tests.
  There is no functional dependency and no cycle. INV-0c seeds only `INVENTORY.SETTINGS.READ` (`inv-0-plan.md` §3.4: "each migration
  seeds only the codes its slice's endpoints check"). INV-0a does not touch the area start-up rule. Item codes arrive in INV-1. State
  the reason, so it is not read as a gate.
- **L9.** §2.4's "manage codes only on company-fit roles" holds for today's holders: all J4 item-manage holders are COMPANY fit
  (`V26__role_versions.sql:46-61`; `V27` Accountant `COMPANY`). Future branch-fit Sales or Purchase roles (buyer, counter clerk)
  therefore cannot quick-add an item. Add one sentence so the SAL-1 and PUR-1 role tables follow it.
- **L10.** §2.7 item 2 requires "holds the code". The App's `NeoPermission` is module plus actions (`NeoPermission.kt:30-33`).
  INV-1 App must gate on codes the session carries. Name the source the gate reads.

## Checks asked (1-8), in brief

1. **Kinds and owners.** Items: INVENTORY. Parties, cost centres, projects, free dimensions, tax, CoA, bank: FINANCE. Departments
   and employees: HRMS. Places: ORG. Persons: IAM. These match ADR-018 §1, ADR-021 D1, D-210 and the code. Missing kinds: M4.
2. **Codes.** Real: `ACCOUNTS.COST_CENTER.READ` (`AccountsPermissions.kt:35`), `ACCOUNTS.CUSTOMER/SUPPLIER.CREATE`,
   `ACCOUNTS.DIMENSIONS.READ` (L2). Planned with the right names: `INVENTORY.ITEM.*`, `INVENTORY.CATEGORY_ACCOUNTS.UPDATE`
   (`inventory.md:308-311`). `ITEMS` collides with no feature code. `codesUniquePerModule` (`ModuleFeatureCatalogTest.kt:72`) is
   untouched because areas carry no features, which fits D-209 3c. One future name clash: L4.
3. **Area exception.** Justified for ITEMS by scope decision 1 and D-210 item 4. The any-of rule has one source. Company level is
   right, except for the branch-on case (M1).
4. **Buildable.** `CatalogModule` is built only in `EntitlementCatalog.kt` (grep), so a required `areas` argument is a local change.
   `CatalogAreaTest` builds `CatalogArea` with `modules` and changes in AREA-1. The start-up check moves from "contains" to "owner"
   (`NeoErpSecurityStartupCheck.kt:208-212`). The bootstrap is typed (`AppBootstrapService.kt:200-202`), so AREA-2 also changes
   user-service's port, as §2.8 says. Order: correct, no cycle (L8).
5. **Fit.** Service and IT: works with FINANCE, with M3 as the gap. Back-office only: works, and the API rule is deferred to the
   public API ADR. Franchise with its own agreement (§8 arrangement 3): it is its own company, so this works. §8 arrangement 2
   (addendum at a branch): breaks (M1). Multi-company: per company, with `GROUP_CATALOGUE` as a feature (Finance-only groups cannot
   share, decided, `items-inventory-scope.md:1128`). Pakistan and the Nordics: no country splits the rule. PK per-country item fields
   (decision 19, FED) sit on the base record, so they work for Finance-only PK companies, as long as INV-1 does not class them as
   stock facets.
6. **Sources.** Four were fetched and hold (below). The rest are "Not verified".
7. **J-1, J-2, L-1, L-2.** See below.
8. **Jabran decisions.** Checked against Purchase §7.3 (2-6, 10, 17, 19, 20), Inventory J1-J5 (incl. J4's permission table),
   Sales J1-J10 (L-543), D-209 (C4, 3b, 3c) and D-210 (1-4). No contradiction.

## Views on L-1 and L-2

**L-1 (area settings for item numbering and units).** For INV-1, defaults are enough. Units come from the full pack list (UN/ECE),
and numbering is manual entry or one default automatic series per company. Inventory's settings writes come in slice 2 anyway
(`INVENTORY.SETTINGS.UPDATE`, slice 2, `inventory.md:306`). A Finance-only company will need its own item number series. That is
base-record setup, not stock settings. So the §6 text should allow it now, in one place:

- "settings codes stay with the owner, **except named base-record settings listed in the area's recorded decision**".
- When numbering and units become writable (INV-2 or later), split them from `INVENTORY.SETTINGS.UPDATE` into their own code.
- That code joins ITEMS only with a decision line. It widens decision 1 slightly, so it is shown to Jabran as information, not asked.
- Stock settings (`SETTINGS.UPDATE` default locations, `VALUATION_SETTINGS.UPDATE`) never travel.

**L-2 (unknown org answer in user-service).** It is a security finding, MEDIUM. It should be fixed now, in a small BE RISK slice that
merges before INV-1. INV-1 brings the first area manage codes, and with them the first codes a Finance-only company can grant
through an area. Facts at BE develop:
- `EffectiveAccess.kt:118-119`, `:128`: `entitledModules == null` means entitled.
- `OrgModuleAccessClient.kt:70-93`: every failure (no token, timeout, 5xx) becomes `emptyList()`, so "could not ask" looks like
  "nothing is on".
- Role writes (`RoleService.kt:909-916`, `:938-940`) and Extras on memberships (`AccessChangeService.kt:208`, `:468`, `:1123-1124`)
  therefore fail **closed**, but with a misleading 422 `MODULE_NOT_ENTITLED` instead of 503.
- The access grid and preview (`MembershipAccessService.kt:222-224`, `AccessPreviewService.kt:202-205`) show every commercial code as
  "not entitled" during an outage. That is misleading, but not a leak.
- **Fails open:** `OnboardingService.kt:1217-1227` turns the empty list into `null` (`.takeIf { it.isNotEmpty() }`, `:1223`). So
  invitation Extras for modules the company has not bought are **accepted** while org is unreachable. The inviter is still limited
  to their own rights (`judgePlace`, `:239`). No data is reachable now, because each service's `EntitlementGate` re-checks per
  request and fails closed. But the stored Extra goes live the day the module is bought, which bypasses the ADR-014 rule at
  `RoleService.kt:903-907`.

Fix:
1. The adapter returns "no answer" (null or a thrown error), distinct from an answer.
2. Every user-service **write** answers 503 `ORG_UNAVAILABLE` when the answer is unknown.
3. Reads show "unknown", not "not entitled".
4. `isModuleEntitled` gets no `null → true` branch for writes.
5. A regression test, old FAIL / new PASS, on the invitation path.

## J-1 and J-2: phrasing notes

**J-1** (lines 349-358). The recommendation and the effect are present. Before it goes to Jabran:
- Ask it in plain words, without `needs`, catalogue rows or "409". For example: "Should the system refuse an agreement that sells
  Sales or Purchasing without Accounts, Payroll without HR, or Manufacturing without Inventory?"
- Give one line of reason per pair. VISION §3 already sells back-office customers "HR, Payroll, Accounts and invoicing/purchasing"
  together, which supports "Sales and Purchasing need Accounts".
- Say it does not change the decided "when can it be sold" answers (INV-0 J1, Sales J1b, Purchase J1).
- Say what happens when a needed module is **removed**: refused, or the dependant stays read-only (RULES §4).
- Say whether Super Admin may override with a reason, as for the soft ceiling (RULES §4).
- Say that the rule also applies at branch level: a branch cannot have Sales on with Accounts off.
- Name the L6 wording fix.
- Add the effect on existing data: today no real agreement can include INVENTORY, SALES or PURCHASING (all unimplemented,
  `EntitlementCatalog.kt:30-33`). PAYROLL-without-HRMS agreements in demo or dev data are not verified.

**J-2** (lines 359-363). This is plain enough, and "keep no now" is a fair recommendation. It hides two facts Jabran needs:
- The catalogue already sells Payroll add-ons that need Finance-owned data: `PAY_COST_SPLIT` (cost centres, `:171`) and
  `PERSONNEL_COST_BUDGET` (budgets, `:167`). Under "no", an HR+Payroll company could buy them and get nothing. So "no" should come
  with "those add-ons need Accounts", or move into J-1.
- VISION §3(b) back-office customers keep their books elsewhere. Payroll journal exports to outside books are normally split by
  cost centre. Say that a "no" leaves those exports without cost centres until the Payroll export slice asks again.

## RE-ASK list

Empty. No finding contradicts Purchase §7.3, Inventory J1-J5, Sales J1-J10, D-209 or D-210.

## Industry sources: checked 2026-12-17

Fetched; the quotes hold:
- BC licensing (learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/deployment/licensing): "Entitlements always have
  higher priority over permissions."
- BC dimensions (learn.microsoft.com/en-us/dynamics365/business-central/finance-dimensions): "everyone in your company can use them".
- D365 SCM product information (learn.microsoft.com/en-us/dynamics365/supply-chain/pim/product-information): "Released products are
  products that you release to a specific legal entity."
- D365 Finance financial dimensions (learn.microsoft.com/en-us/dynamics365/finance/general-ledger/financial-dimensions): "custom
  dimensions are always shared across legal entities". The same page says entity-backed dimension values are changed "from the
  source entity", which supports "one owner per dimension".

## Not verified

- The BC Team Member licensing guidance quotes (microsoft.com/licensing), SAP help pages (`B_BUPA_RLT`, `F_KNA1_APP`, material
  master), NetSuite `section_N276948`, and the Visma.net project and overview pages. I did not fetch them.
- How the H3 timesheet project picker and ESS expense pickers are authorised (which code they read). This affects M3.
- Whether dev or demo data holds agreements with PAYROLL and without HRMS (J-1 effect).
- LOC-AUTHZ's final diff, which is not merged. L8 assumes it touches `shared/neoerp-security` and user-service authz, as L-574 says.
- ADR-035 draft line citations (`:28-34`, §7, §9, §12). I did not re-read them.
- Whether any HR, Payroll or ESS screen already reads calendars or budgets across modules in code (M4 rests on the docs cited).

## Re-check v2.1 (draft at `a67e547e`, 2026-12-17)

I re-checked only the sections in the draft's "Revision 2.1" table, plus J-1 and J-2 (§5.3). Code was re-read where a fix depends on
it, at the same SHAs (BE `c4ca5cd6`, App `40e8525cc`). The two clean v2 parts were spot-checked and still hold: the start-up owner rule
(AREA-1) and the order with no cycle.

| Finding | Status | Evidence |
|---|---|---|
| M1 branch switches a module on | **Closed** | §2.4, §2.7 item 1 and §6 "Check" say "company level or any branch, one answer per company". org already resolves every branch of a company in one pass (`EntitlementService.kt:90-108`: overrides by company, then a `resolvedBranches` loop through `EntitlementResolver.resolve`), so AREA-2 can compute the area from data it already loads. The library and user-service read org's answer. Fail-closed row added: 503 when the area or its branch part is missing. See N1 and N2. |
| M2 quick-add shapes | **Closed** | §2.2 names shapes (a) and (b); §6 matches ADR-018 §1/§7; "proxy" now means only U2. |
| M3 picker read | **Closed** | `<OWNER>.<RECORD>.PICK`: id, code, name and active; current values; no amounts. **No clash:** no `.PICK` permission exists at BE develop (`git grep` empty). `codesUniquePerModule` checks **feature** codes only, and PICK is a permission action. Unknown action words default to P1 (`PrivilegeClasses.kt:101-110`), so the Employee (SELF) role may hold PICK; only P3 is barred there (`RoleService` `requireNoAdminCodesOnSelfService`). The App reads raw codes (`NeoShellHelpers.kt:385-388`), so PICK is not lost in `NeoPermission`. See N3 and N4. |
| M4 survey gaps | **Closed** | Rows 18-24 added. Each has one owner and a kind; holidays are split into pack (P) and company calendars owned by HRMS (O). |
| M5 exact ITEMS codes; L-1 | **Closed** | §3 lists every code in the area. `CATEGORY_ACCOUNTS.UPDATE` is in, which fits J4 (only Owner and Finance Manager hold it). `CATALOGUE.SHARE` and the settings codes are out. `CatalogArea.codes` is the one source, and `AreaCodesDatabaseTest` pins it both ways. K9 settles L-1 as I proposed. See N5. |
| M6 / L-2 | **Closed for this ADR** | Facts corrected (§1, §2.5). The fix is the separate RISK slice ORG-FAILCLOSED (`docs/backlog.md:1280`), which merges after LOC-AUTHZ and before INV-1. |
| L1-L10 | **Closed** | Each is as the table says. L7 is backlog row `docs/backlog.md:1277`. L8 gives the full order LOC-AUTHZ → AREA-1 → AREA-2 → INV-1. L10 cites the right App lines. |

**J-1 and J-2.** Jabran can answer both as written, and each has a recommendation:
- J-1 has a plain-words version, one reason per pair, and the removal, Super Admin, branch, existing-data and "does not change"
  lines. It also says what follows from yes and from no.
- J-2 states today's approved "no", the two add-ons already sold and the outside-books export, and recommends "no for now"
  with those add-ons needing Accounts.
- J-1's single "yes" also accepts the Super Admin override and the branch rule. That is acceptable as the recommended defaults.

**New LOWs.** None blocks READY. Fold each into the named slice; no re-check needed:
- **N1 (AREA-2).** `EntitlementRuleArchitectureTest` must also fail if the security library or user-service still call
  `modulesSatisfying` for an area after AREA-2. Each calls it today (`EntitlementGate.kt:94-95`, `EffectiveAccess.kt:130`). A
  company-only copy left behind would disagree with org at branches and reopen M1.
- **N2 (AREA-2).** "Any branch" must use the branch's **effective** answer, which accounts for status, not the stored override. An
  inactive branch (`EntitlementService.kt:101` `active`) or a suspended company never turns an area on. Add this case to
  `EffectiveEntitlementsAreasTest`.
- **N3 (AREA-1 or INV-1 docs).** Add `PICK` to the named actions in `permission-actions.md` "The standard". Keep it apart from
  warehouse picking (Sales DL3 pick lists, `sales-scope.md:261`): those codes use a record word (e.g. `…PICK_LIST.…`), never the bare
  action `PICK`.
- **N4 (each owner's Define).** A picker read takes only a text query and paging, with no filter on fields it does not return. A
  document line's other fields (unit, price, tax class) come from the user module's service through the owner's machine read, never
  by widening PICK.
- **N5 (first FINANCE-owned area only).** `CatalogAreaTest`'s owner-prefix check needs the prefix map (ACCOUNTS → FINANCE,
  HR → HRMS), which lives in user-service today (`ModuleCodes.kt`). ITEMS (INVENTORY → INVENTORY) is not affected.

**RE-ASK:** still empty.

### Final verdict: READY

J-1 and J-2 may go to Jabran.
