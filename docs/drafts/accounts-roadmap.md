# Accounts roadmap

Status: **Approved Accounts roadmap. Decisions 1–16 (§7) decided by Jabran 2026-11-21** (decision 16 answered earlier the
same day). The body (§1–§6) follows those decisions. This roadmap feeds ROADMAP-P (the one product roadmap, state:29).
Written 2026-11-21 (batch 2, Opus). Brief: `docs/agents/accounts-roadmap/brief.md`. Read only: both code repos at
`origin/phase/4` (BackEnd `e36b6c6a`, App `bff8d14c`) and `origin/main` (BackEnd `c6d5a6ff`, App `370ad7a6`).

Short names: **BE** = `NeoERP-BackEnd`, **App** = `NeoERP-App`, **WS** = this workspace.
`roadmap:N` = `BE/docs/api/accounts-roadmap.md` line N. `backlog:N` = `WS/docs/backlog.md` line N.
`state:N` = `WS/PROJECT-STATE.md` line N. `gates` = `BE/docs/operations/hosting-and-go-live-requirements.md`.
Size: S (days), M (1–2 weeks), L (more). Risk: **money**, **security**, **statutory**, or none.

## 1. Product direction

- Built for large multi-company customers from day one, sold by module (`WS/docs/large-customer-roadmap.md:7`).
- Every large-customer feature is optional per company and off by default (same file, line 11).
- The large-customer quality bar is not lowered for any business: Phase 5b and G.12 stay in the normal build order,
  and the money, security, pen-test and accountant gates apply to every customer (decision 2).
- Multi-company groups are welcome from day one, each company with its own books and the multi-company close board
  (5b.2); no customer that depends on consolidation or inter-company automation before Phase 7 (decision 15).
- Dimensions, budgets and reporting are core: ADR-021 accepted; ADR-022 and ADR-023 still Proposed in their files
  (`BE/docs/adr/ADR-022-budget-control.md:5`, `ADR-023-reporting-layer.md:5`). ADR-022 stage 1 is accepted before
  budgets (4.17); ADR-023 at the start of Phase 5b (decision 3).
- No pilot customer and no single first country. The first market group is **Pakistan and the Nordic countries
  (SE, NO, DK, FI, IS) together**, then other EU countries, then other countries (§7 correction note). The old launch
  order SE → NO → PK → FI → IS → DK (roadmap:92) is withdrawn. Where a country order is needed, this roadmap uses
  **PK → NO → SE → DK → FI → IS** (as Payroll D1; decisions 9 and 13).
- NeoERP will offer public APIs to third parties; the first one (5.13b) waits for a public API platform ADR (decision 6).

## 2. Naming: old phase numbers against today's

The approved build table (roadmap:84-92, 2026-10-10) uses phase numbers that no longer match the work. It gets a
short "superseded" amendment that points here (decision 4).

| Today | What it holds | Old table |
|---|---|---|
| Phase 3 (done, on `main`) | B, C, M5, SB2d dimensions, OI, OBI CSV/Excel | Phases 1–3 |
| Phase 4 (now) | A4, QA batch 2 (R01–R34), approval limits through S6 and app P2, DOCS-2, owner switch; own PR to `main` (decision 1) | old 4 = A5 + A4 |
| Phase 4b | Platform lane, account dimension rules, spreading, allocations, budgets; own PR (decision 1) | new |
| Phase 5 | Documents and e-invoicing first, then bank, FX and payment files (roadmap:69); posting core and A5 (decisions 5, 6, 7) | old 5 (A5 from old 4) |
| Phase 5b | Controls and close (roadmap:70), fixed assets | new |
| Phase 6 | Tax returns and statutory files per country, starting right after document output (decision 9) | old 6 |
| Phase 7 | Intercompany and consolidation (roadmap:71), firm slot in the build order (decision 15) | new |

## 3. Inventory: every Accounts spec and API doc

19 app specs (`App/docs/design/specs/accounts-*.md`), 28 API docs (`BE/docs/api/accounts-*.md`) and the old
`BE/docs/api/accounts.md`.
Many headers still say "not built" although the code is built. State below comes from migrations and code, not headers.
Migrations: `BE/services/accounts-service/src/main/resources/db/migration/`.

| # | Slice | App spec | API doc | State | Evidence |
|---|---|---|---|---|---|
| 1 | A0 setup and go-live | a0 | a0 | Done (main) | V6–V9 |
| 2 | A1 journals | a1 | a1 | Done (main) | V10; API header "built (CP-A1.1, 1f85eb6)" |
| 3 | A2 TB, ledger, periods | a2-a3 | a2 | Done (main) | V11; App `presentation/periods`, `reports/tb`, `gl` |
| 4 | A3 statements, year-end | a2-a3 | a3 | Done (main); header still says draft | V13, V20; App `presentation/yearend`, `reports/statements` |
| 5 | A3b cash flow | a2-a3 | (in a3) | Done (main) | V14; `service/report/cashflow/CashFlowReadService.kt` |
| 6 | H-SE SIE 4 | h-se | h-se | Done (main); header still says draft | V16, V17, V19; `service/sie`, App `reports/sie` |
| 7 | OBI opening-balance import | ob-import | ob-import | CSV/Excel done (main); SAF-T reader (CP-OBI.3) not started | V64; API header line 3 |
| 8 | OI opening items at go-live | opening-items-import | opening-items-import | Done (main); API header says app not built, but it is | V34, V38; App `presentation/openingimport` |
| 9 | B receivables (+ M5) | b-c | b | Done (main) | V26–V30, V52–V55, V59 |
| 10 | C payables (+ M5) | b-c | c | Done (main) | V31–V33, V45, V49–V51, V56–V58 |
| 11 | Payment reference agreements | — | reference-agreements | Done (main) | V50 |
| 12 | Packs 2026.2 / .3 / .4 / .5 / .5-pk / .5-tax | — | packs-2026-2, -3, -4, -5, -5-pk, -5-tax | Done (main) | V12, V15, V42, V46, V47, V48 (Kotlin migrations) |
| 13 | Dimensions on lines | dimensions | (ADR-021) | Part done: storage, maintenance, pickers (main). Not started: account rules D6, department, branch default cost centre | V60–V65; backlog:320 |
| 14 | A4 journal productivity | a4 | a4 | Done (main). Leftovers not started (UI); QA-B2 fixes open | V67–V69; backlog:390; state:20 |
| 15 | AL approval limits | approval-limits | approval-limits | In progress: S1–S4 + app P1 done (S3 on main, S4 on phase/4). S5, app P2 and S6 acceptance open (roadmap:121) | V70 (main), V71 (phase/4); App `presentation/approvallimits`; state:25 |
| 16 | Allocations | allocations | — | Not started (draft spec) | no allocation-key code; spec status line |
| 17 | Spreading schedules | (none) | (none; out of A4, `api/accounts-a4.md:88`) | Not started, no spec | `domain/recurring/Schedule.kt:8` leaves room |
| 18 | Budgets stage 1 | budgets | — (ADR-022 Proposed) | Not started | no budget code in accounts-service |
| 19 | Integrations + import with dimensions | integrations | — (ADR-021 Q13/Q14 open in the ADR; answered in decision 6) | Not started | ADR-021 status line |
| 20 | Multi-currency | multi-currency | — | Not started | spec status line |
| 21 | Fixed assets | fixed-assets | — | Not started | no fixed-asset code in accounts-service ("depreciation" appears only in chart and layout data) |
| 22 | Bank feeds + payment files (D3/PF-1) | bank-feeds | — | Not started | spec status line |
| 23 | D + D2 bank and cash | d-e | d | Not started (draft) | API header line 6 |
| 24 | E tax report and returns | d-e | e | Not started (draft) | API header line 3 |
| 25 | Document output + e-invoicing | docout | docout | Not started (approved G-5). FBR states and Noop provider done (F1) | V59; `App/.../accounts-docout.md` §0 |
| 26 | Attachments | attachments | attachments | Not started (draft) | API header line 3 |
| 27 | A5 payroll posting (AccountsPostingV2) | — | a5 | Not started (approved G-7). Machine posting v1 exists | `delivery/http/internal/postings/MachinePostingController.kt`; API header line 3 |
| 28 | H-NO, H-DK, H-PK, H-FI, H-IS | — | h-design | Not started (design draft) | API header line 3 |
| 29 | F franchise charges | — | f-design | Not started (design draft) | API header |
| 30 | G group view | — | g-design | Not started (design draft) | API header |
| 31 | Reference docs | — | decisions-for-jabran, roadmap, accounts (superseded by a0) | Reference only | `api/accounts.md:3` |

Not placed in a phase: row 31 (reference docs). Every other row is in §4.

## 4. Phases

### Phase 4, rest (now)

Phase 4 = QA batch 2 (R01–R34), approval limits through S6 and app P2, DOCS-2 and the owner switch. It merges to
`main` with its own PR (4.19). The other items of the 2026-11-16 order (backlog:389) move to Phase 4b (decision 1).

