# Inventory plan: cross-lead read (old Mac, 2026-12-17)

Seat: old-Mac lead's cross-lead reader (PRINCIPLES 12), read only, independent of the Fable verdict. Code was read with
`git show` / `git grep` only. Heads: BE `origin/develop` **`6eb2610c`**, which is 7 commits after the plan's `ef98c8130`
(DS-PERSON-1 B4, #117). App `origin/develop` **`e729997f9`**, the same as the plan. WS `master` at `b3be885b`.

Read: `docs/agents/inventory/inv-0-plan.md`, `docs/agents/inventory-scope/refresh-2026-12-17.md`,
`docs/agents/inventory-scope/fable-verdict-2026-12-17.md`, `docs/drafts/items-inventory-scope.md` (status, X8),
`docs/PRINCIPLES.md` 9-12, `docs/domain/RULES.md` §3, §7, §8, §10, BE `docs/adr/ADR-037-…md`,
`docs/drafts/purchase-scope.md` (decided 2026-12-17), and `JABRAN-TODO.md` INV-0.

## Verdict: GAPS

J1-J5 stand, and none needs to be asked again. Most of the plan holds against the code. The gaps are in the plan's
facts and its slice pre-work, not in Jabran's answers. All of them must be fixed before the INV-0 Define. Counts:
**1 HIGH, 6 MEDIUM, 7 LOW.**

## 1. Sources (PRINCIPLES 12)

**Outside claims (12 checked).** Each is cited with an official URL, a short quote and a date. I re-read four of them
myself today:
- S1, skatteloven § 14-5 (2) b and c: both quotes are verbatim, and the amendment note "som endret ved lov 23 juni 2020
  nr. 109" is right.
- S10, bokføringsforskriften § 6-1: both quotes are verbatim, and "Endret ved forskrift 7 sep 2012 nr. 865" is right.
- S9, Dynamics 365 inventory journal workflows (updated 2026-09-01): the quote is verbatim. The page lists seven
  journal types.
- S2, IL 17 kap.: the version "t.o.m. SFS 2026:2136" is confirmed. The 3 § and 4 § wording was **not** reached (the
  page is too long), so I rely on Fable's V2 for it.

I did not re-read S3 and S5-S8; Fable re-read them. S11 (Annex-H1 / Annex-J) rests on Fable's reading, and the plan
says so in §6. The other claims checked are the method defaults per country (decision 5) and the four Annex-H1/J facts.

The Not verified list is honest: every unverified item I found is on it, with one exception (M2 below: GRNI as a
protected control kind is cited as if it were built).

**Code citations (more than 40 checked at `6eb2610c` / `e729997f9`).** These hold:
- Accounts posting and year end: `MachinePostingService.kt:43`, `:253-268` (`itemAllowed = false` at `:265`);
  `YearEnd.kt:56`, `:69-72`; `PostingLineValidator.kt:27`; `MachinePostingController.kt:39`, `:61`, `:73`, `:86`;
  `PeriodCloseCheck.kt:28-38`.
- People and tokens: `Journal.kt:71-72`; `JwtCustomizerConfig.kt:109`.
- Security library and catalogue: `Endpoints.kt:47-54`, `:123-137`; `EntitlementCatalog.kt:30`, `:176-186`, `:202`;
  `EntitlementService.kt:528-531`, `:720`.
- Org: `OrgIsolationTest.kt:115`; `CreateWarehouseRequest.kt:16`; `WarehouseType.kt:3`; `WarehouseService.kt:36-50`;
  `UserOwnerLookupJdbcAdapter.kt:30`; `OrgScopeResolver.kt:53`; `BranchRepositoryAdapter.kt:37`.
- Approvals and journals: `PolicyChecks.kt:29`; `V48__approval_stand_ins.sql:9-21`; `JournalPolicy.kt:37`;
  `money-invariants.sql:26-30`.
- Spreadsheet and PDF: `xlsx-reader/build.gradle.kts:9`, `:17`; `XlsxExportWriter.kt:3-10`; `PdfExportWriter.kt:3-7`;
  `EmployeeExportService.kt:14-15`, `:209`.
- Payables and events: `V31__c_payables.sql:598`, `:644-648`; `ApDocumentWrites.kt:118`;
  `ArDocumentDraftService.kt:655`; `AccountsDomainEventWriter.kt:24-25`, `:30`, `:55-56`;
  `AccountsEventsController.kt:27`.
- BE docs: `accounts-approval-limits.md:27-31`, `:43`, `:49`, `:132`, `:186-187`, `:323-324`, `:333`;
  `critical-actions.md:13`, `:29-30`, `:189`, `:260-262`, `:285`, `:293`, `:341`; `standard-roles.md:49-53`, `:295`,
  `:300`, `:368`, `:370-375`; `own-journal-switch/decisions.md:7`, `:21-24`; `b3-define.md:383-385`;
  `accounts-a1.md:158`, `:166`; `accounts-a3.md:1250`; `risk-paths.txt:111`.
- App: the six `Neo*.kt` parts sampled; `building-blocks.md:992`, `:1008`.

The ones that moved or are wrong are findings L1-L3 and M2.

## 2. Findings

### HIGH

**H1. The "Items on from any of four modules" rule (decision 1, G1) also needs user-service, not only the security
library.**
- **What the code does today.** Every permission has exactly one `entitlement_module`
  (`user-service/.../V24__permission_metadata.sql:24`). When the column is empty, the module comes from the code's
  prefix (`EffectiveAccess.kt:110-112`).
- **What that blocks.** A company that does not have that module:
  - cannot add the code to a custom role (`RoleService.kt:911`, `:944`, `MODULE_NOT_ENTITLED`);
  - cannot give it as an Extra (`AccessGrantRules.kt:420-422`);
  - sees it as "not entitled" in effective access and the preview (`EffectiveAccess.kt:115-117`, `:181`;
    `AccessPreviewService.kt:130`; `MembershipAccessService.kt:143`).
- **What that means for decision 1.** With Finance alone, every `INVENTORY.ITEM.*` code (§3.4, given to the Finance
  Manager and Accountant for exactly that case) is refused or shown as off. Decision 1 then fails for Finance-only
  companies, and INV-1 would find this late.
- **Where the plan misses it.** G1 and §3.3 say "the library changes once" (`shared/neoerp-security` only), and INV-0b
  lists no user-service file.
- **Fix.** Define the any-of rule once, at the source: for example an "area → modules" entry in
  `shared/entitlement-catalog`. Then read that one definition both in the `@ServiceEndpoint` check and in user-service's
  `entitlementModuleOf` / `isEntitled`, so the rule is not stated in two places (PRINCIPLES 10, 11). Add this to
  INV-0b, with a red-first test: a Finance-only company can grant `INVENTORY.ITEM.CREATE` in a custom role.
- **Risk:** security.

### MEDIUM

**M1. The cap below which no approver is needed is still decided in two places.**
- **Inventory side.** G9 and §3.4 leave it open whether the auto-post limit becomes "a first no-step band in
  `shared/approval-model`" or "stays a `company_settings` amount". §3.2 already puts the limits in
  `inventory.company_settings`.
- **Purchase side.** The decided Purchase scope puts the matched-bill cap only in approval limits and forbids a second
  threshold elsewhere: "no second threshold grows in C" (`purchase-scope.md:583`, decision 4, `:1031`).
- **The storage is already copied once.** Approval-limit storage, proposals, `confirmed_alone` and `ownerOwnAllowed`
  live per service: in accounts-service (34 files) and again in payroll (`payroll-service/.../V42__payroll_approval_limits.sql:69-83`).
  Inventory would be the third copy and Purchase the fourth.
- **Fix.** One decision, at the approval-limits source, before INV-0e: the no-step band, and whether the propose /
  confirm / acknowledge-alone tables and endpoints become a shared part or are copied per service. Name payroll V42 as
  the reference if they are copied. Drop the `company_settings` option, so INV-0a does not seed limits there in V1.

**M2. GRNI is cited as a built "protected control kind". In code it is not one.**
- **What the code says.** `control_kind_owners` allows only `AR, AP, BANK, TAX, INVENTORY, PAYROLL, INTERCOMPANY`
  (`V10__a1_journals.sql:51-53`). The column is `VARCHAR(16)` (also `V6__a0_baseline.sql:46`, `:79`). The GRNI role has
  control `none` (`packs/2026.2/account-roles.csv:29`).
- **What the contract says.** C-27 specifies GRNI as protected (D-62, `accounts-c.md:362` at `6eb2610c`), but the
  named test `manualJournalOnGrniRefusedOnceUsed` (`accounts-c.md:1460`) does not exist in `services/`.
- **What the plan builds on it.**
  - §3.6's posting shape says "control kinds INVENTORY and GRNI".
  - J3 says `LANDED_COST_CLEARING` is "a protected control kind like GRNI … C-27's GRNI rule".
  - `LANDED_COST_CLEARING` has 20 characters, so it cannot be a control kind under `VARCHAR(16)` without a widening
    migration.
- **Fix.** Name the missing build work, in ACC-STOCK-LOCK or ACC-STOCK-LINES:
  - add GRNI and the landed-cost kind to the control-kind CHECK, widen the column (or use a short kind code);
  - set the pack roles' `control`;
  - pin them in `PostingClientsProperties.controlKinds` (`PostingConfiguration.kt:21-33`).

  G3 should also reuse the existing switch `control_kind_owners.subledger_only_after_use`
  (`V25__sb2a_engine_amendments.sql:54-59`, AP at `V31:21`) for INVENTORY, rather than describe a new mechanism. J3's
  choice (one role) is not affected.

**M3. The go-live gate rows that J1's decision relies on are not written yet.**
- J1 was answered "with the go-live gate": no real agreement may include a module whose base features are not
  released (plan §7, `fable-verdicts-2026-12-16.md:46`).
- The importer gate (no Inventory go-live for importers before 5.9 and landed cost) is in the same state (§4 INV-3).
- Neither row is in BE `docs/operations/hosting-and-go-live-requirements.md` at `6eb2610c` (grep: no "inventory",
  "released" or "importer").
- **Fix:** add both rows before INV-1 merges. That is when J1 flips INVENTORY.

**M4. The slice risk labels go below the workflow's risk switch.**
- The workflow makes any slice RISK if it has a migration, statutory output, or touches permissions or company
  isolation (`docs/process/workflow.md:20`).
- In the plan's §4:
  - INV-1 is "statutory" only, but it has new RLS tables, `anyModule` endpoints, `CATEGORY_ACCOUNTS` (posting
    accounts) and the Accounts consumer of the item feed.
  - INV-1b, INV-7 and INV-8 are "none". They all migrate, and INV-8 produces Annex-H1/J (statutory) and exports
    (step-up T1).
- **Fix:** relabel them. The lead may raise a label, never lower it.

**M5. The order and boundary between the Accounts slices and J2 are not stated.**
- §4's order puts ACC-PIN and ACC-ITEM-LINES (`itemAllowed` for source INVENTORY on today's machine path) before the
  5.13a core.
