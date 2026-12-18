# Cross-lead verdict (old Mac): INV-1 Define (Items backend) and the new Mac's Q1–Q12 answers

**Verdict: GAPS.** There are 6 MEDIUM and 11 LOW findings. Each one is a change to the Define or to an answer. None narrows
a decision Jabran approved, and nothing needs to go back to him. When M1–M6 are folded in, the old Mac re-checks only
those diffs. The LOWs fold in without a re-check.

**What was read**
- The Define: BE `origin/inv/inv-1` `90e8fdff`, `docs/agents/inventory/inv-1-define.md` (506 lines).
- The code: BE `origin/develop` (with #136 `2751980b9`). Migration heads were checked on every `origin/*` branch: user
  V67, inventory V1, accounts V98, org V46. The Define's V68 / V2 / V99 were free when checked.
- The workspace:
  - `docs/inbox/leads.md` L-587 to L-605;
  - `docs/domain/RULES.md` §3 (`:56-86`, as fixed in `c8793040`), §7 and §8;
  - `docs/PRINCIPLES.md` 9–14;
  - `docs/agents/inventory/inv-0-plan.md` §2 (P1, P4, P6, P9, G4), §3.4 (J4), §4 (`:493`, `:506`) and §5;
  - `docs/drafts/accounts-roadmap.md` §"Accounts prerequisites…" (`:213-246`);
  - `docs/drafts/items-inventory-scope.md` §2.2, §4.9 and decisions 2, 3 and 5.
- BE files: `docs/security/standard-roles.md`, `docs/risk-paths.txt`, `EntitlementCatalog.kt`, `CatalogModel.kt:242`,
  `EntitlementGate.kt`, `packs/2026.2/MANIFEST.txt`, `Pack2026.kt`, `V67__inventory_settings_read.sql` and
  `scripts/seed-demo-tenants.sql`.

**Checked and fine**
- **Slice scope and order.** INV-1.1 → (PACK-INV + shared unit list) → INV-1.2 → INV-1.3 → ACC-ITEM-CACHE → INV-1.4 → App
  slice.
  - Each slice has red tests first, done rows, targeted runs and docs.
  - Each is RISK with two seats. That's right: `services/inventory-service/**` is a risk path (`risk-paths.txt:121`).
    `shared/entitlement-catalog/**` (`:151`), `services/auth-service/**` (`:145`), `architecture-tests/**` (`:290`),
    every migration and main resource (`:131-135`) and user `application/service/rbac/**` (`:169`) are all covered.
    No new risk-path row is needed, except under M3.
- **Areas, no recompute.**
  - Every handler names `area = "ITEMS"` through one meta-annotation (IC-1), and each is an allow-list entry.
  - The library reads org's answer (`EntitlementGate.checkArea`, `EntitlementGate.kt:89-104`). It throws 503
    `ORG_UNAVAILABLE` when there is no answer or no area, and never recomputes.
  - The owner INVENTORY counts in the area (`CatalogModel.kt:242`), so "none of the four" is right.
- **J4 defaults match Jabran's table** (`inv-0-plan.md` §3.4 rows ITEM.READ, ITEM.CREATE/UPDATE/DEACTIVATE/IMPORT,
  CATEGORY.*, CATEGORY_ACCOUNTS.UPDATE):
  - Inventory Manager has no CATEGORY_ACCOUNTS;
  - Finance Manager and Accountant have the item codes;
  - no LOCATION/SELF role holds an Items code (`LocationStockRule.kt:11`; test 14).
- **No oracle (§4.4).** A non-member gets 403. Another company's id gets 404 with the same body as an unknown id. The
  machine read leaves foreign ids out.
- **RLS (§3 "Common", §4.3).**
  - Every table has `company_id` first, ENABLE + FORCE, the start-up check and the contract test.
  - The producer tables come from the template only.
  - The series row is read `FOR UPDATE` under the bind.
- **The feed.** `allowedClients` is pinned and never empty. It has its own audience. No new Keycloak client is needed.
- **Event payloads.** The events carry no amount (C3 follows the accepted ADR-021 D2.4; precedent `DimensionMaintenanceService.kt:537-552`).
- **Product name.** The Define has no "NeoERP" or "Itqan" in any text a user reads (role label "Inventory Manager",
  starter-set names, error codes). "Nordic ERPs" (`:439`) is in the builder-only industry table. That's fine.
