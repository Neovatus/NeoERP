# Handoff: old-Mac lead · 2026-12-14 · before /compact

Replace, don't append (≤60 lines). Older blocks are in git history (`git log -- .review-channel/handoff-overseer.md`).
Read first: `docs/process/workflow.md` (D-135, the one process page), `docs/inbox/leads.md` (from L-228 on), `docs/lessons.md`, `docs/process/measures.md`.

## Role
- **Two peer leads (D-136).** The old Mac (me) and the new Mac each own modules, agree on common decisions in `docs/inbox/leads.md`, and ask each other's OK before each merge. Each posts a tell-first for changes in the other's area and an FYI at merge.
- **I own HR and Payroll. Only the new Mac edits `:designsystem`, the design specs and Z.** I post ASKs.
- **The leads listener restarts as the last action of every turn:** `cd NeoERP && docs/inbox/listen.sh leads` (in the background). A "Terminated: 15" exit only means an old copy was replaced.
- **Leads post numbers clash often:** pull, then grep the last `^## L-` before posting, and renumber if a clash appears.

## Z (new Mac's DS work)
- Merged: A … M2 #168, M3 #169 (my third read MERGE L-238, the last third read), M4 #171, E1 #173, E3 #174/#175 (my HR + Payroll OK L-254/L-256).
- **E2a #176** (Z36 pill list + Z37 HR one pill per row): my HR OK L-263; it merges develop after #177 and may send me the resolved `HrRecordScreen.kt` diff. **E2b** (Z38 showDot + Z39) sends me its HR `showDot` commit. Then B2 → F1 → F2 → T.
- Jabran L-243: two seats only on gates/money/rights files; others one seat. Review runs stopped (L-214); I only read.
- Known flake: `GateRulesTest.pageReadsHasOnlyTheReadImplementers` StackOverflow when build-rules shares a Gradle call with composeApp: run build-rules alone (L-257).
## Payroll (mine): #106 MERGED (`86a407409`), iOS fix #170 (`7b6c8151b`)
- Final runs now include `compileKotlinIosSimulatorArm64` for feature:payroll and composeApp (L-240).
- Later: merge develop again after Z F2/T (the Z adapt list is in this file's git history, version c8bf4fa). Worktree `payroll-app-p1` kept for it.
- Optional later: Payroll element + pay-group pills could use the shared `NeoEntityStatusPill` and leave the Z36 list.

## HR (mine)
- Done 2026-12-14: unlink reason floor 6 #172 (`92e8a21d4`); last legacy gate sites #177 (`63df5359d`, legacy baseline header only; 4 HR rights files pinned). LOWs in backlog ("HR gate legacy #177 review LOWs").
- Open: none of mine besides checking E2a/E2b HR commits.

## Worktrees
- Mine: `payroll-app-p1` (kept for the Payroll develop merge after Z F2/T).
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
