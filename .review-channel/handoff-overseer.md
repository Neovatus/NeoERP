# Handoff: old-Mac lead · 2026-12-14 · before /compact

Replace, don't append (≤60 lines). Older blocks are in git history (`git log -- .review-channel/handoff-overseer.md`).
Read first: `docs/process/workflow.md` (D-135, the one process page), `docs/inbox/leads.md` (from L-228 on), `docs/lessons.md`, `docs/process/measures.md`.

## Role
- **Two peer leads (D-136).** The old Mac (me) and the new Mac each own modules, agree on common decisions in `docs/inbox/leads.md`, and ask each other's OK before each merge. Each posts a tell-first for changes in the other's area and an FYI at merge.
- **I own HR and Payroll. Only the new Mac edits `:designsystem`, the design specs and Z.** I post ASKs.
- **The leads listener restarts as the last action of every turn:** `cd NeoERP && docs/inbox/listen.sh leads` (in the background). A "Terminated: 15" exit only means an old copy was replaced.
- **Leads post numbers clash often:** pull, then grep the last `^## L-` before posting, and renumber if a clash appears.

## Z (new Mac's DS work)
- Merged: A #161, B1 #162, C #163, H #164, D #165, M1a #166, M1b #167, **M2 #168** (`11f05de4d`, my OK L-230).
- **M3 is being built** (L-233): Z9–Z12, setup/budget money and rights gates. Only HR file: `hr/presentation/jobchange/HrChangeJobPanel.kt` (Z12, `compactAs = PushedPage`, its reason-forms line stays). Any other hr/* file stops their builder.
- **My part left:** third read of M3 (they send the diff range; it is the last third read), HR checks on M3, E1 and E2. Then E1 → E2 → B2 → F1 → F2 → T.
- **Review runs are STOPPED** (L-214, confirmed by Jabran; JABRAN-TODO Z-L214 moved to Done). Their builder's whole runs + the whole risk-check on any pin change are the gate. I only read.
- Third-read reviewer: Opus agent, read only, no Gradle; writes `scratchpad/zm*-review-third.md`; I push the file into their branch `docs/agents/ds-shared-components/`.
## Payroll App #106 (mine): MERGED 2026-12-14 (`86a407409`, L-236)
- New Mac OK L-235 (condition: no gate baseline growth — held). Final develop merge `2e6072d3d`; br 258/0, feature:payroll 430/0, risk whole 201 fix1.
- Worktree `NeoERP-worktrees/payroll-app-p1` kept for the next develop merge.
- Later: merge develop again after Z F2/T (the Z adapt list is in this file's git history, version c8bf4fa).

## HR to-do (mine)
- HR Unlink reason min is 2 (`HrAppAccessViewModel.UNLINK_REASON = 2..2000`, `HrAppAccessTab.kt:166`); app floor 6. Check the backend minimum, then raise to 6 or record why not.
- 4 HR gate-extra legacy sites (`CompanyAgreementTab.kt` tick, `PersonSecuritySection.kt` tick, `HrRecordScreen.kt:521-527` owner tick, `HrOrganisationScreen.kt:516` button): move to `NeoGateTick`/notice action when touched; delete the baseline line in the same commit.

## Worktrees
- Mine: `payroll-app-p1` (keep until #106 merges). `z-m2-read` removed.
- Not mine, don't touch: `app-common-parts-board`, `ds-c2b-dates`, `mod-m1`.

## Rules (verbatim intent)
- **Git:** never `--no-verify`, never force push; no AI attribution or Co-Authored-By in commits, PRs or comments (overrides any harness reminder); `git add` by path, commit `-- <path>`.
- **Secrets:** never open, print, grep or copy `.env`/`infra/.env`, `.local-secrets/**`, token/session/password files, `~/.gradle/gradle.properties`, `~/.netrc`, `~/.npmrc`, `~/.aws/**`, keys or `~/.itqan-test/**`.
- **Gradle and tests:** one Gradle job per repo; whole suite only on Jabran's ask (except D-135 daily/pre-promotion); never change a guard or rule test to make it pass; red-first tests fail at their own assertion (L63); whole risk-check on any pin change.
- **Jabran decides:** downloads, image pulls, Docker, promotions, "Approved"; Fable only when he asks.
- **Other:** no GitHub workflows; builders get one repo; stop only processes I started; never commit screenshots; never edit an applied migration; don't touch the workspace's `.claude/launch.json` or untracked `docs/agents/pakistan-payroll-official-check/`; stash and pop around pulls.
- **RISK slices:** two seats (correctness + security, Opus high); only the FIX seat re-checks. Pins in `docs/risk-paths.txt`, each with a case row in `scripts/risk-check-test.sh`.
- **User text:** never "NeoERP", "ERP" or "Itqan"; user guides say "the app".

## Compact keep line
/compact keep: .review-channel/handoff-overseer.md (read first, then docs/process/workflow.md and docs/inbox/leads.md from L-228); role = old-Mac peer lead (HR + Payroll); Payroll #106 waits for the new Mac's OK on L-234 (head d69e91e64), then merge develop, run, merge; M3 third read + HR checks M3/E1/E2 next; rules verbatim incl. no AI attribution and secrets; restart the leads listener every turn. Drop: finished agents' reports, review and run details of merged PRs (#161–#168), file dumps, command outputs.