| # | Item | Why here | Depends on | Size | Risk |
|---|---|---|---|---|---|
| 4.1 | GATE-0 machine gates (verify.sh, pre-push, money invariant check, tenant arch test on 8 services, risk paths) | Approved first step of batch 2 (state:21). Running in `NeoERP-worktrees/lane0-be` | — | M | money, security |
| 4.2 | QA-B2 fix lanes R01–R34, layout and wording (`docs/agents/qa-round1-retest/fix-list.md`) | Approved 2026-11-20 (state:20); range R01–R34 per decision 1 | 4.1 | M | money (R12), data |
| 4.3 | R29: classify 60 outbound repositories and ports for company scope (fix-list R29, `5d33c65`) | Lane 0 finding, inside the R01–R34 range; ratchet before Phase 4 PR | 4.1 | S | security |
| 4.4 | DOCS-1 docs clean-up | Done: merged in `16112eb`; state row closed in `e2a71d5` (master) | — | S | none |
| 4.5 | DOCS-2 user and developer pages for A4 features, refunds, write-offs | Jabran 2026-11-21 (state:23). Worktrees `docs2-app`, `docs2-be` hold briefs only | 4.2 | M | none |
| 4.6 | ISO-1: ADR-026 row-level security | Answers ERP-Q4. Draft on branch `phase/4-b2-iso1` (e2f87a5); ADR-026 accepted 2026-11-21 (decision 3) | — | S (doc) | security |
| 4.7 | AL S5 payments and refunds (accounts V75) | After QA-B2 (Jabran 2026-11-21, state:44) | 4.2 | M | money |
| 4.8 | AL app P2 steps card, then S6 acceptance (roadmap:121) | Follows S5 (state:25) | 4.7 | M | money |
| 4.9 | AL small reads: decide-roles read, `confirmedByUserId` (backlog:392-399) | Finish AL in one go | 4.7 | S | security |
| 4.10 | A4 leftovers: Automatic reversals tab, "{n} recurring journals need you" notice (backlog:390) | After A4 click-through. Not started (UI); access rules and data layer present (`presentation/RecurringAccess.kt`, `data/remote/ScheduledReversalsApi.kt`) | 4.2 | S | none |
| 4.11 | Switch "Owner may not post own journal" + self-approval report (AL-D18) | First in the approved order (backlog:389); last Phase 4 item (decision 1). Not built: V71 only records `owner_self_approval` | 4.8 | S | money |
| 4.18 | Report and QA1 follow-ups: journal listing exact dates, phone period line, TB hint, P12/P13 note, older layouts, QA1 leftovers G15/G19/G25/G30/G44 (backlog:395-412); NO domestic bill defaults to an import VAT code, needs company default tax codes (backlog:327) | Small, same screens as QA-B2 | 4.2 | S–M | money (tax default) |
| 4.19 | Phase 4 PR to `main` (one PR per repo) | Branch-per-phase rule; Phase 4 has its own PR (decision 1) | 4.1–4.11, 4.18 | S | — |

### Phase 4b: platform and planning

Own PR to `main` (4.20). Order: platform lane, account dimension rules, spreading, allocations, budgets
(decision 1; backlog:389).

| # | Item | Why here | Depends on | Size | Risk |
|---|---|---|---|---|---|
| 4.12 | Platform lane: ADR-025 RT-0..RT-2, ADR-024 Stage 0 (backlog:347) | Phase 4b, in parallel with the account-dimension chain (approved order, backlog:389; decisions 1 and 3) | ADR-024 and ADR-025 accepted, with ADR-025 additions A1 event snapshots, A2 `Prefer` header, A3 the rule after the foundation (decision 3; backlog:385; state:26) | L | security (notifications carry data) |
| 4.13 | RT-3..RT-5: SSE hub, app realtime, first Accounts screens (backlog:348) | Follows RT-0..RT-2 in the platform lane | 4.12 | M | none |
| 4.14 | Company dimensions per account: D6 Required/Optional/Not used, range rules, branch default cost centre (backlog:320) | Allocations and budgets read these rules | SB2d (done) | M | money (posting refusals) |
| 4.15 | Spreading schedules (prepaid costs, deferred income) | Approved order (roadmap:68). No spec yet | 4.14; reuse `domain/recurring` | M | money |
| 4.16 | Allocations v1 (AC-ALC): fixed %, key tables (e.g. floor area) and "from the ledger" shares (decision 14) | Approved order | 4.14, 4.15 (shared run table). Headcount key comes later with L.9, after HR v2 H1 (decision 14) | M | money |
| 4.17 | Budgets stage 1 (AC-BUD): versions, grid, budget vs actual vs forecast, variance flags | Approved order; core for large customers | ADR-022 stage 1 accepted before 4.17 (decision 3); 4.14 | L | none (never posts) |
| 4.20 | Phase 4b PR to `main` (one PR per repo) | Own PR (decision 1) | 4.12–4.17 | S | — |

### Phase 5: documents and bank

Phase 5 starts right after Phase 4 merges (4.19). Before it starts, Jabran decides the three vendor choices: the Peppol
access point (D-121/D-123) and the PK FBR route (D-125). The comparisons are prepared in `docs/agents/vendor-choices/`
(branch `phase/4-b2-vendors`); the Pakistan FBR/PRAL sandbox paperwork starts early (decision 10).

Order: document output (5.1) and NO e-invoice send and receive (5.2, 5.3) come first (decision 7). The tax returns
(6.1) start right after 5.1 (decision 9). The AccountsPostingV2 core (5.13a) is built early in Phase 5, with A5 (5.15)
as first user, timed by Payroll v2 P2 (decisions 5, 6). The outside-systems API (5.13b) comes after D (5.6), preceded
by a public API platform ADR (decision 6). The other rows follow in table order unless a dependency says otherwise.

| # | Item | Why here | Depends on | Size | Risk |
|---|---|---|---|---|---|
| 5.1 | Document output: invoice and credit-note PDF per country (AC-DO). Folds M5 items: signed subtotals (backlog:243), customer-language line text (backlog:283), advance receipt text (backlog:251) | Old phase 5 (roadmap:90); first in Phase 5 and the base for NO EHF, PK FBR and SE/DK/FI Peppol (decision 7) | Phase 4 PR (4.19) | L | statutory |
| 5.2 | E-invoice send: NO EHF (required, gates L-1), DK, FI, IS; SE Peppol BIS / Svefaktura (the SE gate, roadmap:154, asks only for document output) | First in Phase 5 with 5.1 (decision 7); NO law in force 2027-01-01 (gates L-1). Not a promise of delivery by that date: Phase 4 finishes first | 5.1; Peppol access point D-121/D-123 chosen before 5.2 (decisions 7, 10); P-9 mail; H-7 DPA | L | statutory |
| 5.3 | NO e-invoice receive (Peppol) | First in Phase 5 with 5.2 (decision 7). NO gate needs both send and receive (roadmap:22-23, 154): no NO company live without 5.2 and 5.3; statutory receiving date 2030-01-01 (gates L-2, backlog:287) | 5.2 | M | statutory |
| 5.4 | FBR Digital Invoicing provider F2 (PK): send at approval, dispatcher hardening, PK-REF, PK-ADVANCE, PK-CANCEL (backlog:276, 278; roadmap:36-43); **PK buyer tax profile (must, Jabran 2026-12-04):** buyer registration type, province, ATL check for 4 % further tax (STA s.3(1A)), walk-in handling, and the unregistered-distributor CNIC/NTN check (STA s.23(1)(b), s.8(1)(m): manufacturer or importer seller, no threshold), per `docs/drafts/pk-sales-tax-buyer-cnic-rule.md` and its 3 adviser points | PK go-live blocker (gates L-3, ACC-R25); builds on 5.1 (decision 7) | 5.1; FBR route D-125 decided before Phase 5 (decision 10) | L | statutory, security (token) |
| 5.5 | Attachments (AC-AT) on journals, bills, later bank entries | Vouchers are bookkeeping records; DK needs them (ACC-R2) | ADR-020 (accepted); P-1 object storage; P-3 ClamAV; ACC-R1 (off in NO/IS until C4); ACC-R26 rescan | M | security (uploads) |
| 5.6 | D + D2 bank and cash (with ACC-D-LANDED, "Accounts prerequisites for Purchasing, Inventory and Sales"): bank accounts, transfers, reconciliation, camt.053 and PK CSV import; match on both references (backlog:280); bank entries under approval limits (`WS/docs/agents/approval-limits/plan.md:12`). Payroll, tax and contribution payable clearing (roadmap:125) is built in Phase 5 when A5 (5.15) lands (decision 5) | Old phase 5; daily need | B, C (done); AL (4.8); 5.15 for payroll-payable clearing | L | money |
| 5.7 | Bank reconciliation reviewer sign-off (`BANK_RECONCILIATION.REVIEW`) + setting to make `BANK_NOT_RECONCILED` block the close (roadmap:69) | Finance-gap amendment | 5.6 | S | money |
| 5.8 | Payment files D3 / PF-1 (pain.001, Bankgirot, PK formats) + standing bank rules (AC-BF) | Finance-gap amendment (roadmap:69) | 5.6; PF-1 shared with Payroll (roadmap:142) | L | money, security |
| 5.9 | Multi-currency (AC-FX): FX documents, currency bank accounts, realised FX, revaluation with auto-reversal, close check | Finance-gap amendment; rated "Must" for companies with foreign suppliers (`WS/docs/agents/finance-gap-check/report.md:104`, written under the withdrawn SE-pilot assumption) | 5.6; A4 auto-reversal (done) | L | money |
| 5.10 | RT-6 real e-mail, RT-8 FBR and e-invoice status events; statement import and payment files as action-id jobs (backlog:349) | Phase 5 per the ADR phasing | 4.12; P-9 | M | security |
| 5.11 | Advance deductions across a VAT rate change (ACC-R19) | Phase 5; due before the first production customer or 2027-07-01, whichever comes first (decision 11) | B, C (done) | M | money, statutory |
| 5.12 | Next pack edition: advance accounts take project/cost centre/free dimensions (backlog:268); PK-WHT statutory rates (backlog:296); C18 overlay `role_code` fix (backlog:289) | Collected pack fixes | pack loader (done) | S | statutory |
| 5.13a | AccountsPostingV2 core, with A5 as first user. Exactly-once posting from every service: the source service writes the posting request in an outbox in the same transaction as its document; one idempotency key per source line (ADR-018 §5), unique in Accounts, so a retry never posts twice; retries until Accounts answers; each source document shows its posting status (waiting, posted, refused with reason); a daily tie-out per source (stock vs GL, pay run vs journal, POS day vs journal); an alert and list for anything waiting or refused too long | Early in Phase 5 (decision 6); large-customer priority 1 (`large-customer-roadmap.md:32-33`) | Machine posting v1 (done) | L | money |
| 5.13b | Outside-systems integration posting API + import with dimensions (AC-IP). Q13 = `accounts.integration.write`; Q14 = draft by default, a company admin may switch a named client to direct posting for named journal types | After D (decision 6); the first public API | 5.6; 5.13a; public API platform ADR (client registration per company approved and revocable by the admin, narrow scopes per API and company, drafts by default for outside postings, rate limits, an audit of every call, idempotency keys, webhooks on the notification service ADR-025, versioning, a sandbox and developer docs) | L | money, security (machine clients) |
| 5.14 | Invoice and bill reversal: AR invoices cannot be reversed through the API; a reversed bill with advance deductions must restore the advance (backlog:265) | No slice holds it; D matching needs clean reversals | B, C (done) | M | money |
| 5.15 | A5 payroll posting (AccountsPostingV2 by role), plus D clearing of payroll, tax and contribution payables (roadmap:125). The A5 contract is refreshed now with the HR/Payroll v2 work (P0) | Named Phase 5 item, timed by Payroll v2 P2, built regardless of which customers buy Payroll (decision 5). Launch gate (roadmap:154): payroll posting built and tested before Payroll is offered to any customer | Payroll v2 P2 (rebuild started 2026-11-21, state:46, decision 16); 5.13a; 5.6 | L | money, statutory |

