# Jabran's to-do list

What only Jabran can do or decide, with when it is needed. The lead keeps this list current (adds new items, ticks
done ones with the date) every batch. Details and drafts are linked; nothing here holds a password or token.

**Last updated:** 2026-12-08 (new Mac: Accounts full close, ACC-DEVICE 3c, DS-REVIEW-ACC); was 2026-12-05 (HR-DEV, PAY-PK, BE-65 added; other rows not re-checked since 2026-11-29) (old-Mac lead, full check of every row against `PROJECT-STATE.md`, D-99..D-110, the Accounts close
list, the backlog and the git log since 2026-11-22). Ids J1, J5, J6, J7 come from `docs/accounts-close-list.md` ("Jabran" bucket;
J2, J3, J4 are the lead's to decide, so they are not here).

## Needs you now
| # | What | Why it waits on you | Details |
|---|---|---|---|
| HR-DEV | **HR device session**: Touch ID passkey + Enter company, airplane mode, VoiceOver, App #85 Link return, Android/desktop smoke | HR's last acceptance row; needs your devices | `docs/jabran-device-test-hr.md`; tell the lead when ready (stack restart) |
| PAY-PK | **Engage a Pakistani payroll practitioner** (two rounds: questions §14, contested points §12, blockers B1–B5 now; golden cases after S12). Production payroll stays parallel-only until sign-off | Only you can hire or contact them; S11 needs round 1 | BE `docs/agents/payroll-p1/pk-2026-1-sources.md` §12, §14, §15; the lead prepares the question pack on request |
| N3 | Switch the **new-Mac lead session to High effort** in the app (it still showed medium on 2026-11-22; not re-checked since) | Only you can change the session setting | claims.md "New-Mac lead rules" 1 |
| N12 (= J7) | Native check of the Danish labels "Stornér" and "Fjern" (spreading change screens). Ask a Danish speaker or translator | Needs a Danish speaker | docs/backlog.md "Spreading flow 2 `change` leftovers" (line 576); close list J7 |
| DS-C9 | **Two reversible C9 calls Fable made while you were away (D-139 #4):** (a) on a phone, KPI tiles sit two across in a compact form instead of one per row (long amounts still drop to one per row and never break inside a digit group); (b) native check of the nb/sv/da words for "Error" and "Information" on notification cards | Your design review; (b) needs native speakers | `docs/process/decisions-while-away.md` #4; App `docs/agents/ds-shared-components/c9-done.md` "Lead at merge". **When:** with your design-system review |
| N1 | S4 last step: turn on the iPad simulator's hardware keyboard (the keyboard switch in the simulator panel of the Claude app; this Mac has no separate Simulator app), then the lead finishes S4 (S1–S3 passed). **When:** the next time you boot the iPad simulator | The lead's tool cannot switch it. Note: the later layouts-focus rounds used AXe key events on the iPad simulator and left the result unproven (`docs/backlog.md:610`) | `NeoERP-App/docs/agents/fix-app-a/builder-report.md` "S4 (Opus L10)" |
| P1 | **Send the vendor requests**: Inexchange/Maventa (Peppol, partner test account and written offer), Storecove in parallel. **When:** now if you can; onboarding takes weeks and Norway e-invoicing is the first Phase 5 item | Only you can contact the vendors | `docs/agents/vendor-choices/requests.md` §1–2 |
| PK-CNIC | **Confirm our reading of the PK buyer-CNIC rule** (researched from FBR's own texts, `docs/drafts/pk-sales-tax-buyer-cnic-rule.md`): CNIC/NTN is required only when a manufacturer or importer sells to an unregistered distributor, with no threshold (STA s.23(1)(b) as of FA 2022); optional otherwise. Plus 3 open DI points for a PK tax adviser (walk-in values, the distributor code, the current integration SRO). **When:** before roadmap 5.4 (FBR DI adapter, Phase 5), where the check is built; not part of the Accounts close (Jabran 2026-12-04) | Confirmation only; the research is done | `docs/drafts/pk-sales-tax-buyer-cnic-rule.md` |
| RISK-REVEAL | **Accept (or not) the limits on showing a revealed national ID / bank number on screen**: no screenshot block on desktop (macOS) or iOS; screen sharing not detected on desktop; Android accessibility services can read the screen; app memory can't be wiped after display (ASVS V8.3.6). Mitigations in place: no copy or selection, shown only while the window is safe, 30 s cap, cleared on leave. **When:** before go-live (release gate) | A risk acceptance on personal data is yours | App `docs/agents/accounts-app-batch/g2-questions.md` (Q2) |
| PICK-ID | **Should pickers mask national IDs in an option's second line?** Vendor and customer pickers show `city · taxId` under each option (`BillEditorScreen.kt:166`, `InvoiceEditorScreen.kt:156`); a sole proprietor's tax ID can be a CNIC. Since C10a the line shows in full (2 lines) instead of cut off; screen readers say the same as before. Options: show as today; mask all but the last 4 like the reveal rules; drop the tax ID from the picker. **When:** decide with RISK-REVEAL, before go-live | A personal-data product call is yours | `docs/process/decisions-while-away.md` #5; App `c10a-review-security.md` L3 |
| DS-REVIEW-ACC | **Design-system review (App PR #115)**, then the two Accounts layout rows parked for it: S-8 (allocation key required note placement) and S-3 (GL account select cut at 320 px / 130 % text) | Old-Mac styling freeze: no Accounts layout changes until you review the design system | When you review the design system; the lead then runs the two rows |
| A-VO | **Accounts close walk on your own iPhone with VoiceOver on**: open a long journal (100+ lines) in the editor, swipe through every line to the last, then Tab/Shift+Tab with a keyboard if you have one | The simulator can't run VoiceOver; the lazy line editors (2026-12-03) need a real-device check | When the lead says the Accounts final walk is ready (after the lazy-lines flows); backlog "Go-live a11y: screen readers reach every line" |
| ACC-DEVICE | **Accounts device test on your phones (iPhone, Android) or the Mac app, on the real stack**, the checks agents could not do because they may not sign in: (0) **bank verification setting** (Accounts setup card, T3 save, after the App close-out); (1) **step-up**: Kari posts twice and the owner switch, signing in at "Confirm it's you" (T1/T2/T3, retry after sign-in); (2) **PK CNIC**: as hina.rauf (Sialkot), save a CNIC on a customer and a supplier, then Reveal; (3) **secure window**: reveal a CNIC and a bank account, then try a screenshot / screen recording (iOS: hidden while recording; Android: blocked; Mac: hidden when the window loses focus), the 30 s cap, and the Reveal-cancel words; (3b) **typing speed (T-01)**: open a 1 000-line journal, type into a line near the top and one near line 950; the text should appear at once (under 0.3 s). A Debug build on the phone is fine; the iOS Release build cannot link on this Mac yet (backlog "App iOS Release link runs out of memory"); (3c) **Accounts full close leftovers** (App #108, not provable on the simulator): bank verification card Save + reason + T3 sheet once a provider exists; paging past page 1 on bills, payments, receipts, refunds, invoices, credit notes, budget versions (needs more data); opening-balance 2 000-row counts and SIE (Swedish company); credit note against a 120-line invoice; "Add a line" at 998 lines on iPhone; Android; (4) **your UI findings**, incl. the Allocations list filters taking too much space. Report findings as you go; the lead logs them and fixes after your round | Needs your sign-in (password + second factor) and your physical devices | 15 numbered steps: App `docs/agents/accounts-app-batch/jabran-steps.md`; backlog "Jabran's real-stack test … #105 sign-in steps" and "Allocations list: the filters waste space". **When:** your real-stack test round after Accounts and Payroll close (the lead tells you when the build is ready); do A-VO in the same round |

## Before an App flow
The new-Mac App work restarts when the old Mac says the App modules are ready, after M2 (D-107). These three should be answered before that flow is briefed, so it is built in the new layout once.
| # | What | When | Details |
|---|---|---|---|
| N5 | App B1 questions: (a) "Saving…" while a menu pick waits: info toast (built) or a line in the editor footer? (b) mono tabular figures on **every** Amount field app-wide (built; Inter Tight's thin no-break space was invisible) or only the accrual panel? Both stay as built until you decide | Before the App flow that restarts after M2 (D-107) | `NeoERP-App` `docs/agents/fix-app-b1/builder-report.md` "Questions"; `.review-channel/lane-ready-fix-app-b1.md` |
| N8 | App B2a and B2b "As built" spec notes (design owner, no rush; B2b adds the general ledger on a phone: cost centre and project as labelled lines on each card): the Automatic reversals tab's status filter mapping (Posted includes "reversed by a person"), "Cancelled" shown with no name (the API has none), journal and RV numbers as plain text on reversal rows, and an extra Journals-notice sentence for reversals that could not post. Say OK or ask for a change | Before the App flow that touches the Journals screens; the lead accepted them for now (D-28) | `NeoERP-App` `docs/design/specs/accounts-a4.md` §3/§4.1 "As built" (line 129) |
| J1 | **Opening items:** can an opening item be hand-entered with its original invoice number and date (needs an opening-item editor), or are opening items import-only? Today only the import sets the original number; a hand-made opening draft has no such field | Before the App flow for the opening-items editor | `docs/backlog.md:436`; `docs/accounts-close-list.md` J1 |

~~N4~~ ~~Read the ARCH-1 gap map, then tell the lead to resume step 2~~ **Done 2026-11-24:** ARCH-1 step 2 resumed; ADR-027 ("yes all ok") and ADR-028 accepted by Jabran (`docs/drafts/ADR-027-flow-endpoints-and-orchestration.md`, `ADR-028-app-modules.md`, commits `8f79a43`, `8d1c277`). The PROJECT-STATE.md ARCH-1 row still says "paused".
~~N6~~ ~~Answer the old Mac's merge-rule question (`WORKFLOW.md:328`) and the two-Mac split~~ **Done 2026-11-27/28:** split answered "Yes" in D-107 (new Mac BackEnd now, App after the module split; old Mac integration); merges: D-106 (no full gate at merges to `main`) and D-100 addendum (the old Mac does not follow `WORKFLOW.md`). `.review-channel/lead-decisions.md` D-100, D-106, D-107.
~~N9~~ ~~GATE-3 lane~~ **Approved by Jabran 2026-11-22** ("after what you're doing"): `.review-channel/lead-decisions.md` D-45.
~~N13~~ ~~Decide when the Allocations add-on is released~~ **Done 2026-11-28:** "Yes, release it": released in BE#24 as a paid add-on, off by default per company (BE `docs/agents/allocations/decisions.md` 48cfe180). The same was decided for Budgets on 2026-11-29 (D-110).

## Phase 5 (Phase 4 merged to `main` 2026-11-24)
| # | What | When exactly | Details |
|---|---|---|---|
| P1 | Send the vendor requests | **Moved up to "Needs you now"** | — |
| P2 | Sign the **Visma (Maventa) agreement and DPA**; get the written confirmations (Iceland 0196, OIOUBL 2.1, MLS date, exit terms) | Before 5.2 (NO e-invoicing) starts | `peppol-access-point.md` |
| P3 | Create the **Neovatus AWS account**, choose and register the **sending domain**, request **SES production access** | Before 5.1 (document output) is tested; SES access can take days to weeks, so start early | `requests.md` §3, `email-provider.md` |
| P4 | Decide **D-130**: does NeoERP register as a Danish bookkeeping system (MitID, opt-out notices)? | Before the DK e-invoicing work | `peppol-access-point.md` |

## Pakistan (start early: the longest lead time)
| # | What | When | Details |
|---|---|---|---|
| K1 | Name a **sales-tax-registered Pakistani company with IRIS** for the FBR sandbox (a Neovatus Pakistan entity or a willing company) | Before 5.4 (PK FBR) starts; paperwork early | `requests.md` §4, `pk-fbr-route.md` |
| K2 | Choose the **Pakistan hosting region** and fix 1–3 static outgoing IPs (go-live H-6) | Before the sandbox application (K1) | go-live H-1, H-6 |
| K3 | Get a **Pakistani tax lawyer's opinion**: SaaS vendor licence (r.150XE(1)), servers outside Pakistan, the 3 e-mail/data questions (ACC-R24) | Before the first Pakistani customer; ideally before 5.4 | `pk-fbr-route.md`, `email-provider.md` |
| K4 | Name a NeoERP technical contact and a PRAL support-portal (DICRM) login | With K1 | `requests.md` §4 |
| J6 | **FBR question for the accountant:** a document dated before the registration start but approved after it is NOT_REQUIRED (the contract says by document date). Confirm FBR decides on the document date, not the issue time | Before the FBR dispatcher is built (5.4) | `docs/backlog.md:278`; close list J6 |

## Before each country's first customer
| # | What | When | Details |
|---|---|---|---|
| C1 | **Accountant sign-off (ERP-Q1)** per country, after the AI double review: arrange the reviewer (a hired country accountant or the first customer's accountant); a few hours per country | 6 weeks before that country's first customer; order PK → NO → SE → DK → FI → IS | Accounts roadmap decision 13 |
| C2 | Native-speaker read-through of the app per language (go-live L-7) | Before that country's first customer | go-live L-7 |
| C3 | Iceland and Finland record-keeping arrangements (H-2: a copy in Iceland or a provider arrangement; H-4: inspectable from Finland) | Before the IS / FI launch | go-live H-2, H-4 |
| J5 | **Norwegian chart, accountant or legal input:** map the 18 NO accounts that have no SAF-T standard account (1390, 1720, 1925, 1930, 1940, 2098, 2240, 4395, 4396, 6550, 7330, 7790, 7791, 7797, 7800, 8061, 8161, 8170; not to be invented), and decide the chart top-up for NO books made before V85 that lack account 1749. The Regnskap Norge licence is C4 | Before the first NO customer, with the NO accountant sign-off (C1) | `docs/backlog.md:509-510`; close list J5 |
| C4 | **Norwegian standard account names licence:** the Regnskap Norge 4-digit list (via Skatteetaten SAF-T) may only be used for SAF-T mapping; shipping its names in our NO chart (e.g. 1749, 2965) needs an agreement with Regnskap Norge | Before the first NO customer | D-90 (spreading Q3) |

## Before the first production customer (hosted)
| # | What | When | Details |
|---|---|---|---|
| G1 | Choose the **penetration-test vendor** (ERP-Q2) | Test runs 4 weeks before the first production customer, on the hosted stage | go-live ERP-Q2 |
| G2 | Decide the **agreement expiry grace period** (P-20) | Before the first paying customer | go-live P-20 |
| G3 | Turn on **GitHub branch protection or CI** at go-live (today Actions are off in dev, your rule) | Before the first production customer | `docs/operations/verify.md` threat model |
| G4 | App Store / Google Play accounts and readiness (P-18), Apple Developer account and Firebase project for push (ADR-025 Q3) | Before the first phone release / push | go-live P-18 |
| G5 | **Sign-out revoke when offline (ADR-016 D6.2):** decide the pending-revoke design (what may stay on a device after sign-out: no refresh token on desktop; a revoke-only handle per sign-in; new auth-service surface; ADR-016 D6.2 amendment), an absolute session lifetime, and moving the desktop token store to the OS keychain. Until then an offline sign-out clears only this device and says so | Before the auth lane builds it; gate before the first production customer and the pen test | `docs/process/decisions-while-away.md` #3 (Fable, 2026-12-10); C8g security M1 |
| BR-1 | **Brand name "Itqan" cleared:** trademark search (classes 9, 36, 42 in Pakistan, Norway, Sweden, Denmark and the EU) and domains; until then the name, logo and icons are dev-build only. If not cleared, rename what users see. BR-2 (final store IDs) is the lead's, after BR-1 | Before the first store release / first customer | `NeoERP-BackEnd/docs/operations/hosting-and-go-live-requirements.md` BR-1 (2026-11-29); `docs/brand/README.md` Status |

## Done
| Date | What |
|---|---|
| 2026-11-29 | D-109: ADR-022 stage 1 (budgets in Accounts) accepted with the checked changes; D-110: Budgets released as an add-on |
| 2026-11-28 | N13: Allocations released as an add-on; layouts-focus pilots (LF-7, LF-11: Journals and Bills); D-100 addendum (the old Mac does not follow `WORKFLOW.md`) |
| 2026-11-27 | D-98 time and attendance (HR core); D-101 and D-106 (no full gate at merges to `main`); D-102, D-103, D-104, D-105, D-107 (new Mac BackEnd only until the App modules are ready), D-108 (phone top bar); D-90 Q2 changed |
| 2026-11-24/26 | D-81 workflow v2 direction; ADR-027 and ADR-028 accepted (N4); D-85 three answers, D-91 G4, D-96 O2, D-97 the gated flow |
| 2026-11-22 | R29b security decisions D-25 (four owner points): approved as recommended |
| 2026-11-21 | QA guide: "scroll, then open search" every round, and an iOS look before a layout lane merges (L31) |
| 2026-11-21 | QA guide: the five choices approved (desktop sizes, severity scale, Larger Text, DK/FI/IS by automated tests, test-steps location) |
| 2026-11-21 | FIX-APP-A merged (App `phase/4` `324d3039`) and its short-heights design paragraph approved |
| 2026-11-21 | All 21 Items/Inventory decisions; all 16 Accounts roadmap decisions; ADR-024/025 accepted with the ADR-025 additions; vendor picks D-121/D-123/D-125; MERGE verdicts for FIX-BE, HRP-SPECS, INV-SCOPE, VENDORS, the Accounts roadmap; payroll approval-limit holders; OK to delete the stale FIX-BE branch and to fast-forward the checkouts |


## Answered 2026-11-22
- N10: **refuse** duplicate receivables opening items (same customer + original number), as payables already does; changes OI C-20 (Jabran: "go with industry standards & recommendations"). Built in AC418-BE.
- N11: an import never creates a bank account; the App explains and offers only the picker (built in B2b, R26 G19).
- HR H0 OD-1: foundation tables only in H0; each lane creates its own tables with RLS from its first migration.

- **DS-S2 (FYI, reversible, D-139 #8, 2026-12-11):** the App will reopen the last company you chose on this device (stored as an id only, cleared at sign-out, never for an Enter-company session). When you want it: schedule a small backend slice so the company list can show country · currency · franchise per company (backlog row 2026-12-11).
- **DS-S6a (FYI, reversible, D-139 #9/#9a, 2026-12-11):** your answer (circleMinus for Remove line) is recorded and changes RA-3 in S6a-1. Fable also decided, for you to reverse if you disagree: period Reopen moves from the period row into its panel, and the year card's lone ⋯ becomes a labelled button (Draft §4.6); the phone dock follows CO-C2 (two buttons plus ⋯, one new spec sentence); a new offline-strip sentence "We couldn't get an answer from the server. Try again." When you can: a native check of its nb/sv/da words.
