# NeoID plan check: the phone authenticator first (D-117) — 2026-12-02

This is a paper check for NeoID's first piece, the phone authenticator (D-117), on top of SEC-1 (D-115, D-116). It involved no
code, no Gradle and no stack.

**Read against:**
- Workspace: `.review-channel/lead-decisions.md` D-113, both D-115 entries, D-116, D-117; `docs/drafts/sec-1-plan-check.md`
  (LoA levels, tiers T0–T3, privilege classes P0–P4, Keycloak 25 findings, the auth-service broker hop);
  `docs/drafts/ADR-025-realtime-notifications.md` (push-service, Q3/Q4, P-30/P-31); `docs/drafts/ADR-028-app-modules.md`;
  `docs/backlog.md` rows "NeoERP mobile authenticator", "KYC / eID verification", "Company grant".
- BackEnd `origin/main` `6650b45a` and `origin/sec/1a-step-up` `79bdea66`: `docs/agents/sec-1a/contract.md`; auth-service
  `JwtCustomizerConfig.kt:96-109` (`neoerp_identity_id`, `idp_sid`), `V7__stable_neoerp_identities.sql`, migrations up to
  `V13`; `infra/compose.yml:48` (Keycloak 25.0, stock image); `infra/keycloak/realm/neoerp-realm.yaml:20` (`realm: NeoERP`);
  `services/` (no push or device code anywhere); `shared/step-up`, `shared/field-cipher`.
- App `origin/main` `0b16d74bf`: `settings.gradle.kts` (`:composeApp`, `:core:*`, `:designsystem`, `:feature:hr`);
  `core/network/.../NeoErpTokenStore.{ios,android,jvm}.kt` (Keychain on iOS); `composeApp/build.gradle.kts:322`
  (`applicationId = com.neovatus.neoerp.app`), `iosApp/Configuration/Config.xcconfig:4`; Android `minSdk 24`. No push,
  biometric, Secure Enclave, App Attest or Play Integrity code exists.

Source marks: **(R)** I read it on the page today. **(V)** to verify: a search summary, a secondary source, or a page I could not
read in full.

## 1. Findings that change the plan (read first)

1. **NIST SP 800-63B rev 4 no longer accepts "compare and approve".** The §3.1.3 note says the method that compares secrets and
   asks for approval on the phone "is no longer considered acceptable", and that "presenting the claimant with a list of secrets
   to compare is not sufficient" (R). So Okta's "tap the matching number out of three" (V) is out. The person must **type** the
   number shown on the sign-in screen into the phone (Microsoft, GitHub, Duo Verified Push concept).
   - §3.1.3.2 also says an out-of-band secret is "at least six decimal digits" in all cases, the request is invalid after 10
     minutes, each secret is used once, and a new secret does not reset the failure count (R). Microsoft and GitHub use two
     digits (R, V). Our approval's proof is a **device-bound key signature with biometric or PIN activation**, not the typed
     number, so a two-digit number is defensible as session binding and anti-fatigue. It is still a documented deviation from
     the NIST text: lead decision L4.
2. **Push approval is LoA2, never LoA3.** Rev 4: "Out-of-band authentication is not phishing-resistant", and AAL3 needs a
   cryptographic authenticator with verifier-name binding (§2.3.1, §3.2.5, R). Platform staff (P4, LoA3 per J-S7) keep passkeys.
   Push meets the P2/P3 baseline and every T1–T3 action of a P0–P3 person.
3. **The issuer chain decides where push lives.** Services trust auth-service (Spring Authorization Server); auth-service brokers
   Keycloak (sec-1 finding 1). Step-up and sign-in strength come from Keycloak's browser flow (LoA sub-flows, `acr`, `amr`).
   A push approval that bypasses Keycloak would make auth-service mint `acr` itself. We would then have two sources of truth for
   "who authenticated how", and the other products in NeoID-2 would never see it. **The push step belongs in Keycloak's flow as a
   thin authenticator** that calls a NeoID service (§2, option D).
4. **T3 on the device needs a small addition to the SEC-1a contract.** Today a T3 retry is accepted only after a new OIDC
   sign-in (`auth_time ≥ issued_at`, contract §4). A phone confirmation is a new authentication event after the challenge, but it
   does not go through `/oauth2/authorize`. The kit needs a second satisfier, a signed **step-up proof** from NeoID bound to
   `challengeId` + digest. This is the same shape as sec-1 risk 1's fallback. It is additive: the challenge format does not
   change (§2.5).
5. **Names are not Neovatus-wide yet.** The `acr` URIs are (`https://id.neovatus.com/loa/…`, contract §1). But the realm is
   `NeoERP`, the stable person id is `auth.neoerp_identities` with the claim `neoerp_identity_id`, and the App ids are
   `com.neovatus.neoerp.app`. NeoID-1 must key devices to the **stable identity id** (it survives an issuer change through
   `external_identity_links`), never to the Keycloak user id of realm `NeoERP`. Renaming realm, claim and table is NeoID-2 work
   (§1.2).
6. **A key in one app cannot be used by the other app.** App Attest keys, Secure Enclave keys and Android Keystore keys belong to
   one app (iOS: one keychain access group per team at best; Android: none shared) (V). A phone with both the NeoERP app and a
   NeoID app is therefore **two paired devices**. The shared module shares code, not keys. That is fine and also gives a natural
   migration: pair the NeoID app, then remove the NeoERP pairing.
7. **Keycloak 25 → 26 is due before the SPI is built.** Passkeys became officially supported in Keycloak 26.4 (2025-09-30;
   preview since 23) (V, keycloak.org release post). The current docs are 26.8.2 (R, header). A custom authenticator is compiled
   against one Keycloak major, so build it once on 26.x and not twice. This settles sec-1 L8 ("upgrade only if passkeys need it"):
   they do. It also needs a **custom Keycloak image** (stock `quay.io/keycloak/keycloak:25.0` today, plus config-cli), which is
   new operations work.
8. **Push is earlier than ADR-025 planned.** ADR-025 builds `push-service` "later" (RT-7) and decides on direct APNs + FCM, a
   payload with only an id and a deep link, Neovatus-owned Apple/Firebase accounts (P-30) and an egress allowlist (P-31).
   NeoID-1 needs push first and must work when `notification-service` is down. So: one shared sender library (`shared/push`),
   used now by `neoid-service` and later by `push-service`. Authenticator device keys stay separate from notification device
   tokens.
