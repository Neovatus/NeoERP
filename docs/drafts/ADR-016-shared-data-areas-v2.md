# ADR-016 amendment v2: shared data across modules (areas), one rule for the whole system

**Status: Draft v2 for Jabran (2026-12-17).** It replaces the text of "Amendment 2026-12-17 (INV-0b)" in BE
`docs/adr/ADR-016-security-model-and-scopes.md` (lines 201-221 at BE `origin/develop` `c4ca5cd6c`). The new text is in §6.
Jabran accepted the direction and asked: "do it again considering all, open-ended as it is not limited". Written by the
system architect seat. Read only: BE `origin/develop` `c4ca5cd6c`, App `develop` `40e8525cc`, workspace `master`
`289d7e3e`. Follows [PRINCIPLES](../PRINCIPLES.md) 10, 11 and 12, [RULES](../domain/RULES.md) and [VISION](../VISION.md).

In this page `cat/` = `shared/entitlement-catalog/src/main/kotlin/com/neovatus/entitlement/catalog/`, `sec/` =
`shared/neoerp-security/src/main/kotlin/com/neovatus/security/web/`, `usr/` = `services/user-service/src/main/kotlin/com/neovatus/user/`.
Unless a line says otherwise, `file:line` is BE at `c4ca5cd6c`.

**Revision 2.1 (2026-12-17), after the old-Mac cross-lead verdict GAPS** (`docs/agents/adr-016-v2/verdict-oldmac.md`:
0 HIGH, 6 MEDIUM, 10 LOW, RE-ASK empty). The old Mac re-checks only these changes:

| Finding | What changed | Sections |
|---|---|---|
| M1 branch switches a module on | An area is on when any of its modules is on **at company level or at any branch**. It is still answered once per company. org works it out; the library and user-service read org's answer | §0, §2.3 (`EffectiveEntitlementsAreasTest`), §2.4, §2.5, §2.7 item 1, §2.8, §5.2 K10, §5.4 rows 1 and 1b, §6 "Check", §7 |
| M2 quick add through Accounts' internal edge | Two allowed shapes are named: (a) the owner's own endpoint; (b) the user module's service calling the owner's internal edge on behalf of a named person (ADR-018 §1, §7). "Proxy" now means only U2 | §2.1, §2.2, §2.7 item 4, §5.2 K8, §6 |
| M3 picker read | An owner may publish a **picker read** (id, code, name, active; current values; no amounts) with its own `….PICK` code, meant for wide grants including self-service and location roles | §0, §2.1, §2.2, §2.3, §3, §5.4 row 4, §6 |
| M4 survey gaps | Rows 18-24 added: work calendars and holidays, budgets, fiscal years and periods, fixed assets, payment methods and tender types, addresses and contacts, number series | §1, §3 |
| M5 exact ITEMS codes; L-1 | ITEMS lists its exact codes. `CATEGORY_ACCOUNTS.UPDATE` is **in**; `CATALOGUE.SHARE` is **out**. L-1 is settled the old Mac's way: defaults for INV-1; §6 allows "named base-record settings listed in the area's decision" | §2.2, §2.3, §3, §5.2 K9, §5.3 (L-1 removed), §6 |
| M6 / L-2 | Decided outside this ADR: a separate user-service fail-closed RISK slice (new Mac; after LOC-AUTHZ, before INV-1). Facts corrected; removed from the open questions | §1, §2.5, §2.8, §5.3 |
| L1 | The App **drops** `INVENTORY.*` codes (no `NeoModule.Inventory`); it does not put them under Inventory | §1 |
| L2 | `ACCOUNTS.DIMENSIONS.READ` | §1 row 4 |
| L3 | K6 is "decided, pending in code"; the two module descriptions are added to the rename | §5.2 K6 |
| L4 | Areas are named for the data, never for a module (`PROJECT_LIST`, not `PROJECTS`) | §2.3, §3, §5.4 row 4 |
| L5 | `AreaEntitlementTest` is in the §2.3 test list | §2.3 |
| L6 | The "SALES-only" and "PURCHASING-only" wording is named in J-1's effect | §5.3 J-1 |
| L7 | `PAY_COST_SPLIT` is released but not built: a backlog row for the lead (outside this ADR) | §5.3 J-2 note |
| L8 | AREA-1 after LOC-AUTHZ is a merge order only | §2.8 |
| L9 | Future branch-fit Sales and Purchase roles cannot quick-add items | §2.4 |
| L10 | The App gate reads codes from the session's raw code list, not from `NeoPermission` | §2.7 item 2 |
| J-1, J-2 | Rewritten per the verdict's phrasing notes, each with a plain-words version for Jabran | §5.3 |

---

## 0. The answer in brief

- **Every piece of shared data has exactly one owner module.** The owner's service keeps it. Only the owner's codes
  and screens change it. Other modules **use** it: they pick it on their own documents, check it when saving, and may
  keep a display cache. This is ADR-021 D2 ("one owner per dimension; others hold ids only") and ADR-018 §3 (extension
  tables, no copies), made the rule for all shared data.
- **An area is the exception.** Jabran can decide that companies **without** the owner module must still use the data
  (and sometimes keep it). Only then is it an area. Today that applies to items alone (Items scope decision 1). With an
  area, the owner's own endpoints stay reachable when any of the area's modules is on, at company level or at any
  branch. It is answered once per company.
- **Picking is open to wide roles.** An owner may publish a **picker read** (id, code, name, active) under its own
  `….PICK` code. Self-service and location roles may hold that code without seeing the full record.
- **Open-ended.** Every catalogue module, now and in future, states which areas it uses, or "none". An area names its
  owner and says whether keeping the data is shared. Areas are **built** from those statements and never typed a
  second time. Automatic tests fail a module with no statement and an area whose owner is not one of its modules. Four
  more checks are named in §2.3.
- **Proposed area list now: `ITEMS` only.** Owner INVENTORY; used by FINANCE, SALES and PURCHASING; keeping items is
  shared by decision 1. `PARTIES` and `DIMENSIONS` are **not** areas now. Each hangs on one product question for
  Jabran (§5.3, J-1 and J-2).
- **The App never works out an area for itself.** The entitlement answer it already reads gains `areas[]`. Shared
  screens and pickers show when the person holds the code **and** the area is on.

---

## 1. Survey: data that more than one module uses (facts)

"Owner" means the module whose service holds the records and whose codes change them. "Users" means modules that pick
or read the data on their own records. A **(plan)** marks a use that is decided or drafted but not built.

