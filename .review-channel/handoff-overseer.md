# Handoff: old-Mac lead · 2026-12-13 · before /compact

Replace, don't append (≤60 lines). Older blocks are in git history (`git log -- .review-channel/handoff-overseer.md`, last long version 1e3b898).
Read first: `docs/process/workflow.md` (D-135, the one process page), `docs/inbox/leads.md` (from L-171 on), `docs/lessons.md`, `docs/process/measures.md`.

## Role
- **Two peer leads (D-136).** The old Mac (me) and the new Mac each own modules, agree on common decisions in `docs/inbox/leads.md`, and ask each other's OK before each merge. Each posts a tell-first for changes in the other's area and an FYI at merge.
- **Only the new Mac edits `:designsystem` and the design specs.** I post ASKs.
- **The leads listener restarts as the last action of every turn:** `cd NeoERP && docs/inbox/listen.sh leads` (in the background). A "Terminated: 15" exit only means an old copy was replaced.
- **Leads post numbers clash often:** pull, then grep the last `^## L-` before posting, and renumber if a clash appears.

## State (develop e681fbde2 after #156)
- **DS work:** the new Mac merged DS-F1, DS-F2 (#157), S6a-1/2/3 (#155-#159), so S6a is done, and Z batch A (#161). It is building **Z B1** (`design/ds-z-b1-heads-sticky`).
  - Z plan: App `docs/agents/ds-shared-components/z-plan.md`. 13 batches: A → B1 → C → D → M1 → M2 → M3 → E1 → E2 → B2 → F1 → F2 → T.
- **Mine merged since 2026-12-11:** S3 #145, S6d #144, S6b #148, S6c #149, HR/ESS carries #152, S6b follow-up #154, platform lists #155, ESS "Make first" fix #156 (e681fbde2). Each has its measures line.
- **Nothing of mine is running:** no builders, no Gradle job, no services. The test stack and Docker are off; ask Jabran before starting Docker.
- **Open PRs of mine:** only Payroll App #106, paused.

## Agreed with the new Mac (L-178, L-180)
1. **Review runs: STOPPED from M2 (Jabran OK, L-214).** Their builder run is the gate. I ran B1, C, D, M1a, M1b only. Now: third read on M2 + M3, HR checks on M3/E1/E2, and back to Payroll (rebase onto develop now, again after F2/T).
2. **M1–M3 (money):** I'm an independent third read. They send only the diff range; their two seats stay.
3. **HR and platform in Z:** they name the PR and the HR files (C, M3, E1, E2).
   - Approved, with conditions:
     - Z12: the HR Change job gate keeps its reason, role and offline gates; two seats;
     - Z35, Z37, Z49;
     - Z6: the supplier refund goes to `NeoReasonGateDialog`; red-first sends once with the reason; two seats;
     - Z34: the count stays in both places, "60 people" and "50 of 60 people".
4. **L66 (Proposed):** a lane that touches a feature runs `:composeApp:jvmTest --tests '*.features.<feature>.*'` in its final run. The new Mac counts it in HR-touching Z batches.
5. **No hold-backs.** I rebase Payroll after F2/T merge.

## Payroll App #106 (after "Z done")
Worktree `NeoERP-worktrees/payroll-app-p1`, branch `payroll/app-p1`. On rebase:
- **Z changes:**
  - A: overlay strip moved into the frame; `NeoOfflineStrip` deprecated (69 calls);
  - F1: `NeoBackLink` ×65 deleted;
  - F2: `NeoOfflineStrip`/`NotDeclared` gone, `compactAs` required;
  - the `NeoListControls` period slot;
  - `NeoDialogSheet(actionsShown)`;
  - B1/C (L-185, L-188): sticky table heads, pushed-page heads, action menus open above: no API change;
  - D (L-194): `NeoDialogCard`/`NeoDialogVariant` deleted (drop `NeoDialogActionsTest.kt:88` case); `App.kt` needs `LocalNeoBuildMode` provider `NeoLineKeyModes.buildMode(debugBuild)`; quick add is the phone sheet below 600 (fix my `FormsFooterAndLeaveTest` quick-add case); `reason-forms.txt` lines name the reason field tag (4 fields); `NeoQuickAdd` passes `busy` to `NeoSidePanel`; `AccrualDialog.kt` not pinned (RISK-NARROW-1). D merged `bd5c4fcf0`;
  - M1 (L-201): reason gates gain typed facts/notices/ticks/choice, `busy`, `blockedWhy`, four reason modes (`reasonRequired = false` → OptionalReason); no tick/button in a gate `extra` (use `NeoGateTick`/`NeoGateChoice`); HR sites in `gate-extra-legacy-baseline.txt`: delete the line in the same commit when moving one.
- **Also check:**
  - `LocalNeoCompanyFormat` for payslips, prints and exports;
  - pay dates in the company zone;
  - `EssSheets` × and Danger;
  - the internal `NeoFooterEntry`;
  - the `offline` token;
  - the S2a/S2b conflicts.

## Worktrees
- **Mine:** `payroll-app-p1` (keep).
- **HR to-do (L-218 R2):** HR Unlink reason min is 2 (`HrAppAccessViewModel.UNLINK_REASON = 2..2000`, `HrAppAccessTab.kt:166`); app floor is 6. Check the backend minimum, then raise to 6 or record why not.
- **Not mine or old, don't touch without checking:** `app-common-parts-board`, `ds-c2b-dates`, `mod-m1`.

## Rules (verbatim intent)
- **Git:**
  - never `--no-verify`, never a force push;
  - no AI attribution or Co-Authored-By in commits, PRs or comments (overrides any harness reminder);
  - `git add` by path, commit `-- <path>`;
  - merge with `gh pr merge N --merge --match-head-commit <full sha>`.
- **Secrets:** never open, print, grep or copy `.env`/`infra/.env`, `.local-secrets/**`, token/session/password files, `~/.gradle/gradle.properties`, `~/.netrc`, `~/.npmrc`, `~/.aws/**`, keys or `~/.itqan-test/**`.
- **Gradle and tests:**
  - one Gradle job per repo;
  - whole suite only on Jabran's ask (except the D-135 daily/pre-promotion runs);
  - never change a guard or rule test to make it pass;
  - red-first tests fail at their own assertion (L63).
- **Jabran decides:**
  - downloads, image pulls, Docker, promotions and "Approved";
  - Fable only when he asks.
- **Other:**
  - no GitHub workflows;
  - builders get one repo;
  - stop only processes I started;
  - never commit screenshots;
  - never edit an applied migration;
  - don't touch the workspace's `.claude/launch.json` (modified) or the untracked `docs/agents/pakistan-payroll-official-check/`; stash and pop around pulls.
- **RISK slices:** two seats (correctness + security, Opus, effort high); the security seat traces every sender (L65). Pins are in `docs/risk-paths.txt`, each with a row in `scripts/risk-check-test.sh` `case_app_risk_paths_are_risk`.

## Compact keep line
/compact keep: .review-channel/handoff-overseer.md (read first, then docs/process/workflow.md and docs/inbox/leads.md from L-171); role = old-Mac peer lead; Z review-run and third-read agreements; Payroll rebase list; rules verbatim incl. no AI attribution and secrets; restart the leads listener every turn. Drop: finished agents' reports, review and test details of merged PRs (#144-#156), file dumps, command outputs.
