# INV-0 plan and Inventory first-round readiness

Status: **draft for the lead and Jabran**, docs only. Nothing is built from this until the leftovers (L-401) are merged
and Jabran answers the decisions in §5. **Refreshed 2026-12-17** (PRINCIPLES 12, L-496/L-499/L-500). The independent Fable
verdict (`docs/agents/inventory-scope/fable-verdict-2026-12-17.md`) said READY AFTER FIXES; fixes F1-F18 are applied
the same day (each fix and where: `docs/agents/inventory-scope/refresh-2026-12-17.md` §8). Jabran decided J1-J5 as
recommended (§5). The old Mac's cross-lead read (`docs/agents/inventory-scope/read-oldmac.md`, L-510) said GAPS
(1 HIGH, 6 MEDIUM, 7 LOW, no re-ask); every item is folded in (table in the refresh file §9), re-read at BE
`origin/develop` **`6eb2610cf`** (7 commits after `ef98c8130`, incl. BE #117). Next: the old Mac re-checks the changes,
then the INV-0 Define.

## Refresh 2026-12-17

Re-read against BE `origin/develop` **`ef98c8130`** (was `086a16b79`, 81 commits later: DS-PERSON-1 B2/B3, ADR-037,
build rule R1) and App `origin/develop` **`e729997f9`** (was `f8fcffc50`, 171 commits later: DS-PERSON-1 A1-A3 and B3
App read, CSV guard), read with `git show` / `git grep` only. Every code citation in this file is now at those heads;
a citation that moved is corrected in place. Full change list, sources table and the brief for the verdict seat:
`docs/agents/inventory-scope/refresh-2026-12-17.md`.

What changed, and why:

1. **J1-J3 unchanged in substance; J4's table changes; J5 is new and covers counts only.** J1-J4 in §7 are the four
   questions JABRAN-TODO's INV-PUR row names. J4's body table (§3.4) applies the Fable amendment the question already
   carried (2026-12-16, `docs/drafts/fable-verdicts-2026-12-16.md` §A2): adjustment and count approval default to the
   Finance Manager and Owner; blind counting moves to the money-and-control settings. The verdict of 2026-12-17 adds
   two rows (F2, F8): `INVENTORY.MOVE.APPROVE` also defaults to the Finance Manager and Owner (refresh Q4, AGREE with
   two additions), and blind receiving (Purchase GR13, moved to Inventory in Purchase round 3) joins the
   money-and-control settings. **J5** (§5) asks only about counts: may the Owner approve their own count, with a
   reason, when nobody else can (F1)? Adjustments, write-downs and moves stay under rule 7 and the 4.11 flag (G8), no
   question. The lead copies J4 and J5 from §7's final list into the INV-PUR row; Purchase's 1-19 are untouched.
2. **Connectors and libraries (PRINCIPLES 9, ADR-037 accepted 2026-12-16, L-442/L-444/L-449/L-451-L-455).** New gap
   G13: Inventory's outside services and replaceable libraries go behind ports and adapters. Spreadsheet **input** is
   shared already (`shared/xlsx-reader`, "JDK only ... never poi or another XLSX library for input",
   `shared/xlsx-reader/build.gradle.kts:9`, `:17`), so item import is not blocked (corrected by F5). Spreadsheet and
   PDF **export** libraries are imported in service code today (Apache POI: `XlsxExportWriter.kt:3-10`,
   `EmployeeExportService.kt:14-15`; OpenPDF: `PdfExportWriter.kt:3-7`); moving export into a shared part is the
   shared owners' work before INV-8 (refresh Q2). Libraries go in build rule R2's "only the adapter imports X" table;
   only the FBR reference read is an ADR-037 D8b row (refresh Q3, corrected by F6).
3. **People by id (DS-PERSON-1, lead decision D2′ of 2026-12-16).** New gap G12: every person field on an Inventory
   document stores the IAM user id and the name from the token's `name` claim (`fullName` only since B0,
   `JwtCustomizerConfig.kt:109`), and reads send `personIdOf` ids. The helper lives only in accounts-service today
   (`Journal.kt:71`), so INV-0 asks for it in a shared library first (PRINCIPLES 11), not a copy.