### Phase 5b: controls and close

In the normal build order for every business, not only when a large customer appears; done before the first large
customer (decision 2). ADR-023 is decided at the start of Phase 5b (decision 3).

| # | Item | Why here | Depends on | Size | Risk |
|---|---|---|---|---|---|
| 5b.1 | Balance-sheet reconciliation workbench (BS-REC) with close check | roadmap:70 | 5.6, 5.5 (evidence) | L | money |
| 5b.2 | Close task list (CLOSE-T), multi-company close board, report-pack sign-off; live board with notifications (backlog:350) | roadmap:70; groups welcome from day one (decision 15) | A2 checks (done); 4.13 | M | none |
| 5b.3 | Segregation-of-duties matrix + quarterly user access review (user-service) | roadmap:70 | AL (done) | M | security |
| 5b.4 | Audit log export + full journal export with control total tying to the TB | roadmap:70 | A2 exports (done) | M | none |
| 5b.5 | Trend P&L by month and dimension | roadmap:70 | A3 (done); dimensions | M | none |
| 5b.6 | First-year comparatives from last year's TB (D-104) | roadmap:70 | OBI (done) | S | none |
| 5b.7 | Fixed assets (AC-FA): register, depreciation runs, disposal, capex vs budget, **tax depreciation book** in the same feature (books vs tax per asset: NO saldo groups, SE 30 %/20 % rules, PK Third Schedule rates; closes the spec gap `accounts-fixed-assets.md:37, 438, 446`) | Decision 8: Phase 5b; depreciation is a monthly close step. Recurring journals are only a stopgap for a company that goes live before 5b is done | 4.14, 4.17 (capex view) | L | money, statutory |

### Phase 6: tax returns and statutory files (per country)

All six countries of the first market group. E starts right after document output (5.1), not at the end of Phase 5,
in the order PK → NO → SE → DK → FI → IS; the "Paid" step joins when D (5.6) is built (decision 9). The gate needs
"Phases 1–6 for that country" (roadmap:154).

| # | Item | Why here | Depends on | Size | Risk |
|---|---|---|---|---|---|
| 6.1 | E: VAT report and return files for all six, in the order PK Annex A/C, NO MVA-melding, SE momsdeklaration, DK, FI, IS (decision 9); EU sales lists; return flow Prepare → Check → Approve → File → Paid → Locked (backlog:277) | Launch gate per country (roadmap:154) | 5.1; B, C (done); 5.4 for PK; 5.6 for the "Paid" step | L | statutory |
| 6.2 | H-NO ∥ H-DK SAF-T (one engine); account name rule (backlog:313); ACC-R3, ACC-R22; DK SAF-T 2.1 from 2027-01-01 (ACC-R2), a go-live condition for Danish companies (decision 9) | NO, DK launch gates | 6.1; file store | L | statutory |
| 6.3 | H-PK, H-FI, H-IS statutory files not covered by E | Per-country launch, in the country order above | 6.1 | M | statutory |
| 6.4 | OBI SAF-T reader (CP-OBI.3) | Built with H-NO ∥ H-DK (`api/accounts-ob-import.md:3`) | 6.2 | M | money |
| 6.5 | PK-ANNEX-C close gate, PK-FED fields (roadmap:42-43) | PK launch | 5.4, 6.1 | M | statutory |

### Phase 7: intercompany and consolidation

A firm slot in the build order, not "Later" (decision 15): Inventory's linked inter-company transfers (INV-4b) need it.
Until it is built, no customer may depend on consolidation or inter-company automation.

| # | Item | Why here | Depends on | Size | Risk |
|---|---|---|---|---|---|
| 7.1 | Intercompany postings, intercompany reconciliation, consolidation with eliminations and currency translation (rework G) (roadmap:71; was L.2) | Decision 15; INV-4b needs it | 5.9; G-scope ADR | L | money |

### Later, or timed by other modules

| # | Item | Why later | Depends on | Size | Risk |
|---|---|---|---|---|---|
| L.3 | F franchise charges | After launch (roadmap:94) | FT-1, F-D1..D8, ADR-017 (roadmap:155) | L | money |
| L.4 | G franchise group view | After launch | Group-scope ADR, G-D1..D6, A3b (roadmap:156) | M | none |
| L.5 | Budgets stage 2: check, reserve, commitments | Needs Purchasing, HR hiring or Expenses (AC-BUD §1) | 4.17; ADR-022 stage 2 | L | money |
| L.6 | ADR-023 reporting store, dashboards, scheduled reports | ADR-023 Q1–Q13 open; ADR-023 is decided at the start of Phase 5b (decision 3) | ADR-023, ADR-024 | L | security (permissions carried) |
| L.7 | Live bank feeds (bank APIs) | "Not on the roadmap yet" (roadmap:182) | 5.6 | L | security |
| L.8 | Imported invoices and bills as documents for Accounts-only companies (ADR-021 Q16) | Large-customer priority 2 | B, C | M | money |
| L.9 | Department dimension from HR, allocation headcount key | Timed by HR v2 H1, not "Later" (decision 14): HR v2 gets the read "employees per cost centre or department on a date" in its design now (backlog:320) | HR v2 H1; 4.16 | M | none |
| L.10 | Branch-limited access (backlog:361) | "Later, platform lane" | user-service | M | security |
| L.11 | Hash-chained ledger evidence (backlog:288); retention purge and holds (ACC-R6) | With the retention work | attachments, H | L | security, statutory |
| L.12 | GRNI clearing moves to Purchasing (backlog:242, M5 D7) | With Purchasing | Purchasing module | S | money |
| L.13 | Per-user "Language and formats" (backlog:411); working-branch preference (backlog:362) | Only if customers ask; "later, optional" | — | S | none |
| L.14 | Payee verification provider go-live: reason + second-person exception for NOT_POSSIBLE / NOT_VERIFIED (ACC-R17) | Provider go-live per country | C (done) | M | money, security |

L.1 (A5) is now 5.15 and L.2 (Phase 7) is now 7.1.

### Accounts prerequisites for Purchasing, Inventory and Sales

Added 2026-12-17 (Purchase round 4; L-512 H1, L-514). **One** list of the Accounts work that Purchasing
(`docs/drafts/purchase-scope.md` §6.1), Inventory (`docs/agents/inventory/inv-0-plan.md` §4) and Sales
(`docs/drafts/sales-scope.md` §5.2, §6.1; added in Sales round 2, L-528 M1, 2026-12-17) need. The plans link here and
do not keep their own list. The heading was "… for Purchasing and Inventory" until Sales round 2; older citations of
that name mean this section. Much of it is written in Accounts contracts (C-27, C-28, C-6, C-9) but **not
built**. Code facts are at BE `origin/develop` `98886f97` (2026-12-17); C lines are 3 higher there than at `ef98c813`.
- accounts-service has four internal controllers only (books state, cost centres, events, machine postings).
  `git grep` in `services/accounts-service/src/main/kotlin` finds no `sourceApproval` and no `receivedValue`.
