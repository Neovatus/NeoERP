# ADR-016 amendment v2: shared data across modules (areas), one rule for the whole system

**Status: Draft v2 for Jabran (2026-12-17).** It replaces the text of "Amendment 2026-12-17 (INV-0b)" in BE
`docs/adr/ADR-016-security-model-and-scopes.md` (lines 201-221 at BE `origin/develop` `c4ca5cd6c`). The new text is in §6.
Jabran accepted the direction and asked: "do it again considering all, open-ended as it is not limited". Written by the
system architect seat. Read only: BE `origin/develop` `c4ca5cd6c`, App `develop` `40e8525cc`, workspace `master`
`289d7e3e`. Follows [PRINCIPLES](../PRINCIPLES.md) 10, 11 and 12, [RULES](../domain/RULES.md) and [VISION](../VISION.md).

In this page `cat/` = `shared/entitlement-catalog/src/main/kotlin/com/neovatus/entitlement/catalog/`, `sec/` =
`shared/neoerp-security/src/main/kotlin/com/neovatus/security/web/`, `usr/` = `services/user-service/src/main/kotlin/com/neovatus/user/`.
Unless a line says otherwise, `file:line` is BE at `c4ca5cd6c`.

---

## 0. The answer in brief

- **Every piece of shared data has exactly one owner module.** The owner's service keeps it. Only the owner's codes
  and screens change it. Other modules **use** it: they pick it on their own documents, check it when saving, and may
  keep a display cache. This is ADR-021 D2 ("one owner per dimension; others hold ids only") and ADR-018 §3 (extension
  tables, no copies), made the rule for all shared data.
- **An area is the exception.** Jabran can decide that companies **without** the owner module must still use the data
  (and sometimes keep it). Only then is it an area. Today that applies to items alone (Items scope decision 1). With an
  area, the owner's own endpoints stay reachable when any of the area's modules is on, at company level.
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
| 4 | **Projects** | FINANCE for now (accounts `V60__sb2d_dimension_storage.sql:35`). A Projects and Time module takes them over later "with the same ids" (ADR-021 Q3, `:224`) | FINANCE (`GET /api/accounts/projects`, `DIMENSIONS.READ`, `docs/api/accounts-a0.md:1163`) | HRMS project timesheets: "Needs Accounts … an HR-only company gets no project mode" (App `docs/design/specs/hr-h2-h3.md:707-708`); PAYROLL cost per project; INVENTORY project issue (`inventory.md:316`, "project issue"); PURCHASING and SALES lines (ADR-021 D3); Projects and Time (ADR-035 draft `:28-34`) | ADR-021 D1 (`:43`), Q3 |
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
- user-service has one any-of rule (`usr/application/service/rbac/access/EffectiveAccess.kt:127-131`). An unknown
  answer from org counts as entitled for role editing (`:118-119`).
