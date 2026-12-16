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

---

## Round 2 (fix round `899eb8fd5`, L-452), 2026-12-16

ADR lines are from `origin/docs/integration-ports` @ `899eb8fd5`.

### Verdict: MORE CHANGES

The fix round is careful, and most points are closed. It adds four contradictions with built code (R2-A to R2-D). Each is a text fix of a few lines; none needs a redesign. Once they are fixed I would ACCEPT without a third round, provided the fix matches what is described here.

### Status of round-1 findings

| # | Finding | Status | ADR line |
|---|---|---|---|
| 1 | Slice-1 inventory and existing data | **CLOSED**. It still needs the new outbox `connection_id` column (D2.9) and the D8a column (R2-C) in D10 | 50-59, 137-139, 184-187, 411 |
| 2 | Duty is not the route; fail closed | **PARTLY**. The ruling is right, but the schema cannot hold it as written (R2-A). The statutory guard covers only the branch level (R2-E) | 168-187, 321, 326 |
| 3 | In-flight switching | **CLOSED** except the interaction with R2-A | 161-164, 221-230 |
| 4 | Per-company level writer | **PARTLY**. The writer rule is closed; path (a) cannot happen (R2-D) | 276-289 |
| 5 | Platform credentials, rotation | **CLOSED** (one SHOULD, R2-F) | 150-160, 275 |
| 6 | IP-7 sign-off | **CLOSED** | 298-299, 398-402 |
| 7 | One FBR owner per source | **PARTLY**. The split is right, but it conflicts with V59 (R2-C) | 371-380 |
| 8 | Tenant isolation | **CLOSED** | 232-246 |
| 9 | Exclusion constraint | **PARTLY**. The range convention clashes with existing code (R2-B) | 196-201 |
| 10 | One generic table | **CLOSED** | 194-195 |
| 11 | PRODUCTION profile, not "hosted" | **CLOSED** | 264, 386-387 |
| 12 | Evidence granularity, four eyes | **CLOSED** | 276-284 |
| 13 | Scope of the both-routes rule; SE control unit | **CLOSED** | 115-121, 360-366, 465 |
| 14 | Port gaps | **CLOSED** | 347-358, 368-369 |
| 15 | Route fields off the port | **CLOSED** | 106-108, 411 |
| 16 | Alignment list; r.150XF | **CLOSED** | 347, 472-479 |
| 17 | Rework per module, POS edge | **CLOSED** | 417-424, 463-464 |

**The r.150XF pushback is accepted.** `docs/agents/vendor-choices/pk-fbr-route.md:27` records r.150XF as read in FBR's official Sales Tax Rules consolidation (to 31 Jul 2026). D-125 was already decided by Jabran on that basis (`pk-fbr-route.md:3`). Citing the file plus "re-check before build" (ADR:347) is the right treatment, and my "unverified" was wrong. JABRAN-TODO P2 was already done in `6128d9f`, so I withdraw that point too.

### New findings from the fix round

**R2-A. MUST-CHANGE: the database cannot hold "PENDING with no route" (D3.1.3, ADR:178-180; D3.3.1, ADR:223-224).**
- Today a PENDING document must have an active outbox row when its transaction commits (`V59:89-104`).
- An outbox row needs a `provider` that equals the document's `fiscal_provider` (`V59:130, 155`).
- `ck_ar_documents_fiscal_scope` requires `fiscal_provider IS NOT NULL` when the status is not NOT_REQUIRED (`V59:56-59`).

So with "no connection", PENDING has no plugin to pin. Pinning it to `NOOP_FISCAL` would strand it: D2.9 and D3.3.1 say pinned work finishes on its plugin, and a switch applies only to documents created later. Two things must be stated:
- (a) A PENDING document waiting for a route has an outbox row with **no plugin pinned yet**. It pins to the connection that is active **at its first send attempt**, not at the document date. From then on D2.9 applies.
- (b) The slice-1 migration relaxes `V59:56-59`, `V59:130/133` and `V59:155` to allow this. The wording "documents created after the new `valid_from`" must also not lock out documents that became PENDING during a gap.

