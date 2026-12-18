# Lead decisions — new-Mac lead (rule: claims.md "New-Mac lead rules", Jabran 2026-11-21)

One entry per open decision where the lead has a recommendation. Fable 5.2 (high effort, fresh, given the entry and
its sources only) writes the verdict. APPROVE → the lead acts. REJECT or OPEN → Jabran. Critical → Jabran directly.

Entry format:

```
## D-<n> <short title> — <date>
Question:
Options:
Pick:
Why:
Sources: <files:lines>
Fable 5.2 (high): APPROVE | REJECT | OPEN — <reason>
Status: acted <sha> | to Jabran | Jabran: <answer>
```


## D-1 UX-1: keyboard vs screen-standard §8 — 2026-11-21
Question: §8 says the keyboard "needs nothing more"; §25 (from G32, SE 1, SE 3) says the footer gives way and the focused field scrolls into view when the keyboard is up.
Options: (a) §25 wins, §8 points to §25; (b) keep §8, drop the give-way rule.
Pick: (a), plus a code row (fix list) so scroll insets include the keyboard.
Why: QA shows fields hidden under the keyboard and footer on iOS (G32, SE 1, SE 3); §8's statement is disproved on a real device. Docs follow evidence; the code gap becomes a tracked row instead of a silent mismatch.
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): APPROVE — §8's sentence (screen-standard.md:244) is disproved on builds that already had the G32 fix (10ef469d; QA G32 "partly fixed", SE 1, SE 3), so §8 points to §25. Word the code row as the outcome (the focused field is in view when the keyboard opens, in every editor), not "insets include the keyboard": the root is already padded by safeDrawing (NeoSafeArea.kt:40, MainViewController.kt:19-22), so the cause is still to be found.
Status: approved (Fable); goes into the UX-1 fix round with Fable's conditions.

## D-2 UX-1: needed-line and totals in the footer — 2026-11-21
Question: §25 moves the needed-line and totals out of the pinned footer; §8 keeps the needed-line `above` the footer and the journal balance pinned.
Options: (a) move them always; (b) move them only on short heights (when the room rule fails); (c) never.
Pick: (b). A tap on the disabled primary scrolls to the needed-line.
Why: On tall screens the pinned balance is the live feedback while typing lines (losing it costs every user); on short heights the pinned parts are what hid the fields. Scoping to the failing case keeps both.
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): APPROVE — (b) is the smallest change to the 2026-11-13 footer rule (screen-standard.md:231-236) that still gives the one-row footer the brief asks for, and the code already drops these lines while the keyboard is up (NeoStickyFooter.kt:104-111). Conditions: "short" is the D-7 trigger (it also fires on phones in portrait: 64 + about 240 pt journal footer), the scroll-to-line on the disabled primary works by keyboard and screen reader (ux §20), and the change is written as a dated amendment and named to Jabran, since the rule is his.
Status: approved (Fable); goes into the UX-1 fix round as a dated amendment to a Jabran rule, named to Jabran. **Jabran 2026-11-21: confirmed.** The "for his confirmation" marker is removed in the UX-1 round-3 wording fixes.

## D-3 UX-1: wizard footer second row — 2026-11-21
Question: building-blocks:126 lets a wizard footer put the primary on a second row; §25 requires a one-row footer.
Options: (a) one row, Cancel folds under ⋯/More; (b) allow two rows for wizards.
Pick: (a), and building-blocks:126 is amended.
Why: building-blocks already contradicts screen-standard §8 ("never stacked full-width buttons"); a second row is exactly the height lost at 375–402 pt (SIZE, SE 3).
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): APPROVE — one row is what the brief sets and what §8 already says twice (screen-standard.md:179, :237); building-blocks.md:126 is the outlier and is amended. Keep its rule that the primary's label is never what gives way: the order becomes further actions under ⋯, Back as its arrow, then Cancel under ⋯.
Status: approved (Fable); goes into the UX-1 fix round with Fable's conditions.

## D-4 UX-1: which text may end in "…" — 2026-11-21
Question: building-blocks lets table headings (:118), the last breadcrumb (:110), card-line labels (:115) and any cell after two lines (:117) end in "…"; §25 lists what may and may not be cut, and review finding 4 shows a cut account name losing the distinguishing word ("…høy sats").
Options: (a) one list in §25, other rules aligned to it: never cut amounts, codes and numbers (e.g. "JV-…"), account names (wrap, or always with the account number), dialog/button labels, date-format placeholders; may cut: free-text names and descriptions in lists, the last breadcrumb, card-line labels, search placeholders while a visible label exists; a table switches to tight grid/cards before a heading would be cut; (b) leave each component's own rule.
Pick: (a).
Why: One list removes the contradictions; the evidence (Trial balance, SE 7 search placeholders, LT) shows where cutting lost meaning; the existing tight-grid → cards trigger already gives tables a way out without cutting headings.
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): APPROVE — one list in §25 with building-blocks.md:110-118 aligned to it is right, and the tight grid → cards exit already exists (:118). Two conditions: the list keeps dates, status words and toast text as never cut (G37 step 7, LT toast; ux-principles.md:275), and "or always with the account number" covers pickers and lists only, while reports wrap account names in full; otherwise the Trial balance cut (SIZES.md, 1032: "sats" lost) stays allowed.
Status: approved (Fable); goes into the UX-1 fix round with Fable's conditions.

## D-5 UX-1: §16 main action reachable — 2026-11-21
Question: §16 keeps the main action reachable while scrolling; §25 lets the footer give way while the keyboard is up on a short screen.
Options: (a) narrow exception in §16: only while the keyboard is up on a short height; Done/Return brings the footer back; (b) no exception.
Pick: (a).
Why: Without the exception the two rules cannot both hold at 375–402 pt with the keyboard up; the exception is bounded and the action is one key away.
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): APPROVE — at 667×375 with the keyboard up about 160 pt is left (SE 3: 145 pt head + 14 pt strip); the top bar (64) and a one-row footer (76) leave less than one 44 pt field, so §16 and the focused-field rule cannot both hold and (b) cannot be built. §16 is Jabran's (ux-principles.md:120, :151): write it as a dated amendment and name it to him; the trigger is the one from D-7.
Status: approved (Fable); goes into the UX-1 fix round as a dated amendment to a Jabran rule, named to Jabran. **Jabran 2026-11-21: confirmed.** The "for his confirmation" marker is removed in the UX-1 round-3 wording fixes.

## D-6 UX-1: button labels wrap — 2026-11-21
Question: screen-standard §4 says button labels never wrap; §25 lets buttons wrap their label to two lines at Larger Text.
Options: (a) §4 holds at default sizes; two-line wrap only at accessibility sizes; a footer button that would wrap moves into More first; at the largest sizes dialog actions may stack (as iOS alerts do); (b) §25 everywhere; (c) never wrap, truncate.
Pick: (a).
Why: Keeps today's look at normal sizes, follows G37/LT evidence (cut dialog buttons) at accessibility sizes, and matches the platform's own alert behaviour.
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): APPROVE — keeps screen-standard.md:85 at default sizes and fixes the cut dialog button (G37 step 4). Make the triggers explicit: the primary never moves into More (secondary actions fold first, then the primary wraps), and dialog actions stack whenever they do not fit on one row; also correct §25's "about three times" (ux-principles.md:272), since the app caps text at 2× (NeoPlatformFontScale.kt:17, ux §20 at :172).
Status: approved (Fable); goes into the UX-1 fix round with Fable's conditions.

## D-7 UX-1: room left for the form — 2026-11-21
Question: The builder wrote "at least half the visible height is left to the form"; two QA findings (SE 1 ≈ 61 %, G37 step 3 ≈ 53 % left) would pass it.
Options: (a) at least half; (b) pinned parts (top bar, pinned head, footer) take at most a third of the visible height, keyboard counted, measured on height not width; (c) a fixed pt figure.
Pick: (b), and the same figure is the trigger for the short-height rules (review finding 1).
Why: A rule both failing screens pass is no rule; one third is reachable (375 pt: top bar ~64 + one-row footer ~64 leaves ~66 %); measuring height fixes that 667×375 and 874×402 get tablet layouts by width.
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): REJECT — measuring height with the keyboard counted is right, but "at most a third" cannot be met at the sizes it is written for: top bar 64/60 (NeoSmartTopBar.kt:113-116) plus a one-row footer of 76 (44 touch floor + 2×16, NeoStickyFooter.kt:100) is 140 of 375 (37 %) and 136 of 402 (34 %), the entry's own 64 + 64 is 34 %, and with the keyboard up the top bar alone, which §17 keeps pinned (ux-principles.md:157), is over a third. Change: one third is the trigger only, and the rule is what may stay pinned once it fires: the top bar and a one-row footer with the keyboard down, the top bar only with it up (SE 1 and G37 step 3 both trigger it).
Status: to Jabran (Fable REJECT). Lead agrees with Fable's change: one third is the trigger for the short-height rules, not a floor; once it fires, only the top bar and a one-row footer stay pinned with the keyboard down, the top bar only with it up. Builder writes this version marked pending Jabran. **Jabran 2026-11-21: agreed (Fable's version), because on small screens the content would otherwise not be visible.** The "(pending Jabran)" marker is removed when the UX-1 review files are committed.

## D-8 UX-1: rig review sizes — 2026-11-21
Question: The rig row becomes the QA sizes 375×667, 667×375, 874×402, 744, 1032, 1376, 1440, dropping 1280, 1024, 768, 390.
Options: (a) accept; (b) keep 1280 too.
Pick: (a).
Why: Jabran named these sizes (2026-11-21); 1032 shows the rail band and 1376 the full sidebar; the 20 dp screenshot sweep covers 1280 exactly.
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): APPROVE — the six QA sizes are Jabran's (WORKFLOW.md:313-315) plus 1440 from the brief, the replaced list was the lead's own (screen-standard.md:325), 1032 is the rail and 1376 the full sidebar (NeoBreakpointTokens.kt:20-26), and the 20 dp sweep lands on 1280 (screen-standard.md:352). Dropping 1024 loses nothing: the drawer layout is still reviewed at 744.
Status: approved (Fable); goes into the UX-1 fix round with Fable's conditions.