- 5.13a brings its own source outbox, client handling and tie-out (`accounts-roadmap.md:151`).
- The plan does not say whether ACC-PIN and ACC-ITEM-LINES land on the path 5.13a keeps, or become part of 5.13a's
  Define. Without that, one of them may be built twice.
- **Fix:** 5.13a's Define (written against Inventory and A5, per J2) takes in or confirms ACC-PIN and the machine-path
  half of ACC-ITEM-LINES. Each slice then stays testable alone with the test client.

**M6. The RULES §3 wording leaves out the branch level.**
- RULES §3 resolves modules down to the branch (`RULES.md:58-63`).
- §3.3 says the any-of check passes "when any listed module resolves on for the company". The proposed RULES text
  (§3.6) does not say this.
- That leaves one case undecided: INVENTORY on for the company, off at a branch. Do items still work there, and are
  stock features off only at that branch? `STOCK_BY_WAREHOUSE` and `STOCK_COUNT` are BRANCH-scope features
  (`EntitlementCatalog.kt:183`, `:186`).
- **Fix:** write it in the RULES wording, once. It is source wording, not a new decision: it follows decision 1.

### LOW

- **L1.** Citations that moved after the refresh (BE #117):
  - `accounts-c.md` C-6 is now `:335` (cited `:332`) and C-27 is now `:362` (cited `:359`).
  - `SpreadingJsonMapper.kt:235` is no longer a `personIdOf` look-alike (it now calls `personIdOf`, `:94`, `:230`).
    Drop it from Q1's list.
- **L2.** All `purchase-scope.md:NNN` citations in §3.6 and §8 are from round 3 (`7b8f476`). They do not match the
  decided text: GR13 is `:228`, not `:226`; §5.5 is `:610-625`; S9 is `:709`; S20 is `:720`; the matched-bill cap is
  `:583`. Re-cite them at the decided commit.
- **L3.** The "Coming later" rule is at `EntitlementModels.kt:70`; `:69` is the comment.
- **L4.** For Annex-H1, Fable lists a **sales tax rate** column (verdict §5 gap 1). The F10 contract line names the HS
  code, FBR unit, quantity in the FBR unit and tax treatment, but not the rate. Add "rate as on the invoice line" from
  the same event.
- **L5.** The stock-versus-books tie-out is defined twice: as P15's "daily job comparing two services" and as 5.13a's
  "daily tie-out per source (stock vs GL …)". Keep one, 5.13a's.
- **L6.** Person columns:
  - G12 names them `<act>_by` + `<act>_by_name`. Accounts uses `<act>_by_user_id` + `<act>_by_name`, with a pairing
    CHECK: no name without an id (`V98__person_names_optional.sql:1-16`). Use the same names and CHECK.
  - Keep the free-text "counted by" outside that pair, as the plan says.
- **L7.** Process: PRINCIPLES 12 says Jabran gets the questions only after the cross-lead READY (`PRINCIPLES.md:82-84`).
  J1-J5 were answered first. The answers stand (section 4), but the order should be noted in the lessons register.

## 3. Product fit, connectors, slices (summary)

**Product fit.**
- RULES §7 and §8: consistent; only item master data crosses companies (ADR-036 item 2), and a franchise joins only by
  its own opt-in.
- RULES §10 and the auto-post `0`: the plan's local ruling is right. But the source sentence in RULES §10 should be
  scoped to agreement limits (PRINCIPLES 11) rather than overruled per feature.
- ADR-018: the plan correctly keeps the Item row Inventory's, with an amendment.
- DS-PERSON-1: right (G12, L6).
- Design system: the shared parts exist where cited. OC-5 sticky tabs are still unbuilt (`backlog.md:1193`) and are
  correctly a dependency.
- Purchase boundary: consistent with the decided scope (S20 cost hiding, S23 receipt checks, GR13 blind receiving in
  Inventory, decision 9 tolerance on the item or unit group, IX13 filing with Accounts E and data from INV-8), apart
  from M1 and L2.

**Connectors (ADR-037).**
- Every outside service is a port: FBR reference reads (one D8b row, Q3), `MailSender`, and `CustomsDeclarant` /
  `TradeStatisticsReporter` (ADR-037 D8, `:389`).
- Libraries (barcode, PDF, XLSX) go in build rule R2's table. That is right per PRINCIPLES 9 and ADR-037 `:405`.
- ADR-036 as the number for the cross-company ADR does not clash: ADR-037 records 025-036 as reserved (`ADR-037:12-14`).

**Slices.**
- The INV-0a to INV-0e split is sound, and each part can be tested alone.
- The order otherwise holds once H1 (INV-0b scope), M2 (ACC slices), M4 (labels) and M5 (5.13a boundary) are fixed.
- J2 placement: as decided, its own Accounts flow after INV-1 and before INV-2.

## 4. Jabran's J1-J5

| J | Check | Result |
|---|---|---|
| J1 | Flip at INV-1; the new rows included and off by default | Stands. It depends on the gate row (M3), which is not written yet. H1 affects Finance-only items, not the flip. |
| J2 | 5.13a as its own flow before INV-2 | Stands. M5 is about how it is built, not whether. |
| J3 | One `LANDED_COST_CLEARING` role | Stands. M2 corrects a wrong premise ("like GRNI"), but the role choice does not rest on it. |
| J4 | The permission table and defaults | Stands. It depends on the G2 location test (already planned) and on H1 for the Finance-only cells. |
| J5 | Owner's own count, with a reason, at T3 | Stands. It is consistent with rule 7, OJ-4, OJ-5 and D-131 (`lead-decisions.md:1164-1165`). |

## RE-ASK Jabran

None.

## Re-check (2026-12-17, fixes `241dd5a`, `579b4d9`, BE #118 `98886f975`)

Read on WS `master` `c0866e63` and BE `origin/develop` (which contains `98886f975`). I checked only what changed: the
plan `docs/agents/inventory/inv-0-plan.md`, and the fix map in §9 of
`docs/agents/inventory-scope/refresh-2026-12-17.md`.

### Verdict: GAPS (pointers only)

Every finding is fixed in substance. Two of them still need the plan to point at the shared place that L-514 named.

**Both corrections to my read are accepted:**
- `STOCK_BY_WAREHOUSE` is at `EntitlementCatalog.kt:181`. My M6 wrongly cited `:183`, which is `BATCH_SERIAL`.
- INV-0d is security. `shared/entitlement-catalog/**` is a risk path (`risk-paths.txt:145`), and the plan's
  `:184` row now says so.

| Item | Fixed? | Where (plan line, unless named) |
|---|---|---|
| H1 | Yes | G1 (`:154`). INV-0b (`:182`, `:226-229`): the rule is defined once in `shared/entitlement-catalog` and read by `EffectiveAccess.kt:110-117` (the callers in RoleService and AccessGrantRules are named). Red-first test: a Finance-only company grants `INVENTORY.ITEM.CREATE` in a custom role. |
| M1 | Substance yes; **pointer missing** | The `company_settings` option is dropped (`:200`, `:314-315`, `:666`, `:763`). But the plan says only "the approval-limits source". It does not name the one shared approval-limits proposal that Purchase round 4 is writing (L-514, `leads.md:6033`ff). |
| M2 | Substance yes; **pointer missing** | The control-kind work is fully described (`:514-522`, `:350-352`, `:576`). But it is still listed in the plan's own ACC-STOCK-LINES / ACC-STOCK-LOCK. L-514 decides it goes into one new section of `docs/drafts/accounts-roadmap.md`, "Accounts prerequisites for Purchasing and Inventory", and the plan has no pointer to it (`grep` finds none). |
| M3 | Yes in BE | `hosting-and-go-live-requirements.md:190` (INV-G1) and `:191` (INV-G2) at `98886f975`, which is on `origin/develop`. Plan `:488` still says "the lead adds …". Change it to cite INV-G1 and INV-G2 (LOW, with the pointer edit). |
| M4 | Yes | `:486-504`: every slice is RISK. INV-1: security, money, statutory, migration. INV-1b and INV-7: migration. INV-8: statutory, security, migration. INV-0d: security (`:184`). |
| M5 | Yes | `:508-512` ("Which path"). |
| M6 | Yes | `:231` (company level; a branch override turns off only that branch's stock features, `EntitlementCatalog.kt:181`, `:186`); `:761`. |
| L1 | Yes | `accounts-c.md:335`, `:362` (`:86`, `:576-581`, `:809`); `SpreadingJsonMapper` dropped from the look-alikes (refresh `:115`). |
| L2 | Yes | Re-cited at the decided Purchase text (for example `purchase-scope.md:583` at `:315`). Moving the citations to § anchors (L-513) is fine. |
| L3 | Yes | `EntitlementModels.kt:70` (`:106`, `:342`). |
| L4 | Yes | `:412` (the sales tax rate as on the invoice line). |
| L5 | Yes | P15 and `:512` (stock = GL is 5.13a's tie-out). |
| L6 | Yes | `<act>_by_user_id` + `<act>_by_name` with the pairing CHECK (`:200`, G12 `:165`). |
| L7 | Accepted | Recorded in refresh §9 for the lessons register. It is not a plan change. |

The Purchase-interface fixes in `579b4d9` (P-a purchase return move, P-b `grniCredited`, P-c ADR-036 item 9 option
(A)) are consistent with the decided Purchase scope. No new finding.

### To reach READY (plan edits only, no new decision)

1. **M1:** point G9 and the §3.4 note at the shared approval-limits proposal (Purchase round 4) by its path, once it
   is posted.
2. **M2:** replace the control-kind list in §4 with a pointer to the section "Accounts prerequisites for Purchasing
   and Inventory" in `docs/drafts/accounts-roadmap.md`, with its slice ids. Keep the one-line summary only.
3. **M3:** cite INV-G1 and INV-G2 at `:488`.

### RE-ASK Jabran

None.