9. **Phones without Google services get no FCM and no Play Integrity.** This covers Huawei phones since 2019, and those are common
   in Pakistan (V). They still work with TOTP in the same app, plus a pull when the app opens. HMS Push is a later feature
   (question J-N6).
10. **The simulator cannot test the real thing.** The iOS simulator has no Secure Enclave and no App Attest (V), and emulators
    give weak or no key attestation (V). Local and simulator runs use a software key flagged `UNATTESTED`, accepted **only** in the
    local profile. Real-device acceptance is a go-live row.

### 1.1 What the backlog and D-117 said, against today

| Claim | Today | Verdict |
|---|---|---|
| Backlog: "a Keycloak extension or auth-service handling" | Issuer chain (finding 3) | **Decided by this check**: a thin Keycloak authenticator SPI + `neoid-service` (option D) |
| Backlog/D-117: number matching against MFA fatigue (NIST) | Rev 4 rejects pick-from-a-list (finding 1) | **Changed**: type the number; length is L4 |
| Backlog: "Passkeys via phone (QR + Face ID) already come with SEC-1" | Keycloak 25, passkeys official only from 26.4 | **Holds after the upgrade** (finding 7); hybrid QR is the browser's and the OS's job, not ours |
| D-117: push, passkeys and T3 at "the SEC-1 LoA levels" | Push = LoA2 only (finding 2) | **Narrowed** |
| D-117: "identifiers already Neovatus-wide" | `acr` yes; realm, claim, table and bundle id no (finding 5) | **Partly**: NeoID-1 keys devices on the identity id; renames in NeoID-2 |
| ADR-025: push-service later | NeoID needs push now (finding 8) | **Changed**: `shared/push` now, push-service still later |
| SEC-1 T3 = new OIDC sign-in after the challenge | Phone confirmation is not an OIDC sign-in (finding 4) | **Additive contract change**: step-up proof |

### 1.2 Target picture of NeoID

NeoID is Neovatus identity: **one person, one account, many products, many companies.**

| Part | What it is | When |
|---|---|---|
| **Authenticator** | A paired phone app that approves sign-ins (typed number + biometrics or PIN), confirms T3 actions with the amount and payee shown and signed on the device, and holds TOTP as the offline fallback | NeoID-1 (now, after SEC-1) |
| **SSO** | One sign-in across Neovatus products (NeoERP, later products), one account page (factors, devices, sessions), shared sign-out | NeoID-2 |
| **Verified identity** | Proof that the account belongs to a named real person (BankID NO/SE, MitID DK, Freja, EUDI wallet, NADRA), stored as a verification status with assurance level, provider and date | NeoID-3, its own purpose (D-113, backlog) |

**What NeoID-1 must not block later:**
- **Issuer naming.** Reserve `https://id.neovatus.com` as the NeoID issuer (Keycloak, NeoID-2). auth-service stays NeoERP's own
  authorization server and token issuer for NeoERP APIs. New code uses `neoid` names (service, module, audit events, Keychain
  service) and never `neoerp` for identity concepts.
- **Account model.** The device registry keys on the stable identity id (`auth.neoerp_identities.id` today, to become the NeoID
  person id). A device belongs to a **person**, never to a company, membership or branch. Approval screens show the product and,
  where it applies, the company. Tenant data (company names) reaches the phone only through the authenticated pull, never in a
  push.
- **Multi-product.** Every approval request carries `product` (`neoerp` now) and `client` (desktop, Android, iOS, web). The
  phone words them from codes. No NeoERP enum leaks into the NeoID API.
- **Multi-tenant.** One person in five companies has one set of devices. Company policy (J-S2 "stricter, never looser") may
  require push or forbid it. It cannot own or reset a device that the person also uses for other companies. An admin reset
  (J-S4) revokes the person's factors for **all** companies, so it stays a platform-audited T3 action with notice to the person.
- **KYC later.** No identity attribute (name, national id, date of birth) goes into the device registry. Verification gets its own
  tables, scope and DPA line (GDPR Art. 5(1)(b), D-113).

## 2. Architecture options

### 2.1 Where the authenticator lives

| Option | What it is | For | Against |
|---|---|---|---|
| **A. Keycloak extension only** | Authenticator SPI (push + number) and required action (pairing) inside Keycloak. Device keys stored as Keycloak credentials; push sent from Keycloak. | One system for every factor. `acr`/`amr` come out of the LoA flow for free. SSO-ready. | Push, attestation (App Attest, Play Integrity), T3 confirmations and device APIs inside Keycloak: a large custom Java surface on an IdP with no stable SPI promise across majors (V); needs a custom image; APNs/FCM secrets in Keycloak; T3 is not a sign-in, so it does not fit the flow. |
| **B. auth-service handles push** | auth-service sends the push and, on approval, treats the session as LoA2. | No Keycloak code. | auth-service would mint `acr` that Keycloak never saw: two truths (finding 3). NeoID-2 products never see it. auth-service gets device crypto, push and attestation on top of the broker hop that is already sec-1's riskiest part. |
| **C. Own NeoID IdP** | Replace Keycloak with our own OpenID provider. | Full control. | Rebuilds passwords, brute force, WebAuthn, federation, account console and admin. Months of security-critical work with no customer benefit now. Rejected. |
| **D. Thin Keycloak SPI + `neoid-service`** (recommended) | Keycloak keeps the sign-in: a small authenticator "NeoID approval" (shows the number, waits, checks the result) inside the LoA2 sub-flow next to OTP and WebAuthn, plus a required action "Pair a phone". **`neoid-service`** (new Spring Boot service, own DB) owns devices, pairing, attestation, push, approval requests, T3 confirmations, rate limits and recovery events. | Keycloak stays the single source of `acr`/`amr` and becomes NeoID-2's SSO. Small SPI surface (two classes and an FTL page). Device logic is ours, testable in JVM, and reviewed like any service. T3 confirmations do not need Keycloak. | Two systems to run. A machine call from Keycloak to `neoid-service` (client credentials, internal network). Custom Keycloak image. |

**Recommendation: D.** It matches the industry split. Keycloak's own CIBA support delegates to an external "authentication
channel" over HTTP (the `ciba-http-auth-channel` provider, V), which is the same seam that `neoid-service` fills.

### 2.2 How SEC-1's levels map

