# ADR-037 review (new Mac seat), 2026-12-16

Read-only review of BE PR #111, `origin/docs/integration-ports` @ `3cd3e5e2a`,
`docs/adr/ADR-037-integration-ports-and-plugins.md` (cited as `ADR:<line>`). Code is cited from the same branch
(`develop` is its ancestor). Seat: ERP integration architect (country e-invoicing, tax APIs, payroll filings, Nordic + PK, security).

## Verdict: ACCEPT WITH CHANGES

The shape is right: ports with plugins, a registry by id on Payroll's model, one active connection per company per port,
min(code, evidence, expiry) fail-closed, the ADR-010 names fixed, and L-449 carried. Nothing needs a redesign. But eight
points must be fixed before Accepted. Most of them come from built code the ADR does not cite (V59, the outbox pin, the
advance check). The largest is that the ADR uses one row for two things: the legal duty to report and the chosen route.
If that stays, a route gap silently turns a legal duty into `NOT_REQUIRED`, and that status never changes later.

## L-447 points: reflected correctly?

| # | L-447 point | Where in ADR | Status |
|---|---|---|---|
| 1 | FBR single-plugin; registry by id; Noop own key; new plugin = migration | ADR:41-53, 109-118, 272 | **Partly.** Model correct; inventory of hard-coded keys incomplete (finding 1) |
| 2 | One active per company per PORT | ADR:136-138 | **Partly.** Rule right; lock keys and duty/route split missing (findings 1, 2) |
| 3 | Ladder min(code, evidence, expiry), fail closed, no self-APPROVED; Peppol at APPROVED; websites/PDF gate row | ADR:170-211, 194, 258-260 | **Yes**, except the per-company level writer (finding 4) |
| 4 | Port gaps + generic `EInvoiceFormat` | ADR:236-248 | **Yes** for every item listed; further gaps in finding 14 |
| 5 | ADR-010 name collision | ADR:59-68, 158-168 | **Yes.** ADR-037 is right that ADR-010 is *Proposed* (ADR-010:5); L-447 called it approved |
| 6 | Own Peppol research read | ADR:70-86, 237, 293-295 | **Yes** |
| 7 | D-121 superseded; relay exception; JABRAN-TODO P2/P3 | ADR:56-57, 102-103 | **Partly.** D-121 header done (`peppol-access-point.md:3`); `JABRAN-TODO.md:52` P2 (Visma agreement) still live on workspace master. P3 (SES) is now *valid* under L-449, so keep it |
| 8 | Bank PSD2 gated; OpenPeppol trademark | ADR:248, 226-228, 259, 263 | **Yes** |
| 9 | No hosts in settings | ADR:119-122 | **Yes** (ADR-016:146) |
| 10 | No silent PDF fallback | ADR:213-219 | **Partly.** Covers "no connection" only. It must also cover entitlement off and a level below the minimum (finding 2) |

## Findings

### MUST-CHANGE

**1. MUST-CHANGE: the slice-1 inventory and migration path miss built code (ADR:43-50, 137-138, 272, 291).**
The ADR cites V26 only. These are also hard-wired to `FBR_DI` or keyed by provider:
- `V59__m5_fiscal_state_integrity.sql:133` adds a second `CHECK (provider IN ('FBR_DI'))` on `fiscal_outbox`. The migration must widen both CHECKs.
- The advisory lock key `fiscal_registrations:{company}:{provider}` is shared by three places: `V26:744`, the V59 guard `V59:32`, and the app's `FiscalJdbcAdapter.kt:200` (`lockRegistrations`, called at `FiscalRegistrationService.kt:124`). If the trigger moves to a per-port key and the other two stay per-provider, the locks no longer serialise, and the overlap check can race. All three must change in one migration and one commit.
- `FiscalHook.kt:37` (`coveringForApproval(scope, PROVIDER, date)`): this is the approval path itself.
- `AdvanceFiscalJdbcAdapter.kt:16`: raw SQL `provider = 'FBR_DI'`.
- `FiscalRegistrationController.kt:79`: defaults to `FiscalHook.PROVIDER`.
- `ix_fiscal_registrations_company (company_id, provider, valid_from)` at `V59:26`.

The ADR also gives no data path for existing rows. Today every `FBR_DI` registration runs on the Noop. When the real `FBR_DI` plugin ships, those rows would start resolving to it. State it plainly: existing rows keep `FBR_DI`; existing `fiscal_outbox` rows keep their pinned `provider`/`registration_id` (V59 forbids changing them: `V59:174-177`); and the ladder (per-company level `BUILT`) is what keeps them from sending.

**2. MUST-CHANGE: separate the legal duty from the route, and fail closed on a statutory gap (ADR:133-155, 213-219).**
`fiscal_registrations` answers two questions today: the company is an FBR DI taxpayer from a date, and the route used. `FiscalHook.decide` (`FiscalHook.kt:31-38`) returns `NOT_REQUIRED` when no row covers the date. `AdvanceFiscalJdbcAdapter.kt:16` asks the same "registered?" question. The ADR makes this row the swappable connection ("swapping a route = end-date the old row, start the new one", ADR:138). So any gap or mistake during a swap makes invoices `NOT_REQUIRED`. That is permanent: entry is only `NOT_REQUIRED`/`PENDING` (`V59:74-81`), and V53/V26 allow only `PENDING`→… (`V26:802-806`). The result is unreported invoices, a legal breach that nobody sees.