- `BillRules.kt:58`: "Not here (reported): GRNI lines (SC8)". `BillBodies.kt:18` refuses fields of slices not built
  yet.
- C's slice SC8 (`accounts-c.md:1488`) holds the service API and the GRNI lines. It defers the GRNI control-kind row,
  `allowed_modules` and the account reclassification to the first Purchasing/Inventory checkpoint.
- `control_kind_owners.control_kind` is `VARCHAR(16)`, with CHECK AR, AP, BANK, TAX, INVENTORY, PAYROLL, INTERCOMPANY
  (`V10__a1_journals.sql:51-53`). The GRNI pack role has control `none` (`packs/2026.2/account-roles.csv:29`).

| Id | What | Needed before | Source | Size | Risk | Owner |
|---|---|---|---|---|---|---|
| ACC-PIN | Pinned machine clients: `allowedClients` from the pinned-client config, with the Inventory client added; a start-up test | INV-2 | INV-0 §2 (P1) | S | security | whoever is free; Accounts lane |
| PACK-INV | Edition 2026.6 in three PRs (BE `docs/agents/pack-inv/define.md`): <br>• **S1 UNITS-REF**: `shared/reference-pack`, BASE release: units (+ packaging), roles incl. `INVENTORY_PROVISION` and `ACCRUED_PURCHASES`, role countries, category slot offers; parity test <br>• **S2** tax data: tax classes per country with dated domestic mapping (`line`, `rate_rule` columns final), PK excise (FED) headings, PK FBR sale types <br>• **S3** Accounts delta: roles loaded by name, provision and accrued-purchases mappings, SE provision account, item tag on COGS, `INVENTORY_ADJUSTMENT` and PPV | S1+S2: INV-1.2; S3: INV-2 (item tag), INV-5 (provision), PUR-11 (accrued purchases) | INV-0 §2 (P6, P9); Purchase §5.2; inv-1-define D5, D6 | M ×3 | money, statutory | Accounts lead (new Mac) |
| ACC-EXCISE | Excise on documents: FED tax codes per basis (ad valorem, retail price, specific per unit), dated rates per heading, a FED payable role and its chart accounts, FED computed on B lines from the item's `exciseCode`, "in sales tax mode" per heading; country-neutral (Nordic excise later uses the same kind) | PK SAL-5 (Pakistani invoices with FED) | Federal Excise Act 2005 First Schedule; BE pack-inv define §1, C7 | M | statutory, money | Accounts lead |
| RETENTION-REF | Retention per country and record class as a shared reference kind, read by every module (Purchase IX11); Accounts loads its `retention_rules` from it (lockstep, rule 11); NO § 13 as dated rows (the new text, lov 19. juni 2026 nr. 39, is enacted, so the rows can be written whenever the slice runs); aligned with `accounts-attachments.md:66-80` | PUR-0 | Purchase IX11, NO5; ACC-R6 | S | statutory | Accounts lead |
| ACC-ITEM-LINES | Closing lines carry the item; a blocking check with a code; `itemAllowed` for source INVENTORY | INV-2 | INV-0 §2 (P8, G10), §4 | S | money | whoever is free; Accounts lane |
| ACC-STOCK-LOCK | INVENTORY made a sub-ledger-only control kind after use, with the two named exceptions. It reuses `subledger_only_after_use` (`V25__sb2a_engine_amendments.sql:54-59`) | INV-2 | INV-0 §2 (G3) | S | money | whoever is free; Accounts lane |
| ACC-CONTROL-KINDS | GRNI and the landed-cost clearing kind become **protected control kinds**: <br>• added to the CHECK of `V10__a1_journals.sql:51-53` <br>• `control_kind` widened from `VARCHAR(16)` (`V10:52`, `V6__a0_baseline.sql:46`, `:79`), or a short kind code is used, because `LANDED_COST_CLEARING` has 20 characters <br>• the pack roles' `control` set (`account-roles.csv:29`) <br>• kinds pinned in `PostingClientsProperties.controlKinds` <br>• `subledger_only_after_use` reused <br>• C-27's named test `manualJournalOnGrniRefusedOnceUsed` written (`accounts-c.md:1460`, no hit in `services/`) | INV-3 and PUR-4 | INV-0 §4 (M2); Purchase verdict H1 | M | money | whoever is free; Accounts lane |
| ACC-CONTROL-KINDS (added bullet) | • `LANDED_COST_CLEARING` role (INV-0 J3) in the shared reference BASE release that ships this row, with its protected control kind and its clearing accounts per chart, loaded by the Accounts migration of the same PR (rule 11) | INV-3, PUR-4 | INV-0 J3 | — | money | as the row |
| ACC-STOCK-LINES | Stock lines on bills: <br>• C-27's GRNI bill line built (`receivedValue`, `source_line_id` to the Inventory Receipt line, source INVENTORY beside PURCHASING) <br>• the new `LANDED_COST` bill-line kind beside `NORMAL`, `ADVANCE_DEDUCTION`, `GRNI` (`V31__c_payables.sql:598`), posted to the role and never picked by a person <br>• invoice line → Delivery link <br>• item and location checked against the display cache | INV-3; PUR-5 | INV-0 §2 (P13), J3; Purchase §5.2 | L | money | whoever is free; Accounts lane |
| ACC-PUR-API | C-27's service API for PURCHASING (`/api/internal/accounts/payables/…`, part of SC8), in three steps: <br>• suppliers read, plus quick add without bank details, before PUR-1 <br>• bill from a goods receipt or confirmation, with open items, before PUR-5 <br>• debit note from a purchase return before PUR-6 | PUR-1, PUR-5, PUR-6 | `accounts-c.md:362` (C-27), `:1488` (SC8) | L | security, money | whoever is free; Accounts lane |
| ACC-SOURCE-APPROVAL | C-28's `sourceApproval`: a Purchasing-created bill posts without an Accounts approver only when the order or receipt had two people, verified fresh (B C-48 is the Sales mirror) | PUR-5 | `accounts-c.md:363` (C-28) | S | security, money | whoever is free; Accounts lane |
| ACC-PUR-MATCH | The C amendments for matching: <br>• payment hold set and released by Purchasing <br>• order and order-line reference on bill lines (also docout C-21) <br>• stock bill line refused above the received-not-billed quantity ("awaiting receipt") <br>• the `NON_DEDUCTIBLE` tag on the PPV line <br>• ordinary lines when valuation is off <br>• with 5.9, C-27's FX split | PUR-5 (FX split with 5.9) | Purchase §5.2 | M | money | whoever is free; Accounts lane |
| ACC-D-LANDED | Accounts D's bank-out line (kind `BANK_OUT`, `accounts-approval-limits.md:29-30`) of line kind `LANDED_COST`, for duty and import taxes paid straight to customs (Pakistan: on the goods declaration), linked to receipts or a shipment | PUR-13 (Purchase decision 17); the Pakistani importer go-live gate | Purchase MN11; INV-0 J3; roadmap 5.6 | M | money, statutory (PK) | Accounts lane, with Accounts D (5.6) |
| AL-SHARED | The shared approval-limits definition (decided below); for Sales (D-209 item 3b) the five kinds `SALES_PRICE_OVERRIDE`, `SALES_CREDIT_RELEASE`, `SALES_INVOICE_PROPOSAL`, `SALES_RETURN`, `SALES_COMMISSION`, none auto-passes, Standard two-person rule in the first round, feature `SALES.SALES_APPROVAL_LIMITS` | INV-0e, PUR-0 and SAL-0 | Purchase verdict M5; INV-0 M1, G9; Sales re-check F5, F9 | L | security, money (two review seats, C9) | whoever is free; Accounts lane, decided by both leads |
| ACC-SAL-API | B §7.19's service API for SALES (`/api/internal/accounts/receivables/…`; 0 hits in `services/` at BE `dc9a1842`), in four steps: <br>• customer reads and quick add without bank details, before SAL-1 <br>• customer open items (credit exposure), before SAL-3 <br>• invoices, before SAL-5 <br>• credit notes against a posted invoice, before SAL-6; each credit-note line typed too (stock return → Inventory's customer-return line; price-only credit → the invoice line it corrects), the credited stock quantity never above the quantity received back (Sales re-check F10) <br>Built with: the header source is Sales' **invoice proposal** (its id makes the idempotency key), not one Delivery; each line carries a **source type** beside `sourceLineId` (Inventory Delivery line, Sales service-confirmation line, Sales order line for drop ship; a kit line names its kit Delivery group); the `accounts.sales_invoice.rejected` event written (today only a comment, `ArDocumentDraftService.kt:539`) | SAL-1, SAL-3, SAL-5, SAL-6 | `accounts-b.md` §7.19, C-47; Sales verdict M5 | L | security, money | whoever is free; Accounts lane |
| ACC-SOURCE-APPROVAL (Sales side) | B C-48's `sourceApproval` (0 hits in main code): a Sales-created invoice posts without an Accounts approver only when its invoice proposal had two different people, checked fresh. Same mechanism as the Purchase row above, built once | SAL-5 | `accounts-b.md` C-48, §5.5 (Jabran 2026-10-09) | S | security, money | with ACC-SOURCE-APPROVAL |
| B-REF | `buyerReference` (BT-10) and `orderReference` (BT-13) on invoices and credit notes, frozen at approval (design only today) | SAL-5 | `accounts-b.md` amendment B-REF | S | statutory | whoever is free; Accounts lane |
| ACC-SAL-TAX | A tax-proposal read: item tax class, customer tax profile, seller and buyer countries, date → tax code, second code, rate (the ADR-037 internal port `TaxCalculator`, "Partly" today). Needs PACK-INV's tax classes | SAL-3 | Sales verdict M6; ADR-037 D8 internal ports | M | statutory, money | Accounts lead |
| ACC-SAL-PRICE-INCL | A "prices include tax" flag on the B document and line, so B computes net and tax from a VAT-inclusive price on the server (MP-5); until built, VAT-inclusive price lists are not offered | SAL-1 for VAT-inclusive lists | Sales verdict M7 | M | money | whoever is free; Accounts lane |
| PACK-SAL | Pack rule per country and kind of supply for **invoice timing**: latest issue date after delivery, longest collective-invoice period, invoice before delivery allowed or not, separate invoice for a prepayment. NO: one month after delivery, monthly invoicing within fifteen working days, continuous services one month after the VAT period ends, metered up to one year, no sales document with VAT before delivery except the listed services (exempt and documented zero-rated supplies may be invoiced in advance) (bokføringsforskriften §§ 5-2-2 to 5-2-6); SE: intra-EU supplies by the 15th of the next month, construction by the end of the second month, collective invoices keep those deadlines (ML 17 kap. 14, 16-19 §§); DK: intra-EU by the 15th, a separate prepayment invoice, collective invoice within one month (momsloven §§ 52 a, 52 b; momsbekendtgørelsen § 58 stk. 6); EU: Directive 2006/112/EC Art. 222-223; PK: tax invoice at the time of supply, one per supply, real time; advance receipt invoice only for persons the Board notifies (STA s.2(1AA), s.23(1); STR r.150S(1)). Sources in `sales-scope.md` §12 | SAL-3 (prepayments, SO14) and SAL-5 | Sales verdict H1; re-check F6-F9 | S | statutory | Accounts lead |
| ACC-DROPSHIP | A drop-ship bill line: C posts it straight to cost of sales (COGS role) with the sales order line's dimensions and the sales order line as its source; no stock move, no GRNI (Purchase decision 16) | SAL-11, PUR-5 | Sales verdict M9; `sales-scope.md` §7.2 L9 | S | money | whoever is free; Accounts lane |
| ACC-DOCOUT-TYPES | Document output for Sales documents (quote, order confirmation, delivery note, pro-forma); NO from 2028-01-01: the buyer's organisation number required for bookkeeping-obliged buyers and sales documents sent to them (bokføringsforskriften § 5-1-2, § 5-2-1 (4)) | SAL-2 (PDFs); NO go-live from 2028 | Sales verdict M1, L4 | M | statutory | Accounts lane, with 5.1 |
| ACC-REMINDERS | Reminders and late-payment interest on receivables (B leaves them out, `accounts-b.md` §1); no row existed | Before the first customer that collects by reminder | Sales verdict M1 | M | money, statutory (interest law per country, not read) | Accounts lead |
| ACC-RECURRING | Recurring invoices in B (fixed lines, frequency, next and end date, price change), if Sales decision J7 = A | After J7 | `sales-scope.md` J7; `accounts-b.md` §1 | M | money | Accounts lane |
| ACC-SAL-UNBILLED | If Sales decision J6 = A: a pack role for revenue delivered and not invoiced, and a self-reversing journal drafted from Sales' delivered-not-invoiced list, which an accountant checks and posts (mirror of `ACCRUED_PURCHASES`); only where the country accountant confirms revenue at delivery (ERP-Q1) | SAL-8 | `sales-scope.md` J6, SAL-8; re-check F9 | S | money, statutory | Accounts lane |