| Event | Keycloak sub-flow | `acr` | `amr` (RFC 8176, V) | Counts for |
|---|---|---|---|---|
| Password + NeoID approval (typed number, key signature after biometric/PIN) | Conditional LoA 2: OTP **or** WebAuthn **or** NeoID approval | `…/loa/2` | `["pwd","mca","hwk","user"]` (`mca` = multiple-channel; set from the authenticator's config) | P2/P3 baseline; T1–T3 for P0–P3 |
| Password + TOTP from the same app | Conditional LoA 2 (built-in OTP) | `…/loa/2` | `["pwd","otp"]` | same |
| Passkey with UV (phone through hybrid QR, or platform) | Conditional LoA 3 | `…/loa/3` | `["hwk","user"]` (+ `fpt`/`face` if reported) | everything, including P4 |
| T3 confirmation on the phone (no browser) | none: NeoID step-up proof (§2.5) | proof claim `acr = …/loa/2` | `["mca","hwk","user"]` | T3 for P0–P3; **never** P4 |

Freshness: Keycloak's LoA 2 sub-flow keeps Max Age 0 (sec-1 §5.2), so the kit decides freshness, as today.

### 2.3 Pairing (binding the phone)

1. **Start, signed in.** On desktop, web or the NeoERP app, the person opens "Security → Phone sign-in → Pair a phone". Pairing a
   factor is itself **T2**. For a person whose first factor this is (P2 enrolment through the Keycloak required action), the
   same binding rule as SEC-1's TOTP enrolment applies: rev 4 §4.1.2.1 allows binding at the lower of the account's current
   AAL and the new one's (R).
2. **QR + one-time code.** `neoid-service` creates a pairing session: a 128-bit token in the QR (`neoid://pair?t=…`, with the
   region host), plus an 8-character manual code (Crockford base32, about 40 bits) for when the camera fails. It expires in
   **5 minutes**, is single use, and allows 5 manual-code failures per session and 20 per identity per day. The QR refreshes
   every 30 s (BankID "secure start" concept: a short-lived code stops screenshot reuse, V).
3. **Phone creates its key.**
   - iOS: P-256 key in the **Secure Enclave** (`kSecAttrTokenIDSecureEnclave`), with access control `biometryCurrentSet` or
     `userPresence` (device passcode fallback), non-exportable (V, Apple docs).
   - Android: EC P-256 in **StrongBox** when present, otherwise TEE (`setIsStrongBoxBacked(true)`, falling back on
     `StrongBoxUnavailableException`, V); `setUserAuthenticationRequired(true)` with `BiometricPrompt` + `CryptoObject`.
4. **Attestation.**
   - iOS: **App Attest**. `generateKey` → `attestKey(clientDataHash = SHA-256(pairing token ‖ device public key))`. The server
     verifies against Apple's App Attest root and stores the App Attest key id and counter. Later approvals carry an App Attest
     assertion (V).
   - Android: **Key attestation** chain for the signing key, with the server's nonce as the attestation challenge. The server
     checks the chain to Google's root and requires security level TEE or StrongBox (V). Plus a **Play Integrity** standard
     request with `requestHash` = the same digest (V).
   - Policy: a failed or missing attestation is **refused** in production (pairing fails with a clear message), and accepted as
     `UNATTESTED` only in the local profile (finding 10). Rooted or jailbroken signals from Play Integrity refuse pairing.
5. **Push token.** APNs device token or FCM registration token, stored encrypted (`shared/field-cipher`).
6. **Confirm on both screens.** The phone shows "Pair *iPhone 15* with NeoERP for *jabran@…*?" and the person approves with
   biometrics or PIN. The start screen then shows "Paired". Every other paired device and the person's e-mail get a **new device
   notice**. Rev 4 §4.1.2.1: "the CSP SHALL notify the subscriber" by a separate mechanism (R).
7. **The NeoERP app on the same phone** can pair "this phone" without a QR (after a T2 step-up). The pairing token passes inside
   the app. Attestation is still required.

### 2.4 Sign-in approval (push + number matching)

1. The Keycloak LoA2 sub-flow offers "Approve on your phone" when the person has a paired device (otherwise OTP or passkey).
   The SPI asks `neoid-service` for an approval request: `POST /internal/neoid/approvals {identityId, product, client, ip,
   userAgent, acr}` → `{requestId (≥128 bits), number}`. Concept and field names follow CIBA (`auth_req_id`, binding message),
   so a CIBA endpoint can be added later without a redesign (CIBA Core 1.0 Final, 2021, R).
2. **Push = wake-up only.** The APNs/FCM payload carries no request id, no name, no company and no number. iOS uses an alert with
   `loc-key` (the text comes from the app's own strings in four languages) and FCM a data message. Apple: no customer or
   sensitive data in a payload (V). ADR-025 Q4 already says "push shows only category". The app then **pulls**
   `GET /api/neoid/devices/me/pending`, signed with the device key (a request signature header over method, path, time and body
   hash), and gets the request details.
3. **The phone shows the context:** product, client type, approximate place (city and country from IP, J-N5), time, and for
   NeoERP the sign-in purpose ("Sign in" / "Confirm an action"). The person **types the number** shown on the sign-in page and
   approves with biometrics or PIN. The device signs `{requestId, number, decision, deviceTime}`.
4. `neoid-service` checks the signature, the device status, the attestation (App Attest assertion counter or Play Integrity
   verdict, at most once per 24 h per device on Android to stay within quota, V), the number, single use and the **2-minute
   expiry** (stricter than rev 4's 10 minutes, R). The Keycloak page polls its own action URL every 2 s and continues on
   APPROVED.
5. **Several devices.** The push goes to all active devices. The first valid answer wins and the others are cleared on their next
   pull.
6. **Same device.** When the sign-in started inside the NeoERP app on the same phone that is paired, the app may show
   Approve/Deny without the number. Microsoft does this ("no increased risk … because the prompt only shows on the device that
   initiated the sign in", R). It needs proof that it is the same install (the device key signs the authorize request): lead L5,
   default off in NeoID-1.

**Anti-fatigue (rev 4 §3.1.3.2 "SHOULD implement a reasonable limit", R):**
- At most **3 open requests per identity per 10 minutes** and **10 per hour**. Beyond that the sub-flow hides "Approve on your
  phone" for 30 minutes and offers TOTP or a passkey.
- Wrong numbers count toward one failure counter per device (rev 4: a new secret does not reset it). After 5, the device is
  suspended until the person re-confirms it with another factor.
- **"No, it wasn't me" = deny + report.** The request is refused, push is paused for that identity for 30 minutes, an audit event
  `neoid.approval / REPORTED` (IP, client, place) is written, the person is told by e-mail, and a platform security queue row is
  created. The person is offered "Change password" (the password was right, or the push would not have been sent). Company
  admins are **not** told by default (the sign-in is not tied to one company); J-S2 lets a company opt in to a notice.
- No approval request is created before the password step has passed (the push is never a first factor in NeoID-1).

### 2.5 T3 confirmation on the device (dynamic linking concept)

1. The App calls a T3 action and gets the SEC-1a challenge (`challengeId`, `summary` codes, `expiresAt`).
2. The step-up sheet offers **"Confirm on your phone"** (the default when a device is paired and the person is P0–P3) or "Sign
   in again" (today's path).
3. The App calls `POST /api/neoid/confirmations {service, challengeId}`. `neoid-service` fetches the challenge **from the owning
   service** through a machine call (`GET /api/internal/step-up/challenges/{id}` → actor, action id, digest, summary,
   `issued_at`, `expires_at`). The phone shows what the **server** holds, not what the desktop says, so a compromised desktop
   cannot change what is shown (OWASP "what you see is what you sign", sec-1 S7).
4. Push wake-up → pull → the phone shows the action in the person's language from codes: amount + currency, payee name, masked
   account, or count + total for a batch, and the company name. The person approves with biometrics or PIN. The device signs
   `{challengeId, digest, SHA-256(canonical summary), decision}`. No number is typed: the person is reading the transaction
   itself.
5. `neoid-service` verifies and issues a **step-up proof**: a JWS signed with its own key (JWKS published internally), with
   `aud` = the service, `sub` = identity id, `jti` = `challengeId`, `digest`, `acr = …/loa/2`, `amr`, `auth_time` = the approval
   time, and `exp` of 60 s.
6. The App retries with `Neo-Step-Up: <challengeId>` + `Neo-Step-Up-Proof: <jws>`. The kit accepts it **instead of** a new OIDC
   sign-in when: the signature is valid, `aud` is the service, `sub` matches the token's person, `jti` and digest match the stored
   challenge, `auth_time ≥ issued_at − 30 s`, the required `acr` ≤ LoA2, and the challenge is unused. It then consumes the
   challenge in the same transaction (single use, as today). A P4 person (LoA3) never gets this path.
7. Any change to amount, payee or batch makes a new digest, so the old proof fails `CHALLENGE_MISMATCH` (contract §2).
8. **PSD2 dynamic linking** (Art. 5 RTS) is a concept only: NeoERP is not a PSP (sec-1 S9). We take the payer seeing amount and
   payee, a code specific to them, and any change voiding it.

### 2.6 TOTP fallback inside the same app

- The app is also an RFC 6238 authenticator (V): it can scan Keycloak's `otpauth://` QR when the person sets up TOTP. Keycloak
  defaults are SHA-1, 6 digits, 30 s (sec-1 finding 3). The secret is stored in the Keychain (`WhenUnlockedThisDeviceOnly`) or
  in Keystore-wrapped storage, never backed up, and shown only after biometrics or PIN.
- It works with no network and no push (finding 9). Keycloak's own OTP form verifies it: no BackEnd work.
- TOTP on the same phone as the push key is the same "something you have". It is a fallback, not a second factor on top.

### 2.7 Recovery and device loss

| Case | Path | Sources |
|---|---|---|
| Phone lost, other factor available | Sign in with TOTP (on another device), a passkey or a **recovery code** (SEC-1, Keycloak). Open "Phone sign-in", remove the device (T2). Removal revokes the device key and push token at once. | rev 4 §4.3 "SHALL suspend, invalidate, or destroy" (R) |
| Phone lost, no other factor | Recovery code → the person must pair a new phone or set up TOTP in the same session (Keycloak required action). Using a recovery code notifies the person and invalidates that code. | rev 4 §4.2.1: ≥64-bit codes, single use (R) |
| No factor and no recovery code | **Admin reset** (`two-factor-reset`, already T3 in SEC-1), which now also revokes NeoID devices. A P3 company has a second admin (J-S4). For the last Owner: the documented **support recovery with identity proof** (J-S4); NeoID-3 eID can replace manual proof later. | J-S4; rev 4 §4.2.4 "repeating a portion of the identity proofing" (R) |
| Phone replaced | Pair the new phone (T2 from the old phone's approval, or another factor), then remove the old one. | rev 4 §4.1.2.1 (R) |
| Phone stolen and unlocked | The key needs biometrics or the passcode for each use (`biometryCurrentSet`: new fingerprints invalidate the key, V). Removing the device from any session revokes it. | MASVS-AUTH, MASVS-STORAGE (V) |

- **Multi-device:** at most 5 active devices per identity (lead L6). Each has a name, platform, paired time, last-used time and
  attestation level, shown in the account page and in the app.
- **Inactivity:** a device not used for 180 days is suspended (the person re-confirms it with another factor).

### 2.8 Desktop

- The desktop app (JVM) has **no authenticator role**: no device key, no approvals, no TOTP. It shows the number on Keycloak's
  page in the system browser, the pairing QR in "Pair a phone", and the "Confirm on your phone" waiting state for T3.
- Desktop passkeys stay with the OS and browser (hybrid QR to the phone, CTAP 2.2 "hybrid", V).

### 2.9 Shared KMP module for the NeoID app and the NeoERP app

- **Module:** `:feature:neoid` (ADR-028 pattern: born as a module, own strings `neoid_*` in en/nb/sv/da, border test: it imports
  only `:core:*` and `:designsystem`, never another feature or `:composeApp`).
- **Inside it:**
  - `commonMain`: pairing, pending list, approval and T3 screens, TOTP list, devices page; `NeoIdApi` (DTOs, request signing);
    and a `NeoIdKeyStore` / `NeoIdAttestation` / `NeoIdPushRegistrar` / `NeoIdBiometricGate` `expect` interface.
  - `iosMain`: Security framework (Secure Enclave), LocalAuthentication, DeviceCheck (App Attest), UserNotifications, through
    Kotlin/Native interop.
  - `androidMain`: Keystore + BiometricPrompt, Key attestation, Play Integrity, FCM.
  - `jvmMain`: the desktop parts only (QR and number display, waiting state), with the authenticator interfaces bound to "not
    available".
- **Two apps.** The NeoERP app registers the feature like `:feature:hr`. A NeoID app is a second, thin app target in the same App
  repo (its own bundle id `com.neovatus.neoid`, its own app id, its own App Attest/Firebase registration), which depends on
  `:feature:neoid` + `:core:*` + `:designsystem` only. No second repo; the code is shared and the keys are not (finding 6).
- **Size tests** at the QA sizes, Larger Text and 667×375 for the approval and T3 screens. Accessibility: the number and amount
  are read as text, targets ≥ 44 pt, the approve button is disabled until the number is typed.

### 2.10 BackEnd pieces

- **`neoid-service`** (new, `services/neoid-service`, own database per the existing pattern, gateway route `/api/neoid/**`,
  `/internal/neoid/**` for machine callers only).
  - Tables (V1): `devices` (identity id, platform, name, public key, attestation kind and level, App Attest key id + counter,
    status, paired/last-used), `push_endpoints` (encrypted token, provider), `pairing_sessions`, `approval_requests`,
    `t3_confirmations`, `rate_counters`, `device_events` (outbox to audit-service).
  - Machine clients: Keycloak SPI (`neoid.approval.write/read`), the kit's challenge read on each adopting service
    (`step-up.challenge.read`), user-service (`neoid.device.revoke` for admin reset), all in auth-service's `MachineClientCatalog`.
- **`shared/push`**: APNs HTTP/2 with token auth (.p8 key) and FCM HTTP v1 (service account), retry, 410/UNREGISTERED →
  deactivate. Secrets from the secret store (P-30), egress allowlist (P-31).
- **`keycloak/neoid-spi`** (BackEnd Gradle module building a jar): `NeoIdApprovalAuthenticator` (+ factory, FTL page with the
  number and polling), `NeoIdPairRequiredAction`, and a Keycloak credential type `neoid-device` that holds no secret (only a
  pointer) so "has a second factor" and the LoA2 conditions see it. Infra: `infra/keycloak/Dockerfile` (FROM keycloak 26.x + jar
  + `kc.sh build`), compose switch, config-cli realm update.
- **`shared/step-up`**: the step-up proof satisfier (finding 4) + an internal challenge read endpoint in each adopting service,
  plus a SEC-1a contract addendum §4.1.
- **Audit:** `neoid.device / PAIRED, REMOVED, SUSPENDED, ATTESTATION_FAILED`, `neoid.approval / SENT, APPROVED, DENIED, REPORTED,
  EXPIRED, RATE_LIMITED`, `neoid.t3 / CONFIRMED, DENIED`. Rows in `docs/security/audit-catalogue.md`.

## 3. Standards and law check

"Applies" means a legal or contractual duty on Neovatus or our customers. "Concept" means we use the idea without being bound.

| # | Source (URL, mark) | What matters here | Applies? | What NeoID-1 takes |
|---|---|---|---|---|
| N1 | NIST SP 800-63B rev 4 — https://pages.nist.gov/800-63-4/sp800-63b.html (R, §2.3, §3.1.3, §3.1.3.2, §3.1.3.4, §3.1.7, §3.2.2, §3.2.5, §4.1–4.3 read; §3.2.3 biometrics not read) | OOB is not phishing-resistant and not AAL3. Compare-and-approve is "no longer considered acceptable"; a list to compare is not enough. Secret ≥ 6 digits; 10-min validity; failures not reset by a new secret; "SHOULD implement a reasonable limit" on push. Multi-factor OOB: the activation factor on each use. ≤ 100 failures. A new authenticator → notify by an independent channel. Recovery codes ≥ 64 bits, single use. Syncable keys allowed at AAL2, not AAL3. | US federal; concept for us (sec-1 S4) | Typed number (L4), push = LoA2, 2-min expiry, rate limits, failure counter per device, biometric/PIN on each use, new-device notice, recovery as §2.7 |
| N2 | W3C WebAuthn Level 3 — https://www.w3.org/TR/webauthn-3/ ; W3C news (REC 2026-08-25) https://www.w3.org/news/2026/web-authentication-an-api-for-accessing-public-key-credentials-level-3-is-now-a-w3c-recommendation/ (V) | Passkeys; `hybrid` transport added; related origins. | Standard | LoA3 = passkey with UV (SEC-1). The NeoID app is **not** a passkey provider in NeoID-1 (platform providers do it). |
| N3 | FIDO CTAP 2.2 — https://fidoalliance.org/specs/fido-v2.2-rd-20241003/fido-client-to-authenticator-protocol-v2.2-rd-20241003.html (V); CTAP 2.3 adds BLE as a hybrid data channel (V) | Hybrid (QR) cross-device passkey use. | Standard | The desktop uses phone passkeys through the OS. Being a credential provider is a NeoID-2 option. |
| N4 | OpenID CIBA Core 1.0 (Final, 2021-09-01) — https://openid.net/specs/openid-client-initiated-backchannel-authentication-core-1_0.html (R) | A backchannel request with a hint and a `binding_message` shown on both devices; `auth_req_id` ≥ 128 bits, single use; poll/ping/push delivery. How the authentication device is reached is out of scope. | Standard (voluntary) | Name and shape the approval API after CIBA (L3); expose real CIBA in NeoID-2 if a product or call-centre needs it. |
| N5 | Keycloak CIBA `ciba-auth-channel` SPI — https://docs.redhat.com/ja/documentation/red_hat_build_of_keycloak/26.0/html/server_configuration_guide/all-provider-config-ciba-auth-channel (V) | Keycloak hands CIBA to an external HTTP auth channel. | Product fact | Confirms option D's seam. |
| N6 | RFC 6238 TOTP — https://www.rfc-editor.org/rfc/rfc6238 (V, known) | HMAC-based time step, usually 30 s. | Standard | Offline fallback in the same app (§2.6). |
| N7 | RFC 8628 Device Authorization Grant — https://www.rfc-editor.org/rfc/rfc8628 (R) | For input-constrained devices; the user types a code on another device; §5.4 remote phishing risk. | Not needed: our phones have browsers | **Not used.** Pairing uses a QR from a signed-in session, which avoids §5.4. |
| N8 | RFC 8176 AMR values — https://www.rfc-editor.org/rfc/rfc8176 (V) | `mca`, `hwk`, `user`, `otp`, `pwd`, `fpt`, `face`. | Standard | `amr` values in §2.2. |
| N9 | OWASP MASVS v2.1 — https://mas.owasp.org/MASVS/ (V, secondary summaries) | STORAGE-1/2, CRYPTO, AUTH (local auth for sensitive operations), NETWORK, PLATFORM, CODE, RESILIENCE-1..4 (integrity, anti-tamper), PRIVACY. Server auth is delegated to ASVS. | Standard; customers' mobile pen tests use it | Review checklist for NeoID-1b: L2 + RESILIENCE (high-value app) |
| N10 | Apple App Attest — https://developer.apple.com/documentation/devicecheck/establishing-your-app-s-integrity (V) | Secure-Enclave key certified by Apple; assertions per request; ramp up carefully; `isSupported`. | Platform | Pairing attestation + assertions (§2.3) |
| N11 | Android Key attestation — https://developer.android.com/privacy-and-security/security-key-attestation (V); Keystore/StrongBox — https://developer.android.com/privacy-and-security/keystore (V); Play Integrity standard request — https://developer.android.com/google/play/integrity/standard (V) | Verify the chain to Google's root on a server; level TEE/StrongBox; `requestHash` binds the verdict to the request. | Platform | §2.3, §2.4 |
| N12 | Apple push payload guidance — https://developer.apple.com/documentation/usernotifications/generating-a-remote-notification (V) | No customer or sensitive data in a payload; encrypt if unavoidable. | Platform rule | Wake-up + pull (§2.4); no service extension needed |
| N13 | PSD2 RTS Art. 4–5, Reg. (EU) 2018/389 — https://eur-lex.europa.eu/eli/reg_del/2018/389/oj/eng (R in sec-1 S9) | Dynamic linking: amount and payee shown, code specific, any change voids it. | **Concept only**: not a PSP | §2.5 |
| N14 | eIDAS 2.0, Reg. (EU) 2024/1183 — https://eur-lex.europa.eu/eli/reg/2024/1183/oj (V); Commission EUDI page https://ec.europa.eu/digital-building-blocks/sites/display/EUDIGITALIDENTITYWALLET/The+European+Digital+Identity+Regulation (V); Garrigues timetable https://www.garrigues.com/en_GB/garrigues-digital/european-digital-identity-wallet-now-has-timetable-tasks-be-completed-december (V) | Each Member State offers a free EUDI wallet by **24 Dec 2026**. Private relying parties that law or contract requires to use strong user authentication must accept the wallet (Art. 5f), reported from **24 Dec 2027**. Wallet issuers are certified. | Not on NeoID-1. NeoID-3: we would be a **relying party**, not a wallet. Norway via EEA (V). | NeoID-3 reads PID from the EUDI wallet, BankID or MitID through a broker. NeoID never tries to be a wallet. LoA wording maps to substantial/high. |
| N15 | GDPR Art. 4(14), Art. 9 — https://eur-lex.europa.eu/eli/reg/2016/679/oj (V, known); EDPB Opinion 11/2024 (biometrics at airports) https://www.edpb.europa.eu/system/files/2024-05/edpb_opinion_202411_facialrecognitionairports_en.pdf (V) | Biometric data is special category when processed "for the purpose of uniquely identifying". EDPB: storage on the person's own device under sole control is the least intrusive model, but it does not say Art. 9 stops applying. A Digital Omnibus proposal adds an Art. 9 exception for biometric verification under sole control (V, proposal only). | **Applies** (we process device data) | **We never receive biometric data.** The OS matches Face ID / fingerprint and only unlocks our key; we get a signature. So **Neovatus does not process biometric data** and Art. 9 is not triggered for us. This is my reading (V), confirmed by the code: no template, image or score leaves the OS API. The privacy notice says so. |
| N16 | GDPR Art. 4(1), 5(1)(c), 25, 32; ePrivacy Dir. 2002/58 Art. 5(3) — https://eur-lex.europa.eu/eli/dir/2002/58/oj (V); NO ekomloven § 3-15 (V) | Device public key, push token, model, OS, IP and approximate place are personal data. Storing on or reading from the terminal needs consent **unless strictly necessary** for a service the user asked for. | Applies | Only what the authenticator needs. No advertising id, IMEI or contacts. Push token encrypted. IP and place kept 90 days in approval rows (L7). The strictly-necessary exemption covers the key and token (V). |
| N17 | Apple App Review Guidelines — https://developer.apple.com/app-store/review/guidelines/ (V, not read in full) | 2.1 a working demo account for review; 4.2 minimum functionality; 4.3 spam; 5.1.1(v) account deletion if the app creates accounts; 4.8 login services. | Applies to each app we publish | A separate NeoID app does not create accounts (pairing only), so 5.1.1(v) is met by linking to the account page (V). The review needs a demo pairing path (a review account with its own paired test device). Authenticator apps exist on the store (Microsoft, Okta), so 4.2/4.3 risk is low if the app is complete. |
| N18 | Google Play policies — Data safety form; `POST_NOTIFICATIONS` runtime permission (Android 13+) (V); Google Play developer verification (V) | Declare the key, token and IP use; ask for notification permission in context. | Applies | Store forms (ADR-025 P-18) |
| N19 | Norway: BankID (bankid.no) app approval (V); Sweden: BankID "secure start", animated QR mandatory since 1 May 2024, refreshed every second — https://www.bankid.com/en/tekniska-uppdateringar/secure-start-will-be-mandatory-from-1-may-2024 (V); Denmark: MitID app approval (V) | National eIDs with app approval; Sweden moved to animated QR against remote fraud. | Concept now; NeoID-3 relying party later (cost per transaction, J-S3) | Short-lived rotating pairing QR; "start where you see the screen" |
| N20 | Pakistan: NADRA PakID app (facial verification, user-controlled "block biometric access") — https://www.biometricupdate.com/202609/nadra-adds-family-digital-ids-qr-verification-to-pakid-as-iris-use-expands (V); no public NADRA API found (V); PECA 2016 (sec-1 S20); no data-protection law yet (V) | No authentication duty on us. NADRA verification goes through licensed channels. | Not on NeoID-1 | NeoID-3 uses a licensed NADRA channel (cost question then). Same controls for PK as for the EU (HR-2 L7 pattern). Non-GMS phones: finding 9. |

**Summary of duties.** GDPR (N15, N16) binds us directly: minimal device data, and no biometric processing on our side. App
store rules bind each app we publish. NIST, CIBA, WebAuthn/CTAP, MASVS, App Attest, Key attestation and PSD2 are what we build to,
by choice. eIDAS 2.0 matters for NeoID-3, as a relying party.

## 4. Industry concepts (not copies)

| Product | Concept | Source | Take |
|---|---|---|---|
| Microsoft Authenticator | Number matching, enforced for all users since 2023: the user **enters** the number shown on the sign-in page. Same-device sign-in may use Approve/Deny. App name and IP-based location shown. No Apple Watch approvals (its security features do not fit). | https://learn.microsoft.com/en-us/entra/identity/authentication/how-to-mfa-number-match (R); https://learn.microsoft.com/en-us/entra/identity/authentication/how-to-mfa-additional-context (V) | Typed number, context on the phone, same-device exception (L5), no wearable approvals |
| GitHub Mobile | Approve a sign-in from the app; may ask for a two-digit number from the browser; reject stops the sign-in. | https://docs.github.com/en/authentication/securing-your-account-with-two-factor-authentication-2fa/accessing-github-using-two-factor-authentication (V) | The same pattern inside a product app (our NeoERP app) |
| Okta Verify | Number challenge (pick the matching number); "No, it's not me" blocks the attempt; Okta itself says number matching is weaker than passkeys or FastPass. | https://help.okta.com/oie/en-us/content/topics/identity-engine/authenticators/ov-push-settings.htm (V) | Deny + report; **not** pick-from-a-list (N1) |
| Duo Verified Push | Code typed into Duo Mobile, length configurable 3–6 digits. | https://it.cornell.edu/twostep/verified-push (V, university page) | Our number length is configurable (L4) |
| Banks' approval apps (BankID NO/SE, MitID, PK bank apps) | Device-bound app, approval with PIN or biometrics, the transaction shown and signed on the phone, animated QR to start from another screen. | N19 (V) | T3 on the phone; rotating pairing QR |

None is copied: the pattern (device-bound key, typed number, wake-up push + pull, the transaction shown on the device, deny and
report) is expressed in our own API, words and screens.

## 5. Phases, order, size, migrations, test data, reviews

### 5.1 Phases

| Phase | Content | Depends on | Size |
|---|---|---|---|
| **NeoID-1a** (BackEnd) | Spike (1–2 d): Keycloak 25 → 26.x upgrade with the SEC-1 realm, a hello-world authenticator in a custom image, App Attest + Key attestation verification libraries. Then `neoid-service` (pairing, devices, approvals, T3 confirmations, rate limits, audit), `shared/push`, `keycloak/neoid-spi`, the step-up proof satisfier in `shared/step-up` + internal challenge read in user and org (the SEC-1a adopters), the contract addendum, admin reset revoking devices, dev tooling (fake push sink, software "phone" for tests). | SEC-1a merged | **L**: spike + ~7 builder days |
| **NeoID-1b** (App) | `:feature:neoid` (pairing by QR and "this phone", approval with typed number, T3 screen from summary codes, TOTP, devices page); iOS (Secure Enclave, App Attest, APNs, LocalAuthentication) and Android (Keystore/StrongBox, Key attestation, Play Integrity, FCM, BiometricPrompt); the desktop QR/number/waiting states; the step-up sheet's "Confirm on your phone"; en/nb/sv/da. | SEC-1b merged, NeoID-1a contract | **L**: ~7–8 builder days + real-device test |
| **NeoID-1c** (App, only on J-N1 (a)) | The thin NeoID app target (bundle and app id, icon, store listing, privacy forms, review demo path). | NeoID-1b | **S–M** |
| **NeoID-2** SSO | Neutral realm and issuer `https://id.neovatus.com`; neutral identity claim and table (`neoerp_identity_id` → a NeoID id, with aliases during migration); one account page (factors, devices, sessions); OIDC back-channel logout across products; a second product client; optional CIBA endpoint and passkey provider. | A second Neovatus product, or Jabran's call | **L** (migration of live sessions and identities) |
| **NeoID-3** Verified identity | Its own service scope and purpose (D-113 backlog row): verification status (verified, assurance level, provider, date), brokers for BankID/MitID/Freja/EUDI wallet, a licensed NADRA channel; never through Enter company. | Product decision + cost per check | **L**, later |

Order (D-97 gated): SEC-1a → SEC-1b → **NeoID-1a** → App plan refresh → **NeoID-1b** → real-device + simulator acceptance →
(NeoID-1c). The Accounts adoption of SEC-1 does not wait on NeoID; it gains "Confirm on your phone" for free through the kit.

### 5.2 Migrations (next free per service; builders confirm at build time)

| Service | Number | Use |
|---|---|---|
| neoid-service | **V1** | all tables in §2.10 (new database `neoerp_neoid` in `infra/postgres/initdb`, renamed with NeoID-2 only if needed) |
| auth-service | none expected (machine clients are code in `MachineClientCatalog`); **V14** is next free (V13 on main and on `sec/1a-step-up`) if the spike needs a table | — |
| user-service | none: admin reset calls `neoid-service` | V60 stays as reserved by HR/SEC-1 |
| org / user (SEC-1a adopters) | none: the challenge table comes from SEC-1a; the proof needs no column | — |
| Keycloak | realm yaml (flow, required action, credential type), no SQL | — |

### 5.3 Test data and tests

- **Demo people:** one P2 accountant with a paired software "phone" (local only, `UNATTESTED`), one P3 Owner with two devices, one
  P0 ESS employee with TOTP only, one P4 platform user (passkey only, never offered push). Pairing secrets and TOTP seeds are
  generated locally and never printed (secret-files rule).
- **A JVM "phone"** (like the virtual WebAuthn authenticator in SEC-1) drives the full flow in the auth-service/Keycloak
  integration tests: pair → push captured by the fake sink → pull → typed number → approve → `acr=loa/2` + `amr` in the token.
- **Tests that fail on the old code first:** a wrong number refused; a fourth request within 10 minutes refused; REPORTED pauses
  push; a reused or expired request refused; a T3 proof refused on a changed amount, on a changed payee, for another person, after
  use, with the wrong `aud`, and for a P4 person; an `UNATTESTED` device refused outside the local profile; a removed device's
  signature refused; refresh keeps `acr`/`auth_time` (SEC-1).
- **Simulator / emulator:** UI flows with the software key and `xcrun simctl push` style payloads (V). **Real devices** (one iPhone
  with Face ID, one Android with StrongBox, one Android TEE-only, one non-GMS phone for the TOTP path) before go-live: a row in
  `hosting-and-go-live-requirements.md`.

### 5.4 Reviews

- **Two security seats** (D-115 pattern, money/security guardrails): Opus high on NeoID-1a (neoid-service, SPI, kit proof, push
  secrets) **and** a second independent seat given the diff + brief only (`/security-review`). Its checklist covers the proof
  verification, the attestation verification, the rate limits, the payload contents and the recovery paths.
- NeoID-1b gets **two seats too**: key storage and attestation on the device are security code. Opus high + a MASVS L2 checklist
  seat. Plus a simulator flow on three platforms and the real-device run.
- NeoID-1c: one review + the store-form check.

## 6. Open decisions

### Lead can settle (sources named)

| # | Decision | Recommendation | Sources |
|---|---|---|---|
| L1 | Architecture | Option D: thin Keycloak SPI + `neoid-service`; Keycloak 26.x first | Findings 3, 7; N5 |
| L2 | Push = which LoA | LoA2 only; P4 never offered push | N1 §2.3.1, §3.2.5 |
| L3 | API shape | CIBA-style names (`auth_req_id`-like ≥128-bit ids, binding number, poll); real CIBA in NeoID-2 if needed | N4 |
| L4 | Number matching | **Typed** number, never a pick-list. **2 digits** by default, configurable 2–6. Record the deviation from rev 4's "six digits", with the reason (the proof is a hardware-key signature with an activation factor; the number is binding and anti-fatigue). Security seat 2 checks this. | N1 §3.1.3 note and §3.1.3.2; Microsoft (R), GitHub (V), Duo (V) |
| L5 | Same-device Approve/Deny without the number | Off in NeoID-1; consider it after real use | Microsoft same-device (R) |
| L6 | Limits | 3 open per 10 min, 10 per hour, 30-min pause on REPORTED, 5 wrong numbers → device suspended, 2-min request expiry, 5 devices per person, 180-day inactivity suspension | N1 §3.1.3.2, §3.2.2 |
| L7 | Device data and retention | Key, platform, model name, OS version, push token (encrypted), attestation result; IP + place on approvals kept 90 days; no advertising id, IMEI or contacts | N16 |
| L8 | T3 on the device | Step-up proof JWS (60 s, aud-bound, single use through the existing challenge), LoA2; contract addendum to SEC-1a §4 | Finding 4; N13; sec-1 S7 |
| L9 | Push transport | `shared/push` (direct APNs token auth + FCM HTTP v1); wake-up only + signed pull; ADR-025 push-service reuses it later | ADR-025 Q3/Q4; N12 |
| L10 | Attestation policy | Required in production at pairing; App Attest assertion per approval on iOS; Play Integrity at pairing and at most once per 24 h per device; `UNATTESTED` only in local | N10, N11 |
| L11 | App home | `:feature:neoid` in the App repo; NeoID app = a second thin target in the same repo | ADR-028; finding 6 |
| L12 | Biometrics and GDPR | We never receive biometric data; the privacy notice says so; no Art. 9 basis needed on our side | N15 |

### Jabran only (cost, product, brand)

| # | Question | Options | Recommendation and why |
|---|---|---|---|
| **J-N1** | **Separate NeoID app now, or the authenticator inside the NeoERP app first?** | (a) both now; (b) NeoERP app first, NeoID app when a second product or NeoID-2 comes; (c) NeoID app only | **(b).** One store listing, review and privacy form instead of two; the shared module makes (a) a small later step (NeoID-1c, S–M). GitHub Mobile shows that a product app as authenticator works (V). Choose (a) if customers ask for a lean app for staff who do not use NeoERP on the phone. |
| **J-N2** | **Brand name** of the identity product and the app (NeoID, or the Itqan direction, not final) | decide now / decide at NeoID-1c | **Decide at NeoID-1c.** NeoID-1 uses only neutral technical names (`id.neovatus.com`, `neoid` internally), and nothing customer-facing says "NeoID" inside the NeoERP app ("Phone sign-in"). This keeps the rename free. |
| **J-N3** | **Developer accounts**: Apple Developer Program (organisation; USD 99 per year, needs a D-U-N-S number, V) and Google Play Console (USD 25 once, V), owned by Neovatus (ADR-025 P-30). Already in place? | have / create | **Neovatus-owned organisation accounts**, held by two named people; keys (.p8, FCM service account) in the secret store. Needed for NeoID-1b real-device push at all. |
| **J-N4** | **Push provider cost** | direct APNs + FCM (free, V) / an aggregator (OneSignal etc., paid, sees recipients) | **Direct** (ADR-025 Q3 already chose it; an aggregator is one more processor that sees who signs in). No per-push cost. |
| **J-N5** | **Location on the approval screen** (city and country from the IP) | none / country only / city + country | **City + country**, from a GeoIP database (MaxMind GeoLite2 is free with an account and attribution, V; paid for better accuracy). Microsoft shows this (V) and it helps people spot a stranger's sign-in. |
| **J-N6** | **Phones without Google services** (common in Pakistan) | TOTP only / also build Huawei HMS push | **TOTP only now** (it works fully offline); HMS push as a backlog row with a PK-sales trigger. |
| **J-N7** | **Default factor offered at enrolment** | TOTP first / phone approval first where the app is installed | **Phone approval first, TOTP always offered.** Fewer typed codes means less fatigue. Passkeys stay the strongest choice and the only one for P4. |
| **J-N8** | **Support recovery proof** (J-S4 said "documented process with identity proof"): what proof until NeoID-3? | video call + photo ID; + a second company admin's confirmation; paid eID check per case | **Video call + photo ID + confirmation by another admin of the company where one exists**, logged as a platform T3 action. A paid eID check (BankID/MitID) can replace it when NeoID-3 exists. |

**Brief:** clear. All sources named in the task were read. Gaps are marked (V). Rev 4 §3.2.3 (biometrics) and the full Apple and
Google store texts were not read today.

## Decisions (2026-12-02)
- **Jabran: J-N1–J-N8 all as recommended** ("NeoID questions approved all recommendations"): authenticator in the NeoERP app first, separate NeoID app later (NeoID-1c); brand name decided at NeoID-1c; Neovatus-owned Apple developer (USD 99/yr) and Google Play (USD 25 once) accounts; direct APNs + FCM, wake-up only, no paid provider; sign-in city + country on the phone from a free geo database; HMS push only with a Pakistan-sales trigger (TOTP until then); phone approval offered first; support recovery by video call + photo ID + another admin's confirmation.
- **Lead: L1–L12 as recommended**, incl. L4 two-digit typed number matching as a recorded deviation from NIST 800-63B rev 4's six-digit wording (proof = device-key signature unlocked by biometrics/PIN). Order: after SEC-1a/1b merge → NeoID-1a (BE) → NeoID-1b (App) → NeoID-1c optional → NeoID-2 SSO → NeoID-3 KYC.