| # | Data | Owner (service) | Users today | Users in the plans | Source |
|---|---|---|---|---|---|
| 1 | **Items and item categories** | INVENTORY (inventory-service) | none yet (no item endpoint; the allow-list is empty, `architecture-tests/.../AreaEndpointAllowListArchitectureTest.kt:29`) | FINANCE (Accounts B/C lines read items from a display cache; Finance-only companies keep non-stock and service items), SALES, PURCHASING (plan); MANUFACTURING (plan, unbuilt module) | ADR-018 `:33`, amendment item 4 `:158`; D-210 (`.review-channel/lead-decisions.md:1253-1257`); `docs/drafts/items-inventory-scope.md:870-880` (decision 1); `docs/api/inventory.md:202-233`, `:308-311`; `cat/EntitlementCatalog.kt:230-236` |
| 2 | **Customers and suppliers (parties), with payment terms and party bank details** | FINANCE (Accounts B/C, accounts-service) | FINANCE | SALES and PURCHASING pick them ("Their party pickers call Accounts", ADR-018 `:119`) and quick-add them with the person's `ACCOUNTS.CUSTOMER.CREATE` / `.SUPPLIER.CREATE` (ADR-018 `:25-26`, `:92`). Sales and Purchasing keep only extension rows (ADR-018 `:53-59`). Payment terms stay on the Accounts record (`:59`; column `payment_terms_days`, accounts `V26__b_receivables.sql:67`, `V31__c_payables.sql:63`). Bank details are Accounts' only (`:61-63`). HR agency worker linked to the agency supplier (ADR-035 draft §1) | ADR-018 §1-§4 |
| 3 | **Cost centres** | FINANCE (accounts `V6__a0_baseline.sql:300`) | FINANCE; ORG names the branch default through `GET /api/accounts/cost-centres` and needs `ACCOUNTS.COST_CENTER.READ` (`docs/api/app-flows/accounts-branch-default.md:30`); HRMS checks job cost centres through a machine read (`docs/api/hrms-v2-h1.md:834`) and has **its own picker read** `GET /cost-centres` under HR codes (`:474`). Null until Accounts has values (`:142`, H1-10) | PAYROLL cost splits (`PAY_COST_SPLIT`, `cat/EntitlementCatalog.kt:171`); every money line (ADR-021 D3) | ADR-021 D1 (`:42`), D2 (`:49-55`) |
| 4 | **Projects** | FINANCE for now (accounts `V60__sb2d_dimension_storage.sql:35`). A Projects and Time module takes them over later "with the same ids" (ADR-021 Q3, `:224`) | FINANCE (`GET /api/accounts/projects`, `ACCOUNTS.DIMENSIONS.READ`, `docs/api/accounts-a0.md:1163`; the code is held only by Owner, Finance Manager, Accountant, Accounts Viewer and Auditor, user `V44__accounts_dimensions_codes.sql:5-8`, `:20`) | HRMS project timesheets: "Needs Accounts … an HR-only company gets no project mode" (App `docs/design/specs/hr-h2-h3.md:707-708`); PAYROLL cost per project; INVENTORY project issue (`inventory.md:316`, "project issue"); PURCHASING and SALES lines (ADR-021 D3); Projects and Time (ADR-035 draft `:28-34`) | ADR-021 D1 (`:43`), Q3 |
| 5 | **Departments** | HRMS (ADR-021 D1 `:41`) | HRMS | money lines carry `departmentId` (ADR-021 D3); Accounts allocations "Department … after HR" (App `accounts-allocations.md:234`) | ADR-021 |
| 6 | **Company free dimensions** | FINANCE (accounts `V60…:69`; feature `FINANCE.FREE_DIMENSIONS`, add-on, `cat/EntitlementCatalog.kt:107`) | FINANCE | all money lines (ADR-021 D3, D7) | ADR-021 D7 |
| 7 | **Employees (HR records)** | HRMS | PAYROLL by machine read (`hr.employee-facts.sensitive.read`, `hrms-v2-h1.md:883`) and its own employee list (`PAY_EMPLOYEE_LIST`, `cat/EntitlementCatalog.kt:164`) | Projects and Time, Scheduling read people and hours (ADR-035 draft `:28-34`) | ADR-035 draft §12 |
| 8 | **Persons (IAM users) on documents** | IAM (platform, user-service) | every module stores `<act>_by_user_id` plus the name (`inventory.md:283-293`, G12; PERSON-ID-SHARED) | the same | ADR-016 ID-1 amendment |
| 9 | **Organisation places: company, branch, warehouse or stock location** | ORG (platform, org-service: "Company, branch, and warehouse management", `cat/EntitlementCatalog.kt:23`) | all modules, through memberships and Org facts | all | RULES §3, §6; ADR-021 D1 `:36-40` |
| 10 | **Currency list, unit list, country lists, tax-code templates** | pack reference data, written by migrations and packs and never at run time (accounts `V6__a0_baseline.sql:20-32` currencies, `:106` tax_code_templates; units `packs/2026.2/units-of-measure.csv`, `items-inventory-scope.md:561-564`) | FINANCE, PAYROLL (own `payroll_ref` pack tables) | items (base unit from the same UN/ECE list) | ADR-010 |
| 11 | **A company's tax codes and exchange rates** | FINANCE (`V6…:219` tax_codes; `exchange_rate` per journal line, `docs/api/accounts-a1.md:267`; `FINANCE.MULTI_CURRENCY`, `:72`) | FINANCE | SALES and PURCHASING lines, through Accounts B/C documents (ADR-018 §1) | ADR-018, ADR-010 |
| 12 | **The company's own bank accounts** | FINANCE: bank accounts are chart accounts (`ar_receipts.bank_account_id` → `accounts.accounts`, `V26…:176`) | FINANCE | PAYROLL keeps its own `payment_accounts` (formats, bank test) with an optional link `accounts_bank_account_id` (`docs/api/payroll-v2-p3.md:158`) | — |
| 13 | **Chart of accounts and account roles** | FINANCE | PAYROLL by machine read of role accounts (ADR-021 D6 `:130`) | Inventory category accounts (`INVENTORY.CATEGORY_ACCOUNTS.UPDATE`, `inventory.md:311`); items' default accounts | ADR-018, ADR-021 |
| 14 | **Price lists and discounts** | SALES (`SALES.PRICE_LISTS_DISCOUNTS`, `cat/EntitlementCatalog.kt:205`); supplier prices are PURCHASING's (ADR-018 `:55`) | — | Sales only; items carry a base price (decision 1) | ADR-018 §8 `:100` |
| 15 | **Documents and attachments** | a **shared component** (`shared/file-store`, ADR-020). Each module stores its own files under its own feature: `FINANCE.ATTACHMENTS` (`:89`), `HRMS.DOCUMENT_VAULT` (`:129`) | each module for its own records | the same | ADR-020 |
| 16 | **Approvals and approval limits** | a **shared component** (`shared/approval-model`; D-209 C4: "one shared part … runs inside each service"). Each module has its own kinds, approve codes and feature: `FINANCE.APPROVAL_LIMITS` (`:113`), `INVENTORY.STOCK_APPROVAL_LIMITS` (`:195`), `SALES.SALES_APPROVAL_LIMITS` (D-209 3b-3c) | FINANCE | INVENTORY, PURCHASING, SALES | D-209 (`lead-decisions.md:1235-1251`) |
| 17 | **The request inbox (workflow items)** | platform (audit-service `workflow_items`, `V3__workflow_items.sql:1`; RULES §15 "Requests are one inbox") | HRMS, PAYROLL | all | RULES §15 |
| 18 | **Work calendars and public holidays** | Split. **Public holidays per country** come from the country pack (kind P). **Company work calendars and company days off** belong to HRMS: "calendars, public holidays and company days off are owned and built by H3" (`docs/api/hrms-v2-h2.md:39`, H2-6) | HRMS | PAYROLL, Scheduling, Projects and Time; FINANCE budget spreading by "working days … waits for a holiday calendar" (`docs/adr/ADR-022-budget-control.md:98`). A Finance-only company has no HRMS, so it gets the pack's holidays only | ADR-022, hrms-v2-h2 |
| 19 | **Budgets** | FINANCE (`FINANCE.BUDGETS`, add-on, `cat/EntitlementCatalog.kt:109`; ADR-022) | FINANCE | PURCHASING (Purchase decisions 5, 6), `SALES.SALES_BUDGET_CONTROL` (`:206`), HR hiring and Expenses ("Stage 2 … for Purchasing, HR hiring and Expenses", ADR-022 `:34`), `PAYROLL.PERSONNEL_COST_BUDGET` (`:167`) | ADR-022 |
| 20 | **Fiscal years and periods (open, closed, locked)** | FINANCE | FINANCE | every machine poster: "A machine post into a CLOSED or LOCKED month is refused" (`docs/api/payroll-v2-p2.md:83`, P2-14); Inventory and Purchase accruals the same | ADR-005, A1 |
| 21 | **Fixed assets** | FINANCE (`FINANCE.FIXED_ASSETS`, add-on, unreleased, `cat/EntitlementCatalog.kt:111`) | — | PURCHASING asset purchases (plan) | — |
| 22 | **Payment methods and tender types** | FINANCE for receipt and payment methods (Accounts B receipts; `bank_account_id`, `V26…:121`). POS tenders map to them (POS Define; proposed facet E). Payroll's payment formats are payroll's own facet (`payroll-v2-p3.md:158`) | FINANCE, PAYROLL | SALES POS (plan) | ADR-018 §1 |
| 23 | **Addresses and contacts** | The legal and invoice address is on the Accounts party record (ADR-018 §3, "no copies of name, legal name, address …", `:57`). Customer delivery addresses and contacts are a Sales extension (E, SAL-1; ADR-018 `:55` "delivery addresses") | FINANCE | SALES, PURCHASING | ADR-018 §3 |
| 24 | **Number series** | kind C: each module numbers its own documents. Setup data, never quick-added (`building-blocks.md:344`) | each module | each module | — |

**Patterns already in the code (facts):**

- **U1, the owner's read used directly.** The App calls the owner's human endpoint with the owner's read code. Example:
  the ORG screen names a branch's default cost centre from `GET /api/accounts/cost-centres` with
  `ACCOUNTS.COST_CENTER.READ` (`accounts-branch-default.md:30`).
- **U2, a proxy read in the user module.** hr-service serves its own `GET /cost-centres` under HR codes and reads
  Accounts with a machine scope (`hrms-v2-h1.md:474`, `:834`). This is the only proxy picker found.
- **U3, an area.** Built in INV-0b and not used by any endpoint yet. The owner's endpoint passes when any module of the
  area is on (`sec/authz/ServiceAuthorization.kt:116-118`; `sec/entitlement/EntitlementGate.kt:87-104`).
- **V, check on save.** The user module checks ids through the owner's machine read (ADR-021 D2.5) or internal edge
  (ADR-018 §7).
- **B, the owner's internal edge on behalf of a person (accepted ADR-018 §1, §7).** Sales and Purchasing quick-add a
  customer or supplier through `POST /api/internal/accounts/receivables/customers` / `…/payables/suppliers`. Accounts
  checks the named person's `ACCOUNTS.CUSTOMER.CREATE` / `.SUPPLIER.CREATE` (D-69). Purchase C-27 and Sales B §7.19
  also list supplier and customer reads on that edge (`docs/drafts/purchase-scope.md:97-98`, `sales-scope.md:103-105`).
- **C, display cache.** A cache refreshed from the owner's events (ADR-018 `:57`, ADR-021 D2.3, D-210 item 3).
- **E, extension or facet rows.** A module's own fields about another module's master, keyed by its id (ADR-018 §3;
  payroll `payment_accounts.accounts_bank_account_id`).