D3.6 (ADR:152) also says the effective answer needs "entitled at the branch". `FBR_DIGITAL_INVOICING_PK` and `EINVOICE_SEND_NO` are `statutory = true, scope = BRANCH` (`EntitlementCatalog.kt:83, 88`), so a branch override could switch a legal duty off.

Required:
- (a) The duty comes from a registration or obligation record, or from the pack, never from the connection.
- (b) Duty + no usable route (no connection, entitlement off, or level below the minimum) gives `PENDING` with issue blocked and a fixed code (as `FISCAL_CREDENTIALS_EXPIRED` does, docout C-31). It never gives `NOT_REQUIRED`.
- (c) D6 gets the same three triggers.
- (d) A statutory feature cannot be set to branch `off` while the duty applies, or the off state shows the blocker. RULES §3 stays unchanged; this is a guard on top of it.

**3. MUST-CHANGE: no double submit when switching mid-flight (ADR:137-138, 237, 282-284).**
The ADR says nothing about in-flight work. The code already pins each fiscal submission:
- `fiscal_outbox.provider` and `registration_id` are fixed (`V59:109-139, 174-177`);
- a retry must repeat the first payload (`V59:167-171`), and that payload contains `"provider"` (`FiscalHook.kt:96`).

So a re-route is refused today, which is safe. But the ADR's registry rule "unknown id → plugin not available, never a fallback" (ADR:112-113) would then leave the open rows stranded if the old bean is removed. Add these rules:
- (a) Every submission and delivery records its `plugin_id`. It finishes on that plugin, and a switch applies only to documents created after the new `valid_from`.
- (b) A plugin's bean cannot be removed while open rows name it (start-up check, like `CountryProviders.kt:26-35`).
- (c) After a timeout on plugin A, the status is checked on A before anything else happens (C-36). Never resend through B.
- (d) The effective level is checked at **every attempt**, not only at enable. If it drops, the row stays `PENDING`/`QUEUED` with a fixed code.
- (e) E-invoice receive: the old transport keeps `fetchInbound` until the SMP registration has moved and the old feed is empty.

**4. MUST-CHANGE: who writes the per-company level (ADR:187-189, 196).**
FBR's minimum depends on "the company's own level `APPROVED`". The ADR does not say who raises it. If the company admin can, it is a self-declared APPROVED by the tenant. Rule: the per-company level rises only from an authority answer the plugin observed (for example a successful call with the PRODUCTION token), or from a platform evidence row with a reason. It is never set by a company's own entry. It drops when the credential expires (C-31).

**5. MUST-CHANGE: platform-held secrets for DIRECT routes, and rotation (ADR:119-122).**
"Secrets are third-party credential records" covers only what a *company* gives us. That is the scope of ADR-016:134-141 and C-28. C-28 also forbids staff from using those records (docout:219). DIRECT routes need **Neovatus's own** secrets:
- the Peppol access point and SMP certificates;
- the Maskinporten enterprise certificate or key (with the customer delegating to us in Altinn);
- NemHandel's MitID business certificate.

Add a platform credential class: deployment secret store, per environment, rotation with an overlap window (the old and new certificates both valid while the SMP republishes), and expiry feeding the ladder (D5.3). Also say that `third_party_credentials` `kind`/`provider` (docout:301, UNIQUE `(company_id, kind, provider, environment)`) is keyed to `plugin_id` and widened by the same migration as the plugin CHECK.

**6. MUST-CHANGE: L-442's "no real filing before sign-off" is not in the gates (ADR:29-30, 197, 250-263).**
D5.5 lets direct filers run at `TESTED_OFFICIAL` where the authority does not approve software, and D9 has no sign-off row. Add the following:
- **IP-7:** no PRODUCTION `TaxReturnFiler`/`PayrollFiler`/annual-accounts filing for a country until its pack is `CHECKED` and a professional sign-off evidence row exists (Payroll already has `PARALLEL_ONLY`; Accounts filers have nothing).
- A filing is always an explicit, confirmed user action. It is never automatic and never retried into a second submission.

**7. MUST-CHANGE: FBR DI and FBR POS overlap (ADR:238, 246).**
In PK, `FiscalDocumentReporter` (DI) and `PosFiscalUnit` (Tier-1 POS reporting) both report sales to FBR. Write down which port owns which document source. A sale fiscalised at the till is never reported again through DI. A POS sale later invoiced in AR carries the POS fiscal number instead of creating a DI submission. Double reporting to FBR is a legal risk, not a style point.