The "issuing blocked" part already holds today: issue is allowed only at `NOT_REQUIRED`/`ACCEPTED` (docout C-2).

**R2-B. MUST-CHANGE: one date-range convention per service (D3.2.3, ADR:196-201, vs D3.1.5, ADR:184-187).**
- `fiscal_registrations`, now the duty record, keeps closed ranges: `'[]'` in `V26:747` and `V59:39, 164`. Kotlin `covers()` treats `valid_to` as inclusive.
- The new `integration_connections` uses `'[)'`, so the same column name `valid_to` would mean "last day" in one table and "first day after" in the other.
- D3.1.5 copies existing registrations into connections. Copied as-is, every migrated connection loses its last day. Fail-closed, so documents on that day block instead of sending, but it is still wrong.
- An outbox row pins both the duty registration (coverage checked with `'[]'`) and the connection, so the two will be compared.

Fix: write the exclusion as `daterange(valid_from, valid_to, '[]') WITH &&`. That keeps the service's inclusive convention, and gist supports it. A swap is then "old ends X, new starts X+1", as today. Drop the "same day" claim. If `'[)'` stays instead, D3.1.5 must convert with `valid_to + 1`, and every reader must say which convention it uses.

**R2-C. MUST-CHANGE: D8a's "NOT_REQUIRED carrying the POS number" breaks V59 and D3.1.3 (ADR:378-379).**
- `ck_ar_documents_fiscal_not_required` (`V59:60-63`) forbids any `fiscal_provider`, `fiscal_invoice_number` or QR on a NOT_REQUIRED document. The POS number cannot be stored there.
- D3.1.3 (ADR:180) says NOT_REQUIRED comes **only** from the duty record or pack. D8a adds a third source.

Fix:
- Add a separate reference such as `pos_fiscal_ref` (FK to the POS record) or a distinct status such as `FISCALISED_AT_POS`, list it in the D10 migration, and amend D3.1.3's "only".
- Mark **verify** whether a second AR tax invoice for a supply already invoiced at a Tier-1 till is allowed at all under r.150R and the POS rules. The AR document may need to be a non-tax copy that references the POS invoice.

**R2-D. MUST-CHANGE: the per-company level cannot rise by path (a) (D5.5, ADR:287-289, vs D3.3.3 and D5.7, ADR:227-228, 297).**
- Path (a) is "the first successful call with that company's PRODUCTION token".
- A real submission needs the company already at `APPROVED`, and the level is checked at every attempt. So that first call is refused, or, if it were let through, it would be a real filing before approval.

Fix: path (a) uses only a **non-submitting** production call, for example DI `validateinvoicedata` or a reference read (`pk-fbr-route.md` §3; verify that it accepts a production token). It never uses `postinvoicedata`.

**R2-E. SHOULD: the statutory guard covers only the branch (D3.1.4, ADR:181-183).**
- `EINVOICE_SEND_NO` has **default false** (`EntitlementCatalog.kt:83`). So every Norwegian company is blocked by D6/D3.1.3 until someone turns the feature on.
- That is fail-closed and lawful, since no PDF fallback is allowed, but it will surprise users.

Either make statutory features default-on wherever the duty applies, or extend the guard and the resolved-effect message to the company default and the agreement ceiling. Under RULES §4 the ceiling is soft but recorded, so the operator needs to see "duty applies, feature off". RULES §3 and §5 are otherwise respected: the guard sits on top of the chain, and connection and evidence changes are reason-gated (ADR:205-206, 281).

**R2-F. SHOULD: platform credentials need ADR-016 text (D2.8, ADR:150-160).**
- D2.8 says both secret classes are "under ADR-016".
- But ADR-016's amendment covers only company-given credentials (ADR-016:134-141) and forbids staff use of them.

Add "ADR-016 amendment: platform credentials" to the alignment list (ADR:469-479). Otherwise the platform class has no home in the security ADR.

**OK:**
- **D8a split itself:** a till sale is reported by POS, an AR document by DI, and a return by the route of the sale. ADR-010's concerns are kept.
- **D3.1.1-3 rulings:** right in substance. The issue is only how the schema represents them (R2-A).
- **D2.9 start-up check** matches `CountryProviders.kt:26-35`.
