# Neighbour sets and repo follow-ups to apply (D-135, 2026-12-09)

The workflow page (`docs/process/workflow.md` §4) says targeted tests are "the touched classes plus the neighbour set", with the table in each repo's `docs/operations/verify.md`. Those files live in the two repos, so the workspace does not edit them. Each repo lead applies its part below, in its own repo, and ticks the row here when it is merged into `develop`.

Source: `docs/process/workflow-review-2026-12-09.md`, Appendix A "The neighbour set" (split by repo; rows that apply to both repos are in both tables).

## App (`NeoERP-App/docs/operations/verify.md`)

| The change touches | Also run |
|---|---|
| shared text, string formats, fonts, a shared component's layout | every `*SizeTest` and the a11y baselines (L43) |
| any App production code | the whole `:build-rules:jvmTest` at the end of each builder turn; the i18n checks when a string literal was added (L43, L48) |
| a screen | every test class that asserts that screen, not only the plan's list (L45) |
| a contract or its examples | the App's mapping tests (L48) |
| a view model, harness or fixture that other tests fake or use | every class that fakes or uses it, found by grep (L48) |
| iOS or Android test sources | the test-source compile for that target |

## BackEnd (`NeoERP-BackEnd/docs/operations/verify.md`)

| The change touches | Also run |
|---|---|
| a bean, call, harness or fixture that other tests fake or use | every class that fakes or uses it, found by grep (L48) |
| `db/migration/**` | `DatabaseGuardCatalogueTest`, migration-head and upgrade tests, architecture tests (L46) |
| a guard's source list (RLS policies, GRANTS, step-up inventory, critical actions) | the test classes that read that list (L50) |
| a contract or its examples | the producer's `…examples.*` tests (L48) |
| a new job or path in a service | the packages that own cross-cutting coverage tests, e.g. `OwnerOwnPathsCoverageTest` (L44) |

## What each repo still needs

| # | Item | App | BackEnd |
|---|---|---|---|
| 1 | Neighbour table above added to `docs/operations/verify.md` | [x] App#121 | [x] BE#91 |
| 2 | The October workflow skill reduced to a pointer at the workflow page (keep only repo-specific technical gates): `NeoERP-App/.claude/skills/neoerp-workflow/SKILL.md`, `NeoERP-BackEnd/.claude/skills/neoerp-backend-workflow/SKILL.md` (and the matching `.codex/skills/` copies) | [x] App#121 | [x] BE#91 |
| 3 | Repo `AGENTS.md` (and `.claude/CLAUDE.md`, `.codex/CODEX.md` where they cite `WORKFLOW.md` or the v2 draft) point at the workflow page for process | [x] App#121 | [x] BE#91 |
| 4 | Brief, review, done and tester templates: branch base `develop`. Done in the workspace `docs/templates/` (first line of each, 2026-12-09); any repo-local copy or skill that still says `main` or `phase/*` gets the same fix | [x] App#121 | [x] BE#91 |
