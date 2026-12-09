# Skill edits: lessons as suggested edits

From 2026-12-09 (D-135; the workflow page §5). A lesson is a suggested edit, or it is nothing. One row per item. The lessons register (`docs/lessons.md`) is closed.

**Targets, in this order** (the first that fits wins): 1 a check (test, build rule, script) · 2 a template line (`docs/templates/brief.md`, `review.md`, `tester.md`, `done.md`, or a repo's `AGENTS.md`) · 3 the workflow page · 4 `docs/PRINCIPLES.md`.

**Who applies:** targets 1 and 2 by the lead at once (then tell the other lead) when the source is a HIGH, a correction from Jabran, or the second row with the same miss class and target; otherwise the row stays "proposed". Targets 3 and 4 only at the weekly review point, both leads in one commit, after Jabran's yes.

**Miss classes:** 1 brief silent or unclear · 2 builder missed the brief or spec · 3 missing or weak test · 4 platform or build · 5 regression · 6 security or company scope · 7 money or format · 8 gate or process · 9 seam (BE↔App, or a test seam) · 10 caused by a fix.

**Weekly review point** (about 30 minutes, one lead): count the week's rows by miss class and target; apply or reject every "proposed" row older than a week; for each line added in the last two weeks say keep, change or drop from its numbers in `measures.md`; send Jabran at most 10 lines.

| date | source (flow + finding id, or Jabran's words, at most 15) | miss class | target file | the edit (the exact line to add, change or delete) | status (proposed / applied `<sha>` / rejected: why) |
|---|---|---|---|---|---|
| 2026-12-09 | wait loops left running, at least 7 times (L58, L39, L48) | — | 1: a shared wait script next to `scripts/gradle-job.sh`; then `docs/templates/brief.md` | Brief template: "Wait with the wait script. Never write a loop." Delete the wait-loop paragraph (about 150 words) in `brief.md`. | proposed |
| 2026-12-09 | Jabran 2026-12-09: "Is it not the code you check instead of screenshot?" | — | 2: `docs/templates/tester.md` and the brief template's visual line | "Look at a screenshot of each changed page at 390 and 1440, dark once, before any script sweep. List the pages you looked at." | proposed |
| 2026-12-09 | seed scripts only checked with `bash -n` (spreading 1, S5, allocations, Payroll seed) | — | 2: `docs/templates/done.md`, build row | "A script the flow adds has run on the stack; paste its last line." | proposed |
| 2026-12-09 | App #118 review F1 (MEDIUM): extraction brief moved a component but not the build-rule test its docs name | 1 brief silent | 2: docs/templates/brief.md, scope block | "When code moves between branches, move every test and build rule that names it (grep the file and spec names in build-rules and tests)." | proposed |
- 2026-12-09 · new Mac · DS B2: briefs say "never `gradlew --stop`", but `scripts/gradle-job.sh` runs `--stop` on its own slot home; suggest the brief line read "never `gradlew --stop` outside `gradle-job.sh`; stop your own daemons with `kill -TERM`". Also: worktrees have no `local.properties`, so the brief should say Android compiles use `ANDROID_HOME=~/Library/Android/sdk` (create no file).
- 2026-12-09 · new Mac · DS B3: (1) a brief that says "stop on RISK" must not also order a red step inside a gate glob; say "RISK expected (gate test); build on". (2) a11y update mode writes tag/target lines its own check ignores, drops lines that still pass, and the size tests rewrite tracked spreading images; the regenerate needs a "B3-caused lines only" filter or a fixed update mode (tooling row). (3) every commit has the same git author, so "lead-only growth" is only visible in commit messages; suggest a `Growth-by: lead` trailer checked by a11y-baseline-check.
- 2026-12-09 · runner briefs · The harness moves long Gradle runs to the background after ~180 s; a runner that does not see output may think the run was lost and start a second copy (C3 merge check, 18 min overlap). Add to runner briefs: "If your run goes to the background, wait for its notification; never start the same run again; a pgrep hit from your own wrapper means it is still running."
- 2026-12-09 · builder briefs · Wait loops on `pgrep -f "<name>"` match their own command line and never end (two C2a loops ran ~4 h). Use `pgrep -f '[n]ame'` bracket form in any loop.
