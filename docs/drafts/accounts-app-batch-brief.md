# Brief: Accounts App batch, the last App flow before the Accounts close · branch `accounts/app-batch` → `main` · NeoERP-App only

Read first: workspace `../docs/PRINCIPLES.md`, `DESIGN.md`, `docs/design/ux-principles.md`, `docs/design/specs/page-anatomy.md`, the module specs under `docs/design/specs/accounts-*.md`, and **`docs/agents/accounts-app-batch/needs.md`** (step 0 below). This brief is a frame. Discovery, the plan and the build are yours, end to end.

**Where:** Jabran's checkout `NeoERP-App`, branch `accounts/app-batch`, cut from `main` after the UI sweep (#104) merged. Draft PR into `main`. Merge: the module lead's rules (targeted tests, review fixed, a11y baseline check).

**Why:** the backend side of the Accounts close is merged: step-up #67, CNIC #69/#70, list sort #71, Nordic collation #72, small reads #62, J4 #59. The App must now use those contracts, and the App leftovers from today's flows close here (D-132: lazy-lines part 2 folds into this batch).

## Step 0 (flow lead, before the plan): collect the needs into this repo
Builders see only this repo. The flow lead copies every App need from the BE `app-followups.md` files into `docs/agents/accounts-app-batch/needs.md`, with the contract paths and fields:
- `NeoERP-BackEnd/docs/agents/accounts-be-step-up/app-followups.md` (S1–S13: 401 `STEP_UP_REQUIRED`, `acr`/`max_age`, T3 challenge + summary + idempotency keys, S13 "an older sign-in spends the challenge");
- `accounts-be-cnic-seal/app-followups.md` and `accounts-be-cnic-drop/` (CNIC field on PK customers/suppliers, the mask, the reveal `GET …/cnic?reveal=true` at T1, 404 `CNIC_NOT_SET`, the duplicate 409);
- `accounts-be-list-sort/app-followups.md` and `accounts-be-nordic-collation/app-followups.md` (`sort=field[,asc|desc]` per list, the allow-lists, 400 `SORT_NOT_ALLOWED`, the language rule);
- `accounts-be-small-reads/` and `accounts-be-close/` (J4 A1–A8, small reads S1–S8, payments/receipts remainder before approval), and `accounts-be-request-lines/` (the 414 leftovers);
- the workspace backlog rows marked "App batch" (`../docs/backlog.md`).
The lead cites each source line. Anything unclear goes to the module lead, not to a guess.

## Scope, in batches (one builder turn per batch, smaller turns from the start)
| Batch | What |
|---|---|
| **B1 step-up** | The App answers 401 `STEP_UP_REQUIRED`: re-sign-in at the asked `acr`/`max_age`, then retry once with the same idempotency key. T3: show the server's summary (amount, currency, payee, masked account), confirm, then retry with the challenge. Refused or changed facts show the server's text. One shared component, used by every critical action screen. S1–S13. |
| **B2 CNIC** | The CNIC field on PK customers and suppliers (create, edit, clear); masked display everywhere; Reveal (T1, UPDATE right only, audited server-side, never cached or logged); the duplicate 409 names the other party. |
| **B3 list sort** | Sortable column heads on the 9 money lists (A1–A7) with the server allow-lists; the sort stays in the URL/state and survives Back. The status multi-select keeps every server status (D-133). |
| **B4 lazy lines part 2 (must-fix)** | Allocations (editor targets, key values, key versions) with `Long` client keys; OB and SIE mapping tables; `NeoDataTable(lazy)`; the budget grid; shell-page and dialog hosts. Same rules as flow 1: draw only the lines on screen, per-line memo, totals as full passes over kept facts (<1 ms rule). |
| **B5 J4 + small reads + 414 + paging** | J4 A1–A8; small reads S1–S8; the 414 leftovers (the App's guard and split size); Dimensions tab paging; the payments/receipts remainder before approval; Payments "With credit left" + "for me" sends `tab=POSTED&forMe=true`, which the server refuses (sweep #104 review L3). |
| **B6 leftovers** (backlog rows marked App batch) | The save-generation guard (L-3); the undo reveal as a view-model one-shot (L-7); the save run number gap (N-4); invoice Save draft enabled on a fresh open; refused line numbers visible; the shared table-row card test tag (removes the sweep's and platform's `tag button@page` lines); allocations bulk-run dialog ticks; the stand-ins App search; the −2 px lift after Back. |
| **Timing re-check** | Typing at 1 000 lines on a Release build or a real device; profile only if 1 000 lines add > 0.3 s. |

## Flow (D-132)
- One plan (≤ 45 min) for all batches. No G2 unless the plan has an open question; B1 (step-up) and B2 (CNIC) are security, so their open questions go to Fable.
- Builders: Opus for B1, B2 and B4 (security, money, a hard UI core); Sonnet for B3, B5 and B6 where fully decided.
- **One reviewer** (Opus 5.5 high) over the whole batch, covering money, rights and security; **one fix round** (L49). New LOWs from the re-check go to backlog rows.
- Time limits: plan 45 min; each batch ≤ 90 min; review 60 min. Tell the module lead at 50 % over.
- **A stack slot** at the end: step-up T1/T2/T3 and the CNIC reveal end to end on the simulator, plus one sorted list. The module lead gives the slot.

## How
- **Targeted tests only (L48),** with the reach rule: the touched classes, every class using a changed component, harness or fixture, and the size/a11y tests of the touched screens. Red → green per item. The JVM compile, Android compile and iOS link once at the end. No whole suite.
- **The busy check (L48):** `pgrep -f 'GradleWrapperMain|gradle-wrapper.jar|xcodebuild'`; free only after 3 empty checks, 10 s apart. Kill only your own job. Hand-backs list every Gradle run with its time and reason.
- i18n en/nb/sv/da for every new string; a11y (44 pt, labels, focus order, spoken states).
- Docs: user-guide pages for step-up, CNIC, sort and any moved button; developer pages for new shared components.
- If a builder's context passes ~50 %, commit, write where it stopped in done.md and hand back.

## Never
- `--no-verify`, force push, AI attribution (no Co-Authored-By, no "Generated with"), GitHub workflows. Builders don't push, merge or rebase. Commit by path.
- Never change a guard or rule test to make it pass; never commit screenshots; never log or cache a revealed CNIC or a token.
- No worktrees, no helper agents.
- Never open, print, grep the content of or copy `.env` files (incl. tracked `infra/.env`), `.local-secrets/**`, token/session files, `~/.gradle/gradle.properties` and other user-level `gradle.properties`, `~/.netrc`, `~/.npmrc`, `~/.aws/**`, or keys. Read one key only when needed (`grep -c '^key=' file`).
