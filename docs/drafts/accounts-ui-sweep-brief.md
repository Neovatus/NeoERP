# Brief: Accounts UI sweep A1–A31 (page anatomy) · branch `accounts/app-ui-sweep` → `main` · NeoERP-App only

Read first: workspace `../docs/PRINCIPLES.md`, `DESIGN.md`, `docs/design/ux-principles.md`, **`docs/design/specs/page-anatomy.md`** (approved; PA-0..PA-8, reviewer checklist §8), `docs/agents/page-anatomy/done.md` "UI sweep inventory" rows **A1–A31**, `docs/agents/ui-sweep-shared/done.md` + review, `docs/agents/ui-sweep-shared-2/done.md` + `review.md` (the shared components: page head + `NeoHeadActionFold`, list toolbar + filter panel + chips, `NeoCardHead`/`NeoSectionCard(actions, menuActions, selection)`, `NeoDataTable` sort/loading/`neoRowMoreColumn`, `NeoSelectionBar`, `NeoHeadRow`, `NeoStickyRecordBar`), `docs/agents/ui-sweep-hr/{brief,done,review}.md` and `docs/agents/ui-sweep-other/` (the same work done for HR and other screens: copy its shape), the rig `docs/design/screen-rig/page-anatomy.jsx`.

**Where:** Jabran's checkout `NeoERP-App`, branch `accounts/app-ui-sweep`, cut from `main` after lazy-lines #98 merged. Draft PR into `main`. Merge: the module lead's rules (targeted tests, review fixed).

**Flow (D-132, lighter):** the plan is a short table: A row → file:line today → change → test. No G2 unless the plan has an open question (then only that question goes to Fable). **Sonnet builders** (the spec is approved and fully decided). **Batches** (one builder at a time, a commit per batch):
- **S1:** A1–A7, the money lists (bills, payments, supplier refunds, invoices/credit notes, receipts, refunds, journals).
- **S2:** A8–A16 (suppliers, customers, allocations, chart, OB import, dimension values, tax codes, chart templates, Used for).
- **S3:** A17–A24 (ageing ×2, recurring, SIE imports, spreading, auto-reversals, budget versions, stand-ins).
- **S4:** A25–A31 (report parts, then TB, cash flow, P&L, BS, GL, journal listing).

**One Opus reviewer** reads all four batches against the §8 checklist and covers money and rights where a screen touches them (e.g. bulk run → selection bar, approval stand-ins). **One fixer round** (L49): HIGH/MEDIUM only; new LOWs from the re-check go to backlog rows.

## Binding rules (Jabran, old-Mac note 2026-12-04)
- Card-head actions sit at the end of the title row and fold into the outlined ⋯; never stacked below the title. Folding heads go 2 + ⋯ → main icon-only → ⋯ alone → title wraps.
- Header order: tertiary, secondary, destructive, primary, then ⋯. One primary per page head.
- On every A screen you touch, **turn trailing record actions into `actions`/`menuActions`** (pills and status labels may stay in trailing).
- Already moved mechanically by batch 2, recheck in their A rows: Customers (A9), Suppliers (A8), the Accounts calendar tab, the journal detail header card.
- No new old-pattern list toolbars or status chips; count chips are retired (PA-2).

## Also in scope
- **`BillsListDetailTest.backReturnsToTheSameRowAndScrollWithFocusOnIt`** is red on App main (expected 1400, got 1357, after the sweep's head and sticky-bar height changes): fix it in A1 with a red-first test.
- **Lazy-lines observation 3** (backlog, #98): on the invoice, an upward drag on the lines scrolls the page to the top first (page-first hand-off, D-5). Judge it against PA and fix it here if PA says so; otherwise record why it stays.

## Keep
- Every action that exists today stays reachable (head, ⋯ or row). List anything you move in done.md.
- Behaviour, rights and money logic don't change: this is layout. A change that touches a view model's logic stops and goes to the module lead.
- Lazy-lines (`NeoLazyLines`, per-line memo, save generation) is untouched.

## How
- Screens use the shared components; no screen-local copies.
- a11y: 44 pt touch floor, labels, focus order, spoken states.
- i18n en/nb/sv/da for every new or changed string; remove dead keys in all 4.
- **Targeted tests only (L48):** per batch, the touched screens' tests by `--tests` filter, red → green per PA rule you make true. Plus the affected `*SizeTest` classes at 320/375 and 130–200 % text, and `A11yBaselineTest` for those screens. `:build-rules:jvmTest` once at the end; the JVM compile and iOS link once at the end. No whole suite and no module run.
- Baseline changes only when the screen really changed; justify each in done.md.
- Before every Gradle run: `pgrep -f 'GradleWrapperMain|xcodebuild'`. The BE CNIC flow runs in parallel in the BE checkout; one heavy job at a time.
- Hand-backs list every Gradle run with its time and reason.
- Docs: user-guide pages under `docs/user-guide/accounts/` where a button moves or a filter changes; developer pages if a component API changes.
- If your context passes ~50 %, commit, write where you stopped in done.md and hand back.

## Definition of done
- All 31 rows done or "not needed: reason", each with file:line and a test.
- Reviewer ACCEPT; the one fix round closed; targeted runs green; compile + iOS link OK; `a11y-baseline-check` OK for the range.
- `docs/agents/accounts-ui-sweep/{plan,decisions,done,review,fix}.md`; developer and user-guide pages changed or "none: reason"; a measures line in workspace `.review-channel/v2-trial-measures.md`.

## Never
- `--no-verify`, force push, AI attribution (no Co-Authored-By, no "Generated with"), GitHub workflows. Builders don't push, merge or rebase. Commit by path.
- Never change a guard or rule test to make it pass. Never commit screenshots.
- No worktrees, no helper agents.
- Never open, print, grep the content of or copy `.env` files (incl. tracked `infra/.env`), `.local-secrets/**`, token/session files, `~/.gradle/gradle.properties` and other user-level `gradle.properties`, `~/.netrc`, `~/.npmrc`, `~/.aws/**`, or keys. Read one key only when needed (`grep -c '^key=' file`).