- **"No owner, no values."** When the owner module is off, the field is not offered. The screen says what is needed:
  "Project timesheets need Accounts for the project list" (`hr-h2-h3.md:708`). A cost centre stays null until Accounts
  has values (H1-10).
- **Pickers manage nothing at the user module.** Quick add uses "the record's existing create call, rights …". Setup
  data (chart accounts, tax codes, currencies, bank accounts) is never quick-added: the picker shows "Not found. Add it
  in ‹place›" to holders of the right (App `docs/design/specs/building-blocks.md:343-346`; `hr-h1.md:88`).

**What the code does about areas today (facts):**

- `CatalogArea(areaCode, displayName, modules)` has **no owner** and no rule about keeping the data
  (`cat/CatalogModel.kt:104-115`). `CatalogAreas` checks that areas are unique, that every area module exists, and
  that an area code is never a module code (`:122-147`).
- `CatalogModule` has **no statement of the areas it uses** (`cat/CatalogModel.kt:29-40`). ITEMS lists its four
  modules by hand (`cat/EntitlementCatalog.kt:233`).
- At start-up an area endpoint is accepted on **any** service whose module is in the area
  (`sec/NeoErpSecurityStartupCheck.kt:207-212`). Only the hand-kept allow-list stops accounts-service, which is in
  ITEMS, from naming `ITEMS` (`AreaEndpointAllowListArchitectureTest.kt:7-11`).
- Code naming is not consistent. Item codes are `INVENTORY.ITEM.*` with `module = entitlement_module = 'ITEMS'`
  (`inventory.md:213-214`, `:308-311`). The LOC-AUTHZ gate text counts `ITEMS.*` by prefix (`inventory.md:263`).
- user-service has one any-of rule (`usr/application/service/rbac/access/EffectiveAccess.kt:127-131`). The verdict
  corrected what an unknown org answer does (M6, re-read for the old Mac):
  - the org client turns every failure into an empty list (`OrgModuleAccessClient.kt:70-93`);
  - role writes and membership Extras therefore fail **closed**, but with a misleading 422 `MODULE_NOT_ENTITLED`;
  - grids show every commercial code as "not entitled" during an outage;
  - invitation Extras fail **open**, because `OnboardingService.kt:1217-1227` turns the empty list into `null`, which
    `EffectiveAccess.kt:118-119` reads as "entitled".

  No data is reachable that way: every service's gate re-checks and fails closed. But a stored Extra goes live the day
  the module is bought. The fix is a separate slice (§2.8).
- **App:** the modules switched on come from the explicit module codes the server sends
  (`composeApp/.../features/auth/data/mapper/AuthSessionMapper.kt:348-361`). The App's module for a permission is
  taken from the code's prefix (`:406-422`; `core/common/.../NeoModuleNames.kt:54-55`). Screens are gated by
  `module in session.enabledModules` (`composeApp/.../ui/shell/NeoShellHelpers.kt:390-393`). There is no
  `NeoModule.Inventory` (`NeoPermission.kt:6-19`) and `toModule` has no `INVENTORY`, so an `INVENTORY.ITEM.*` code is
  **dropped** (`AuthSessionMapper.kt:420-422`; `inv-0-define.md:875`). INV-1 App plans to add Inventory by prefix.
  Either way, **a Finance-only company would not see item screens the server allows**. A second copy of
  the module filter, by prefix, lives in `composeApp/.../people/presentation/CompanyRoleAccess.kt:30-37` (by
  `git grep`, only tests call it). The entitlement answer has **no areas** (`docs/api/org-entitlements-effective.md`
  §2; bootstrap passes org's answer on, `usr/application/service/app/bootstrap/AppBootstrapService.kt:201-202`).
- **Agreements:** nobody can switch on a module the backend cannot serve (409 `MODULE_NOT_IMPLEMENTED`, org
  `EntitlementService.kt:520-525`). INV-G1: no real agreement may include a module whose base features are not released
  (`docs/operations/hosting-and-go-live-requirements.md:190`). There is **no rule on which modules need which**. By
  `git grep` in org-service and the catalogue, no "needs" or "requires" exists, and payroll's notes mention "a payroll
  company without HRMS" (`docs/agents/payroll-p1/done-s15.md:319`).
- **A branch can switch a module on that the company has off.** "A branch override may go either way: it can switch
  a module ON that the company has off" (org `domain/model/entitlement/EntitlementResolution.kt:294-297`; RULES §8
  arrangement 2, an addendum scoped to a branch). `checkArea` reads company level only (`EntitlementGate.kt:94`).

---

## 2. The rule, decided once at the source (PRINCIPLES 11)

### 2.1 Five kinds of shared data, one sorting question

Every new kind of shared data is sorted at a module's Define step, with this order of questions:

| Kind | Test | What follows | Examples |
|---|---|---|---|
| **P: platform data** | Every company needs it, whatever it bought | Always on; never an area. Rights come from memberships and ORG/IAM codes (RULES §3, §6) | org places, persons, company facts, the request inbox, pack reference lists (currencies, units, countries, tax templates) |
| **C: shared component, each module's own data** | Same behaviour, but each module's records are its own | A library or pattern in one place (PRINCIPLES 10). Data, codes, features and approval kinds stay with each module. Never an area | approvals and limits (D-209), attachments and file store (ADR-020), document output, events (ADR-019) |
| **E: facet (extension) of another module's master** | It describes another module's record | Owned by the facet's module, keyed by the master's id, with no copies (ADR-018 §3). A facet's module must be on to change it | Sales customer terms, Purchasing lead times, payroll payment formats per bank account, **stock fields of an item** (stock kind, batch and serial, valuation) |
| **O: one-owner master** | Users can only use it while the owner module is on (by a "needs" rule, J-1, or by "no owner, no values") | Owner's endpoints and codes. Users pick with the owner's **picker read** or **read** code, in one of the two allowed shapes (§2.2). Save checked by machine read (V); display cache allowed (C). With the owner off the field is not offered and the screen says what is needed | parties, cost centres, projects (now), departments, free dimensions, tax codes, chart of accounts, company bank accounts, price lists, employees, company calendars, budgets, fiscal periods, fixed assets, payment methods |
| **A: area master** | Jabran decided that companies **without** the owner module use it (and maybe keep it) | Owner's endpoints name the area (U3). Everything else as in O | **items** (decision 1) |

A **proxy** means only U2: the user module serves the owner's data under its own codes. It is not used for new work,
because the same search, status and validity rules would then live in two services (PRINCIPLES 10, DRY of knowledge).
HR's `GET /cost-centres` stays as the one listed exception (§5.2, K5). Shape (b) below is **not** a proxy: the owner
still checks the named person's owner code.

### 2.2 Using versus managing

- **Manage** means creating, changing, deactivating or importing the master data, its settings and its features.
  Only the **owner** module manages, with the owner's codes (prefix = owner, `ModuleCodes.moduleForPermission`), on the
  owner's endpoints. Quick add from a picker uses the owner's create with the owner's code (`building-blocks.md:343`),
  in shape (a) or (b) below.
- **Use** means picking and reading on one's own documents. Display authorisation is separate from change
  authorisation, as in SAP and Business Central (§4). The user module's service checks the ids on save through the
  owner's machine read. It may keep a display cache.
- **The two allowed shapes** (for use and for quick add):
  - **(a) The owner's own endpoint.** The App calls the owner's human endpoint with the person's owner code (picker
    read, read, or create). Examples: the ORG branch default naming cost centres; Items pickers (area).
  - **(b) The owner's internal edge, on behalf of a named person.** The user module's service calls the owner's
    `/api/internal/**` edge with its pinned machine client and names the person. The owner checks **that person's**
    owner code, fresh (ADR-018 §1, §7; D-69). Examples: Sales and Purchasing quick-add of customers and suppliers.
    The C-27 and B §7.19 supplier and customer **reads** on that edge serve the user module's own document screens and
    checks (open items on a purchase document, the customer on an order). Pickers in the App use shape (a): Accounts'
    customer and supplier picker reads.
- **Picker read (M3).** Each owner may publish a picker read for a master:
  - fields: id, code, name and active only;
  - current values only, no amounts, no history;
  - its own code, `<OWNER>.<RECORD>.PICK` (a named action, `docs/security/permission-actions.md` §"The standard" 2);
  - meant for wide grants, including SELF-fit and LOCATION-fit roles. The full `READ` stays separate and narrow.

  An area's picker read names the area as its read does. Each owner's Define names its picker-read code. First users:
  - HR project timesheets and ESS expenses pick projects and cost centres (`ACCOUNTS.DIMENSIONS.PICK`,
    `ACCOUNTS.COST_CENTER.PICK`);
  - counter, POS and location staff pick items (`INVENTORY.ITEM.PICK`, INV-1).

  This follows Business Central: dimensions, "everyone in your company can use them" (§4).