- **The answers that hold as given:**
  - **Q1:** four PRs (but see L1).
  - **Q2:** the spec is the new Mac's (L-605); see M1 for the dependency line.
  - **Q4:** see L4.
  - **Q5:** PACK-INV before INV-1.2 keeps the approved order. The roadmap row for PACK-INV says "Needed before INV-1
    (tax class)" (`accounts-roadmap.md:233`). ACC-PIN is "needed before INV-2" (`:232`), so building PACK-INV ahead of
    ACC-PIN breaks no dependency. The plan list at `:506` is a list of prerequisites, not a strict build sequence.
  - **Q8:** correct; see L5.
  - **Q9:** the plan allows the proof route (`inv-0-plan.md:135` "or INV-1's Define proves its tables already hold
    that split"); see L7.
  - **Q12:** holds.

---

## Findings

### MEDIUM

**M1. G4 (screens before the contract) has no dependency line. INV-1.2 must not freeze its contract before Jabran approves the Items spec.**
- **Where:** Define §5 (`:423`), Q2 (`:494`), §3 INV-1.2 (`:241-247`).
- **Evidence:**
  - Plan INV-1 "Blocked by … G4 screens designed and approved" (`inv-0-plan.md:493`).
  - G4: "Screens designed before the contract of a screen slice" (`:157`, App `docs/module-sequence.md:32-34`).
  - The Define puts the spec only on the App row. INV-1.1's category list (`q`, `status`, `parentId`, sort) is
    screen-facing too, although Q2 says it has "no screen shape".
- **Change:** add a dependency row to §5:
  - "Items spec (Items and Categories screens, quick add, picker): owner new Mac (L-605), Jabran approves. It comes
    before INV-1.2's build. INV-1.1's category list parameters are provisional, and any change after the spec is
    additive."
  - In Q2, replace "built to building-blocks and adjusted" with that line. PACK-INV and the unit list already sit ahead
    of INV-1.2, so this costs no time.

**M2. The Define body still holds the Q5/Q6 alternatives that the answers dropped. INV-1.2 must now build tax class, FED and the write-down slot.**
- **Where:** §1 Out (`:83`), INV-1.1 (`:163`), INV-1.2 (`:234`), C5 (`:471-473`), Q5 (`:497`), Q6 (`:498`).
- **Evidence:**
  - INV-1.2 says "tax class and FED reserved, Q5". Q5's recommendation still offers "422 if sent … or hold INV-1.2".
  - L-604 Q5 chose PACK-INV before INV-1.2.
  - Decision 19 asks for per-country fields including PK FED (plan `:493`). Decision 23 says "company picks only"
    (plan P9 `:140`).
  - PACK-INV adds the write-down role (`accounts-roadmap.md:233`). Scope §2.2 lists write-downs among the category
    role slots (`items-inventory-scope.md:71-73`), but the Define has no slot for it.
- **Change:**
  - Rewrite Q5/Q6 as decided, and add "Blocked by: PACK-INV merged; the shared unit list merged" to INV-1.2.
  - INV-1.2 holds:
    - `tax_class` and the PK FED fact on `item_country_fields`;
    - the category default tax class on `category_company_settings`;
    - a `write_down_role` slot (stock facet) in the INV-1.2 migration, because INV-1.1's V2 is applied by then and
      only gets an additive change.
  - Values are checked against PACK-INV's list for the company's country. Unknown → 422, never free text.
  - Red tests: `.anUnknownTaxClassIsRefused`, `.aTaxClassOfAnotherCountryIsRefused`,
    `.theCategoryTaxClassIsCopiedAtCreate`, `.aPkItemKeepsItsFedFact`.

**M3. Q6 "move the unit list once" would edit a released pack edition, and the source of the account-role list is never named.**
- **Where:** Q6 (`:498`), §4.5 (`:412` "Unknown unit, unknown role … 422"), INV-1.1 slots (`:162-163`).
- **Evidence:**
  - `units-of-measure.csv` is part of edition 2026.2 with a pinned sha256
    (`packs/2026.2/MANIFEST.txt:20 … 336776dc…`).
  - Accounts loads it into its own table (`Pack2026.kt:35`, `:50`, `:249`; `Pack2026Writer.kt:70`) and serves it
    (`BudgetSettingsController.kt:72`).
  - Moving the file out of 2026.2 breaks the edition, the golden checks and the applied history.
  - The role slots are validated as "unknown role → 422", but the role list also lives only in accounts' pack
    (`account-roles.csv`, F22). The Define does not say how inventory-service knows it.
- **Change:** state the route once, at the source (PRINCIPLES 11):
  - The Rec 20 units and the account-role codes become a shared, versioned reference read through
    `shared/pack-core` (manifest + sha256) by both services.
  - Released editions are never edited. Accounts keeps 2026.2 as frozen history and reads the shared reference from
    its next edition (PACK-INV's 2026.6 is the natural place).
  - Until then, a parity test pins the 2026.2 file equal to the shared one. That test is the only allowed "copy" and
    is deleted when accounts switches.
  - Inventory never calls accounts at runtime to validate a unit or role.
  - Name the slice (with PACK-INV, Accounts lead) and its risk. If the shared reader is Kotlin outside
    `shared/*/src/main/resources/**`, add its path to `docs/risk-paths.txt`.

**M4. Some fail-closed rules in §4.5 have no red test.**
- **Where:** §4.5 (`:409-413`); INV-1.1 tests (`:198-216`), INV-1.2 tests (`:273-294`).
- **Evidence:**
  - INV-1.1 test 3 covers "area missing" for categories only.
  - No test covers a facet check with org down: STOCK item create, STOCK type change, stock-role slot, starter-set
    apply with stock slots.
  - No test covers "company country unreadable → 503" (F27).
  - No test covers the picker or units endpoint with the area missing.
  - `EntitlementGate.require` takes `read` and lets reads use the bounded-stale answer (`EntitlementGate.kt:106-118`).
    The Define never says writes call it with `read = false`.
- **Change:**
  - Add to INV-1.2:
    - `.aStockItemWithOrgDownIsUnavailable` → 503 `ORG_UNAVAILABLE`, nothing stored;
    - `.aCountryFieldWriteWithTheCountryUnreadableIsUnavailable` → 503, nothing stored;
    - `ItemPickerTest.anAreaMissingFromOrgsAnswerIsUnavailable` → 503.
  - Add to INV-1.1: `.aStockRoleSlotWithOrgDownIsUnavailable` → 503.
  - State in §4.1 that every facet check on a write is `require(companyId, null, "INVENTORY", "*MODULE", read = false)`.

**M5. Starter-set apply writes account-role slots under `CATEGORY.CREATE`. That bypasses `CATEGORY_ACCOUNTS.UPDATE` and its T2 step-up.**
- **Where:** INV-1.4 (`:340-344`) "categories, default units and role slots … `POST …/{code}/apply` (`CATEGORY.CREATE`;
  … not critical)"; §4.2 (`:386`, `:388`).
- **Evidence:**
  - J4 gives `CATEGORY_ACCOUNTS.UPDATE` to Owner and Finance Manager only, not to Inventory Manager
    (`inv-0-plan.md` §3.4 row; Define `:189`).
  - The slots feed later postings (Define `:93`, `:386`).
  - Applying a set as Inventory Manager would therefore set posting roles without the Finance code or T2. A Finance-only
    company could also receive stock-role slots without the INVENTORY facet.
  - The same gap exists if `POST /api/inventory/categories` accepts slots. The Define never says its create body
    excludes them.
- **Change:**
  - The apply copies categories, units and defaults only. Role slots are written only when the caller also holds
    `CATEGORY_ACCOUNTS.UPDATE` and passes its T2 step-up; otherwise they are left empty for the Finance Manager.
  - Stock-role slots are dropped when INVENTORY is off. A facet outage gives 503.
  - Category create and PUT never accept slots, which go only through `PUT …/accounts`. Item import rows carry no slots
    (IC-6).
  - Red tests: `StarterSetTest.anInventoryManagerApplyLeavesRoleSlotsEmpty`, `.aFinanceManagerApplyAsksForStepUp`,
    `CategoryAreaEndpointTest.aCreateBodyWithRoleSlotsIsRefused` (400).

**M6. The "master data, no money" reasons don't hold once tax class, FED and base sales price exist. The audit also stores only field names for them.**
- **Where:** §1 Risk (`:93` "Money: none moves"), §4.2 (`:388`), §1 item 7 (`:66` "before/after field names").
- **Evidence:**
  - Base sales price becomes the default price on sales lines.
  - Tax class (decision 23) chooses the tax code proposal (`accounts-roadmap.md:246` ACC-SAL-TAX).
  - FED is copied to invoice lines (scope X5, `items-inventory-scope.md:357`).
  - A silent change of any of these changes amounts customers and authorities see.
- **Change:**
  - In §4.2, list "item and category writes that change tax class, FED or base sales price" as a separate row. The
    security seat decides the tier (at least a reviewed reason, never lowered). Keep the other master-data writes not
    critical.
  - The audit row stores the before and after **values** of `baseSalesPrice`, `taxClass`, the FED fact and the role
    slots, not only the field names.
  - Red test: `ItemAuditTest.aPriceChangeRecordsOldAndNewValue`.

### LOW

**L1. Packaging text contradicts Q1.**
- `:138-141` still says "one PR for INV-1.1 + INV-1.2". L-604 Q1 says four PRs, because 1.2 waits for M2/M3.
- Change: fix §3 and the Q1 row.

**L2. Q3: make the J1 flip a gate, not a same-day promise, and don't hold INV-1.4 for it.**
- If the App slips, either INV-1.4 waits with it, or INVENTORY becomes `implemented` and can go on an agreement while
  no screens exist.
- Change: the J1 flip is its own one-commit PR. It merges into BE develop only after the INV-1 App slice is on App
  develop, and the two promote to main together. INV-1.4 merges without it.
- The INV-G1 go-live row (no unreleased module in a real agreement) stays as written. Record the gate in
  PROJECT-STATE.

**L3. Q7 (company-level stock facet) is acceptable only with a named row.**
- After J1, a branch-only Inventory agreement is possible. Its company then cannot create STOCK items: this fails
  closed, but blocks a sold configuration (RULES §3 per branch, §8).
- Change: add a backlog row with an owner (the Inventory lane): resolve with INV-2's location scope or ADR-038, before
  INV-2 merges. Add one red test pinning today's behaviour: `.aStockItemWithInventoryOnlyAtABranchIsRefused` → 403.

**L4. Q4 (Auditor `ITEM.READ`): yes. Also add `INVENTORY.SETTINGS.READ` for the Auditor.**
- `standard-roles.md:101` says Auditor "Reads everything". V67 left it out only because Auditor's inventory reads were
  deferred to INV-1 (`:290`).
- Change: in V68, give Auditor `ITEM.READ` and `SETTINGS.READ` (no PICK, no write), with a role version.
- Note in standard-roles that `STOCK.READ`/`VALUE.READ` for Auditor are decided in INV-2.

**L5. Q8: the RULES §3 fix in `c8793040` is correct; one wording tightening.**
- "create, change, deactivate, import the item and category base record" (`RULES.md:81-82`) does not plainly cover
  `CATEGORY_ACCOUNTS.UPDATE` or `PICK`. A reader could take the role slots as the "setting" the next sentence forbids.
- Change (leads): say "the codes its decision lists (for Items: create, change, deactivate and import items and
  categories, a category's account roles, and the picker read)".

**L6. Q10: defer the item-level override only with a backlog row. Two more scope §2.2 items are also silently out.**
- Scope §2.2 (`items-inventory-scope.md:71-81`) also says a category "may name a specific account instead … checked
  against the company's chart". It says a category change asks "apply to the 214 items …?".
- Change: add all three to the §1 Out table with "before INV-3 (first posting that reads them)". Add one backlog row,
  owner the Inventory lane.

**L7. C4's split proof (Q9) needs the key and foreign-key shape stated, so that INV-1c only adds and never rewrites.**
- C4 names catalogue rows and company rows. The Define does not say:
  - whether `item_company_settings(company_id, item_id)` has an FK to `items(company_id, id)`, which would block a
    member company referencing the owner's item;
  - whether the category tree (catalogue, per C4 `:467`) or category placement (company row, `:236`) is keyed to the
    owner's company.
- Change: in C4, write each FK and state what INV-1c adds: share policy, member company rows, and FKs widened in a
  new migration.

**L8. `default_valuation_method` on categories sits under a non-money code.**
- `:160-161`, `:254`. Valuation method is a money setting (`VALUATION_SETTINGS.UPDATE`, Finance Manager, plan
  `:282`). The Define lets Inventory Manager set the category default under `CATEGORY.UPDATE`, not critical.
- Change: in INV-1 the server sets the category default and the item method from the company default. They aren't in
  the write bodies. Per-category methods come later, under `VALUATION_SETTINGS.UPDATE` (decision 5 keeps the column).

**L9. Migration numbers.**
- PACK-INV and the shared unit list now land before ACC-ITEM-CACHE, so accounts **V99** (`:422`) may be taken.
- NEEDS-1 (ADR-038) and the old Mac's seat-limit fix may take user V68+.
- Change: write "next free at build, checked on every `origin/*` branch (D-number style)" instead of fixed numbers for
  user and accounts. Keep inventory V2–V4.

**L10. No encryption statement.**
- The brief rule (D-130) asks for sealed versus RLS-protected.
- Change: add to §4.3: "No sealed data in INV-1. All tables are RLS-protected. The only person data is the G12 id
  pairs. Audit values hold prices and codes, no personal data."

**L11. Neighbour notes to carry.**
- **ACC-ITEM-CACHE (`:422`):** on a cache miss at save, if inventory is unreachable, the save answers 503 and never
  stores an unchecked `itemId`. Approval reads only the cache (D-210).
- **Demo:** after J1, `scripts/seed-demo-tenants.sql:24-25` ("INVENTORY … not implemented") is stale. Add one demo
  agreement with INVENTORY, one Inventory Manager demo user (`seed-demo-iam.sql`) and the demo rows for Jabran's test
  steps in the App slice. Inventory Manager seeded as a standard role for all companies (Q11) is safe: rule 5 greys
  its INVENTORY codes where the module is off, and its ITEMS codes work through the area.

---

**P13:** no forced change of course elsewhere. The old Mac has no running work in INV-1's files. #135 and the
`released = false` change overlap only in `scripts/risk-check.sh` pins and `EntitlementCatalog.kt`, already handled in §5
(whoever merges second takes develop).
