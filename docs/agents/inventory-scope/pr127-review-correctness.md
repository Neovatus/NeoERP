# BE PR #127 (INV-0d, Inventory catalogue rows "Coming later"): correctness seat

**Verdict: MERGE**

No HIGH or MEDIUM findings. Two LOW items and some INFO notes. None of them blocks the merge.

Reviewed: `git diff origin/develop...origin/inv/inv-0d-catalogue` (red `c3cdf6967`, green `0a54356c3`, report
`f36d91366`). I read the code only and ran no Gradle. Sources: BE `docs/agents/inventory/inv-0-define.md` §3.4, §3.5
(`:770`), §6, §8.2, §8.5, §9; WS `docs/agents/inventory/inv-0-plan.md` §3.5 (`:327-343`) and J1 (`:531`); WS
`docs/drafts/items-inventory-scope.md` (`:703-705`, `:846`, `:850`); WS `.review-channel/lead-decisions.md:1249-1250`
(D-209 3b/3c).

## Checks

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Every INVENTORY feature named by the Define and plan, with the right code, scope, inclusion and `released == false` | Pass | `EntitlementCatalog.kt:181-195` at the branch tip. `inv()` takes `released` as a required parameter with no default (`:181`). The five existing rows keep their name, default, kind and scope (STOCK_BY_WAREHOUSE and STOCK_COUNT are BRANCH) and now have `released = false`, each with its slice noted: INV-2, INV-9, INV-4, INV-2, INV-6 (`:183-188`, as Define `:600-601`). Three new rows, all COMPANY scope, default off, INCLUDED, unreleased: GROUP_CATALOGUE until INV-1c (`:191`), INTERCOMPANY_TRANSFERS until INV-4b (`:192`), STOCK_APPROVAL_LIMITS until INV-3 (`:195`). This matches Define `:602-604`, plan `:332-333` and J1 `:531`. Nothing extra was added: Define `:770` says no in-transit feature, and none was added. Nothing is missing: the plan's `:334-336` mapping needs no further rows. No org migration, as Define `:609` requires. |
| 2 | Display names | Pass (see LOW-1) | "Group catalogue" is the scope draft's own row title (`items-inventory-scope.md:846`) and uses en-GB spelling like the rest of the product. "Intercompany transfers" uses the catalogue's existing one-word term: FINANCE.INTERCOMPANY is named "Intercompany" (`EntitlementCatalog.kt:119`, WS `feature-catalog/catalog.md:78`), and the App uses "Intercompany …" in the rig (`accounts-data.jsx`). Both names are in sentence case (App `ux-principles.md` §9, `:99-101`). "Approval limits" is the name D-209 3c fixes (`lead-decisions.md:1250`). I propose no other names. |
| 3 | Org effective read shows all of them off; user-service unaffected | Pass (see LOW-2) | `EffectiveEntitlementsWebTest.kt:228-243`: the INVENTORY module lists the eight codes in catalogue order, each `on=false offCause=NOT_AVAILABLE`. `EntitlementResolverTest.kt:643-687`: with INVENTORY in the agreement, switched on, and every stored row and override on, all eight still resolve `released=false effective=false … NOT_AVAILABLE`, and the module counts "0 of 0". user-service reads only the catalogue's module list (`ModuleCodes.kt:41`, `implementedCommercialModuleCodes`), never its features, so it does not change. Org maps the features one to one (`ModuleFeature.kt:74`). |
| 4 | The reds failed for the right reason | Pass | The red commit `c3cdf6967` changes tests only (3 files), and the test files are identical between red and green. At `f9156b346`, `f()` defaulted `released = true` (`EntitlementCatalog.kt:55`), and `NOT_AVAILABLE` already came from `!moduleImplemented` (`EntitlementResolution.kt:448`). So `inventoryBatchSerialIsUnreleasedAndNotAvailable` could only fail on `released=true`. That is what the report shows, and its correction of Define §3.4 (fact 2, `inv-0d-report.md:69-74`) is right. Pinning `released` and `offCause` together keeps the test meaningful after INV-1 flips the module. |
| 5 | Rename applied everywhere in BE | Pass | `git grep 'INVENTORY\.APPROVAL_LIMITS' origin/inv/inv-0d-catalogue` finds only `inv-0d-report.md:63`, which is a history note. The Define (`:603-605`, `:689`, `:1034`, `:1053`), `docs/api/inventory.md` (`:511-514`, `:535-540`) and `docs/api/org.md:1870-1873` all use `STOCK_APPROVAL_LIMITS`. Bare-code uniqueness still holds (`ModuleFeatureCatalogTest.codesUniquePerModule`, `:68-76`). |
| 6 | Docs pages | Pass | `docs/api/org.md` (the "Coming later" list), `docs/api/inventory.md` (§5 line pins `:183`/`:188` are correct at the tip; §12.1 and §12.2), and the Define. Every line number cited (`:113`, `:181-195`) matches the tip. No user-guide page lists catalogue features, so none needed to change. |