**AL-SHARED: the approval-limits source — Decided by both leads 2026-12-17 (L-523/L-524).**
D-209 (`.review-channel/lead-decisions.md`, L-525).

Not a question for Jabran, except where C1 and C8 say so. Proposal from Purchase round 4, read by the new Mac
(`docs/agents/approval-limits/al-shared-read-newmac.md`, AGREE WITH CHANGES), with C1–C9 folded in as written there.
**AL** = BE `docs/api/accounts-approval-limits.md`.

*Facts:*
- Approval-limit policies exist for three kinds only: `JOURNAL`, `SUPPLIER_PAYMENT`, `CUSTOMER_REFUND` (AL `:167`).
  Bills "keep today's two-person rule" (AL `:30-31`). Payroll uses the same model for `PAYROLL_PAY_RUN` (AL §14).
- The shared model is pure Kotlin with no storage (`shared/approval-model/.../ApprovalTypes.kt:8-10`).
  - It refuses a policy without steps: "1–10 bands, 1–3 steps" (`PolicyChecks.kt:29`).
  - "Over" is strictly greater (`ApprovalBands.kt:8-10`).
  - What a kind may do is `ApprovalKindRules` (`ApprovalTypes.kt:200-209`).
- Storage exists twice, and the two copies differ:
  - Accounts: `V70__al_approval_limits.sql`, with confirm-alone.
  - Payroll: `V42__payroll_approval_limits.sql:69-93`, with no confirm-alone path.
- The kinds registry is shared in user-service (`iam.approval_kinds`, `V48__approval_stand_ins.sql:9-24`).
- Purchase (the touchless cap of decision 4) and Inventory (the auto-post limits of G9, INV-0 J4) each need "no
  approver below an amount". Jabran approved both uses; the leads decide the mechanism.

*Decision:*
1. **The amount.** A per-kind **pass-without-approval amount** (`autoPassBelow`) sits beside the bands, not inside
   them, so bands keep "1–3 steps" and `PolicyChecks` is unchanged for bands. It is NOT NULL and `>= 0`, with no
   "unlimited" value. The default is 0, and **0 means nothing passes without approval** (RULES §10). Each kind states
   its own extra conditions for passing:
   - Purchase bills: a three-way match within tolerance, plus the identity checks of decision 4.
   - Inventory: the auto-post rules of G9.
2. **C1 (money). A kind must opt in; money-out kinds never do.**
   - `ApprovalKindRules` gains `autoPassAllowed` (default false). `PolicyChecks` refuses `autoPassBelow > 0` for a
     kind without it (`VALIDATION`), as it refuses a relation step the kind cannot resolve (`PolicyChecks.kt:75-79`).
   - It is true today only for `BILL` (Purchase decision 4) and Inventory's G9 kinds (J4).
   - It is never true for `JOURNAL`, `SUPPLIER_PAYMENT`, `CUSTOMER_REFUND`, `BANK_OUT`, `PAYMENT_BATCH`,
     `PAYROLL_PAY_RUN`, `PURCHASE_REQUISITION`, `PURCHASE_ORDER` or `PURCHASE_RETURN` (D-R8; Purchase S9; verdict M2).
   - Turning it on for one more kind removes a two-person control. That is a money rule, so it is Jabran's
     (PRINCIPLES 7), and the list is pinned (check 3).
3. **C2 (money). Every unknown means "no pass".**
   - Feature off → Standard and 0.
   - Feature read unavailable → the stored **bands** and **no** auto-pass. SR-M5 calls the stored version
     "stricter"; with `autoPassBelow` it can be looser, so AL §5 is reworded: "when the feature read is unavailable,
     the stored bands apply and nothing passes without approval".
   - A kind's extra condition that cannot be read (match result, receiver, buyer, enterer, bank-detail state) → the
     item waits for an approver. It is never passed and never refused.
   - A raise never passes an item that is already waiting; that item keeps its snapshot.
4. **C3 (definition). The arithmetic is stated once, in the model.**
   - The amount basis of every kind is a non-negative figure in company currency, named in the kind's contract. For
     Inventory it is the absolute value change; a write-down is negative and would otherwise always be "below".
   - An item passes only when `basis < autoPassBelow`, **strictly**. So 0 passes nothing, a zero-value item included.
   - `autoPassBelow` may not be above the second band's `over`: more money never gets less approval (the rule
     `LIMITS_FEWER_STEPS` already keeps for bands).
   - The amount is stored on the immutable version row, NOT NULL DEFAULT 0 CHECK `>= 0`, inside the fingerprint, so
     the confirmer confirms the amount the proposer wrote. "No version" (Standard) is 0.
