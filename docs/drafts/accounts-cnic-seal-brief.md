# Brief: Accounts seals the CNIC (D-130 E5) · branch `accounts/be-cnic-seal` → `main` · BackEnd only

Read first: workspace `../docs/PRINCIPLES.md`, `../docs/templates/brief.md`, `../docs/templates/done.md`. The plan is already written: `docs/agents/accounts-be-cnic-seal/plan.md` (moved from workspace `docs/drafts/accounts-cnic-seal-plan.md`). Verify its file:line claims against today's code (it predates step-up #67), then build it end to end.

**Where:** Jabran's checkout `NeoERP-BackEnd`, branch `accounts/be-cnic-seal`, cut from `main` after step-up #67 merged. Draft PR into `main`. Merge: the module lead's rules (targeted tests, money-invariants, `scripts/risk-check-test.sh` green, review fixed).

**Migrations:** accounts **V95** (sealed columns + start-up seal job) and **V96** (drop the plaintext, refused with `ACCOUNTS_CNIC_PLAINTEXT_REMAINS` while any remains). Two merges (plan Q6): V95 first; V96 only after the module lead runs the count query on every stack. A migration freezes once applied; any other migration needs the module lead first.

**Why:** D-130 (Jabran approved the encryption inventory): CNIC is stored in plaintext on customers (`V26:51`) and suppliers (`V31:49`), with copies on documents and the payment snapshot (`V31:291`). Seal it with `shared/field-cipher` (AAD bound to company/table/column/row), as bank routes and the HR national id are. Masked reads; reveal for correction only.

## Flow (D-132)
- **G2 (Fable 5.2 high), one pass, the plan's §8 questions only,** with the module lead's leans: Q1 (b), Q2 (a) side table, Q3 (a), Q4 T1, Q5 (b) HR codes, Q6 (a) two merges, Q7 (a) last 4 + a go-live PK data-protection check, Q8 no blind index, Q9 (a) UPDATE only, Q10 the accounts GET pattern. G2 also rules whether the backlog row "PK sales tax: CNIC on invoices to unregistered buyers is not checked" joins this flow or comes right after.
- Then the engineer (Opus, money and rights). Red first. **Scope complete in this plan:** no re-plan unless a HIGH demands it.
- **One reviewer** (Opus 5.5 high) covering money, rights and the cipher. **One fixer round** (L49); new LOWs from the re-check go to backlog rows.

## Also in scope (backlog rows, owner Accounts BE, "when: this flow")
1. Step-up A7–A10: a retry still runs `stepUpRights` unless `Neo-Step-Up` names a live, own, matching challenge.
2. Step-up A62: the suspense-override rule tests `containsKey`, as the controller does.
3. `ProbeFiles.outbound`: widen it to the outbound ports, or drop the claim from D-46 and `rights-first.md`.
4. Evidence: copy each final run's JUnit XML to `build/<flow>/<run>/` before any later Gradle test task.

## Definition of Done
- A red-first test per plan §7 item and per backlog row above.
- The reveal is audited, needs UPDATE + T1, and leaves no full CNIC in any log, error, audit row or API answer outside the reveal.
- Fiscal send (FBR `buyerNTNCNIC`) still gets the full value server-side.
- `DatabaseGuardCatalogueTest` (L46); money-invariants; risk-check-test fully green (re-pin in the same commit).
- **Targeted tests only (L48):** touched classes, every test faking a changed bean, the examples package. No module run.
- A short stack test: create, mask, reveal (T1), seal job on start, fiscal payload.
- `docs/api/accounts*` and `docs/security/` updated; App needs (masking, reveal flow) in `app-followups.md`.

## Machine
The App UI sweep runs in parallel in the App checkout. Before every Gradle run or the stack start: `pgrep -f 'GradleWrapperMain|xcodebuild'`; wait if the App is running one. Planning and code writing don't wait. Hand-backs list every Gradle run with its time and reason.

## Hand-back
`docs/agents/accounts-be-cnic-seal/{plan,g2,decisions,done,state,review,fix,app-followups}.md`; a measures line in workspace `.review-channel/v2-trial-measures.md`; end with "Brief: unclear or missing — …".

## Never
- `--no-verify`, force push, AI attribution (no Co-Authored-By, no "Generated with"), GitHub workflows. Builders don't push, merge or rebase. Never edit an applied migration. Never `git add -A` or `git add .` here.
- Never touch `hr/*` or `payroll/*` branches (the old Mac's).
- No worktrees, no helper agents. No `git stash` or file checkout for red runs.
- Never open, print, grep the content of or copy `.env` files (incl. tracked `infra/.env`), `.local-secrets/**`, token/session files, `~/.gradle/gradle.properties` and other user-level `gradle.properties`, `~/.netrc`, `~/.npmrc`, `~/.aws/**`, or keys. Read one key only when needed (`grep -c '^key=' file`).