Also checked:
- `scripts/risk-check.sh:448` re-pins `ModuleFeatureCatalogTest.kt` to `cb0be421…`, which equals the blob at the branch tip.
- `EntitlementCatalog.kt` and the two org tests are not pinned in `KNOWN_FILES`.
- The comment "23 surviving + 88 new, INVENTORY 5" in `ModuleFeatureCatalogTest.kt:176-179` is arithmetically right: 8 rows minus 3 surviving old codes = 5 new.
- `existing23CodesUnchanged` does not pin `released`, so the five old rows still pass it.

## Findings

### LOW-1: the report misquotes the scope draft for "Intercompany transfers"
`docs/agents/inventory/inv-0d-report.md:76` says the two names are "the names the scope draft uses" at
`items-inventory-scope.md:846` and `:850`. Line `:846` does say "Group catalogue". Line `:850` says "Linked inter-company
transfers" (hyphenated, with "Linked"). The chosen name is still the right one, because it follows the catalogue's own
"Intercompany" (`EntitlementCatalog.kt:119`).
**Fix (optional, report text only):** "`:846` Group catalogue; `:850` says 'Linked inter-company transfers', shortened
to the catalogue's one-word 'Intercompany' (`EntitlementCatalog.kt:119`)."

### LOW-2: the "demo company" done row is shown at web and resolver level, not on a seeded company
`EffectiveEntitlementsWebTest.kt:87` stubs `EntitlementUseCases.resolveEffective` with the pure `EntitlementResolver`, so
the persistence path and a real demo-seed company are not exercised. The report says so ("Not verified", `:94-96`).
Calling it "real resolver" is accurate, but the use-case layer is mocked. The risk is low: `ModuleFeatures` maps the
catalogue one to one, and the reads of stored rows were not changed.
**Fix:** after merge, once the stack runs `develop`, the lead does one
`GET /api/org/companies/{demoId}/entitlements/effective` read and records the eight INVENTORY rows `on=false` /
`NOT_AVAILABLE` in the lane note.

### INFO
- **I-1: branch is behind develop.** The branch is one merge behind `origin/develop` (`70066d4f3`, #126). `git merge-tree` reports a clean merge, and #126 touches none of this PR's files.
- **I-2: workspace catalog rows.** WS `docs/agents/feature-catalog/catalog.md:143-150` still lists the old INVENTORY set, including the dropped PURCHASING row and "Batch and serial tracking". It lacks the three new rows and the "Coming later" status. This is the lead's job after merge (Define §3.4 Docs, `:622`).
- **I-3: old code name in workspace history notes.** `INVENTORY.APPROVAL_LIMITS` still appears in `inv-0-define-verdict-oldmac.md:87,192,243` and `inv-0e1-0e2-read.md:126`. These are history notes and should stay as they are.
- **I-4: Define scope line cites old line numbers.** The Define scope line `inv-0-define.md:599` still cites `EntitlementCatalog.kt:179-186`, the lines as they were when the Define was written. The report's fact 4 gives the new lines, so no change is needed.
- **I-5: two `risk-check-test.sh` failures already on `develop`.** The `OnboardingService.kt` pin is stale, and `scope_reads_the_real_graph` returns FULL. Both fail on `develop` without this PR (report `:56-60`). This is an open item for the lead, not for INV-0d.
- **I-6: the App needs no change for the rename.** No App code refers to the INVENTORY approvals code: `git grep` in `NeoERP-App` finds no `GROUP_CATALOGUE`, `STOCK_APPROVAL_LIMITS` or `INVENTORY.APPROVAL_LIMITS`.
