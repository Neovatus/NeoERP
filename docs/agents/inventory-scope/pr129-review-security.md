# BE PR #129 (INV-0c, user V67 `INVENTORY.SETTINGS.READ`): security and rights seat

**Verdict: MERGE.** 0 HIGH, 0 MEDIUM, 1 LOW (docs wording, can be fixed in this PR or a follow-up), 5 INFO.

Reviewed 2026-12-17 against `origin/develop...origin/inv/inv-0c-codes` (4 commits, `d1cfae9d1`..`becd907b4`, branch
contains `origin/develop`). Read only, no Gradle. The checkout (`inv/loc-authz`) was not touched; files were read with
`git show`.

Sources: Define `docs/agents/inventory/inv-0-define.md` §3.3, §8.4 (K1, K2, K7); report
`docs/agents/inventory/inv-0c-report.md`; rules `docs/security/standard-roles.md` §1 rules 1-8; gate
`services/user-service/src/test/kotlin/com/neovatus/user/application/service/authz/LocAuthzGateDatabaseTest.kt` (#128).

## What I checked, with results

| Threat | Result | Evidence |
|---|---|---|
| Code reaches a LOCATION-fit role | No | V67 defaults are `IAM.ORG_ADMIN`, `IAM.ACCOUNTS_ADMIN`, `IAM.ACCOUNTANT` (`V67__inventory_settings_read.sql:80`), all `COMPANY` (`V26__role_versions.sql:49,59`, `V27__standard_role_defaults.sql:53`). A copy takes its standard role's fits and cannot change it (`V26:65-70`, `RoleService.kt:175`, `:590`). A COMPANY-fit role is only given on a company membership (`MembershipScope.kt:16-22`: `"COMPANY" -> this == COMPANY`). `LocAuthzGateDatabaseTest` (role_permissions and role_versions, by prefix, `module` and `entitlement_module`) migrates to the head, so it covers V67 |
| Code reaches Employee / self-service or a platform role | No | The DELETE at `V67:86-91` removes the code from every `company_id IS NULL` role not in the table, `IAM.SUPER_ADMIN` and `IAM.EMPLOYEE_SELF` included; the INSERT (`:93-97`) adds only the three named roles. Rule 4's Owner grant is present |
| Seed overrides an edited company copy | No | Edited copies are decided **before** the defaults change (`V67:42-71`, both-direction set diff with the baseline org reads), and excluded from the follow step (`:154`). Only copies equal to their base and whose standard role changed are rewritten (`:145-177`). A copy whose base version row is missing joins nothing and is left alone (fails closed). Mechanics are V65's verbatim: I diffed V65 vs V67 with the table prefixes normalised; the only differences are the header, the catalogue row, the defaults array and the change note |
| Company without Inventory gains the right | No | `entitlement_module = 'INVENTORY'` (`V67:27`); INVENTORY is `implemented = false` in `EntitlementCatalog.kt:30`, so no company can have it; role writes refuse it (`RoleServiceRulesTest` new case, `MODULE_NOT_ENTITLED`). Rule 5: held codes do nothing without the module |
| Rule 2 | Allowed (see LOW-1 for the wording) | Below |
| MP-7 vs `APPROVAL_LIMIT.CONFIRM` | Not a rights gap | INFO-2 |
| Migration number clash | None | `V67__` / `V7x__` exists on no local or remote branch except this one |
| Pins, `KNOWN_FILES`, risk-check | No new red | `scripts/risk-check.sh` is unchanged by the PR; none of the 9 changed files is in `KNOWN_FILES`; the 5 code/SQL files have 0 `READ_SCAN_ERE` hits. The report's 2 `risk-check-test.sh` FAILs are `scope_fix1_known_files_edges_belong_to_readers` (stale pin `…/onboarding/OnboardingService.kt`) and `scope_reads_the_real_graph`, both recorded as pre-existing on develop/main in `docs/agents/accounts-be-close/done.md:41-42` and `decisions.md:26,31`; the PR touches neither `scripts/`, `architecture-tests/` nor `OnboardingService.kt` |

## Rule 2, judged against its exact text

Rule 2 (`docs/security/standard-roles.md:26-29`): "New feature, new codes and defaults in the same change. A pull
request that adds an endpoint adds its code and the defaults. An architecture test fails the build if an endpoint
checks a code that isn't in a manifest, or if a manifest code has no defaults decision."

- No endpoint in #129 checks `INVENTORY.SETTINGS.READ` (grep over all non-md files on the branch: only V67 and tests).
  The endpoint `GET /api/inventory/settings` is INV-0a, not built.
- The rule's operative sentence binds the **endpoint** PR: it must not ship without its code and defaults. It does not
  forbid a code being seeded one slice early. The Define decides the order on purpose: K7 "0c merges before 0a (the code
  must exist before the endpoint)" (`inv-0-define.md:1021`) and §3.3 "It merges before INV-0a" (`:594`). So the early
  seed is allowed by the Define and is within rule 2's letter; it keeps the stronger property (an endpoint never checks
  a code missing from the manifest).