- **App:** the modules switched on come from the explicit module codes the server sends
  (`composeApp/.../features/auth/data/mapper/AuthSessionMapper.kt:348-361`). The App's module for a permission is
  taken from the code's prefix (`:406-422`; `core/common/.../NeoModuleNames.kt:54-55`). Screens are gated by
  `module in session.enabledModules` (`composeApp/.../ui/shell/NeoShellHelpers.kt:390-393`). So `INVENTORY.ITEM.READ`
  falls under Inventory, and **a Finance-only company would not see item screens the server allows**. A second copy of
  the module filter, by prefix, lives in `composeApp/.../people/presentation/CompanyRoleAccess.kt:30-37` (by
  `git grep`, only tests call it). The entitlement answer has **no areas** (`docs/api/org-entitlements-effective.md`
  §2; bootstrap passes org's answer on, `usr/application/service/app/bootstrap/AppBootstrapService.kt:201-202`).
- **Agreements:** nobody can switch on a module the backend cannot serve (409 `MODULE_NOT_IMPLEMENTED`, org
  `EntitlementService.kt:520-525`). INV-G1: no real agreement may include a module whose base features are not released
  (`docs/operations/hosting-and-go-live-requirements.md:190`). There is **no rule on which modules need which**. By
  `git grep` in org-service and the catalogue, no "needs" or "requires" exists, and payroll's notes mention "a payroll
  company without HRMS" (`docs/agents/payroll-p1/done-s15.md:319`).

---

## 2. The rule, decided once at the source (PRINCIPLES 11)

### 2.1 Five kinds of shared data, one sorting question

Every new kind of shared data is sorted at a module's Define step, with this order of questions:

| Kind | Test | What follows | Examples |
|---|---|---|---|
| **P: platform data** | Every company needs it, whatever it bought | Always on; never an area. Rights come from memberships and ORG/IAM codes (RULES §3, §6) | org places, persons, company facts, the request inbox, pack reference lists (currencies, units, countries, tax templates) |
| **C: shared component, each module's own data** | Same behaviour, but each module's records are its own | A library or pattern in one place (PRINCIPLES 10). Data, codes, features and approval kinds stay with each module. Never an area | approvals and limits (D-209), attachments and file store (ADR-020), document output, events (ADR-019) |
| **E: facet (extension) of another module's master** | It describes another module's record | Owned by the facet's module, keyed by the master's id, with no copies (ADR-018 §3). A facet's module must be on to change it | Sales customer terms, Purchasing lead times, payroll payment formats per bank account, **stock fields of an item** (stock kind, batch and serial, valuation) |
| **O: one-owner master** | Users can only use it while the owner module is on (by a "needs" rule, J-1, or by "no owner, no values") | Owner's endpoints and codes; users pick with the owner's **read** code (U1). Save checked by machine read (V); display cache allowed (C). With the owner off the field is not offered and the screen says what is needed | parties, cost centres, projects (now), departments, free dimensions, tax codes, chart of accounts, company bank accounts, price lists, employees |
| **A: area master** | Jabran decided that companies **without** the owner module use it (and maybe keep it) | Owner's endpoints name the area (U3). Everything else as in O | **items** (decision 1) |

A proxy picker (U2) is not used for new work. The same search, status and validity rules would then live in two
services (PRINCIPLES 10, DRY of knowledge). HR's `GET /cost-centres` stays as the one listed exception (§5.2, K5).

### 2.2 Using versus managing

- **Manage** means creating, changing, deactivating or importing the master data, its settings and its features.
  Only the **owner** module manages, with the owner's codes (prefix = owner, `ModuleCodes.moduleForPermission`), on the
  owner's endpoints. Quick add from a picker calls the owner's create with the owner's code (`building-blocks.md:343`).
- **Use** means picking and reading on one's own documents. The picker reads the owner's endpoint with the owner's
  **read** code. Display authorisation is separate from change authorisation, as in SAP and Business Central (§4).
  The user module's service checks the ids on save through the owner's machine read. It may keep a display cache.
- **Shared management is a stated exception.** An area may say `management = SHARED`. Only then may the owner's
  create, change, deactivate and import codes for the area's **base record** be held where only another module of the
  area is on. It needs a recorded decision (ITEMS: Items scope decision 1, approved 2026-11-21; INV-0b red test "a
  custom role with `INVENTORY.ITEM.CREATE` saves" for a Finance-only company, `inv-0-define.md:531`). Even then the
  following stay the owner's alone, or the facet module's: settings, features, approval kinds and approve codes,
  amount limits, and every facet.
- **What an area may carry:**
  - read codes always;
  - create, change, deactivate and import codes of the base record only with `SHARED`;
  - **never** an approve, confirm, reveal or step-up money code, an `*.APPROVAL_LIMIT.*` code, a settings code, or a
    feature. An area endpoint declares `["*MODULE"]` only (built, `NeoErpSecurityStartupCheck.kt:213-218`).
  - Facets inside an area handler are checked against their own module with the existing gate
    (`EntitlementGate.require` / `check`, `sec/entitlement/EntitlementGate.kt:110-119`). A stock-item field with
    INVENTORY off is refused with `MODULE_NOT_ENABLED` for INVENTORY.

### 2.3 Open-ended: every module states its areas, and tests keep it true

**Catalogue shape (one source; areas are built from the statements, never listed twice):**

- `CatalogModule` gains `areas: AreaUse`, a **required** constructor argument with no default. Its values are
  `AreaUse.None` or `AreaUse.Uses("ITEMS", …)`. Platform modules state `None`.
- `CatalogArea` becomes `(areaCode, displayName, owner, management, decision)`:
  - `owner` is a COMMERCIAL catalogue module;
  - `management` is `OWNER_ONLY` or `SHARED`;
  - `decision` is the record that allows it, e.g. `"Items scope decision 1 (Jabran 2026-11-21)"`.
- The area's modules are its owner plus every module that states it uses the area, in catalogue order.
  `EntitlementCatalog.modulesSatisfying` stays the one any-of rule.

**Automatic tests (names and homes):**

| Test | Where | Fails when |
|---|---|---|
| `ModuleAreaDeclarationTest` (new) | `shared/entitlement-catalog/src/test/…/catalog/` | a module has no statement (the compiler also refuses it); a module names an unknown area; an area's owner is not a COMMERCIAL module or is not among the area's modules; a platform module is in an area; a `SHARED` area has a blank `decision`; the area list differs from the pinned snapshot. Adding a module to an area gives more companies the data, so the snapshot makes it a reviewed diff that is shown to Jabran |
| `CatalogAreaTest` (exists, extended) | same | the current checks: area code is not a module code, unique codes, known modules, built through `CatalogAreas` |
| `AreaStartupCheckTest` (exists, extended) | `shared/neoerp-security/src/test/` | an area endpoint in a service whose `module-code` is **not the area's owner**. This replaces "the area contains the service's module" (`NeoErpSecurityStartupCheck.kt:211`) |
| `AreaEndpointAllowListArchitectureTest` (exists) | `architecture-tests/` | an owner endpoint names an area without a reviewed allow-list entry |
| `EntitlementRuleArchitectureTest` (exists, extended) | `architecture-tests/` | a second copy of the any-of rule, now also checking that org-service's `areas` answer calls `modulesSatisfying` |
| `AreaCodesDatabaseTest` (new; real migrations, as `LocAuthzGateDatabaseTest`) | `services/user-service/src/test/` | a permission whose `entitlement_module` is an area does not belong to the area's owner (by `ModuleCodes.moduleForPermission`); its action is not a read while the area is `OWNER_ONLY`; it is an approve, confirm, reveal, limit or settings code; an area manage code is on a seeded BRANCH-fit or LOCATION-fit role |
| `EffectiveEntitlementsAreasTest` (new) | `services/org-service/src/test/` | the effective answer lacks an area, or works one out at a branch (a branch override must not change it) |
| `NeoAreaGateTest` (new) | App `composeApp/src/commonTest/` | a shared screen or picker ignores `areas[].on`, or App code holds a list of an area's modules |

### 2.4 Levels: company, branch, location

- **An area is always resolved at company level** (RULES §3, levels 1-2). A branch override of any member module never
  turns an area on or off. That includes a branch that switches a module **on** where the company has it off
  (`inv-0-define.md:987`). Feature overrides (level 4) never apply, because an area endpoint names no feature.
- **Shared master data is company data.** An area never holds branch- or location-owned records. Stock per location,
  POS per branch and goods receipt per branch belong to the module and keep its branch checks
  (`inventory.md:193-200`).
- **Where the person acts:** the permission is checked at the person's trusted place (step 3). After LOC-AUTHZ that
  place may be a location, validated by user-service: "an unknown or foreign location id is refused; it is never
  widened to the branch or the company" (`inventory.md:241-244`; backlog `docs/backlog.md:1268`). So a Stock Clerk at a
  location may **read and pick** items with `INVENTORY.ITEM.READ` held there (`inventory.md:308`). **Manage codes of an
  area go only on company-fit roles** (checked by `AreaCodesDatabaseTest`). Until LOC-AUTHZ merges, the existing gate
  holds: no `ITEMS`/`INVENTORY` code on a LOCATION-fit role (`inventory.md:258-266`).
- **A company's own roles** (made at run time) follow the same rule in the role editor. This is LOC-AUTHZ's refusal,
  widened to "an area manage code on a branch- or location-scoped role". It goes in the slice that adds the first area
  manage code (INV-1).

### 2.5 Fail-closed cases

| Case | Answer | Where |
|---|---|---|
| org gives no answer | 503 `ORG_UNAVAILABLE` (a read may use an answer at most 5 minutes old, as for modules) | `EntitlementGate.kt:94` (built) |
| none of the area's modules is on, and one is missing from org's answer | 503 `ORG_UNAVAILABLE`, logged | `:97-101` (built) |
| all answered and off | 403 `MODULE_NOT_ENABLED`, `details {moduleCode: <area>, modules, branchId: null, cause}` | `:102-103` (built) |
| a facet whose module is off | 403 `MODULE_NOT_ENABLED` for the facet's module | the handler, through the gate (§2.2) |
| unknown area, area in a non-owner service, area with a feature, area on a `moduleCheck = false` endpoint | start-up refused | `NeoErpSecurityStartupCheck.kt:155`, `:199-219` (+ owner rule, AREA-1) |
| App: the area answer is missing | same as for modules today (permissions stand in), and the server still decides (ADR-006) | `AuthSessionMapper.kt:344-361` |
| user-service role editing while org's answer is unknown | treated as entitled (`EffectiveAccess.kt:118-119`). It gives no data, because every service checks again per request. Left to the leads (L-2) | — |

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
   `areas: [{areaCode, on, modules, offCause}]`. org works these out with `modulesSatisfying` at company level. It is
   additive and older Apps ignore it.
2. The App shows a shared screen, list or picker when the person holds the code **and** the area is `on` in that answer
   (`NeoEntitlements`, refreshed by `NeoEntitlementRefetch`). It never uses the owner's `NeoModule` and never keeps an
   area's module list.
3. Where the data lives in the navigation: under the owner when the owner module is on, and as a place of its own
   ("Items") reachable from each user module when only the area is on. The destination is the same either way.
4. Pickers follow `building-blocks.md:338-346`:
   - quick add for records, with the owner's create code;
   - "Not found. Add it in ‹place›" for setup data;
   - with the owner module off and no area, the field is not offered and the screen says what is needed (O kind).
5. The refusal text for `MODULE_NOT_ENABLED` with an area code uses the area's display name, in en/nb/sv/da (I18N rule).
6. The role and access grids use the server's per-group `entitled` flag (`RoleDtos.kt:21`), never a prefix rule. The
   prefix filter in `CompanyRoleAccess.kt:30-37` is removed or made to use the flag when the first area code arrives.

### 2.8 From today to the rule

| What | Today (#128) | Change | Slice |
|---|---|---|---|
| ITEMS behaviour | FINANCE, INVENTORY, SALES, PURCHASING; company level; fail-closed | **None.** The same four modules. In the 403, `details.modules` is a set; its listed order becomes catalogue order (two order tests in `CatalogAreaTest` change) | — |
| Catalogue | `CatalogArea` without owner; modules typed in the area | `owner = INVENTORY`, `management = SHARED`, `decision`; FINANCE, SALES, PURCHASING state `Uses("ITEMS")`; INVENTORY is owner; HRMS, PAYROLL, MANUFACTURING, CORE, ORG, IAM state `None`; `ModuleAreaDeclarationTest` | **AREA-1** (BE, `shared/**`, RISK, two seats; after LOC-AUTHZ, before INV-1) |
| Start-up check | area must contain the service's module | the service's module must be the area's **owner** | AREA-1 |
| user-service | any-of rule (built) | `AreaCodesDatabaseTest`; role-editor refusal of area manage codes on branch- or location-scoped roles | test with AREA-1 (fixture row); real rows and refusal with **INV-1** |
| org and bootstrap | modules only | `areas[]` in the effective answer and the bootstrap; `EffectiveEntitlementsAreasTest` | **AREA-2** (BE, additive; before INV-1 App) |
| App | gates by `NeoModule` from code prefix | area gate, "Items" destination, area refusal text, grid by `entitled` flag; `NeoAreaGateTest` | **INV-1 App** |
| Docs | ADR-016 amendment INV-0b | replaced by §6 below; `inventory.md` §4.3 gains the owner, the management rule and the code rule; RULES §3 wording (the lead's, INV-0e1) says an area is "on when any of its modules is on, at levels 1-2" | with Jabran's acceptance; contract in AREA-1 |

---

## 3. The proposed area list now

| Area | Owner | Modules (any one on) | Management | Decision | Added by |
|---|---|---|---|---|---|
| `ITEMS` (items, categories, item units and base prices; not stock) | INVENTORY | FINANCE, INVENTORY, PURCHASING, SALES | `SHARED` for the base record (non-stock and service items with Finance alone); stock facets need INVENTORY | Items scope decision 1, Jabran 2026-11-21; ADR-018 amendment item 4 (D-210) | built INV-0b; owner and statements AREA-1; first endpoints INV-1 |

**Looked at and not made areas (with reasons):**

| Data | Kind | Why not an area (now) |
|---|---|---|
| Customers, suppliers, payment terms, party bank details | O (owner FINANCE) | Sales invoices and purchase bills are Accounts B/C documents, and every machine call checks FINANCE (ADR-018 §1, §7 `:91`), so Sales and Purchasing cannot work without FINANCE. **If** Jabran lets them be sold without Finance (J-1), a `PARTIES` area (owner FINANCE; SALES, PURCHASING) is needed before their first picker |
| Cost centres, projects, free dimensions | O (owner FINANCE; projects move to a Projects module later) | Approved designs say "no owner, no values": H1-10 null until Accounts; "an HR-only company gets no project mode" (`hr-h2-h3.md:708`). **If** Jabran wants HR/Payroll-only companies to keep them (J-2), a `DIMENSIONS` area (owner FINANCE; HRMS, PAYROLL; `SHARED`) |
| Projects after the Projects and Time module exists | O (owner PROJECTS, ADR-021 Q3) | Its Define decides whether projects must exist without that module. ADR-035 draft §9 posts money only through Accounts, so FINANCE is expected beside it |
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
  (`cat/EntitlementCatalog.kt:204`, `:213`), which claim Accounts' parties. **Resolved already** by the approved scope
  renames (`docs/drafts/sales-scope.md:753`, `purchase-scope.md:786`): one owner of parties.
- **K7.** `CatalogAreaTest` pins the ITEMS order FINANCE, INVENTORY, SALES, PURCHASING. Areas built from statements
  come out in catalogue order (PURCHASING before SALES). **Resolved:** the order is not meaningful. `details.modules`
  is read as a set, and the two order tests change in AREA-1.

### 5.3 Open questions (only the truly open ones)

- **J-1 (Jabran; product: what we sell).** Which modules may be sold without which? The catalogue has no "needs"
  rule, so an agreement may list SALES without FINANCE or PAYROLL without HRMS today.
  - **Recommended:**
    - each module also states `needs` in the same catalogue row: SALES and PURCHASING need FINANCE (their invoices and
      bills are Accounts documents, ADR-018 §1, §7); PAYROLL needs HRMS (it reads employees from HR); MANUFACTURING
      needs INVENTORY. FINANCE, HRMS and INVENTORY stand alone (Inventory alone works with valuation off: quantities
      only, Items decision 6).
    - org refuses an agreement or switch that breaks it (409), with a catalogue test.
  - **Effect:** with "yes", no `PARTIES` area is needed. With "no", a `PARTIES` area (owner FINANCE; SALES,
    PURCHASING) must come before the first Sales or Purchase picker.
- **J-2 (Jabran; product: back-office-only HR/Payroll customers).** Should a company without Finance keep cost
  centres and projects for HR timesheets and payroll cost splits? Today's approved designs say no (H1-10;
  `hr-h2-h3.md:708`).
  - **Recommended:** keep "no" now. Decide when Payroll's journal export for books kept elsewhere is planned. A "yes"
    adds a `DIMENSIONS` area (owner FINANCE; HRMS, PAYROLL; `SHARED` for cost centres and projects) in that slice.
- **L-1 (leads; INV-1 Define).** Item numbering and company unit settings sit under `INVENTORY.SETTINGS.UPDATE`
  (`inventory.md:306`), which is owner-only. For an area-only company: are defaults enough (the pack's unit list,
  standard numbering), or do named **area settings** need a `SHARED` settings code? The rule allows only named
  settings, listed in the area's decision.
- **L-2 (leads).** user-service treats an unknown org answer as entitled for role editing (`EffectiveAccess.kt:118-119`).
  Keep it (no data reachable; the services check again) or refuse with 503? It affects modules and areas alike.

### 5.4 Fit check: business types against the rule

| Business | Typical modules | Shared data in play | Works? What must be added |
|---|---|---|---|
| 1 Groups and franchises | FINANCE, HRMS, PAYROLL (+ supply chain) | items, parties, dimensions per company; inherited modules for franchises | Works. Areas follow the company's effective modules (INHERITED included); a group catalogue is a feature, not an area |
| 2 Multi-branch retail and restaurants | FINANCE, INVENTORY, SALES/POS later, HRMS, PAYROLL | items; stock per location; persons at locations | Works **after LOC-AUTHZ**. Location staff pick items with codes held at the location; a branch with INVENTORY off still sees items (company-level area) |
| 3 Service and trading companies | FINANCE (+ SALES, PURCHASING) | service items with Finance alone; parties | Works (ITEMS). Sales or Purchasing without Finance depends on J-1 |
| 4 Service and project companies (IT, consultancy, engineering, agencies) | FINANCE, HRMS, PAYROLL, Projects and Time | service items; projects (Accounts now, Projects module later); hours | Works with FINANCE. HR timesheets need Accounts (approved). The Projects module's Define decides a `PROJECTS` area only if projects must exist without it |
| 5 Shift-based workforces (retail, healthcare, security, cleaning, logistics) | HRMS, PAYROLL (+ FINANCE) | org places, persons, departments; cost centres for cost splits | Works with FINANCE. HR+Payroll alone gets no cost centres: J-2 |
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
>   **use** it:
>   - they pick it with the owner's read code on the owner's endpoint;
>   - their service checks the ids on save through the owner's machine read;
>   - they may keep a display cache refreshed from the owner's events (ADR-018 §3, ADR-021 D2).
>
>   A module's own fields about another module's record are its facets, keyed by that record's id. Shared libraries
>   (approvals, file store, document output) do not share data: each module keeps its own records, codes and features.
>   New pickers do not proxy another module's data (hr-service's cost-centre read is the one kept exception).
> - **No owner, no values.** When the owner module is off and no area covers the data, other modules do not offer the
>   field and say what is needed.
> - **Areas.** An area exists only when Jabran has decided that companies without the owner module use the data. It is
>   a `shared/entitlement-catalog` `CatalogArea`:
>   - `owner`: a commercial module;
>   - `management`: `OWNER_ONLY`, or `SHARED` with the recorded `decision`;
>   - its modules: the owner plus every module that states it uses the area. They are never listed twice.
>   - Every catalogue module states `areas` (`None` or the areas it uses), as a required argument.
>   - The any-of rule lives only in `EntitlementCatalog.modulesSatisfying`. The security library, user-service's
>     `EffectiveAccess` and org's effective answer all read it.
>   - Today: `ITEMS`, owner INVENTORY, used by FINANCE, SALES and PURCHASING, `SHARED` for the base item record (Items
>     scope decision 1, Jabran 2026-11-21; ADR-018 amendment item 4).
> - **Endpoint declaration.** `@ServiceEndpoint` gains `area` (default empty: the service's `module-code`). Only the
>   **owner's** service may name an area, and only on endpoints in the reviewed list
>   (`AreaEndpointAllowListArchitectureTest`). An area endpoint declares `["*MODULE"]` only; a feature belongs to one
>   module. Inside the handler, a facet (for example a stock field of an item) is checked against its own module with
>   `EntitlementGate`.
> - **Check (step 4), fail closed.** After the permission check, an area endpoint passes when any of the area's
>   modules is on, read at **company level** from one org answer. A branch override never turns an area on or off.
>   - no answer, or none on and a module missing from org's answer: 503 `ORG_UNAVAILABLE`;
>   - all answered and off: 403 `MODULE_NOT_ENABLED`, `details {moduleCode: <area>, modules, branchId: null, cause}`.
> - **Codes.** A permission code may have an area as its `entitlement_module` only when:
>   - it belongs to the area's owner;
>   - it is a read code, or, for a `SHARED` area, a create, change, deactivate or import code of the base record.
>
>   Approve, confirm, reveal, limit, settings and step-up money codes, and every feature, stay with their module. Area
>   manage codes go only on company-level roles. The permission itself is checked where the person acts; a location is
>   validated as LOC-AUTHZ requires, never widened.
> - **Agreements.** An area is derived: never sold, never on an agreement, never switched, never counted. It never
>   gives access to the owner module's features, settings, approvals or facets. A module that is unimplemented or not
>   released is never on, so it never satisfies an area (INV-G1). Adding or removing a module in an area is a product
>   decision for Jabran.
> - **App.** org's effective entitlements, and the bootstrap, list `areas [{areaCode, on, modules, offCause}]`. The App
>   shows a shared screen or picker when the person holds the code and the area is on. It never keeps an area's module
>   list and never decides by code prefix.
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
> - **Built so far:** INV-0b (#128): the area, the check and user-service's rule. Owner, statements and the owner-only
>   start-up rule come in AREA-1. `areas` in the entitlement answer comes in AREA-2. The first area endpoints and the
>   App gate come in INV-1. Contract: `docs/api/inventory.md` §4.3.

---

## 7. Plain summary for Jabran (6 lines)

1. Each kind of data used by several modules has one owner module; only that owner creates or changes it.
2. Other modules only pick and read it; if the owner module isn't bought, the field is not offered.
3. An "area" is the exception you approve: today only Items, usable with Finance, Inventory, Sales or Purchasing.
4. Every module, now and later, must state which areas it uses; automatic tests fail it if it doesn't.
5. An area never sells or opens another module's features, and is always decided at company level.
6. Two questions for you: which modules may be sold without which (J-1), and cost centres without Finance (J-2).