- **Shared management is a stated exception.** An area may say `management = SHARED`. Only then may the owner's
  create, change, deactivate and import codes for the area's **base record** be held where only another module of the
  area is on. It needs a recorded decision (ITEMS: Items scope decision 1, approved 2026-11-21; INV-0b red test "a
  custom role with `INVENTORY.ITEM.CREATE` saves" for a Finance-only company, `inv-0-define.md:531`). Even then the
  following stay the owner's alone, or the facet module's: settings (except named base-record settings listed in the
  area's recorded decision), features, approval kinds and approve codes, amount limits, and every facet.
- **What an area may carry:** exactly the codes listed for it in §3. They come from this menu:
  - read and picker-read codes always;
  - create, change, deactivate and import codes of the base record only with `SHARED`;
  - a base-record **settings** code only when it is named in the area's recorded decision. For ITEMS, item numbering
    and item units may later get their own code, split from `INVENTORY.SETTINGS.UPDATE` (L-1, K9);
  - **never** an approve, confirm, reveal or step-up money code, an `*.APPROVAL_LIMIT.*` code, a stock or other
    module settings code, or a code under a feature (for example `INVENTORY.CATALOGUE.SHARE` under `GROUP_CATALOGUE`).
    An area endpoint declares `["*MODULE"]` only (built, `NeoErpSecurityStartupCheck.kt:213-218`).
  - Facets inside an area handler are checked against their own module with the existing gate
    (`EntitlementGate.require` / `check`, `sec/entitlement/EntitlementGate.kt:110-119`). A stock-item field with
    INVENTORY off is refused with `MODULE_NOT_ENABLED` for INVENTORY.

### 2.3 Open-ended: every module states its areas, and tests keep it true

**Catalogue shape (one source; areas are built from the statements, never listed twice):**

- `CatalogModule` gains `areas: AreaUse`, a **required** constructor argument with no default. Its values are
  `AreaUse.None` or `AreaUse.Uses("ITEMS", …)`. Platform modules state `None`.
- `CatalogArea` becomes `(areaCode, displayName, owner, management, decision, codes)`:
  - `owner` is a COMMERCIAL catalogue module;
  - `management` is `OWNER_ONLY` or `SHARED`;
  - `decision` is the record that allows it, e.g. `"Items scope decision 1 (Jabran 2026-11-21)"`;
  - `codes` is the exact list of permission codes that carry the area (§3). This is the one place it lives; the seeds
    must match it.
- **Areas are named for the data, never for a module** (`ITEMS`, `PROJECT_LIST`; never `PROJECTS`). An area code may
  never equal a module code (`cat/CatalogModel.kt:141`), and a later module could take the name.
- The area's modules are its owner plus every module that states it uses the area, in catalogue order.
  `EntitlementCatalog.modulesSatisfying` stays the one any-of rule.

**Automatic tests (names and homes):**

| Test | Where | Fails when |
|---|---|---|
| `ModuleAreaDeclarationTest` (new) | `shared/entitlement-catalog/src/test/…/catalog/` | a module has no statement (the compiler also refuses it); a module names an unknown area; an area's owner is not a COMMERCIAL module or is not among the area's modules; a platform module is in an area; a `SHARED` area has a blank `decision`; the area list differs from the pinned snapshot. Adding a module to an area gives more companies the data, so the snapshot makes it a reviewed diff that is shown to Jabran |
| `CatalogAreaTest` (exists, extended) | same | the current checks: area code is not a module code, unique codes, known modules, built through `CatalogAreas`; plus every listed code starts with the owner's code prefix and none ends in `APPROVE`, `CONFIRM` or `REVEAL` |
| `AreaStartupCheckTest` (exists, extended) | `shared/neoerp-security/src/test/` | an area endpoint in a service whose `module-code` is **not the area's owner**. This replaces "the area contains the service's module" (`NeoErpSecurityStartupCheck.kt:211`) |
| `AreaEntitlementTest` (exists, extended) | `shared/neoerp-security/src/test/` | the area check does not read org's `areas` answer (M1: a module on only at a branch turns the area on company-wide); org's answer lacks the area (must be 503) |
| `AreaEndpointAllowListArchitectureTest` (exists) | `architecture-tests/` | an owner endpoint names an area without a reviewed allow-list entry |
| `EntitlementRuleArchitectureTest` (exists, extended) | `architecture-tests/` | a second copy of the any-of rule, now also checking that org-service's `areas` answer calls `modulesSatisfying` |
| `AreaCodesDatabaseTest` (new; real migrations, as `LocAuthzGateDatabaseTest`) | `services/user-service/src/test/` | the set of permissions whose `entitlement_module` is an area differs from that area's `codes` list in the catalogue (both ways; a pinned list, not a word heuristic); a listed code does not belong to the owner (by `ModuleCodes.moduleForPermission`); an area manage code (anything other than `READ` or `PICK`) is on a seeded BRANCH-fit or LOCATION-fit role |
| `EffectiveEntitlementsAreasTest` (new) | `services/org-service/src/test/` | the effective answer (and the internal facts answer) lacks an area; an area is off although one of its modules is on at company level **or at any branch** (branch "on" override, RULES §8 branch addendum); an area turns off because a branch switched a module off while the company has it on; the answer differs between two branches of one company (it is one company answer) |
| `NeoAreaGateTest` (new) | App `composeApp/src/commonTest/` | a shared screen or picker ignores `areas[].on`, or App code holds a list of an area's modules |

### 2.4 Levels: company, branch, location

- **An area is answered once per company.** It is on when any of its modules is on **at company level (RULES §3 levels
  1-2) or at any branch of the company (level 3)**. Why branches count (M1): org lets a branch switch on a module the
  company has off (`EntitlementResolution.kt:294-297`), including a RULES §8 addendum scoped to one branch. Take an HR
  and Payroll company whose warehouse branch gets INVENTORY that way. Its stock endpoints pass at that branch, so its
  items must work too, or it has stock without items. A branch "off" override never turns an area off while the module
  is on elsewhere: items are company data, and the branch keeps its own stock checks. This replaces
  `inv-0-define.md:987` ("such a branch does not get the Items area"). The alternative, org refusing a branch "on" for
  an area module, was rejected because it would make a §8 branch addendum impossible. Feature overrides (level 4)
  never apply, because an area endpoint names no feature.
- **One computation.** org works out `areas[].on` with `modulesSatisfying` over the company answer and every branch
  answer. The security library (`checkArea`) and user-service (`EffectiveAccess`) read org's area answer and never
  recompute it (AREA-2).
- **Shared master data is company data.** An area never holds branch- or location-owned records. Stock per location,
  POS per branch and goods receipt per branch belong to the module and keep its branch checks
  (`inventory.md:193-200`).
- **Where the person acts:** the permission is checked at the person's trusted place (step 3). After LOC-AUTHZ that
  place may be a location, validated by user-service: "an unknown or foreign location id is refused; it is never
  widened to the branch or the company" (`inventory.md:241-244`; backlog `docs/backlog.md:1268`). So a Stock Clerk at a
  location may **read and pick** items with `INVENTORY.ITEM.READ` held there (`inventory.md:308`). **Manage codes of an
  area go only on company-fit roles** (checked by `AreaCodesDatabaseTest`). Today's item-manage holders are all
  company-fit (user `V26__role_versions.sql:46-61`; Accountant `V27`, per the verdict). Future **branch-fit** Sales or
  Purchase roles (buyer, counter clerk) therefore cannot quick-add an item; they pick with `READ` or `PICK`. The SAL-1
  and PUR-1 role tables follow this. Until LOC-AUTHZ merges, the existing gate holds: no `ITEMS`/`INVENTORY` code on a
  LOCATION-fit role (`inventory.md:258-266`).
- **A company's own roles** (made at run time) follow the same rule in the role editor. This is LOC-AUTHZ's refusal,
  widened to "an area manage code on a branch- or location-scoped role". It goes in the slice that adds the first area
  manage code (INV-1).

### 2.5 Fail-closed cases

| Case | Answer | Where |
|---|---|---|
| org gives no answer | 503 `ORG_UNAVAILABLE` (a read may use an answer at most 5 minutes old, as for modules) | `EntitlementGate.kt:94` (built) |
| none of the area's modules is on, and one is missing from org's answer | 503 `ORG_UNAVAILABLE`, logged | `:97-101` (built) |
| org's answer has no entry for the area, or no branch part (after AREA-2) | 503 `ORG_UNAVAILABLE`, logged; never treated as off or on | AREA-2 |
| all answered and off | 403 `MODULE_NOT_ENABLED`, `details {moduleCode: <area>, modules, branchId: null, cause}` | `:102-103` (built) |
| a facet whose module is off | 403 `MODULE_NOT_ENABLED` for the facet's module | the handler, through the gate (§2.2) |
| unknown area, area in a non-owner service, area with a feature, area on a `moduleCheck = false` endpoint | start-up refused | `NeoErpSecurityStartupCheck.kt:155`, `:199-219` (+ owner rule, AREA-1) |
| App: the area answer is missing | same as for modules today (permissions stand in), and the server still decides (ADR-006) | `AuthSessionMapper.kt:344-361` |
| user-service writes while org's answer is unknown | **Today:** role writes and Extras refuse with a misleading 422; invitation Extras are **accepted** (fail open, `OnboardingService.kt:1217-1227` → `EffectiveAccess.kt:118-119`). **Decided (outside this ADR):** the user-service fail-closed slice. The org client returns "no answer", distinct from an empty answer; every user-service write answers 503 `ORG_UNAVAILABLE`; reads show "unknown"; there is no `null → entitled` path for writes; a regression test on the invitation path (old FAIL, new PASS). RISK, new Mac, after LOC-AUTHZ, before INV-1 | user-service fail-closed slice |

### 2.6 Agreements and sales

- An area is **derived, never sold**. It is never on an agreement, never switched, never priced, never counted and has
  no limits (RULES §2: "never introduce a `plan` field"; an area is not a tier, because it only reads the modules the
  agreement already lists).
- **An area never lets a company use a module it has not bought.**
  - An owner's service serves a company that lacks the owner module **only** on allow-listed area endpoints.
  - Those endpoints carry no features, and every facet is checked against its own module (§2.2).
  - Stock, settings, approvals and every feature of the owner stay behind the owner module.
- **Unreleased or unimplemented modules never count.** Org refuses to switch them on (`EntitlementService.kt:520-525`),
  so they are never on and never satisfy an area. INV-G1 keeps them off real agreements.
- **Ending a module** follows RULES §4 ("the ceiling is soft, but it remembers"). A Finance and Inventory company that
  drops INVENTORY keeps its items through ITEMS. The stock facets become read-only, and new stock items are refused.
  Nothing is deleted.
- **Franchises and groups:** the area follows the company's effective modules, including INHERITED ones
  (`org-entitlements-effective.md:69-70`). An area never crosses companies. Cross-company sharing is a feature with its
  own ADR (group catalogue, `INVENTORY.GROUP_CATALOGUE`, `cat/EntitlementCatalog.kt:191`; ADR-018 §2; ADR-021 D5.4).
- **Machine and integration clients:** areas govern human endpoints. Machine calls keep their pinned clients and module
  checks (ADR-018 §7, D-56). The future public API ADR (ADR-021 status line) applies the same area rule to API clients.

### 2.7 App side: one rule

1. org's effective answer, and with it the bootstrap, gains
   `areas: [{areaCode, on, modules, offCause}]`. org works these out with `modulesSatisfying` over the company answer
   and every branch answer (§2.4). It is one answer per company, the same at every branch. It is additive and older
   Apps ignore it.
2. The App shows a shared screen, list or picker when the person holds the code **and** the area is `on` in that answer
   (`NeoEntitlements`, refreshed by `NeoEntitlementRefetch`). It never uses the owner's `NeoModule` and never keeps an
   area's module list. "Holds the code" is read from the raw code list of the selected membership, as the shell does
   (`session.selectedCompanyGrants().codes`, `NeoShellHelpers.kt:385-388`). It is not read from `NeoPermission`, which
   keeps only module plus actions (`NeoPermission.kt:30-33`) and drops `PICK`.
3. Where the data lives in the navigation: under the owner when the owner module is on, and as a place of its own
   ("Items") reachable from each user module when only the area is on. The destination is the same either way.
4. Pickers follow `building-blocks.md:338-346`:
   - the list comes from the owner's picker read (or read) in shape (a);
   - quick add for records, with the owner's create code, in shape (a), or shape (b) where an accepted contract routes
     it through the user module's service (Sales and Purchasing parties, ADR-018 §1);
   - "Not found. Add it in ‹place›" for setup data;
   - with the owner module off and no area, the field is not offered and the screen says what is needed (O kind).
5. The refusal text for `MODULE_NOT_ENABLED` with an area code uses the area's display name, in en/nb/sv/da (I18N rule).
6. The role and access grids use the server's per-group `entitled` flag (`RoleDtos.kt:21`), never a prefix rule. The
   prefix filter in `CompanyRoleAccess.kt:30-37` is removed or made to use the flag when the first area code arrives.

### 2.8 From today to the rule

| What | Today (#128) | Change | Slice |
|---|---|---|---|
| ITEMS modules | FINANCE, INVENTORY, SALES, PURCHASING | **None.** The same four modules. In the 403, `details.modules` is a set; its listed order becomes catalogue order (two order tests in `CatalogAreaTest` change) | — |
| ITEMS level (M1) | company level only (`EntitlementGate.kt:94`) | on when a module is on at company level **or at any branch**; one answer per company. This widens access only for companies that bought an area module for a branch | **AREA-2** |
| Catalogue | `CatalogArea` without owner; modules typed in the area | `owner = INVENTORY`, `management = SHARED`, `decision`, `codes` (§3); FINANCE, SALES, PURCHASING state `Uses("ITEMS")`; INVENTORY is owner; HRMS, PAYROLL, MANUFACTURING, CORE, ORG, IAM state `None`; `ModuleAreaDeclarationTest` | **AREA-1** (BE, `shared/**`, RISK, two seats; before INV-1) |
| Start-up check | area must contain the service's module | the service's module must be the area's **owner** | AREA-1 |
| user-service | any-of rule (built); unknown org answer handled inconsistently (§1) | `AreaCodesDatabaseTest` against the catalogue's `codes`; role-editor refusal of area manage codes on branch- or location-scoped roles; `EffectiveAccess` reads org's area answer (M1) | test with AREA-1 (fixture row); org-answer read with AREA-2; real rows and refusal with **INV-1**. The fail-closed fix is its **own slice** (new Mac, RISK, after LOC-AUTHZ, before INV-1), not part of this ADR |
| org, library and bootstrap | modules only | `areas[]` (company plus branches) in the effective answer, the internal facts answer and the bootstrap; `checkArea` reads it; `EffectiveEntitlementsAreasTest`, `AreaEntitlementTest` | **AREA-2** (BE, additive in the contract, RISK for the library change; before INV-1 BE uses an area endpoint, and before INV-1 App) |

**Order.** "AREA-1 after LOC-AUTHZ" is a **merge order only** (L8). Both touch `shared/neoerp-security` and
user-service tests, so one merges after the other. There is no functional dependency and no cycle:
- INV-0c seeds only `INVENTORY.SETTINGS.READ`;
- INV-0a does not touch the area start-up rule;
- item codes arrive in INV-1.

The full order is LOC-AUTHZ → AREA-1 → AREA-2 → INV-1. The user-service fail-closed slice comes after LOC-AUTHZ and
before INV-1.
| App | gates by `NeoModule` from code prefix | area gate, "Items" destination, area refusal text, grid by `entitled` flag; `NeoAreaGateTest` | **INV-1 App** |
| Docs | ADR-016 amendment INV-0b | replaced by §6 below; `inventory.md` §4.3 gains the owner, the management rule, the exact code list and the branch case; `inv-0-define.md:987` is superseded by §2.4; RULES §3 wording (the lead's, INV-0e1) says an area is "on when any of its modules is on, for the company or at any of its branches" | with Jabran's acceptance; contract in AREA-1 |

---

## 3. The proposed area list now

| Area | Owner | Modules (any one on) | Management | Decision | Added by |
|---|---|---|---|---|---|
| `ITEMS` (items, categories, item units and base prices, per-country item fields; not stock) | INVENTORY | FINANCE, INVENTORY, PURCHASING, SALES | `SHARED` for the base record (non-stock and service items with Finance alone); stock facets need INVENTORY | Items scope decision 1, Jabran 2026-11-21; ADR-018 amendment item 4 (D-210) | built INV-0b; owner and statements AREA-1; branch case AREA-2; first endpoints INV-1 |

**ITEMS codes, exact list (M5).**

**In the area** (`entitlement_module = 'ITEMS'`; the approved J4 codes, `inventory.md:308-311`, `inv-0-plan.md` §3.4):
- `INVENTORY.ITEM.READ`;
- `INVENTORY.ITEM.CREATE`, `INVENTORY.ITEM.UPDATE`, `INVENTORY.ITEM.DEACTIVATE`, `INVENTORY.ITEM.IMPORT`;
- `INVENTORY.CATEGORY.CREATE`, `INVENTORY.CATEGORY.UPDATE`, `INVENTORY.CATEGORY.DEACTIVATE`;
- **`INVENTORY.CATEGORY_ACCOUNTS.UPDATE`: in.** It is base data about Finance's own accounts. A Finance-only company
  needs it most, and only Owner and Finance Manager hold it. It is not a settings code in the sense of §2.2.

**Joins only with a decision line** (added to the list by the slice that seeds it):
- `INVENTORY.ITEM.PICK` (INV-1, if its Define adds the picker read);
- a later split item numbering and units code (K9).

**Out:**
- `INVENTORY.CATALOGUE.SHARE` (under the `GROUP_CATALOGUE` feature);
- `INVENTORY.SETTINGS.*`, `INVENTORY.VALUATION_SETTINGS.UPDATE`;
- every stock, move, count, value, report and approval-limit code.

Per-country item fields (HS/PCT, FBR unit, sale type; decisions 3 and 19) are on the base record, so they work for
Finance-only PK companies. INV-1 must not class them as stock facets.

**Looked at and not made areas (with reasons):**

| Data | Kind | Why not an area (now) |
|---|---|---|
| Customers, suppliers, payment terms, party bank details | O (owner FINANCE) | Sales invoices and purchase bills are Accounts B/C documents, and every machine call checks FINANCE (ADR-018 §1, §7 `:91`), so Sales and Purchasing cannot work without FINANCE. **If** Jabran lets them be sold without Finance (J-1), a `PARTIES` area (owner FINANCE; SALES, PURCHASING) is needed before their first picker |
| Cost centres, projects, free dimensions | O (owner FINANCE; projects move to a Projects module later) | Approved designs say "no owner, no values": H1-10 null until Accounts; "an HR-only company gets no project mode" (`hr-h2-h3.md:708`). **If** Jabran wants HR/Payroll-only companies to keep them (J-2), a `DIMENSIONS` area (owner FINANCE; HRMS, PAYROLL; `SHARED`) |
| Projects after the Projects and Time module exists | O (owner the Projects module, ADR-021 Q3) | Its Define decides whether projects must exist without that module (an area would be named `PROJECT_LIST`, never `PROJECTS`). ADR-035 draft §9 posts money only through Accounts, so FINANCE is expected beside it |
| Company work calendars and days off | O (owner HRMS); public holidays per country are P (pack) | Without HRMS, Finance uses the pack's holidays only (ADR-022 "working days" spreading) |
| Budgets | O (owner FINANCE) | Purchase, Sales and HR stage-2 checks run only where FINANCE has budgets (ADR-022 `:34`). `PAYROLL.PERSONNEL_COST_BUDGET` needs FINANCE: J-2 |
| Fiscal years and periods | O (owner FINANCE) | Every poster posts through Accounts, so FINANCE is present wherever they are used |
| Fixed assets | O (owner FINANCE) | Purchasing's asset purchases go through Accounts C bills |
| Payment methods and tender types | O (owner FINANCE); POS tenders and payroll formats are E | POS Define confirms the tender mapping |
| Addresses and contacts | O (party address, FINANCE) and E (delivery addresses and contacts, Sales) | ADR-018 §3 |
| Number series | C | Each module's own setup data |
| Departments | O (owner HRMS) | With HRMS off, Accounts lines leave `departmentId` null (ADR-021 D4) |
| Employees | O (owner HRMS) | Payroll and Projects read them by machine. Whether Payroll is sold without HRMS is J-1 |
| Org places, persons, the request inbox, pack reference lists | P | Platform: always on, governed by memberships (RULES §3, §6) |
| Tax codes, exchange rates, chart of accounts, company bank accounts | O (owner FINANCE) | Setup data, never quick-added (`building-blocks.md:344`). Sales and Purchasing use them through Accounts documents |
| Price lists, supplier prices | O (SALES / PURCHASING) | One module each, no other user |
| Approvals, attachments, document output | C | Shared library, each module's own data and features (D-209 C4; ADR-020) |
| Item stock fields, Sales customer terms, Purchasing supplier fields, payroll payment formats | E | Facets of a master, owned by their module (ADR-018 §3) |

---

## 4. Industry practice (concepts taken from several, none copied; D-82)

Read 2026-12-17 by a research helper from official vendor pages. Quotes are short.

| Concept | Who does it (verified) | What we take |
|---|---|---|
| A licence caps what permissions allow | Business Central: "Entitlements always have higher priority over permissions" (learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/deployment/licensing) | Step 4 (bought?) after step 3 (allowed?), as ADR-016 has it. An area widens only **which modules count**, never what a code allows |
| Lighter users can read and use master data but not create it | BC Team Member: "Read data within Business Central"; may update existing customer, vendor or item records and create quotes; creating new ones is not in its list (microsoft.com/licensing/guidance/Dynamics-365-Business-Central) | Use (read code, pick) is separate from manage (owner's create codes). Our split is by module bought, not by user licence |
| Separate display and change rights on master data, per org unit | SAP authorisation objects for the material master per company code, plant and warehouse (help.sap.com, release 4.6C page); Business Partner role objects `B_BUPA_RLT`, `F_KNA1_APP` (SAP MDG 8.0 page) | Read and manage codes per record; manage codes only on company-level roles |
| One product record, released to or shared with companies | D365 SCM: "Released products are products that you release to a specific legal entity" (learn.microsoft.com/…/pim/product-information); NetSuite: "You must associate a subsidiary with an item" (docs.oracle.com, section_N276948) | Company-owned items by default; group sharing only as the `GROUP_CATALOGUE` feature with its own ADR, never through an area |
| Dimensions shared by all modules | BC: "everyone in your company can use them", on journals and on sales and purchase documents (learn.microsoft.com/…/finance-dimensions); D365 Finance: "custom dimensions are always shared across legal entities" (learn.microsoft.com/…/financial-dimensions) | ADR-021 one dimension set on every money line, one owner per dimension (we keep values per company, ADR-021 D5.4) |
| Projects added to other modules' entries when the project module is on | Visma.net ERP: Project Accounting integrates a mandatory Project and Task into purchase, sales, inventory and time entry (docs.vismasoftware.no, project-accounting integration page) | The project dimension on every line (ADR-021 D3). Whether projects exist without their owner is decided per owner (J-2, Projects Define) |
| Modules enabled one by one, master data in the core | Visma.net ERP: modules enabled individually; "Organisation structure settings are used across other workspaces" (docs.vismasoftware.no, overview of the functionalities) | Org places are platform data (kind P), not an area |

**Not taken:** per-user licence classes (BC Team Members), because we sell by module per company (RULES §2).
Cross-company single-record sharing (D365), because ADR-018 §2 and ADR-021 D5.4 allow no sharing across companies in v1.

---

## 5. Not verified, conflicts resolved, open questions

### 5.1 Not verified

- SAP material master **views** per function (Basic, Sales, Purchasing, MRP, Accounting). Only secondary summaries were seen.
- SAP activity values (display/change) for `B_BUPA_RLT` and `F_KNA1_APP`. SAP's company code → plant → storage location
  assignment page could not be fetched.
- That Business Central's one Item table serves Sales, Purchasing, Inventory and Manufacturing, and the
  Essentials/Premium split by module. Neither was read.
- What exactly BC Team Members cannot insert, from an official enforcement statement. The licensing page itself is
  inconsistent: "read-only access" and "update existing data".
- Tripletex: whether products and projects exist with only accounting bought. The help pages refused fetching (403).
- Xledger: product register and dimension inheritance across entities. Only a marketing page was read.
- Visma Business NXT, compared with Visma.net ERP.
- Ours: whether Accounts B/C's **item picker** reads inventory-service (area) or Accounts' display cache. INV-1 /
  ACC-ITEM-LINES decides; FINANCE is in ITEMS either way, because Finance-only companies keep items.
- Ours: whether Accounts holds the company's own IBANs on bank accounts (payroll keeps them in `payment_accounts`,
  `payroll-v2-p3.md:158`).
- Ours: whether Inventory's Receipt header will carry a supplier id (not among the reserved fields,
  `inventory.md:424-433`).
- Ours: which code the H3 timesheet project picker and the ESS expense pickers will read. They are not built; the
  picker read (§2.2) is the rule they follow.
- Ours: whether dev or demo data holds agreements with PAYROLL and without HRMS (J-1 effect).
- Ours: LOC-AUTHZ's final diff (not merged). The merge-order note in §2.8 assumes it touches `shared/neoerp-security`
  and user-service authz (L-574).
- The verdict's code facts on user-service's unknown-answer paths (`OrgModuleAccessClient.kt:70-93`,
  `OnboardingService.kt:1217-1227`) and `V26__role_versions.sql:46-61` were read by the old Mac's seat, not re-read
  here. `EntitlementResolution.kt:294-297`, `hrms-v2-h2.md:39`, `ADR-022:34`, `:98`, `payroll-v2-p2.md:83` and `V44:5-20`
  were re-read here.

### 5.2 Conflicts resolved (with the rule)

- **K1.** The brief says "write codes stay with the owner", but approved decision 1 lets Finance-only companies keep
  items (INV-0b red test, `inv-0-define.md:531`). **Resolved:** codes stay the owner's (`INVENTORY.ITEM.*`). The area
  states `management = SHARED` with its decision. Approve, limit, settings and facet codes never travel. Rule: Jabran's
  approved answers are not overridden (memory "check approved decisions"); PRINCIPLES 11.
- **K2.** Start-up accepts an area on any member module's service (`NeoErpSecurityStartupCheck.kt:211`) against "one
  owner". **Resolved:** owner only (AREA-1). No behaviour change today: no area endpoint exists (allow-list empty, `:29`).
- **K3.** Inventory Define §6 puts Items under `NeoModule.Inventory` by code prefix (`inv-0-define.md:875`), against
  the area rule. **Resolved:** the App gates Items by the server's `ITEMS` answer (§2.7). Otherwise Finance-, Sales- or
  Purchasing-only companies could not reach items that the server allows.
- **K4.** `inventory.md:263` counts `ITEMS.*` by prefix, but the manifest names `INVENTORY.ITEM.*` (`:308-311`).
  **Resolved:** codes carry the **owner's** prefix. `ITEMS` is only the `module` / `entitlement_module` column. The gate
  already counts by tag too, so the safety is unchanged; the text is corrected with AREA-1's contract edit.
- **K5.** HR's proxy picker `GET /cost-centres` (`hrms-v2-h1.md:474`) against "pickers read the owner". **Resolved:**
  kept as the one listed exception. It works, and HR belongs to the old Mac ("never touch hr/*"). It is revisited at
  HR's next rework. No new proxies.
- **K6.** The catalogue names `SALES.CUSTOMER_RECORDS` and `PURCHASING.SUPPLIER_PORTAL` "Supplier records and portal"
  (`cat/EntitlementCatalog.kt:204`, `:213`). The module descriptions also claim parties: PURCHASING "… and supplier
  records", SALES "… and customer records" (`:31-32`). **Decided, pending in code:** the approved scope renames (Sales
  L3, `docs/drafts/sales-scope.md:753`; Purchase item 12, `purchase-scope.md:786`) also cover the two descriptions, in
  PUR-0 and the first Sales catalogue slice. One owner of parties.
- **K8 (M2).** "New pickers do not proxy" against the accepted ADR-018 §1/§7 internal edge for Sales and Purchasing
  quick add. **Resolved:** shape (b) is an allowed shape, not a proxy, because the owner checks the named person's
  owner code (§2.2). A proxy means only U2.
- **K9 (L-1, M5).** "Settings never travel" against item numbering and units for Finance-only companies.
  **Resolved the old Mac's way.** INV-1 uses defaults: the full UN/ECE unit list from the pack, and manual entry or one
  default automatic series per company. Inventory's settings writes come in slice 2 anyway (`inventory.md:306`). §6
  allows "named base-record settings listed in the area's recorded decision". When numbering and units become writable,
  they are split from `INVENTORY.SETTINGS.UPDATE` into their own code. That code joins ITEMS with a decision line, shown
  to Jabran as information, because it widens decision 1 slightly. Stock settings never travel.
- **K10 (M1).** "Company level only" (INV-0b, `inv-0-define.md:987`) against org letting a branch switch a module on
  (`EntitlementResolution.kt:294-297`). **Resolved:** company level or any branch, one answer per company (§2.4). Rule:
  RULES §3 level 3 and §8 arrangement 2; no dead ends.
- **K7.** `CatalogAreaTest` pins the ITEMS order FINANCE, INVENTORY, SALES, PURCHASING. Areas built from statements
  come out in catalogue order (PURCHASING before SALES). **Resolved:** the order is not meaningful. `details.modules`
  is read as a set, and the two order tests change in AREA-1.

### 5.3 Open questions (only the truly open ones)

Two questions, both Jabran's. They go to him after the old Mac's READY (PRINCIPLES 12). L-1 is settled (K9). L-2 is
decided outside this ADR as the user-service fail-closed slice (§2.5, §2.8).

- **J-1 (Jabran; what we sell): which modules can only be sold together with another?**
  - **Ask in plain words:** "Should the system refuse an agreement that sells Sales or Purchasing without Accounts,
    Payroll without HR, or Manufacturing without Inventory?"
  - **Recommended: yes**, one reason per pair:
    - Sales needs Accounts: a sales invoice **is** an Accounts invoice (ADR-018 §1). VISION §3 already sells
      back-office customers "HR, Payroll, Accounts and invoicing/purchasing" together.
    - Purchasing needs Accounts: a purchase bill **is** an Accounts bill, and suppliers live in Accounts.
    - Payroll needs HR: payroll takes its employees from HR.
    - Manufacturing needs Inventory: it makes and uses stock.
    - Accounts, HR and Inventory can each be sold alone. Inventory alone keeps quantities only (valuation off, Items
      decision 6).
  - **Removing a needed module:** refused while a module that needs it is still on; remove both together. A Super Admin
    may override with a reason, as for the soft ceiling (RULES §4). The dependent module then becomes read-only and
    keeps its data (RULES §4 "remembers").
  - **Branch level:** the same rule applies to branch overrides. A branch cannot have Sales on while Accounts is off
    at that branch.
  - **Existing data:** no real agreement can include INVENTORY, SALES or PURCHASING today (all unimplemented,
    `cat/EntitlementCatalog.kt:30-33`). PAYROLL-without-HRMS agreements in dev or demo data are not verified (§5.1).
  - **Does not change** the decided "when can it be sold" answers (Inventory J1, Sales J1b, Purchase J1).
  - **Effect on this ADR:**
    - **yes:** no `PARTIES` area is needed. The approved lines that say "a SALES-only company"
      (`sales-scope.md:260`, DL2) and "a PURCHASING-only company" (`purchase-scope.md:94`; `inv-0-plan.md:237`,
      `:249`) mean "without Inventory" and are reworded that way.
    - **no:** a `PARTIES` area (owner FINANCE; SALES, PURCHASING) must come before the first Sales or Purchase picker.
  - **How it would be built:** each module row states what it needs, next to its areas (one place). org refuses an
    agreement, switch or branch override that breaks it. A catalogue test pins the list.
- **J-2 (Jabran; HR and Payroll customers who keep their books elsewhere): may a company without Accounts keep cost
  centres and projects?**
  - **Ask in plain words:** "If a company buys HR and Payroll but not Accounts, should it still be able to keep cost
    centres and projects, to split pay costs and log project hours?"
  - **Today the approved designs say no:** a cost centre stays empty until Accounts has them (H1-10), and "an HR-only
    company gets no project mode" (`hr-h2-h3.md:708`).
  - **Two facts behind it:**
    - The catalogue already sells two Payroll add-ons that need Accounts-owned data: **Cost allocation splits**
      (`PAY_COST_SPLIT`, cost centres, `:171`) and **Personnel-cost budget** (`PERSONNEL_COST_BUDGET`, budgets,
      `:167`). Under "no", an HR+Payroll company could buy them and get nothing.
    - Back-office customers (VISION §3 (b)) keep their books elsewhere. Payroll journal exports to outside books are
      normally split by cost centre. Under "no", those exports carry no cost centre until the Payroll export slice
      asks again.
  - **Recommended: no for now**, and say that those two add-ons need Accounts. With J-1 "yes", that is one more line in
    the same rule. Ask again when the Payroll export for outside books is planned. A later "yes" adds a `DIMENSIONS`
    area (owner FINANCE; HRMS, PAYROLL; keeping cost centres and projects shared) in that slice.
  - **Note for the lead (outside this ADR, L7):** `PAY_COST_SPLIT` is released, but no payroll-service code uses it
    (`git grep`, per the verdict). It can be switched on and does nothing, which breaks the `released` rule
    (`cat/CatalogModel.kt:55-57`). Backlog row: `released = false` until it is built.

**Plain-words versions for Jabran:**
- **J-1:** "Should we refuse to sell Sales or Purchasing without Accounts, Payroll without HR, or Manufacturing
  without Inventory? Recommended: yes. Their invoices, bills, employees and stock live in those modules. Removing the
  needed module would be refused unless a Super Admin overrides with a reason; the dependent module then becomes
  read-only. The same holds per branch. Nothing sold today is affected."
- **J-2:** "If a company has HR and Payroll but not Accounts, may it still keep cost centres and projects? Recommended:
  not now. Then the Payroll add-ons 'Cost allocation splits' and 'Personnel-cost budget' need Accounts too, and
  payroll exports to outside books carry no cost centre until we plan that export."

### 5.4 Fit check: business types against the rule

| Business | Typical modules | Shared data in play | Works? What must be added |
|---|---|---|---|
| 1 Groups and franchises | FINANCE, HRMS, PAYROLL (+ supply chain) | items, parties, dimensions per company; inherited modules for franchises | Works. Areas follow the company's effective modules (INHERITED included), at company level or any branch (M1); a group catalogue is a feature, not an area; a franchise with its own agreement (RULES §8 arrangement 3) is its own company |
| 1b A branch with a module the company lacks (RULES §8 arrangement 2 addendum, or a branch "on" override), e.g. an HR+Payroll company whose warehouse gets INVENTORY | HRMS, PAYROLL; INVENTORY at one branch | items for that branch's stock | Works **after AREA-2**: ITEMS is on for the company because INVENTORY is on at a branch. Before M1 this was stock without items |
| 2 Multi-branch retail and restaurants | FINANCE, INVENTORY, SALES/POS later, HRMS, PAYROLL | items; stock per location; persons at locations | Works **after LOC-AUTHZ**. Location staff pick items with codes held at the location; a branch with INVENTORY off still sees items (company-level area) |
| 3 Service and trading companies | FINANCE (+ SALES, PURCHASING) | service items with Finance alone; parties | Works (ITEMS). Sales or Purchasing without Finance depends on J-1; "SALES-only" in the scopes means "without Inventory" (L6) |
| 4 Service and project companies (IT, consultancy, engineering, agencies) | FINANCE, HRMS, PAYROLL, Projects and Time | service items; projects (Accounts now, Projects module later); hours | Works with FINANCE. HR timesheets need Accounts (approved). Consultants who log time pick projects with a **picker read** code (`ACCOUNTS.DIMENSIONS.PICK`) that can sit on the Employee (SELF-fit) role, so they need no full Accounts code (M3). The Projects module's Define decides a `PROJECT_LIST` area only if projects must exist without it |
| 5 Shift-based workforces (retail, healthcare, security, cleaning, logistics) | HRMS, PAYROLL (+ FINANCE) | org places, persons, departments; cost centres for cost splits | Works with FINANCE. HR+Payroll alone gets no cost centres, so `PAY_COST_SPLIT` and `PERSONNEL_COST_BUDGET` would need Accounts, and payroll exports carry no cost centre: J-2. Company calendars come from HRMS, public holidays from the pack |
| 6 Accounting firms with many clients | FINANCE per client company | everything per client company; staff in an Enter-company session follow the client's entitlements (ADR-016 FE-3) | Works |
| Back-office-only (any of 1-6) | FINANCE, HRMS, PAYROLL, integration API | items on imported invoices (Finance alone, ITEMS); dimensions on posted totals | Works for people. The public API ADR must apply the same area rule to API clients (§2.6) |
| Manufacturing (future) | MANUFACTURING, INVENTORY, FINANCE (+ SALES, PURCHASING) | items (INVENTORY present), bills of material and work centres (MANUFACTURING's own) | Works. MANUFACTURING states `None` now and decides its areas in its Define; "needs INVENTORY" under J-1 |
| Construction (future) | FINANCE, Projects, PURCHASING, INVENTORY, HRMS | projects on PO, receipt and issue lines (ADR-021 D3); subcontractors are suppliers; materials are items; SE/NO staff registers from HR attendance (ADR-035 draft §7) | Works with FINANCE. Project ownership moves to the Projects module (ADR-021 Q3); progress billing is a Sales/Projects scope item |
| Healthcare (future) | HRMS, PAYROLL (shift rules), FINANCE (+ a healthcare module) | patient register = a new O master owned by its own module; the billing party is an Accounts customer **linked** by id (ADR-018 §2, link not share) | Fits. Adds its own module and owner; no area unless Jabran decides one. Sensitive records stay in their owner module |
| NGOs (future) | FINANCE (+ HRMS, PAYROLL) | grants and funds as free dimensions (ADR-021 D7 names "Grant"); budgets (ADR-022) | Works. `FREE_DIMENSIONS` is an add-on to buy (`cat/EntitlementCatalog.kt:107`) |

---

## 6. Final amendment text (to replace "Amendment 2026-12-17 (INV-0b)" in ADR-016)

> ## Amendment 2026-12-17 (INV-0b, v2): shared data and catalogue areas. Proposed, awaiting Jabran
>
> Applies to every module, present and future (PRINCIPLES 11). Workings: workspace
> `docs/drafts/ADR-016-shared-data-areas-v2.md`.
>
> - **One owner per shared datum.** Each kind of data used by more than one module has exactly one owner module. Only
>   the owner's service stores it, and only the owner's codes, with the owner's code prefix, change it. Other modules
>   **use** it, in one of two shapes:
>   - **(a)** the App calls the owner's own endpoint with the person's owner code;
>   - **(b)** the user module's service calls the owner's internal edge on behalf of a named person, and the owner
>     checks that person's owner code (ADR-018 §1, §7; quick-add of customers and suppliers).
>
>   Their service checks the ids on save through the owner's machine read. They may keep a display cache refreshed
>   from the owner's events (ADR-018 §3, ADR-021 D2).
> - **Picker read.** An owner may publish a picker read for a master: id, code, name and active; current values; no
>   amounts. It has its own `<OWNER>.<RECORD>.PICK` code, meant for wide grants including self-service and location
>   roles. The full read stays separate.
> - **Facets, libraries, proxies.** A module's own fields about another module's record are its facets, keyed by that
>   record's id. Shared libraries (approvals, file store, document output, number series) do not share data: each
>   module keeps its own records, codes and features. No new proxy serves another module's data under the user
>   module's own codes. hr-service's cost-centre read is the one kept exception.
> - **No owner, no values.** When the owner module is off and no area covers the data, other modules do not offer the
>   field and say what is needed.
> - **Areas.** An area exists only when Jabran has decided that companies without the owner module use the data. It is
>   a `shared/entitlement-catalog` `CatalogArea`:
>   - `owner`: a commercial module;
>   - `management`: `OWNER_ONLY`, or `SHARED` with the recorded `decision`;
>   - `codes`: the exact permission codes that carry the area; the seeds must match;
>   - its modules: the owner plus every module that states it uses the area. They are never listed twice.
>   - An area is named for the data, never for a module.
>   - Every catalogue module states `areas` (`None` or the areas it uses), as a required argument.
>   - The any-of rule lives only in `EntitlementCatalog.modulesSatisfying`. org applies it and publishes `areas[]`.
>     The security library and user-service's `EffectiveAccess` read org's area answer and never recompute it.
>   - Today: `ITEMS`, owner INVENTORY, used by FINANCE, SALES and PURCHASING, `SHARED` for the base item record (Items
>     scope decision 1, Jabran 2026-11-21; ADR-018 amendment item 4).
> - **Endpoint declaration.** `@ServiceEndpoint` gains `area` (default empty: the service's `module-code`). Only the
>   **owner's** service may name an area, and only on endpoints in the reviewed list
>   (`AreaEndpointAllowListArchitectureTest`). An area endpoint declares `["*MODULE"]` only; a feature belongs to one
>   module. Inside the handler, a facet (for example a stock field of an item) is checked against its own module with
>   `EntitlementGate`.
> - **Check (step 4), fail closed.** After the permission check, an area endpoint passes when any of the area's
>   modules is on **for the company or at any of its branches**. It is answered once per company, the same at every
>   branch. A branch override that switches a module on (RULES §3 level 3, §8 branch addendum) turns the area on for
>   the company. A branch override that switches a module off never turns the area off.
>   - no answer, the area missing from org's answer, or none on and a module missing: 503 `ORG_UNAVAILABLE`;
>   - all answered and off: 403 `MODULE_NOT_ENABLED`, `details {moduleCode: <area>, modules, branchId: null, cause}`.
> - **Codes.** A permission code may have an area as its `entitlement_module` only when the area lists it. Every listed
>   code belongs to the area's owner, and is one of:
>   - a read or picker-read code;
>   - for a `SHARED` area, a create, change, deactivate or import code of the base record;
>   - a named base-record settings code listed in the area's recorded decision.
>
>   Approve, confirm, reveal, limit, stock or other settings and step-up money codes, codes under a feature, and every
>   feature stay with their module. Area manage codes go only on company-level roles. The permission itself is checked
>   where the person acts; a location is validated as LOC-AUTHZ requires, never widened. user-service writes fail
>   closed when org's answer is unknown (the user-service fail-closed slice).
> - **Agreements.** An area is derived: never sold, never on an agreement, never switched, never counted. It never
>   gives access to the owner module's features, settings, approvals or facets. A module that is unimplemented or not
>   released is never on, so it never satisfies an area (INV-G1). Adding or removing a module in an area is a product
>   decision for Jabran.
> - **App.** org's effective entitlements, and the bootstrap, list `areas [{areaCode, on, modules, offCause}]`. The App
>   shows a shared screen or picker when the person holds the code (from the membership's raw code list) and the area
>   is on. It never keeps an area's module list and never decides by code prefix.
> - **Start-up and tests.** Start-up refuses:
>   - an unknown area;
>   - an area in a service that is not its owner;
>   - an area endpoint with features;
>   - an area on a `moduleCheck = false` endpoint.
>
>   Tests: `CatalogAreaTest`, `ModuleAreaDeclarationTest` (every module states its areas; each area's owner is one of
>   its modules; pinned area list), `AreaStartupCheckTest`, `AreaEntitlementTest`, `AreaEndpointAllowListArchitectureTest`,
>   `EntitlementRuleArchitectureTest`, user-service `AreaCodesDatabaseTest` and `EffectiveAccessTest`, org
>   `EffectiveEntitlementsAreasTest`, App `NeoAreaGateTest`.
> - **Built so far:** INV-0b (#128): the area, the company-level check and user-service's rule. Owner, statements,
>   codes and the owner-only start-up rule come in AREA-1. `areas` (company plus branches) in org's answers, read by
>   the library and user-service, comes in AREA-2. The first area endpoints and the App gate come in INV-1. Contract:
>   `docs/api/inventory.md` §4.3.

---

## 7. Plain summary for Jabran (6 lines)

1. Each kind of data used by several modules has one owner module; only that owner creates or changes it.
2. Other modules only pick and read it; if the owner module isn't bought, the field is not offered.
3. An "area" is the exception you approve: today only Items, usable with Finance, Inventory, Sales or Purchasing.
4. Every module, now and later, must state which areas it uses; automatic tests fail it if it doesn't.
5. An area never sells or opens another module's features; it is on for the whole company if any branch has one of its modules.
6. Two questions for you: which modules may be sold without which (J-1), and cost centres without Finance (J-2).