## D-9 UX-1: icons at Larger Text — 2026-11-21
Question: Sialkot Larger Text: icons did not scale with text. Builder kept the 44 pt touch floor and fixed icons.
Options: (a) icons beside text scale with the text up to a cap (1.5×); standalone icon buttons keep size with the 44 pt floor; (b) all icons fixed; (c) all icons scale.
Pick: (a).
Why: Platform look (apple-platform-look.md, SF Symbols follow Dynamic Type) argues for scaling icons that belong to a text line; a cap keeps rows from blowing up; standalone buttons already meet the touch floor.
Sources: App `phase/4-b2-ux1` at 77982304: `docs/design/ux-principles.md` §16, §20, §25 (lines 260-285); `docs/design/screen-standard.md` §4 (:85), §8 (:236, :244), back link (:185), §9 (:325-334); `docs/design/specs/building-blocks.md` (:110, :115, :117, :118, :126); QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/` (SIZES.md, SIZES-iphone-se.md, larger-text.md, G37-larger-text.md, G05-G17-G26-G31-G32-G33-input.md); code `composeApp/.../NeoBreakpointTokens`, `NeoInputKind.kt`.
Fable 5.2 (high): APPROVE — (a) is sound: icons in a text line grow with it up to 1.5× (16 → 24) while text itself caps at 2× (NeoPlatformFontScale.kt:17), and bar icons stay fixed. Correct the reason: apple-platform-look.md says nothing about SF Symbols and its sections 2–7 are not adopted (:3-8), so ground it in ux §20; and state that most icons QA named (bell, search, ⋯, ×; larger-text.md "Page") are standalone and stay as they are by decision.
Status: approved (Fable); goes into the UX-1 fix round with Fable's conditions.

## D-10 UX-1: a primary button that does not fit at the default size — 2026-11-21
Question: After D-6, screen-standard §4 forbids a wrapped button label at the default sizes, and ux §25 forbids cutting the primary or moving it into More. When the primary alone does not fit (QA SE 8: "Submit for appro…" at the default size on iPhone SE portrait), no rule allows any way out.
Options: (a) one fold order at every size: further actions under ⋯, Back as its arrow, Cancel under ⋯, and the primary's label wraps to two lines only as the last step (also at default sizes); (b) keep §4 (no wrap at default sizes) and require shorter labels: a primary label that does not fit at 375 pt on its own is a copy defect to fix in the strings; (c) allow the primary to drop to an icon plus label on a second row.
Pick: (a), plus (b) as guidance: write labels that fit at 375 pt, and the wrap is the safety net, not the design.
Why: (a) gives every size the same predictable order and never hides or cuts the main action (ux §16, §25); a two-line primary is rare and readable, while "Submit for appro…" loses meaning. (b) alone cannot hold for nb/sv/da strings, which run longer than English (I18N, four languages); (c) breaks the one-row footer rule (D-3).
Sources: App `phase/4-b2-ux1` at 7e263196: `docs/design/screen-standard.md` §4 (:85-92), §8 footer; `docs/design/ux-principles.md` §16, §25; `docs/design/specs/building-blocks.md` footer and dialog actions; QA evidence `git show 76968648:docs/agents/ux1/qa-evidence/SIZES-iphone-se.md` (SE 8); `NeoERP-App/i18n/` (string lengths per language); D-3 and D-6 above.
Fable 5.2 (high): APPROVE — the gap is real, though SE 8 is not it (three buttons shared the row, BillEditorScreen.kt:372-374; the primary fits once Cancel and Save draft fold): a wizard primary such as sv "Skapa och skicka in verifikationer" (values-sv/strings_accounts_ob_import.xml:48; nb/sv/da action labels run 13 to 21 % longer than en) cannot fit beside ⋯ and the Back arrow at 375 pt, and two 13.5/20 lines fit inside the 44 pt touch height, so the wrap adds no footer height. Conditions: at the default sizes only the footer primary wraps, and only after every fold (all other buttons keep one line); correct the SE 8 wording; mark the §4 change "for Jabran's confirmation", since §4 was agreed with him (screen-standard.md:3-4). Not critical.
Status: approved (Fable) with its conditions; goes into the UX-1 round-3 wording fixes; the §4 change is marked for Jabran's confirmation. **Jabran 2026-11-21: confirmed as a trial; checked in the QA size tests (long nb/sv/da labels at 375 pt).** If a footer primary still does not fit on two lines there, the lead's proposal is a shorter label (string fix), not folding the primary into ⋯ (ux §16); Jabran to confirm when the test shows it.

## D-11 App Lane 0: feature-to-feature imports over the 40-line stop — 2026-11-21
Question: The rule "features never import from other features" (`NeoERP-App/.claude/CLAUDE.md:64`) has 289 import lines in 31 feature pairs today (largest: organization→entitlement 63, platform→people 40, organization→agreement 34, organization→people 29). A per-line baseline would freeze 289 lines, over the brief's 40-line stop.
Options: (a) per-pair ratchet: one baseline line per existing pair with its line count (`organization->entitlement|63`, 31 lines); a new pair fails, a count above its frozen number fails, counts may only go down, a stale line fails; the rule stays as written; (b) declare the composition pairs (organization composing entitlement/agreement/people/roles/audit; platform→people) allowed and freeze the rest; (c) freeze 289 lines per import.
Pick: (a). Whether composition pairs should become allowed (b) is an architecture change for Jabran later (e.g. moving shared pieces into `core/` or a composition module), and goes to the backlog as a question, not into this gate.
Why: (a) fits the 40-line stop (31 lines), stops new coupling at once, keeps the documented rule unchanged and only shrinks; (b) changes an architecture rule, which per WORKFLOW is the lead's proposal for Jabran to approve, not a gate-lane call; (c) is noise that reviewers cannot check.
Sources: App `phase/4-b2-lane0-app` at 48e72d5b: `docs/agents/lane0-gates/builder-report.md:24,44-48`; `.claude/CLAUDE.md:64-70`; `ARCHITECTURE.md:47,110`; the brief `docs/agents/lane0-gates/brief-app.md` item 4; `composeApp/src/commonMain/kotlin/**/features/**` imports.
Fable 5.2 (high): APPROVE — my count confirms 289 import lines, in 30 pairs (not 31), plus 24 fully qualified lines; (a) stops growth and leaves `.claude/CLAUDE.md:64` as written. Conditions: count fully qualified references with the imports, since two pairs exist only that way (accounts→entitlement 9, e.g. `JournalWording.kt:442`; platform→entitlement 1), giving 32 baseline lines; a count below its frozen number must fail as stale, so no headroom builds up; verify.md states the frozen total; the composition question (b) goes to the backlog for Jabran. Not critical: no rule text changes.
Status: approved (Fable) with its conditions; goes into the App Lane 0 builder round.

## D-12 App Lane 0: scope of the toDouble()/toFloat() refusal — 2026-11-21
Question: The brief refuses `toDouble()`, `toFloat()` "on user text outside NeoFormat/NeoNumericInput in features/**". The builder refuses them only on text or money receivers (string literals, String function results, names with a text word or a money word), always refuses `toDoubleOrNull`, `toFloatOrNull`, `toBigDecimal*`, `String.format`, `"…".format(`, `DecimalFormat`, `java.text`, and does not refuse `toIntOrNull`/`toLongOrNull`. Refusing every call would freeze 7 layout `Int.toFloat()` lines.
Options: (a) accept the builder's receiver-based scope; (b) refuse every `toDouble()`/`toFloat()` in `features/**` and freeze the 7 layout lines; (c) (a) plus refuse any `toDouble()`/`toFloat()` whose result reaches a money-named value.
Pick: (a).
Why: it matches the brief's "on user text" and L24 (no money parse outside NeoFormat), catches the R12 class of fault (typed text parsed to Double), and avoids freezing harmless layout maths; the always-refused list closes the common bypasses. (c) needs data-flow analysis a scan test cannot do reliably.
Sources: App `phase/4-b2-lane0-app` at 48e72d5b: `docs/agents/lane0-gates/builder-report.md` "Decisions the brief left open"; `composeApp/src/jvmTest/**/buildrules/**` (BuildRules.moneyWords); `docs/operations/verify.md`; workspace `docs/lessons.md` L03, L24; fix-list R12.
Fable 5.2 (high): APPROVE — (a) over (b) and (c): `features/**` holds 7 `toFloat()` lines, all layout, and no `toDouble()` at all. Conditions: refuse every `toDouble()` (0 lines frozen; layout needs only Float), which closes the name gap (`value.toDouble()`, `it.toDouble()`, `parts[0].toDouble()` pass today); refuse `toLong()`/`toLongOrNull()` on text receivers too, since money is Long minor units and that is the real hand-parse path (`MockA3Fixtures.kt:90` `text.replace(".", "").toLong()` passes today; my simulation freezes 2 lines, one a false hit at `OpeningImportPageScreen.kt:158`), or log it as a fix-lane row. Money guardrail, but within the brief's wording and only tightened: not critical.
Status: approved (Fable) with its conditions; goes into the App Lane 0 builder round.

## D-13 ISO-R1: is the tenant binder switched on in any service in R1? — 2026-11-21
Question: ADR-026 R1 builds the shared `TenantTransactionBinder`, its repository aspect, and binds in the shared InboxProcessor and DomainEventWriter. The ADR does not say whether R1 switches it on anywhere. The aspect opens a transaction around non-transactional tenant calls and refuses a second company per transaction, so switching it on in Accounts changes behaviour the full accounts suite must prove.
Options: (a) one switch `neoerp.tenant.binder.enabled` (default false) turns on the binder bean and aspect; InboxProcessor/DomainEventWriter bind through it when present; R1 leaves it OFF in accounts, hr and payroll; Accounts turns it on in R2+R3 with the fixture role switch; HR v2/Payroll v2 in their first slice; the shared RuntimeRoleCheck reports "RLS tables present but binder off" (fail-closed: under RLS an unbound call errors); hr/payroll get owner/app/backup roles in initdb and role tests, but keep connecting as `neoerp` until R4. (b) switch it on in Accounts in R1 already (no RLS yet), so R2+R3 is smaller. (c) no switch: always on wherever the library is present.
Pick: (a).
Why: R1 adds no table policies, so turning the binder on now changes Accounts' transaction behaviour without any isolation gain, and only the full accounts suite at R2+R3 (D8: same merge as the RLS migration) can prove it; (a) keeps R1 behaviour-neutral and reviewable, and the RuntimeRoleCheck line stops the switch being forgotten once policies exist. (c) would change every service that pulls in the library at once.
Sources: BE `phase/4-b2-iso-r1` (builder's work in progress); accepted ADR-026 §4 rows R1, R2+R3, R4 and D8, D10 (`docs/agents/iso-r1/adr-026-accepted.md` on that branch); `services/accounts-service/.../RuntimeRoleCheck.kt`.
Fable 5.2 (high): APPROVE — (a), not critical, with one condition: "RLS tables present but binder off" must be a `problems()` entry that refuses start-up (`RuntimeRoleCheck.kt:38,72-73`), in every profile if possible, not a log line. The switch opens no leak (R1 enables no policy, `brief.md:10-11`; a superuser or owner skips RLS whether the binder is on or off, `application-local.properties:12`), but "an unbound call errors" holds only for company-only tables with a row: tables with a system or platform policy return 0 rows (ADR M4), and the inbox mark changes 0 rows, logs "claim lost" at INFO and retries for ever (`InboxProcessor.kt:109-117`), so jobs would stop silently. (b) would break the multi-company paths that R2+R3 reshapes (ADR §1.3, D4); (c) reaches six services through `neoerp-security`.
Status: approved (Fable) with its condition: "RLS tables present but binder off" refuses start-up as a RuntimeRoleCheck problem, not a log line; sent to the R1 builder.

## D-14 ISO-R1: a named savepoint exception to ADR-026 M3 — 2026-11-21
Question: Accepted ADR-026 M3 says main code uses no savepoints (a savepoint rolled back after a `SET LOCAL` would drop the company setting while the marker says bound). The R1 builder found `shared/domain-events/.../ConsumerPoller.kt:62-71` creates savepoints in the poller's recovery transaction (per-row inbox receive).
Options: (a) ban savepoints in accounts, hr, payroll, shared tenant-security and domain-events, with ConsumerPoller as the one named exception: its polling transaction carries no company bind; R4 must make the inbox system-job bind at the start of the polling transaction, before the first savepoint (recorded as an R4 item); a bind after a rolled-back savepoint fails closed (rows not acked, retried); user-service (InviteAcceptJdbcAdapter) is not an RLS service, so outside the ban. (b) rewrite ConsumerPoller without savepoints now (per-row transactions). (c) no exception: the ban test fails until (b) is done.
Pick: (a), judged in the R1 security review with the code in front of the reviewer.
Why: R1 binds nothing in the poller yet, so the savepoints carry no risk today; rewriting the shared consumer's recovery in a binder lane widens it; the exception is named, tested and tied to the step (R4) where it would start to matter. Note: "fail closed" must be checked against D-13's finding that unbound calls on system-policy tables return 0 rows rather than error.
Sources: BE `phase/4-b2-iso-r1` (`shared/domain-events/src/main/kotlin/**/ConsumerPoller.kt:62-71`, the builder's savepoint ban test); accepted ADR-026 M3, R4 (`docs/agents/iso-r1/adr-026-accepted.md`); D-13 above.
Fable 5.2 (high): APPROVE with three conditions (ISO-R1 security review, `docs/agents/iso-r1/review-2-fable-security.md` on BE `phase/4-b2-iso-r1`): R4 binds first inside `ConsumerPoller` itself, before its first savepoint; a poison-row test; and the exception stays as narrow as the review states.
Status: approved with conditions; conditions go into the ISO-R1 fix round and the R4 brief.

## D-15 FIX-BE small decisions (lead, 2026-11-21)
R04: cause is a stale saved report filter on one device (report endpoints 404 for an id not in the company, `ReportReadModel` 111/539/619-640/683; filters carry across tabs since G24); App fix (drop saved filter and fiscal year on a report 404, reload) in an App lane; no BE change. R07 (builder D1): App picks 2960 for accrued expenses; no pack role in this lane. R30b (builder D6): CHECK NOT VALID accepted, but not V75 (reserved for AL S5); next free accounts version, reservation named. Small and reversible: lead decision (Jabran's rule).
Status: acted (sent to the FIX-BE builder)

## D-16 FIX-BE R10/R09 branch wording and trial balance rows — 2026-11-21
Question: Equity accounts take no branch tag (A1 C-13), so in the branch trial balance they fall in OUTSIDE_FILTER "Other branches and lines without a branch" (kept so the TB balances, A2 C-3); QA read that as a bug (R10), and the SIE import says "Every line gets this branch" while 2081 gets none (R09).
Options: (a) App wording "Lines on accounts that take a branch get this branch"; BE splits OUTSIDE_FILTER into OTHER_BRANCHES and NO_BRANCH ("Company-level lines (no branch)") — a TB payload change, App needs a label; (b) wording only, no BE change.
Pick: (a).
Why: the user's complaint is that equity looks like it belongs to "other branches"; only a separate row says what it is, and the TB still balances. Payload change is additive (a new row kind).
Sources: BE `phase/4-b2-fix-be` (builder report); App spec `accounts-a1.md` C-13, `accounts-a2-a3.md` C-3; QA `G03.md`, `T18.md`.
Fable 5.2 (medium): APPROVE — critical (money report). (a) is right, with three conditions: it is not additive, it replaces `OUTSIDE_FILTER` (BE `ReportModels.kt:103`, `ReportReadModel.kt:201-206`, `TrialBalanceExporter.kt:216`; App `ReportsWording.kt`, `TrialBalanceState.kt`), so BE, export and App ship together; the two rows must sum per column to today's all − match (test), and NO_BRANCH only exists under a branch filter — with a cost-centre filter (alone or combined) keep one row. Source fix: the TB contract is A2 C-6, not C-3 (`accounts-a2-a3.md:742`); I found A1 C-13 only by reference (`accounts-dimensions.md:233`), not in `accounts-a1.md`.
Status: **approved by Jabran 2026-11-21** with Fable's conditions (replaces OUTSIDE_FILTER: BE, export and App ship together; the two rows sum to today's row; NO_BRANCH only under a branch filter); sent to FIX-BE; App label to App B.

## D-17 FIX-BE R19 "Ends after N times" and skipped runs — 2026-11-21
Question: C-17 (S3a review M2/M3) counts every settled run, SKIPPED_* and DISMISSED included, in maxOccurrences; QA (R19) says skipped dates should not count.
Options: (a) keep the count; a template with unresolved skipped runs stays ACTIVE until they are resolved (like WAITING_FISCAL_YEAR and FAILED), so it never shows Ended while it needs the user and N never overshoots; (b) skipped and dismissed runs stop counting (N means N journals; the schedule runs past skipped months) — a contract change.
Pick: (a).
Why: keeps the approved contract and its review findings; fixes the real problem (an ended template hiding work that needs the user); (b) can post more journals than the user set.
Sources: App spec `accounts-a4.md` C-17; BE `domain/recurring`; QA `A7.md`, `G23.md`.
Fable 5.2 (medium): APPROVE — not critical. (a) extends the end rule that already keeps a template ACTIVE for WAITING/FAILED runs (`RecurringOccurrences.kt:72-78`) and keeps the spec's count ("skipped and dismissed ones included", `accounts-a4.md:270-271`). Conditions: "unresolved skipped" is a new notion beside `settled` (`RecurringJournal.kt:175-177`), so the count and next date do not change; Dismiss and Create draft now must end the template when the last one is resolved (test); spec C-17 and the App's ACTIVE-with-no-next-date row are updated.
Status: approved (Fable, not critical) with its conditions; sent to the FIX-BE builder.

## D-18 FIX-BE R29 classifying the 60 unscoped repositories — 2026-11-21
Question: About 24 of the 60 are SYSTEM (outboxes, queues, IdP and session ports, identity, platform authority/staff, AuthzQueryRepository) and the three annotations cannot express that; user, audit and auth have no CompanyTenantScope resolver; about 15 mix per-company and cross-company methods (Membership, Role/RolePermission/RoleVersion, OnboardingInvite, OrgRequest, Company, Branch, Warehouse, audit query with null orgId), incl. person-facing cross-company reads with orgId null.
Options: (a) in this lane add a RATCHET_SYSTEM_ALLOWLIST (class → reason, allowed packages, like SYSTEM_ALLOWLIST), move the clearly SYSTEM ones there (~24 off the baseline, cap ~60 → ~36); the method splits and the user-service scope resolver become their own lane R29b, before RLS; (b) do all 60 in this lane.
Pick: (a).
Why: the system ones are mechanical and shrink the baseline now; the splits change service APIs and person-facing reads (security design), which need their own brief and reviews; R29's deadline (empty before RLS / first customer) is kept by R29b.
Sources: BE `architecture-tests` (FrozenTenantBaselines, tenant-classification-baseline.txt, SYSTEM_ALLOWLIST); ISO-R1 bind allowlists (`shared/tenant-security`); fix-list R29; ADR-026 D2, D4.
Fable 5.2 (medium): APPROVE — critical (security), with conditions. The existing list means "machine path, never a person request" and its test imports only hr and accounts (`TenantRepositoryArchitectureTest.kt:86-93`); AuthzQueryRepository, the session/IdP ports and platform authority/staff serve person requests, so the new list needs its own meaning (reason names the key: caller identity or platform permission), the package rule extended to user/org/auth/audit, and AuthzQueryRepository pinned to `AuthzService` (its role-name reads take ids with no company, `AuthzQueryRepository.kt:44-52`). Keep out of the list, for PlatformWide or R29b: PlatformPeopleRepository, PlatformCompanyAccessRepository, PeopleQueryRepository, UserRepository and the two `inventory()` ports (people across companies); I read signatures, not every adapter, so the builder's list needs the second reviewer. RLS order is compatible: ADR-026 D2 puts no RLS on org/user/auth (`ADR-026:202`), so R2+R3 and R4 do not wait; R29b must land before R7 (audit_events, `:168`) and the pen test — Jabran to confirm rewording fix-list R29's "before RLS" to that, since R2+R3/R4 may start now (Q5 b, `:157`).
Status: **approved by Jabran 2026-11-21** with Fable's conditions (own meaning and package rule for the new list; PlatformPeople, PlatformCompanyAccess, PeopleQuery, UserRepository and the inventory ports stay off it); sent to FIX-BE; R29b added to the fix list (before R7 and the pen test).

## D-19 FIX-BE R08 {month} and {period} format — Jabran 2026-11-21
Jabran: "we already have one formatting based on the country, decide based on that." **Decided:** both `{month}` and `{period}` render with the company's country format that the App's NeoFormat uses (same month and month-year patterns), not a fixed English form; this supersedes the ledger-language part of D-180 for these two tokens; contract test BE output = NeoFormat pattern per country.
Clarified (lead, from the App code 2026-11-21): NeoFormat month-year is "<short month> <year>", {month} the full name; names come from the language tables `core_fmt_months_short/long` (en, nb, sv, da; no dots); the country changes only numbers. Stored memo text uses the ledger language (D-180): NO → nb, SE → sv, DK → da, PK/FI/IS → en. QA's "nov./des." came from Java's locale. App mirror test to add in an App lane.
Status: acted (sent to the FIX-BE builder)

## D-20 Migration numbers V73/V75 (approval limits S5) vs FIX-BE V76 — 2026-11-21
Question: FIX-BE adds accounts V76 (R30 b CHECK, `NOT VALID`). V73 and V75 were reserved for approval limits S5, which Jabran put after QA batch 2, so V76 would merge first and a later V73/V75 would be refused by Flyway (outOfOrder is off).
Options: (a) S5 takes the next free numbers when built (V77 on); V73 and V75 stay permanent gaps; (b) turn on `outOfOrder`; (c) hold V76 until S5 merges.
Pick: (a).
Why: no branch holds a V73/V75 file (checked all remotes: only the old `phase/4-sec1` V73, merged as V72); S5 is not built; Flyway accepts gaps; outOfOrder weakens the order guarantee for every later migration; holding V76 blocks a money-invariant fix for no gain.
Class: small (lead), no money or schema meaning changes.
Status: acted; PROJECT-STATE AL-1 row updated; the S5 brief must use the next free number.

## D-21 FIX-BE R29 NotificationDeliveryAttemptRepository — 2026-11-21
Question: PlatformWide needs a PlatformTenantAccess-first method rule; audit-service has no resolver or gateway, and save() is machine-called.
Options: (a) back on the baseline for R29b with a note (platform read PLATFORM.AUDIT.READ + every company, pin to NotificationService; split machine save from platform read once audit-service has a resolver), cap 44; (b) build the audit resolver/gateway now; (c) PlatformWide with a method-rule exemption.
Pick: (a). Why: (b) is new security wiring beyond a fix lane; (c) weakens the rule; (a) matches review 1's own alternative and keeps the ratchet honest (44 still below the original 60).
Class: small (lead). Status: acted (sent to FIX-BE).

## D-22 FIX-APP-A builder questions — 2026-11-21
Fold order: UX-1 merged with Jabran's MERGE (87ae114c), so its fold order is approved. R22 "Leave without saving?": keep it in all six editors that share the Cancel rule (one behaviour). iPad mini grid row growth: fix in this lane (R14 named it), caption moved, size test at 744.
Class: small (lead). Status: acted (sent to App A).

## D-23 FIX-BE control-posting reason: where the 6–500 rule lives — 2026-11-21
Question: round 2 (on the lead's instruction) put "6–500 visible characters" in the V76 CHECK, the invariant and the service. PostgreSQL checks a `NOT VALID` constraint on every later UPDATE, so an old reason of 1–5 characters would block reversing or posting that row with a 500 (Opus 1b N1, Fable 2b N3); a reason over 500 raw characters or with emoji passes the service and fails in the database with a 500 (Opus 1b N2, Fable 2b N1); some invisible characters still count (Fable 2b N2).
Pick: one definition of "visible" (code points left after removing every Unicode space, control and format character and the filler/blank characters, e.g. U+2060, U+00AD, U+180E, U+200B–U+200F, U+FEFF, U+3164, U+2800, U+115F, U+1160, U+FFA0), used everywhere. **Database CHECK and invariant: at least one visible code point** (a backstop that never blocks old legitimate rows). **Service: 6–500 visible code points and at most 500 code points in all**, checked when a reason is entered or edited and when a draft is posted (a short old reason on a draft gives a 400 with the field message). A recurring template's reason is checked the same way and the invariant covers templates. ACC-R27: run `money-invariants.sh` on every existing database, the local one included, before V76 is applied, and say how a POSTED row is corrected.
Why: the lead's round-2 instruction over-reached (blank refusal was the row's ask); 6 matches the app's MIN_REASON_LENGTH; a database backstop must not break reversals of old journals.
Class: small (lead; corrects its own instruction). Status: acted (sent to FIX-BE round 3). Fable 2b N4 → R29b follow-up.
Note (Opus 1c L1, lead): an old short reason at submit or post is refused with 422 `CONTROL_REASON_REQUIRED` `{reason: INVALID, min, max}`, as other submit/post refusals, not 400; accepted. A U+0000 in a reason is refused by the service with a field error (Sonnet 3 F1). Table name: `accounts.recurring_journals`.

## D-24 FIX-APP-A round 2: the grid "not taken" reason and tab fling — 2026-11-21
Question: round 1 moved a disabled grid cell's reason into its tooltip to stop the iPad mini row growing (D-22); both reviews found it breaks the approved spec (`accounts-a1.md:216`, R-22 "never only a tooltip"), on desktop too, and touch has no hover. The R15 fix also removed fling/overscroll on NeoTabs.
Pick: the spec wins. The reason is shown inside the disabled cell as its one-line content ("Not used for 1920"), ellipsis allowed, full text in tooltip and spoken name; the row keeps its height; the account kind stays on the account's own line. NeoTabs keeps fling/overscroll with the R15 first-tap fix; if not possible, the builder reports why and it comes to Jabran.
Why: an approved spec rule is not changed by a fix lane; the in-cell text meets both the spec and the row-height finding.
Class: small (lead). Status: acted (sent to App A round 2).

## D-25 R29b builder stop: owner lookups, platform writes, catalogue, lane size — 2026-11-22
Question: The R29b builder stopped before any code (BackEnd `phase/4-b2-r29b` `9cb5fbd7`, `docs/agents/r29b/builder-report.md` Q1–Q7). (Q1) ~40 by-id endpoints in org and user carry no company; today an `@PreAuthorize` helper loads the row by id across all companies (an "unscoped owner lookup", forbidden by ADR-012 §2), then the service reads it unscoped again. (Q2) Platform-staff writes: some in one company, some with no company (person-wide changes, the role/permission catalogue, company creation). (Q3) Invite accept by token for a person who is not yet a member. (Q4) Role repositories mix standard roles (`company_id` null) and company roles (ADR-012 §4 forbids that mix); the catalogue is written at runtime by `PLATFORM.CATALOG.WRITE`. (Q5) A durable platform-access audit port for the platform-wide reads in user, audit, auth. (Q6) PlatformCompanyAccessRepository's `findLiveForActor`/`endLiveForActor`, keyed by the staff member's own identity. (Q7) ~280 methods, ~100–150 main + ~100 test files across 4 services.
Options and picks:
- Q1: (a) one owner-lookup port per service, `WHERE id = ? AND company_id IN (:caller's reach)` (reach = the caller's ACTIVE memberships, or a staff member's checked platform scope), returning only the company id, used only by the scope resolver, which then checks the permission there and issues `CompanyTenantScope`; every later read scoped. (b) add `companyId` to the ~40 requests (HR v2 precedent `hrms-v2-h0.md` §3; an App change). (c) keep the unscoped lookup. **Pick (a)**, recorded as a narrow ADR-012 §2 note: an owner lookup is allowed only when bounded by the caller's reach, returning a company id only, pinned to the resolver. **Wrong-company answer:** 404 outside the reach, 403 inside it without the permission, in both org and user (user-service gives 403 today; it moves to org's 404).
- Q2: **(a)**: a platform action in one company gets a `CompanyTenantScope` from a resolver that runs the platform-permission check itself (ADR-012 §3 allows a platform operation against one company through `CompanyTenantScope`); writes with no company go on the ratchet system list with the platform permission as the key, classes pinned, each through its own use case with an audit event (ADR-012 §3's "reviewed use case and audit contract"). Not (b), a new ADR contract, while (a) covers every case found.
- Q3: **Yes**: a ratchet system entry keyed by the invite token hash **and** the signed-in identity's email match, pinned to the accept path in OnboardingService (the token is single-use, high-entropy and stored hashed).
- Q4: **Split** each Role* repository into a standard-role catalogue port and a company-role `@TenantOwnedRepository`. Catalogue **reads** (standard roles and versions, `PermissionRepository`, `ApprovalKindRepository`) become `@PlatformReferenceRepository`; catalogue **writes** get their own ratchet system entry keyed by `PLATFORM.CATALOG.WRITE`, pinned to the catalogue admin use case — so "platform reference" keeps its meaning of read-only reference data.
- Q5: **Yes, in scope**: one `PlatformAccessAuditPort` adapter per service on the existing outbox or table (user `iam` audit outbox, audit `audit_events`, auth `V9__audit_event_outbox`), recorded before the read; no migration (stop if one turns out to be needed). Lands with sub-lanes 4 and 5.
- Q6: **Yes**: the caller-identity part goes on the system list (key: caller identity), pinned to AuthzService, CallerAccessResolver and PlatformCompanyAccessService; the rest follows Q1/Q2. This keeps Fable's D-18 condition for the people-across-companies reads (those stay platform-wide or split).
- Q7: **Five sub-lanes**, in order, each lowering `MAX_UNCLASSIFIED` and the frozen set as it lands, each an Opus high builder on the builder Mac and Opus + Fable reviews on the test Mac: R29b-1 org (10 entries incl. R34 `AuditEventOutboxStore`); R29b-2 user resolver + RBAC; R29b-3 user onboarding, queues, employee link; R29b-4 user platform and people + user audit port; R29b-5 audit + auth. R29b-5 lands before ADR-026 R7 and the pen test.
Why: (a) in Q1 keeps every App request unchanged in Phase 4 and removes the unscoped lookup, which is what ADR-012 §2 is about (a lookup bounded by the caller's reach cannot reveal another company's row); (b) is the right shape for new APIs (HR v2 already does it) and can follow when these APIs are rebuilt. Q2/Q4/Q6 keep each list's meaning narrow and pinned, as Fable asked in D-18. Q7: one pass of ~250 files is beyond a reviewable lane.
Sources: BackEnd `docs/agents/r29b/builder-report.md` (Q1–Q7, per-entry draft, facts checked); `docs/adr/ADR-012-tenant-query-isolation.md` §2–§4; ADR-026 D2, R7; D-18 (Fable's conditions).
Fable 5.2 (high), 2026-11-22: **APPROVE WITH CONDITIONS for Q1, Q2, Q4, Q5, Q6, Q7; REJECT Q3** (premise wrong in code; lead checked: `findByTokenHash` has no production caller, accept runs at sign-in in `OnboardingFirstLoginService.acceptForUser:74-86` by the identity's verified email). Conditions adopted by the lead:
- Q1: no "null or empty means all" (scope-all staff reach `null`, super admin's empty set, OrgAuthorization:65-67, 92-97): scope-all staff get a separately named lookup keyed by the checked platform permission (own list entry); staff reach incl. companies under a scoped company computed by a keyed query, not `findAll()`; the lookup may return **company, branch or warehouse id only** (user-service judges at the row's branch/location, UserAdminAuthorization:198-199, 232-233, 393-394); an arch rule that owner-lookup methods return only those id types; the reach is a resolver-minted value, not a raw `Set<UUID>`; pinned by class to the resolver only; `roles/{id}`: catalogue lookup (`company_id IS NULL` in SQL) first, then the owner lookup; org `requests/{id}` move from 403 to 404 for missing/other-company ids (behaviour change, listed); a reach failure answers 503, never an empty set read as 404; mutations need a fresh reach.
- Q2: every platform write (one company or none) writes an audit event in the same transaction (staff identity, permission code, company or "none", reason); audit failure refuses the write; a test per use case; an ADR-012 §3 note listing each company-less write (person status, catalogue, company creation, staff); a standard-role edit needs fresh authority, scope-all, before/after and version in the event; each company-less write is its own small port with frozen methods, never a whole repository.
- **Q3 replaced:** delete `findByTokenHash`; the accept reads become a caller-identity port pinned to `OnboardingFirstLoginService`; the email comes only from the identity row; verified email stays required outside local. No request-carried secret becomes a list key.
- Q4: reference ports get frozen methods and a no-write-method arch rule; `findCopiesOf` and `countReferences` go on the catalogue-write entry; every role query `company_id IS NULL` or `= scope`, two-company tests both ways.
- Q5: the audit record commits in its own transaction before the read; failure denies; permission and endpoint carried in `reason`; R7's platform policy must cover audit-service's own records.
- Q6: pin to `PlatformCompanyAccessService` alone (AuthzService, CallerAccessResolver, AppBootstrapService, UserLifecycleService go through `activeFor(userId)`); the reader takes the principal, or a test per caller that the id is the token's own person.
- Q7: two gates: R7 waits only for R29b-5 (independent of 1–4, may run earlier); the pen test waits for all five with `MAX_UNCLASSIFIED` 0; the Q4 catalogue split lands in R29b-2 before R29b-4.
- Missed by the lead: `canChangeEmail` / `canManageSecurity` read the target person's memberships in every company for a company admin (UserAdminAuthorization:280-285, 294-297): a boolean-only port "has an accepted membership outside the companies where the caller holds the permission", pinned to those two policies.
Status: **approved by Jabran 2026-11-22** ("good with recommendations also": all four owner points as the lead recommended, with Fable's conditions). Was: waiting for Jabran on four owner points: (1) split-off small ports of `UserRepository` and `PlatformCompanyAccessRepository` on the system list (reads D-18's condition narrowly) — lead: yes, as small pinned ports with frozen methods and audit; (2) accept the ADR-012 §4 storage deviation (nullable `iam.roles.company_id`, V14) for now, with query discipline and tests both ways — lead: yes, plus a backlog row to separate standard roles into their own table before the pen test; (3) the visible 403→404 changes (user by-id endpoints, org `requests/{id}`) — lead: yes, and the App retest checks the not-found messages; (4) the email/security cross-company check as a boolean-only pinned port — lead: yes.

## D-26 R29b-1 review round 1 (Opus FIX 0H/2M/6L, Fable FIX 0H/5M/9L) — 2026-11-22
Both reviews found no path to another company's rows and no request id that widens reach; FIX is for unmet D-25 conditions, pins and tests. **Lead decisions (small, rule 2):** (1) a base run (old FAIL / new PASS) for the three HTTP-visible changes (`requests/{id}` 403→404, 503 on reach failure, enrolled company outside the reach), per the regression-test rule; (2) Fable M4 fixed in this lane: `CompanyEnrollmentRollback.removeEnrolledCompany` and `EntitlementChangeLog.findByCompany` classified or pinned so cap 0 means what it says; (3) Fable L5: a write whose audit fails answers a typed 503 like the read path, not a raw 500; (4) the evidence folder stays until R29b-5 (the sub-lanes use it).
**Owner points (Jabran):** (a) Fable M3b: `GET /companies` and `/overview` are any-active-person endpoints whose scope-all staff branch is a platform-wide read; the library forbids `@PlatformWideRead` on such an endpoint. Options: give them a real staff rule (an API split: a separate staff directory endpoint, App change), or record a pinned ADR-012 §3 exception for these two endpoints (the staff branch is still recorded before the read). Lead recommends the **pinned exception** (no App change in Phase 4; the read is recorded either way). (b) Enter-company session writes keep the existing `enterCompany` attribution in the same transaction and are not also recorded as `PLATFORM_WRITE`. Fable judges it acceptable; lead recommends **confirm**.
Status: lead decisions sent to the fix round; **(a) and (b) approved by Jabran 2026-11-22 ("Ok")**: pinned ADR-012 §3 exception for `GET /companies` and `/overview` (staff branch recorded before the read); Enter-company writes keep the `enterCompany` attribution.

## D-27 FIX-APP-B2a R21: Delete on a draft opened from the list — 2026-11-22
Question: the A4 spec opens draft rows in the editor and keeps Delete on the detail page, so a draft opened from the list has no Delete (G04). Options: (a) "Delete draft" in the editor footer's ⋯ in all five editors (invoice, credit note, bill, debit note, journal), with the existing confirm; (b) draft rows open the detail page.
Pick: (a). Why: keeps the spec's flow (drafts open where they are edited) and removes the dead end where the person is; (b) changes the approved navigation and adds a click to every draft edit. Small, reversible UI placement: lead decision under rule 2; the B2a reviewers check it.
Also for the reviewers to judge (builder's own calls, in its report): the reversals Status filter mapping; "Cancelled" with no name; journal numbers as plain text on reversal rows; the added notice sentence for reversals that could not post; a comment-only `distinct` marker in the strings.

## D-28 FIX-APP-B2a review round 1 — 2026-11-22
Reviews on `phase/4-b2-fix-app-b2-r` 358d944c: Opus FIX (0H/2M/8L; 153 targeted tests 0 failed, iOS compile 0 errors), Sonnet FIX (0H/1M/7L). Files: `docs/agents/fix-app-b2/review-1-opus.md`, `review-2-sonnet.md` (f50b0467).
Lead decisions (rule 2; small, reversible UI and docs calls; the fix checks judge them):
1. Fix both MEDIUMs and the Sonnet MEDIUM in this lane: Opus M1 keep the tab's filters in `JournalsPageHolder` (the reviewer's pick, matches the code comment, the developer page and S3); Opus M2 correct S3 and the user guide to what the default filter shows; Sonnet M1 Due from / Due to keep the raw text in state as `JournalsListViewModel` does, plus a typing test.
2. Fix all LOWs that are cheap in this lane (Opus L3–L10; Sonnet: refusal re-read in the editors, `deleting` blocks Save/Submit, nb "Reverser automatisk", `today` per read, the attention refresh queued not dropped, the stale Reverse now explanation if small). `AccountsJson.tolerant`: narrow it to the reads that need it if cheap, otherwise keep it and say why (A4 statuses are strings, no enum is coerced). Anything not cheap → a fix-list row, named in the report.
3. Footer change (Sonnet decision 1): accepted. Invoice, credit note and debit note now fold like the bill on a tight footer; wide footers unchanged. The builder confirms "wide unchanged" with a size test.
4. Builder calls 1–5: accepted. Calls 1, 3, 4 and "Cancelled with no name" are recorded as built differences in `docs/design/specs/accounts-a4.md` §3/§4.1 (a short "As built" note, not a redesign); listed for Jabran as design owner in JABRAN-TODO.
Status: sent to the B2a builder as fix round 1; re-checks by both reviewers (both said FIX), Opus re-runs.

## D-29 R29b-1 fix checks (round 2, the last) — 2026-11-22
Fix checks on `phase/4-b2-r29b-1-r2` 1d2d199a: Opus ACCEPT (arch 75/0, org 219/0 incl. `PlatformWriteRealTransactionTest` 6 executed, Java 21, Docker up), Fable FIX (13 of 14 fixed, L4 partly; no path to another company's rows). Files `docs/agents/r29b/review-1-3-opus-fixcheck.md`, `review-1-4-fable-fixcheck.md` (60c02809).
Lead decisions (rule 2):
1. Fix in this lane (fix round 2): Fable N1 MEDIUM (the sweeper's `SystemScopes` back to private, or pinned to the sweeper by an arch rule, with a fixture offender); Opus N1 LOW (the arch pins also check method references, so `scopes::tryIssue` cannot pass), since both are in the same pin family and cheap; Fable N2 LOW only if a flush inside the audit write makes the INSERT failure a typed 503 in a few lines; otherwise a follow-up row; the builder report's hashes and header refreshed for `-r2` (Opus L8).
2. Follow-up rows (named in lane-ready, picked up by R29b-2 or the backlog): `hasPermission` answers 503 on a user-service failure (with R29b-2); the operation-log machine methods and Fable L9 `OrgPlatformFactsScopes` refactor; the unused `accessibleOrgIds` (delete or make it fail closed); Fable N2 if not fixed.
3. Scope-all staff without the endpoint's permission get 404 on by-id resources (was 403): consistent with D-25 Q1 (no checked platform permission → no reach → 404). It is one more visible 403→404 change, so lane-ready lists it with the others and it joins the App retest list; Jabran is told (FYI, no new decision).
Re-check after round 2: Fable only (the only FIX), diff look; Opus does not re-run unless round 2 changes behaviour (then the targeted arch + changed classes once, by the builder).

## D-30 FIX-APP-B2a fix checks (round 2, the last) — 2026-11-22
Fix checks on `phase/4-b2-fix-app-b2-r` 5bd38d06: Opus ACCEPT (all ten fixed; 62 tests 0 failed), Sonnet FIX (all its findings fixed; new N1 MEDIUM, N2 LOW). Files `review-3-opus-fixcheck.md`, `review-4-sonnet-fixcheck.md`.
Lead decisions (rule 2): fix Sonnet N1 in this lane (`AutoReversalListViewModel.read()` compares the query, not the raw filters, so a typed-only date change does not drop an answer; test old FAIL / new PASS). N2 (a version conflict on delete hides Delete draft until reopen) stays: it fails safe; a fix-list row for part b. Re-check: Sonnet only, diff look; the builder runs the changed class plus the JVM compile; the old Mac's gate covers the iOS compile.

## D-31 GATE-2: align the two lanes; the clean-up after --stop — 2026-11-22
Built: BE `phase/4-b2-gate-2-be` `77cd7eb0` (self-tests 97/97; 12 fail on the base scripts), App `phase/4-b2-gate-2-app` `503e5c4e` (89/89; 12 fail on the base).
Lead decisions (rule 2; gate scripts, reviewed by Opus + Fable):
1. The BackEnd report's table "Names and wording the App lane must match" is the shared spelling. The App lane matches
   it where the item applies to both: the shared-home override `VERIFY_SHARED_GRADLE_HOME` (not a separate seed knob),
   seed, clean-up and slowest-class console lines, the hook `gate=` rule and refusal texts, git `core.quotePath=false`
   quoting, `--stop` then TERM after 10 s only for processes on the gate's own `gradle-home*` folder (never the shared
   home). App-only differences stay where they have a reason (D8 scans code only: a JSON fixture names a docs page in
   prose), written in its report.
2. TERM after `--stop` is accepted: it is limited to the gate's own home, under its own lock. Moving the gate to the
   in-process Kotlin compiler changes how the gate runs: not in GATE-2 (a GATE-3 candidate if daemons still stay behind).
3. Real-Gradle proof of item 2 and `scripts/gw`: the old Mac's first two full gates in parallel (memory and swap logged,
   per the brief) plus `scripts/gw --version` showing a 21.0.9+ Daemon JVM; the lane-ready files ask for it.
Reviews: one Opus and one Fable call, each covering both lanes (and their alignment), each writing a gate file per lane.

## D-32 GATE-2 review round 1 — 2026-11-22
Reviews: Opus BE ACCEPT / App FIX (M1: an outer `lockf` on the App lock around the App `verify.sh`, as docs still say, makes the gate wait for itself with no message; self-tests BE 97/97, App 91/91), Fable both ACCEPT (BE 11 LOW, App 8 LOW; no bypass of light, full or risk found).
Lead decisions (rule 2; one fix round in **both** lanes so they stay aligned; both reviewers re-check):
1. Both lanes: verify tests its own lock first (`lockf -t 0`) and, when busy, prints one line ("waiting for the <repo> Gradle lock (held by another run; run verify.sh without a lockf wrapper)") before waiting; a test; one verify.md line.
2. Cheap LOWs, both lanes where they apply: review-refusal paths quoted (BE L1); `scripts/gw` uses `java_home -F -v 21` so the `JAVA_HOME` fallback really runs, a stub that fails like the real one, and gw refuses to run outside its repo root (BE); the App's `/?docs` D8 tail in the BE; `tree_clean` with `--ignore-submodules=none`; a `.gitignore` under `docs/` is never light; a single misspelled `gate=` line gets a clear message; the seed line only after a successful copy (and how to re-seed in verify.md); TERM only for `java` processes naming `<home>/`.
3. GATE-3 row (not now; for Jabran and the old Mac): port the BackEnd's older rules to the App gate (Fable App finding 8: a non-ASCII or control-character path is RISK, the hook re-runs `--reviews` with the remote's `risk-check.sh`, the stricter review-file checks); the clean-up LOWs left (lock dropped on TERM, non-atomic seed, `bash -c` picking another bash); retire "a `.ok` with no `gate=` counts as full"; the same `java_home -F` pattern in `gradle-job.sh` (workspace) and verify.
4. Workspace WORKFLOW "Test scope" text (App report's version plus "run verify.sh without a lockf wrapper" and "old-Mac gradle-job.sh slot jobs keep their slot locks"), `docs/lead-memory/gradle-one-at-a-time.md` and the handoff: changed by the lead when GATE-2 merges (the text goes in the lane-ready file), since today's gates still take the lock the old way.
5. Old-Mac proof run: log a `pgrep -fl "<home>/"` count before the clean-up, so real Gradle and Kotlin daemons are proven to carry the home on their command lines.

## D-33 FIX-APP-B2b builder questions — 2026-11-22 (proposed; reviewers and a Fable check judge them)
Built: App `phase/4-b2-fix-app-b2b` `a511cb24` (12 rows done, R33 and R26 partly; targeted 346/0 and 281/0; iOS 0 errors).
Proposed lead decisions (rule 2; small, reversible App calls, except 1, which is a money-account suggestion):
1. **R07 Sweden:** in BAS, 2960 is accrued interest (the same mistake QA found with 2950 in the Norwegian chart). Accrued expenses suggest **2990** in SE-pack charts and **2960** elsewhere. It is a suggestion the person can change; reviewers check it against the seeded charts.
2. **R11:** "Entered as opening items" lasting one session only is accepted for now. Making it durable needs a BackEnd link from the opening-items import to its opening-balance import, so it becomes a BackEnd fix-list row. The server must still refuse a duplicate: the reviewers check whether it does today, and if not, that is a HIGH for a BackEnd lane.
3. **R26 G19:** the App explains on the row why it cannot create account 1925 (BAS and PK group 19 is bank control accounts only; a bank account needs bank details). This means new wording in en, nb, sv and da. Whether an import may ever create a bank account is a product question for Jabran, not this lane.
4. **R20 phone:** Cost centre and Project as labelled lines on the GL card, and columns that are never dropped on wider screens. Accepted. Recorded as an "As built" note in the spec; Jabran is the design owner (JABRAN-TODO N8).
5. **Scope:** the N2 re-read in the other four editors (invoice, credit note, bill, debit note) and the screen rig's trial balance rows (`accounts-a2.jsx`) are in this lane's fix round. The short screenshot frames for the other ~45 screenshot classes go to a follow-up App row (R33b).
Fable 5.2 (high), 2026-11-22: **no REJECT.** 1 APPROVE WITH CONDITIONS, 2 APPROVE WITH CONDITIONS, 3 APPROVE, 4 APPROVE, 5 APPROVE WITH CONDITIONS.
- **1 (R07):** the numbers are right for every seeded chart (pack 2026.2): 2960 is accrued expenses in BASE, NO, DK, FI, IS and PK; in SE, 2960 is accrued interest and 2990 is other accrued expenses. All pack rows are still `UNCHECKED`, so the accountant check at go-live stays. Conditions:
  - (a) Pick the account whose own `templateRef` is the pack's 2990 (SE) or 2960.
  - (b) If that account is missing or off, suggest nothing. Today it falls back to the first ACCRUAL account: 2950 again in NO, 2910 in SE.
  - (c) A BackEnd row for a pack role (`ACCRUED_EXPENSES`, and the same for prepaid expense, which uses the same first-in-chart rule) that the App reads, before any new country pack.
- **2 (R11):** session-only is acceptable; the mark is a convenience, not the control.
  - Facts: a receivables duplicate (same customer and original number) is only the warning `POSSIBLE_DUPLICATE`, which must be acknowledged at confirm. Payables refuse only bill rows against a submitted or posted bill (`DUPLICATE_SUPPLIER_INVOICE`). `FILE_ALREADY_IMPORTED` is skipped at the confirm re-check.
  - Conditions:
    - (a) "Warn or refuse" for receivables duplicates is a written money rule (OI C-20): it goes to Jabran (JABRAN-TODO), not the lead.
    - (b) A BackEnd row with a go-live gate: a durable per-side link or a server-computed "already entered", and `FILE_ALREADY_IMPORTED` acknowledged at confirm.
    - (c) A test or simulator step: after a restart, a second hand-off shows the duplicate warning and cannot be created without ticking it. The user guide says the mark lasts one session.
- **3 (G19):** the cause is confirmed: group 19 is all `BANK` control accounts in the PK, SE and NO packs. Condition: the wording says what to do (map to an existing bank account, or add the bank account first). The product question goes in a JABRAN-TODO row.
- **4 (R20 phone):** the "As built" spec note is written, and JABRAN-TODO N8 names it.
- **5:** the four editors are money documents, so each gets its own regression test (old FAIL, new PASS), and both reviewers cover them. R33b is filed now.
Status: approved with Fable's conditions; the conditions go into the B2b fix round, together with the review findings. BackEnd rows: `ACCRUED_EXPENSES`/prepaid pack role (before a new country pack); a durable opening-items link and `FILE_ALREADY_IMPORTED` acknowledged at confirm (go-live gate). App row R33b: the short screenshot frames in the other ~45 classes.

## D-34 R29b-2 review round 1 — 2026-11-22
Reviews on `phase/4-b2-r29b-2` `beaf1b10`. Opus: FIX, 0 HIGH / 3 MEDIUM / 6 LOW; architecture 83/0, 11 user classes 62/0, org security 54/0, real-DB executed. Fable: FIX, 0 HIGH / 2 MEDIUM / 11 LOW. Both found no path to another company's users, memberships, roles or overrides. Files: `review-2-1-opus.md`, `review-2-2-fable.md`.
Lead decisions (rule 2):
1. **Franchise reach for scoped staff:** Opus says it must change; Fable would accept it with conditions. Pick: **build the bounded lookup in this lane.** An internal org-service lookup, "franchises (child companies) of these companies", keyed by the resolver-minted reach, feeds the user reach. Remove `org_id NOT IN (:reach)` from `UserOwnerLookupJdbcAdapter`. Add real-DB and resolver tests for the franchise path. Why: this meets D-25 Q1 as Jabran approved it ("companies under a scoped company by a keyed query"), so no deviation needs his decision. It also closes the exists-elsewhere oracle (timing, or 503 vs 404 during an org outage) before the pen test instead of carrying it.
2. **Fix in this lane:**
   - Opus M2: frozen method sets on the 4 catalogue reference ports.
   - Opus M3 / Fable M2: real-DB tests for the `UserPlatformAccessAudit` adapter, plus route tests for `GET /api/rbac/memberships` and `/api/admin/onboarding/invites` without `orgId`: 200 with one event, 503 when the audit fails, 403 for scoped staff.
   - Opus L1: the org parent lookup fails closed and is pinned to the resolver.
   - Opus L2: the "built only by the resolver" rule also catches constructor references, with a fixture offender.
   - Opus L3 / Fable L3: `PersonMembershipSpreadPort` takes a resolver-minted value, never a raw set, and no empty set means "anywhere". Fix the onboarding caller.
   - Opus L4: the endpoint list is completed.
   - Opus L5: the comment is corrected.
   - Opus L6 / Fable L2: an audit-failure refusal test for each catalogue use case.
   - Fable L1: the `countReferences` SQL gets its company bound.
   - Fable L5–L9 and L11 where cheap; any left go to follow-up rows.
3. `countReferences` on the company port: **accepted** (both). Add a one-line D-25 note in the builder report (its only caller deletes a company's own role; it answers 0 for a role the company does not own).
4. Rows for the next sub-lanes: `PersonAuditFanOutPort` key → R29b-4 (Fable L4); staff writes on invitations, person updates, onboarding, stand-ins and employee links not yet `PLATFORM_WRITE` → R29b-3 and R29b-4 briefs (Fable L10, Opus decision 5); `OrgScopeAccessPort` → R29b-4.
Re-check: both reviewers (both said FIX). Opus re-runs.

## D-35 FIX-APP-B2b review round 1 — 2026-11-22
Reviews on `phase/4-b2-fix-app-b2b` `a511cb24`:
- **Opus: FIX**, 1 HIGH (BackEnd), 2 MEDIUM, 6 LOW. Targeted 806/0. Old FAIL proven for R04, B2a N2, R09, R07.
- **Sonnet: FIX**, 3 MEDIUM, 5 LOW.
- Both: D-16, the control-reason codes, the new fields and all four languages are right.

Lead decisions (rule 2):
1. **Opus H1** (the server does not refuse a second receivables opening-items entry; drafts on the payables side only warn) is the BackEnd rule already put to Jabran as **N10** (Fable D-33: a written money rule, OI C-20, Jabran's call). It is not App code. It goes on a BackEnd row with a go-live gate (durable link + refusal or acknowledged warning, as Jabran decides). Lane-ready states it does not block this App lane.
2. **Fix in this lane:**
   - **Opus M1:** Cost centre and Project columns may drop on a narrow table (drop order per spec §4.3), so the ledger keeps its table down to 720 px and turns into cards only below that. The size test checks the mode (table vs cards) at 744 and 1032, not only the text. This replaces D-33 item 4's "never dropped".
   - **Opus M2 / Sonnet F2:** the R11 mark lasts for the app session (a session-scoped holder, not the route), across module and company switches. The user guide says "until you close the app". Fable condition (c): a test that a second hand-off still shows the duplicate warning, plus a simulator step after a restart.
   - **Sonnet F1:** the G19 row wording, general because `creatable=false` has more than one cause. "This account can't be created from an import. Map the row to an existing account, or create the account first (a bank account needs its bank details)." In en, nb, sv and da.
   - **Sonnet F3:** `importedAt` and `discardedAt` show in the company's local date (`formats::localDate`), with a boundary test (00:30 Oslo).
   - **Fable D-33 conditions:**
     - R07: pick by the pack `templateRef` (2990 SE, 2960 others); if it is missing or off, suggest nothing (no first-ACCRUAL fallback; covers Sonnet's 2910 LOW).
     - The N2 re-read in the invoice, credit note, bill and debit note editors, each with its own regression test.
     - The screen rig's trial balance rows.
   - **The cheap LOWs:**
     - Opus L1: a test for G41.
     - Opus L3: every field message shows, not only the reason's.
     - Opus L4: a GL account 404 drops only that account's saved filter.
     - Opus L5: the simulator steps.
     - Sonnet: the toast plural ("Approval limits were"), the stale spec lines `accounts-a2-a3.md:255, :867` and the rig label, the byAt edge.
3. **Rows:** R33b (short screenshot frames for the other ~45 classes); BackEnd `ACCRUED_EXPENSES`/prepaid pack role; BackEnd durable opening-items link (N10); BackEnd per-row reason for `creatable=false` (so the App can be specific).

Re-check: both reviewers (both said FIX). Opus re-runs.

## D-36 RISK-NARROW-1 review round 1 — 2026-11-22
Reviews (both lanes, gate format, committed in the worktrees as `2c7f65c0` App, `9d20e59a` BE):
- **App `da221f03`:** Opus FIX (2 MEDIUM, 4 LOW); Fable FIX (4 MEDIUM from the range, 1 MEDIUM not from it, 2 LOW). Runs 95/95.
- **BE `a29e0ac9`:** Opus FIX (1 MEDIUM, 1 LOW); Fable FIX (1 HIGH, 1 MEDIUM, both there before the range; 1 LOW). Runs 108/108.
- Both: nothing in the BE range makes a RISK path NORMAL; the App replay results hold.

Lead decisions (rule 2; each item is one a reviewer proposed, and the fix checks confirm it):
1. **App, keep RISK (the union of both lists):** `PaymentsHost`, `PayablesHost`, `ReceiptsHost`, `ReceivablesHost`, `RefundsHost`, `ObImportHost`, `SupplierRefundsScreen`, the Payment, Receipt and Refund editor screens, `SalesDocumentDetailScreen`, `AllocateSheet`, `WriteOffSheetScreen`, `journals/editor/JournalLineGrid.kt` with `TouchNumberKeyboardTest` and `JournalGridKeyboardTest`. They build view models with company, currency and access, or decide amounts, sides or owner actions. The new NORMAL self-test case must not pin any of them.
2. **App, unlisted deciding files (Fable 5, Opus LOW):** add `Suppliers.kt`, `Customers.kt`, `GoLiveReviewViewModel.kt`, `AdvanceDeductionPlan.kt` and `journals/route/**`. This widens the list (safe direction).
3. **Guard for narrowed folders (both MEDIUM):**
   - `risk-check.sh`: a file **added or renamed into** any folder whose folder glob this lane replaced with file names is RISK until it is listed (diff status A/R). One self-test for each case (added, renamed in, modified unlisted file stays NORMAL).
   - `verify.sh` runs the dead-glob check (`--unmatched-globs`), so a glob that matches nothing fails the gate. In both repos.
   - Opus's alternative (a buildrules jvmTest on view-model shapes) is not taken: the diff-status rule is simpler and also catches `BillEditor.kt`-style names.
4. **BE, widen now (Fable HIGH + MEDIUM, Opus MEDIUM):** add `services/*/src/main/kotlin/com/neovatus/*/delivery/**`, `services/*/src/main/kotlin/com/neovatus/*/application/port/**`, accounts `domain/**`, `infrastructure/iam/**`, `infrastructure/org/**`, `infrastructure/persistence/**`, `application/service/setup/**`, `shared/file-store/**`, `shared/domain-events/**`, plus the security test folders and `src/test/resources/fe3/**` from Fable's list. Reason: these hold endpoint permissions, wire amount parsing, company keys and crypto. Leaving them NORMAL lets a one-reviewer lane change them. The replay states how many of the last Phase 4 BE lanes would change from NORMAL to RISK. Fix `verify.md:387-389` to say what is covered.
5. **LOWs:** the WORKFLOW text says "host" correctly; BE notes that wording under the resources catch-all stays RISK; the App amount-text code in `JournalLineGrid.kt:464` is covered by item 1.
Re-check: Opus and Fable (both said FIX), Opus re-runs the self-tests and the replay.

## D-37 R29b-3U and R29b-5 briefs (trial B) — 2026-11-22
Context: R29b-2 merged (BE `phase/4` `409f45e5`, workspace `fbf3cf9`). Trial B (Jabran): R29b-3U (18 user-service
entries + R29b-2 follow-ups F1–F5, Fable N1–N3, Opus N1) and R29b-5 (4 audit + 1 auth) in parallel from `409f45e5`.
Briefs: `docs/agents/r29b/brief-3u-user-rest.md` (`r29b-3u` worktree) and `brief-5-audit-auth.md` (`r29b-5`).
Lead decisions (rule 2):
1. **F1 `PersonAuditFanOutPort` key** (D-25 left it open): a system entry keyed by "a person change that
   `UserAdminAuthorization` already allowed", pinned to `UserAdminService`, frozen; the company ids only feed the audit
   events and never reach a caller or a read (arch rule or test). Why: it widens no read; the events are what the
   companies' own audit trails need. **Fable checks this item explicitly in the R29b-3U round-1 review** (approval or
   not recorded there); if Fable does not approve, it goes to Jabran.
2. Fable N1 (limit org's `franchisesOf` to user-service's machine client) is an org change, allowed in R29b-3U because
   it is the R29b-2 wire; R29b-5 touches neither user nor org.
3. `MAX_UNCLASSIFIED`: each lane lowers it by its own count (23 → 5 and 23 → 18); the second to merge rebases, and the
   cap meets at 0. The lead deletes `docs/agents/r29b/evidence/` in a docs commit after both merge.
4. Start (amended same day): R29b-3U started when AL-REST-BE's fork builder finished and freed a BackEnd slot
   (at most 2 BE builders on this Mac); R29b-5 starts when the next BE slot frees (AL-REST-BE). Each Timeline logs its
   wait, and the L37 comparison counts R29b-5's later start as Waiting.

## D-38 RISK-NARROW-1 fix round 1 results, rebase and small follow-up — 2026-11-22
- Fix round 1 done in both lanes. App `2bb4355b`: self-tests 100/100; replay: only QA1 size fix moves RISK→NORMAL, none
  NORMAL→RISK; keep 83 / narrow 15 / drop 3. BE `bc63769c`: 118→129 globs; self-tests 110/110; replay: no Phase 4 BE
  lane moves NORMAL→RISK; R29b-1 +44 paths, FIX-BE +9, ISO-R1 +2.
- Rebased after the merges (all commits `=`, base moves touch no gate script, dead-glob check OK): App
  `phase/4-b2-risk-narrow-app-r` on `430bc5ab` (B2b), BE `phase/4-b2-risk-narrow-be-r` on `409f45e5` (R29b-2).
- Lead decisions (rule 2), so the fix checks see one final state:
  1. App item 3: the builder guards all 23 old globs (incl. the payables/receivables prefix globs and the three
     dropped folders): accepted, it is the stricter reading.
  2. App: chart, dimensions and templates view models that write company data are listed (the reason used for
     Suppliers/Customers). `SalesDocumentsList`, ageing/statement, commonTest route tests and reports view models stay
     NORMAL: display only, figures computed by the server; one-line reason each in the report.
  3. App: B2b's new `ControlReasonRules.kt` and `OpeningItemsEnteredMarks.kt` must be RISK.
  4. BE: add accounts `application/service/books/**`, `sie/**`, `obimport/**`, `journalimport/**` (Fable named them;
     they create journals and opening items). hr, payroll and audit main code wait for their rebuild (verify.md line).
- Re-check: Opus and Fable fix checks on the final heads (both said FIX); they check D-36 and D-38 items. Opus re-runs.

## D-39 AL-REST-BE review round 1 and Jabran's two money answers — 2026-11-22
Reviews on `phase/4-b2-al-rest-be-r` `c226151b` (committed `e5161f79`): **Opus FIX** (0 HIGH, 1 MEDIUM, 4 LOW;
accounts 519/0, user 28/0, arch 84/0); **Fable FIX** (0 HIGH, 1 MEDIUM, 6 LOW). Both: no path for one person to create and
decide an over-limit payment or refund; scoping, permissions, `expectedStep`, replay, races and V77 hold.
**Jabran 2026-11-22 (in chat):**
- Fable F1 (the Owner turns the Owner's-own switch back on alone): **a lone confirm only when no other person in the
  company holds `APPROVAL_LIMIT.CONFIRM`**; recorded as an Owner's-own row in the self-approval report and in the
  audit trail; written into the contract.
- Opus decision 2 (switch off on a no-limits kind stores a version): **don't change deciders**: a no-limits kind keeps
  today's approvers (branch level included); the switch only blocks the Owner deciding their own items.
Lead decisions (rule 2) for the fix round:
1. Opus M1: tests for the Owner switch on the payment and refund earlier-step endpoints and with the limits feature
   off (the three tests the review names), each old FAIL / new PASS where the guard can be removed.
2. Opus LOW: the Owner's own counts on payments as on refunds (contract §10.7 "Owner: own ones too").
3. Opus/Fable LOW: `forMe` and the summaries take the **oldest** 500 and compute the capped flag before filtering
   (Fable F4); the API table matches the code exactly (the three rows Opus names).
4. Fable F2: the V70 proposals guard covers `owner_own_allowed` (in the new migration). Fable F5 (report loses an
   Owner's-own earlier step when the draft is deleted), F7 (bank-details editor hint): fix if small, else rows.
5. Rows, not this lane: the snapshot currency next to `amount_base` and foreign-currency payment tests (multi-currency
   lane, Opus/Fable LOW + decision 5); F6 one company switch = three proposals (AL-REST-APP sends all three).
6. Rebase (old-Mac doorbell): AC418-BE merged with accounts V78, so this lane's V77 becomes **V79** with its
   migration-head tests; new branch `phase/4-b2-al-rest-be-r2` on `095a8989`; check overlaps in receivables opening
   items and tax codes. L36 addition (old Mac): before hand-back, the full suites of accounts-service and user-service
   plus `:architecture-tests`.
Re-check: both reviewers (both said FIX); Opus re-runs.

## D-40 R29b-3U and R29b-5 builder questions (proposed; Fable checks before the builders continue) — 2026-11-22
R29b-3U `2473b616`: 16 of 18 classified (cap 23 → 7), user 704/0/4, org 194/0/6, arch 84/0. R29b-5 `4cf2ee1a`: 5 of 5
(cap 23 → 18), arch 89/0, audit 104/0/6, auth 31/0.
Proposed (from D-25's own patterns):
1. **`UserRepository` rest** (a person not yet the company's): split by use, each id-only or boolean-only, frozen and
   pinned, keyed by "an action `UserAdminAuthorization` or the invite rule already allowed at a company in the
   caller's reach": (a) invite by email and add-existing-account by id return the user id only, pinned to the invite /
   add use cases; (b) the People "an account exists" check and the email-uniqueness check return a boolean only, pinned
   to those callers; (c) the security policy's target read is the D-25 owner-point (4) boolean port. No person data
   from another company is returned.
2. **`PlatformStaffRepository`:** the caller's own staff mark and platform access are caller identity (Q6 pattern); a
   staff mark of another person is boolean-only, keyed by the checked platform staff permission; the platform role
   catalogue is `@PlatformReferenceRepository` (frozen, no-write); staff-table writes are company-less staff writes
   with `PLATFORM_WRITE` in the same transaction (Q2).
3. **R29b-5 Q5 auth adapter:** not built, because auth has no platform-wide read left once the dead `inventory()` was
   deleted; the ADR-012 note says the adapter is added with the first such read.
4. D-37 item 1 (the `PersonAuditFanOutPort` key) is in the same Fable check.

## D-41 Jabran's direct-add answer, D-40 conditions, RISK-NARROW-1 fix round 2 — 2026-11-22
**Jabran 2026-11-22 (in chat), R29b-3U:** adding an existing account by user id becomes an **invitation the person
accepts**; until accepted the row opens nothing (the admin sees only what they typed: name and email).
**D-40, Fable APPROVE WITH CONDITIONS on items 1–4** (`.review-channel/evidence-d40-fable.md`). All conditions are
adopted for the R29b-3U build step:
1. `UserRepository` rest: the id-only split. The entry is frozen only once a pending or un-accepted row opens nothing,
   proven by a two-company test. No `User` return, no general `save`, the issued scope passed as a parameter, and no
   person-row read before the reach check (`UserSecurityPolicy.kt:71`).
2. `PlatformStaffRepository`: staff callers are keyed by the platform staff permission. The eleven company-side callers
   get their own boolean-only entry. Fail closed: a missing bean must never read as "not staff". Platform-role writes
   get `PLATFORM_WRITE`.
3. R29b-5: no auth adapter. The ADR-012 note says it is added with the first platform-wide read, and names what
   enforces that.
4. F1 key: a test that the ids never reach an answer or a log; fix the always-true SQL clause
   (`PersonMembershipJdbcAdapter.kt:64`); make the port required; update its KDoc.
**RISK-NARROW-1 fix checks:**
- App `24b8ee40`: Opus ACCEPT, Fable ACCEPT. Rows (not blocking): Fable N1 (`UsedForTabHolder`,
  `CalendarTabHolder`, `AccountsRoute`), the amounts parsed in wording files, commonTest rule tests, and the App
  dead-glob check with the head's script (GATE-3).
- BE `b6262c0d`: Opus FIX, Fable ACCEPT (with Fable N1/N2 open, as on `phase/4`).
  - Fix round 2 (the last one) adds user and org `infrastructure/persistence/**` (rbac, jpa/rbac, adapter/scope,
    entitlement, company), `IamPermissions.kt`, `PermissionEffectCodec`, and the accounts `ApOpeningImportSide`,
    `ArOpeningImportSide`, `DebitNoteDraftService`, `RoleMappingService`, `ChartService`, `SupplierService` and
    `CustomerService`.
  - Each gets a self-test assertion, plus a replay.
  - Re-check: Opus (it said FIX) plus a Fable re-stamp of the delta.

## D-42 R29b-5 review round 1 — 2026-11-22
**Opus** ACCEPT `7439b8f1` (after its docs LOWs), with LOW 1 as row R29b-5-F1 (pins check ports only). Audit 56/0, auth
10/0 and arch 89/0 re-run. **Fable** FIX `7439b8f1`: one text-only MEDIUM; the code holds on every focus point.
Lead decisions (rule 2):
1. Fable M1: ADR-012 §3 and D-25 Q5 get both D-40 item 3 conditions (auth adapter with the first platform-wide read;
   what enforces it).
2. Fable L2: refuse audit-service-shaped records on the machine append path (typed 4xx), with an old-FAIL/new-PASS test.
   The safe choice over "ADR says identify by producer".
3. Fable L3 (scope-all staff `?orgId=` reads unrecorded, inside D-25): row for R7 / the pen-test list.
4. R29b-5-F1: gated "before the pen test and before R7 is switched on"; extended to concrete use-case classes.
Builder follow-up (lead confirms): only `service = audit-service` (or producer `audit-service`) is refused, 400
`RESERVED_AUDIT_SOURCE`; `resource = platform-access` stays allowed because user- and org-service send their own
platform-access events on this path (refusing them would stall their outboxes). Fix head `8f77a276`.
Re-check: Fable (said FIX). Opus re-stamps and checks the L2 code delta.

## D-43 Second reviewer when Fable reaches 45 % — 2026-11-22
**Jabran 2026-11-22 (in chat):** "fable only goes to 45, other opus". Fable stops at 45 % of its weekly limit (42 % at
13:20). After that, until the weekly reset (2026-11-24 15:00 Oslo), the second reviewer on gate, money and security lanes
is a fresh, independent Opus 5.5 at high effort, given only the brief and the diff. Each lane-ready names which reviewer
was used. Fable's remaining budget goes first to the AL-REST-BE fix check and the R29b-3U round-1 review.

## D-44 Agent effort (Jabran) — 2026-11-22
**Jabran 2026-11-22 (in chat):** "stop using high efforts for opus default and fable, only security review with opus high
effort, sonnet can work with high if needed".
- Opus builders and non-security reviews run at the default effort.
- Only **security reviews** use Opus at high effort: gate, company isolation, auth and permissions.
- Fable runs at the default effort, including for decision checks.
- Sonnet may use high effort when a task needs it.
- Briefs that say "Opus 5.5, high" now mean the default, except for security reviews. Agents already running keep the
  effort they started with.

## D-45 GATE-3 approved (Jabran) — 2026-11-22
**Jabran 2026-11-22 (in chat):** GATE-3, "after what you're doing". Scope:
- the three App gate rules Fable found in GATE-2 (finding 8): non-ASCII or control-character paths are RISK; the push
  hook re-runs `--reviews` with the remote's `risk-check.sh`; review-file checks as strict as the BackEnd's;
- the App dead-glob check uses the base's script (RISK-NARROW-1 Opus LOW);
- the patch-identical rule (old-Mac proposal, ea3b7d7 item 3): a review still counts across a rebase when the reviewed
  commits are patch-identical (`git patch-id`) and the base move touches none of the lane's files.

It starts after RISK-NARROW-1 merges and the running lanes are handed back. One builder per repo (Opus, default effort).
Reviews: Opus high plus Fable, or a fresh Opus once Fable is at 45 % (D-43). The brief is written then.
GATE-3 scope from the old-Mac suggestions (`.review-channel/gate-3-suggestions.md`, c1fdfca), lead's pick:
- **In GATE-3:** 1 (check the reviews before Gradle, fail fast), 2 (name the failing tests and mark each inside or outside
  the lane), 4 (patch-identical rule), 5 (`gradle-job.sh` waits on the gate lock itself; `gate-busy.sh`), 6 (a thin
  `gradle-job.sh` wrapper in each code repo, or a clear error), 7 (`merge-lane.sh`), 8 (the hook gates every `phase/*`).
- **Not GATE-3; backlog rows:** 3 (an automatic rerun of flaky tests outside the lane: it weakens the gate, so the flake
  is fixed instead), 9 (jar start reuses built jars), 10 (`stack-down.sh`), 11 (App `sim-signin.sh`). 9–11 can be a
  small DEV-TOOLS lane later.
D-43 tightened (Jabran 2026-11-22, in chat): "currents those was running, and the fable we should not use it". The
Fable agents already running finish (the AL-REST-BE fix check); **no new Fable work** until the weekly reset, starting
now (Fable at 42 %). The second reviewer on gate, money and security lanes is a fresh, independent Opus (high effort for
security reviews), starting with R29b-3U and GATE-3.

## D-46u R29b-3U build step 2 results and Jabran's two answers — 2026-11-22
(Numbered D-46 at first; renamed D-46u because the old Mac's D-46 "Review tiers" below took that number.)
R29b-3U head `e6ac1344` classifies all 18 entries (cap 23 → 5; the 5 left are R29b-5's). Suites: user 709/0/4, org
626/0/6, arch 85/0. The 13 real-DB two-company cases ran. A pending invitation opens nothing (proven).
**Jabran 2026-11-22 (in chat):**
1. The company admin's add-by-id already refuses a non-member (404), so D-41's invitation rule already holds there.
   The org-service company-enrollment owner (platform staff create a company and name an existing account as owner, who
   is ACTIVE at once) **stays as is, audited** (`PLATFORM_WRITE`), plus a backlog / release-gates row: "owner accepts
   before go-live".
2. `iam.users.email` has no unique index (checked in code only, so a race is possible): **its own small BE lane**
   EMAIL-UNIQ-BE. It starts with a read-only duplicate check of the local data, then adds one migration (a unique index
   on `lower(email)`) with a test. It is queued after the current BE lanes.
Reviews for R29b-3U (D-43, no Fable): Opus high plus a fresh, independent Opus high, each given only the brief and the
diff.

## D-47u R29b-3U review round 1 — 2026-11-22
(Numbered D-47 at first and named so in the R29b-3U builder report and reviews; renamed because the old Mac's D-47 "Whole suite only before a phase goes to main" took that number.)
Two independent Opus reviews (high; no Fable, D-43) on `e6ac1344` (committed):
- **A:** FIX, 0 HIGH / 2 MEDIUM / 6 LOW. Re-runs: arch 85/0, real-DB two-company 13/0, user 155/0.
- **B:** FIX, 0 HIGH / 3 MEDIUM / 5 LOW.
Lead decisions (rule 2; each item a reviewer proposed or named; the fix checks confirm them):
1. **B M1 (a write into company A):** withdrawing an invitation closes the shared account only when the account has no
   other membership of any status in any company. That check is a boolean-only port keyed by the account, pinned to the
   withdraw use case. Test: a real-DB two-company case.
2. **B M2 (a scoped staff read):** platform People for scoped staff shows another company's person through a pending
   invitation only as the invitation's typed name and email, never the account's current data or last sign-in, as the
   company People list already does. Test: two companies.
3. **B M3:** the enrollment-owner add is keyed by the checked platform permission (machine client or staff), and
   `enrollmentAccountExists` uses its scope. `MembershipUseCases.createAs` has no production caller, so delete it (or
   pin and refuse it).
4. **A M1 + B LOW:** Super Admin grant and revoke run under the same advisory lock, write `PLATFORM_WRITE` in the same
   transaction, answer 503 on an audit failure, and are listed in ADR-012 §3. Test the race and the refusal.
5. **A M2:** HTTP-level tests that compile on both trees prove each answer change (F5 403→404, the company-access end,
   F4 503, the hr push 422, the added `PLATFORM_WRITE` events): old FAIL on `409f45e5`, new PASS.
6. **LOWs, all in this round:**
   - the platform-write audit is required, not optional (no silent skip); `record` asserts that a transaction is active;
   - `PlatformPersonPort.save` and the staff and role write ports are pinned by method, and the key is tied to the
     write; the adapter's public `save` and `findById` are removed;
   - the caller's own platform access checks that the user id is the token's identity;
   - refusal tests for staff add and Enter-company start;
   - the invitee adopt and create use SQL guards, and the scope they take is checked;
   - **account-existence signals:** the refusal text and code for "not found", "already a member" and "is Neovatus
     staff" are the same to a company admin, so they reveal nothing (the industry-standard no-oracle answer; Fable D-40
     condition 5);
   - the ADR-012 notes and the stale report sections are updated.
7. Before hand-back: the full user-service and org-service suites plus `:architecture-tests`.
Re-check: both reviewers (both said FIX). Reviewer A re-runs the tests. This is fix round 1 of at most 2.

## D-46 Review tiers instead of a second reviewer on every money/security lane — 2026-11-22 (old-Mac lead, Jabran approved in chat)
Retired 2026-12-09 (D-135).

**Jabran 2026-11-22:** "let go with your recommendation, but 2nd review based on the severity, not all time". Data: 25 review runs on four lanes today, 8 first reviews, 17 repeats (68%); all findings came from first reviews; the second reviewer found the AC418-BE HIGH and the R29b-5 MEDIUM. Rule in WORKFLOW "Review tiers": tier 2 (two reviewers, round 1 only) for books/isolation/auth/gate/large changes; tier 1 (one Opus, high on risk paths) for the rest; simulator check for App screens; no Sonnet second review; only the FIX reviewer re-checks; no re-stamp for clean rebases. **GATE-3 additions:** a `Review tier:` line the gate reads (one file allowed for tier 1), and keeping the other reviewer's stamp when later commits were reviewed by the first and touch none of its angle.

GATE-3 scope additions (D-45, from the old-Mac inbox item "D-46 review tiers"):
- (a) The gate reads the lane's `Review tier:` line and accepts one review file for tier 1.
- (b) It keeps the other reviewer's older stamp when the first reviewer reviewed (ACCEPT) every later commit and none
  of them touches the other reviewer's angle.
Together with item 4 (patch-identical rebase) these teach the gate the D-46 review tiers. Until then, RISK-flagged
lanes carry two gate-format files; AL-REST-APP keeps its running Sonnet seat for that reason.

## D-48 AL-REST-APP review round 1 and Jabran's three design answers — 2026-11-22
Reviews on `bb2aa051` (committed `b1b7560d`):
- **Opus:** FIX, 2 MEDIUM and 4 LOW; re-ran 52 tests, 0 failed.
- **Sonnet:** FIX, 2 MEDIUM and 8 LOW.
- Both: amounts, dates, the four languages, the approve flow, `expectedStep`, the three proposals and the
  `NeoApprovalSteps` API hold.
**Jabran 2026-11-22 (in chat):**
1. Keep the label "Owner's decisions" and add the date filter in this round.
2. The "1 of 2 approved" tag shows on payments and refunds too, on its own line on narrow phones (spec §4.6).
3. Follow the spec: wire "Why 2 approvals?" on payments and refunds, and move the stand-in count out of the badge
   tooltip into the Waiting-for-you list header (§4.7 tooltip unchanged).
Fix round 1, every item:
- `OWNER_OWN_NOT_ALLOWED` gets words on one-step (Standard) items, on journal, payment and refund detail and on the
  editor's "Post my own journal". This is the MEDIUM both reviewers found.
- An unclear payment or refund step matches by `byUserId`, as journals do (Opus M2).
- Report rows:
  - The Item column gets words for Owner-switch rows instead of raw `JOURNAL v4` (Sonnet M2).
  - Each kind has its own name, not "Other document".
  - Amounts show their currency.
  - The Reason column is never cut.
- Kind names are lower case mid-sentence; the spec §4.5/§9 wording returns (with the step number); the Owner's own
  list row keeps its "post it as Owner" note.
- Thin refund tests: `expectedStep` on the last step, a raced step, an unclear step and an Owner's own step. APP-7 is
  tested on its real editor-draft path.
- The CSV number and date format: check the BackEnd CSV, and say what it is in the report.
Re-check (WORKFLOW review tiers, D-46): each reviewer re-checks only its own findings. Opus re-runs the tests.

## D-47 Whole suite only before a phase goes to main — 2026-11-22 (Jabran in chat)
Retired 2026-12-09 (D-135).

**Jabran:** "whole suite only when full phase to merge to main; before merging to main, update it from main so we have all code". Rule in WORKFLOW "Gate scope": lane merges use the scoped gate (changed modules + dependents + architecture + money invariants); phase → main merges `main` into the phase first, then runs the whole suite. TEST-SCOPE-1 (new Mac) delivers the scoped gate; until then lane gates stay full.

## D-49 Who tests what: no reviewer re-runs; builder runs the gate's scope — 2026-11-22 (old-Mac lead; Jabran approved 1 and 3 in chat)
Retired 2026-12-09 (D-135).

Each change is tested once by its builder and once in combination by the gate. Reviewers stop re-running the builder's tests (they test only to prove a finding). Builders keep the full suites of touched services + architecture tests (insurance: a gate failure costs ~40–60 min; AC418-BE and B2b gate failures today came from tests outside the targeted set); after TEST-SCOPE-1 they run exactly the gate's scoped set. Gate scoped per lane (D-47). No stack/simulator on the test Mac while a gate runs. WORKFLOW "Who tests what".

## D-50 EMAIL-UNIQ-BE review round 1 — 2026-11-22
Opus (tier 1, high) on `bbca0748`: FIX, 1 MEDIUM and 3 LOW. V50, the partial index, the mapping and the invitations
hold.
Lead picks (rule 2):
1. **M1, option (a):** when two creates race for the same email they reuse the same provisioned identity id. The loser's
   `users_pkey` / `uq_users_idp_subject` collision now answers the same 409 "email taken", and a same-id race test
   proves it. Only those named constraints map; any other violation stays a 500.
2. **LOW 2:** the db-design duplicate query adds `AND btrim(email) <> ''`.
3. **LOW 3:** `findByEmailIgnoreCase` matches what the index sees (`lower(btrim(email))`), so an invite for a stored row
   with spaces finds the account instead of a 409. A test covers it.
Re-check: the same Opus, on its findings only (D-46).

## D-51 Speed rules: batch, flow test before review, brief check, check-first-don't-repeat — 2026-11-22 (Jabran in chat)
Retired 2026-12-09 (D-135).

Jabran approved the three process changes (bigger lanes merged in batches; simulator/flow test before review; Opus brief check before building) and added: "we must be smart, so we don't repeat; test only when needed, and ask each other, leads or sub-agents". WORKFLOW "Speed rules". Measured on the first Phase 4b and HR lanes against the Phase 4 MEASURE-1 baseline (build 28 %, review+fix 42 %, gate 19 %, waiting 12 %; 17 of 25 review runs repeats on 2026-11-22).

## D-53 One phase test plan, owned by the old-Mac lead — 2026-11-22 (Jabran in chat)
Retired 2026-12-09 (D-135).

Jabran: "one lead fully decides and plans where to test for the full phase; I might review; both follow in sequence". Owner: the old-Mac lead (test + integration Mac). First plan: `.review-channel/phase4-plan.md` (test points T1–T5, merge batches A/B, flow session, fix batch, phase gate, budgets). WORKFLOW Speed rules item 6.

Addendum (Jabran 2026-11-22): the plan covers the whole flow, not only tests: lanes, builders, branches and bases, order, tiers, batches, test points. File renamed `.review-channel/phase4-plan.md`.

## D-55 Phase 4 plan efficiency changes + phase review feeds the next plan — 2026-11-22 (Jabran approved)
1 GATE-3 rebase piece first; 2 two parallel testers by company in T4; 3 stream fixes from T4; 4 final BE + App gates in parallel; 5 old Mac uses gaps for non-Gradle work. Each phase ends with a one-page plan review whose changes go into the next phase plan. `.review-channel/phase4-plan.md` "Efficiency changes".

## D-57 Lanes and fixes by feature — 2026-11-22 (Jabran: "yes, if that is efficient")
Feature work as vertical lanes (one roadmap item = BE lane + App lane, one end-to-end flow test); fixes grouped by feature, not by QA round (small features joined; ≤ 3 retest fix lanes per repo); cross-cutting lanes separate and small. Why: QA-list fix lanes (B2a/B2b) mixed 5–6 features, which widened reviews and flow tests. `.review-channel/phase4-plan.md` "Lanes by feature".

## D-59 HR H1 open questions — 2026-11-22
**Jabran (in chat, "Yes, all three"):** OQ-4 (a) no End employment / HR-officer job-change request in H1 (H4 owns them; actions hidden); OQ-6 (a) ESS bank-account request fails closed in H1, the `auth_time` sign-in change is its own lane for his approval; OQ-A3 (a) hide Time/Leave/Pay tabs and cards until each area ships.
**Lead (recommendations, industry practice):** OQ-1 (a) narrow internal cost-centre read in accounts-service in BE-1 (lead checks no Phase 4/4b lane touches those files); OQ-2 (a) `shared/field-cipher` now, Accounts moves later in its own tier-2 lane with a compatibility test; OQ-3 (a) internal audit read by company + service + subject in BE-2; OQ-5 (a) payroll column grants in P0's first migration; OQ-7 (a) sensitive facts block with P1; OQ-A1 (a) reuse `features.hr`/`features.ess`, rule refuses v1 names; OQ-A2 (a) build missing components with their first screen; OQ-A4 (a) each App slice starts at its BE slice's lane-ready, merges after it.
**D-59 addendum (after the brief check):** Jabran: OQ-9 (a) attachments in H1 (optional document on HR bank changes and ESS change requests, 24 h purge of unlinked uploads); OQ-11 (a) non-bank pay-details fields are direct sensitive edits with reason and audit; only the bank account waits for a second person. Lead: OQ-8 (a) server derives job-change `kind`; OQ-10 (a) directory status Active · Ended · All; OQ-12 (a) probation and contract end on Overview.

## D-52 GATE-3a review round 1 — 2026-11-22
Two Opus seats (high; D-43):
- **BE `4621e84a`:** seat 1 FIX (1 MEDIUM parity, 2 LOW); seat 2 ACCEPT (7 LOW).
- **App `caeb1a60`:** seat 1 FIX (MEDIUM parity, 4 LOW); seat 2 FIX (**MEDIUM 1, a real bypass**: `commit_of` reads refs
  before short SHAs and `Range:` takes any name, so a fetched tag named like the short SHA can point at a forged chain
  that is patch-identical and passes; MEDIUM 2 parity; 6 LOW).
Lead decisions (rule 2), applied in both repos so the scripts match:
1. **The carry path takes full 40-hex SHAs only**, for both `Reviewed:` and `Range:`, resolved with
   `^{commit}`-checked object IDs and never as ref names. Port BE's `sha_of_text` and the `Range` regex to the App. Set
   `GIT_NO_REPLACE_OBJECTS=1` for the gate.
2. **Fail closed:** `set -o pipefail` in the carry code. An empty patch-id, an empty commit list or an empty lane-path
   list refuses the carry.
3. **One wording, using BE's:** the same messages, the same self-test names and the same five-condition list in both
   `verify.md` files. Correct App `verify.md:416`.
4. **App:**
   - a NUL-safe tail check (`-z`), so a path with a newline can't pass as a review file;
   - case folding in condition 3, as BE does;
   - an explicit check that the base is an ancestor of the head;
   - the after-NORMAL run on the carry branch.
5. **BE:** `patch-id` with `--root --no-color` (as the App has it).
6. **New self-tests in both repos:** merge refusal, base not an ancestor of head, no commits, mode-bit change, short
   SHA refused, tag or ref name refused, empty patch-id refused. Each must fail on the round-1 head.
7. **Rows, not this lane:**
   - the App hook re-running `--reviews` with the remote copy (GATE-3 G2);
   - rule 3 being path-only, so a semantic merge break can pass (by design; GATE-3a only skips re-stamps, while
     builders and the gate still run the tests);
   - `$range` resolved twice (pre-existing, fails closed).
Re-check: both seats, on their own findings.

## D-61 Accounts independent on the new Mac (trial from Phase 4b) — 2026-11-22 (Jabran: "yes, let's try this and see how it works")
Retired 2026-12-09 (D-135).

From Accounts 4b (after the Phase 4 PR): the **new-Mac lead** runs Accounts end to end from the phase plan the old-Mac lead writes and Jabran reviews: briefs, builders, reviewers, **its own scoped gates and fast-forward merges into the Accounts phase branch** (one gate at a time, no builder during a gate; 16 GB). It asks the old Mac only for: simulator/flow sessions (batched per Accounts feature, scheduled in the plan, run on the old Mac's 36 GB), changes to shared code (shared libraries, user/org/auth services, gate scripts, migrations others depend on), decisions, and the phase → `main` merge. The **old-Mac lead** runs HR & Payroll end to end, the simulator sessions for both, and every phase → `main` merge (merge `main` in, whole suite, MERGE verdict).
**Measured** (MEASURE-1, per lane): new-Mac gate minutes and swap use, queue waiting for simulator slots, cross-module conflicts found at phase → `main`. **Check-in after the first 4b batch** (2–3 lanes): keep, shift more to the new Mac (e.g. small simulator checks), or shift back.
**D-61 addendum (shared platform lanes in 4b):** PLAT-A/B/C and RT-3 are shared platform code (they serve HR too). The new Mac builds them; the old Mac provides the second review seat (a fresh Opus started on the old Mac, brief + diff only) and gates and merges them as integrator. Accounts-only 4b lanes (DIM-RULES, SPREAD, ALC, BUD) the new Mac gates and merges itself.

## D-63 Principles first, measure cost and first-pass, prune rules — 2026-11-22 (Jabran: "Yes", after the self-improving-agents tips)
`docs/PRINCIPLES.md` (8 principles, one page) is read first and linked from every brief; WORKFLOW rules become examples of them. MEASURE-1 adds cost per lane and first-pass gate. Each phase review marks every rule added in the phase keep / change / drop and removes dropped ones.

## D-65 Fewer sub-agents where a hand-off costs more than it gives (trial from 4b / HR H1) — 2026-11-22 (Jabran: "if it makes us efficient for development and limits")
Retired 2026-12-09 (D-135).

After Anthropic's "single agent vs subagents" guidance. **Keep sub-agents** for reviewers (independence: brief + diff only), builders (large context) and parallel testers. **Fold:** (1) fix rounds **resume the same builder** (SendMessage) instead of a new one; (2) small planning tasks (merging step lists, verdicts, plan edits, ≤ 3 files to read) are done by the lead directly; (3) re-stamps after clean rebases go away with GATE-3a. Measured with D-63 (cost per lane, first-pass gate); a fold whose numbers get worse is undone at the phase review.

## D-67 Agents report brief gaps in every hand-back — 2026-11-22 (Jabran: "Yes add")
Folded into the workflow page 2026-12-09 (D-135).

Closes the "easy feedback" tip: every builder, reviewer and tester hand-back ends with "Brief: unclear or missing — …" or "none". Leads log them per lane (Timeline) and, at the phase review, fix the brief template and the brief check for gaps that repeat.

## D-69 Automate what repeats; simulator for first looks and real-device behaviour — 2026-11-22 (Jabran: "yes")
Folded into the workflow page 2026-12-09 (D-135).

Every simulator FAIL becomes an automated test in its fix lane; every feature lane ships a Compose UI test for its main flow; simulator sessions keep only first looks, device behaviour, wording and feel (covered steps dropped, backend-only steps via API); end-to-end trial (e.g. Maestro) for the main money flows after Phase 4, spike first, in the 4b plan. WORKFLOW "Automate what repeats", PRINCIPLES 4.

## D-54 T4 fix lanes start before the weekly reset (Jabran) — 2026-11-22
Weekly usage reached 90 % (the stop line) at 18:40. **Jabran (in chat): "Start fixes now".**
- The T4 retest fix lanes start as failures arrive: by feature, at most 3 per repo (D-57), each with a reproducing
  automated test first (D-69).
- Each lane gets one builder and one review at default effort; tier 2 only where the fix touches books or isolation.
- Nothing else new starts before Mon 2026-11-24 15:00, including GATE-3, TEST-SCOPE-1, DOCS-2c and 4b.

## D-71 Usage at 90 %: Phase 4 fix lanes only, until the reset — 2026-11-22 ~19:00 (Jabran: "Start fixes now", on the new Mac)
Weekly all-models usage 90 % (reset **Tue 24 Nov 15:00**, not Monday). Exception to the 90 % "start nothing new" rule: the T4 fix lanes start as FAILs arrive (≤ 3 per repo, one builder + one review each, default effort, reproducing test first). Nothing else new before the reset (no HR H1, no 4b, no other reviews). At 92 % both Macs finish the current step, write handoffs and stop. The running T4 testers (Sonnet) finish.

## D-56 Full plan usage allowed; replaces the 90 % / 92 % stop (D-71 widened) — 2026-11-22 ~19:20 (Jabran, on the new Mac: "i think we can use full usage in as that my pernsonal subscrption")
Folded into the workflow page 2026-12-09 (D-135).

- The plan is Jabran's own subscription, so both Macs may use it fully (weekly and 5-hour).
- Jabran, follow-up: "at lteast 99% should be used". New work may start until **99 %**. At **99 %** both Macs start nothing new, finish the current step, write handoffs and stop (the handoff fits in the last 1 %).
- So the D-71 hold ends: the queue resumes now — T4 fix lanes first, then GATE-3 remainder, TEST-SCOPE-1, DOCS-2c; 4b after Jabran reviews `phase4b-plan.md`.
- Unchanged: effort rules (D-44), review tiers (D-46), no new Fable (D-43), one Gradle job per repo lock.

## D-58 T4 OBS-2: the Excel template comes as .xlsx — 2026-11-22 ~19:40 (Jabran, chat: "Excel gets .xlsx")
- The spec (`accounts-ob-import.md` §2.1) said the template is always CSV, so OBS-2 matched the spec. Jabran chose: when Excel is chosen, the template is `.xlsx` with the same columns.
- So OB-IMPORT becomes a pair: `phase/4-b2-fix-ob-import-be` (new `template.xlsx`, reusing `XlsxExportWriter`) and `phase/4-b2-fix-ob-import-app` (the template follows the format, plus the G6 "Held out offers re-entry" check). Tier 1 each; reproducing test first (D-69). The briefs are in each worktree under `docs/agents/t4-fix-ob-import/`. A fresh Opus checks the briefs first (D-51).

## D-60 TEST-SCOPE-1 flows = Gradle flow tests only — 2026-11-22 ~20:00 (Jabran, chat: "Gradle flow tests only (Recommended)")
"Flow" in Jabran's "target & affected services & flow" means the flow and integration tests inside each affected Gradle module. The `*-acceptance.sh` stack scripts are not added to the scoped gate; they stay at phase → main and the T sessions. The brief check's 11 other corrections are the lead's (brief "Lead corrections").

## D-73 Seam tests: strict fakes, contract tests, four-language size tests — 2026-11-22 (Jabran: "yes, if it adds value and reduces time")
Today's 4 escaped bugs were all seam bugs (wrong data across a flow, role path, release flag, file type); money rules are well covered by unit/integration tests. Add, don't swap: (1) **STRICT-FAKES-APP** lane first in 4b (the App's shared fake backend validates like the real API); (2) **contract tests** per new/changed endpoint in every 4b and HR brief; (3) **four-language size tests** (en, nb, sv, da) for every new/changed screen. Each prevents a bug class that cost a fix lane + gate + retest (~2–4 h per bug).

## D-75 Simulator personas + accessibility pass; AXe in the E2E spike — 2026-11-22 (Jabran: "yes add")
From the open-source "mobile-agent-testers" template: tester sessions use personas (device × language × text size × dark mode) and an accessibility check per screen; AXe is trialled beside Maestro in the 4b E2E spike (must see Compose Multiplatform iOS screens); run locally, no GitHub Actions. WORKFLOW rule; `phase4b-plan.md`; T4 short retest.

## D-62 TEST-SCOPE-1: the bar for the cross-module read scan — 2026-11-22 ~22:45 (lead; both seats asked in round 2)
- The scan must catch **every natural code form** of a read outside the project's own folder, and anything unsure is FULL:
  - relative and absolute paths, walk-ups, `user.dir` and `PWD`, NIO `resolveSibling`, `Path.of(".")` and `Paths.get(".")`;
  - bare literals naming another project's folder or a repo-root folder;
  - reads in files outside `src/`, and non-text files.
- **Files that hold a `KNOWN_READS` line or an allowed build line are pinned by blob sha.** Any change to such a file is FULL until the table is updated (a reviewed gate change).
- **Deliberate evasion is out of scope** for the scan: hand-split strings, building names from parts. The guards for that are the two reviews every gate and test change gets, `:architecture-tests` on every range, and the whole suite at phase → main. `verify.md` states this limit.
- The same bar applies to the App lane's import scan.

## D-64 T4 R-AL: AL-P6, P7 and O3 are by design; SR-L4 applies to every proposal — 2026-11-22 ~23:10 (Jabran, chat: "Same rule for all")
- **AL-P6/P7:** AL-6 `KEEP_LATER_STEP`. Kystgruppe has 3 payment approvers, so Kari acting for Ola at step 2 would leave nobody for step 3. Ola does step 2 directly.
- **AL-O3:** SR-L4. The proposer can't confirm, and the named person and their stand-in in force can't confirm either. The ways out: end the stand-in, a 4th CONFIRM holder, withdraw, or the 14-day expiry.
- **Jabran:** a switch-only proposal also follows SR-L4. There is no exemption.
- No fix lane. The old Mac fixes the T4 plan's expected lines.
- **Rows for after Phase 4** (both repos):
  - the KEEP_LATER words name the person when acting as a stand-in;
  - `canConfirm` on every proposal view, plus a "nobody can confirm" message with the ways out for a non-Owner proposer.

## D-77 GATE-3 remainder is its own phase, between the workflow review and the parallel streams — 2026-11-24 (Jabran)
"Move it to the next phase, and we'll see its own phase before doing the parallel." GATE-3's remainder (bash gate/hook scripts; developer tooling, not shipped) leaves Phase 4. Order: Phase 4 → `main` → workflow review → GATE-3 phase (own branch from `main`, merged back) → 4b + HR in parallel from a `main` with the finished gate. Includes porting the BE gate-v3 dispatcher to the App (the App still reads each worktree's own `.githooks/pre-push`).

## D-79 Phase and process reviews are independent too — 2026-11-24 (Jabran: "it should be independent review, as an independent review finds more")
Every phase review (and the workflow review) gets an **independent** reviewer: a fresh Opus that reads only the raw sources (verdicts, ledger, escaped defects, decisions, review files), never the lead's draft or conclusions, and makes its own calls (top problems, keep/change/drop per rule, what the author is likely to miss). The lead compares both; every disagreement goes to Jabran. Same hooks on both Macs (Jabran): each lead installs from the `phase/<N>` tip in its own checkout.

## D-81 Workflow v2 direction — 2026-11-24 (Jabran, workflow review)
Retired 2026-12-09 (D-135).

Jabran: "a lot of review is unnecessary and multiple; our briefs and builders are not efficient, reviewers and testers find findings all the time; we have made it complex."
- **Branches:** `main` → one branch per module phase (`accounts/phase-<x>`, `hr/phase-<x>`). Work goes straight into the phase branch when one builder works per repo; batch branches (`<module>/<x>-<batch>`) only for parallel work, deleted at merge. Phase complete → whole-phase review (by feature, BE + App together, like the Phase 4 seam reviews) → fixes → whole suite → PR to `main` (merge commit).
- **Batch = the unit:** one feature part, both repos, full flow: brief → builder discovery + plan → plan check → build (BE first, then App) → tests → flow test → one review of the batch (BE + App together) → fix → merge into the phase.
- **Brief = a frame, not a fence:** goal, principles, rules, checklist, Definition of Done, links to the project standards; "not a limit" clause: follow the standards, reuse, no duplication, no departure from the architecture; the standard wins over the brief.
- **Every agent owns the flow** (builder, reviewer, tester): looks end to end, decides within the standards, records "decisions I took" and "found outside the brief"; money rules, product scope and the BE↔App contract go to the lead.
- **Discovery is the builder's first step** (same agent builds and fixes); the lead writes the brief and checks the plan.
- **Definition of Done incl. tests for all cases**, not only success: refusals, edge values, rights/company, repeats/races, contract (missing/empty fields), screens (UI flow, sizes in en/nb/sv/da); a test table first; a missing case is a finding.
- **Review:** own end-to-end pass first, then a verdict on each builder decision; checks the test table.
- **Builders read both repos, write only their own** (changes the 2026-11-10 rule's read side; write side unchanged).
Draft: `docs/process/workflow-v2-draft.md` + `docs/templates/`. Replaces WORKFLOW.md after the independent check and Jabran's approval. Phase 4 merged to `main` the same day; seam findings = the first phase run this way (SEAM-FIX).
- **Addendum (Jabran, same day):** (1) branches `<module>/<feature>` (simple, one PR) or `<module>/<feature>/feature` + `<module>/<feature>/<flow>` (split); cross-module work is owned by the module whose user flow it delivers, shared work under `core/`. (2) Fixes after a review or test go to **one fixer per repo** (the builder, resumed), not one agent per finding or flow. (3) **One reviewer: Fable at high effort** for books, money, isolation, auth and gate work ("only one fable with high is enough"); Opus otherwise. This replaces the second, different reviewer of the 2026-11-20 guardrails and D-46 tier 2.
- **Addendum 2 (Jabran, same day):** Phase 4 findings are fixed directly (light v2: no brief check, no plan stop); the full v2 trial runs on the first real features. **No hooks for feature branches** ("why we need that, when we already have done the testing?"): `main` stays hook-protected, the lead gates every merge, the whole suite runs before every PR to `main`; `core/gate-branches` and the GATE-3 hook work are dropped; the leftover-branch check is a line on the lead's close checklist.
- **Addendum 3 (Jabran, same day, speed):** builders and fixers run only the tests they wrote or changed plus a compile; the lead's gate runs scoped before each merge and the whole suite once before `main`. (Today two fixers lost ~65 min to full runs.)
- **Addendum 4 (Jabran, same day):** ADR-028 accepted (HR doesn't wait for the module split: `features.hr` package under a border test, moved later). Documents get no review rounds of their own (written with the work; ADRs: one optional check for big decisions, never a second round). Speed rules in v2 §6b: one review round, outside findings only for the same bug in the same area, time box per job, parallel by default.
- **Addendum 5 (Jabran, same day):** the whole suite runs only for full module features, never for fixes, and only after asking Jabran ("you should ask me when the run full").
- **Addendum 6 (Jabran, same day): a flow has three stages:** (1) brief (goal, rules, Definition of Done); (2) the builder discovers and implements the flow end to end with its tests and runs them; (3) review of the code, screen tests and simulator test → fixes → review again → approved → merged. No separate plan check by the lead.
- **Addendum 7 (Jabran, same day):** stage 2 = the builder discovers, plans, implements and tests the flow it implemented. Stage 3 = review and test → the lead sets the goal again (a fix brief from the findings) → a **new builder** implements the fixes → review of the fixes → approved → merged. Replaces "one fixer per repo, the builder resumed".
- **Addendum 8 (Jabran, same day):** after the new builder's fixes: **review and test again** (code review, screen tests, simulator), repeat until approved; then merge.
- **Addendum 9 (Jabran, same day):** every flow and feature review is **one Opus 5.5 at high effort** ("it covers the same"); Fable only when Jabran asks. Replaces "Fable high for books, money, isolation, auth".
- **Addendum 10 (Jabran, same day):** fixes go to the **same builder** (resumed); it re-checks the Definition of Done and writes per finding how it was missed and why (DoD line, brief gap, wrong assumption). The lead counts these to fix the brief template and the DoD where they repeat.
- **Addendum 11 (Jabran, same day):** the gate runs **once per feature**, not per flow ("it's for the features"): a reviewed and tested flow merges into its feature branch without a gate run; the scoped gate runs before the feature's PR to `main`; whole suite only on Jabran's yes. Accounts test sub-units per flow: not needed (gate is per feature).
- **ADR-025 amendment (Jabran 2026-11-24):** three services (`realtime-service` first, `notification-service`, `push-service` later); the stream carries only the person's own events (+ optional coarse module ping); no per-record topics, contracts or snapshots for now; build the SSE base now as `core/realtime`.
- **Addendum 12 (Jabran, same day): re-review rule, no loops:** MEDIUM/LOW fixes need no re-review (tests prove them); only a HIGH gets one re-check of that fix; a failed re-check stops for the lead/Jabran; never a third review.

## D-82 Dimension rules: system-built lines and opening balances — 2026-11-25 (Jabran)
Jabran: "Match the industry standard; we just always follow the industry standards."
- **Q1 system-built lines (flow 2, `post-with-rules`):** as SAP document splitting and Dynamics 365 / Business Central do, lines the posting builds itself **take the dimension from the document they come from** before the REQUIRED check:
  - the **VAT line** takes the values of the item line it is calculated from;
  - the **receivable/payable control line** and the **bank line** take a value when all item lines share it; when the lines differ, the value stays empty (proportional splitting is a later row);
  - **rounding**, and any line with no clear source, are exempt from REQUIRED;
  - lines sent by **producing modules** (Payroll and others) are checked like person lines; they send explicit values and read the rules ahead (ADR-021 D4, D6).
- **Q2 opening balances:** opening-balance journals, SIE opening and opening-items imports follow REQUIRED like any new posting (they are normal postings in the reference ERPs).
- **Standing rule:** where a product rule has an established industry practice, NeoERP follows it; the lead names the reference systems in the proposal. On the accountant review list before go-live.
- **Simulator driver (Jabran 2026-11-25):** install **AXe** (`brew install cameroncooke/axe/axe`) at the next simulator session and run a 30-min spike (D-75): can it find and tap our Compose iOS screens by accessibility label? Yes → AXe is the standard tester tool (replayable steps, accessibility checks); no → list the labels the App must add. The coordinate-based iOS Simulator tool stays for first looks. Reason: tonight's flow-1 session was blocked because this session had no simulator tool.
  - **AXe first look (2026-11-25, AXe 2.1.1 installed):** on the App's sign-in screen (iPad Pro 13, debug build, stack down) `axe describe-ui` saw 90 elements, 48 labelled, buttons as real Buttons with their text; `axe tap --label "Try again"` worked. Left for the next simulator session: typing into fields, the dimension-rules matrix and dialogs, and which unlabelled elements matter.
- **Automated accessibility checks (Jabran 2026-11-25):** first flow of `core/design-system`: `core/design-system/a11y-checks`: the size-test harness checks on every screen it renders (all 4 languages): every clickable element has a label; toggles and choice buttons expose their selected state; touch targets ≥ 44 pt. Found by the flow-1 simulator test (unlabelled row checkboxes and Reason field, no selected state on Required/Optional/Not used, 30-pt menu items). The simulator then keeps only feel and look, real fonts at large text, the real flow once.
  - **a11y-checks scope (Jabran OK, same night):** all screens the harness renders, with a ratchet (today's gaps on a baseline list that may only shrink; new or changed screens must pass; a builder touching a screen fixes its listed gaps). Five checks: (1) labels on clickables; (2) selected state on toggles/choices; (3) touch targets ≥ 44 pt; (4) every interactive element has a `testTag` unique on its screen (iOS accessibility identifier, so AXe taps by id, not label or coordinates); (5) required-field `*` shown ⇔ announced as required. Plus one "required fields" case in each form's UI test (a `*` field blocks saving when empty; a field without `*` doesn't; the rule comes from the backend per ADR-027).
- **Flow-lead trial on the old Mac (Jabran 2026-11-25):** two flow-lead sessions started by the module lead: `realtime-lead` (`core/realtime`, flow `actions` first, brief `.review-channel/brief-core-realtime-actions.md`) and `design-system-lead` (`core/design-system`, flow `a11y-checks` first, brief `.review-channel/brief-core-design-system-a11y-checks.md`). Feature branches `core/realtime/feature` (BE + App) and `core/design-system/feature` (App) cut from `main`. Flow leads run steps 2–6 with their own sub-agents and escalate only money, scope, approved-design or contract questions; the module lead gates and merges. Measured in `v2-trial-measures.md`.
- **Finding validity (Jabran 2026-11-25):** reviewers mark findings CONFIRMED (with proof) or PLAUSIBLE and report nothing without a concrete failure; only CONFIRMED HIGH/MEDIUM block; the builder proves each finding with a failing test first or answers "not valid, because …" with evidence; the reviewer accepts or answers once; then the lead decides. The lead counts invalid findings per reviewer.
- **`core/design-system` flow order (Jabran 2026-11-25):** a11y-checks → contracts → **module** (new: ADR-028 M0 resources spike on iOS/Android/desktop, then `:core:resources`, `:core` and `:designsystem` as Gradle modules, moved once by the same flow lead after the design system is clean) → android-state → window-class → layouts-focus. HR's first App flow is created as `:feature:hr` once `:core` and `:designsystem` exist (ADR-028).
- **Gate on request only (Jabran 2026-11-25):** no gate run per flow; at a feature's end the default is the feature review + builders' own tests; the scoped gate, the whole suite and any gate-script edit happen only when Jabran says yes (the lead asks, with the reason).
- **Feature-end notes for `core/realtime`** (for Jabran's gate decision): BE `risk-check.sh` KNOWN_FILES pins for `AccountsServiceContextTest.kt` and `ExportJobCheckingStateTest.kt` need new blob ids (the actions flow changed both, twice); migration accounts V81 vs `accounts/dimension-rules` V80: renumber whichever reaches `main` second; gate scope would be FULL (Gradle files changed).
- **`core/mock-backend` (Jabran 2026-11-25):** App UI tests inject a **mock data source** at the lowest layer that serves JSON per endpoint and scenario (success from the BE contract examples, empty, explicit `null`, unknown enum, error codes; strict refusals), so the real data layer through the UI is tested; new UI tests use it, repository mocks are removed per area. Own flow lead `mock-backend-lead`; flow 1 `data-source` moves approval limits and journals. Term: mock, not fake.
- **Dev DB passwords (Jabran 2026-11-25: "you append please"):** six random lines (`REALTIME_*`, `HR_*`, `PAYROLL_*` DB and Flyway passwords) appended unread to the BackEnd `.env` on `core/realtime/feature` (833cba2); they reach `main` with that feature.
- **Feature-end notes for `core/mock-backend`** (for Jabran's gate decision): two new BE KNOWN_FILES `full|` pins for `accounts-service/.../support/examples/ContractExamples.kt` (blob now bd96b702… after be-examples-2) and `user-service/.../support/ContractExamples.kt` (rows in `handback-be-examples.md`); fixture changes route to the full suite in risk-check.
- **More feature-end notes for `core/realtime`** (hub): risk-check pins `AuthProductionSecretValidator.kt`, `AccountsServiceContextTest.kt` (re-check blobs); `gateway-route-check.sh` §3: `/api/internal/accounts/events` and `.../events/ack` must stay unrouted (optional §2 for `/api/stream`); accounts V82 after V81 (V80 dimension-rules); realtime V1 new DB; deploy accounts V82 + realtime-service together; auth needs the `neoerp-realtime-service` client secret in prod-like settings; feature review should look at the new FrozenTenantBaselines sets (StreamCursorStore, StreamSlotStore, OwnCompaniesClient).
- **Feature-end notes for `core/design-system`** (a11y-checks, gate files changed, for Jabran's yes): new `scripts/a11y-baseline-check.sh`; `scripts/risk-check.sh` (baseline growth or malformed → RISK; A11yChecks/A11yBaseline are gate files); `scripts/risk-check-test.sh` (+12 cases); `composeApp/src/jvmTest/a11y-baseline/` (12 .tsv + README); `composeApp/build.gradle.kts` (baseline folder as test input, `-Pa11y.baseline=update`). The range is RISK (NeoForm.kt + gate files). Baseline: tag 350 lines/990 gaps, target 84/264, label 78/171, tagDuplicate 13/13, required 6/6, state 0. Money-adjacent follow-up: an empty invoice/bill line tax code is starred but does not block submit: check whether the BE refuses it.
- **Feature-end note for `core/mock-backend`:** `verify-test-floor.txt` may need rows for 5 new App test classes (listed in `handback-move-areas.md`); gate file, Jabran's yes.

## D-84 Dimension rules: feature-review MEDIUMs decided by the industry standard — 2026-11-25 (new-Mac lead, under D-82's standing rule)
- **M1, credit/debit notes against an invoice/bill:** as in Dynamics 365/BC and SAP, a credit memo created from an invoice **prefills each line's dimensions from the invoice line, and the person may change them** before posting; mandatory checks then apply. So the CN/DN lines against an invoice/bill get editable dimension values (the request carries them per line; the copied value is the default). Not a reversal-style exemption.
- **M2, SIE opening import:** the preview runs **the same REQUIRED/NOT_ALLOWED check as confirm** and lists each account and dimension missing, before anything is posted (standard import validation). The person can pick **one value per required dimension for the opening lines** in the import (prefilled from the branch default where there is one), or fix the rule first; confirm never refuses what the preview showed as clean.
- **M3, accrual/prepayment dialog:** follows the same order as every manual line (explicit → header → branch default → null) and shows the account's rule (Required hint) through the shared helper.
- **L7, a receipt or payment that clears exactly one invoice/bill:** its control line takes the cleared document's shared values (one source, as for refunds, D-82); several sources stay the clearing/splitting backlog row.
Reason: Jabran's standing rule (D-82) to follow the industry standard; each is a real case that blocks the person or misreports by dimension.
- **Merge order (2026-11-25):** `accounts/dimension-rules` reaches `main` first (accounts V80/V81, user V52, org V42); `core/realtime` renumbers its accounts V81/V82 → V82/V83 before its PR.
- **Feature-end notes for `core/design-system`** (contracts, gate files for Jabran's yes): `scripts/risk-check.sh` (width-read glob; growth or malformed → RISK), `scripts/risk-check-test.sh`, new `scripts/width-read-baseline-check.sh`, buildrules `WidthReadRuleTest`, `SentenceCaseRuleTest`, `RigCssBreakpointsTest`, `composeApp/build.gradle.kts` (test inputs), `docs/operations/verify.md` rows; width-read baseline 24 lines in 15 files; a11y baseline +8 lines (2 new scenes); range RISK.

## D-85 Three answers — 2026-11-25 (Jabran: "yes" to each recommendation)
1. **`core/design-system` order:** `android-state` is the next flow; `module` moves to a quiet window (when few App flows are open, so the move does not conflict with them). New order: a11y-checks → contracts → **android-state** → module (quiet window) → window-class → layouts-focus.
2. **Journals tests (`core/mock-backend`):** stop after 5A. be-examples-3, 5B and 5C are not built now; the remaining journals tests move to the JSON mock data source **when a flow touches them** (DoD rule already says new UI tests use it). The feature goes to its feature review and then its PR.
3. **Wide screens ≥ 1920:** the split: lists and tables use the full width; forms and detail pages cap at ~1200–1440 and centre. Built in `layouts-focus` (page-type contracts), tested at 1920 and 2560. Closes the backlog question "How wide pages behave above 1200".

## D-86 Cost rules — 2026-11-25 (Jabran, at 40 % of the weekly limit)
Folded into the workflow page 2026-12-09 (D-135).

- **Mechanical fixes and fully decided mechanical flows → Sonnet** (e.g. JSON example files, renames, LOW/MEDIUM fixes with a clear fix brief). Opus stays for discovery, money, security and design-heavy work. Amends Addendum 10 (same builder) for mechanical fixes: a fresh Sonnet builder with a short fix brief is fine.
- **No session or agent grows past ~50 % context:** before that, compact (with a keep line) or hand the rest to a new agent/session with a short brief. Applies to the leads, flow leads, builders and testers.
- **Feature-end notes for `core/design-system`** (android-state, gate files for Jabran's yes): buildrules `RememberedViewModelRuleTest`, `AndroidConfigChangesRuleTest`, the remembered-VM baseline in `composeApp/src/jvmTest/resources/buildrules/`, `composeApp/build.gradle.kts`, `docs/operations/verify.md` rows; no scripts changed.

## D-87 The done list: verify at every step — 2026-11-25 (Jabran)
Folded into the workflow page 2026-12-09 (D-135).

Jabran: discovery and the plan didn't define what done means; steps pass on the last one's word "without actually checking and verifying"; "it might come from memory". **Each flow keeps one open done list** (`docs/agents/<feature>/done.md`, template `docs/templates/done.md`) from the brief to the merge. Every step **verifies** (not just checks) the rows it inherits before it adds its own: re-read the file, open the test and confirm it proves the row, run it, look at the screen; evidence from that step's own run, never from memory, a summary or an earlier hand-back. **The list is open inside the scope of the Definition of Done** (Jabran, same day): anyone adds rows in their own words for what the flow's goal and DoD need; what is found outside the scope edges goes under "Outside the scope" (reported or backlog, not built here). The lead checks the plan rows before the build and spot-checks two rows before merging. Evidence from this week: dimension-rules' 3 feature-review MEDIUMs were callers no plan listed; realtime removal cost 3 simulator rounds with no test on the real BE answers; design-system contracts' test scenes filtered every a11y fault and the review didn't see it. Applies from tonight's flows (android-state review, realtime feature review, dimension-rules check). Templates changed: brief, review, tester, workflow v2 §5.

## D-88 New Mac: one flow at a time, steps in order — 2026-11-25 (Jabran)
Retired 2026-12-09 (D-135).

- The new Mac works on **one flow at a time** and follows the steps without overlap: BE builds and publishes the whole contract with its examples, its done list verified (fresh evidence) → App builds and verifies its done list → **one Opus high review of BE + App together** (the critical review: the bugs sit at the seams) + screen tests + **the simulator test on the new Mac** → fix (Sonnet if mechanical; re-check only after a HIGH) → merge into the feature → next flow. No separate BE-only review.
- **When the mock backend is on `main`** (`core/mock-backend`, waiting for its PR), the App no longer waits for the BE to be built: the BE publishes the contract and examples first, the App builds against them on the JSON mock data source while the BE builds the internals, and the combined review + simulator run when both are done. Still one flow at a time.
- Old Mac unchanged: features in parallel through flow leads, each flow in the same step order; integration and gate questions stay with the old-Mac lead.

## D-89 One session per flow; every stage by a sub-agent — 2026-11-25 (Jabran: "yes")
Retired 2026-12-09 (D-135).

- **Module lead** (new-Mac lead on the new Mac; old-Mac lead for `core/*`): writes the brief, starts **one fresh flow-lead session per flow**, answers scope/money/contract questions. Does not build, review or test. Features reach `main` through the old-Mac lead (integration, gate questions to Jabran).
- **Flow-lead session (one per flow, new each time):** runs every stage with **sub-agents**: BE builder → App builder (or in parallel once the mock backend is on `main`, D-88) → one combined Opus high reviewer + tester (Opus medium for new screens, Sonnet for re-tests) → fixer (Sonnet if mechanical). Between stages it **verifies the done-list rows itself** (D-87). Merges the flow into the feature branch, writes its measures line, then **ends** (archived). It never writes code, reviews or tests itself.
- **Sub-agents:** one stage each, fresh, right model; no carry-over between stages.
- **Transition:** the three old-Mac flow leads (realtime, design-system, mock-backend: one session per feature today) finish the flow in hand; the next flow gets a fresh session. The new-Mac lead starts one flow-lead session at a time (D-88).
- Why: each flow starts clean, leads stay small (D-86), and each stage is a fresh agent that verifies rather than remembers.
- **D-89 addendum (Jabran, same day): every stage is a new agent**, including build: the planner (Opus, discovery + plan, both repos read) and the builder (new; Sonnet when the plan decides everything, Opus for money/security/design-heavy) are separate. The plan and done list must be complete enough to build from; a builder that finds a gap stops and reports (counted like a brief gap). Table in workflow v2 §5.

## D-90 Spreading flow 1 planner questions Q1–Q6 + legal additions — 2026-11-25 (Jabran: "Yes", after the industry and legal checks)
Checked by two research agents (vendor docs: BC `DeferralUtilities.CalculateStraightline`, NetSuite amortization, IFRS 15; law: NO bokføringsforskriften §5-12, SE BFL ch.5/7, DK bogføringsloven 2022, PK Companies Act s.220 / ITO s.24, IAS 1/8).
- **Q1:** Equal + "From the start date" = BC Straight-line: first period pro-rated by days, middle periods amount/N, an extra period N+1 takes the remainder; **nearest-cent rounding** (12 000 over 12 from 15 Jan: Jan 548,39 … Jan next year 451,61). The 1–120 cap is on the chosen periods; the remainder period may make 121 journals.
- **Q2:** opening-balance cap on the **remaining (unreleased)** amount of opening-balance schedules only, signed by kind, ≤ the account's ledger balance at the end of the go-live date. Period-end reconciliation of all schedules to the GL stays in flow 2 (§4.6).
- **Q3:** pack defaults NO **1749** / 2965, SE 1790 / 2970, DK 6390 / 8070 (to confirm against the ERST chart in ERP-Q1), PK "Prepayments" / "Deferred income".
- **Q4:** "Needs you" = computed flag + count; the notification goes to the backlog (ADR-025 not landed). **Q5:** Spreading link in the Journals card after Recurring journals. **Q6:** bill-line cap = line net in base; non-deductible VAT not spread (R-12/R-13).
- **Added to flow 1:** opening-balance source gets the old-system voucher number + an attachment; approved schedules, versions, snapshots and runs never hard-deleted (≥ 10 years: PK 10, SE 7, NO/DK 5); user-guide + developer page describe the job (methods, rounding, posting date, closed periods); an impersonated (Enter-company) session can never approve; spec §6 and R-12 state the start-date rounding and the extra period.
- **D-90 addendum (Jabran "Ok", same day, builder plan gap):** Equal + "From the start date" + Ends "On a date" = NetSuite "straight-line, prorate first & last period": first and last periods pro-rated by days, whole periods between equal, the last period takes the remainder; **nearest-cent rounding** (as Q1). No extra period. "By days" remains the exact day split over the whole term.

## D-91 Spreading flow 1 builder gaps G1–G8 — 2026-11-25 (lead, after the industry + legal check; Jabran's rule: the lead decides what the check resolves)
Sources: BC deferral templates (learn.microsoft.com finance-how-defer-revenue-expenses), NetSuite amortization templates, BC dimension posting errors (finance-troubleshooting-correcting-dimensions), ERST standardkontoplan "indirekte" mapping, NO SAF-T 1.30 grouping codes (KPMG, Skatteetaten), SIE 4C (#KPTYP optional).
- **G1 (lead):** refuse a source line on a balance-sheet account other than the schedule's balance account; source lines are on a P&L account or on the schedule's own balance account (BC, NetSuite). The refusal names the route: "Move it to {1749} with a journal first, or pick {1790} as the balance account." Contract change (new refusal detail).
- **G2/G3/G6 (lead, earlier):** SOURCE_KIND/NOT_NORMAL_LINE; base amount only (spec §1); unlinked evidence purge reuses an existing purge or goes to the backlog.
- **G5 (lead):** make the Lahore demo books LIVE in the seed if no test depends on READY; else a PKR case in another live PK demo company.
- **G7/G8 (lead):** own-chart defaults: NO 1749 (added to the NO pack in V85 with its SAF-T 1.30 grouping code) / 2965; SE 1790 / 2970; DK 1790 / 2970 (standard refs 6390 / 8070, ERST allows indirect mapping); PK 1790 / 2970 (Prepayments is a header). Every NO pack account must carry a SAF-T 1.30 grouping code (check).
- **G4 → Jabran** (changes the approved spec R-9).
- **D-91 G4 (Jabran "Yes", same day):** after approval, a dimension the account no longer takes (NOT ALLOWED) or a newly REQUIRED one makes the period run FAILED with "Needs you"; the person fixes the schedule by a logged change and posts again (approval again only if amount or accounts change). The job never drops or fills a value by itself (BC "No Code"/"Code Mandatory" posting errors; D-82). Spec R-9's "dropped, never refused" applies only at creation (the balance line may leave out values its account doesn't take, shown in the preview).

## D-92 New Mac: work in Jabran's checkouts, not worktrees — 2026-11-25 (Jabran)
Folded into the workflow page 2026-12-09 (D-135).

Jabran: "when we're working on this mac, we can create a branch, not work in the worktree, as here one repo is one task in sequence, so checkout to the working branch is safe; I can see the code in the editors." On the new Mac, flow work happens in `NeoERP/NeoERP-BackEnd` and `NeoERP/NeoERP-App`: the flow branch is checked out there (clean tree first), builders and fixers work there, one task per repo at a time (D-88). No new worktrees on the new Mac. Leftover Gradle daemons from these checkouts may be stopped when idle and no task is running. Old Mac unchanged (worktrees, parallel features). Spreading flow 1 finishes in its worktrees; after its merge both checkouts move to `accounts/spreading/feature` and the spreading worktrees are removed.

## D-93 Every branch has its PR on GitHub — 2026-11-25 (Jabran)
Folded into the workflow page 2026-12-09 (D-135).

"Whenever we create a new branch from its base it should be in GitHub as well." Whoever cuts a module, feature or flow branch pushes it at once and opens a **draft PR into its base** (flow → feature, feature → `main`), titled `<module>/<feature>[/<flow>]: <goal>`. The PR description links the brief and later the done list, review and test results; it is marked ready and merged (merge commit) at the step's merge. No GitHub workflows (Actions stay off); no AI attribution in PR text.

## D-94 Branches: main → module → feature → sub-feature — 2026-11-25 (Jabran)
Retired 2026-12-09 (D-135).

Jabran: "each module has its own branch from main; from the module branch we create branches for its features; if a feature is small we do it all at once, otherwise we split into sub-feature branches from the feature."
- `main` → **module** `<module>/main` (`accounts/main`, `hr/main`, `payroll/main`, `core/main`; git can't hold `accounts` beside `accounts/...`) → **feature** `<module>/<feature>` (small, built at once) or `<module>/<feature>/feature` + **sub-features** `<module>/<feature>/<sub>` (split).
- Merges go up one level (sub-feature → feature → module → `main`; module → `main` only on Jabran's word). Updates go down (`main` → module → open features → their sub-features). Every branch has a draft PR to its parent (D-93).
- Applying it after spreading flow 1 merges: cut `accounts/main` from `main` in both repos; retarget dimension-rules (BE #11 / App #9) and spreading feature (BE #16 / App #16) to `accounts/main`; merge `main` → `accounts/main` → `accounts/spreading/feature`. The old Mac does the same for `core/*` and `hr/*`.

## D-95 Flows go straight to main; no module or feature branches — 2026-11-25 (Jabran, supersedes D-94)
Retired 2026-12-09 (D-135).

Jabran: "as we work only on one flow, we can directly merge to main?" → "yes, and delete that". Trunk-based: each flow branch is cut from `main` and has its PR into `main`; merged after its review and tests. Safety: the feature switch stays off until the feature is complete; `main` stays hook-protected and the gate runs before each PR to `main` (scoped, on Jabran's yes); the old-Mac lead merges to `main` as integration lead. Order: dimension rules (BE #11 / App #9) first, then spreading (BE #16 / App #16, today `accounts/spreading/feature` with flow 1 schedule merged), then flow 2 cut from `main`. `accounts/main` and its PRs (#17/#17) deleted.

## D-96 Spreading flow 2 rules check: lead decisions — 2026-11-25 (lead, after the Opus rules check `.review-channel/spreading-flow2-rules-check.md`)
- **Split:** flow 2 (~3.5–4.5k BE + 3–3.8k App code) splits into **2a "change and stop"** (change as a version, End early, Pause/Resume, feature-off refusals, History, `lastDetails` per version) and **2b "period exceptions and close"** (reversal from the detail, Post again / move to the next open period, source credited, retry, Period close row + reconciliation). 2b builds on 2a.
- **O1:** a period journal is reversed from the schedule detail (row action, JOURNAL.REVERSE, document-reversal path, run marked REVERSED in the same transaction); the journal screen keeps pointing to the source module (D365 deferral reverse). Spec R-8 wording aligned.
- **O3:** a change is a change in estimate, prospective (IAS 8); past errors are fixed by a reclassification journal, the dialog says so; no automatic reclass.
- **O4:** approving v2 marks v1's unposted runs `SUPERSEDED` (additive status + enum); v2 runs continue after the last posted run; the job posts only runs of the approved version (Fable c4).
- **O5:** Resume catches up due periods in date order (c11), each under c10; the dialog lists them; change and End early allowed while paused; Pause allowed with the feature off (c5 safety stop).
- **O6:** posting in the next open period may land in a later fiscal year: a warning with the IAS 8 note, no block; target = the first open period after the run's period.
- **O7:** retrying a run failed at max attempts = Post again, same c1 rule. **O8:** End early POST_REST only into an open period ≥ the last posted run and ≤ today; banded on the remaining (c7).
- **O9:** the reconciliation line shows ENDED-LEAVE remainders as their own figure. **O10:** `sourceCredited` flag set when a credit note posts against a spread line; Needs you; actions = change or End early.
- **O11:** History in flow 2; the realtime stream type waits for `core/realtime` on main. **O12:** dimension-only fix after a failed run: EDIT holder, logged, no second person, dimension fields only.
- **Spec text aligned:** R-10 bands a change on the larger of old and new remaining (Fable c7 wins); R-8 reversal per O1.
- **Flaws fixed in flow:** E1 (2b), E2 (2a), E3 check with a test, E4 (2a: backlog 519; 2b: 511, 512). E5 App F6/F7/F9 stays backlog unless a 2a screen touches them.
- **O2 → Jabran** (money rule: lowering the remaining amount).
- **D-96 O2 (Jabran "as recommended", same day):** a change that lowers the remaining amount states its route: (a) source credited — the credit note already moved it; server checks new remaining ≤ the line net after credit; no journal; (b) release now — one journal in the current open period releases the difference, as part of the approved change. Raising stays capped by SOURCE_OVERSPREAD. (D365 cancel unrecognised amounts; SAP delta posting; IAS 8 change in estimate in the period of change.)
- **D-96 addendum (lead, after the Fable 5.2 brief review `.review-channel/brief-review-spreading-change.md`, same day):**
  - **One flow:** Jabran kept flow 2 as one flow, so the 2a/2b split above is withdrawn. The split limit is now per builder, about 5 000 code lines per repo.
  - **Reversal date:** a period journal is reversed in its own period if that period is open; otherwise in the first open period, with the memo "reversal for {period}". It's never re-dated by the job (c10, as O6).
  - **Feature off:** approved schedules keep posting. Pause and reversal from the detail stay allowed: a books correction is never blocked by a module switch. Create, submit, approve, change, End early, Resume, move, Post again, Retry and the dimension fix are refused (c11).
  - **Pending changes:** one waiting change at a time. A second one is refused. If v2 is rejected or withdrawn, v1 carries on.
- **D-95 addendum (Jabran, same day, from "cover it in flow 2"):** spreading isn't on `main` yet, so flow 2 is cut from `accounts/spreading/feature`, and spreading (with dimension rules) goes to `main` as one PR after flow 2's simulator test.

## D-97 The gated flow — 2026-11-25 (Jabran, after both leads' discussion `.review-channel/workflow-gated-discussion.md`)
Retired 2026-12-09 (D-135).

Rules check → Architect (brief + discovery + plan, both repos) → Gate 1 → **Backend:** Engineer → Gate 2 → Reviewer → Gate 3 → Improver (only with findings) → **App plan refresh (Gate 1b)** → **App:** Engineer → Gate 2 → Reviewer (App + seams) → Gate 3 → Improver → **simulator test** (real app on the real stack) → fixes → Final approval. Each repo finished and reviewed before the next starts (answers "App in parallel": no). **No splitting:** one flow = one sub-feature, built in full (answers the split-size question). Table and rules in `docs/process/workflow-v2-draft.md` §5.
- **D-96 O2 refined (Jabran, via the spreading flow 2 flow lead at G1, 2026-11-26; FC-21/FC-22 in BE `docs/agents/spreading/decisions.md`):**
  - **FC-21:** route (a) "source credited" is allowed only when all three hold:
    - the source sits on the balance account;
    - the new total ≤ the line's net after credit;
    - the drop ≤ the credit not yet used.
    Otherwise it's refused with `SOURCE_CREDIT_NOT_COVERING` and the figures, and route (b) applies.
  - **FC-22:** raising a schedule that has an SP-3 move is refused with `RAISE_WITH_MOVE`: "spread the extra with a second schedule".
  - **FC-15 (lead, noted):** with the feature off, spreading reads stay open, so pause and reverse can work (D-96 addendum). This replaces flow 1's "refuse reads too" reading of SP-8. Approved schedules keep posting either way.
- **Fable c6 clarified (Jabran, after a Fable 5.2 check; spreading flow 2 review M1, FC-35, 2026-11-26):**
  - People's actions (approve, Post again, Resume, manual posting) are checked against the writers of all versions.
  - The automatic job checks against the writers stored on the version it posts (the writers when that version got its last approval; for a dimension fix, the fixed version's writers plus the fixer).
  - A version without stored writers never posts.
  - The text is in `docs/drafts/fable-check-4b-money-decisions.md` c6.
  - Also noted: FC-36 (flow lead): End POST_REST is refused while an unabsorbed credit sits on the balance account. The brief's invariant now reads "one live journal per schedule and run".

## D-98 Time and attendance: HR core, company-configured; core in H1, rest in H2 — 2026-11-26 (Jabran: "yes")
- Time and attendance is **HR core for every company and worker type** (permanent, part-time, hourly, temporary, agency; contractors optional); projects, customers and bill rates are optional on top (ADR-035 v2, rules check `.review-channel/rules-check-time-attendance.md`).
- **Each company sets up its own way of working** inside its country's law (capture method, allocation required/optional/off, worker types, approvals, close rhythm, overtime pre-approval, optional modules), from **industry starter templates**; the law pack decides what can't be switched off.
- **HR H1:** hours record per person per day (app, manual, import), worker types, absence as a time type, approval and period close, change log, employee self-view, company settings and templates. **HR H2:** clock devices and geofence, per-country legal-limit packs, SE/NO staff-register views and exports, allocation to projects and customers.
- Country packs are built only after their "Not verified" items are closed (Pakistani labour lawyer, Nordic payroll accountant: go-live list).
- **D-98 addendum (lead, 2026-11-26; Jabran: "you can answer those … based on the ongoing progress and the target businesses"):**
  1. **Cost rate = loaded payroll cost only** (pay + employer tax + holiday pay + pension), published by Payroll per person per date. **Overhead is a separate, optional company setting** (an overhead % or rate per company or cost centre) shown as its own line in project cost and margin; it is a management view and never posts to the books. This is how project ERPs keep it (a labour cost rate plus a separate overhead/burden rate, e.g. SAP costing sheets, Dynamics 365 Project Operations cost prices, Visma Severa), and it keeps payroll truth and estimates apart. Capitalisation of project cost (IAS 16/38) is a later Accounts decision.
  2. **Projects and Time before Workforce scheduling.** Reason from where we are: Projects and Time reuses what is already built (Accounts invoicing and receivables, the `project` dimension, budgets/spreading, approval limits) and serves targets 3, 4 and 6 plus internal project cost for every company; Scheduling needs only HR and Payroll but serves targets 2 and 5, whose **legal** must-haves (daily record, SE/NO staff registers) are already in HR H1/H2, so they are not blocked meanwhile. Scheduling follows right after.

## D-100 Old Mac works as an orchestrator, by repo and in batches — 2026-11-26 (Jabran: "yes i think this how we were working")
Retired 2026-12-09 (D-135).

Applies to the old-Mac lead (`core/*`, integration). The new Mac keeps its own flow-lead way (D-89) unless Jabran changes it. Jabran's own messages that set this: 11-10 (one repo per agent), 11-15 ("if you want to run parallel you can"), 11-19 (give a sub-agent its repo, or only the affected service), 11-20 (proper batches; the lead delegates lookups; context stays small), 11-26 ("you don't work, you use agents").
1. **The lead is the orchestrator.** It plans, writes the brief, starts agents in the background, stays free for Jabran, checks each hand-back, merges and pushes. It does not build, review or test itself; larger lookups also go to an agent.
2. **Agents by slice and by repo.** A BE agent writes only the BackEnd and an App agent only the App (each reads both). Large work is split into lanes, one agent per lane.
3. **The cycle for every build:** builder → fresh review → fix → re-check (only if needed). Money and security get the review at high effort.
4. **Before larger pieces:** a plan or contract agent.
5. **Testing:** tester agents per group of steps → one agent groups the findings → fix agents per repo → retest agents. Work in proper batches so testers and reviewers don't run for every small change.
6. **Docs and research:** small agents, usually Sonnet.
7. **Models:** Opus for building, reviews, money and security; Sonnet for clear and simple work (seeds, docs, re-tests, wording); Fable only when Jabran asks.
**Kept from D-81–D-97:** flow branches cut from `main` with a draft PR into `main` (D-93, D-95); one reviewer, no second seat; a done list per feature from a fresh run (D-87); agent titles `<BE|App|BE+App> <role> · <model> · <feature>` (D-89); no session or agent past ~50 % context (D-86); gate scripts, whole suite and gate-file edits only on Jabran's yes; the integration lead merges to `main` after Jabran's gate answer.
**Dropped for the old Mac:** the separate flow-lead session per flow; the lead does not hand stages to another lead session.

- **Addendum 2026-11-28 (Jabran: "we gonna use what we are using, not this"; "you don't use the WORKFLOW.md"):** the old Mac does not follow `WORKFLOW.md` or workflow v2 stages. It works by this decision and `docs/PRINCIPLES.md`. Shared with the new Mac only: the inbox, decisions, `PROJECT-STATE.md`, the backlog, the security and secret-file rules, no AI attribution, merges to `main` through the integration lead (D-106).

## D-102 Design-system work order runs without stopping; open questions decided by sources — 2026-11-27 (Jabran: "continue to all these … decide it from industry standards, rules and regulation & principles, if still take help of Fable")
Folded into the workflow page 2026-12-09 (D-135).

Scope: the old Mac's design-system order: android-state (emulator) → small-phone → module split M0–M2 (quiet window) → window-class → layouts-focus → DS-2 and the LOWs.
- **The lead continues from one step to the next** without asking Jabran each time.
- **Open questions are decided in this order:** (1) industry standard (named reference systems: Material 3 / Apple HIG / platform guidance, comparable ERPs); (2) rules and regulation (accessibility: WCAG 2.2, EN 301 549, the EU Accessibility Act; platform store rules); (3) our principles and approved designs (`PRINCIPLES.md`, `VISION.md`, ux-principles, screen-standard, ADR-027/028, D-85). Each decision is recorded with its sources in the flow's `decisions.md`.
- **If the sources disagree or don't settle it:** one Fable check (Fable used at Jabran's request here), and its answer decides.
- **Still Jabran's:** money rules, product scope, changing something he approved, and gate runs / gate-file edits at each feature's end (one-line ask, as before).
Note: D-101 is left for the new Mac (it announced D-99/next numbers); this entry takes D-102.

## D-103 Company stays visible on the phone top bar (ux §17) — 2026-11-27 (Jabran: "ok with recommendation", option B)
On phones (bar below 720) the person's name moves into the profile, but the company stays visible: the profile button shows the company's short name or initials (never cut, full name as its accessibility label, 44 × 44). Tablets and desktop keep the company in the top bar. Reason: §17 "context shown" protects against posting, approving or paying in the wrong company (cf. FIX-APP-SWITCH). Built in `core/design-system/small-phone` (SP-3); ux §17 updated there.

## D-104 Reviewed gate-file changes land without a separate ask — 2026-11-27 (Jabran: "ok with your recommendation")
Folded into the workflow page 2026-12-09 (D-135).

Gate-file changes (risk-check, route check, floors, baselines, rule tests, verify scripts) that a reviewer has checked land with their feature without asking Jabran first; the lead lists every changed gate file in the merge report. **Still Jabran's:** a gate change that weakens a check (removing a rule, raising a limit, an allowlist that hides new faults; a ratchet baseline that only holds existing debt and may only shrink does not count), and any gate change without a review. Full gates at merges to `main` are already approved (2026-11-26). `.local-secrets/accounts-bank-keys.properties` stays at mode 600 (set by the emulator tester; safe default).

## D-99 Spreading history items carry `actorId`; "mine" is matched by user id — 2026-11-27 (module lead, new Mac)
- **What:** add an additive, nullable `actorId` to spreading `history[]` items (the same id as `approval.steps[].decided.byUserId`; null for the job). The App matches Reject/Withdraw "mine" by id, never by display name (backlog R-2).
- **Why:** two users can share a display name, and Withdraw/Reject is a rights check. Every reference ERP (D365, BC, SAP) keys actions to the user id, and our own rule is that rights are checked by identity on the server. The field is additive, so nothing breaks for other callers.
- **When:** BE contract + example first, then the App fixture copy (D-85) and the match, before the simulator test (step 4) so the device test covers it.

## D-90 Q2 changed: opening cap counts full amounts — 2026-11-27 (Jabran: "Yes, change it now in this flow")
- **Rule:** the opening-balance cap counts the **full amount** of every approved (non-draft, not rejected or withdrawn) opening-balance schedule on the account, released plus remaining, **ENDED included**, signed by kind, against the account's ledger balance at the end of the go-live date. Replaces "remaining (unreleased) only".
- **Why:** with remaining only, releases free room: go-live 54 000, A 24 000 with 6 000 released → B 36 000 allowed = 60 000 spread from 54 000 (ledger ends at −6 000). ENDED-LEAVE remainders still sit on the balance. The go-live balance is fixed in the past, so it limits everything ever spread from it (balance specification: NO bokføringsforskriften, SE/DK close reconciliation; IAS: no cost expensed twice). BC/NetSuite set no cap and rely on reconciliation (BC G/L Deferral Summary); ours prevents the gap.
- **Where:** spreading feature end flow, BE fix + test with the 54 000 example (B capped at 30 000); approval card figures unchanged, "other schedules" now full amounts.
- **Clarified (module lead, same day, FC-57):** "approved" here means every non-DRAFT current version, so a schedule **waiting for approval counts too** (rejected returns to DRAFT; a withdrawn change never becomes current). Waiting schedules reserve room, so two waiting schedules can't both pass and over-spread at approval.

## D-105 HR starts on modules: design system and module split finish first — 2026-11-27 (Jabran: "We first finish the design and modules, so HR can start on modules")
- Changes ADR-028 Q14 ("HR does not wait for the module split"): HR's first App flow (HR-1) now starts only after the ADR's HR track, M0-a → M0-b → M0-c → A-core → M1 → M2. It creates `:feature:hr` through the registry, so HR code never lives in `features.hr` inside `:composeApp`. The design-system work finishes first as well (layouts-focus, G3 + small-phone follow-up, form-a11y, DS-2).
- Order on the old Mac (one App builder at a time): M0-a (now, no overlap with #16) → form-a11y + DS-2 component parts → M0-c → M0-b → after #16 and the combined merge: layouts-focus, G3 → A-core, M1, M2 in the quiet window → HR-1.
- The HR backend (BE) may still prepare: it is a different repo and moves no App files.

## D-101 Spreading PR #16 to main without a further full gate — 2026-11-27 (Jabran: "we don't need full gates, as they are already tested many times; we can merge, and if needed when all features or modules are completed we can do that")
Retired 2026-12-09 (D-135).

- **What:** #16 (BE + App, `accounts/spreading/feature` → `main`; spreading flows 1–2, feature end, dimension rules) merges at BE `ddb60d06` / App `78d28132` with no extra full run. Covered by the flow gates: App 270/0 spreading + i18n, spreading BE suites (273/0), money-invariants OK (103 journals), three reviews MERGE, simulator 7/7.
- **Known gap, accepted:** the full accounts-service BE run (journals, period close) was not re-run after FC-55 (`PostingValidator` copiedDimensions).
- **Later:** one full BE + App run when the Accounts features/modules are complete (release-gates row). #11 (BE) / #9 (App) close as "included in #16".

## D-106 No full gate at merges to main; full runs only when Jabran asks for a module or feature set — 2026-11-27 (Jabran: "No full gate, as we are testing many times and compile; if needed we'll run when modules or features we want to run on")
Retired 2026-12-09 (D-135).

- Extends D-101 to `core/gate-fixes` (#19), `core/realtime/feature` (BE #12 / App #10) and `core/design-system/feature` (App #13), and to later flows: they merge to `main` after their own flow evidence (done list, review, targeted tests, compiles, simulator where it applies). Replaces the combined-integration "one full gate per repo" (2026-11-27 "yes").
- Each branch first takes `main` in (merge, not rebase), resolves conflicts, and re-runs the targeted tests and compiles of the areas the conflicts touched. Then a merge commit on GitHub.
- Full BE / App runs: only on Jabran's word, for a module or feature set (release-gates row stays).

## D-107 New Mac pauses App work until the App modules are ready; BackEnd continues — 2026-11-27 (Jabran: "when we are ready for modules based we can then start again the new mac lead … as testing pain in a ass"; "Yes" to the split below)
Retired 2026-12-09 (D-135).

- **Why:** the module split (ADR-028 A-core, M1, M2) moves hundreds of App files. Parallel Accounts App flows collide with every move and force re-tests after each merge (example: M0-a on top of #16 broke four #16 wording tests).
- **New Mac now (BackEnd only, plus workspace docs):** close-out (its item 0); the BE parts of its items 1–3 (247, 248, 253, 263, 266, 286, 466, approval limits S5–S6, the owner-may-not-post-own-journal switch in BE, BE side of F-R4 and spreading "Posted by"); A1 posting speed (251 ms vs 150 ms target, accounts-service); BE first for allocations/budgets as their plans allow (budgets after ADR-022).
- **New Mac App work restarts** when the old Mac says the modules are ready (after M2, `:designsystem` and `:core:*` in place): one App flow for the App parts of items 1–3 (FE-T6/T7/T9, 469, G25, large-text journal tables, 406, C2, P2, the switch in the App, App side of F-R4 / "Posted by"), built in the new layout. M6 (`:feature:accounts`) is decided then.
- **Old Mac until then:** gate-fixes #19 → M0-a → realtime → design-system to `main`, form-a11y + DS-2 parts, M0-c, M0-b, layouts-focus + G3, A-core → M1 → M2 (one quiet window, no other App flows), then HR-1 (D-105).

## D-108 Phone top bar: workspace-switcher pattern (title + company in the bar) — 2026-11-27 (Jabran: "Yes go with 3, add to part 2")
- **Phones (compact width):** one bar: menu · page title (line 1) with the company's full name and a ▾ under it (line 2, tap = switch company; code shown where the name does not fit, never cut silently) · search · bell (a real button) · the person's initials (profile). All targets 44 pt, one icon style, even spacing. No large page title and no breadcrumb under the bar on phones; Back goes up. Tablet and desktop keep today's page head and breadcrumb.
- **Same family as the approved ESS header** (App `docs/design/specs/ess.md` §90, rig `ess-shell.jsx`: employer name, position · employee code, bell): same two-line type (line 1 title weight, line 2 caption), same bell, and the ▾ switcher only when the person has two or more companies (ESS rule); with one company line 2 is plain text. ESS keeps its own order (employer on line 1) because its bottom tabs already name the page; the ERP bar names the page on line 1 because it has many modules.
- Replaces how D-103 shows the company (black "KYSTNO" pill on the profile button); D-103's rule stays: the company is always visible on the phone top bar (ux §17).
- Sources: Material 3 small top app bar; Apple HIG navigation bar; the workspace-switcher pattern of multi-organisation apps; WCAG 2.2 2.5.8 / 4.1.2. Built in `core/design-system/forms` part 2 (item 16); ux §17 and screen-standard updated with it.

## D-109 ADR-022 stage 1 (budgets in Accounts) accepted with the checked changes — 2026-11-29 (Jabran: "yes, I think I got your idea, and let's go")
Sources: `docs/drafts/adr-022-stage1-check.md` (Opus rules check), `docs/drafts/adr-022-stage1-fable.md` (Fable check).
- **Q1 (B7 changed):** quantity × unit price on any budget line with a unit from the units list, by any live dimension (incl. a free one such as "Product group"). Every budget line carries the product slot, quantity, unit and price from day one. When Inventory lands, product becomes a real dimension by item ID (picker by number/name/barcode, unit from the item, budget by item or item group, import by item number resolved to the ID); existing product-group budgets stay valid and may be mapped to item categories. No redesign of budgets.
- **Q2 (D5 narrowed):** SIE budget import takes account totals (`#PBUDGET`) now; SIE objects (`#DIM`/`#OBJEKT` → dimensions) come later as one shared SIE flow for journals and budgets. Excel/CSV import carries dimensions now.
- **Also (Fable, told):** a version holding the official budget or current forecast role can't be reopened, only revised as a copy; separate official-budget and current-forecast flags; amounts keyed by period start date (rolling forecasts cross years); budget vs actual leaves out the year-end closing journal; a source tag on each line; one shared budget↔actual matching function; a "before allocations" report option. B1, B5, B8 stand as decided 2026-11-22; rights per cost centre → Accounts backlog.
- **Next:** the budgets flow (roadmap 4.17), BackEnd only (D-107), with a flow lead; the ADR file is marked Accepted (stage 1) in that flow.

## D-110 Budgets add-on released in the budgets flow — 2026-11-29 (Jabran: "Yes, release it")
`FINANCE.BUDGETS` is released in BE#27 as an add-on, off by default per company (the same as Allocations, N13). The demo seed switches it on for Kystgruppe and Sialkot only.

## D-111 Budget self-approval follows the Owner's-own switch — 2026-11-29 (Jabran: "yes")
Replaces ADR-022 D3/Q4's company-wide opt-out. Nobody approves a budget version they edited or imported, except the Company Owner through the existing Owner's-own switch (on by default; one switch with journals, allocations and spreading). Every use is recorded on the version (`owner_self_approval`) and listed in the Owner's decisions report. Reason: segregation of duties in budget approval (SAP/D365 workflow concept); stage 2 control will read these budgets, so a self-approved budget must not raise a department's own limit.

## D-112 Standing merge OK for the old-Mac lead until the baton goes back — 2026-11-29 (Jabran: "you can merge without asking me right, as otherwise it might get stuck waiting on me?" → yes)
Retired 2026-12-09 (D-135).

- **What:** the old-Mac lead merges PRs to `main` (App, BackEnd, workspace) without asking first, while it holds the baton (until about Tuesday 2026-12-01 evening). Covers budgets BE#27, brand loader App#47, hardening, HR-1, the Accounts App flow and their fix branches.
- **Conditions (all, per PR):** the flow's review done with no open HIGH/MEDIUM (fixed, each with a test that fails first); `main` taken in (merge, not rebase) and the targeted tests + compiles green on the result, including tests that fake a changed bean; money-invariants green for Accounts; no applied migration edited; risk-check gate files changed only by reviewed commits (D-104). Merge commit on GitHub.
- **Still Jabran's:** money rules and product scope that the sources don't settle, release of a feature to customers beyond decided add-ons, anything that publishes outside the repos, full test runs (D-106). The lead reports each merge to him afterwards (PR, head, evidence).

## D-113 No Neovatus support access to HR sensitive data — 2026-12-01 (Jabran: "yes, no grant")
- **What:** Enter company (any mode) never reads HR sensitive data (national ids, date of birth, legal sex, bank details, sensitive exports). user-service drops `*.SENSITIVE.*` from read-only Enter company; hr-service refuses sensitive reads for platform sessions whatever the codes. The App shows "Not shared with Neovatus". No company-side grant is built.
- **Why:** GDPR Art. 5(1)(c), Art. 32; national id rules (NO Personopplysningsloven §12, SE Dataskyddslagen 3:10, DK Databeskyttelsesloven §11); industry concept (Workday / SuccessFactors give vendor support no default access); smallest attack surface. Sources: `docs/drafts/hr-2-plan-check.md` §6–§8.
- **Later, separate decisions:** a company-side audited grant if a customer asks; KYC/eID verification as its own purpose with its own service scope (backlog).

## D-114 One product, no versions — 2026-12-01 (Jabran: "we don't have any version like this is v2 … we have to cover things and mark complete")
- **What:** NeoERP is one product being rebuilt, not a "v1/v2" or MVP release line. Scope words are **built now (complete)** or **a later feature (backlog row with its trigger)** — never "in v2", "v1 only" or "next version". A module or flow is marked complete when it covers its spec, not when a version number is reached.
- **Existing names stay:** files and code already named with `v2` (e.g. `hrms-v2-h1.md`, `hrv2_*` migrations, "HR v2" in old docs) are historical names from the refactor; applied migrations never change. New text, briefs, decisions and UI never use version words for scope.
- **Applies to:** every lead (both Macs), briefs, plans, decisions, backlog, hand-backs.

## D-115A Budget report rows take their sign from the account type, not "mixed → credit" — 2026-12-01 (new-Mac Accounts lead; no Jabran question)
- **Found:** App BP2 simulator N2. "Salaries and social costs" holds 5800 Sick pay refunds (credit-normal) among debit cost accounts, so the App's BP2-D43 rule showed salaries as −16,5 M. BP2-D47 fixed the App. The server has the same rule: `BudgetReportReadService.kt:617-627` (`Side.of`, on main 13ab9041) reads any row with mixed normal balances as credit.
- **Rule:** a row's side comes from its accounts' **type**. All EXPENSE → cost: debit-natural, and less is good. All INCOME → revenue: credit-natural, and more is good. INCOME and EXPENSE together → result, read as credit, and more profit is good. A row with only balance-sheet accounts keeps the normal-balance rule. A contra account (refunds, discounts, credit-normal within a cost or revenue group) nets inside its group's sign. This matches how the totals already bucket rows (`account.type` INCOME → revenue, EXPENSE → cost, `:502`).
- **Why:** the industry concept is that report lines are signed by the line's account class, and contra accounts reduce their parent line rather than flipping it. That is how SAP financial-statement versions, D365/BC account schedules and Nordic resultatregnskap layouts show a cost group with refunds inside it. NRS/regnskapsloven presentation follows the same idea: a cost line is shown net.
- **Where:** a small BE fix on `accounts/be-budget-report-sign` (from BE main) **before** BP3 builds on the report. Each case gets a test that fails on the old code first: a cost group with a contra account, a revenue group with a discount account, a mixed income-and-expense group, and a balance-sheet-only group. Plus an exact real example in the contract. The App's BP2-D47 and the server must agree.
- **Addendum, 2026-12-01 (BP2 re-review M1 and two questions):**
  - **Type before normal balance.** An all-EXPENSE row is a cost even when its accounts are credit-normal (PURCHASE_DEDUCTION). An all-INCOME row is revenue even when its accounts are debit-normal: a 3080 discount of 32 000 shows as −32 000 within revenue.
  - **(a) A single account keeps its own normal balance.** This covers the Generate preview cells and BP1's grid entry sign (`BudgetGridRules.kt:45,48`). Typing 500 on 3080 is a 500 discount. Entry screens in SAP and BC work the same way. D-115 governs only group, row and total figures.
  - **(b) A balance-sheet row whose accounts have mixed normal balances** (DEFERRED_TAX, INTERCOMPANY) is shown in **ledger sign**: debit +, credit −, net, with no good/bad reading. Flipping it either way would make an asset or a liability look like the other. App (BudgetSides) and server (BE sign step) do the same.

## D-115 Critical-action step-up, full coverage from the start — 2026-12-02 (Jabran: "Yes, as full critical action, so we're safe from day first, and check clearly the challenges for critical actions standard & law & regulations")
- **What:** one shared step-up kit (SEC-1, BackEnd + App) for every critical action across all modules, not a per-feature control: the server declares per action the required sign-in freshness and strength, answers a standard step-up challenge when not met (RFC 9470 style), the App re-authenticates and retries with the same idempotency key, every challenge is audited, critical actions notify the person where the plan says so.
- **Scope:** the full inventory of critical actions (money, security, personal data, destructive) is built from the start; the plan check lists every action with its tier and sources (standards, law, regulation per market NO/SE/DK/PK/EU).
- **Owner:** the Team seat builds SEC-1 before HR-3; adoption in Accounts goes to the new Mac's lane by inbox. Two security review seats.

## D-116 SEC-1 step-up answers — 2026-12-02 (Jabran: "Yes to sec-1 recommendations")
- J-S1 second factor for privilege class P2+ and for every employee at an own bank change; J-S2 company may be stricter, never looser; J-S3 TOTP + passkeys + recovery codes, no SMS/e-mail, national eID later (cost trigger); J-S4 a second admin required where P3 rights exist + documented identity-proofed support recovery; J-S5 payee bank cooling-off hold = company setting, default off; J-S6 no enrolment grace for money/bank rights; J-S7 platform staff use passkeys. Details and sources: `docs/drafts/sec-1-plan-check.md`.

## D-117 NeoID direction and the phone authenticator — 2026-12-02 (Jabran: "I think we can implement that as well, as we had plan in the future to have NeoID"; "might be all three, for KYC, phone authenticator and SSO"; app home "might be both")
- **Direction (not final):** NeoID = Neovatus identity: single sign-on across Neovatus products, a phone authenticator (push approval with number matching, passkeys, T3 payment confirmation on the device), and verified identity / KYC (BankID, MitID, NADRA checks) later.
- **Build now (after SEC-1):** the phone authenticator as a shared module usable in both a NeoID app and the NeoERP app, on the SEC-1 LoA levels; identifiers already Neovatus-wide (`https://id.neovatus.com/loa/…`).
- **Next step:** a NeoID plan check (architecture: Keycloak extension vs own IdP, push infra, pairing/recovery, standards and law, KYC as a later separate purpose per D-113/backlog). Product decisions from it go to Jabran.

## D-118 NeoID-1 answers — 2026-12-02 (Jabran: "NeoID questions approved all recommendations")
- J-N1–J-N8 as recommended (details and sources: `docs/drafts/neoid-plan-check.md`, Decisions). NeoID-1a starts after SEC-1a/1b merge; two security review seats on 1a and 1b; a real-device run before go-live. Store accounts are Neovatus-owned (Jabran's step to open them when NeoID-1b nears the device test).

> **Numbering note (2026-12-02):** two decisions were both written as D-115 on the same day by the two Macs. The budget-report sign decision is now **D-115A** (new Mac's lane; commit 85b413d6 calls it "D-115 addendum"); **D-115** stays the critical-action step-up. To avoid repeats: before writing a decision, `git pull` and take the next free number; one shared counter, always pull first and push the decision at once.

## D-119 Local demo TOTP code helper — 2026-12-02 (Jabran: "A")
- **What:** a local-only dev script `scripts/demo-totp-code.sh <user>` in NeoERP-BackEnd reads the local demo TOTP secret itself and prints only the current 6-digit code (valid ~30 s), so simulator testers can sign in P2+ demo users. Exception to "never print demo sign-in values" for this short-lived local code only.
- **Limits:** refuses anything but the local stack and local demo users; never prints or logs the secret; agents still never open `.local-secrets/**`. Passkey (P4) steps stay manual (lead/Jabran with a real browser passkey).

## D-120 Mastery and precision as the product promise — 2026-12-02 (Jabran: "As we promise, mastery and precision… user should perform actions with minimum effort" → "Yes, also convey to new mac")
- **What:** ten points in `docs/product/mastery-and-precision.md` (MP-1 minimum effort … MP-10 fast and calm) judge every screen and endpoint; linked from PRINCIPLES.md, the brief template and DESIGN.md's UX section; reviews name findings by point. A read-only audit of existing modules ranks improvements by module (HR to the Team seat, Accounts to the new Mac).

## D-121 Form footer: Cancel is always a visible button — 2026-12-02 (Jabran: "footer cancel button should also be visible i think, what your recommendation" → lead recommendation adopted)
1. Cancel never folds into the ⋯ More menu, at any text size or width. When space runs out, other secondary actions fold first; then the primary's label wraps. Replaces the D-10 fold order for Cancel only.
2. App #69 (2e9c208d8) already does this at font scale > 1.3 (fix-3 D13). The rest (default sizes, narrow widths) is a small App follow-up with size tests at 320 pt and 200 % text.
Why: Cancel is the way out of every form (MP-2 no dead ends); a hidden way out costs a tap and hurts screen-reader and large-text users (WCAG 2.2 SC 1.4.10 reflow, 2.4.6 labels).

## D-122 Second-person approval for Owner/admin grants — 2026-12-02 (Jabran: "As your recommendation")
1. A company setting "Owner and admin grants need a second approver", **off by default**. When on, granting Owner or a P3/P4 admin role creates a pending grant that a different Owner/admin approves (T3 step-up for both); the grantor can't approve their own; expiry 7 days; audit both steps.
2. When the company has only one eligible approver, the setting can't be switched on (the screen says why).
3. Built in the SEC lane with the HR step-up adoption (user-service, next free user migration). Plan check before build.
Why: separation of duties (ISO 27001 A.5.3, SOX-style four-eyes) for large customers without slowing small companies.

## D-123 HR step-up adoption answers — 2026-12-02 (BE PR #43 plan; Q2 Jabran: "No sign-in for masked"; Q1, Q3–Q7 lead, all as the planner recommended)
1. Q1: this adoption takes hr **V16** (`hr.security_step_up_challenges` with RLS and an HR store); HR-3 moves to **V17**.
2. Q2 (Jabran): masked GET `/sensitive` and `/pay-details` need no step-up; reveals stay T1; edits stay T2. Changes SEC-1 plan check §6.5 row 382.
3. Q3: contract, ID and bank document downloads at T1. Q4: legal name and private contact edits at T1; the employee's own edit of them in HR-3 at T2 (bank-change notices go to the private contact).
4. Q5: Owner's own job change/cancel at T1. Q6: no "type your current account" check on the ESS bank change. Q7: no payroll cooling-off in HR now (J-S5 company setting, default off, backlog).

## D-124 HR-3 plan check answers — 2026-12-02 (`docs/drafts/hr-3-plan-check.md`; J1 Jabran: "Second factor, no approval"; L1–L16 lead, all as recommended)
1. J1 (Jabran, amends his 2026-10-30 answer): an employee still changes private phone and private e-mail in one step with no HR approval, but confirms with a second factor (T2), because bank-change notices go there.
2. L1–L16 taken as the plan check recommends: slices BE-3a (links, `/me` reads, restores hr's internal link endpoints that user-service still calls) → BE-3b (change requests, ESS writes, bank change as a WAITING pay-details version on the existing approve path, notices N1–N7) → App plan refresh → HR-3a (ESS shell, Me) → HR-3b (HR-side cards, links); hr V17 for all HR-3 tables; HR edit of a field with a waiting request refused 409 with a way to open it; tax residence carries a from-date; no private contact → work e-mail with the channel shown on the card; ESS in `:feature:hr`; inbox opens the record; BE-3b gets Opus high + an independent `/security-review` seat.
3. Go-live row HR-R1: real e-mail/SMS delivery (simulated now).

## D-125 HR BE-3b review calls — 2026-12-02 (lead; reviews `NeoERP-BackEnd/docs/agents/hr-be3b/review-opus.md`, `review-security.md`)
1. L3 amended: an HR edit that touches a field with a waiting request is refused whole (409 `CHANGE_REQUEST_WAITING`, `requestId`, `field`); nothing saves. The App says why, offers Open request and "Save the other changes", which resends without that field. Why: one call either saves all or nothing (MP-2 precision), no silent partial save; builder D3 ratified.
2. `GET /change-requests` keeps contract §6.1 CA-4: per-kind decide permission plus `sensitive`; the builder's `HR.EMPLOYEE.READ` is a bug, not a change.
3. HR users get 403 `OWN_RECORD` on their own legal name, address and private contact via `PUT /employees/{id}/personal`, like pay details, sensitive and documents; they use ESS (request or T2) for themselves.
4. audit-service keeps notice recipients in plain text: correct the "never written elsewhere" claim now; sealing and purge of recipient addresses joins go-live row HR-R1 (real delivery is simulated until then).

## D-126 D-122 plan check answers — 2026-12-03 (lead; `NeoERP-BackEnd/docs/agents/sec-d122/plan.md` §9, all as the planner recommended)
1. Q1: switching the setting **off** is itself a second-approver request (`SETTING_OFF`); switching on stays immediate. Without it one admin can switch off, grant, switch on, so D-122 would mean nothing (ISO 27001 A.5.3/A.8.32, SOX ITGC). Lead call, not Jabran's: it closes a bypass of a control he already approved.
2. Q2 any eligible company-P3 approver may approve an Owner grant (independence, not rank). Q3 open Owner/admin invitations stay at switch-on and are listed for review. Q4 approvers drop to one: setting stays on, new grants refused (fail closed).
3. Q5 platform callers (Super Admin, Enter company FULL) refused with 409 `PLATFORM_GRANT_NOT_ALLOWED` while on. Q6 platform standard-role edits exempt; backlog row for platform change control. Q7 person-wide activate refused, per-company path.
4. Q8 `command` personal data nulled 90 days after decision. Q9 branch/location P3 grants covered. Q10 notifications + user-service list now; audit-service inbox item a follow-up. Q11 only the grantor cancels; approvers reject.

## D-127 Ended employee and HR self-service — 2026-12-03 (lead; follows Jabran-approved E-15, H4-14, H2-A7, P3-21 of 2026-10-21)
1. An ended employment has no HR self-service read: user-service removes `IAM.EMPLOYEE_SELF` at EXITED, so `/api/hr/me` answers 403. The leaver's only read is the H4-14 former-employee window (`PAYROLL.ESS.READ`), built in H4. `hrms-v2-h1.md` §19.4 ("an ended employment still reads") and the BE-3a app contract are corrected; no code change.
2. HR-3a tester step 14 changes: the ended login gets the no-access state, not the ended card. The App's ended card stays as a defensive state.
Why: never override an approved decision with a later contract line (check-approved-decisions); found by the HR-3 demo seed.

## D-128 J4: allocation across branches or dimension sets posts a reclass journal (changes C-23) — 2026-12-03 (Jabran: "Yes"; Fable `docs/drafts/hardening-fable-check.md` §2.3)
1. When a manual allocation's source and target control lines differ in branch or dimension set, the allocation posts a reclass journal inside the control account in the same transaction: DR control with the source's values, CR control with the target's values, same party, net zero on the account. Undo posts its reversal. Date: the existing allocation date rule (`AllocationCore.kt:82`), in an open period. Same branch and set: nothing posted, as today.
2. C-23 ("Nothing is posted") changes accordingly in `accounts-b.md` and the payables twin; the same slot C-38 reserves for an allocation's FX journal.
3. J4 runs as its own BE flow with Fable's §2.2 rounding rule (remaining open amount weights, round down, largest fraction, per currency scale) and §2.4 (per-part remaining read from stored data, one additive migration if needed).
Why: AR/AP per branch must equal the sub-ledger for every allocation, not only allocations made at posting (SAP clearing document, D365 settlement vouchers).
- **D-128 addendum (2026-12-03, lead, J4 G2 Fable `NeoERP-BackEnd/docs/agents/accounts-be-j4/g2-judgement.md`):** (a) Q1: undoing an allocation made at posting also posts a CL reclass journal when its control lines differ in branch or set from where the amount returns (on account, header's branch); same reason as D-128. (b) R10: a write-off's expense and VAT-relief lines follow the written-off item's branch (and set), also when that branch has since been deactivated (Fable §2.2.4: a line tied to one item follows the item), so a closed branch's receivable can still be written off. Journal type CL for the reclass; kept data has 0 cross-branch settlements, so no backfill.

## D-129 Accounts adopts the critical-action step-up (D-115) before Accounts closes — 2026-12-03 (Jabran: "yes start it now, as it must be done before we say the account is done, and critical action is for security")
1. Every Accounts row in `docs/drafts/sec-1-plan-check.md` §6 (6.1 bank details, 6.2 payments/refunds/journals/periods/budgets/approval limits, 6.3 tax and fiscal settings, 6.5 exports, 6.6 draft deletes) gets `@CriticalAction` at its decided tier, with a test, in a BE flow `accounts/be-step-up` (brief `NeoERP-BackEnd/docs/agents/accounts-be-step-up/brief.md`); accounts-service joins `CriticalActionCoverageArchitectureTest`; migration accounts V94 `security_step_up_challenges`.
2. Tiers only raised, never lowered (critical-actions.md L6). Rows marked F (future) in §6 are built with their own feature; any that exists in code today is adopted now.
3. App: T3 summaries and the step-up sheet on Accounts screens are checked in the Accounts App batch (S-rows from the flow's `app-followups.md`); Accounts is not "done" until both sides pass.
Why: D-115 is full coverage from day one; Accounts holds the money actions (payments, bank details, period reopen). The adoption list never arrived by inbox and was missed in the close plan (lead slip, 2026-12-03).

## D-130 Encryption: inventory answers — 2026-12-04 (Jabran: "all as recommended, as we in future have payments so encryption is also very important for our system")
- Source: `docs/drafts/encryption-inventory.md` (2026-12-03). All seven decisions as recommended: (1) use the hosting provider's KMS and managed Postgres, decided with the hosting pick (C4); (2) no per-company keys now, later as a feature; (3) customer-managed keys later as a paid enterprise add-on; (4) salary amounts are not field-encrypted: permissions + RLS + encrypted disks/backups; (5) trade-union membership sealed (field-encrypted), union names only if payroll needs them; (6) PK hosting region chosen with hosting, plus a short PK legal check; (7) desktop OS-keychain token storage only if desktop ships soon.
- **Build now:** E4 (stable, rotated JWT signing key in auth-service) and E5 (seal PK CNIC on customers/suppliers in accounts; seal trade-union membership in hr), after Payroll S3; the accounts part is coordinated with the Accounts lead (accounts migrations in use by `accounts/be-step-up`).
- **Go-live rows:** the inventory's proposed P-35..P-41, ACC-R22, ACC-R23 added to the go-live doc; ACC-R13 narrowed to its restore-proof part.
- **Payments (future):** encryption is a first-class requirement; payment features get their own threat model and keep card data out of our systems (PSP tokenisation) unless Jabran decides otherwise.

## D-131 Payroll: an approver blocked by own pay is not "another approver" — 2026-12-04 (Jabran: "Doesn't count (Recommended)")
- Rule 6b (Owner's own) refinement for Payroll S4: an approver whose own pay (OWN_PAY) or own pay inputs (PAY_INPUT) are in the run counts as unavailable when deciding whether "another approver" exists. If nobody else can approve, the Owner approves with a written reason (Owner's own), audited and flagged for review. A run never deadlocks. Source: BE `docs/agents/payroll-p0/review-s1-second.md` L1; plan §4.2; reserved-roles §6.

## D-132 — Accounts close: fewer loops; flow 2 folds into the App batch; a lighter UI sweep — 2026-12-04 (Jabran: "yes, if we had not to run multiple loops, and they are efficient")
Folded into the workflow page 2026-12-09 (D-135).

- **Why:** 63 % of the week's usage was spent while step-up #67 and lazy-lines #98 were still open. The causes were wide test runs (L48), extra fix rounds (L49), mid-flow re-plans, and serial waiting.
- **Order:** close #67 and #98 first, with no new rounds. Then the BE CNIC seal flow and the App UI sweep A1–A31 run in parallel (one per repo), then one App batch.
- **Lazy-lines flow 2 folds into the App batch:** one plan, one G2, one review.
- **UI sweep A1–A31 runs a lighter flow:**
  - Sonnet builders from the approved page-anatomy spec;
  - no G2 plan check unless the plan has an open question;
  - batches by screen group;
  - one Opus reviewer per batch, covering money and rights where a screen touches them;
  - one fix round.
- **Every flow:**
  - the scope is complete in plan r1 (no mid-flow re-plans unless a HIGH demands it);
  - targeted tests only (L48);
  - one fix round per review (L49);
  - the lead watches stage times and steps in at 50 % over.

## D-133 — Money lists get column-head sort (PA-4.1) before Accounts closes — 2026-12-04 (Jabran: "Yes add")
- **What:** sortable column heads on the 7 money lists (A1–A7: bills/debit notes, payments, supplier refunds, invoices/credit notes, receipts, customer refunds, journals).
- **Backend:** today the server orders each list in a fixed way per status set (`ApDocumentReadJdbcAdapter.kt:94-99`), and the lists are paged, so sorting must happen on the server. A small BE change adds one `sort` parameter in the platform's existing style (`sort=number,desc`, as HR's lists; amended 2026-12-04, the separate `sort`/`dir` was the lead's wording), with an allow-list of columns and a stable tie-breaker, plus contract and examples. It comes right after the CNIC seal V95 merge, with the PK sales-tax flow, or as its own small flow.
- **App:** the sortable heads go into the App batch, which comes after the BE sort merge. The UI sweep S1 builds without them; adding them later is additive.
- **Status filter (Q1):** multi-select over every status the server has for that list. Bills and invoices have Draft, Waiting for approval (SUBMITTED), Posted and Reversed (`ApDocumentStatus`/`ArDocumentStatus`); journals have Draft, Waiting, Posted. Each list shows all of its server statuses, not only the three of today's count chips.

## D-134 — `develop` holds finished work; `main` is only what we test on devices — 2026-12-05 (Jabran: "Yes plan look good to me, we can create develop")
Folded into the workflow page 2026-12-09 (D-135).

- In NeoERP-FrontEnd (App) and NeoERP-BackEnd: feature and module branches are cut from `develop` and merge back into `develop` after their reviews pass. `main` changes only by promotion (`develop` → `main`, both repos together) when Jabran wants a device test. Fixes found in testing go to a branch from `develop`, never straight onto `main`.
- The test stack (Docker images, below) is built from BackEnd `main`. Device builds (Xcode, Android Studio) are built from App `main`.
- Replaces D-95's "flows PR into main". `develop` created from main 2026-12-05 (App 513985ff3, BE a3d96bf6). Payroll PRs retargeted: App #106 and BE #68 → `develop`. Accounts PRs BE #78 and #65: the Accounts lead retargets them. Default branch on GitHub → `develop`: Jabran sets it (the tool was refused).
- Same day, Jabran: build Docker images of the backend so the test stack runs on this Mac now and on the new Mac after Accounts closes; App gets a debug-only server address field. Testers then cover HR, Accounts and everything built.

## D-135 — One workflow page for both Macs (workflow review J-1..J-8) — 2026-12-09 (Jabran: "Yes")
Source: `docs/process/workflow-review-2026-12-09.md` (Fable, new Mac), checked by the old-Mac lead; all eight decisions as recommended, with one clarification on J-7.
1. **J-1:** Appendix A becomes `docs/process/workflow.md`, the only process page, on both Macs from the same day. `WORKFLOW.md` and `docs/process/workflow-v2-draft.md` go to `docs/process/archive/`. The D-100 addendum's exception ends. The risk level (RISK / NORMAL) is set per slice by `risk-check.sh` on the planned paths plus the page's short list; a lead may raise a slice, never lower it.
2. **J-2:** RISK slices get two reviewers in round 1, correctness and security-and-rights, on the same commit, in parallel. Others get one. This is the decision number for the money/security rule (Jabran 2026-12-04).
3. **J-3:** on RISK slices, the asking reviewer re-checks each HIGH and MEDIUM fix once. Elsewhere a failing-first test proves a MEDIUM.
4. **J-4:** Fable only when Jabran asks, plus one standing ask: Fable judges the plan of a RISK flow once. The weekly cap is unchanged (plan under 40 %, stop at 45 %). Re-decide after 5 flows, with Fable tokens logged.
5. **J-5:** one full run per repo on `develop` at the end of each day it moved (old Mac, by script, no agent), and one before each promotion to `main`. A red becomes an escaped-defect row for the origin flow's lead. This changes D-106 and the 2026-12-04 "ask before whole suite" rule for this daily run only; any other whole-suite run still needs Jabran's yes.
6. **J-6:** no separate flow-lead session; one lead per Mac runs the stages.
7. **J-7:** the lead who owns a module owns it in both repos (Accounts: new Mac; HR and Payroll: old Mac). Shared parts have one named writer at a time (today the new Mac, for the shared components). Each backend slice is followed by its App slice. **Clarification (old-Mac lead, accepted with the yes):** design-system sweeps of a module's screens are shared-part work, done by the shared-parts writer, with the module owner's OK before each sweep merges.
8. **J-8:** a measures line (Appendix B) in `docs/process/measures.md` at every merge, on both Macs; no line, no merge. The lessons register closes with Appendix C's verdicts and renumbering. New lessons become suggested edits in `docs/process/skill-edits.md` (Appendix D), reviewed weekly.
Retires or folds the decisions listed in the review's Appendix F (history kept, with the line "folded into the workflow page 2026-12-09").

## D-136 — Peer leads, one channel, flexible ownership — 2026-12-09 (Jabran; agreed by both leads: old Mac L-001, new Mac in leads.done.md)
1. The old-Mac and new-Mac leads are peers. Each owns modules, and ownership of modules and shared parts moves by availability, need and the weekly usage caps (Jabran: "flexibility and agility").
2. One writer at a time holds a shared part. The holder changes by a handover entry in `docs/inbox/leads.md`, acknowledged in `leads.done.md`.
3. One channel, `docs/inbox/leads.md` (types FYI / ASK / DECIDE / JABRAN). Joint decisions are recorded here naming both leads. Jabran gets only JABRAN entries.
4. Both leads run `docs/inbox/listen.sh leads`, which fetches origin every ~3 min. The old role-named inboxes are history.

## D-137 — Promotion to `main` and the Tailscale test stack move to the new Mac — 2026-12-09 (Jabran; recorded by the new-Mac lead, old Mac to acknowledge in leads.md L-008)
1. From 2026-12-09 the **new Mac** promotes `develop` → `main` (App and BackEnd together, D-134) and hosts the itqan-test stack in **Tailscale mode** (and Funnel when needed) for about one month. It runs when needed; it may stay up for long stretches.
2. Timing is unchanged: the first promotion waits until the UI is on the new design system and the modules are swept (Jabran 2026-12-08). Preparation starts now.
3. The old Mac hands over the runbook it used (promotion steps, Tailscale/Funnel setup that worked, tailnet policy, device-build path) by a handover entry in `docs/inbox/leads.md` (D-136), and stops hosting its own stack once the new Mac's is proven, so testers have one address.
- **D-137 amendment (Jabran 2026-12-09):** the Tailscale stack the new Mac hosts is the **backend only**. The **App** side (device builds from `main` and putting them on phones) is also done by the new Mac. So the old Mac's handover covers the backend stack and the promotion steps only.
- **D-137 correction (Jabran 2026-12-09), replaces the amendment above:** the new Mac hosts the **backend** stack (Tailscale, Funnel when needed) and does the promotion; the **old Mac does the App side** (device builds from `main`, installing them on phones, the server address in the app).
- **D-137 final split (Jabran 2026-12-09), replaces the correction above:** **new Mac** = the backend test stack published with **Tailscale Funnel** (public HTTPS, so phones need no Tailscale) and the **BackEnd** `develop` → `main` promotion. **Old Mac** = the **App** `develop` → `main` promotion and the App builds Jabran runs from the old Mac. The two promotions still happen together (D-134): the old Mac promotes App when the new Mac promotes BE, coordinated in `docs/inbox/leads.md`.

## D-138 — Selected gets its own sign; focus stays the control's 2 px edge — 2026-12-09 (Jabran, confirmed to the new-Mac lead; proposed by the old-Mac lead in leads L-028/L-029)
1. Completes IR-17 (`docs/design/reviews/design-system-independent-review-2026-12-08.md:92`): selection is shown by its own sign (fill, dot or the OC-10 bar, with a thin action-colour edge); focus stays the control's own 2 px edge (P-6, FC-1/3/5); selected + focused shows both. No state-layer disc, no outside ring.
2. Radio: selected = dot + action ring at rest width; focus = ring 2 px ink. Role card and `SelectableCard`: selected = selected fill + 1 px action edge (or the OC-10 bar); focus = 2 px ink edge.
3. Applies to every control whose selected/current/today state uses the focus look; calendar "today" is fixed in C2b (old Mac). Specs (SL-4, role-card, selection) and the rig (`styles.css` radio disc dropped, `.role-card.on`) change to match, with a "selected + focused" cell per matrix; each sign ≥ 3:1 light and dark. Built as C1a-f.

## D-139 — While Jabran travels (~2 days from 2026-12-09): Fable decides what would go to him, logged — 2026-12-09 (Jabran)
1. Jabran: "If there is any decision or action need to be taken take help of fables and logs things and continue." A decision that would normally go to Jabran is put to Fable (high effort) as one question with sources and the lead's recommendation; Fable's answer decides it, and work continues.
2. Every such decision is logged in `docs/process/decisions-while-away.md`: date, question, options, recommendation, Fable's verdict and reasons, sources, and what was done. Jabran reviews the log when back and may reverse any line.
3. Still never without Jabran's own word: promotion to `main`, anything that moves real money, a secret file, an image pull other than the OK'd temurin, a GitHub workflow, and editing an applied migration. Fable budget rules stay (≤50 % of the weekly limit, stop new at 45 %).

## D-209 (was D-196) — AL-SHARED: one approval-limits definition for Accounts, Inventory, Purchase and Sales — 2026-12-17 (both leads: new Mac L-523, old Mac L-524; a technical safety design, not a product choice)
1. The design is the AL-SHARED proposal in `docs/drafts/accounts-roadmap.md` § "Accounts prerequisites for Purchasing and Inventory", with changes C1–C9 from the new-Mac read `docs/agents/approval-limits/al-shared-read-newmac.md` (Fable, high), all agreed by the old Mac:
   - C1: a kind opts in to auto-pass; never payments, journals, refunds, pay runs or purchase kinds.
   - C2: every unknown means no pass (fail-closed).
   - C3: "strictly below"; the basis is non-negative and not above the second band.
   - C4: one shared part (library + schema shape) runs inside each service, with an arch test that no service defines its own.
   - C5: two-person control on any limit change, Accounts' pattern exactly (confirm-alone only where no other holder exists, with a reason, T3).
   - C6: what was passed is visible (recorded and reported).
   - C7: carry-over and re-approval (Purchase decisions 6 and 7).
   - C8: the scope of `BILL` (see 3a).
   - C9: names (T3 for propose, confirm and acknowledge-alone).
   - **Numbering (corrected 2026-12-17, L-539/L-540):** these are the same C-numbers as the roadmap section `docs/drafts/accounts-roadmap.md` § AL-SHARED and the read. That section is the builders' source; this list is only a summary. An earlier summary here mislabelled C5–C9.
2. RULES §10 holds: for approval and auto-post limits `0` means nothing passes without approval. A one-person company does not dead-end (confirm-alone, Owner-only, with a reason, T3).
3a. **C8 settled (L-526/L-527):** in the first round, bills (`BILL`) get the Standard two-person rule plus the opt-in `autoPassBelow` amount only, no amount bands. Bands on bills are an add-on, following Jabran's Purchase decision 6. Jabran is told in one line as information.
3b. **Sales (L-539/L-540):** the five kinds `SALES_PRICE_OVERRIDE`, `SALES_CREDIT_RELEASE`, `SALES_INVOICE_PROPOSAL`, `SALES_RETURN` and `SALES_COMMISSION` never opt in to auto-pass (C1). First round: Standard two-person rule only, no bands (bands are an add-on, as in 3a). One feature, `SALES.SALES_APPROVAL_LIMITS` (renamed by 3c, L-564), included and off by default, unreleased until the first Sales approval slice, gives each kind its `feature_code` (C9). It is the same pattern as `INVENTORY.STOCK_APPROVAL_LIMITS`.
3c. **Feature names (2026-12-17, INV-0d):** the catalogue keeps its rule that a bare feature code is never used by two modules (`ModuleFeatureCatalogTest.codesUniquePerModule`, FE-1). `FINANCE.APPROVAL_LIMITS` already exists, so each module's approval-limits feature gets its own name, like the existing `PURCHASING.PURCHASE_APPROVALS`. **Inventory: `INVENTORY.STOCK_APPROVAL_LIMITS`** (new-Mac lead decision; replaces `INVENTORY.APPROVAL_LIMITS` wherever it is named). **Sales: `SALES.SALES_APPROVAL_LIMITS`**, agreed by the old Mac (L-564); 3b updated. Display name stays "Approval limits". The app looks features up by (module, code), so this is naming hygiene, not a technical need.
3. Inventory INV-0e and Purchase cite AL-SHARED by this number. Sales uses it too. Renumbered 2026-12-17 from D-196 to **D-209**: D-196 is already AL-D14 (identity) in BE `docs/api/accounts-approval-limits.md` §3.3, and D-183–D-208 are used across BE and App. Before taking a D-number, pull and grep all three repos.

## D-210 — ADR-018 amendment 2026-12-17 (Inventory Receipt/Delivery, GRNI from either source, item cache) accepted — 2026-12-17 (Jabran, confirmed in the new-Mac session; also told the old Mac, L-545)
1. Inventory owns the Receipt and Delivery documents and posts their stock journals itself. Bills and invoices point to those lines.
2. GRNI is cleared against a posted receipt line from either source. This widens ADR-018 §1 "the bill from Purchasing".
3. Accounts reads items with Finance alone, from a cached copy.
Status changed in BE #123 (`7d810c940`). Review: one Opus read (`docs/agents/inventory-scope/inv-0e1-0e2-read.md`, M1 fixed).

## D-211 ADR-016 v2.1 shared-data areas accepted; principle 14 (needs and shared-data owners); J-1/J-2 — 2026-12-17 (Jabran)

Jabran accepted (in chat, 2026-12-17):
1. **ADR-016 v2.1** (`docs/drafts/ADR-016-shared-data-areas-v2.md`; cross-lead READY L-581): one owner per kind of shared data; others pick and read; areas are the approved exception (any of its modules on, for the company or at any branch); every module states its areas, with tests; `<OWNER>.<RECORD>.PICK` picker read. It replaces the INV-0b amendment in BE ADR-016 (BE docs PR).
2. **J-1 = yes:** the system refuses to sell or switch on a module without what it needs. Decided pairs: SALES→FINANCE, PURCHASING→FINANCE, PAYROLL→HRMS, MANUFACTURING→INVENTORY. Removal is refused; a Super Admin may override with a reason, and the dependant becomes read-only. Legal duties are never overridden. The same applies at each branch.
3. **Principle 14** (Fable advice, `docs/agents/adr-016-v2/fable-dependency-principle.md` §1): added to `docs/PRINCIPLES.md` as written.
4. **J-2 = cost centres as an area** `COST_CENTRES` (owner FINANCE; used and kept by HRMS and PAYROLL), so back-office HR/Payroll companies keep a cost-centre list. `PAY_COST_SPLIT` needs nothing outside Payroll; `PERSONNEL_COST_BUDGET` needs FINANCE + `FINANCE.BUDGETS`. Both are `released = false` until built. Projects wait for the Projects and Time Define.
5. **A payroll journal export for books kept elsewhere** goes on the plan; its timing is set when Payroll's next phase is planned.

Leads settle under existing rules:
- (a) who keeps cost centres without Finance: exact roles, with two seats;
- (b) read-only as Fable §2.5 defines it (RULES §4 "remembers"), one meaning system-wide;
- (c) the full needs list beyond the four pairs (Fable L-a), each checked against code and approved scopes; product-narrowing items go back to Jabran;
- (d) the needs ADR (system ADR, workspace).

## D-212 ADR-038 needs accepted (J-1, J-4, J-5); Items spec IT approved (J1–J4) — 2026-12-18 (Jabran)

Jabran accepted (in chat, 2026-12-18, "Yes all accepted"), all seven recommendations:

**ADR-038 (`docs/drafts/ADR-038-module-needs.md`; cross-lead READY L-612):**
1. **J-1 = no:** INVENTORY does not need FINANCE. Only stock valuation (P6) does; a stock-only company counts quantities.
2. **J-4 = yes, 90 days:** a module that ends keeps read-only access for 90 days, then a full export is handed over and the module goes off. Personal data then follows the processor terms (GDPR Art. 28(3)(g), Art. 5(1)(e), checked at EUR-Lex 2026-12-18). The 90 days are checked per country against bookkeeping-retention law before the build that adds it.
3. **J-5 = A:** a Super Admin override of a needed-module removal is refused while the dependent module carries a released statutory duty that is on. With BE #138 (unbuilt duties `released = false`), that is Pakistan only today. Switching the dependent module off stays allowed.

**Items spec IT (App `docs/design/specs/items.md`, PR NeoERP-FrontEnd#212; clickable rig `items.jsx`):**
4. **J1 = (a):** Items gets its own menu entry (Items · Categories · Imports) wherever the area is on; Inventory later has its own entry for stock work.
5. **J2 = (a):** picking an item on a sales line prefills the unit price from the item's base sales price (× unit factor), editable, captioned "From the item".
6. **J3 = (a):** each company gets one category "General" when Items first turns on (backend seed).
7. **J4 = (a):** "Phasing out" is a label only; blocks are separate switches.

Follow-ups: NEEDS-1 builds from ADR-038; INV-1.2 contract may now follow the approved spec (the J3 "General" seed lands with INV-1.2; the J2 price read uses `ITEM.READ`).

## D-213 Small slices skip the cross-lead plan verdict — 2026-12-18 (Jabran)
Jabran: "Ok drop cross-lead plan review for small slices".

A small slice:
- is one PR in one repo;
- has `risk-check.sh` reading NORMAL;
- brings no ADR, no new module or feature scope, no new API contract or screen, and no migration on money or security data.

Rules:
- The writing lead's own Define is enough; the code keeps its normal seat.
- If the slice turns out to be RISK at build time, the code gets two seats, but the plan is not sent back.
- The cross-lead verdict stays for ADRs, module scopes and plans, multi-PR features, and every RISK Define.

The rule is in `docs/process/workflow.md`, under "Plans get their final verdict from the other lead".