**8. MUST-CHANGE: tenant isolation is not stated (ADR:109-156).**
Add these rules:
- Connection rows are tenant-owned (`@TenantOwnedRepository`, `(company_id, id)` keys), and registry resolution takes a `CompanyTenantScope`, not a raw id. Today `PayeeVerificationProvider.configured/verify(companyId: UUID)` takes a bare UUID (`PayeeVerificationProvider.kt:12-13`); fix it in slice 1.
- Evidence rows are platform data, read-only to companies.
- With our **own** access point (the DIRECT default), C-29's inbound tenant check against the "vendor sub-account" (docout C-15/C-29) no longer exists. Name the replacement: the receiver endpoint maps to an ACTIVE registration on our SMP, and anything else goes to the platform queue.

### SHOULD

**9. SHOULD: enforce one-active with an exclusion constraint (ADR:136-138).** Use `EXCLUDE USING gist (company_id WITH =, port WITH =, daterange(valid_from, valid_to, '[)') WITH &&)`. The repo already does this in `org-service V34:12` and `payroll V15`. It is race-free with no advisory locks. V26 uses closed ranges `'[]'` (`V26:747`), so "end-date and start" on the same day counts as an overlap. Define the swap with `[)`.

**10. SHOULD: say whether connections are one generic table with a `port` column or one table per port.** `fiscal_registrations` has no `port` column (`V26:723-738`), yet D3.2 keys the rule by `(company_id, port)`.

**11. SHOULD: decide "hosted" by environment profile, not by hosting (ADR:174, 254).** The test stack behind Tailscale Funnel is hosted and needs fakes. Refuse a fake only under the PRODUCTION profile.

**12. SHOULD: evidence granularity and four eyes (ADR:180-181).** Say what "plugin version" is. If it is every release, every deploy drops the level to `BUILT`; key it to the plugin's declared spec and implementation major instead. Raising a level to `APPROVED` is a rights and money control, so it needs a second platform person (two seats where it matters).

**13. SHOULD: give the L-449 rule its scope (ADR:95-101, 241, 245).** "Both DIRECT and VENDOR" applies to *routing* ports. Mark `TaxCalculator`, `PayrollCountryProvider` and `GovSignIn` as internal ports outside the rule, or `GovSignIn`'s "—" contradicts L-449. Also, the Swedish control unit cannot really be DIRECT without our own certification by an accredited body. Flag to Jabran that VENDOR may be the realistic default there.

**14. SHOULD: port gaps still open (ADR:230-248).**
- `TAX_FILING_PK` and `EU_SALES_LISTS` (`EntitlementCatalog.kt:70, 96`) are not mapped to `TaxReturnFiler`.
- No port for annual accounts and corporate tax filing (Brønnøysund/Altinn, Bolagsverket digital annual report, DK Erhvervsstyrelsen XBRL, IS, PK SECP).
- No port for the business register and VAT-id lookup (Brreg, Bolagsverket, CVR, YTJ, which the FI operator duty legally needs, VIES).
- PK provincial revenue authorities (SRB, PRA, KPRA, BRA) e-invoicing and POS rules for services.
- Pension and insurance reporting (SE Collectum/Fora, NO OTP, PK EOBI/PESSI).
- Exchange-rate feeds: declare them in or out of scope.

**15. SHOULD: route fields on the port (ADR:94).** `FiscalDocument.sellerReference` and `buyerCnic` (`FiscalProvider.kt:33-41`) are FBR DI fields on the port, against D1.2. Move them into plugin settings or a route extension during the slice-1 rename.

**16. SHOULD: the alignment list is incomplete (ADR:316-317).**
- C-15 says "NeoERP is **not** its own access point in v1 (D-121)" (docout:206), which directly contradicts the DIRECT default.
- C-16 defers the FBR route to D-125 (PRAL or a licensed integrator).
- C-28/C-29 and the `third_party_credentials` table (docout:301).
- C-36.

Also, ADR:238's "r.150XF" citation for PRAL is not marked **verify**.

**17. SHOULD: rework notes per module (ADR:291).**
- **Accounts: medium.** Slice 1 touches approval (`FiscalHook`), AR read, advances, the registration API (`provider` input) and two migrations' triggers. The App's fiscal registration screen and its contract change too; list the App follow-up.
- **Payroll: low.** It needs only a ceiling field on `PayrollCountryProvider`, and the pack states stay.
- **POS: low now, open later.** Nothing is built. The store edge (ADR-007) must hold the connection and effective level offline, and PK `requiresOnline` (ADR-010:74) must fail closed when the level can't be checked. Add this as an open question.

### OK

**18. OK:** D1.7 (no runtime code loading), D1.1 (architecture test) and D2.1-2.3 match `CountryProviders.kt:26-41` (duplicates refused, unknown id → fixed error, never a fallback).
**19. OK:** D2.4 hosts only from deployment config, matching ADR-016:146-149 (separate SANDBOX and PRODUCTION records).
**20. OK:** D5.1-5.3: min(code, evidence, expiry), fail closed, code alone stops at `BUILT`, Peppol only at `APPROVED`, outside claims as IP-4.
**21. OK:** D4 names (ADR-010 kept, names amended), D7 claims, D8 bank gate and IP-6, and D3.5 (plugin choice is not an entitlement; RULES §3 is unchanged and RULES §5 reason gate on every connection change). V59:23 already stores `change_reason`.
**22. OK:** D10 order: docs and fixtures now, code after the leftovers, and evidence above `BUILT` only after outside steps.