4. **Critical-action step-up from day one (D-115, D-129).** New gap G11: inventory-service adopts the shared step-up
   kit in INV-0a (challenge table, coverage test), and the INV-0 contract lists every planned Inventory write with a
   proposed tier (T3 for auto-post limit changes and every Owner's-own approval, F3). The old line "Step-up: none in INV-0" is replaced (§3.4).
5. **Posting path facts re-read.** The machine posting path refuses an item on every line
   (`MachinePostingService.kt:265`, `itemAllowed = false`): this closes a "Not verified" row and becomes G10. The
   year-end item check moved (`YearEnd.kt:56`, `:69-72`). ACC-YE-ITEM is **renamed ACC-ITEM-LINES** and covers both
   (one Accounts slice for "a posting line can carry an item"). 5.13a is still not built (only a comment,
   `PostingLineValidator.kt:27`), and Payroll agrees Inventory may be its first user (L-405).
6. **ORG-SEC-1 has its named test** (`OrgIsolationTest.kt:115`; backlog row marked DONE): a §6 row is closed.
7. **Design system (App `docs/design/`).** INV-1's Define now names the shared parts it must use, the DS-PERSON-1
   building block (still "Proposed, awaiting approval", `building-blocks.md:992`), and OC-5 sticky tabs, which are not
   built (backlog:1193) and which Fable placed before the first new-module record screens (verdict Z-B2-16): new G14.
8. **Purchase interfaces** (draft, owned by the old Mac, not edited; re-read at its decided text, WS `4c81e6e`): listed in
   §3.6 with the receipt tolerance per item or unit group that Fable's Purchase 9 note puts on the item master, and
   blind receiving, now an Inventory setting (F8, F12).
9. **Product fit** (new section §8) and named **Sources** (§9) and **Not verified** (§6) sections (PRINCIPLES 12 as
   widened 2026-12-17, R5). One conflict decided there from our own rules: an auto-post limit of `0` must not read as
   "unlimited" (RULES §10 wording, `RULES.md:192`).
10. **Fable fix round (2026-12-17).** Besides the items above: the auto-post limit and its changes follow Accounts'
   approval-limit pattern whole, including the lone `confirmed_alone` path (F4, G9); ADR-036's data shape is accepted
   before INV-1's first item migration (F9, P4); the INV-0 contract names Pakistan's Annex-H1 and Annex-J facts (F10,
   §3.6) and a free-text "counted by" for counters who are not users (F14, Norway's count record); `LANDED_COST_CLEARING`
   is reserved in the posting shape (F13); eight stale line numbers are fixed (F7, F11, F12); unsourced reference-system
   lines are dropped (F16).
11. **Old-Mac cross-lead fixes (2026-12-17, `docs/agents/inventory-scope/read-oldmac.md`).** The any-of rule is
   defined once in `shared/entitlement-catalog` and read by both the security library and user-service (H1, G1, §3.3);
   the auto-post limit is decided at the approval-limits source, with no settings amount (M1, G9); GRNI and the
   landed-cost kind are named as control-kind work in ACC-STOCK-LINES (M2, §4); the go-live gate rows are the lead's
   (M3, §4); risk labels raised (M4, §3.1, §4); 5.13a's Define owns the path ACC-PIN and ACC-ITEM-LINES build on (M5,
   §4); the branch override is written into the RULES §3 wording (M6, §3.3, §3.6); seven LOWs (refresh file §9).

Progress notes:
- 2026-12-16 06:00: facts gathered against BE `origin/develop` `086a16b79` and App `origin/develop` `f8fcffc50`
  (read with `git show` / `git grep`, no checkout). Writing.
- 2026-12-16 06:40: plan written; §6 lists what was not checked.
- 2026-12-16 (round 2): fixes for review 1 (`docs/agents/purchase-scope/review-1-opus.md`, I1-I8, with the joint
  points P1, P6, P7, P8, P13 of the Purchase scope). New facts read on BE `origin/develop` `086a16b79` only with
  `git show` / `git grep`. §7 lists every finding and where it changed; §5 is the final decision list.
- 2026-12-17 (refresh): re-read at BE `ef98c8130` / App `e729997f9`; see "Refresh 2026-12-17" above. Product fit in
  §8, Sources in §9.
- 2026-12-17 (cross-lead fixes): H1, M1-M6 and L1-L7 folded in after re-reading each cited line at BE `6eb2610cf`
  (`V24__permission_metadata.sql:24`, `EffectiveAccess.kt:110-117`, `RoleService.kt:911`, `:944`,
  `AccessGrantRules.kt:420-422`, `V10__a1_journals.sql:51-53`, `V6__a0_baseline.sql:46`, `:79`, `V25:54-59`, `V31:21`,
  `account-roles.csv:29`, `accounts-c.md:335`, `:362`, `:1460`, `V98__person_names_optional.sql:1-16`, payroll
  `V42:69`, `EntitlementCatalog.kt:181`, `:186`) and the decided Purchase scope (WS `4c81e6e`).
- 2026-12-17 (Fable fix round): F1-F18 applied. New reads at the same heads: `shared/xlsx-reader/build.gradle.kts`,
  `PdfExportWriter.kt`, `PolicyChecks.kt`, `critical-actions.md:189`, `:260-262`, `:285`, `:288`, `:293`,
  `accounts-approval-limits.md:186-187`, `:323-324`, and the Purchase draft (read only; citations now at the decided text, WS `4c81e6e`, L2).

Inputs: approved scope `docs/drafts/items-inventory-scope.md` (§10, decisions 1-25), Fable settlement
`docs/agents/inv-scope/fable-settlement.md`, `docs/PRINCIPLES.md`, `docs/process/workflow.md` (step 1 Define, J-6).
Short names: **BE** = `NeoERP-BackEnd`, **App** = `NeoERP-App`, **WS** = this workspace. A BE or App citation is to
`origin/develop` at the refresh heads (BE `ef98c8130`, App `e729997f9`); the citations carried over from `086a16b79`
were re-checked there; the verdict found eight that had moved (F7, F11), now corrected in place, so every line number
in this file is at the refresh heads. Line numbers in the scope that moved since 2026-11-21 are corrected here (for
example `BATCH_SERIAL` is now `EntitlementCatalog.kt:183`, not `:175`).

## 1. What changed since the scope was read (2026-11-21, BE `phase/4`)

- **A per-feature "released" flag exists.** `CatalogFeature.released` ("Coming later", Jabran 2026-11-15) is in
  `BE/shared/entitlement-catalog/.../CatalogModel.kt` (doc block above `data class CatalogFeature`). Org refuses to
  switch an unreleased feature (`BE/services/org-service/.../entitlement/EntitlementService.kt:528-531`,
  `FEATURE_NOT_RELEASED` at `:720`) and the App already shows it as "Coming later"
  (`App/composeApp/.../entitlement/domain/EntitlementModels.kt:70`; `CompanyModulesTab.kt:1114`). The scope's worry that
  "only the module has an implemented flag" (decision 14) is solved by data: hiding `BATCH_SERIAL` is now a one-word
  catalogue change, with no migration (V41's catalogue is a frozen temp copy, `V41__fe_upgrade_entitlement_rows.sql:16-26`).
- **RLS from the first migration is a proven pattern.** Payroll v2 and HR v2 were built on it:
  `BE/services/payroll-service/src/main/resources/db/migration/V7__payrollv2_foundation.sql:3-20` (roles checked,
  owner-only), `:37-76` (setting functions), `beforeMigrate__payroll_migration_flag.sql` (migration flag), shared binder
  `BE/shared/tenant-security/.../binding/TenantTransactionBinder.kt:70`.
- **Per-account dimension rules (4.14) are built** (`BE/.../accounts-service/.../db/migration/V80__dimension_rules.sql`;
  `item` is one of the ten known dimension names, V80 guard block).
- **ORG-SEC-1 is fixed in code and tested**: location create looks the branch up through the company scope
  (`BE/services/org-service/.../warehouse/WarehouseService.kt:40-41`,
  `.../adapter/branch/BranchRepositoryAdapter.kt:37`), and `OrgIsolationTest.warehouseCreateWithOtherCompanysBranch404NothingWritten`
  (`BE/services/org-service/src/test/.../OrgIsolationTest.kt:115`) names the case; WS `docs/backlog.md:149` is marked
  DONE (refresh 2026-12-17).
- **New gaps the scope did not name** (§2.2): the shared security library checks one module per service, so "Items on
  from any of four modules" (decision 1) has no mechanism; the shared tenant library has no stock-location scope; and
  decision 22 (manual journals on stock accounts refused) needs an Accounts change.

## 2. Prerequisite status

### 2.1 Every scope §9.1 row

Risk words: **money**, **security**, **statutory**, **none**, as the workflow risk switch uses them.

| # | Prerequisite (scope §9.1) | Status | Evidence on develop | Smallest slice that would finish it | Repo | Risk |
|---|---|---|---|---|---|---|
| P1 | AccountsPostingV2 core (5.13a) and machine client config | **Partly** | Machine posting v1 exists with config pinning `{clientId, sourceModules, journalTypes, controlKinds}` (`accounts-service/.../configuration/posting/PostingConfiguration.kt:21-33`); source module `INVENTORY` already maps to entitlement `INVENTORY` (`.../posting/MachinePostingService.kt:43`); IV is machine-allowed (`V10__a1_journals.sql:34`, backlog:86). But all four posting handlers still pin only the test client at compile time (`.../internal/postings/MachinePostingController.kt:39`, `:61`, `:73`, `:86`; `AccountsMachineReadScopes.kt:44`), so the backlog row (now WS `docs/backlog.md:91`) is still true. **Refresh:** the machine path also refuses an item on every line (`MachinePostingService.kt:265`, `WireDimensions.refuseUnsupported(merged, itemAllowed = false, …)`); the stock location is accepted (`domain/journal/Posting.kt:24`; `shared/dimension-contracts/.../DimensionSetV1.kt:15-26` carries `itemId`). See G10. The 5.13a core (source outbox, exactly-once, posting status, daily tie-out, alert list; WS `docs/drafts/accounts-roadmap.md:151`) is not built: no `AccountsPostingV2` code (grep finds only a comment, `PostingLineValidator.kt:27`), and payroll-service has no posting code. | (a) **ACC-PIN**: `allowedClients` read from the pinned-client config (or the Inventory client added), with a start-up test. (b) **5.13a core** as its own Accounts flow (decision J2). Both before INV-2. Payroll agrees Inventory may be the first user; A5 then takes the same core with the small-totals carry (L-405; WS `docs/backlog.md:922`). | BE | money, security |
| P2 | Domain-event relay consumers (ADR-019) | **Partly** | Shared producer and consumer library: `BE/shared/domain-events/` (`ConsumerPoller`, `InboxProcessor`, `DomainEventFeed`). Feeds: org (`OrgEventsController`, `OrgEventsV2Controller`), accounts (`AccountsEventsController.kt:27`, pinned to the realtime client only), user (`IamEventsController`). Consumers: realtime-service (`AccessEventHandlers.kt`, `ActionFinishedHandler.kt`), payroll (`infrastructure/client/OrgEventsFeedClient.kt`, `V35__payroll_org_events.sql`). Accounts writes `accounts.sales_invoice.posted`, `accounts.purchase_bill.posted` (`AccountsDomainEventWriter.kt:30`, `:55`). Missing: an Inventory feed, Accounts consuming it (item display cache, decision 1), and Inventory as a client of the accounts feed. | Inventory feed skeleton in INV-0a; Accounts item-cache consumer with INV-1; Inventory pinned on the accounts feed with INV-3. | BE | security |
| P3 | ADR-026 row-level security decided | **Done** | Accepted (WS `docs/drafts/ADR-026-row-level-security.md:4`); built for hr and payroll (P1 evidence in §1). Accounts R2/R3 are not needed by a new service. | — (INV-0a copies the payroll pattern) | — | — |
| P4 | Cross-company scope ADR (written in INV-0) | **Not started** | No file. ADR-018 still lists group-level shared masters as out of scope (`BE/docs/adr/ADR-018-parties-and-ledger-documents.md:96`). Next free number: **ADR-036** (029-034 are reserved by WS `docs/agents/arch1/gap-map.md`; 035 is time and attendance). | INV-0e writes the draft (outline in §3.6). Jabran accepts items 2, 3 and 5 (what crosses, who owns a shared row, the RLS share rule) **before INV-1's first item migration**, since an applied migration is frozen, or INV-1's Define proves its tables already hold that split (F9); the rest before INV-1c. | WS | security |
| P5 | Org fixes: Returns type, ORG-SEC-1, inactive-branch create | **Partly** | ORG-SEC-1 done in code and tested (§1, `OrgIsolationTest.kt:115`; refresh 2026-12-17). Returns still refused: `CreateWarehouseRequest.kt:16` and `UpdateWarehouseRequest.kt:10` accept only `WAREHOUSE|STORE`, while `WarehouseType.kt:3` has `RETURNS`. Inactive branch: `WarehouseService.create` (`:36-50`) never checks branch or company status (backlog:142 true). Decision 25 (Org asks Inventory before deactivating a location) not built: `deactivate` checks only the default location (`:94-111`). | **ORG-INV**: Returns type accepted (BE + App stock-locations form), create refused under an inactive branch or non-active company, a named cross-company test; decision 25's hook with INV-2 (it needs Inventory's on-hand read). | BE, App | security |
| P6 | Account rules 4.14 and a pack edition (item tag on COGS-type accounts, write-down role) | **Partly** | 4.14 done (`V80__dimension_rules.sql`). Pack edition not done: the latest edition is 2026.5 (`packs/2026.5/MANIFEST.txt`); no account allows `item` (for example `packs/2026.2/se-bas.csv:29` 1460 = `branch|stock_location`, `:158` 4010 = `branch|cost_centre|project`); roles exist for `COGS`, `GRNI`, `INVENTORY`, `INVENTORY_ADJUSTMENT` (`packs/2026.2/account-roles.csv:14`, `:29`, `:39`, `:40`) but none for the write-down provision; provision accounts exist only as subtype `INVENTORY_PROVISION` (1490; NO 1498: `packs/2026.2/base-ifrs.csv:41`, `no-ns4102.csv:36`), none in SE. Refresh: editions 2026.3-2026.5 hold no chart or role file (2026.3: parameters, retention, templates; 2026.4 and 2026.5: subtypes, layouts, tax files; `INVENTORY_PROVISION` appears only as a PK layout line, `packs/2026.5/pk-layouts/layouts.sql:104`), so the 2026.2 facts above are still the charts in force. | **PACK-INV** (next edition 2026.6, Accounts lead): item allowed on COGS, INVENTORY_ADJUSTMENT and purchase price variance accounts; a write-down provision role in every chart and an SE account; the tax classes of P9; the one landed-cost clearing role of J3 (`LANDED_COST_CLEARING`, shared with Purchase). Before INV-1 (tax class) and INV-2 (item tag). | BE | statutory, money |
| P7 | Multi-currency (5.9) | **Not started** | Bills and invoices refuse any currency but the base: `.../payables/bill/ApDocumentWrites.kt:118`, `.../receivables/document/ArDocumentDraftService.kt:655` (`CURRENCY_NOT_ALLOWED`). | 5.9 as planned (roadmap:147). It blocks only foreign-currency receipts into stock, not any INV slice, because bills are base-currency only until then. | BE | money |
| P8 | Year-end item buckets | **Not started** | `YearEnd.kt:56` calls `requireNoItem`; `:71-72` stops the year end on a bucket with an item, `TODO(Inventory)` at `:69` (lines moved +5 since `086a16b79`, refresh); `BE/docs/api/accounts-a3.md:1250` (F7). | **ACC-ITEM-LINES** (was ACC-YE-ITEM, **renamed 2026-12-17**): closing lines carry the item; the `check()` becomes a blocking check with a code; and the machine path accepts `itemId` for source INVENTORY on accounts that allow the item tag (G10). Before INV-2 posts item on P&L lines. | BE | money |
| P9 | Tax class mapping per country in the packs (decision 23) | **Not started** | No `tax_class`, `taxClass` or `TAX_CLASS` anywhere in BE (grep, all paths). | In PACK-INV: class list per country, class → sales and purchase tax code, company picks only. Before INV-1. | BE | statutory |
| P10 | Hide `BATCH_SERIAL` until INV-9 | **Partly** | Mechanism built (§1). The row itself is still released: `EntitlementCatalog.kt:183` `inv("BATCH_SERIAL", ..., true)` and the `inv()` helper (`:179-180`) does not pass `released`. | INV-0d (§3.5). | BE | none |
| P11 | Org catalog flips `INVENTORY` to implemented | **Not started** | `EntitlementCatalog.kt:30` `implemented = false`. | Timing is decision J1; the flip itself is one word plus tests. | BE | none |
| P12 | ADR-018 change (INVENTORY beside PURCHASING as a source) and decision 1's wording in RULES §3 and ADR-018 | **Not started** | ADR-018 unchanged since 2026-10-09 (`ADR-018:5`); table rows `:31-33` and rules `:40-41` name only Purchasing for GRNI. RULES §3 (WS `docs/domain/RULES.md:56-75`) has no Items rule. The library cannot express the rule yet: `@ServiceEndpoint` checks the service's single `module-code` and refuses another module's feature codes at start-up (`BE/shared/neoerp-security/.../web/authz/Endpoints.kt:47-54`). | INV-0e (texts) and INV-0b (library). Jabran's explicit yes for the ADR-018 change is already given (scope decision 8); he sees the exact text at the INV-0 Define approval. | BE, WS | security |
| P13 | B/C contract change (`itemId`, `stockLocationId`, `sourceLineId` links, INVENTORY-sourced client, item cache) | **Partly** | Columns exist: AR lines `item_id` (`V26__b_receivables.sql:423`), AP lines `item_id` (`V31__c_payables.sql:616`), C's GRNI line kind with `received_value` and `source_line_id` (`V31:620-655`); B accepts `itemId` on the line's own column (`BE/docs/api/accounts-b.md:158`, `:183`). Missing: the item id is not checked against anything; C-27's GRNI clearing is pinned to source module PURCHASING (`accounts-c.md:362`); the internal service APIs C-27 and B C-47 are not built (the only internal controllers are books state, cost centres, events and postings); no Delivery link on invoice lines. Decision 8 (b) needs **no** C-6 exception: a stock bill line is C's existing GRNI line kind, which never touches an INVENTORY account. | **ACC-STOCK-LINES** with INV-3: GRNI line from an Inventory Receipt line (INVENTORY allowed beside PURCHASING), invoice line → Delivery line, item and location checked against the display cache; a new C line kind `LANDED_COST` beside `NORMAL`, `ADVANCE_DEDUCTION`, `GRNI` (`V31__c_payables.sql:598`) that posts to the J3 role by role, never picked by a person (as the GRNI check, `V31:644-648`), so INV-3's charge bill never needs a C-6 exception for INVENTORY (J3). Item cache and picker with INV-1. | BE, App | money |
| P14 | `linkedCompanyId` on customers and suppliers (Accounts F PR-9) and a dated VAT-group fact per company pair | **Not started** | No `linked_company_id` in any service (grep); `BE/docs/api/accounts-f-design.md:47` "Not in B/C drafts yet". VAT-group fact: not found (§6). | PR-9 as an Accounts F slice; only INV-4b needs it. | BE, App | money, statutory |
| P15 | Invariant checks (GRNI only against a posted receipt; one posted delivery per stock invoice line; stock value = GL) | **Not started** | `BE/scripts/money-invariants.sql:1-30` covers the accounts database only; no stock or GRNI check. | Inventory invariants SQL over the inventory database with INV-2 (stock ledger internal ties) and INV-3 (receipt and delivery links); the stock = GL tie-out is **5.13a's daily tie-out per source** (`accounts-roadmap.md:151`), not a second job (L5); P15 keeps only the inventory-internal checks, wired into `money-invariants.sh`. | BE | money |

**Count:** Done 1 (P3). Partly 6 (P1, P2, P5, P6, P10, P13). Not started 8 (P4, P7, P8, P9, P11, P12, P14, P15).

### 2.2 Prerequisites the scope did not list

| # | Gap | Evidence | Smallest slice | Repo | Risk | Needed by |
|---|---|---|---|---|---|---|
| G1 | "Any of FINANCE, INVENTORY, SALES, PURCHASING" module rule (decision 1), in **two** places today (H1) | (a) Security library: one `module-code` per service; another module's feature codes fail start-up (`Endpoints.kt:47-54`). (b) user-service: every permission has exactly one `entitlement_module` (`user-service/.../V24__permission_metadata.sql:24`), or the code's prefix when empty (`EffectiveAccess.kt:110-112`); a company without that module cannot put the code in a custom role (`RoleService.kt:911`, `:944`, `MODULE_NOT_ENTITLED`), cannot grant it as an Extra (`AccessGrantRules.kt:420-422`), and sees it as "not entitled" (`EffectiveAccess.kt:115-117`, `:181`; `AccessPreviewService.kt:130`; `MembershipAccessService.kt:143`). So with Finance alone every `INVENTORY.ITEM.*` code given to the Finance Manager and Accountant (§3.4) would be refused (BE `6eb2610cf`) | INV-0b, **at the source** (PRINCIPLES 11): one "area → modules" entry in `shared/entitlement-catalog` (the Items area = FINANCE, INVENTORY, SALES, PURCHASING); the `@ServiceEndpoint` check (`anyArea`/`anyModule` element, same fresh entitlement read) and user-service's `entitlementModuleOf` / `isEntitled` both read that one entry; the `INVENTORY.ITEM.*` rows name the area. **Modules only, never another module's features.** Red-first: a Finance-only company can grant `INVENTORY.ITEM.CREATE` in a custom role and call an item endpoint; a company with none of the four is refused both. Purchase's receipt needs are met without a further change (§3.3, I3) | BE shared, BE user-service | security | INV-1 |
| G2 | Stock-location scope for Stock Clerk and Location Manager | Memberships store a location (`user-service/.../scope/UserOwnerLookupJdbcAdapter.kt:30`; Location Manager is assignable at a stock location, `BE/docs/security/standard-roles.md:370-375`), but the shared tenant library has no location notion (grep `warehouse`, `stockLocation`, `locationId` in `shared/tenant-security` and `shared/neoerp-security`: none). Org solves it locally (`OrgScopeResolver.kt:53`, `OrgTarget.Warehouse`). | Location target in the shared library, or Inventory's own resolver copied from Org; the INV-0 contract names which (lead, with the security seat). Before INV-0c seeds a location role, INV-0b traces the permission read from `UserOwnerLookupJdbcAdapter.kt:30` and adds a test where a location-level member calls an Inventory endpoint: it must not be answered company-wide (fail closed; verdict §5 gap 3) | BE shared | security | INV-0c (test), INV-2 |
| G3 | Decision 22: manual journals on INVENTORY-role accounts refused after the first Inventory move | Today a protected control line needs `JOURNAL.POST_CONTROL` and a reason, it is not refused (`.../journal/JournalPolicy.kt:37`, `JournalModels.kt:192`) | **ACC-STOCK-LOCK** with the two named exceptions, reusing the built switch `control_kind_owners.subledger_only_after_use` (`V25__sb2a_engine_amendments.sql:54-59`; AP set at `V31__c_payables.sql:21`) for INVENTORY, not a new mechanism (M2); extend the `CONTROL_POSTED_OUTSIDE` invariant (`money-invariants.sql:26-30`) to INVENTORY | BE | money | INV-2 |
| G4 | Screens designed before the contract of a screen slice | Module loop step 2 (`App/docs/module-sequence.md:32-34`); no Inventory screen in `App/docs/design/screen-rig/` and no Inventory spec in `App/docs/design/specs/` (only `stock-locations.md`) | Design flow per screen slice, starting with INV-1 | App | none | INV-1 |
| G5 | Notification service (low-stock alerts) | realtime-service has only stream tables (`V1__realtime_stream.sql`, `V2__company_wide_and_session_rows.sql`); no notification store | ADR-025 `core/notifications` | BE, App | security | INV-7 |
| G6 | Camera barcode decoder | No camera or barcode library in App (grep `camera`, `barcode`, `zxing`, `mlkit`: none) | INV-6 design step names it (decision 21) | App | none | INV-6 |
| G7 | ADR-023 (reporting layer) still Proposed | `BE/docs/adr/ADR-023-reporting-layer.md:5`; decided at the start of Phase 5b (WS `accounts-roadmap.md:21-23`) | INV-0 writes its reporting contract as a draft that binds when ADR-023 is accepted | BE | none | INV-8 levels 2-4 |
| G8 | Owner may approve its own records (standard-roles rule 7) vs decision 15 (counter never approves own variances) | `standard-roles.md:49-53` (rule 7: Owner is the exception, audited), `:368` (D-R8). Accounts solved the same clash with the own-journal switch 4.11 (merged 2026-11-28, WS `PROJECT-STATE.md:35`): a per-kind flag `ownerOwnAllowed` on the approval limits, true under Standard; false = "The Owner may not approve their own items" of that kind (`BE/docs/api/accounts-approval-limits.md:333`); kinds outside Accounts' three follow the JOURNAL flag, and "another approver" is read at company scope and fails closed if it can't be read (`BE/docs/agents/own-journal-switch/decisions.md:21-22`, OJ-1, OJ-4) | Inventory registers its approval kinds (G9) with the same flag and rules: adjustments, write-downs, revaluations and moves follow rule 7 and the kind's `ownerOwnAllowed` flag, no question (with the flag false and nobody else, the item is refused with the ways out, OJ-5, `own-journal-switch/decisions.md:23`); the counter is never the approver of their own count, whatever the flag (decision 15); the one-person count is J5 | BE | money | INV-5, INV-6 |
| G9 | Two-person control on every stock-value change (review I2). Decision 22 refuses manual journals on stock accounts and routes every correction through Inventory documents, while manual journals need two people (D-R8, `standard-roles.md:368`); without approvals on those documents, stock would be the one place one person moves value | Machine postings are approved in their own module (`BE/docs/api/accounts-approval-limits.md:27-28`: "their own module approves"); the shared approval model and its kinds registry exist: `shared/approval-model`, `iam.approval_kinds (kind, module, decide_code, feature_code, …)` (`BE/services/user-service/src/main/resources/db/migration/V48__approval_stand_ins.sql:9-21`); Standard = one band, one decide step, i.e. today's two-person rule (`accounts-approval-limits.md:43`, L-2); deciders read fails closed, 503 `AUTHZ_UNAVAILABLE` (`:49`, L-8) | INV-0c registers kinds `INVENTORY_ADJUSTMENT`, `INVENTORY_REVALUATION`, `INVENTORY_MOVE`, `INVENTORY_COUNT` with their decide codes (§3.4); auto-post limits in the approval-limits mechanism (M1, below), each **0** by default (§3.2); raising a limit follows Accounts' approval-limit pattern whole (F4): propose → confirm by another holder (`accounts-approval-limits.md:132`, AL-D11); with no other holder, the proposer confirms alone with a written reason (`confirmed_alone`, `:186-187`), shown until another holder acknowledges (`:323-324`); every step T3 (§3.4). The shared model refuses a band with no step today (shape "1–10 bands, 1–3 steps", `shared/approval-model/.../PolicyChecks.kt:29`). **Decided once, at the approval-limits source, before INV-0e (M1):** the "below this amount no approver" band is the same thing as Purchase's touchless cap, which lives only in approval limits ("no second threshold grows in C", `purchase-scope.md:583`), so Inventory keeps no settings amount. The approval-limits owner decides the no-step band and whether the propose / confirm / acknowledge-alone tables and endpoints become a shared part or are copied per service (they live in accounts-service and again in payroll, `payroll-service/.../V42__payroll_approval_limits.sql:69-83`, the reference if copied); Inventory would be the third user, Purchase the fourth. Settled by D-R8, rule 7, decision 15 and the Fable count reasoning; no new decision. A counter's own count when nobody else can approve: J5 (§5) | BE | money | INV-3, INV-5, INV-6 |
| G10 | **(refresh)** A machine posting line cannot carry an item | `MachinePostingService.kt:253-268`: "An `itemId` is refused (no posting line carries an item until Inventory)", `refuseUnsupported(merged, itemAllowed = false, …)` at `:265`; the year-end twin is P8 | Folded into **ACC-ITEM-LINES** (P8): `itemAllowed` true for source INVENTORY, item checked against the accounts' item display cache (P2), only on accounts whose dimension rule allows `item` (P6, `V80__dimension_rules.sql`) | BE | money | INV-2 |
| G11 | **(refresh)** Critical-action step-up from day one (D-115; Accounts adopted it, D-129) | The shared kit is the source of truth (`BE/docs/security/critical-actions.md:3-6`; registry `shared/step-up/.../CriticalActionInventory.kt`); "A new write endpoint in an adopted service fails `CriticalActionCoverageArchitectureTest` until it is a row here or on the test's reviewed 'not critical' list" (`critical-actions.md:29-30`); every adopted service has its own challenge table (accounts `V94__security_step_up_challenges.sql`, org `V44`, user `V60`, hr `V16`, payroll `V9`) | INV-0a: `inventory.security_step_up_challenges` in V1, the interceptor, inventory-service in the coverage test; INV-0c/0e: every planned Inventory write listed with a proposed tier (§3.4); tiers only raised (L6, `critical-actions.md:13`) | BE | security | INV-0a |
| G12 | **(refresh)** People on Inventory documents by user id (DS-PERSON-1; lead decision D2′, 2026-12-16) | D2′: "every existing id key that names a person also sends `personIdOf(subject)`: a canonical lower-case UUID, or null" (BE `docs/agents/ds-person-1/b3-define.md:383-385`); the helper is accounts-only (`accounts-service/.../domain/journal/Journal.kt:71-72`); the token's `name` is `fullName` only (`auth-service/.../JwtCustomizerConfig.kt:109`); App: one `NeoPersonRef` (`App/core/common/.../model/NeoPersonRef.kt`), "(you)" by id only (`App/docs/design/specs/building-blocks.md:1008`) | INV-0a stores `<act>_by_user_id` (subject) and `<act>_by_name` (token `name`, nullable), with Accounts' pairing CHECK, no name without an id (`V98__person_names_optional.sql:1-16`, L6) for every act (create, submit, approve, post, count, receive, reverse); reads send `<act>By` = `personIdOf` and the name; decision 15's "counter never approves own count" compares canonical ids, an unknown id is never "own" and never "another" (fail closed). A counter who is not a user (an outside counting team, a file import, scope S20) goes in a free-text "counted by" field on the count, as the Receipt has for a receiver who is not a user; the user who enters or imports the counts is "the counter" for decision 15 (F14; Norway asks the count record to show who counted, §9 S10). **Ask (refresh Q1):** move `personIdOf` to a shared library before INV-0a, so Inventory does not copy it (PRINCIPLES 11) | BE shared, BE | security | INV-0a |
| G13 | **(refresh)** Outside services and replaceable libraries behind ports (PRINCIPLES 9; ADR-037 D1, D8, D8b) | Inventory needs: spreadsheet import (items, opening stock, counts) and export (reports); a camera barcode decoder (G6, App); barcode and label rendering; PDF stock documents (goods received note, transfer note, count sheet: Fable catalogue gap); FBR reference lists for HS code, unit, SRO (designed inside the FBR DI provider, docout C-16 "Reference reads (provinces, HS codes, UoM, SRO schedules …) are cached per day in `fbr_reference_cache`", `BE/docs/api/accounts-docout.md:207`, table `:300`; not built: no code hit); customs and Intrastat (`CustomsDeclarant`, `TradeStatisticsReporter`, ADR-037 D8); low-stock mail (`MailSender`). **Input is shared already:** `shared/xlsx-reader` ("Shared JDK-only XLSX sheet reader", `shared/xlsx-reader/build.gradle.kts:9`; "never poi or another XLSX library for input", `:17`), used by accounts-service and payroll-service. **Export is not:** Apache POI is imported in service packages (`accounts-service/.../application/service/report/export/XlsxExportWriter.kt:3-10`, port `ExportWriter.kt:20`; `hr-service/.../application/service/export/EmployeeExportService.kt:14-15`), OpenPDF too (`.../report/export/PdfExportWriter.kt:3-7`, `com.lowagie`), and HR keeps its own copy of the formula guard (`EmployeeExportService.kt:209`). ADR-037 D8b is "every outside service" (`ADR-037:405`); it has no row for FBR reference reads (its fiscal row names reporting only) | Inventory's imports use `shared/xlsx-reader` (INV-1 not blocked). Exports use one shared export part (writers, formula guard) moved out of accounts-service by the shared owners under build rule R2 before INV-8 (refresh Q2). Barcode, label, PDF and spreadsheet libraries are rows in R2's "only the adapter imports X" table (`docs/drafts/build-rules-batch-plan.md:18`), not D8b; only the FBR reference read needs a D8b row, in the single ADR-037 amendment Purchase asks for (refresh Q3). INV-1's item country fields check HS and unit **format** only until the FBR reference source exists | BE shared, App | none (statutory for FBR lists) | INV-6, INV-8 |
| G14 | **(refresh)** Design-system parts before the first Inventory screens | OC-5 sticky tabs are "never built, at any width" (WS `docs/backlog.md:1193`); Fable: build them "before the first new-module App screens (Inventory records will have tabs)" (`docs/drafts/fable-verdicts-2026-12-16.md` A4, Z-B2-16 (2)); the person block is still "Proposed, awaiting approval" (`building-blocks.md:992`); Jabran's Z-B2-16 row asks "inside Z or after?" (`JABRAN-TODO.md:19`) | INV-1's Define names: `NeoSearchSelect` (`NeoSearchSelect.kt:92`) and `NeoQuickAddPanel` (`NeoQuickAdd.kt:78`) for the item picker, `NeoLinesBlock` (`NeoLinesBlock.kt:245`) for receipt and delivery lines, `NeoListToolbar` (`NeoListControls.kt:201`) with server sort (D-133 pattern), `NeoTabs` (`NeoTabs.kt:66`), `NeoApprovalSteps` (`NeoApprovalSteps.kt:62`), `NeoReasonGateDialog` (`NeoReasonGate.kt:158`), `NeoStepUpSheet` (`NeoStepUpSheet.kt:43`), `NeoPersonRow` (`NeoPerson.kt:69`), `NeoFileDownload` (`NeoFileDownload.kt:103`), `NeoReportPage` (`NeoReportPage.kt:27`); INV-6 checks `NeoVarianceTable` (`NeoVarianceTable.kt:357`, spec `variance-table.md`) for count variances before any new table (PRINCIPLES 11). Sticky tabs are a dependency of INV-1's App slice, not Inventory's to build | App | none | INV-1 App |

## 3. The INV-0 plan

### 3.1 Shape

INV-0 is the contract and the empty service. It is **RISK** (new service, company isolation, permissions, a gate-file
change). It ships no screen, so there is no App half beyond a check that the module grid shows the new rows as
"Coming later" (L55: nothing user-facing is split off; the first App work is INV-1). It is cut into five parts so no
agent passes half its context. Order: INV-0e (texts) first, then INV-0a, 0b, 0c, 0d; 0b and 0d can run in parallel with
0a only on separate checkouts and Gradle slots (one heavy job at a time on the new Mac).

| Part | Holds | Risk | Seats |
|---|---|---|---|
| INV-0a | inventory-service skeleton, database and RLS, feed, one read endpoint, gateway, machine client, step-up kit (G11), person fields (G12) | security (new service, isolation, gate files) | two: correctness; security and rights |
| INV-0b | the any-of rule defined once in `shared/entitlement-catalog` and read by the security library and user-service (G1, H1); location target decision recorded and its fail-closed test (G2) | security (shared parts, user-service rights) | two |
| INV-0c | permission manifest and defaults; roles reserved | security (rights) | two |
| INV-0d | entitlement catalogue rows | security (`shared/entitlement-catalog/**` is a risk path, `risk-paths.txt:145`; raised 2026-12-17, M4) | two |
| INV-0e | contract doc, events catalogue, reporting contract, ADR-036 draft, ADR-018 amendment, RULES §3 wording, §10 decisions recorded | security (ADR) | one Opus read of the texts; the ADR then goes to Jabran |

Next free migration numbers on develop (take them right before commit, they drift): user-service **V67**
(last `V66__user_formats.sql`), org-service **V46** (last `V45__payroll_entitlements_subscription.sql`), accounts-service
**V99** (last `V98__person_names_optional.sql`). inventory-service starts at **V1**.

### 3.2 INV-0a: service skeleton

**Reference service: payroll-service**, the most recent service built on ADR-026 from its first migration, with its
own feed client, outbox and step-up (package layout `application/port`, `application/service`, `configuration/*`,
`delivery/http`, `domain/model`, `infrastructure/{client,persistence}`). Accounts stays the reference for the security
library (ADR-016 D4: "Accounts' current implementation ... is the reference").

Files to create (BE):
- `services/inventory-service/build.gradle.kts`, `settings.gradle.kts` (only `rootProject.name`), `src/main/kotlin/com/neovatus/inventory/InventoryServiceApplication.kt`, `configuration/security/*` (module code `INVENTORY`, internal scopes), `src/main/resources/application.properties`.
- `db/migration/V1__inventory_foundation.sql`: role guard and owner-only check as `V7__payrollv2_foundation.sql:8-20`; setting functions as `:37-76`; tables `inventory.audit_outbox`, `inventory.domain_event_outbox` and `domain_event_deliveries` (ADR-019 producer), `inventory.event_inbox` (consumer), `inventory.idempotency_keys`, `inventory.company_settings` (defaults only: valuation on; method from the country pack, FIFO in NO, SE, DK, FI and IS, the company's choice in PK under IAS 2, decision 5; negative stock off; posting detail per document; decisions 5, 6, 11, 12, 15). **No auto-post limits in `company_settings`** (M1): the limits for counts, adjustments, write-downs and revaluations, and manual goods out and internal use live in the approval-limits mechanism decided at its source (G9), each **0** by default, so every stock-value change needs a second person until the company raises a limit. Every table starts with `company_id`, ENABLE + FORCE ROW LEVEL SECURITY and its policies in the same migration. **Refresh:** also `inventory.security_step_up_challenges` (as accounts `V94__security_step_up_challenges.sql`, payroll `V9__payroll_step_up_outbox_idempotency.sql`; G11); every act column pair is `<act>_by_user_id` (token subject) + `<act>_by_name` (token `name`, nullable, never a login or e-mail) with Accounts' pairing CHECK, no name without an id (`V98__person_names_optional.sql:1-16`; G12, L6).
- `db/migration/beforeMigrate__inventory_migration_flag.sql` and `afterMigrate__inventory_outbox_grants.sql` (payroll pattern).
- `infra/postgres/initdb/inventory-db-roles.psql`; lines in `01-create-dbs.sh` and `02-service-db-roles.sh`; `scripts/inventory-db-roles.sh` (as `scripts/hr-payroll-db-roles.sh`); service in `infra/compose.yml` and `infra/itqan-test/compose.yml`.
- `infrastructure/persistence/InventoryRlsPolicies.kt` and `InventoryRuntimeRoleCheck.kt` (as `PayrollRlsPolicies.kt`, `PayrollRuntimeRoleCheck.kt`).
- One human endpoint: `GET /api/inventory/settings?companyId=` (read-only, `INVENTORY.SETTINGS.READ`, `features = ["*MODULE"]`), so the gateway, module check, permission check, binder and RLS are proven end to end. Writes come with the slice that uses them. Done row: until J1 flips INVENTORY to implemented, "module on" can only be proven with a test fixture that turns the module on for the test company (an agreement may not include an unimplemented module, `EntitlementCatalog.kt:176-178`); the row says so, and the real-stack check follows the flip.
- Internal feed: `GET /api/internal/inventory/events` and `/ack`, scope `inventory.events.read`, no consumer pinned yet (Accounts joins in INV-1).
- Org reads: the existing `org.facts.read` machine read for locations and branches; consumes `org.company.facts_changed` and `org.company.entitlements_changed` (event types from `org-service/.../V30__domain_event_outbox.sql`; a new consumer is subscribed in an org migration,
  as payroll's `V45__payroll_entitlements_subscription.sql`, so INV-0a also takes the next org number).

Files to change (BE): `settings.gradle.kts` (include); `services/auth-service/.../security/MachineClientCatalog.kt` (client `neoerp-inventory-service`: `org.facts.read`, later `accounts.posting.write`); `infra/keycloak/realm/neoerp-realm.yaml` (client); `services/api-gateway/src/main/resources/application-local.properties` (route `/api/inventory/**`, never `/api/internal/**`); `services/inventory-service/src/test/resources/cross-company-cases.txt`; `docs/risk-paths.txt` (add `services/inventory-service/**`, as payroll at line 111); `scripts/risk-check.sh` `NESTED_SETTINGS` (`:262-268`) and any `KNOWN_FILES` re-pin in the same commit; architecture tests: a copy of `HrPayrollRlsArchitectureTest` for inventory, `TenantRepositoryArchitectureTest`, `DomainEventsArchitectureTest`, `TenantBindingArchitectureTest` and `FrozenTenantBaselines` entries; **refresh:** inventory-service added to `CriticalActionCoverageArchitectureTest` with its own not-critical list (as `AccountsNotCritical.kt`), G11.

Tests (security tests first, before the endpoint body is filled):
- RLS: no company bound → zero rows on every table; company A bound → never B's row; owner without the migration flag changes 0 rows and the before-migrate callback fails the run (payroll tests are the template).
- Endpoint: `InventoryEndpointCoverageTest` (every handler annotated, every code in the manifest), cross-company case through the gateway file, module off → refused, no code → 403, machine token on a human path → 401.
- Start-up: missing DB role refuses Flyway; runtime role check; the step-up start-up check (`StepUpStartupCheck`, `critical-actions.md:3-4`) passes with the settings read as the only endpoint.
- Person fields (G12): a read sends `null` for a subject that is not a canonical UUID, never the raw text (the D2′ test shape).
- Neighbour set (BE `docs/operations/verify.md:26-32`): `DatabaseGuardCatalogueTest`, migration-head tests, architecture tests, `GatewayPropertiesTest` (`risk-check.sh:246-247`), `MachineClientCatalogTest`, auth-service whole and the gateway configuration (`verify.md:674-677`).

Docs: `BE/docs/modules/inventory/README.md` (developer page: service, database, roles, how to run); `BE/docs/database/db-design.md` (inventory database); `BE/docs/operations/deployment-settings.md` (new service settings); `BE/docs/operations/verify.md` neighbour row for inventory; `BE/docs/modules/shared/domain-events.md` (new feed). User guide: none (no screen).

### 3.3 INV-0b: shared library

- **Any-of rule, defined once (G1, H1).** The Items area → modules entry lives in `shared/entitlement-catalog`. Add an
  element to `@ServiceEndpoint` that names the area (default empty = the service's `module-code`); the check passes
  when any of the area's modules resolves on for the company; features stay of the service's own module. Item
  endpoints in INV-1 declare the Items area, and stock endpoints keep `INVENTORY` alone. user-service reads the same
  entry in `EffectiveAccess.entitlementModuleOf` / `isEntitled` (`EffectiveAccess.kt:110-117`), so custom roles
  (`RoleService.kt:911`, `:944`), Extras (`AccessGrantRules.kt:420-422`), effective access and the preview treat an
  `INVENTORY.ITEM.*` code as entitled when any of the four is on. Red-first, a tests-only commit failing on today's
  code: an endpoint call and a custom-role grant of `INVENTORY.ITEM.CREATE` in a Finance-only company (both pass), and
  in a company with none of the four (both refused).
- **Branch level (RULES §3 levels 3-4, M6).** Items are company records, so the Items area resolves at company level
  (levels 1-2: agreement and company default). A branch override acts only on branch-level work: with INVENTORY off at
  a branch, stock documents and the BRANCH-scope stock features at that branch are off (`STOCK_BY_WAREHOUSE`,
  `STOCK_COUNT`, `EntitlementCatalog.kt:181`, `:186`), while the company's items stay readable and usable on that
  branch's Finance, Sales or Purchasing documents. A branch override never turns the Items area off. This follows
  decision 1 and is written once, in the RULES §3 wording (§3.6).
- **Purchase's receipt and Purchasing-only companies (I3; the same answer as the Purchase scope S23).** The library
  keeps "features of the service's own module" (`Endpoints.kt:48-54`), so inventory-service never checks a PURCHASING
  feature, and INV-0b changes the rule once, at its source, for the any-of rule above. The rest is met by service
  boundaries, not by the library:
  - Inventory's Receipt holds **stock lines only** and needs INVENTORY, as approved (decision 1, "stock items and
    every stock feature need INVENTORY"). Receive endpoints check `INVENTORY` and `INVENTORY.RECEIPT.CREATE`.
  - When a Receipt line names a purchase-order line (from Purchase v1), inventory-service calls purchasing-service's
    internal API (`@InternalEndpoint`, machine token, pinned client, `Endpoints.kt:123-137`) with company, branch,
    order lines, quantities and the receiving person. purchasing-service checks, fresh, PURCHASING and its own
    BRANCH feature `GOODS_RECEIPT` (`EntitlementCatalog.kt:202`) at the receipt's branch, that the order is approved
    and open, and the receipt tolerance, and holds the quantity under the receipt line's key. This is the ADR-018 §5
    pattern for documents made by another module (`ADR-018:65-67`, fresh checks `:89-90`).
  - Non-stock and service lines are confirmed in purchasing-service, so a PURCHASING-only company never reaches
    Inventory's Receipt.
  - Before Purchase exists, a Receipt has no order link and makes no call; the INV-0 contract reserves the fields
    (§3.6). Sales' Delivery later follows the same shape.
  Settled from decision 1, `Endpoints.kt` and ADR-018 §5; told to the Purchase drafter (Purchase scope S23); not a
  Jabran question.
- **Location scope (G2).** INV-0 records the choice; the build is with INV-2. The lead's leaning: a location target in
  the shared library modelled on `OrgTarget.Warehouse`, so Org and Inventory share one rule. Decided by the lead with
  the security seat, from ADR-012 and standard-roles; not a Jabran question.

Files: `BE/shared/entitlement-catalog/` (the area entry), `BE/shared/neoerp-security/src/main/kotlin/com/neovatus/security/web/authz/Endpoints.kt`
and its interceptor, user-service `application/service/rbac/access/EffectiveAccess.kt` (and its callers'
tests), tests in each. Risk pins: `shared/neoerp-security/**`, `shared/entitlement-catalog/**` (`risk-paths.txt:145`)
and user-service `application/service/rbac/**` (`:152`) are risk paths; neighbour set = the first-party token contract
tests of every service (`verify.md:495-501`), org and user tests (`verify.md:674-675`). Docs:
`BE/docs/adr/ADR-016-security-model-and-scopes.md` amendment line (module check), `docs/modules/shared/` page if one
covers the annotation.

### 3.4 INV-0c: permission manifest and defaults

Rules: one code per action (`BE/docs/security/permission-actions.md`, "The standard" 1-2); manifest and defaults in
the same migration; roles ship with their module but are seeded with the first slice that uses them
(`standard-roles.md` rules 1, 2, 6); Owner gets every code; the backend refuses "approve what you submitted" (rule 7)
with the 4.11 Owner rule (G8); values hidden by the backend for people without the value code (decision 18, Fable).

Proposed code list for the first round (the INV-0 contract lists all; each migration seeds only the codes its slice's
endpoints check). One column per role: standard-roles keeps the Accountant (drafts) and the Finance Manager (approves
and posts) apart (`BE/docs/security/standard-roles.md:300`). Each cell is for one code.

| Code | What it allows | Slice | Owner | Inventory Manager (company) | Stock Clerk (location) | Location Manager (location) | Finance Manager | Accountant |
|---|---|---|---|---|---|---|---|---|
| `INVENTORY.SETTINGS.READ` | See the settings | 0 | ✓ | ✓ | — | — | ✓ | ✓ |
| `INVENTORY.SETTINGS.UPDATE` | Operational settings: numbering, units, default locations (blind counting moved to the next row, Fable J4 AMEND, applied 2026-12-17) | 2 | ✓ | ✓ | — | — | — | — |
| `INVENTORY.VALUATION_SETTINGS.UPDATE` | Money and control settings: valuation method, valuation switch (decision 6), negative stock (decision 11), posting detail (decision 12), auto-post limits (G9), blind counting (decision 15; Fable J4 AMEND, review N4), blind receiving (Purchase GR13, moved to Inventory's Receipt settings in Purchase round 3, `purchase-scope.md:228`, `:364`; off by default; **added 2026-12-17**, F8) | 2 | ✓ | — | — | — | ✓ | — |
| `INVENTORY.ITEM.READ` | See items | 1 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `INVENTORY.ITEM.CREATE`, `.UPDATE`, `.DEACTIVATE`, `.IMPORT` | Keep items. Which item kinds a company can keep follows its modules, not the role (decision 1: with Finance alone, non-stock and service items only; stock items need INVENTORY), F18 | 1 | ✓ | ✓ | — | — | ✓ | ✓ |
| `INVENTORY.CATEGORY.CREATE`, `.UPDATE`, `.DEACTIVATE` | The category tree and its operational defaults | 1 | ✓ | ✓ | — | — | — | — |
| `INVENTORY.CATEGORY_ACCOUNTS.UPDATE` | A category's default posting accounts and roles (decision 2) | 1 | ✓ | — | — | — | ✓ | — |
| `INVENTORY.CATALOGUE.SHARE` | Share the group catalogue | 1c | ✓ | — | — | — | — | — |
| `INVENTORY.STOCK.READ` | Quantities | 2 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `INVENTORY.VALUE.READ` | Values (decision 18) | 2 | ✓ | ✓ | — | — | ✓ | ✓ |
| `INVENTORY.RECEIPT.CREATE`, `INVENTORY.DELIVERY.CREATE` | Receive and deliver on Inventory's documents; also the one code for a receipt against a purchase order (Purchase S23) | 3 | ✓ | ✓ | ✓ | ✓ | ✓ (Receive and bill, decision 8) | ✓ (same) |
| `INVENTORY.MOVE.CREATE` | Manual goods in and out, internal use, project issue | 3 | ✓ | ✓ | ✓ | ✓ | — | — |
| `INVENTORY.MOVE.APPROVE` | Approve a manual move above its auto-post limit | 3 | ✓ | — (**changed 2026-12-17**: refresh Q4, Fable AGREE, F2; a company may grant it, ideally under an amount band) | — | — (**changed 2026-12-17**, same) | ✓ | — |
| `INVENTORY.TRANSFER.CREATE`, `.RECEIVE` | Transfers inside the company | 4 | ✓ | ✓ | ✓ | ✓ | — | — |
| `INVENTORY.ADJUSTMENT.CREATE` | Adjustments with a reason | 5 | ✓ | ✓ | ✓ | ✓ | — | ✓ |
| `INVENTORY.ADJUSTMENT.APPROVE` | Approve an adjustment | 5 | ✓ | — (**changed 2026-12-17**: Fable J4 AMEND; a company may grant it) | — | — | ✓ | — |
| `INVENTORY.REVALUATION.CREATE` | Write-down, write-down release, revaluation | 5 | ✓ | ✓ | — | — | ✓ | ✓ |
| `INVENTORY.REVALUATION.APPROVE` | Approve one of those | 5 | ✓ | — | — | — | ✓ | — |
| `INVENTORY.COUNT.CREATE` | Start a count | 6 | ✓ | ✓ | — | ✓ | — | — |
| `INVENTORY.COUNT.ENTER` | Enter counted quantities | 6 | ✓ | ✓ | ✓ | ✓ | — | — |
| `INVENTORY.COUNT.APPROVE` | Approve count variances | 6 | ✓ | — (**changed 2026-12-17**: Fable J4 AMEND; a company may grant it) | — | — | ✓ | — |
| `INVENTORY.REPORT.EXPORT` | Export reports | 8 | ✓ | ✓ | — | ✓ | ✓ | ✓ |

**Two-person control on every stock-value change (G9; settled, not a decision).** Every document that changes stock
value without an approved source document has an approve code and an approval kind in the shared model:
adjustments, write-downs and revaluations, manual goods out and internal use (and manual goods in), and counts. The
creator never approves their own document, and the counter never approves their own count (rule 7, decision 15).
Defaults fail closed: each auto-post limit is **0**, so every such change needs a second person until the company
raises a limit. An auto-post limit is a plain amount, stored NOT NULL and `>= 0`, with no "unlimited" value at all:
`0` means "nothing posts without approval", never "unlimited" (product fit with RULES §10, §8 below); the App never
offers "Unlimited" here and shows 0 as "every change needs approval". Raising one follows Accounts' approval-limit
pattern whole (F4): proposed by one person and confirmed by another (as approval-limit changes,
`ACCOUNTS.APPROVAL_LIMIT.CONFIRM`, `accounts-approval-limits.md:132`); when no other holder of the confirm code exists,
the proposer confirms alone with a written reason (`confirmed_alone`, `:186-187`), and the banner shows until another
holder acknowledges (`:323-324`). The limit itself and its tables are decided once at the approval-limits source,
**AL-SHARED** (accounts-roadmap § "Accounts prerequisites for Purchasing and Inventory"; leads decide), before INV-0e, with Purchase's touchless cap (`purchase-scope.md:583`); never a `company_settings` amount (G9, M1). The deciders read fails closed (503); the Owner follows the 4.11 flag of the
kind (G8). Every approve code goes only to a role that also holds `INVENTORY.VALUE.READ` (MP-7): an INV-0c test checks
that no default role breaks it. An issue made against an approved internal requisition (scope S18, later) is covered
by its source, like a receipt against an approved order, so the `MOVE.APPROVE` default does not make Finance the
store's bottleneck once requisitions exist. Receipts and deliveries are
covered by their source: the bill or invoice approval (two people, `accounts-approval-limits.md:30-31`) or the approved
purchase order; a receipt with no bill shows in GRNI ageing (R11) and the close row, and a reversed receipt makes the
supplier's bill wait as "awaiting receipt" (Purchase S13). Transfers inside a company move no value. Step-up for the
approve codes is listed with their slices (below).

Names follow `permission-actions.md` words; Jabran approves the table (decision J4). Files: `BE/services/user-service/src/main/resources/db/migration/V67__inventory_codes.sql` (V64 pattern: catalogue rows with record and action labels, defaults, role versions; the four approval kinds of G9 in `iam.approval_kinds`, as `V48__approval_stand_ins.sql:21`); `BE/docs/security/standard-roles.md` §5 row moves to an Inventory table; `BE/docs/security/audit-catalogue.md` and `critical-actions.md` rows when the slice that writes them lands (none in INV-0 apart from settings read). Step-up (**changed 2026-12-17**, G11, D-115): inventory-service adopts the kit in INV-0a, so every later write endpoint fails `CriticalActionCoverageArchitectureTest` until it has a row or a reviewed "not critical" reason (`critical-actions.md:29-30`). The INV-0 contract lists every planned write with a **proposed** tier, decided by the security seat in each slice from the SEC-1 plan check §4.2, never lowered (L6). Proposed from adopted rows and the SEC-1 plan check (corrected by F3): auto-post limit propose, confirm and acknowledge-alone **T3** (as `accounts.approval-limit.propose`, `.confirm`, `.acknowledge-alone`, all T3, `critical-actions.md:260-262`; plan check "T3 for limits, Owner-own and grants", `docs/drafts/sec-1-plan-check.md:155`, `:335-336`); any **Owner's-own** approval of an Inventory kind **T3** (as payroll's "T2; **T3** on the Owner's own", `critical-actions.md:189`); approve adjustment, approve revaluation, approve count and approve move **T2** (as `accounts.write-off.approve` T2, `:293`); blind counting, blind receiving and negative stock (control settings) at least **T2**; the valuation switch and method at least **T2**, lean **T3** (rare, restates the books, posts a tie-out journal; the security seat decides); reverse a receipt or delivery **T2** (as `accounts.journal.reverse` T2, `:285`); report exports **T1** (as `accounts.report.*-export` T1, `:341`); create and enter actions not critical, with a reason. Tests: manifest coverage, defaults present for every code, role-version rows (as `OrgFactsPermissionsMigrationTest`). Neighbour: `DatabaseGuardCatalogueTest`, migration-head, the tests that read the step-up and critical-action lists (`verify.md:30`).

### 3.5 INV-0d: entitlement mapping

- `BATCH_SERIAL` → `released = false` until INV-9 (decision 14). Every other INVENTORY feature also `released = false`
  until its slice ships, so a flip of the module (J1) never shows an unbuilt feature: `STOCK_BY_WAREHOUSE` and
  `INVENTORY_VALUATION` with INV-2, `INTER_BRANCH_TRANSFERS` with INV-4, `STOCK_COUNT` with INV-6.
- Two new rows (scope §7): `GROUP_CATALOGUE` and `INTERCOMPANY_TRANSFERS`, company scope, **off by default**,
  `released = false` until INV-1c and INV-4b. Kind: see J1.
- Mapping kept in the contract: `STOCK_BY_WAREHOUSE` → per-location stock (S1); `INTER_BRANCH_TRANSFERS` → INV-4;
  `INVENTORY_VALUATION` → perpetual vs periodic (decision 6); `STOCK_COUNT` → INV-6; `BATCH_SERIAL` → INV-9. Items,
  variants, reorder and reservations need no row (scope §7).
- Files: `BE/shared/entitlement-catalog/.../EntitlementCatalog.kt:179-186` (the `inv()` helper gains `released`),
  `ModuleFeatureCatalogTest.kt`. No org migration (V41 temp copy). Red-first: the catalogue test asserts
  `BATCH_SERIAL.released == false` and org resolves it as `NOT_AVAILABLE`, failing on today's code. Neighbour:
  `shared/entitlement-catalog/**` forces org and user tests (`verify.md:674-675`). App: no code; one screenshot or
  view-model test that the Company modules tab shows the rows as "Coming later" once the module is implemented
  (existing pill, `EntitlementModels.kt:70`). Docs: WS `docs/agents/feature-catalog/catalog.md` rows; App user guide
  none.

### 3.6 INV-0e: contract, events, reporting contract, ADR texts

**Contract doc** `BE/docs/api/inventory.md` (module loop step 3): service, base paths, error body, the settings read,
the code table (§3.4), events, reporting contract, idempotency (one key per source line, ADR-018 §5), the posting
shape for INV-2 (journal type IV, source module INVENTORY, control kind INVENTORY, which is built
(`V10__a1_journals.sql:51-53`); GRNI and the landed-cost kind are **not** control kinds in code yet (M2: GRNI is
missing from the CHECK, its pack role has control `none`, `packs/2026.2/account-roles.csv:29`), so they are pinned for
Inventory's client only once ACC-STOCK-LINES builds them (§4); machine posting C-2 `accounts-a1.md:158`, control kinds
C-10 `:166`). It also names the **cost source of a receipt with no order and no bill** (decision 8 (b)
before Purchase exists): expected cost from the item; a person without `INVENTORY.VALUE.READ` never types a cost; zero
only when marked on purpose, as decision 10 case 2 (verdict §5 gap 5), so INV-3 does not invent it. The close
checklist names "delivered, not invoiced" beside GRNI ageing.
Contract examples live in BE (ADR-027 Q6).

**Events** (ADR-019; thin events plus a scoped read, ADR-023 Q2's recommendation):

| Produced | Slice | Consumers |
|---|---|---|
| `inventory.item.changed` (created, updated, deactivated; version) | 1 | accounts (display cache for B and C lines, decision 1), later sales, purchasing, reporting |
| `inventory.category.changed` | 1 | reporting |
| `inventory.receipt.posted`, `inventory.delivery.posted` (with line ids and values; each receipt line also carries `grniCredited`, true when valuation was on and GRNI was credited, false under valuation off, decision 6 and Purchase S17, so the bill line's kind follows the receipt line it clears; the same flag is stored on the receipt line; added 2026-12-17) | 3 | accounts (B and C line links), later purchasing, sales |
| `inventory.purchase_return.posted` (return line id, original receipt line id, quantities, values; Purchase S16; added 2026-12-17) | with Purchase's return slice | accounts (C's debit note against GRNI and PPV), purchasing (returned quantity per order line) |
| `inventory.receipt.reversed`, `inventory.delivery.reversed` (with line ids, quantities and values; decision 8 reversal rule) | 3 | accounts (C refuses a bill line on a reversed receipt line, B an invoice line on a reversed delivery line), later purchasing (receipt correction GR6, releases the order quantity), sales |
| `inventory.landed_cost.spread` (charge line, receipts, on-hand and sold shares) | 3 | accounts close checklist (charges not spread), later purchasing (landed cost per receipt) |
| `inventory.move.posted` (summary per document) | 2 | reporting |
| `inventory.count.approved`, `inventory.valuation.changed` | 5, 6 | reporting, accounts close checklist |

| Consumed | Slice | Why |
|---|---|---|
| `org.company.facts_changed`, `org.company.entitlements_changed` | 0 | location and branch cache, module state |
| `accounts.purchase_bill.posted`, `accounts.debit_note.posted` (both exist: `AccountsDomainEventWriter.kt:55-56`) | 3 | close the receipt line, valuation (`ADR-018:78`); spread its `LANDED_COST` lines (J3) |
| Accounts D bank-out lines of kind `LANDED_COST` (charges paid without a supplier bill) | with Accounts D | spread them like charge bill lines (J3) |
| `accounts.sales_invoice.posted`, `accounts.credit_note.posted` | 3 | reconcile delivery and return lines (`ADR-018:76`) |
| `accounts.period.closed`, `accounts.period.reopened` | 2 | refuse moves in closed periods (scope §8.7) |

**Fields reserved on the Receipt line now** (nullable, so INV-3 is not reworked when Purchase lands; Purchase scope
§5.5): purchase-order line id, expected unit cost, expected charges per charge type, delivery note number, carrier,
vehicle, gate pass number, receiving person (a user id plus the stored name, G12; a receiver who is not a user is free text in its own field, never in the person field). Delivery lines reserve sales-order line id the same way. **Purchase return move** (Purchase S16, added 2026-12-17): a
goods-out to the supplier with its own document type, reserving the purchase-return line id and the original receipt
line id (nullable until Purchase); its value cover is its source, Purchase's `PURCHASE_RETURN` approval kind (Standard
two-person, 4.11 flag; Purchase adds it, cross-lead verdict M2), as a receipt is covered by its approved order; before
Purchase, a return to a supplier is a manual goods-out under `INVENTORY.MOVE.APPROVE` (G9). Count lines carry the same pair for counters: the entering or importing user (G12, "the counter" for decision 15) and a free-text "counted by" for a counter who is not a user (F14). Calls out, from
Purchase v1 only: purchasing-service's internal order-link check (§3.3).

**Interfaces Inventory depends on from the Purchase draft** (refresh 2026-12-17; `docs/drafts/purchase-scope.md`,
decided 2026-12-17, cited at WS `4c81e6e`, owned by the old Mac and not edited here; line numbers re-read, F12, L2). Each one is either reserved in INV-0 or waits:

| Interface | Direction | Purchase source | Inventory side |
|---|---|---|---|
| Order-link check on a Receipt line (S23) | Inventory → purchasing-service, internal API, pinned client | `purchase-scope.md:616-621` (§5.5) | Call named, fields reserved (above); built with PUR-4, not INV-3 |
| Expected unit cost and expected charges per receipt line | Purchase → Receipt line | `purchase-scope.md:622-624` | Nullable fields reserved; valuation uses them only from PUR-7 |
| Purchase return move (S16) and valuation-off flag (S17) | both ways | `purchase-scope.md:716`, `:717` | Return move, its fields, `inventory.purchase_return.posted` and the `grniCredited` flag in the event tables above; the approval kind `PURCHASE_RETURN` is Purchase's |
| `inventory.receipt.posted` / `.reversed` / `inventory.landed_cost.spread` | Inventory → Purchase (ADR-019 feed) | `purchase-scope.md:612-615` (GR6 at `:614`) | Events in the table above; Purchase is pinned on the inventory feed with PUR-4 |
| Last purchase cost (SM14) and lead times (SM5) for reorder suggestions | Purchase → Inventory | `purchase-scope.md:625`, SM14 `:151` | INV-7 suggestions work without them (manual lead time on the item) and read them when Purchase exists |
| `LANDED_COST_CLEARING` role and C's `LANDED_COST` line kind | shared, in Accounts | `purchase-scope.md:528` ("per charge type and receipt"); J3 | J3 (asked once) |
| Receipt tolerance per item or unit group (weight- and length-based goods) | item master field read by Purchase | Fable Purchase 9 note (`docs/drafts/fable-verdicts-2026-12-16.md` A3 row 9) | **New, reserve in INV-1:** a nullable over-receipt tolerance on the item and on the unit group; Purchase decision 9 sets the default and the check |
| Blind receiving (GR13): the receiver does not see the ordered quantity | **Inventory setting** on the Receipt (moved in Purchase round 3, F8); Purchase only supplies the ordered quantity | `purchase-scope.md:228`, `:364` | `INVENTORY.VALUATION_SETTINGS.UPDATE` (§3.4), off by default; the Receipt read leaves the ordered quantity out when it is on (server-side, the decision 18 pattern) |
| Auto-receipt from e-invoice or ASN becomes a draft receipt | narrows Inventory §3.9 S2 | Purchase decision 19 (`purchase-scope.md:854`); conflict 2 `:958-959`; Fable AGREE | Inventory's Receipt keeps a DRAFT state a person confirms; nothing to change in INV-0 beyond the state list |
| ADR-018:30 receipt wording; ADR-036 group-agreement section | texts | Purchase decisions 1 and 10 | One ADR-018 amendment (above); ADR-036 item 9 |

**Reporting contract** (ADR-023 D2, `ADR-023:44`; draft until ADR-023 is accepted, G7): facts at source-line grain
(move line, valuation layer change, count line); measures quantity, value in company currency; visibility classes
`INVENTORY_QUANTITY` and `INVENTORY_VALUE` (the latter needs `INVENTORY.VALUE.READ`, decision 18); dimension ids only
(ADR-021); a paged snapshot read per company (`ADR-023:118`); retention as the source. **Pakistan monthly stock
statements (F10):** Sales Tax Rules 2006 rule 14(1) asks Annex-J from manufacturers and Annex-H1 from commercial
importers, distributors and wholesalers with every monthly return (§9 S11). So each move fact also carries the HS code
and FBR unit as they stood on the move date, the quantity in the FBR unit, and, for a supply, its tax treatment
(domestic taxable, exempt, zero-rated or export) and its sales tax rate as on the invoice line (Annex-H1 has a rate
column, L4), both read back from the invoice line through `accounts.sales_invoice.posted`,
since the tax treatment lives on the invoice, not on Inventory's Delivery. Found now it is a contract line; found in
INV-8 it would change posted moves. **Refresh (PRINCIPLES 11):** Purchase's
price-read code (S20) and Inventory's value-read code (decision 18) are one pattern, "the backend leaves a value out
for a person without its read code"; the INV-0 contract states it once as a visibility-class rule of the reporting
contract, so both modules follow one rule, not two.

**ADR-036 cross-company scope (draft outline)**, written in WS `docs/drafts/` (system ADRs stay in the workspace):
1. Context: one item id across a group (decision 3); linked transfers (decision 13); ADR-018 §2 "a link, not a share"
   (`ADR-018:49`) and `:96`; RULES §7 (books belong to companies) and §8 (franchise).
2. What may cross: item master data and category tree only; never stock, cost, values, journals or parties. The
   item-catalogue part is accepted on its own; nothing in it is widened for other modules.
3. Who owns the shared rows: the parent company; member companies hold per-company settings rows (accounts, prices,
   country fields per country, decision 3 change); a franchise only by its own opt-in (RULES §8).
4. Switch: the parent's `GROUP_CATALOGUE`; a member follows; both companies' `INTERCOMPANY_TRANSFERS` for a transfer.
5. Database rule: how an RLS policy lets company B read company A's shared catalogue rows (a share table checked by
   the policy, ADR-026 style), and how a write is refused.
6. Audit: every cross-company read capability is audited (ADR-013 rule quoted at `ADR-018:96`).
7. Leaving a group and franchise exit: copies made, links cut, history kept.
8. Linked transfers: one transfer id, each company posts its own documents; same-country pairs only (S3c-1x later).
9. Open questions with recommendations for Jabran (the ADR brings its own list). Listed now: **group purchase
   agreements** (Purchase scope decision 10). They would carry a supplier's normalised tax id and prices, which item
   2 excludes and `ADR-018:48` ("No sharing of parties across companies in v1") forbids, so they are not fitted in
   silently: Jabran chose option (A) there on 2026-12-17 (the round-2 letter was (b)), so ADR-036 gets a separate section (what crosses, how each member
   resolves its own supplier by normalised tax id, `ADR-018:47`, who sees prices, audit, `ADR-018:96`), accepted
   apart from the item catalogue and gating Purchase's PUR-10 AG3 only.

**ADR-018 amendment** (BE `docs/adr/ADR-018-parties-and-ledger-documents.md`, a dated amendment section, Jabran's yes
from scope decision 8): INVENTORY beside PURCHASING as a source module for Inventory's own Receipt and Delivery
documents; GRNI cleared by `receivedValue` against a posted receipt line from either source; COGS still from
Inventory's own delivery and return events (`:40`); the invoice event only reconciles (`:76`); Items readable by
Accounts B and C from a display cache without the INVENTORY module (decision 1). **One amendment, not two:** if
Jabran answers Purchase scope decision 1 before INV-0e is written, the same amendment rewords the table row
`ADR-018:30` (the goods receipt of stock lines is Inventory's Receipt with order links; Purchasing confirms non-stock
and service lines and owns the order and the match). If not, INV-0e leaves a marked placeholder in the amendment for
that row, so the later answer edits this one amendment.

**RULES §3 wording** (WS `docs/domain/RULES.md`, after the four levels): "An area can be shared by modules. The Items
area is on when any of Finance, Inventory, Sales or Purchasing is on for the company (levels 1 and 2). With Finance
alone, a company keeps non-stock and service items; stock items and every stock feature need Inventory. A branch
override acts only on that branch's work: with Inventory off at a branch, stock documents and stock features there
are off, and the company's items stay usable on that branch's other documents; it never turns the Items area off.
Approving an invoice or bill without a stock line never depends on Inventory being reachable." Shown to Jabran with
the INV-0 approval. The any-of rule itself is defined once in `shared/entitlement-catalog` (G1, H1); this wording
states it, it does not add a second definition.

**§10 decisions applied in INV-0** (recorded in the contract, nothing reopened): 1 (any-of rule, display cache),
3 (ADR-036, per-country fields), 5 (method column on the item, company default), 6 (valuation switch in settings,
period-start change only), 7 (pool key that can hold a location), 8 (option b; no C-6 exception for INVENTORY, P13; the charge bill uses C's `LANDED_COST` line kind, J3), 11 (company
switch, per Store location), 12 (posting detail setting per source), 14 (`BATCH_SERIAL` hidden; lot-capable balances
in INV-2), 15 (auto-post limit 0), 18 (value code, backend hides), 22 (G3), 23 (tax class in packs, P9), 24
(back-dated re-costing, INV-2), 25 (Org asks Inventory, P5).

Risk pins for INV-0e: none in code; the ADR and RULES change are reviewed by one Opus seat, then Jabran.

### 3.7 Define checks (J-6)

- **Facts against code:** every row in §2 cites develop.
- **Design system:** INV-0 changes no screen and no token. The only visible effect is existing "Coming later" pills
  (`CompanyModulesTab.kt:1114`); nothing to check against `neoerp-tokens.json`, building-blocks or common-parts. INV-1
  will use the existing `NeoSearchSelect` and `NeoQuickAdd` (`App/designsystem/.../components/`) for the item picker
  and quick add; its Define checks them then. **Refresh:** the full list of shared parts INV-1 and INV-6 must use,
  the DS-PERSON-1 block and the OC-5 sticky-tabs dependency are in G14; tokens unchanged since `f8fcffc50` (no diff
  to `neoerp-tokens.json` up to `e729997f9`).
- **Conflicts resolved here:** G8 (Owner self-approval) by the 4.11 precedent; decision 8 (b) and C-6 by C's GRNI line
  kind (P13) and, for charge bills, C's `LANDED_COST` line kind (J3); decision 14's catalogue problem by the released
  flag (P10); one person moving stock value alone (I2) by G9's approval kinds and zero default limits; Purchase's
  receipt checks versus the one-module library (I3) by service boundaries (§3.3), so the any-of rule changes once, at its source (H1); group
  purchase agreements versus ADR-036 item 2 (I4) by a separate section that Jabran decides (Purchase decision 10),
  not by widening the item outline.

## 4. Readiness of INV-1 to INV-9

Every slice below is **RISK** under the workflow's risk switch (`docs/process/workflow.md:20`): each has a migration,
and the label names the main reasons. Labels were raised on 2026-12-17 (M4); a lead may raise a label, never lower it.
**Go-live gates (M3, done):** INV-G1 (no unreleased module in an agreement, J1) and INV-G2 (importers wait for 5.9 and
landed cost) are in BE `docs/operations/hosting-and-go-live-requirements.md` § "INV" (BE #118 `98886f975`).

| Slice | Risk | Blocked by (beyond the slice before it) |
|---|---|---|
| INV-1 Item master | **security**, money, statutory, migration (new RLS tables, Items-area endpoints, `CATEGORY_ACCOUNTS` posting accounts, the Accounts consumer of the item feed) | INV-0 merged; G1 any-of rule at its source (H1); J1 gate row written by the lead (M3); P9 tax classes in PACK-INV; G4 screens designed and approved; G14 OC-5 sticky tabs and the person block (refresh); ADR-036 items 2, 3 and 5 accepted before the first item migration (F9, P4); item import through the existing `shared/xlsx-reader` (G13, not a blocker); Accounts item-cache consumer and B/C picker (P2, P13 part); per-country fields incl. PK FED (decision 19); starter sets as versioned pack-like data (`shared/pack-core` exists). J1 if INVENTORY is flipped here. |
| INV-1b Variants | migration | INV-1; grid screen in the rig |
| INV-1c Group catalogue | security | ADR-036 accepted by Jabran; RLS share policy built; `GROUP_CATALOGUE` released |
| INV-2 Stock ledger | **money** | P1 (ACC-PIN and 5.13a core, J2); P6 item tag; P8 and G10 ACC-ITEM-LINES (renamed, refresh); G2 location scope; G3 manual-journal lock; P5 ORG-INV and decision 25 hook; P15 inventory invariants; opening stock against the OB import (decision 10) |
| INV-3 Receipts and issues | **money** | P13 ACC-STOCK-LINES incl. C's `LANDED_COST` line kind; Inventory pinned on the accounts feed (P2); J3 landed-cost role in PACK-INV; G9 `INVENTORY_MOVE` approval kind; P15 receipt and delivery invariants, plus the clearing invariant of J3; the cost source of a receipt with no order (§3.6). Foreign-currency receipts wait for P7, so an importer cannot go live on Inventory before 5.9 and landed cost: the lead adds the importer gate row (M3, above) |
| INV-5 Adjustments, write-downs | **money** | P6 write-down role and SE provision account; G8; G9 approval kinds `INVENTORY_ADJUSTMENT`, `INVENTORY_REVALUATION`; the NO books-versus-tax report (decision 16); K3 question to the accountant (ERP-Q1) |
| INV-6 Counts | **money**, statutory | A2 close checklist rows in Accounts (scope §8.7; extension point exists: `accounts-service/.../period/check/PeriodCloseCheck.kt:28-38`, "later slices add theirs", cross-service facts from a local projection); G6 decoder choice behind an App port (G13); J5 (counts only); G9 kind `INVENTORY_COUNT`; "counted by" for counters who are not users (F14); the count record Norway asks for (kind, quantity and unit, value per item and total, how valued, books and tax value, dated, who counted; §9 S10) with report R10; year-end count warning |
| INV-4 Transfers | money | INV-2; in-transit location design |
| INV-4b Linked inter-company | **money**, statutory | P14 PR-9 and the VAT-group fact; ADR-036; INV-4 |
| INV-8 Reports | statutory (Annex-H1/J), security (exports, step-up T1), migration | INV-2 to INV-6; level 2-4 reports wait for ADR-023 (G7); exports through the shared export part moved out of accounts-service under build rule R2 before INV-8 (refresh Q2, G13); Annex-H1 and Annex-J from the reporting contract (F10) |
| INV-7 Reorder | migration | G5 notification service for alerts (suggestions alone are not blocked) |
| INV-9 Batch, serial, expiry | statutory | INV-2's lot-capable balances; `BATCH_SERIAL` released; DRAP and food rules checked by the accountant (scope §11) |

Accounts-side slices this round needs, in order: ACC-PIN, PACK-INV, ACC-ITEM-LINES (was ACC-YE-ITEM; renamed 2026-12-17, adds G10), ACC-STOCK-LOCK, 5.13a core (J2), then
ACC-STOCK-LINES with INV-3. Org: ORG-INV before INV-2. **All of these are listed once, with the Purchase ones, in
`docs/drafts/accounts-roadmap.md` § "Accounts prerequisites for Purchasing and Inventory" (PRINCIPLES 11; L-514/L-517);
that section is the source, this list only names what Inventory needs.**

- **Which path ACC-PIN and ACC-ITEM-LINES build on (M5).** 5.13a's Define, written against Inventory and Payroll A5
  (J2), first states which machine-posting path it keeps and takes in or confirms ACC-PIN and the machine-path half of
  ACC-ITEM-LINES (`itemAllowed` for source INVENTORY). Neither is built before that Define says so, so nothing is built
  twice; each stays testable alone with the test client. The year-end half of ACC-ITEM-LINES (`YearEnd.kt:56`,
  `:69-72`) does not depend on 5.13a. The stock = GL tie-out is 5.13a's (L5, P15).
- **Control kinds (M2), built as ACC-CONTROL-KINDS** (accounts-roadmap § "Accounts prerequisites for Purchasing and
  Inventory"; ACC-STOCK-LOCK for INVENTORY): GRNI is specified as protected
  by C-27 (D-62, `accounts-c.md:362`) but is not a control kind in code: `control_kind_owners` allows only `AR, AP,
  BANK, TAX, INVENTORY, PAYROLL, INTERCOMPANY` (`V10__a1_journals.sql:51-53`), the GRNI role has control `none`
  (`packs/2026.2/account-roles.csv:29`), and C-27's named test `manualJournalOnGrniRefusedOnceUsed` (`accounts-c.md:1460`)
  has no hit in `services/` (BE `6eb2610cf`). The slice: add GRNI and the landed-cost kind to the CHECK; widen
  `control_kind` from `VARCHAR(16)` (`V10__a1_journals.sql:52`, `V6__a0_baseline.sql:46`, `:79`) or use a short kind
  code, since `LANDED_COST_CLEARING` has 20 characters (the role name may stay long); set the pack roles' `control` in
  PACK-INV; pin the kinds in `PostingClientsProperties.controlKinds` (`PostingConfiguration.kt:21-33`); write the
  missing C-27 test; and reuse `subledger_only_after_use` (`V25__sb2a_engine_amendments.sql:54-59`) for INVENTORY,
  GRNI and the landed-cost kind. J3's choice of one role is not affected.

## 5. Decisions for Jabran

**DECIDED by Jabran 2026-12-17, all as recommended (asked by the old Mac in plain words, `docs/inbox/leads.md` L-506):**
- **J1:** Inventory is sellable from INV-1, showing "Coming later" for unbuilt features. GROUP_CATALOGUE and INTERCOMPANY_TRANSFERS are included, off by default. The same applies to Purchasing (PUR-1; GROUP_PURCHASE_AGREEMENTS, IMPORT_SHIPMENTS).
- **J2:** 5.13a is its own Accounts flow, after INV-1 and before INV-2. This changes the roadmap order.
- **J3:** one `LANDED_COST_CLEARING` role, with the account resolved by role and charge type.
- **J4:** the permission table as in §3.4: Finance Manager or Owner approve by default; a company may hand approval back to the Inventory Manager up to an amount; every limit is 0 on day one; blind counting and blind receiving are Finance Manager settings.
- **J5:** the Owner may approve their own **count** only when no one else in the company can, with a written reason and step-up (T3), recorded and reported. Adjustments, write-downs and moves keep rule 7 and the `ownerOwnAllowed` flag (G8).

The cross-lead final verdict (old Mac, L-508) follows. If it finds a real problem, the decision goes back to Jabran.


Checked first: scope §10 (decisions 1-25), the Fable settlement and the approved Accounts decisions (C-6, C-27, C-28,
D-R8, 4.11). None of these reopens an approved decision. Settled here without a question (sources in the rows):
G8 and G9 (two-person control and the Owner rule on every stock-value change), §3.3 (Purchase's receipt, and the any-of rule
defined once at its source, H1), the ADR-036 placement of group purchase agreements (asked in the Purchase scope, decision 10),
and the method default by country (decision 5). Reference systems: only lines backed by an official vendor page read
on 2026-12-17 are kept (§9, S-ids). The general-knowledge lines (SAP, Dynamics 365 licence keys, Business Central
switches, subledger transfer) were dropped in the fix round (F16): no J rests on them. No Nordic ERP vendor page was
read (§6).

1. **J1. When Inventory can be sold, and the kind of the two new rows.**
   *Question:* Should INVENTORY become a module an agreement can include when INV-1 merges, with every Inventory
   feature shown as "Coming later" until its slice ships, and should the new rows `GROUP_CATALOGUE` and
   `INTERCOMPANY_TRANSFERS` be **included** features, off by default, rather than paid add-ons?
   *Recommend:* yes to both. The same answer is applied to Purchasing: PURCHASING flips when PUR-1 merges and its new
   rows `GROUP_PURCHASE_AGREEMENTS` and `IMPORT_SHIPMENTS` take the same kind (Purchase scope §4), so you answer
   once.
   *Why:* the released flag you approved (2026-11-15) already shows "Coming later", so nothing unbuilt is offered;
   demo companies and tests need the module from INV-1; release contents stay with ROADMAP-P. Making the rows add-ons
   is a pricing call, which is yours.
   *Reference systems:* none cited; J1 rests on the released flag and ROADMAP-P (unsourced lines dropped, F16).

2. **J2. When the posting core (5.13a) is built.**
   *Question:* Should the source-neutral posting core (5.13a) be built as its own Accounts flow right after INV-1 and
   before INV-2, with whichever of Inventory or A5 is ready first as its first user?
   *Recommend:* yes. The approved roadmap builds it early in Phase 5 "with A5 as first user", timed by Payroll P2
   (WS `accounts-roadmap.md:151`); Inventory's INV-2 cannot post without it.
   *Why:* the core is source-neutral by design (outbox, one key per source line, status, tie-out per source), and
   "all bases from the start" (your 2026-11-21 principle).
   *Reference systems:* none cited; J2 rests on the approved roadmap and L-405 (unsourced lines dropped, F16).
   Fable's condition (J2 AGREE): the Define
   writes the posting contract against both first users, Inventory and Payroll A5 (with A5's small-totals carry,
   WS `docs/backlog.md:922`); Payroll agrees Inventory may be first (L-405).

3. **J3. One landed-cost account role for Inventory and Purchase (asked once; the Purchase scope refers here).**
   *Question:* Should one new pack role, `LANDED_COST_CLEARING`, hold every freight, duty, insurance and handling
   charge until Inventory spreads it into stock and COGS: credited by Purchase's estimate at goods receipt, and debited
   by a charge bill line and by a charge paid without a supplier bill (for example Pakistani duty paid on the goods
   declaration, or duty paid straight to a customs authority where no forwarder bills it)?
   *Recommend:* yes.
   - A protected control kind, as C-27 specifies for GRNI (`accounts-c.md:362`; not yet built for GRNI either, M2,
     §4 control kinds): only C's bill lines, Accounts D's bank-out lines and Inventory's machine client post to it;
     manual journals refused once used.
   - C gets a bill-line kind `LANDED_COST` beside `NORMAL`, `ADVANCE_DEDUCTION`, `GRNI` (`V31__c_payables.sql:598`):
     linked to receipt lines or a shipment, posted to the role, never an account a person picks. So the charge bill
     never debits INVENTORY and C-6 (`accounts-c.md:335`) keeps its rule; the new kind is a C-6 exception of the same
     shape as GRNI's.
   - INV-3 (no Purchase yet): the charge bill debits the role; Inventory spreads it (DR INVENTORY on hand, DR COGS
     sold / CR the role) as INV decision 9 approved. Purchase v1 adds the estimate at receipt (DR INVENTORY / CR the
     role) and spreads only the difference.
   - Charges paid without a supplier bill: a named later step with Accounts D (bank-out kind `BANK_OUT`,
     `accounts-approval-limits.md:29-30`), using the same line kind; the role's description covers it from the start.
     Until then such a charge is entered as a bill to a customs supplier record (GK practice; ERP-Q1 checks the
     Pakistani import-tax evidence).
   - Invariant: per receipt or shipment, the balance equals estimates not yet billed minus charges billed or paid not
     yet spread, each part never negative; close rows "estimates not billed for more than N days" and "charges not
     spread".
   *Why:* one balance and one ageing for one forwarder invoice (two roles would mean two accounts, two close rows and
   two ageing reports); GRNI keeps its single meaning, so the approved invariant "GRNI cleared only against a posted
   receipt" stays exact.
   *Alternatives:* reuse GRNI (mixes charges into GRNI ageing); a separate accrual role for estimates (two balances
   for one charge, review P1).
   *Reference systems:* Business Central item charges assigned to posted receipts raise the received items' value
   (§9 S5); Dynamics 365 landed cost posts estimates and clears actual costs "by using clearing accounts that are set
   up for each type of cost" (§9 S6). **Note (F15):** J3 is simpler than Dynamics 365 on purpose: one clearing account
   for the first round, where Dynamics keeps one per cost type. The charge type is on every `LANDED_COST` line and the
   clearing invariant is per receipt and charge type (`purchase-scope.md:528`), and the account is resolved by role
   **and** charge type, defaulting to the one account, so a company that wants separate freight and duty accounts
   gets them by data later, not by a re-key. Only costs that are not recoverable go through `LANDED_COST` lines:
   import VAT and Pakistani sales tax paid at import that is claimed back never enter stock cost (to ERP-Q1, §6).
   Also from Fable (J3 AGREE): review N3, freight on units returned to the supplier goes to its own expense account,
   not to shrinkage.

4. **J4. The Inventory permission table and default roles (§3.4).**
   *Question:* Do you approve the code table in §3.4 and its defaults per role?
   *Recommend:* yes, with the changes from the two independent checks (2026-12-16 and 2026-12-17). Inventory Manager
   company-wide, without money settings, category accounts or any approve code; Stock Clerk and Location Manager per
   location, quantities only; the Accountant drafts adjustments and revaluations; the Finance Manager approves
   adjustments, write-downs, counts and manual moves and holds the money-and-control settings (valuation, negative
   stock, auto-post limits, blind counting, blind receiving) and category accounts; the Owner everything, under the
   4.11 flag. A company may grant an approve code to the Inventory Manager, ideally under an amount band. Every
   stock-value change has an approve code (G9), which is settled, not asked.
   *Day-one effect:* every auto-post limit starts at 0, so each manual issue, internal-use issue, adjustment,
   write-down and count variance waits for a second person from the first day, until the company raises a limit.
   *Why:* standard-roles §5 reserves these roles and keeps the Accountant and Finance Manager apart
   (`standard-roles.md:300`); decision 18 hides values from shop floors; decision 15 keeps counters from approving
   their own variances; D-R8 puts two people on every value change; an approver must see the value they approve
   (MP-7), which the Location Manager cannot (Q4).
   *Reference systems:* Dynamics 365 role-based security: "segregation of duties helps reduce the risk of fraud, and
   helps you detect errors or irregularities" (§9 S7), which is the reason for the Fable amendment now in the §3.4
   table; Business Central physical counts post the difference between expected and counted quantities, and the count
   list may be printed without the expected quantity (§9 S8), the blind count of decision 15; Dynamics 365 sets
   approval per inventory journal type (counting, adjustment, movement and others), after which "only approved
   inventory journals can be posted" (§9 S9). There it is optional per journal; ours is on by default (D-R8,
   decision 15).

5. **J5 (NEW, 2026-12-17; narrowed to counts by the Fable verdict, F1). A count in a company where nobody else can
   approve it.**
   *Question:* Decision 15 bars a counter from approving their own count. When the deciders read finds no other
   eligible approver (as OJ-4 defines one; a person who counted is not one), may the Owner approve their own count with
   a written reason, at T3, audited, flagged and reported per counter, as D-131 does for own pay?
   *Recommend:* yes. The system-wide sentence for `standard-roles.md` is then: "an absolute own-work bar (own pay, own
   count) never deadlocks: last-resort Owner approval with a reason". It adds to rule 7 and changes nothing built.
   *Not asked:* adjustments, write-downs, revaluations and moves follow rule 7 and the kind's `ownerOwnAllowed` flag
   (G8), as Accounts and Purchase do (Purchase S9, `purchase-scope.md:709`); with the flag false and nobody else, the
   item is refused and the refusal names the ways out (OJ-5).
   *Why:* in a one-person company a count could never post (MP-2, `docs/product/mastery-and-precision.md`), and the
   count is the year-end evidence (§9 S10). D-131 answers the same case for payroll ("If nobody else can approve, the
   Owner approves with a written reason (Owner's own), audited and flagged for review"); it refines rule 7 for one
   absolute bar and does not replace it (`.review-channel/lead-decisions.md:1164-1165`). Loosening decision 15 for this
   one case is yours to decide.
   *Alternative:* keep decision 15 absolute; a one-person company must add a second user as approver before its first
   count posts. (Valuation off does not help: quantities still change and the count is still the year-end evidence.)
   *Reference systems:* Dynamics 365 segregates duties to reduce fraud (§9 S7); no vendor page read on a one-person
   company (§6).

## 6. Not verified

Closed by the refresh (2026-12-17, now in the body with their source):
- ~~ORG-SEC-1 has no named test~~: `OrgIsolationTest.kt:115` (P5, §1).
- ~~`INVENTORY_PROVISION` in every 2026.5 overlay~~: editions 2026.3-2026.5 carry no chart or role file (P6).
- ~~Machine path and item / stock location~~: stock location accepted, item refused (`MachinePostingService.kt:265`, G10).
- ~~A2 close checklist hooks~~: the extension point exists (`PeriodCloseCheck.kt:28-38`; §4 INV-6). Whether a code
  path can set a period CLOSED today was seen only as the `PERIOD_CLOSED` event mapping
  (`PeriodControlService.kt:230`), not run; INV-6 Define confirms on the stack.
- ~~FBR reference cache not opened~~: opened; it is a contract table inside the FBR DI provider design
  (`accounts-docout.md:207`, `:300`) and is not built (G13).

Closed by the Fable fix round (2026-12-17):
- ~~Whether the shared approval model can express "post below an amount without a step"~~: it cannot today (shape
  "1–3 steps" per band, `PolicyChecks.kt:29`); decided once at the approval-limits source, no settings amount (G9, M1).
- ~~Step-up tiers are analogies; plan check §4.2 not re-read~~: re-read against `critical-actions.md:189`, `:260-262`,
  `:293` and `sec-1-plan-check.md:155`, `:335-336`; tiers corrected (F3). The security seat still decides per slice.
- ~~PK Annex-J / Annex-H1 not opened~~: their facts are named in the reporting contract (F10, §9 S11), read through the
  Fable verdict's V10; see the row below for what was not re-read here.
- ~~Reference-system GK lines in §5~~: dropped (F16).

Still not verified:
- The dated VAT-group fact per company pair (P14): not searched beyond `linked_company_id`; assumed absent.
- How user-service resolves location-level memberships for a service other than Org (G2) was not traced past the JDBC
  adapter; INV-0b traces it and adds the fail-closed test before INV-0c seeds a location role (G2).
- Scope GK lines and the accountant items in scope §11 remain unchecked (incl. K3 and the Swedish 97 % write-down);
  nothing here changes them.
- PK Sales Tax Rules 2006 (§9 S11): the FBR PDF did not extract as text here, so the rule 14(1) provisos and the
  Annex-H1 and Annex-J columns rest on the Fable verdict's reading (V10, 2026-12-17); S.R.O. 55(I)/2025 itself is a
  scan, not read. INV-0e's Define re-reads the PDF before the reporting contract is written.
- IAS 2 paragraph 11 (recoverable taxes are not a cost of purchase): not on the IFRS page read (§9 S3); the J3 note on
  recoverable import taxes goes to ERP-Q1, with the Sales Tax Act 1990 section on input-tax evidence for imports.
- No Nordic ERP vendor page was read (D-82 asks for Nordic practice beside SAP and Dynamics). Of the scope's law facts, the
  refresh re-read only NO skatteloven § 14-5 (2) b-c and SE IL 17 kap. 3-4 § (§9 S1, S2).
- PK: "the company's choice under IAS 2" for the cost formula rests on the IFRS Foundation's IAS 2 page (§9 S3); whether
  Pakistani tax law accepts weighted average for income tax was not checked (ERP-Q1).
- Round 2: GK lines added in J3 (PK duty and taxes paid by PSID, duty paid straight to customs, entering a customs
  charge as a bill to a customs supplier) go to ERP-Q1.
- Round 2: the internal order-link call (§3.3) is designed in Purchase's PUR-0 and PUR-4; this plan only reserves the
  Receipt fields and names the call.
- How Dynamics 365 handles a single-user company (J5): no vendor page found; J5 rests on rule 7, D-131 and OJ-5.
- SE IL 17 kap. 3 § compared in content, not letter by letter (§9 S2).
- Whether the DS-PERSON-1 building block (`building-blocks.md:992`, "Proposed, awaiting approval") has been approved
  by Jabran since; INV-1's Define re-checks.
- Whether BE #116 (product-name sweep, `shared/product-identity`, L-487/L-497) merges before INV-0a; if it does,
  inventory-service uses its `ProductName` bean and never writes a product name in readable text.
- Line numbers in WS docs (`PROJECT-STATE.md`, backlog) can move with other leads' commits; BE and App citations are
  fixed to the refresh heads named at the top.

## 7. Round 2 (review 1, `docs/agents/purchase-scope/review-1-opus.md`)

| Finding | What changed | Where |
|---|---|---|
| I1 MAJOR landed-cost role | One role `LANDED_COST_CLEARING` for Inventory and Purchase, asked once (Purchase's `LANDED_COST_ACCRUAL` dropped and its decision 5 settled as S14); C's `LANDED_COST` line kind so the charge bill never needs a C-6 exception for INVENTORY; charges paid without a supplier bill named as a later step with Accounts D, covered by the role's description; clearing invariant and close rows | J3, P6 and P13 rows, §3.6 events and §10 list, §3.7, §4 INV-3 |
| I2 MAJOR one person changes stock value | G9: approve codes and approval kinds for adjustments, write-downs and revaluations, manual moves and counts; auto-post limits 0 by default; raising a limit needs a second person; deciders read fails closed; Owner under the 4.11 flag. Settled by D-R8, rule 7, decision 15 and the Fable count reasoning; J4 shows the corrected table | §2.2 G9, §3.2 settings, §3.4 table and note, §4 INV-3/5/6, J4 |
| I3 MAJOR INV-0b and Purchase's receipt | One answer shared with the Purchase scope (S23): the library changes once (modules only); Inventory's Receipt is stock-only and checks only INVENTORY; the order link is checked by purchasing-service's internal API; Purchasing-only companies confirm non-stock and service lines in purchasing-service | §3.3, G1, §3.6, §3.7 |
| I4 MINOR ADR-036 excludes Purchase's need | Item 9 lists group purchase agreements as a separate section decided by Purchase decision 10; item 2 is not widened | §3.6 ADR-036 outline |
| I5 MINOR J4 table | One column per role (Accountant and Finance Manager apart); money settings split into `INVENTORY.VALUATION_SETTINGS.UPDATE` and category accounts into `INVENTORY.CATEGORY_ACCOUNTS.UPDATE`, both Finance Manager by default; one code per row | §3.4, J4 |
| I6 MINOR Purchase's receipt fields and reversal events | Receipt and Delivery line fields reserved (nullable); `inventory.receipt.reversed`, `inventory.delivery.reversed` and `inventory.landed_cost.spread` added; D's landed-cost lines consumed | §3.6 |
| I7 MINOR one ADR-018 amendment | The amendment carries Purchase decision 1 if answered before INV-0e, else a marked placeholder in the same amendment | §3.6 ADR-018 amendment |
| I8 NIT defaults and one test | Method default from the country pack (FIFO in the Nordics, choice in PK, decision 5); the settings-read done row says "module on" is proven by a fixture until J1's flip | §3.2 |
| P6 / P13 / P7 / P8 (joint) | The Purchase scope now uses the same receipt answer, the same single amendment and the separate ADR-036 section, and starts after INV-0 to INV-9 (INV decisions 14, 20) | Purchase scope §10 |
| G8 precision | The 4.11 rule is stated as the per-kind `ownerOwnAllowed` flag with its fail-closed read, not as a blanket rule | §2.2 G8 |

New facts in this round, all on BE `origin/develop` `086a16b79`: `Endpoints.kt:48-54`, `:123-137`;
`EntitlementCatalog.kt:176-178`, `:202`; `V31__c_payables.sql:598`, `:644-648`; `V48__approval_stand_ins.sql:9-21`;
`accounts-approval-limits.md:27-31`, `:43`, `:49`, `:333`; `docs/agents/own-journal-switch/decisions.md:21-22`;
`standard-roles.md:49-53`, `:300`, `:368`; `accounts-c.md:264`, `:291` (at `6eb2610cf` these are `:335` and `:362`,
F7, L1); `ADR-018:47-48`, `:65-67`, `:89-90`, `:96`.

### Final list of decisions for Jabran (INV-0)

1. J1: Inventory sellable when INV-1 merges, unbuilt features "Coming later", the two new rows included and off by
   default (the same rule for Purchasing)? Recommend yes.
2. J2: Build the posting core 5.13a as its own Accounts flow after INV-1 and before INV-2? Recommend yes.
3. J3: One landed-cost role `LANDED_COST_CLEARING` for estimates, charge bills and charges paid without a bill?
   Recommend yes.
4. J4: Approve the Inventory permission table and default roles (§3.4)? Adjustments, write-downs, counts and manual
   stock moves are approved by the Finance Manager or the Owner by default, not by the Inventory Manager or the
   Location Manager: the person who looks after the stock should not also approve losses from it, and the Location
   Manager cannot see the values they would approve. A company may give the approval back to its Inventory Manager,
   ideally up to an amount. Blind counting and blind receiving (the counter or receiver does not see the expected
   quantity) are money-and-control settings held by the Finance Manager. Day-one effect: every limit starts at 0, so
   each manual issue, internal-use issue, adjustment, write-down and count difference waits for a second person until
   the company raises a limit. Recommend yes (Fable checks 2026-12-16 and 2026-12-17; Dynamics 365 also approves
   inventory journals per type, but optionally, §9 S9).
   Also from that check: J1 gets a go-live gate (no real agreement may include a module whose base features are not
   released; included versus add-on stays a pricing call, free until the first sale); J2's Define writes the posting
   contract against both first users (Inventory and Payroll A5); J3 takes review N3 (freight on returned units goes to
   its own expense account, not shrinkage).
5. **J5 (NEW, 2026-12-17):** a counter may never approve their own count (decision 15). When nobody else in the
   company can approve it, may the Owner approve their own count with a written reason, under the strongest sign-in
   check (T3), recorded, flagged for review and reported per counter, as Payroll already allows for own pay (D-131)?
   Recommend yes; otherwise a one-person company can never post a count. Adjustments, write-downs and moves are not
   part of this question: they follow the existing Owner rule and its on/off switch (rule 7, 4.11).

Refresh 2026-12-17 (after the Fable fix round): J1-J3 above are unchanged in substance. J4's wording changed (the
move-approval default, blind receiving and the day-one effect) and J5 is new; the lead copies both into JABRAN-TODO's
INV-PUR row. The §3.4 table matches J4.

## 8. Product fit (PRINCIPLES 12, refresh 2026-12-17)

Checked against `docs/domain/RULES.md`, `docs/PRINCIPLES.md`, the product promise (`docs/product/mastery-and-precision.md`,
D-120), the design system (App `docs/design/`) and the approved scopes this plan touches (Items/Inventory scope, the
Accounts roadmap and contracts, ADR-018) plus the Purchase draft. Each conflict is decided here or raised.

| Against | Finding | Decision |
|---|---|---|
| RULES §3 (entitlement chain, `RULES.md:56-75`) | "Items on from any of four modules" is a new rule at the module level; §3 has no shared-area rule | Planned: INV-0e writes the RULES §3 wording (§3.6), shown to Jabran with INV-0; approved in principle by scope decision 1 |
| RULES §3 levels 3-4 (branch override, `RULES.md:58-63`) | The any-of check named only the company; a branch with INVENTORY off was undecided | Decided from decision 1 (M6): Items resolve at company level; a branch override turns off only that branch's stock work; written once in the RULES §3 wording (§3.3, §3.6) |
| PRINCIPLES 11 (decide once at the source) vs the any-of rule | The rule would have lived in the security library only, while user-service gates codes by one module (H1) | Defined once in `shared/entitlement-catalog`, read by both (G1) |
| PRINCIPLES 11 vs the no-approver amount | Inventory would have kept a settings amount beside approval limits; the decided Purchase scope forbids a second threshold (`purchase-scope.md:583`) | One decision at the approval-limits source (M1, G9) |
| RULES §7 (books belong to companies, `RULES.md:121-128`) | Group catalogue and linked transfers cross companies | Only item master data crosses (ADR-036 outline item 2); stock, cost and journals never; consistent |
| RULES §8 (franchise) | Group catalogue | Franchise only by its own opt-in (ADR-036 item 3); consistent |
| RULES §10 ("`0` in the data means unlimited", `RULES.md:192`; the source sentence should be scoped to agreement limits, a RULES edit for the lead, cross-lead read §3) | G9's auto-post limit defaults to `0`, meaning "every change needs approval". Read through §10, a builder could treat 0 as unlimited, the opposite and fail-open meaning | **Decided from our rules:** an auto-post limit has no "unlimited" value; it is NOT NULL, `>= 0`, and `0` = nothing posts without approval (§3.4). Consistent with Fable's Z-M4-13 (1) note that §10's wording needs fixing and the server already uses null for unlimited (`JABRAN-TODO.md:16`). No Jabran question: it only removes a fail-open reading |
| RULES §15 (one inbox) | Inventory approvals (G9 kinds) | They use the shared approval kinds and the one Inbox (audit-service Inbox items, DS-PERSON-1 A3); no Inventory inbox |
| PRINCIPLES 9 (connectors, libraries) | Barcode, label, PDF, spreadsheet, FBR reference lists | G13: input through the existing `shared/xlsx-reader`; libraries in build rule R2's adapter table; FBR reference read as one ADR-037 D8b row; shared export part before INV-8 (refresh Q2, Q3 as amended, F5, F6) |
| PRINCIPLES 10-11 (SoC, DRY, decide once) | `personIdOf` accounts-only; export writers per service; value-read vs price-read | G12 and G13 ask for shared parts; §3.6 states the visibility rule once |
| PRINCIPLES 12 | Law, standards, reference systems | §9 Sources; unsourced reference lines dropped (F16); open items in §6 |
| MP-1 minimum effort vs MP-7 second person | Auto-post limits 0 make every adjustment a two-person act | MP-7 names "a second person where money or access changes"; companies raise limits by propose → confirm (G9); J4 states the day-one effect. Consistent |
| MP-2 no dead ends | A one-person company cannot approve its own count (decision 15) | **Raised: J5 (counts only, F1)** |
| MP-2 no dead ends | A one-person company cannot raise an auto-post limit if a second person must confirm | Decided from Accounts' rule: the lone `confirmed_alone` path with a reason (AL-D11; G9, F4) |
| Rule 7 and 4.11 (Owner's own, `standard-roles.md:49-53`; `ownerOwnAllowed` true by default, OJ-2) | J5 as first worded would have made adjustments and write-downs stricter than rule 7 and rewritten it system-wide | Fixed (F1): J5 covers counts only; other kinds follow rule 7 and the flag (G8) |
| MP-3 never lose work | Receipts, deliveries and moves | One idempotency key per source line (§3.6); drafts on every document; consistent |
| MP-5 exact numbers | Valuation | Server computes cost to the minor unit; back-dated re-costing posts one adjustment journal, never an edit (scope decision 24); consistent |
| MP-6 correct by design | Stock accounts | Manual journals refused on stock accounts after the first move (G3), invariants (P15), DB constraints from V1; consistent |
| MP-7 what you see is what you sign | Approvals of value changes | T2 step-up proposed for approvals, T3 for Owner's-own approvals and limit changes (§3.4, G11, F3); the approval sheet shows the value, which only `INVENTORY.VALUE.READ` holders see; an approver must hold the value code (INV-0c test) |
| Design system | INV-1/INV-6 screens | Shared parts named (G14); OC-5 sticky tabs not built (dependency); person block awaiting approval; tokens unchanged |
| Items/Inventory scope §3.9 S2 "auto-receipt" | Purchase decision 19 narrows it to a draft receipt | Purchase asks Jabran (decision 19, Fable AGREE); Inventory keeps a DRAFT state either way (§3.6) |
| Accounts roadmap (5.13a with A5 first, `accounts-roadmap.md:151`) | J2 changes the approved order | Asked (J2); Payroll agrees (L-405) |
| Accounts C-6 (no INVENTORY accounts on bill lines) | Charge bills | C's `LANDED_COST` kind, a C-6 exception shaped like GRNI's (J3) |
| Scope decision 18 vs MP-7 | Value hidden from Stock Clerk while the approval sheet must show the amount | Rule: an approve code goes only to a role that also holds `INVENTORY.VALUE.READ`, with an INV-0c test that no default role breaks it. **One conflict in the §3.4 table:** the Location Manager holds `INVENTORY.MOVE.APPROVE` (own location) without `INVENTORY.VALUE.READ`, so they would approve a value change they cannot see; the same row also puts custody and approval in one role (the Fable J4 reasoning). Raised as refresh Q4; Fable AGREE with two additions; **applied** (F2): `MOVE.APPROVE` defaults to the Finance Manager and Owner, a company may grant it under an amount band, issues against an approved requisition are covered by their source; the §3.4 row is marked |
| Purchase round 3 (GR13 blind receiving with Inventory, `purchase-scope.md:228`) | §3.6 still called it a Purchase setting | Fixed (F8): a money-and-control setting in §3.4 |
| Scope decision 3 (catalogue plus per-company settings from v1) | INV-1 creates item tables before ADR-036 was to be accepted | Fixed (F9): ADR-036 items 2, 3, 5 before INV-1's first item migration (P4) |

## 9. Sources

Outside facts (official sources, read 2026-12-17):

| Id | Source | Short quote |
|---|---|---|
| S1 | Norway, skatteloven § 14-5, https://lovdata.no/lov/1999-03-26-14/§14-5 (Lovdata's amendment note ends "som endret ved lov 23 juni 2020 nr. 109") | (2) b: "de først anskaffede varer å være realisert først"; (2) c: "det ikke tas hensyn til opp- eller nedskrivning av verdien av beholdning av varer" |
| S2 | Sweden, inkomstskattelag (1999:1229) 17 kap., t.o.m. SFS 2026:2136, https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/inkomstskattelag-19991229_sfs-1999-1229/ | 4 §: "Lagret får tas upp till lägst 97 procent av lagertillgångarnas sammanlagda anskaffningsvärde"; 3 §: goods on hand "anses vara de som anskaffats eller tillverkats senast" |
| S3 | IFRS Foundation, IAS 2 Inventories, https://www.ifrs.org/issued-standards/list-of-standards/ias-2-inventories/ | "the first-in, first-out or weighted average cost formula for items that are ordinarily interchangeable" |
| S5 | Microsoft Learn, Business Central item charges (updated 2026-07-23), https://learn.microsoft.com/en-us/dynamics365/business-central/payables-how-assign-item-charges | "When you assign item charges to a purchase receipt, Business Central increases the inventory value of the received items." |
| S6 | Microsoft Learn, Dynamics 365 landed cost overview (updated 2026-09-01), https://learn.microsoft.com/en-us/dynamics365/supply-chain/landed-cost/landed-cost-overview | "by using clearing accounts that are set up for each type of cost, such as duty, freight, and insurance" |
| S7 | Microsoft Learn, Dynamics 365 role-based security (updated 2026-09-01), https://learn.microsoft.com/en-us/dynamics365/fin-ops-core/dev-itpro/sysadmin/role-based-security | "segregation of duties helps reduce the risk of fraud, and helps you detect errors or irregularities" |
| S8 | Microsoft Learn, Business Central count, adjust and reclassify (updated 2026-06-17), https://learn.microsoft.com/en-us/dynamics365/business-central/inventory-how-count-adjust-reclassify | the count list lets you "specify whether the report shows the calculated quantity" |
| S9 | Microsoft Learn, Dynamics 365 "Inventory journal approval workflows" (updated 2026-09-01), https://learn.microsoft.com/en-us/dynamics365/supply-chain/inventory/inventory-journal-workflow | "Inventory journal workflows help ensure that only approved inventory journals can be posted to transactions." (set up per journal type: counting, movement, adjustment and others) |
| S10 | Norway, bokføringsforskriften § 6-1 (endret ved forskrift 7 sep 2012 nr. 865), https://lovdata.no/forskrift/2004-12-01-1558/§6-1 | "Varelager skal telles ved regnskapsårets slutt."; "det skal fremgå hvem som har foretatt opptellingen" |
| S11 | Pakistan, FBR, Sales Tax Rules 2006 (FBR's consolidated text, "updated up to 31st July, 2026", per the Fable verdict V10), https://download1.fbr.gov.pk/Docs/202691810951482SalesTaxRules.pdf | Rule 14(1) provisos (S.R.O. 55(I)/2025): importers, distributors and wholesalers "shall furnish, in Annex - H1 of the monthly return, details of such goods purchased or imported and goods supplied"; manufacturers give Annex-J. Quote and columns as read by the Fable verdict; not re-extracted here (§6) |

(S4 is not used; ids match the refresh file.)

Code facts: BE `origin/develop` `ef98c8130`, App `origin/develop` `e729997f9` (file:line in each row); the fix round
added `shared/xlsx-reader/build.gradle.kts:9`, `:17`, `PdfExportWriter.kt:3-7`, `EmployeeExportService.kt:209`,
`PolicyChecks.kt:29`, `critical-actions.md:189`, `:260-262`, `:285`, `:293`, `accounts-approval-limits.md:186-187`,
`:323-324`, `ADR-037:405`, and corrected `accounts-c.md:335`, `:362` (after BE #117), `accounts-b.md:158`, `:183`, `accounts-a3.md:1250`,
`accounts-a1.md:158`, `:166`, `risk-paths.txt:111`, `MachinePostingService.kt:43`; the cross-lead round re-read at BE
`6eb2610cf` the lines listed in the progress note above. Past decisions:
scope decisions 1-25 (`docs/drafts/items-inventory-scope.md` §10); D-R8, rule 7, 4.11 (Accounts); D-115, D-129, D-131,
D-133, D-120 (`.review-channel/lead-decisions.md`; D-131 at `:1164-1165`); OJ-2, OJ-4, OJ-5 (BE
`docs/agents/own-journal-switch/decisions.md:7`, `:22-23`); AL-D11; D2′ (BE `docs/agents/ds-person-1/b3-define.md:383`); L-401, L-405,
L-442, L-444, L-449, L-451-L-455, L-496, L-499, L-500; Fable verdicts 2026-12-16 (`docs/drafts/fable-verdicts-2026-12-16.md`
A2, A3, A4); Fable verdict 2026-12-17 (`docs/agents/inventory-scope/fable-verdict-2026-12-17.md`, F1-F18); Purchase
scope decided (WS `4c81e6e`). Old-Mac cross-lead read (`docs/agents/inventory-scope/read-oldmac.md`, L-510). Change list, fix tables and full
sources table: `docs/agents/inventory-scope/refresh-2026-12-17.md`.
