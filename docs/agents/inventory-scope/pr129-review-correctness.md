# BE PR #129 (INV-0c, user V67): correctness seat

**Verdict: FIX.** One MEDIUM finding: the docs change the merge order the lead decided. It is a small docs-only fix. The
migration and the tests are correct and match Define §3.3. After LOC-AUTHZ merges, rebase the PR and check V67 again.

Read only, no Gradle. `git fetch` then `git diff origin/develop...origin/inv/inv-0c-codes` (red `d1cfae9d1`, green
`4243b2fc6`, docs `43cc3d5fb`, report `becd907b4`). Spec: `docs/agents/inventory/inv-0-define.md` §3.3 (branch lines
554-594). Line numbers below are from the PR branch.

## Checks

1. **V67 seeds exactly §3.3. PASS.**
   - The catalogue row is `INVENTORY.SETTINGS.READ`: service `inventory`, `module`/`entitlement_module` `INVENTORY`,
     record label "Inventory settings", action "View".
   - The defaults are exactly `IAM.ORG_ADMIN`, `IAM.ACCOUNTS_ADMIN` (Finance Manager, `standard-roles.md:98`) and
     `IAM.ACCOUNTANT`.
   - The migration adds nothing else. `IAM.SUPER_ADMIN` and the other standard roles get no grant. The DELETE only
     touches the new code.
   - I normalised the temp-table names and diffed V67 against V65. Only the meta row, the defaults row and the change
     note differ, so the version and copy mechanics are V65's (V44/V64 pattern) verbatim:
     - edited copies are decided before the defaults change (V67:42-71);
     - each changed standard role gets a new `role_versions` row and `roles.version` is bumped;
     - unedited copies follow and edited copies keep their set (V67:141-198).
2. **Tags are right for the #128 rules. PASS.**
   - The settings read is a stock-module code, so `INVENTORY`/`INVENTORY` is correct. It is not `ITEMS`, which is only
     for item and category codes (`inventory.md` §4.3).
   - `EffectiveAccess.isModuleEntitled` → `EntitlementCatalog.modulesSatisfying("INVENTORY")` = {INVENTORY}. A
     FINANCE-only company is refused, and no company can have INVENTORY yet (`implemented = false`,
     `EntitlementCatalog.kt:30`; org refuses it at `EntitlementService.kt:522` and `AgreementService.kt:829`, both
     verified).
   - All three default roles fit COMPANY, and copies inherit fits (`RoleService.kt:175`, `:590`, verified). No
     LOCATION-fit role gets the code, so the `LocAuthzGateDatabaseTest` gate holds.
3. **Idempotent and safe on a database with copies. PASS.**
   - The catalogue is an upsert. The defaults use exact DELETE plus INSERT … ON CONFLICT. A version row is written only
     where the set differs from the latest version. Temp tables use IF NOT EXISTS, TRUNCATE and DROP.
   - A second run writes no version and moves no copy.
   - Copies whose `based_on_version` row is missing are skipped by the JOIN; they are not followed.
   - Role writes judge only added codes (`RoleService.kt:515-528`). A company editing a copy that now holds the
     non-entitled code is therefore not blocked.
   - **V67 is free.** I ran `git ls-tree` over every `origin/*` after the fetch: the develop head is V66, and only
     `inv/inv-0c-codes` has V67.
4. **The reds failed for the right reasons. PASS.**
   - The 15 migration tests fail with "No migration with a target version 67", which is the standard red for a
     migration test.
   - The effective test fails on its assertion, and `UserMigrationOrderTest` fails on head 66.
   - The two MP-7 tests pass before V67, as §3.3 asks: green on the empty set, and the planted case proves the check
     can fail. The `RoleServiceRulesTest` addition pins the old ADR-014 rule with a fixture shaped like V67's row, as
     disclosed.
   - **Define corrections, all verified true:**
     - `DatabaseGuardCatalogueTest` lives in accounts-service.
     - `UserFormatsMigrationTest` targets "66".
     - The line refs `standard-roles.md:352` and `:357` are correct.
     - §4.4's old wording was wrong: INV-0c, not INV-1, creates the first `INVENTORY` code. The conclusion the builder
       draws from it is the problem; see M1.
5. **MP-7 and `.CONFIRM`: out of scope for #129, not a gap here.** Reasons:
   - §3.3 and the contract define MP-7 over approve codes. That is the product promise "what you see is what you
     sign": a stock-value approval needs `VALUE.READ`, because the backend hides values without it (decision 18).
   - `APPROVAL_LIMIT.CONFIRM` approves a limit amount, which is shown through `APPROVAL_LIMIT.READ`, not stock values.
     The fitting pair for it is CONFIRM ⇒ `APPROVAL_LIMIT.READ`.
   - The code is seeded by INV-3, so a check here would be empty today. Both J4 holders (Owner, Finance Manager) hold
     both reads.
   - Hand this to the INV-3 brief as L3.
