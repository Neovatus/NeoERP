# BE seeders follow-up task (Jabran's paste, 2026-12-06, verbatim)

Task: three more fixes to the demo seeders after BE #82 (BackEnd only). Details in the workspace docs/inbox/accounts-lead.md, entry "2026-12-06 · FIX REQUEST · From: old-Mac lead · Re: BE #82 seeders on the old Mac's itqan-test".

What failed on the old Mac's fresh itqan-test (BackEnd main 30092238, Tailscale mode, full seed order from docs/operations/itqan-test.md):
1. seed-demo-accounts.sh go-live replay check fails about half the time. GO_LIVE_US cuts the answer's nanoseconds to 6 digits, but Postgres ROUNDS to microseconds. So the first answer (in-memory ns) and the replay (stored µs) can differ by 1 µs: "Go-live replay changed its stored result." The go-live itself succeeded; a rerun passes. Fix: round the same way Postgres does (or compare at stored precision) and add the case to scripts/go-live-replay-test.sh (e.g. ...269092953Z vs ...269093Z must compare equal; ...269092Z vs ...269093Z must still differ).
2. On a rerun, NEOERP_SEED_A1_JOURNALS=1 seed-demo-accounts.sh stops at "HTTP 422 for POST journals/<id>/submit". The A1 journals step must be safe to rerun after a partial first run (find the journal by its reference and skip or continue it).
3. NEOERP_ACCOUNTS_STEP=dimension-step-data ends with "check: account 6700 cost_centre rule is OPTIONAL (CHART), expected REQUIRED" (exit 1), after phase3 and branch-defaults. Find whether the step never sets the 6700 rule, sets it on the wrong level, or the check expects the wrong value. Fix the seeder or the check, never a service rule.

Everything else passed there: phase3, branch-defaults, a4, allocations (exit 3, expected), budgets, hr-sensitive, hr-ess --d16.

How
- Worktree off origin/develop in NeoERP-worktrees/, branch tooling/itqan-test-seeders-2, draft PR into develop.
- Prove it on your itqan-test in local mode, run TWICE from a fresh reset: once start to end, then the whole order again on the same data (every step must be rerun-safe). Every seeder exit 0 (allocations 3 is fine). Run go-live-replay-test.sh.
- One review (Opus), fix round if FIX, merge into develop. Then write a short note in docs/inbox/erp-lead.md; the old Mac promotes to main and reseeds.

Rules (all apply)
- BackEnd repo only. No whole suite; targeted checks only. One Gradle job at a time; no background Gradle.
- Never open, print, grep, copy or chmod .env, infra/.env, .local-secrets/**, ~/.itqan-test/**, token/session/TOTP files, ~/.gradle/gradle.properties, ~/.netrc, ~/.aws, keys. Never print tokens, passwords or TOTP codes.
- Never --no-verify, never force push, git add by path. No AI attribution or Co-Authored-By in commits or PRs. No GitHub workflows.
- Never weaken a guard, step-up rule or rule test to make a seeder pass.