5. **C4 (storage). One shared part, used inside each service.**
   - A shared module on top of `approval-model` holds:
     - the reference tables (V70's shape plus `auto_pass_below`);
     - the propose / confirm / decline / withdraw / acknowledge service;
     - its endpoints, step-up rows and audit events.
   - Each service runs it in its own schema.
   - It is not one central store in user-service: every submit would then need a cross-service read, which AL §10.1
     rules out, and the last step could not share a transaction with the posting (AL §14).
   - Payroll moves to it, or its differences are written down as decided exceptions with a date.
   - If the shared module cannot carry several services' migrations, a conformance test compares each service's tables
     and endpoints to the reference. Inventory and Purchasing never hand-copy V70 or V42.
   - An architecture test makes sure no service defines its own (check 2).
6. **C5 (two-person control on the change). Accounts' pattern, exactly.**
   - Confirm alone is the **Owner's** only, while a fresh count finds no other confirm holder; unreadable → 503
     (AL §7.5 step 7). INV-0 G9's "the proposer confirms alone" is narrowed to this.
   - T3 applies to propose, confirm and acknowledge-alone. Each module has its own READ / UPDATE / CONFIRM codes (AL
     §4, §14); Inventory's auto-post limits move from `INVENTORY.VALUATION_SETTINGS.UPDATE` to the limits codes (new
     Mac's fix).
   - A raise of `autoPassBelow` is shown as "was / now" in the proposal and the History, like a band.
   - `BILL`'s `ownerOwnAllowed` starts from the company's `JOURNAL` flag, which bills follow today (OJ-1). It never
     starts from the Standard default true.
   - Each new service's deciders client is pinned to its own module's kinds and codes, with its own security review
     (AL §2.1 SR-M2, §14).
   - Absolute own-work bars (own count, J5; the buyer releasing a held bill, Purchase decision 3) are not part of this
     model. Their "last-resort Owner" sentence belongs in `standard-roles.md` beside rule 7.
7. **C6 (what was passed is visible).**
   - Each pass is recorded on the item: policy version, `autoPassBelow`, the basis amount, each condition and its
     result, the submitter; plus an audit event.
   - A "Passed without approval" report per kind, person and period, like the Owner's-own report (AL §7.2).
   - The split report (SR-L4) is built with AL-SHARED for auto-pass kinds.
   - Rule 7 in `standard-roles.md` gains one sentence naming this exception.
8. **C7 (carry-over and re-approval, Purchase decisions 6 and 7).**
   - Carry-over uses up the approved value: the orders made from one request together may not exceed it.
   - It is checked fresh when used: the source is still approved and unchanged.
   - It never fills more steps than the source approval had; if the target's band needs more, the missing steps are
     asked.
   - When the request's approver also creates the order, that is allowed and both are recorded: requester and
     approver are two people, and the order adds no new choice (same supplier, not above the value).
   - Re-approval on change only ever adds approval. Both are pure functions in the model, with tests.
9. **C8 (scope of `BILL`).** AL §1 says bills "keep today's two-person rule" (AL-D7 / D-189), and a `BILL` kind
   changes that sentence. In the first round bills get Standard plus `autoPassBelow` only, with no bands. This is
   recorded with a D-number in AL §1 and §16, and Jabran is told in one line (decision 4 covered the cap, not bands on
   bills).
10. **C9 (names).**
    - Registry kind `ACCOUNTS_BILL`, service kind `BILL`; the `kind` CHECK (AL `:167`) widens.
    - Each new kind names its `feature_code`, so "feature off" is defined per kind: `FINANCE.APPROVAL_LIMITS` for
      `BILL`, `PURCHASING.PURCHASE_APPROVALS` for the Purchase kinds, Inventory's still to be named.
    - T3 is named for propose, confirm and acknowledge-alone (C5).
    - The slice is money and rights, and it removes a safety control where a company turns it on, so it gets two
      review seats.
11. **New kinds:** `BILL` (Accounts); `PURCHASE_REQUISITION`, `PURCHASE_ORDER`, `PURCHASE_RETURN` (Purchasing);
    Inventory's G9 kinds. Each carries the 4.11 `ownerOwnAllowed` flag.

*The five automatic checks (PRINCIPLES 11):*
1. **Model tests** in `shared/approval-model` (beside `PolicyChecksTest`):
   - default 0, and 0 passes nothing, an amount of 0 included;
   - strictly below;
   - a negative basis is rejected;
   - a kind without `autoPassAllowed` is refused;
   - an amount above the second band's `over` is refused;
   - feature unknown → no pass.
2. **Architecture test** in BE `architecture-tests/` (beside `ApprovalGateArchitectureTest`):
   - only the shared part declares approval-limit tables, endpoints and the pass decision;
   - no service has its own column or setting for an auto-post, touchless or approval amount;
   - every `iam.approval_kinds` row has exactly one `ApprovalKindRules`, and the reverse.
3. **Risk-check pin** (`scripts/risk-check.sh`, `KNOWN_FILES`): the file that lists the `autoPassAllowed` kinds. A
   change fails until it is re-pinned in the same commit.
4. **Invariant query** per service, blocking the push (money guardrail): no posted document of a limited kind without
   a finished approval or a pass record whose basis is below that version's `autoPassBelow`. Zero rows.
5. **Database CHECKs:** NOT NULL and `>= 0` on the amount; the two-person CHECK as `V70:86-89`.

*Not verified (from the read):*
- The SAP release-conditions page was seen in a search result only.
- Whether a shared module can carry Flyway migrations for several service schemas (a plan question; the conformance
  test is the fallback).
- The App's limits screen.
- How many companies have a stored `JOURNAL` flag of false.

### Go-live lane (runs beside Phases 5–6; owner ERP lead unless named)

G.5–G.8 form one go-live hardening lane owned by the ERP lead, built before the hosted stage (decision 11).

| # | Item | Gate | Size | Risk |
|---|---|---|---|---|
| G.1 | ERP-Q4 RLS build | ADR-026 accepted 2026-11-21 (4.6, decision 3); before first production customer | L | security |
| G.2 | ERP-Q5 hosted secrets + P-4 secret store + P-25 machine-client secrets | First hosted stack | M | security |
| G.3 | H-1 provider pick, H-7 DPAs, P-2 KMS, P-7 backups, P-11 bucket expiry, P-26 memory limits, P-21/P-22 dimension cache sizing and restore runbook; P-1 object storage; deploy runbook: P-23 VACUUM after V61/V62, ACC-R10 recreate deploy and ACC-R12 quiet window for V18 | First hosted stack | M | security |
| G.4 | P-8 CI back on, P-16 Docker tests not skipped | Before the hosted stage | S | security |
| G.5 | ERP-Q3 money invariant checks on the stage, scheduled in production with alert; AR/AP control-difference alerts (backlog:255) | Hardening lane, before the hosted stage; green before first production customer | M | money |
| G.6 | Company-local "today" across Accounts + post-dated money rule (backlog:263, 266) | Hardening lane, before the hosted stage | M | money |
| G.7 | Read-only pages when a feature is off but records exist (backlog:270); FE-2 narrow membership check (backlog:272); auth Hikari leak (backlog:274-275) | Hardening lane, before the hosted stage | M | security |
| G.8 | Remove the D-202 subject fallback (backlog:371-372); ACC-R13/R14 key tests; ACC-R16 shared reveal limiter and P-14 upload quota per instance; P-12/ACC-R9 fileupload GA; ACC-R15 bank-change notices need real e-mail (with 5.10) | Hardening lane, before the hosted stage / multi-instance | S | security |
| G.9 | ERP-Q2 pen test (Jabran, vendor) | 4 weeks before first production customer, on the hosted stage | — | security |
| G.10 | ERP-Q1 accountant sign-off per country, six in the order PK → NO → SE → DK → FI → IS, each covering accounting, tax and payroll: first an AI double review (two independent reviewers, every rule against its official source with a link, plus the authorities' test systems where they exist: Skatteetaten VAT-return test, FBR sandbox, Peppol validators); then the local accountant reviews only the open points (unconfirmed GK points and a short sample test: one VAT return, one pay run) (decision 13); L-4 pack CHECKED; L-7 native read-through; L-6 | 6 weeks before that country's first customer | — | statutory |
| G.11 | P-20 agreement grace period | Before first paying customer | S | none |
| G.12 | ADR-024 Stage 1 (keyset paging, search indexes, pool sizes); P-19 ISAE 3402 control period starts | In the normal build order after Phase 5, for every business; done before the first **large** customer (decision 2) | L | none / statutory |
| G.13 | Country rows: PK ACC-R5, ACC-R24, H-6; NO ACC-R3, ACC-R7, ACC-R22; SE ACC-R4, ACC-R18, ACC-R23; DK ACC-R2; FI ACC-R20, H-4; IS ACC-R21, H-2 | Each country's first customer | — | statutory |

### Obsolete

`BE/docs/post-release-backlog.md` §5 (lines 57-69, dated 2026-04-01) lists 9 Accounts items. All are built or placed
above: AP/AR (rows 9–10), bank reconciliation (5.6), multi-currency (5.9), budgets (4.17), fixed assets (5b.7),
P&L/BS/cash flow (rows 4–5), close automation (5b.2), payroll journals (5.15), sales/purchase journals (B/C internal API,
ADR-018). The file is stale; it is marked superseded in the next BackEnd docs change (decision 12).

### Not placed (why)

- `backlog:245` M5-B1 follow-ups (1)–(5): done, merged in BE `8a4f3dc5` (plan `WS/docs/agents/m5-b1f/plan.md`).
- Gate P-24 SB2d load check: Done 2026-11-05 (gates P-24).
- Inventory row 31 (reference docs): not a slice.

## 5. Critical path to the first production customer

No first country is chosen; each country of the first market group (PK, NO, SE, DK, FI, IS) reaches its first customer
when its own gates are green ("Phases 1–6 for that country", roadmap:154).

1. Close Phase 4: GATE-0 → QA-B2 (R01–R34) → AL S5 → AL P2 and S6 → owner switch → Phase 4 PR (4.19), with DOCS-2
   and the follow-ups beside them. ADR-026 is accepted (2026-11-21).
2. Phase 4b on its own PR (4.20): the platform lane (4.12, 4.13) **in parallel with** account dimension rules → spreading →
   allocations → budgets (ADR-022 stage 1 accepted first), as in the approved order (backlog:389).
3. Vendor choices (D-121/D-123, D-125) decided by Jabran before Phase 5 starts.
4. Phase 5 from the Phase 4 merge: document output (5.1) → NO e-invoice send and receive (5.2, 5.3); PK FBR (5.4) and
   the other Peppol countries on the same base; posting core (5.13a) early, then A5 (5.15) when Payroll v2 P2 is
   ready; attachments, D + D2, multi-currency; ACC-R19 (5.11) before the first production customer or 2027-07-01.
5. Phase 6 from 5.1: E for PK → NO → SE → DK → FI → IS; the "Paid" step when D is built; H files per country.
6. Go-live: the hardening lane (G.5–G.8) and RLS (G.1) before the hosted stage (G.2–G.4).
7. Gates: ERP-Q3 green on the stage → ERP-Q2 pen test (4 weeks before) → ERP-Q1 for that country (6 weeks before its
   first customer, after the AI double review) → first production customer in that country. Payroll is offered to a
   customer only after payroll posting (5.15) is built and tested.

Phase 5b and G.12 are **included in the build order** (after Phase 5) for every business, not only when a large customer
appears; they must be done before the first large customer, and they do not gate the first customer of any size
(decision 2, Jabran 2026-11-21). Phase 7 has a firm slot in the build order (decision 15).

```mermaid
graph LR
  G0["4.1 GATE-0"] --> QA["4.2 QA-B2 R01-R34"] --> S5["4.7 AL S5"] --> P2["4.8 AL P2 + S6"]
  P2 --> OWN["4.11 Owner switch"] --> PR4["4.19 Phase 4 PR"]
  QA --> DOCS2["4.5 DOCS-2"] --> PR4
  QA --> FUP["4.10 + 4.18 follow-ups"] --> PR4
  OWN --> PLAT["4.12 + 4.13 Platform lane"] --> PR4B
  OWN --> DIM["4.14 Account dimension rules"] --> SPR["4.15 Spreading"]
  SPR --> ALC["4.16 Allocations"] --> BUD["4.17 Budgets"] --> PR4B["4.20 Phase 4b PR"]
  ADR22["ADR-022 stage 1"] --> BUD
  VEND["Vendor choices decided"] --> DO
  PR4 --> DO["5.1 Document output"] --> EINV["5.2 + 5.3 NO e-invoice send and receive"]
  DO --> FBR["5.4 PK FBR"]
  DO --> E["6.1 E returns PK, NO, SE, DK, FI, IS"]
  PR4 --> CORE["5.13a Posting core"] --> A5["5.15 A5 payroll posting"]
  PAY["Payroll v2 P2"] --> A5
  PR4 --> AT["5.5 Attachments"]
  PR4 --> D["5.6 D + D2 bank"] --> FX["5.9 Multi-currency"]
  D -.-> E
  D --> API["5.13b Integration API"]
  PADR["Public API platform ADR"] --> API
  CORE --> API
  PR4B --> B5["Phase 5b + G.12"]
  FX --> B5
  ADR23["ADR-023 decided"] --> B5
  FX --> P7["Phase 7 consolidation"]
  HARD["G.5-G.8 hardening lane"] --> STAGE["Hosted stage G.2-G.4"]
  ADR26["4.6 ADR-026 accepted"] --> RLS["G.1 RLS build"] --> STAGE
  STAGE --> Q3["ERP-Q3 invariants"] --> Q2["ERP-Q2 pen test"] --> Q1["ERP-Q1 per country"]
  Q1 --> FIRST["First customer per country"]
  EINV --> FIRST
  FBR --> FIRST
  E --> FIRST
  AT --> FIRST
  FX --> FIRST
  R19["5.11 ACC-R19"] --> FIRST
```

## 6. Counts

- Specs and API docs: 48 (19 app, 28 `accounts-*.md` API docs, the old `accounts.md`) in 31 inventory rows; 30 rows placed in a phase, 1 reference row.
- Backlog and gate rows placed: 13 (Phase 4) + 7 (Phase 4b) + 16 (Phase 5) + 7 (Phase 5b) + 5 (Phase 6) + 1 (Phase 7) + 12 (later) + 13 (go-live) = 74 rows (72 before, plus the Phase 4b PR row and the 5.13 split), plus 9 obsolete post-release items and 2 not placed (done).
- State unclear: 0.

## 7. Decisions for Jabran

> **How to read this section (lead, 2026-11-21):** each decision carries a bold "Decided by Jabran 2026-11-21" line. Where the older "Recommend:" text after it differs (for example "SE first", "Swedish pilot", "A5 to Later", "PK is third"), the Decided line wins; §1–§6 already follow the decisions.
> **Correction (Jabran 2026-11-21):** no pilot customer and no first country have been decided. Every "pilot", "Swedish pilot" or "SE first" in this draft is the drafter's assumption, not a decision; the launch order in older docs (SE → NO → PK) also conflicts with the payroll decisions D1/J-8 (Pakistan first). Decisions 2, 13 and 15 are re-read as: **which country, and what kind of first customer, comes first?** — a decision for Jabran, not an input. **Decided (Jabran 2026-11-21): no single first country.** The first market group is **Pakistan and the Nordic countries (SE, NO, DK, FI, IS) together**; then other EU countries; then other countries. No pilot customer is chosen. So decisions 2, 13 and 15 no longer pick a country: country work (packs, tax returns, e-invoicing, payroll, accountant sign-off ERP-Q1) is planned for all six in the first group, each country's sign-off before its first customer.


1. **Phase 4 scope.** **Decided by Jabran 2026-11-21: split, as Fable recommends.** Phase 4 = QA batch 2 (R01–R34), approval limits through S6 and app P2, DOCS-2, and the owner switch; it merges to `main` with its own PR. **Phase 4b** (own PR) = platform lane, account dimension rules, spreading, allocations and budgets, in the approved order (backlog:389). The brief lists batch 2, AL S5 and DOCS-2. Your 2026-11-16 order (backlog:389) also puts the
   owner switch, platform lane, account dimension rules, spreading, allocations and budgets in Phase 4.
   **Recommend:** keep them in Phase 4 as approved, in that order, after AL P2.
2. **Is the first customer large?** **Decided by Jabran 2026-11-21: as Fable recommends, with Jabran's principle.** Phase 5b and G.12 are required before the first *large* customer, not as a gate for the first customer of any size; the first customer may be large or mid-size once the go-live gates are green. **Principle (Jabran):** we are not launching yet and build several things in parallel, so the large-customer quality bar is not lowered for any business: 5b and G.12 stay in the normal build order (not deferred until a large customer appears), and the money, security, pen-test and accountant gates apply to every customer. The "large Swedish pilot" wording below is withdrawn (no pilot decided). Phase 4 items 4.11–4.17 are on the critical path either way, because they come
   before the Phase 4 PR (decision 1). If the pilot is large, Phase 5b and G.12 (ADR-024 Stage 1, ISAE 3402 control
   period) join it. **Recommend:** plan for a large Swedish pilot (product direction), so keep 5b and G.12 before go-live.
3. **ADR acceptance.** **Decided by Jabran 2026-11-21:** ADR-024 and ADR-025 fully accepted, with the three ADR-025 additions (A1 event snapshots, A2 `Prefer` header, A3 the rule after the foundation; written into the ADR); ADR-026 accepted 2026-11-21; ADR-022 stage 1 before 4.17; ADR-023 at the start of Phase 5b. The platform lane (4.12) can start in Phase 4b. ADR-024 and ADR-025 are approved (2026-11-16, backlog:385), waiting only on the lead's one-page
   summary and your answer on the 3 proposed ADR-025 additions (state:26); they block 4.12. ADR-022 blocks 4.17,
   ADR-026 blocks G.1, ADR-023 blocks L.6. **Recommend:** the lead sends the summary and the 3 additions now so 4.12
   can start; accept ADR-022 stage 1 before 4.17, ADR-026 after its D1–D11, ADR-023 at the start of Phase 5b.
4. **Old phase table.** **Decided by Jabran 2026-11-21: as recommended** (a short "superseded" amendment on the old table once this roadmap is approved; ROADMAP-P later merges the roadmap files). roadmap:84-92 still numbers phases the old way. **Recommend:** after you approve this draft,
   add an amendment to `accounts-roadmap.md` that points to it (separate change, outside this brief's scope).
5. **A5 payroll posting.** **Decided by Jabran 2026-11-21: Fable's version, with Jabran's principle "all bases from the start".** A5 is a named Phase 5 item, timed by Payroll v2 P2, and is built regardless of which customers buy Payroll; the AccountsPostingV2 core is built early in Phase 5; the A5 contract is refreshed now with the HR/Payroll v2 work (P0); payroll-payable clearing in D is built in Phase 5 when A5 lands, not later. Launch gate (roadmap:154) becomes: payroll posting built and tested before Payroll is offered to any customer. Nothing waits for a customer to buy a module. Old Phase 4; it needs Payroll v2 (rebuild starts 2026-11-21 in parallel, see decision 16).
   D + D2 (5.6) also lists A5, for clearing payroll, tax and contribution payables (roadmap:125). The launch gate
   (roadmap:154) still says "payroll posting live". **Recommend:** move A5 to Later with Payroll v2; build D v1 in
   Phase 5 without payroll-payable clearing, which arrives with A5; require payroll posting at launch only for
   customers who buy Payroll (sold by module).
6. **Integration posting API (AC-IP).** **Decided by Jabran 2026-11-21: Fable's split** — (a) the AccountsPostingV2 core early in Phase 5 with A5 as first user; (b) the outside-systems API and import with dimensions after D. Q13 = `accounts.integration.write`; Q14 = draft by default, a company admin may switch a named client to direct posting for named journal types. **Jabran's requirement:** the core must prove that every posting from every service arrives exactly once: the source service writes the posting request in an outbox in the same transaction as its document; one idempotency key per source line (ADR-018 §5), unique in Accounts, so a retry never posts twice; retries until Accounts answers; each source document shows its posting status (waiting, posted, refused with reason); a daily tie-out per source (stock vs GL, pay run vs journal, POS day vs journal) and an alert and list for anything waiting or refused too long. **Direction (Jabran 2026-11-21):** NeoERP will offer public APIs to third parties (vendors, suppliers, banks and payment providers, webshops, POS vendors, service providers), to post into NeoERP and to read or work with it. (b) is the first public API, so a **public API platform ADR** comes before (b): client registration per company approved and revocable by the admin, narrow scopes per API and per company, drafts by default for outside postings, rate limits, an audit of every call, idempotency keys, webhooks on the notification service (ADR-025), versioning, a sandbox and developer docs. Large-customer priority 1, no phase, ADR-021 Q13/Q14 open.
   **Recommend:** Phase 5 after D, building the AccountsPostingV2 core that A5 reuses later; decide Q13/Q14 first.
7. **Norway e-invoice by 2027-01-01 (RM-NO, roadmap:17).** **Decided by Jabran 2026-11-21: build it from the start as a priority base and a reason to adopt NeoERP** (Norwegian companies must send e-invoices from 2027-01-01 and receive from 2030-01-01). Document output (5.1) and NO send/receive over EHF/Peppol (5.2, 5.3) come **first in Phase 5**, right after Phase 4 merges; PK FBR and SE/DK/FI Peppol build on the same document-output base. The go-live gate stays (no NO company live without 5.2 and 5.3). The Peppol access-point vendor (decision 10) must be chosen before 5.2 starts. The open RM-NO amendment is closed with decision 4. Not a promise of delivery by 2027-01-01: Phase 4 finishes first. Six weeks away; document output is not started.
   **Recommend:** drop the date as a build target; no Norwegian customer until NO send (5.2) and receive (5.3) are
   live (gate L-1, roadmap:154).
8. **Fixed assets.** **Decided by Jabran 2026-11-21: Phase 5b in the normal build order, with the tax depreciation book in the same feature** (books vs tax per asset: NO saldo groups, SE 30 %/20 % rules, PK Third Schedule rates; the spec gap `accounts-fixed-assets.md:37, 438, 446` is closed in 5b, not "Later"). Recurring journals are only a stopgap for a company that goes live before 5b is done. Large-customer priority 1, roadmap says after launch. **Recommend:** Phase 5b (depreciation is a
   monthly close step).
9. **Phase 6 per country.** **Decided by Jabran 2026-11-21: all six countries of the first market group**, starting right after document output (5.1), not at the end of Phase 5; the "Paid" step joins when D is built; country order **PK → NO → SE → DK → FI → IS** (as Payroll D1), so each country's accountant (ERP-Q1) checks accounting, tax and payroll together; DK SAF-T 2.1 (2027-01-01) is a go-live condition for Danish companies. "SE first" is withdrawn (no first country decided). The gate needs "Phases 1–6 for that country". **Recommend:** build E for Sweden first and
   ship it with Phase 5; other countries' E and H follow their launch order.
10. **Vendor choices with no owner:** **Decided by Jabran 2026-11-21:** Jabran decides each vendor; the lead prepares a fresh comparison for all three now (official sources first, then vendors; cost, EU/EEA hosting and DPA, onboarding time, a pick with reasons), so they are decided before Phase 5 starts; the Pakistan FBR/PRAL sandbox paperwork starts early. Comparisons in `docs/agents/vendor-choices/`. **Picks approved by Jabran 2026-11-21 (lead's recommendations):** D-123 Amazon SES eu-north-1 (fallback Mailgun EU); D-121 Inexchange/Maventa (Visma) (fallback Storecove; later option: NeoERP as its own Peppol access point); D-125 PRAL direct under rule 150XF (fallback a licensed integrator). Recorded in `accounts-docout.md` with BE-DOCS-1. Peppol access point (D-121/D-123) and PK FBR route (D-125). **Recommend:**
    decide D-121/D-123 before NO e-invoicing (5.2) starts; D-125 before PK work (PK is third in launch order).
11. **Go-live items with no slot or owner:** **Decided by Jabran 2026-11-21: as recommended, with Fable's date rule** — one go-live hardening lane (G.5–G.8) owned by the ERP lead, built before the hosted stage; ACC-R19 in Phase 5, due before the first production customer or 2027-07-01, whichever comes first. company-local today, control-difference alerts, read-only off pages,
    FE-2 check, D-202 removal, Hikari leak, ACC-R19 (deadline 2027-07-01). **Recommend:** one go-live hardening lane
    (G.5–G.8) owned by the ERP lead, built before the hosted stage; ACC-R19 in Phase 5.
12. **Stale file.** **Decided by Jabran 2026-11-21: as recommended** (marked superseded in the next BackEnd docs change, with the ADR-024/025 move and the go-live "NO pilot" row fix). `BE/docs/post-release-backlog.md` (April 2026). **Recommend:** mark it superseded by this roadmap and
    `docs/backlog.md` (separate change).
13. **ERP-Q1 order.** **Decided by Jabran 2026-11-21:** an accountant sign-off for each of the six countries of the first market group, each **6 weeks before that country's first customer**, in the order **PK → NO → SE → DK → FI → IS**; each sign-off covers accounting, tax and payroll together. "Norway first" and "Sweden first" are withdrawn (no first country decided); the go-live row is corrected in the next BackEnd docs change. **How (Jabran 2026-11-21):** first an **AI double review** per country (two independent reviewers, every rule checked against its official source with a link, plus the authorities' own test systems where they exist: Skatteetaten VAT-return test, FBR sandbox, Peppol validators); then the **local accountant reviews only what is left**: the points marked unconfirmed (GK) and a short sample test (one VAT return, one pay run). The reviewer may be the first customer's accountant or a partner firm. The human sign-off stays mandatory (money guardrail). The gate says "Norway first, 6 weeks before the NO pilot", but Sweden launches first.
    **Recommend:** first accountant sign-off for Sweden, 6 weeks before the SE pilot.
14. **Allocations headcount key.** **Decided by Jabran 2026-11-21: Fable's version** — allocations v1 with fixed %, key tables (e.g. floor area) and "from the ledger" shares; HR v2 gets the read "employees per cost centre or department on a date" in its design now, so the headcount key (L.9) follows HR H1, not "Later". Needs an HR read; HR rebuild not active. **Recommend:** allocations v1 with % and
    fixed keys only; headcount key with L.9.
15. **Group pilot.** **Decided by Jabran 2026-11-21: Fable's version.** Multi-company groups are welcome from day one, each company with its own books and the multi-company close board (5b.2); the rule is "no customer that depends on consolidation or inter-company automation before Phase 7"; Phase 7's inter-company postings and consolidation get a firm slot in the build order (Inventory's linked inter-company transfers, INV-4b, need them), not "Later". "Pilot" wording withdrawn (no pilot decided). Phase 7 is "before the first multi-company group pilot", but the direction is large multi-company
    customers from day one. **Recommend:** no owned-group pilot before Phase 7; single-company pilots first.
16. **Payroll v2 rebuild.** PROJECT-STATE asks whether it is active or after Phase 4 (state:46). It decides when A5 and
    the D payroll clearing (L.1) can start. **Recommend:** after Phase 4; A5 stays in Later until then.
    **Answered (Jabran 2026-11-21):** the rebuild has not started; it starts now in parallel with QA batch 2 (design
    now, build once Jabran approves the design-refresh change list, branch `phase/hrp-v2`); batch 2 goes first. A5 and L.1 follow Payroll v2's
    own progress (its P2 posting step), not the end of Phase 4. Decision 5's "A5 to Later" should be re-read with this.