6. **Docs.** `standard-roles.md` §3 Inventory matches `inventory.md` §5 row by row: defaults, L marks, seeding slice
   and the Location Manager's stock rights in words. The developer page is correct. The exceptions are below.

## Findings

**M1 · MEDIUM · The docs reverse the lead's merge order.** `docs/api/inventory.md:250-251` (§4.4) now says LOC-AUTHZ
"merges before INV-1 (… INV-0c's `INVENTORY.SETTINGS.READ` is company-wide …)". Report `inv-0c-report.md:74` says
"Nothing changes in the gate or its order". The lead decided that #129 merges only after LOC-AUTHZ, because it creates
the first INVENTORY code. The workspace backlog row says the same ("MUST merge before … the slice that first creates
`ITEMS.*`/`INVENTORY.*` codes"). The builder's technical argument is sound: the code is company-wide, and no company can
grant it. But the contract must not loosen a lead gate by itself.
*Fix:* make §4.4 say LOC-AUTHZ merges before INV-0c (the first `INVENTORY` code, lead 2026-12-17) and before
INV-0a/INV-1. Make `:270-272` say the same. Align report fact 3. LOC-AUTHZ also writes into §4.4, so resolve this text
at the rebase.

**L1 · LOW · "Never before" contradicts the agreed order.** `docs/api/inventory.md:346-347` says the code is seeded
"with the endpoint that checks it, never before". `standard-roles.md:283-284` has the same "rule 2" sentence. Yet
§3.3:594 has INV-0c merge before INV-0a, and develop has no inventory-service. The order is safe: the code comes first,
so an endpoint never checks a missing code.
*Fix:* reword to "with, or just before, the slice that builds the endpoint checking it (INV-0c before INV-0a, Define
§3.3)".

**L2 · LOW · Two stale or unbacked docs lines.** `inventory.md:349` still says the location roles come "after INV-0b's
G2 test"; `standard-roles.md` §3 says "after LOC-AUTHZ". `standard-roles.md:289` states that Auditor and Accounts
Viewer get **no** Inventory code. The J4 manifest has no column for either role, and Auditor's purpose is "Reads
everything" (`standard-roles.md:101`). Rule 1 asks for empty defaults to be written down as a decision.
*Fix:* change `:349` to "after LOC-AUTHZ". Either mark Auditor and Accounts Viewer as "not in the manifest yet; decided
before INV-1 seeds reads", or have the lead confirm "none" in the manifest. V67 itself is unaffected, because §3.3 is
explicit.

**L3 · LOW (for INV-3) · Gaps in the MP-7 check.** `InventoryCodesMigrationTest.kt:243-248` covers only
`INVENTORY.%.APPROVE` on standard roles.
*Fix in the INV-3 brief:*
- add CONFIRM ⇒ `APPROVAL_LIMIT.READ` when INV-3 seeds those codes;
- for company roles the manifest allows ("a company may grant it"), MP-7 at runtime needs the approve endpoint or the
  role editor to require `VALUE.READ`. Put this on a backlog row; it is not a migration test.

**L4 · LOW · Pre-existing pattern limit, now wider.**
- **The limit:** the SQL copy-follow (V67:42-71, as V44/V64/V65) compares a copy with its full base set. The runtime
  follow also accepts the base narrowed to entitled codes (`RoleService.kt:331-337`), and `customiseAs` narrows new
  copies.
- **What V67 changes:** it puts the first non-FINANCE code on Finance Manager and Accountant (a grep of the migrations
  shows no earlier one).
- **The effect:** any copy of those roles customised after V67 lacks the code. Later SQL migrations will see it as
  "edited" and offer "update available" instead of auto-following. It is fail-safe (no rights gained) but drifts from
  rule 4.

*Fix:* a backlog row for the V44-pattern helper, for example treating base codes whose module is `implemented = false`
as absent. This is not for this PR.

**I1 · INFO.** The rebase after LOC-AUTHZ must check the next free user migration again, in case LOC-AUTHZ adds one.
The workspace backlog row's wording "INV-1, the slice that first creates `ITEMS.*`/`INVENTORY.*` codes" is the lead's to
correct.

**I2 · INFO.** Like V65, the version step writes a row, with the Inventory note, for any standard role whose current set
drifts from its last version, not only the three defaults. On a fresh database no role drifts: the test "a standard role
with no new code keeps its version" passes. The develop-copy run in the report shows only the three holders getting
rows.
