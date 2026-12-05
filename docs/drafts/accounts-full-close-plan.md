# Accounts and Budgets: full close (Jabran 2026-12-05: "close the accounts & budget fully")

Every open Accounts/Budgets backlog row whose "when" is before or at the Accounts close is closed in code, not carried over. What stays open is only what cannot be done now: legal/adviser confirmations, Phase 5 (FBR DI), multi-currency, go-live gates (pen test, accountant), and Jabran's real-stack device round (ACC-DEVICE, A-VO).

## Order (one heavy job at a time; vertical: BE first, App right after)
1. **Merge App #105** (running: Release timing, device E2/E3/F, stack stop).
2. **Backlog reconcile (lead, no builder):** strike the rows #105 and the BE flows already closed (the "When: App batch" rows 831–834, 859, 863, 871, 872, 876, 877, 879, 880; step-up A7–A10, A62, probe, evidence XML rows 842–844, 850, 860; Nordic collation 867), each with the PR and commit that closed it. A row that is not really closed moves into a flow below.
3. **BE close-out flow** (`accounts/be-full-close`, Opus, one plan, one reviewer, one fix round):
   - **Keyset paging** on the 9 money lists and budget versions: (sort key, id) with an opaque cursor; ids first, then columns; offset kept only where a list is short by nature. Row 866.
   - Budget versions `needsYou=true` filtered in SQL before the page cut (row 884).
   - **V97**: `accounts_setups.chart_replaced_by` written with the version bump, replay check O(1) (row 890); index `(company_id, parent_id)` on dimension values (row 901).
   - Dimension parent rule: refuse create/move under an inactive header; existing children untouched (row 902; BC/Nordic practice).
   - `DatabaseRoleTest` fork order: fix the two Budget migration tests (row 865).
   - Money-invariants, risk-check-test, `DatabaseGuardCatalogueTest`; targeted tests (L48); App needs in `app-followups.md`.
4. **App close-out flow** (`accounts/app-full-close`, starts when BE step 3 merges; Sonnet where decided, Opus for step-up/money):
   - Keyset cursor paging on the same lists (from step 3's `app-followups.md`).
   - **Bank verification setting screen (step-up A1, T3)**: module-lead decision = build it. A T3 company setting needs a screen; without one only the API can change it (row 892).
   - Every "When: Accounts final checks" row: 838 (lazy lines on device → in the device check), 885, 904, 905, 908, 909, 911, 912, 913, 916, 917, 918, 919, 920, plus the #105 re-check rows L13–L18 not listed here.
   - One reviewer, one fix round; a stack check of the paging and the A1 screen.
5. **Final checks** (once, after step 4): full BE accounts module run, full App run, money-invariants, iOS walk, Android FLAG_SECURE (if an emulator exists).
6. **Clean-up and close note**: branches, processes, disk; PROJECT-STATE, JABRAN-TODO, lessons; old-Mac hand-over. Then Inventory (L50 vertical slices).

## Stays open after the close (by design)
PK-CNIC confirmation and the FBR DI check (Phase 5, roadmap 5.4); RISK-REVEAL acceptance (go-live); multi-currency rows; go-live gates; ACC-DEVICE and A-VO (Jabran's real-stack round after Payroll closes) and the UI findings from it, incl. the Allocations filter space.
