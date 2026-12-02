# SEC-1 plan check: the shared critical-action step-up kit — 2026-12-02

This is a paper check for SEC-1 (D-115, Jabran 2026-12-02: "full critical action, so we're safe from day first", plus his
same-day addition that strength follows the person's privileges too). It involved no code, no Gradle and no stack.

**Read against:**
- BackEnd `main` `1a16684b`:
  - auth-service: `SecurityConfig.kt` (`oauth2Login` broker, :238), `JwtCustomizerConfig.kt:80-120`, `RegisteredClientsConfig.kt:60,143-147`, `MachineClientCatalog.kt`;
  - shared `neoerp-security` (`NeoErpSecurityAutoConfiguration`, `TokenKind.kt`, `UserLifecycleFilter.kt:66,96-100,148-154`, `UserLifecycle.kt`, `authz/*`) and `tenant-security`;
  - every controller in accounts, hr, user, org and auth (payroll, gateway, realtime and audit have none that matter here);
  - `infra/compose.yml:48,119`, `infra/keycloak/realm/neoerp-realm.yaml`;
  - `docs/security/*`, `docs/api/hrms-v2-h1.md` §15 (`REAUTH_REQUIRED`), `docs/agents/iam-auth-security-foundation/plan.md:330,410-417`.
- App `main`:
  - `PkceAuthSupport.kt`, `AuthBootstrapPlan.kt`, `PkceAuthUseCases.kt`;
  - `NeoAuthBrowser.{android,ios,jvm}.kt`, `NeoErpTokenStore*`, `NeoErpTokenRefresher.kt`;
  - `NeoSessionGuard.kt`, `NeoFeature.kt`, `NeoFeatureRefusal.kt`, `NeoUpload.kt`, `NeoLeaveGuard.kt`, `NeoEnterpriseShell.kt`;
  - `CompanyAccessViewModel.kt` / `CompanyAccessService.kt`, and the composeResources folders.
- Workspace:
  - `RULES.md` §3 and §13, `PRINCIPLES.md`;
  - `.review-channel/lead-decisions.md` D-111 to D-115 (both D-115 entries: the budget-sign one and this one);
  - `docs/drafts/hr-2-plan-check.md` (J3).

Source marks: **(R)** means I read it on the page today. **(V)** means it is to verify: I have only a search summary, a secondary
source, or the text sits behind a paywall.

## 1. Findings that change the plan (read first)

1. **The App's issuer is auth-service (Spring Authorization Server), not Keycloak.**
   - Every service verifies tokens from `auth.issuer-uri` (:8083). auth-service brokers the Keycloak sign-in through `oauth2Login`
     (`SecurityConfig.kt:238`).
   - Step-up therefore has three hops:
     1. The App sends `max_age` / `acr_values` to auth-service's `/oauth2/authorize`.
     2. auth-service must drop its own login session when that session is too old or too weak, and send the person to Keycloak
        with the same `max_age` / `acr_values`. This needs a custom `OAuth2AuthorizationRequestResolver` plus a filter in front of
        the authorize endpoint.
     3. auth-service copies Keycloak's `auth_time`, `acr` and `amr` from the upstream ID token into its own access and ID tokens.
   - I found no evidence that Spring Authorization Server honours `max_age` or `prompt=login` natively (V; searched, no SAS doc
     or issue found). **Plan on building hop 2 in auth-service.** This is the riskiest part of SEC-1a.
2. **No token carries a sign-in time or strength today.**
   - `JwtCustomizerConfig` sets `sub`, `neoerp_identity_id`, `idp`, `idp_sid`, `email` and `name`, but no `auth_time`, `acr` or
     `amr`.
   - `iat` renews on every refresh (15 min access, 7-day refresh, `RegisteredClientsConfig.kt:145-147`), so it is not a sign-in
     time.
   - RFC 9470 §6.1 says `auth_time` and `acr` keep their sign-in values when a token is renewed (R). Refreshed tokens must copy
     them from the stored authorization and never restamp them.
3. **Keycloak 25.0 runs with no step-up configuration** (`infra/compose.yml:48`; config-cli `6.1.6-25.0.1`).
   - It has TOTP (6 digits, 30 s), recovery codes, brute-force protection (5 failures) and the `acr` client scope.
   - It has no custom browser flow, no ACR-to-LoA map, no WebAuthn or passkeys, and no AMR mapper.
   - Keycloak's step-up pieces exist in 25 (admin guide, R): `Conditional - Level Of Authentication` with a per-level
     `Max Age`, realm or client `ACR to LoA Mapping`, the `acr loa level` mapper, the `Authentication Method Reference (AMR)`
     mapper, and the `WebAuthn Passwordless Authenticator`.
   - Passkey status in 25.0 and the benefit of an upgrade to 26.x: V.
4. **The HR contract already promises a re-auth code nobody implements.**
   - hrms-v2-h1 §15 defines 401 `REAUTH_REQUIRED` and `hr.ess.bank-change.max-sign-in-age` (PT5M). Neither exists in the code.
   - SEC-1 replaces it with the kit's challenge. Amend §15 in SEC-1a so HR-3 builds on the kit and not on a private code.
5. **The App would refresh first and step up never.**
   - `NeoSessionNetworkClient` treats every 401 as "refresh and retry once". A refresh does not renew `auth_time`, so a plain
     RFC 9470 401 wastes a refresh and then fails.
   - The guard must read the challenge before it refreshes.
   - `NeoHttpAnswer` and `NeoFeatureRefusal` carry no response headers. Either plumb the headers through, or also put the
     challenge in the §6.2 body. The plan does both (§5.1).
6. **The iOS browser session is not ephemeral** (`prefersEphemeralWebBrowserSession = false`). Desktop and Android use the
   system browser.
   - Without `max_age`, the IdP's single-sign-on cookie signs the person straight back in with no new authentication. That is
     correct for normal sign-in and wrong for step-up.
   - `max_age` is the verifiable one: OIDC Core §3.1.2.1 makes `auth_time` mandatory in the answer (R). `prompt=login` alone
     cannot be verified (Auth0 doc, V). Use `max_age` (and `acr_values`), never `prompt=login` alone.
7. **Enter company sessions are not in the token.**
   - `UserLifecycleFilter` asks user-service on every human request and receives `platformAccessMode` / `CompanyId` /
     `BranchId` / session id.
   - That same per-request decision is the right place to return the person's **required baseline LoA** (§4.1 layer 1). No
     extra call is needed.
8. **Machine tokens are classified already** (`TokenClassifier`: MACHINE when `client_id == sub`). The kit skips MACHINE and
   refuses UNKNOWN. Machine postings (`MachinePostingController`) inherit the human step-up of the flow that caused them.
9. **The gaps in today's inventory are real future rows.**
   - These endpoints don't exist yet: payment runs and proposals, payment-file release, company bank accounts, Owner transfer,
     API keys and service-client admin, currencies and exchange rates, number series, personal-data erasure, ESS bank change
     (HR-3), payroll approve and release.
   - The kit must be in place before they are built. Each one carries its tier in its brief (§3, "future").
10. **Denmark's bookkeeping-system rules apply to us as a provider** (§2, row DK-B). They are not MFA rules: they cover access
    control, logging and the audit trail, plus MitID validation of the customer's CVR. The step-up audit events count as part of
    "Logning", so this does not change SEC-1. MitID CVR validation is a backlog row for DK sales.

## 2. Standards and law check

"Applies" means a legal or contractual duty on Neovatus or on our customers. "Concept" means we use the idea without being bound
by it.

| # | Source (URL, mark) | What it says that matters here | Applies to us? | What SEC-1 takes from it |
|---|---|---|---|---|
| S1 | RFC 9470, OAuth 2.0 Step-Up Authentication Challenge — https://www.rfc-editor.org/rfc/rfc9470 (R) | §3: error `insufficient_user_authentication` with `acr_values` and/or `max_age` in `WWW-Authenticate` (examples use 401). §4: the client re-authorizes with those values. §5: the AS fails with `unmet_authentication_requirements` rather than issue a token that will loop. §6.1: the RS reads `acr` and `auth_time`, which do not change on renewal. §9: the challenge can leak requirements. | Standard (voluntary) | The kit's challenge format, AS behaviour on unmet acr, no challenge to unauthenticated callers. |
| S2 | OpenID Connect Core 1.0 — https://openid.net/specs/openid-connect-core-1_0.html (R) | §3.1.2.1: `max_age` means the OP MUST actively re-authenticate, and `auth_time` is then REQUIRED. `acr_values` is voluntary (essential acr via `claims`, §5.5.1.1, not read). §2: `acr`, and `amr` uses RFC 8176 values. §3.1.3.7: the client checks `auth_time` and `acr`. | Standard | The App asks with `max_age` + `acr_values`. auth-service requests `acr` as essential from Keycloak. The App checks the returned `auth_time` before retrying. |
| S3 | RFC 8176, Authentication Method Reference Values — https://www.rfc-editor.org/rfc/rfc8176 (V, not fetched today) | Registered `amr` values: `pwd`, `otp`, `hwk`, `swk`, `mfa`, `user`, `pin`, `fpt`, `face`, `sms`, and others. | Standard | We log `amr` in audit events. Policy decides on `acr` (our LoA), not on raw `amr`. |
| S4 | NIST SP 800-63B rev 4 — https://pages.nist.gov/800-63-4/sp800-63b.html (R, partial) | AAL2: reauthentication SHOULD be within ≤24 h overall and ≤1 h idle, and verifiers SHALL offer a phishing-resistant option. AAL3: ≤12 h overall (SHALL), ≤15 min idle, phishing-resistant and a non-exportable key. PSTN/SMS is "restricted" (§3.1.3.3). E-mail SHALL NOT be an out-of-band authenticator. I did not see a "reauthenticate before sensitive operations" rule. | US federal; concept for us | The LoA scale (LoA1 ≈ AAL1, LoA2 ≈ AAL2, LoA3 ≈ AAL3), with AAL3 for platform staff. SMS is not offered as a factor. E-mail is never a factor. Session limits per class (§4.1). |
| S5 | OWASP ASVS 4.0.3 V3.7.1 — https://github.com/OWASP/ASVS/blob/v4.0.3/4.0/en/0x12-V3-Session-management.md (V, search summary) | "Full, valid login session or re-authentication or secondary verification before … sensitive transactions or account modifications" (L1–L3). | Standard; customers' pen tests use it | Every row in §3 is a "sensitive transaction", so the kit is the ASVS control. |
| S6 | OWASP ASVS 5.0 (V6 Authentication / V7 Session) — https://github.com/OWASP/ASVS (V) | The same requirement carried into 5.0. Chapter and ID numbers are not confirmed. | Standard | Cite by ID once confirmed (lead). |
| S7 | OWASP Transaction Authorization Cheat Sheet — https://cheatsheetseries.owasp.org/cheatsheets/Transaction_Authorization_Cheat_Sheet.html (R) | 1.1 What You See Is What You Sign. 1.5 one authorization per transaction, single-use, checked atomically. 2.1/2.3 enforced and generated on the server. 2.4 brute force restarts the process. 2.9 a short validity window. 1.3/2.2 a factor change is approved with the current factor and cannot be downgraded. | Concept (strong) | T3 design: a server-generated challenge bound to the request digest, payee and amount shown, single use, 5 min. Factor changes are themselves T3. |
| S8 | OWASP Session Management Cheat Sheet — https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html (R) | Renew the session on privilege change. Re-authenticate after high-risk events (critical account data, recovery). | Concept | A raised privilege class forces a new sign-in (§4.1). Password, 2FA and e-mail changes are critical rows. |
| S9 | PSD2 RTS on SCA, Delegated Reg. (EU) 2018/389 — https://eur-lex.europa.eu/eli/reg_del/2018/389/oj/eng (R) | Art. 1: binds **payment service providers**. Art. 4: two of knowledge, possession and inherence, at most 5 failed attempts, at most 5 min idle. Art. 5 dynamic linking: the payer sees amount and payee, the code is specific to them, and any change invalidates the code. | **Not legally on us**: NeoERP is not a PSP. It moves no money and holds no payment account. The customer's bank applies SCA when the payment file or API call reaches it. | **Concept only**: T3 shows amount and payee, binds them, and voids on change. The ≤5 failures and the 5-min window are used as our defaults. If NeoERP ever initiates payments as a PISP, it would become a legal duty: backlog trigger. |
| S10 | eIDAS 2.0, Reg. (EU) 2024/1183 (amending 910/2014); LoA in Impl. Reg. (EU) 2015/1502 — https://eur-lex.europa.eu/eli/reg/2024/1183/oj (V) | LoA low, substantial and high for notified eIDs. The EUDI wallet must be accepted by private relying parties that law requires to use strong user authentication (Art. 5f, timing V). BankID NO/SE and MitID DK are national eIDs (substantial/high). | Not today. It becomes relevant if law forces "strong user authentication" for our sector or if we accept eID sign-in. | Concept: map our LoA2/LoA3 to "substantial/high" wording. eID or wallet sign-in through Keycloak identity brokering is a later feature (J-S3). |
| S11 | ISO/IEC 27001:2022 Annex A 5.15–5.18, 8.2, 8.5 — https://www.iso.org/standard/27001 (V, paywalled) | 5.15 access control, 5.16 identity management, 5.17 authentication information, 5.18 access rights (provision, review, removal), 8.2 privileged access rights (restricted, stronger authentication), 8.5 secure authentication (strength by data sensitivity). | Voluntary, but large customers ask for it in vendor questionnaires | The two layers in §4.1 implement 8.2 and 8.5. Grants of high rights are audited and notified (5.18). |
| S12 | NIS2, Dir. (EU) 2022/2555 — https://eur-lex.europa.eu/eli/dir/2022/2555/oj/eng (R) | Art. 21(2)(j): "the use of multi-factor authentication or continuous authentication solutions … where appropriate". Art. 2(1): medium-sized and larger entities in Annex I/II sectors. Cloud computing and managed service providers are named categories (Art. 6(30), 6(39); Annex placement V). | **Us:** only once Neovatus is medium-sized (50+ staff or over €10 M) as a cloud or managed service provider. Size and Norway's EEA status are V. **Customers:** many medium and large customers in Annex sectors (manufacturing, food, transport) are in scope. They must apply MFA "where appropriate" and manage supply-chain security (Art. 21(2)(d)), so they will ask their ERP vendor for MFA support. | Applies to customers; we must be able to **enforce** MFA. That is layer 1 plus J-S2 "company may require MFA for everyone". |
| S13 | GDPR Art. 32 — https://eur-lex.europa.eu/eli/reg/2016/679/oj (V, well known) | "Appropriate technical and organisational measures" scaled to risk. Breaches judged under 32 (IMY, Datatilsynet). | **Applies** to Neovatus as processor and to customers as controllers (HR, bank and national-id data) | Sensitive reveal and export are critical rows. Per-action audit. D-113 is kept. |
| S14 | DORA, Reg. (EU) 2022/2554 Art. 9(4)(d); RTS (EU) 2024/1774 — https://eur-lex.europa.eu/eli/reg/2022/2554/oj (V, secondary sources) | Financial entities need "strong authentication mechanisms". The RTS requires MFA for privileged access and critical functions (V). Art. 28–30 place contract duties on ICT third-party providers. | Not on us unless a customer is a financial entity (none decided, per no-pilot memory). The duty would then reach us by contract. | Concept: layer 1 already gives MFA for privileged users. Contract terms are a later item. |
| S15 | Norway: bokføringsloven (LOV-2004-11-19-73) §§ 5, 13; bokføringsforskriften (FOR-2004-12-01-1558) — https://lovdata.no/dokument/NL/lov/2004-11-19-73 (V); NBS 2 Kontrollsporet — https://www.regnskapsstiftelsen.no/wp-content/uploads/2025/05/NBS-2-Kontrollsporet-april-2025.pdf (V) | An audit trail (kontrollspor) and records secured against unauthorised change. No MFA rule. | **Applies** to customers. We support it. | Step-up events go to the audit log for posting, reversal and period reopen. |
| S16 | Norway: Datatilsynet / NSM — NSM MFA thematic report https://nsm.no/getfile.php/1314181-1734004986/NSM/Filer/Dokumenter/Rapporter/NSM%20Flerfaktorautentisering%20temarapport.pdf (V); Datatilsynet municipal supervision citing weak or no MFA https://www.altinget.no/artikkel/datatilsynet-vil-kontrollere-alle-landets-kommuner (V) | NSM: MFA, preferably phishing-resistant. NSM reports that Datatilsynet expects MFA for access to personal data over external networks (V, secondary). | Guidance read under GDPR Art. 32 | Second factor for anyone holding personal-data or HR-sensitive rights (layer 1 P2). |
| S17 | Sweden: IMY Art. 32 decisions (Trygg-Hansa SEK 35 M, Sportadmin, Miljödata) — https://www.imy.se/en/news/administrative-fine-of-sek-35-million-against-trygg-hansa/ (V) | IMY uses "sufficiently strong authentication" as guidance; fines are for an inadequate security level for sensitive data. No explicit MFA rule found. | Guidance under GDPR | Same as S16. |
| S18 | Denmark: Datatilsynet "10 brud" — https://admin.datatilsynet.dk/Media/638512791298187783/Vejledning%20om%20de%2010%20brud%20til%20print.pdf (V); CFCS password guidance (MFA on internet-facing systems, remote access and privileged accounts) — https://cfcs.dk/link/560de57751ca4327b9bf71c2ec042e72.aspx (V) | Requirements rise with risk. CFCS: MFA on every internet-facing system and every privileged account. | Guidance | Layer 1 P2 and above. |
| DK-B | Denmark: bogføringsloven + BEK nr. 97/2023 (digital standard bookkeeping systems) — https://www.retsinformation.dk/eli/lta/2023/97 (V); Erhvervsstyrelsen provider guidance — https://erhvervsstyrelsen.dk/vejledning-vejledning-til-udbydere-af-digitale-standard-bogfoeringssystemer (R, partial) | Guide §5.2 lists minimum IT-security areas including "Adgangsstyring" and "Logning". Measures are the provider's own choice by risk; no explicit MFA rule. §4.3 audit trail: who posted, and posted transactions cannot be changed or deleted. §4.1: MitID check of the customer's CVR. | **Applies to Neovatus as provider** when a registered system is sold in DK | The kit is part of our documented access control. MitID CVR check goes to the backlog (DK sales trigger). |
| S19 | Pakistan: SBP — 2021 digital-services instructions (2FA allowed) https://www.sbp.org.pk/press/2021/Pr-10-Mar-21.pdf (V); C4 annex (cooling-off before key account changes) https://www.sbp.org.pk/bprd/2023/C4-Annex.pdf (V) | These bind banks, PSOs and PSPs. They include 2FA for e-banking and a cooling-off period before key account changes. No rule found for beneficiary addition. | **Not on us** (not a bank or PSP). Concept only. | Concept: a "cooling-off" hold on new or changed payee bank details before the first payment uses them. That fits the existing supplier bank verification (J-S5). |
| S20 | Pakistan: PECA 2016 (Prevention of Electronic Crimes Act) — https://na.gov.pk/uploads/documents/1470910659_707.pdf (V) | A criminal law for unauthorised access, data and identity offences. It places no authentication duty on business systems. A data-protection bill exists but is not law (V). | Not a duty on us | None. The audit trail supports evidence. |

**Summary of legal duties.** Two duties bind us directly: GDPR Art. 32 (S13) and, as a DK provider, the bookkeeping-system
access-control and logging rules (DK-B). Customers carry the NO/SE/DK bookkeeping audit-trail duties and, if in scope, NIS2
Art. 21 (S12) and DORA (S14); they need us to be able to **enforce** MFA. PSD2 and SBP (S9, S19) bind banks and PSPs only, and
we use them as concepts. RFC 9470, OIDC, ASVS, OWASP and ISO are the standards we build to.

## 3. Industry concepts (not copies)

| Product | How it does step-up (concept) | Source | Take |
|---|---|---|---|
| Microsoft Entra ID | Authentication **strengths** (allowed method combinations, e.g. phishing-resistant) per Conditional Access policy. **Authentication context** labels a sensitive action inside an app, e.g. a wire transfer, and a policy maps it to a strength plus "sign-in frequency: every time". Strength and frequency can be met at different times. "Every time" without MFA can loop. | https://learn.microsoft.com/entra/identity/authentication/concept-authentication-strengths ; https://learn.microsoft.com/entra/identity/conditional-access/concept-session-lifetime (V, search summary) | Our two axes match: **strength = acr/LoA** and **frequency = max_age**. Per-action contexts map to our tier table. Never require "every time" for LoA1 (loop risk). |
| Okta | `acr_values` such as `urn:okta:loa:2fa:any` or `phr` (phishing-resistant), with `max_age=0` for re-auth every time. Global session policy, then app policy, then acr_values. Unknown acr values are ignored. | https://developer.okta.com/docs/guides/step-up-authentication/main/ (V) | Absolute-URI acr values. **Never ignore an unknown acr**: Keycloak + auth-service must refuse it (RFC 9470 §5). |
| Keycloak (ours, 25.0) | Browser flow with `Conditional - Level Of Authentication` sub-flows, each with a LoA and a Max Age. `ACR to LoA Mapping`. The `acr` and AMR mappers. WebAuthn passwordless (passkeys) as an alternative. | https://www.keycloak.org/docs/25.0.6/server_admin/index.html (R, sections "browser login flow with step-up mechanism", "ACR to LoA mapping") | §5.2 config. |
| Stripe Dashboard | Identity check before sensitive settings changes, then a **short grace period** for several changes. A bank change needs the existing bank details ("bank challenge"). Optional **two-party approval** for bank add, change and delete. Backup codes and owner recovery. | https://support.stripe.com/questions/why-do-i-need-to-verify-my-identity-in-the-dashboard ; https://support.stripe.com/questions/what-is-a-bank-challenge-and-why-is-it-required ; https://docs.stripe.com/account/approvals (V) | The T1/T2 window is the grace period. Two-party approval already exists for us (J-3, supplier bank approval). The "bank challenge" idea is noted for ESS (J-S6). |
| Banks' payee add (NO/SE/DK BankID, PK banks) | Adding or changing a payee needs SCA bound to that payee, often with a cooling-off or limit on the first payment. | S9, S19 (concept) | T3 for bank-detail changes and payment release. Cooling-off is an option (J-S5). |
| Workday | Step-up or re-authentication policies per **security group** and per sensitive task. Bank-account (payment election) changes notify the worker. Vendor support has no default tenant access. | Workday docs are behind a login (V) | Privilege-based baseline (layer 1) plus per-task step-up, and a notice on bank change. |
| SAP SuccessFactors / S/4 (IAS) | SAP Cloud Identity risk-based authentication: rules per group, IP and auth method force 2FA. S/4 payment release uses workflow plus BCM digital signature. | https://help.sap.com/docs/identity-authentication (V) | Group-based baseline (layer 1). Payment release is T3 plus four-eyes. |

None of these is copied. We take the pattern (strength × freshness × per-action context × privilege baseline) and express it in
our own words and wire format.

## 4. Two layers: privilege baseline and per-action step-up

### 4.1 Layer 1: baseline sign-in strength by the person's highest privilege (Jabran's addition)

- **Privilege class.** user-service computes it per person per active company (and for platform roles) from the effective
  permissions it already resolves. Each permission code carries a class in the permission catalogue. The lead decides whether
  that lives in code or as a column (§8).
- **Check on every human request.** The class rides on the existing `UserLifecycleDecision` as `requiredLoa`. The shared filter
  compares it with the token's `acr`. Below the baseline, the request gets the challenge with `acr_values=<baseline>`, `max_age`
  absent, and `details.reason = PRIVILEGE_BASELINE`.
  - Exempt paths: bootstrap, `/users/me`, sign-out, and the enrolment status read, so the App can explain and route.
- **Enrolment.** When a grant raises a person's class above their enrolled factors, auth-service sets the Keycloak required
  action through the admin port it already has (`IdentitySecurity*`): `CONFIGURE_TOTP` or `webauthn-register`.
  - The next step-up runs the enrolment inside the sign-in.
  - The new right is unusable until the person signs in at the new LoA. The grant itself is not blocked.
- **When a right is removed,** the class drops at the next decision. No re-sign-in is needed.

| Class | Who | Baseline at sign-in | Session limits | Per-action tiers they meet | Sources |
|---|---|---|---|---|---|
| **P0 Employee / ESS** | Only own-data rights (ESS, leave, own pay slip) | LoA1: password, with a second factor allowed (J-S1: required?) | Keycloak defaults (30 min idle, 10 h max) | Own bank change and own private contact change at T2; a second factor is required for that action, with enrolment inline | S4 (AAL1/2), S7, S13; payroll-diversion fraud concept (Workday notice) |
| **P1 Business user** | Normal create and edit rights, no critical rights | LoA1, or LoA2 if the company requires it (J-S2) | Same | Draft deletes T0. Exports of own business data T1. | S5, S12 (customer can enforce) |
| **P2 Critical-rights holder** | Any of: money approve/post/reverse/release, bank-detail edit or approve, HR sensitive read, personal-data export, period close/reopen, tax and fiscal settings, budget approve, role or membership admin | **LoA2**: password plus TOTP or passkey, at every sign-in. Enrolment forced. | 1 h idle (AAL2 SHOULD) | T1, T2 and T3 as in the §6 inventory | S4 AAL2, S11 8.2/8.5, S12 21(2)(j), S16–S18 |
| **P3 Company owner / admin** | Company Owner, approval-limit and Owner-own switch, entitlements, people status, 2FA reset of others | LoA2, with a passkey offered and recommended (AAL2 SHALL offer phishing-resistant) | 1 h idle | T2 by default, T3 for limits, Owner-own and grants of P2/P3 | S4, S7 1.3, S11 8.2 |
| **P4 Platform staff / Super Admin** | Neovatus staff, Enter company, platform roles | **LoA3**: phishing-resistant passkey (WebAuthn, user verification). TOTP alone does not qualify. | 12 h max (AAL3 SHALL), 15 min idle | Enter company FULL T3, READ_ONLY T2; platform role grants T3; every critical action inside FULL at T2 or above with LoA3 | S4 AAL3, iam plan.md:410-417, RULES §13, D-113 |

**Rule:** the required `acr` = max(the person's class baseline, the action's tier floor). The required freshness = the action
tier's `max_age`. A platform person doing a T1 action therefore still presents LoA3.

### 4.2 Layer 2: per-action tiers

| Tier | Freshness (`max_age`) | Strength (`acr` floor) | Binding | Typical |
|---|---|---|---|---|
| **T0** | none | baseline | none | ordinary writes |
| **T1** | sign-in ≤ 5 min (300 s) | baseline | none; one sign-in covers repeated actions within 5 min (the "grace period") | exports, reveal of one record, settings with limited money effect |
| **T2** | ≤ 5 min | **LoA2**, raised by the baseline | none | role grants, bank-detail proposals, period reopen, sensitive reveal |
| **T3** | the authentication happened **after** the challenge was issued (effectively `max_age=0`), ≤ 5 min | LoA2, raised by the baseline | **The challenge is bound to the request digest.** The App shows the server's own summary (amount, currency, payee name, masked account, count for batches). It is single use, voids on any change, and expires in 5 min. | payment release and approval, bank-detail approval, Owner-own use, Enter company FULL, grants of P3/P4, factor reset |

- The 5 minutes follow the PSD2 RTS Art. 4(3)(d) concept (S9) and the existing HR PT5M.
- T3 follows the dynamic-linking concept (S9 Art. 5, S7 1.1/1.5).
- Bulk actions (approve 20 payments) take one T3 whose digest covers the whole batch: count, total and the sorted id list.

## 5. Design

### 5.1 BackEnd shared kit (`shared/step-up`, used by `neoerp-security`)

- **Declaration per endpoint:** `@CriticalAction(id = "accounts.payment.approve", tier = T3, notify = OWNER_AND_SUBJECT, bind = PaymentApproveBinding::class)`.
  - Without the annotation, nothing changes.
  - A start-up check fails the boot if any endpoint on the critical list (a code registry, mirrored in
    `docs/security/critical-actions.md`) lacks the annotation. This is "full coverage from day one" as a test, not a promise.
  - An ArchUnit-style test lists every POST, PUT, PATCH and DELETE handler and requires each to be either annotated or on the
    reviewed "not critical" list.
- **Claims from the verified token only.** `acr`, `auth_time` and `amr` are read from the `Jwt` that Spring has verified. No
  header or body value counts. A missing `auth_time` or `acr` is treated as stale (fail closed, as HR §15 already intends).
- **Clock skew:** 30 s.
- **Challenge response.** 401 with both:
  - `WWW-Authenticate: Bearer error="insufficient_user_authentication", error_description="…", acr_values="<uri>", max_age="300"` (S1);
  - the §6.2 body `code = STEP_UP_REQUIRED`, with `details = { acrValues, maxAge, reason: ACTION|PRIVILEGE_BASELINE|ENROLMENT, actionId, challengeId?, summary? }`.
    - `summary` holds codes and values only (amount, currency, payee name, masked IBAN), never sentences, so the App words it in
      four languages (hr-2-plan-check finding 6).
  - It replaces HR §15 `REAUTH_REQUIRED`.
  - The kit challenges only after authentication and authorization have passed (S1 §9). An unauthorised caller gets the
    normal 403, never the requirements.
- **T3 challenge store.** A table `security_step_up_challenges` in each adopting service (id, actor, company, action id, request
  digest, summary json, issued_at, expires_at, consumed_at, outcome).
  - The App retries with `Neo-Step-Up: <challengeId>`. The kit checks: same actor, digest equal, `auth_time ≥ issued_at − skew`,
    acr high enough, not consumed, not expired. It then consumes the challenge atomically in the same transaction as the action
    (S7 1.5).
  - The digest is the canonical JSON of the bound fields, so a changed amount or payee voids the challenge.
- **Idempotent retry.** The App resends the same body and `Idempotency-Key`. The challenge is not part of the idempotency hash
  (HrIdempotency, Journals), so the retry and any later replay match.
  - A request that was challenged wrote nothing, so the retry is the first write.
- **Audit events** go through each service's existing outbox, with new rows in `docs/security/audit-catalogue.md`:
  - `security.step_up / CHALLENGED`: action, tier, reason, required acr and max_age, token acr and auth_time;
  - `SATISFIED`: plus amr and challenge id;
  - `REFUSED`: stale, wrong acr, digest mismatch, consumed or expired.
  - Keycloak login failures stay in Keycloak events, shipped to audit later (V; backlog).
- **Notification hook:** `StepUpNotifier.after(action, outcome)` runs after commit through the realtime and inbox path. E-mail
  and SMS to a private contact are the existing notifications dependency (hrms §14).
  - Who is notified, per row: the subject (employee or supplier contact), the actor, or the Owner.
- **Platform and Enter company.** The token is the platform person's own, so the platform person's own `acr` and `auth_time` are
  checked, at P4/LoA3.
  - D-113 still refuses sensitive reads whatever the step-up.
  - READ_ONLY never reaches write rows (`PLATFORM_READ_ONLY`).
- **Machine clients:** `TokenKind.MACHINE` skips the kit and UNKNOWN is refused, as today. Internal posting endpoints are not
  step-up rows; the human action that triggered them was.
- **auth-service changes (SEC-1a core):**
  1. Accept `max_age` and `acr_values` on `/oauth2/authorize`. When the current login's `auth_time` or `acr` does not meet them,
     clear auth-service's own login for this request and redirect to Keycloak with the same values. Use an authorization request
     customizer, and request `acr` as essential through `claims`.
  2. In `JwtCustomizerConfig`, copy upstream `auth_time`, `acr` and `amr` into the access and ID tokens, and keep them unchanged
     on refresh.
  3. Answer `unmet_authentication_requirements` when Keycloak returns a lower acr (S1 §5).
  4. Publish acr values in `/.well-known/openid-configuration` as `acr_values_supported`.
  5. Tests: every hop, the refresh keeping `auth_time`, a downgrade refused, and a loop guard for `max_age=0` (Duende loop issue,
     V).

### 5.2 Keycloak configuration (realm yaml, config-cli)

- **ACR to LoA map:** `https://id.neovatus.com/loa/1` → 1, `/loa/2` → 2, `/loa/3` → 3. The URIs are a lead decision (OIDC §2
  says an absolute URI SHOULD be used).
- **Browser flow `neoerp-browser-stepup`:**
  - Cookie, then sub-flows:
    - Conditional LoA 1: password, Max Age 36000;
    - Conditional LoA 2: OTP or WebAuthn, Max Age 0 so the kit decides freshness;
    - Conditional LoA 3: WebAuthn with user verification, Max Age 0.
  - Mappers: `acr loa level`, AMR, and `auth_time` (default; V).
- **WebAuthn policy:** passkeys allowed, user verification required for LoA3. Keep TOTP and recovery codes.
- **No SMS** (S4 restricted), **no e-mail OTP** as a factor (S4 SHALL NOT).
- **Brute force:** keep 5 failures (S9 concept).
- Assess whether to upgrade Keycloak 25 → 26 for passkey maturity. The build checks this first (V).
- **Local dev:**
  - demo users get TOTP seeded by `bootstrap-keycloak.sh`, with the secret kept out of the repo per the secret-files rule;
  - one P4 demo user uses a virtual authenticator in tests;
  - `local-browser-token.py` and `make-demo-tokens.sh` gain `--acr` and `--max-age` so testers can mint stepped-up sessions
    (local only).

### 5.3 App (one shell handler, `:core:network` + shell)

- **Detection.** `NeoSessionNetworkClient` checks for `STEP_UP_REQUIRED` (body) or `insufficient_user_authentication` (header,
  once headers are plumbed) **before** its refresh path. It then suspends the call on a `NeoStepUpCoordinator`
  (single-flight, like `NeoRefreshGate`).
- **Sheet.** One `NeoStepUpSheet` in `NeoEnterpriseShell`, next to the toast host. It shows:
  - why, from the action id, in four languages;
  - for T3, the server summary (amount, payee, masked account) — what you see is what you sign;
  - Continue and Cancel.
  - Continue runs `BrowserPkceSignInUseCase` with `max_age` / `acr_values` added in `PkceAuthorizationFactory` (the single choke
    point for all three platforms).
  - After the code exchange, the App parses the new ID token's `auth_time` and `acr` (OIDC §3.1.3.7) and calls `updateTokens`.
  - It then **retries the original request with the identical headers map** (same `Idempotency-Key`, plus `Neo-Step-Up` for
    T3). `NeoUploadTest` already proves this works for refresh.
- **Platforms.** On iOS, `ASWebAuthenticationSession` is non-ephemeral, which is fine because `max_age` forces the login.
  Android and desktop use the system browser and the loopback redirect. All three exist today.
- **Cancel or failure.** The original call fails with a `NeoFeatureRefusal` (`STEP_UP_CANCELLED`, client-side). The screen keeps
  its unsaved input, because the leave guard and the form state are untouched, and shows "Not saved — sign-in needed".
- **Offline.** The call never left, so there is no challenge. If the network drops during step-up, the request is not retried
  automatically; the person presses Save again with the same key.
- **Enrolment needed** (`reason = ENROLMENT` or `PRIVILEGE_BASELINE`). The sheet explains: "Your new access needs a second
  factor". Keycloak runs the required action in the same browser hop.
- **Accessibility.**
  - `NeoModalFocus` trap; the heading is announced; amounts and payee are read as text, not images; target sizes ≥ 44 pt.
  - A live-region announcement when the retry succeeds or fails. No helper exists yet, so add it to `:designsystem`.
- **Four languages.** `strings_core_stepup.xml` in en/nb/sv/da, one string per action id group and per reason. This goes
  through the i18n naming standard and glossary.

### 5.4 Lockout and recovery

- Keycloak locks after 5 failures (temporary lockout). The App shows the IdP's page; the kit never counts attempts itself.
- **Lost factor:** use a recovery code. Otherwise a company admin or Owner resets the factor (`two-factor-reset`), which is
  itself T3, notifies the person, and revokes their sessions. A P4 reset needs another Super Admin (iam plan).
- **Factor change** (add or remove a passkey or TOTP) needs the current factor (S7 1.3), handled in the Keycloak account console
  flow. Notify the person.
- **Last-Owner rule:** an Owner who cannot step up still has recovery codes. A support-assisted Owner recovery with identity
  proof is a Jabran item (J-S4).

## 6. Full inventory of critical actions

**Status:** E = exists on main `1a16684b`; F = future endpoint (the tier goes into its brief).
**Notify:** S = subject (employee / supplier / customer contact); A = actor; O = Owner / company admins; P = platform audit.
**Path prefixes:** `/api/accounts` (ACC), `/api/hr` (HR), `/api/rbac` and `/api/admin` and `/api/platform` (USR), `/api/org`
(ORG), `/api/internal` and `/api/auth` (AUTH).

### 6.1 Money: bank details

| Service | Endpoint | Tier | Notify | St | Reason / sources |
|---|---|---|---|---|---|
| accounts | POST ACC/suppliers/{id}/bank-change-requests (+ `/files`) | T2 | O | E | Payee-change fraud (BEC); S7, S9 concept |
| accounts | POST …/bank-change-requests/{rid}/approve | **T3** (binds supplier, masked new account, evidence id) | O, A | E | Dynamic linking concept S9 Art. 5; four-eyes exists |
| accounts | POST …/bank-change-requests/{rid}/reject | T1 | A | E | Low risk, but audited |
| accounts | GET ACC/suppliers/{id}/bank-details, bank-history, evidence file | T1 | — | E | Reveal; S13 |
| accounts | Customer bank: POST …/bank-change-requests, /approve, /reject, /files; GET bank-details, history, file | same as supplier rows | O | E | Refund-to-attacker risk |
| accounts | PUT ACC/bank-verification-settings | **T3** | O | E | Weakens a fraud control; S7 2.2 (no downgrade) |
| accounts | PUT ACC/payment-reference-agreements/… | T2 | O | E | Changes where money is matched |
| hr | POST HR/employees/{id}/pay-details | T2 | S (private contact), O | E | Payroll diversion; J-3 |
| hr | POST …/pay-details/{v}/approve | **T3** (binds employee, masked account, effective date) | S, A | E | S9 concept; D-111 Owner-own |
| hr | POST …/pay-details/{v}/reject, /withdraw | T1 | S | E | |
| hr | POST …/pay-details/{v}/reveal | T1 | — | E | S13; D-113 blocks platform |
| hr | ESS own bank change request (HR-3) | T2 with a second factor required (P0 enrols inline) | S (private contact + in-app) | F | Replaces HR §15 `REAUTH_REQUIRED`; Workday concept |
| accounts | Company bank accounts (own payout and receipt accounts) | T3 | O | F | |

### 6.2 Money: payments, postings, periods, budgets, limits

| Service | Endpoint | Tier | Notify | St | Reason / sources |
|---|---|---|---|---|---|
| accounts | POST ACC/payments/{id}/approve, /approval-steps/{n}/approve | **T3** (amount, currency, payee, masked account) | A; O when Owner-own | E | S9 concept, S7 |
| accounts | POST ACC/payments/{id}/submit | T1 | — | E | |
| accounts | POST ACC/payments/{id}/reverse | T2 | O | E | |
| accounts | Payment runs / proposals / release / payment-file export | **T3** (batch digest) | O | F | The bank applies SCA on upload; ours binds what is released |
| accounts | POST ACC/refunds/{id}/approve, /approval-steps/{n}/approve; supplier-refunds/{id}/post | **T3** | A, O | E | Money out |
| accounts | POST ACC/refunds/{id}/reverse, supplier-refunds/{id}/reverse | T2 | O | E | |
| accounts | POST ACC/journals/{id}/post, /approval-steps/{n}/approve | T1; **T2** when the approver uses the Owner-own path | O on Owner-own | E | D-111; S15 audit trail |
| accounts | POST ACC/journals/{id}/reverse, /auto-reversal/cancel | T2 | O | E | |
| accounts | POST ACC/journal-imports/{id}/confirm | T2 (digest: line count, totals) | O | E | Bulk |
| accounts | POST ACC/write-offs/{id}/approve, /reverse; credit-notes/{id}/approve; debit-notes/{id}/approve | T2 | O | E | Revenue loss / fraud |
| accounts | POST ACC/bills/{id}/approve, sales-invoices/{id}/approve | T1 | — | E | Approval of a document, not money out |
| accounts | POST ACC/receipts/{id}/post, /reverse; ar/ap-allocations, /undo | T0 (receipt reverse T1) | — | E | Low; a fully audited bookkeeping act |
| accounts | POST ACC/spreading-schedules/{id}/approve; runs reverse / post-again; allocations runs, reverse-and-run | T1 | — | E | |
| accounts | Opening balances: ar/ap/ob-imports confirm and approve; sie-imports confirm and approve | T2 | O | E | Bulk history |
| accounts | POST ACC/setup/go-live, /setup/replace | **T3** | O | E | Destructive to books |
| accounts | POST ACC/periods/{id}/close, /lock; fiscal-years close, lock, next | T1 | O | E | S15 |
| accounts | POST ACC/periods/{id}/reopen; fiscal-years/{id}/reopen | **T2** | O | E | Reopen allows changes to closed books |
| accounts | POST ACC/budgets/versions/{id}/approve, make-official, make-current-forecast | T1; **T2** on Owner-own self-approval | O on self | E | D-111 |
| accounts | POST ACC/budgets/versions/{id}/lock, reopen, send-back, delete | T1 | — | E | |
| accounts | POST ACC/approval-limits/{kind}/proposals, /confirm | **T3** (kind, old and new limit) | O | E | Changes who can move money |
| accounts | POST …/approval-limits/{kind}/acknowledge-alone (Owner-own switch) | **T3** | O | E | D-111 |
| accounts | POST …/decline, /withdraw | T1 | — | E | |
| user | POST/PUT USR/rbac/standins, /{id}/end | T2 (create), T1 (end) | S, O | E | Delegates approval rights |
| payroll | Pay run approve / release / bank file | **T3** | O | F | |

### 6.3 Settings with money effect

| Service | Endpoint | Tier | Notify | St |
|---|---|---|---|---|
| accounts | POST/PATCH ACC/tax-codes, versions, activate, deactivate | T2 | O | E |
| accounts | PUT ACC/fiscal-registrations | T2 | O | E |
| accounts | PATCH ACC/setup; PUT sie-settings; PUT budgets/settings | T1 | — | E |
| accounts | POST/PATCH ACC/accounts (chart), deactivate | T1 | — | E |
| accounts | PUT ACC/role-mappings/{roleCode} | T2 | O | E |
| accounts | Currencies / exchange rates / number series | T2 | O | F |

### 6.4 Security, users and entitlements

| Service | Endpoint | Tier | Notify | St | Reason |
|---|---|---|---|---|---|
| user | POST USR/rbac/roles, PUT /{id}, /permissions, customise, reset, apply-update, DELETE | T2 | O | E | S11 8.2 |
| user | POST USR/rbac/memberships (invite) | T1; T2 if the roles reach P2+ | O | E | |
| user | PUT …/memberships/{id}/roles, /overrides, /access | T2; **T3** when the grant raises the person to P3 | S, O | E | S8 privilege change; 5.18 |
| user | DELETE …/exceptions/{eid}; PATCH …/status; PATCH rbac/people/{id}/status, branches status | T1 | S | E | Removal is lower risk |
| user | POST/PUT USR/rbac/permissions (catalogue) | T2 (platform only) | P | E | |
| user | POST USR/admin/users/{id}/activate, deactivate, suspend; DELETE; PATCH | T2 | S, P | E | |
| user | POST USR/admin/users/{id}/security/password-reset, two-factor-reset | **T3** | S, P | E | S7 1.3 |
| user | DELETE …/security/sessions[/{sid}] | T1 | S | E | Protective; must never be blocked by step-up → T1 only |
| user | POST/PUT USR/admin/onboarding/invites, resend, revoke | T1 | — | E | |
| user | POST USR/platform/company-access (FULL) | **T3** (company, branch, minutes, reason) | P, O (tenant visible, RULES §13) | E | RULES §13; P4 LoA3 |
| user | POST USR/platform/company-access (READ_ONLY) | T2 | P | E | |
| user | POST USR/platform/super-admins; DELETE | **T3** | P | E | iam plan.md:410-417 (recent MFA) |
| user | POST/PUT USR/platform/staff, remove, roles, standard-roles | T2 (grant roles T3) | P | E | |
| auth | POST AUTH/auth/session-revocations/current | T0 | — | E | Sign-out must always work |
| auth | /api/internal/identities/* , session-revocations | machine (skipped) | — | E | Human step-up is at the user-service caller |
| org | PUT ORG/companies/{cid}/entitlements/modules/…, features/…; branches entitlements; PUT companies/{cid}/modules | T2 | O, P | E | RULES §3 entitlement chain |
| org | POST/PUT agreement, renewals, limits, modules, addenda, branch limits | T2 | O, P | E | §3, §8 |
| org | POST ORG/requests/{id}/approve, review, enrolled, decline | T1 | — | E | |
| user/org | Owner transfer / change of Owner | **T3** for both the outgoing and the incoming Owner | S, O, P | F | |
| auth/user | API keys / service clients for customers | **T3** create, T2 revoke | O | F | |
| user | Own factor add / remove (account console) | T2 with the current factor | S | F (Keycloak) | S7 1.3 |

### 6.5 Personal data

| Service | Endpoint | Tier | Notify | St |
|---|---|---|---|---|
| hr | GET HR/employees/{id}/sensitive; POST …/sensitive/reveal | T1 | — | E |
| hr | PUT HR/employees/{id}/sensitive | T2 | S | E |
| hr | GET HR/employees/export | T2 (sensitive columns), T1 otherwise | O | E |
| accounts | Exports: POST ACC/exports, reports/*/export, budgets export, GET exports/sie4 | T1 | — | E |
| accounts | GET approval-limits/*.csv | T1 | — | E |
| all | Personal-data erasure / anonymisation (GDPR Art. 17) | **T3** | S, O | F |

### 6.6 Destructive

| Service | Endpoint | Tier | Notify | St |
|---|---|---|---|---|
| org | DELETE ORG/companies/{id} | **T3** | O, P | E |
| org | PATCH companies/{id}/suspend, activate; POST provision, enroll | T2 | O, P | E |
| org | DELETE ORG/branches/{id}; suspend, activate, lift-suspension | T2 | O | E |
| hr | DELETE HR/employees/{id}/documents/{docId} | T1 | — | E |
| accounts | DELETE drafts (invoices, bills, journals, receipts, payments, dimensions, keys) | T0 | — | E |

**Count.** About 95 existing endpoints get T1 or higher: 23 at T3 (by endpoint family) and about 40 at T2. About 12 future
families carry a tier in their briefs. Count the exact list from the code registry at SEC-1a (V).

## 7. Risks

1. **auth-service broker hop (finding 1).** SAS max_age support is unverified, and a wrong implementation either never
   re-authenticates or loops.
   - Mitigation: a spike first (one day, in SEC-1a). If SAS cannot be bent cleanly, the fallback is for auth-service to step up
     through Keycloak directly and mint a short "step-up proof" that the kit accepts alongside the access token. That needs a
     lead decision after the spike.
2. **Step-up fatigue.** Too many T2/T3 prompts train people to click through. Mitigations:
   - the 5-min window covers a session of work;
   - T3 applies only to money out, bank details, privilege and destructive actions;
   - the tiers are measured per lane (PRINCIPLES 8).
3. **Lock-out of the only Owner** (J-S4).
4. **The 401 handling change in the App** touches every request path. It needs regression tests for refresh plus step-up races,
   and for uploads and streams.
5. **Coverage drift.** New endpoints are added without a tier. The boot check and the architecture test in §5.1 stop this.
6. **Keycloak 25 passkeys.** If they are immature, LoA3 for platform staff waits on an upgrade. Interim: TOTP plus a recent
   sign-in, and platform role grants stay disabled as today (iam plan).

## 8. Open decisions

### Lead can settle (sources named)

| # | Decision | Recommendation | Sources |
|---|---|---|---|
| L1 | Wire format | 401 + RFC 9470 header + §6.2 body `STEP_UP_REQUIRED`; HR `REAUTH_REQUIRED` retired | S1, finding 4–5 |
| L2 | Tier values | T1/T2 = 300 s; T3 = after challenge, 300 s TTL, single use | S9 Art. 4(3)(d) concept, S7 2.9 |
| L3 | LoA scale and URIs | 3 levels, absolute URIs, published in discovery | S2 §2, S4, Keycloak ACR map |
| L4 | No SMS, no e-mail factor | Factors are TOTP, passkey and recovery codes | S4 §3.1.3.2/3 |
| L5 | Privilege class home | A code registry beside the permission catalogue (`shared/entitlement-catalog` or user-service seeds), reviewed as code; no migration | S11 8.2 |
| L6 | Per-row tiers in §6 | As listed; the security reviewers may raise a row, never lower it without a source | this check |
| L7 | Notifications | In-app now; e-mail/SMS to the private contact rides the existing notifications dependency | hrms §14 |
| L8 | Keycloak upgrade check 25 → 26 | Spike in SEC-1a; upgrade only if passkeys need it | Keycloak docs (V) |

### Jabran only (product, cost, customer experience)

| # | Question | Options | Lead's lean |
|---|---|---|---|
| J-S1 | Second factor for **every** person (including ESS-only) at sign-in, or only for P2+ (and for ESS at the moment of a bank change)? | (a) all; (b) P2+ plus ESS bank change; (c) P2+ only | (b): NIS2 "where appropriate", AAL1 is fine for own-data reads, and the ESS bank change is still protected |
| J-S2 | Can a company make it **stricter** (MFA for all, passkeys for P2, shorter windows)? Never looser than our floor. | yes / no | yes, needed for NIS2 and DORA customers (S12, S14) |
| J-S3 | Which factors: TOTP + passkeys + recovery codes only, or also national eID (BankID NO/SE, MitID DK) later, with cost per sign-in? | | TOTP + passkeys now; eID as a later feature with a cost trigger |
| J-S4 | Recovery when the only Owner loses every factor: support-assisted with identity proof (cost, process), or require two Owners or admins per company? | | require a second admin for P3 companies + documented support process |
| J-S5 | A cooling-off hold on new or changed payee bank details before the first payment (bank concept S19)? | none / 24 h / company setting | company setting, default off (approval already exists) |
| J-S6 | Grace period to enrol a second factor after a high right is granted (0 = blocked until enrolled vs N days)? | 0 / 7 days | 0 for money and bank rights, because the right is simply unusable until enrolled |
| J-S7 | Platform staff (P4) require passkeys (hardware or platform authenticator): a cost and device policy for Neovatus staff | | yes |

## 9. Order, size, migrations, test data, reviews

| Step | Content | Owner | Size | Migrations |
|---|---|---|---|---|
| **SEC-1a** | Spike (auth-service max_age hop, Keycloak LoA flow, passkeys in 25). `shared/step-up` kit (annotation, filter, challenge, T3 store, audit, notifier, boot and architecture checks). auth-service claims plus broker hop. Privilege class in user-service plus `requiredLoa` on the lifecycle decision. Keycloak realm (LoA map, flow, WebAuthn, mappers). Dev tooling `--acr` / `--max-age`. `docs/security/critical-actions.md`, audit-catalogue rows, hrms §15 amended. | Team seat (D-115) | L (spike 1 d + ~4 builder days) | user **V60** only if L5 chooses a column (lean: none); no auth-service table (the claims live in the stored authorization); `security_step_up_challenges` goes in each adopting service's own next migration |
| **SEC-1b** | App: detection before refresh; header plumbing; `NeoStepUpCoordinator`; `NeoStepUpSheet` (T3 summary, cancel, enrolment reason); `PkceAuthorizationFactory` `max_age` / `acr_values`; ID-token claim check; retry with the same headers; the live-region helper; en/nb/sv/da strings. Simulator check on iOS, Android and desktop. | Team seat | M (~2–3 builder days) | — |
| **Adoption: user + org** | §6.4 and §6.6 rows (security, platform, Enter company, entitlements, company delete) | Team seat, with SEC-1a | S–M | user V60 or V61, org **V44** (challenge table) |
| **Adoption: HR** | §6.1 HR rows, sensitive, export, document delete; HR-3 ESS bank change built on the kit | Team seat before HR-3 | S | hr **V16** |
| **Adoption: Accounts** | §6.1–6.3 Accounts rows | new-Mac lane by inbox (D-115) | M (many rows, mostly annotations plus T3 binding classes) | accounts **V91** (or next free at build) |
| **Payroll and future rows** | each future brief carries its tier | the owners | — | — |

- Migration numbers are the next free numbers on main `1a16684b`. Builders confirm at build time, because applied migrations
  never change.
- **Test data:**
  - demo users per class, P0 to P4: an ESS employee, an accountant, an approver with limits, an Owner, and platform staff;
  - TOTP enrolled for P2+ by bootstrap, with the secret generated locally and never printed;
  - a virtual WebAuthn authenticator in the auth-service integration tests;
  - for each tier, one test that fails on the old code (no step-up), and one T3 digest-mismatch test that changes the amount
    and then the payee.
- **Reviews:** two security seats (D-115, PRINCIPLES 3).
  - Opus high on SEC-1a: auth-service and the kit.
  - A second independent seat on the same diff plus the brief only. It covers the wire format, the token claims, the T3
    binding and the coverage checks.
  - SEC-1b gets one reviewer plus a simulator flow on three platforms.
  - Adoption lanes get the normal module review, with a checklist item: "every row in §6 for this module annotated with its
    tier; architecture test green".

## Decisions (2026-12-02)
- **Jabran: J-S1–J-S7 all as recommended** ("Yes to sec-1 recommendations"): (1) second factor for P2+ and for every employee at the moment of an own bank change; (2) companies may make it stricter, never looser than our floor; (3) factors = TOTP + passkeys + recovery codes, no SMS/e-mail codes; national eID a later feature with a cost trigger; (4) companies with P3 rights need a second admin, plus a documented support recovery process with identity proof; (5) cooling-off hold on new/changed payee bank details = company setting, default off; (6) no enrolment grace for money and bank rights (the right is unusable until enrolled); (7) platform staff (P4) use passkeys.
- **Lead: L1–L8 taken as recommended** (sources in §8).