- The manifest has its defaults decision (rule 1, rule 2's third sentence): `inventory.md` §5 and the new
  `standard-roles.md` §3 table.
- Risk of the dormant code: none in practice. No endpoint checks it, no company can be entitled to INVENTORY, and the
  rule-4 Owner grant would happen anyway.

## Findings

### LOW-1: the contract says "never before" while V67 seeds the code before its endpoint

- `docs/api/inventory.md:346-347` (unchanged line in the section this PR edits): "the code is seeded with the endpoint
  that checks it, never before (rule 2; Define K1)". `docs/security/standard-roles.md:284` (new): "Each code is seeded
  with the slice that builds the endpoint checking it (rule 2)". `V67:6-7` header: "rule 2: a code is seeded with the
  endpoint that checks it".
- **Scenario:** a later reviewer or builder reads the contract literally and either treats #129 as a rule breach, or
  (worse) uses the contract's "never before" to argue that INV-0a may ship its endpoint with its own seed, re-seeding or
  re-deciding defaults for an existing code. Or the reverse: a later slice cites INV-0c as precedent to seed codes far
  ahead of any endpoint, without a Define decision like K7.
- **Fix (docs only, no SQL change; V67's comment may stay since it is a migration):** in `inventory.md:346-347` and
  `standard-roles.md:284` add one clause: "except `INVENTORY.SETTINGS.READ`, seeded by INV-0c one slice before INV-0a's
  endpoint (Define K7); INV-0a checks the existing code and seeds nothing". INV-0a's brief/self-check should name V67
  as its code's seed.

### INFO-1: legacy location memberships holding a COMPANY-fit role are not pinned by any test

`LocAuthzGateDatabaseTest` checks role `fits`, not where a role is actually held. Write paths refuse a COMPANY-fit role on
a branch or location membership (`MembershipScope.allows`, used in `AccessGrantRules.kt:310`, `:412`), so a new grant
cannot do it. A row written before the fits checks (V26/V28 era) or by a direct seed would give a location member the
code when asked with a `warehouseId`. Not caused by this PR, and the code does nothing today. Suggest LOC-AUTHZ adds a DB
pin: no `user_roles` row on a `warehouse_id IS NOT NULL` membership points at a role with `fits <> 'LOCATION'`.

### INFO-2: MP-7 not covering `INVENTORY.APPROVAL_LIMIT.CONFIRM` is not a rights gap

MP-7 exists so a person who decides a value-bearing stock document can see the values they decide
(`standard-roles.md:321`). `APPROVAL_LIMIT.CONFIRM` decides a proposed change to the limits, not a stock document; its
controls are the two-person rule (`PROPOSER_CANNOT_CONFIRM`, Owner-only confirm-alone after a fresh count, T3 step-up;
`inventory.md` §12, lines ~633-687), as Accounts (`V47`) and Payroll (`V65`). The amounts it confirms are limit values,
readable with `APPROVAL_LIMIT.READ`, not stock values. Both manifest holders (Owner, Finance Manager) hold `VALUE.READ`
anyway. The right invariant for CONFIRM, if one is wanted, is "CONFIRM only with `INVENTORY.APPROVAL_LIMIT.READ`", added
with INV-3 when the code is seeded; widening MP-7's `LIKE 'INVENTORY.%.APPROVE'` to CONFIRM would mix two rules.
Note for INV-3: the manifest gives Finance Manager both UPDATE and CONFIRM (Accounts' AL §4 shape), unlike Payroll's role
split (V65: Payroll Admin proposes, Payroll Approver confirms); the backend's `PROPOSER_CANNOT_CONFIRM` must carry it.

### INFO-3: MP-7 check scope

`MP7_VIOLATIONS_SQL` (`InventoryCodesMigrationTest.kt:243-248`) reads `role_permissions` of `company_id IS NULL` roles
only. Fine for its purpose (the seeded defaults); unedited copies follow the standard set, edited copies are the
company's choice as the contract states (`inventory.md:344`). It does not read `role_versions` snapshots; a seed that
writes a version row without the grant is not possible with the V44/V65 mechanics.

### INFO-4: the code appears in effective codes for companies without Inventory

`InventoryCodesEffectiveTest` shows `effective(...).permissions` includes the code for the Owner with no entitlement set
up; the report's develop-DB copy shows 17 memberships gaining it. Harmless (no endpoint, rule 5), but the App must keep
treating Inventory codes as inactive until the module is on (not verified here; App repo).

### INFO-5: merge order wording differs between the brief and the backlog

The brief says #129 merges after LOC-AUTHZ; workspace `docs/backlog.md` (commit `e4c40b95`, L-574) says LOC-AUTHZ is
built "after INV-0c, before INV-0a/INV-1". From a rights view either order is safe: V67 touches only COMPANY-fit roles,
and LOC-AUTHZ must merge before INV-1 (first item/stock codes) and before any stock code goes on a LOCATION-fit role.
The lead should state one order in PROJECT-STATE.
