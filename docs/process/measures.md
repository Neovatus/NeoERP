# Measures: one line per merged flow

From 2026-12-09 (D-135; the workflow page §5). The lead writes one row per merged flow in the merge step, on both Macs. No line, no merge. Fixed columns; "n/l" is not allowed. The old trial file `.review-channel/v2-trial-measures.md` is closed as history.

| Field | Where it comes from |
|---|---|
| date · flow · PR · Mac · R or N | lead |
| size: files, lines added / removed | `git diff --shortstat <base>...<head>` |
| wall h, brief commit → merge (waiting h: Jabran, machine slot) | git times; the lead notes waits |
| agents | lead |
| tokens M, total (Fable M apart) | each agent's usage line at hand-back |
| review round 1: HIGH / MEDIUM / LOW confirmed | review files |
| fix rounds (findings caused by a fix) | review and re-check files |
| real test: HIGH / MEDIUM found after review | tester file |
| first pass: round-1 verdict ACCEPT y/n; merge check green at first try y/n | review file; merge run |
| Jabran asks; brief gaps | lead; "Brief: unclear or missing" lines |

Filled at the weekly review, per origin flow, from `docs/process/escaped-defects.md`: defects found after merge; reds caused on `develop`.

| date | flow | PR | Mac | R/N | size | wall h (waiting) | agents | tokens M (Fable) | round 1 H/M/L | fix rounds (fix-caused) | real test H/M | first pass | Jabran asks, brief gaps |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| *example* 2026-12-10 | payroll S18 approval limits | BE#NN | old | R | 41 files +2 100/−300 | 3.2 h (0.4) | 5 | 1.9 M (Fable 0) | 0/2/5 | 1 (0) | 0/1 | review n, merge y | 0 asks, 2 gaps |
| 2026-12-09 | payroll DS handover (NeoVarianceTable, NeoApprovalCard, split note Keep) | App#118 | old | N | 11 files +988/−11 | 0.6 h (0) | 3 | 0.25 M (Fable 0) | 0/1/3 | 1 (0) | 0/0 | review n, merge y | 0 asks, 1 gap (allow-list test missed in the extraction brief) |
| 2026-12-09 | DS shared components: plan r1–r3 + B1 token source (T-1..T-63, icon group, DESIGN.md generator) | App#117 | new | N | 19 files +1 601/−157 | 1.5 h (0.1 Jabran plan approval) | 3 (planner, builder, reviewer) + 1 plan review by old Mac | 1.29 M (Fable 0) | 0/1/7 | 1 (0) | 0/0 (no stack test: tokens only) | review n, merge y | 1 ask (Q8 split button), 2 gaps (T-35 dark elevation had no portable value; generator group list missed highContrast/menu/panel/boxShadow) |
| 2026-12-09 | DS shared components B2: Kotlin token mirror (68 new fields, 2 glyphs) + NeoTokensFileDriftTest (pending 21, owners) | App#119 | new | N | 10 files +920/−0 | 0.4 h (0) | 2 (builder, reviewer) | 0.41 M (Fable 0) | 0/0/6 | 0 (0) | 0/0 (no stack test: tokens only, no look change) | review y, merge y | 0 asks, 2 gaps (no owner named for recordBar.padY vs paddingV and boxShadow web-only; worktree has no Android SDK path; brief "never gradlew --stop" vs gradle-job.sh) |
| 2026-12-09 | payroll P1 S18 approval limits (bands by run cost, 1–3 steps, propose/confirm) + gate pins; merges whole Payroll P1 BE | BE#68 | old | R | 44 files +2 942/−59 (S18 range) | 3.5 h (0) | 5 (builder, 2 reviewers, tester, handover reader not counted) | 1.08 M (Fable 0) | 0/3/10 | 2 (0) | 0/0 (30 PASS, 1 BLOCKED own-pay: no seed pay row) | review n, merge y | 0 asks, 2 gaps (decline/withdraw tier and expectedStep left open in brief; lead decided from Accounts) |
| 2026-12-09 | DS shared components B3: type fold (14/13/12, overline-xs 11 @ 0.08 em), drift cap exact | App#120 | new | R (gate test + a11y growth) | ~30 files (tokens, DESIGN.md, 4 screenshot sets, 8 baselines) | 2.3 h (0.2 lead rulings) | 3 (builder, 2 review seats) | 1.1 M (Fable 0) | 0/0/5 | 0 (0) | 0/0 (no stack test: type tokens; a11y compare 34 classes 252/0) | review y, merge y | 0 asks, 3 gaps (brief stop-on-RISK vs red step in gate test; who commits a11y growth; other half-pixel sizes had no owner → Z) |
| 2026-12-09 | DS shared components C1a: focus and control edges (one 2 px inside stroke per control colour, border/control rests, device high contrast; spacing/0 mirrored) | App#122 | new | N | ~30 files | 1.3 h (0.1) | 2 (builder, reviewer) | 0.85 M (Fable 0) | 0/3/4 | 1 (0) | 0/0 (no stack test: shared controls, size baselines unchanged) | review n, merge y | 1 ask (selected radio/role card focus, SL-4 gap), 3 gaps (FC-1 any-focus for text entry unstated; role card and date cursor not named; NeoSelect fix sits in a risk path) |
| 2026-12-09 | BE-F1 person's formats (user-service /me formats, V66) | BE#92 | old | R | 26 files +1 111/−9 | 1.6 h (0) | 4 (builder, 2 reviewers, tester) | 0.79 M (Fable 0) | 0/0/5 | 1 (0) | 0/0 (17 PASS) | review y, merge y | 0 asks, 0 gaps |
| 2026-12-09 | DS shared components C1b: focus on rows, menus and nav (FC-3 inset on the highlight shape; framed table and panel rows inside the hairline; bell tint) | App#123 | new | N | ~30 files | 1.6 h (0) | 2 (builder, reviewer) | 0.8 M (Fable 0) | 0/2/4 | 1 (0) | 0/0 (no stack test: shared rows, size baselines unchanged, 455 composeApp tests incl. every SizeTest) | review n, merge y | 0 asks, 2 gaps (parent frames over rows not named as "own border"; shell no-stroke controls as nav items unstated) |
| 2026-12-09 | DS shared components C1a-f: selected gets its own sign, focus stays the 2 px edge (D-138); radio 1.5 → 2 px, cards fill + action edge + dot | App#126 | new | N | ~25 files incl. specs and hub | 2.5 h (0.5 Gradle wait) | 2 (builder, reviewer) + old-Mac view | 0.75 M (Fable 0) | 0/1/2 | 1 (0) | 0/0 (no stack test; 514 + 96 + 395 tests, no baseline moved) | review n, merge y | 1 ask (Jabran D-138), 2 gaps (radio rest width vs Material 2 dp; "role-card spec" and "rig" ambiguous) |
| 2026-12-09 | DS shared components C2a: numbers and money (CLDR 49 grouping; DK/IS point grouping; one typed writer NeoMoney.formatTyped; allocation parser onto parseTyped) | App#125 | new | R (money parse) | ~80 files | 6.5 h (1.5 Gradle queue) | 5 (builder, 2 seats, Fable judge, merge runner) | 1.6 M (Fable 0.13) | 0/3/8 | 1 (0) | 0/0 (no stack test: App-only parse, parity property 35k texts × 9 countries + round trip) | review n, merge y | 1 ask (Fable D-139 #1; Jabran OK on 3 follow-ups), 3 gaps (brief missed writer round trip; FN-F3a scope; core/format test line) |
