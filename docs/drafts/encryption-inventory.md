# Encryption inventory and gap list (draft)

Security research, 2026-12-03. Read-only look at `NeoERP-BackEnd`, `NeoERP-App` and the workspace docs.
No secret files were opened. Paths are relative to the repo named at the start of each line
(BE = `NeoERP-BackEnd`, App = `NeoERP-App`, WS = this workspace).

**Short answer.** We already have solid **application-level encryption** for the riskiest fields (bank routes in
Accounts and HR, HR national id / date of birth / legal sex / social-security refs, all uploaded files). What is
missing is the **platform layer** around it: TLS inside the platform, encrypted disks and backups as a written
requirement, a real KMS, a persisted JWT signing key, and a few plaintext columns that hold high-risk data.

---

## 1. In transit

| Hop | What is there | Evidence | Verdict |
|---|---|---|---|
| App → gateway / auth (production) | Production and staging profiles use `https://api.neoerp.io`, `https://auth.neoerp.io`; production network logging `Disabled` | App `core/network/src/commonMain/kotlin/com/neovatus/neoerp/app/core/network/NeoErpEnvironment.kt:73-74, 92-100` | OK in the client. Where TLS ends (load balancer, gateway) is not written down anywhere |
| App → local dev | Plain `http://<host>:8080/8083` | App `core/network/src/{ios,android,jvm}Main/.../NeoRedirectUri.*.kt:4-8` | Dev only, fine |
| Android cleartext | `usesCleartextTraffic="true"` in the one manifest, but `networkSecurityConfig` limits cleartext to `10.0.2.2`, `localhost`, `127.0.0.1` | App `composeApp/src/androidMain/AndroidManifest.xml:9,13`; `composeApp/src/androidMain/res/xml/network_security_config.xml` | OK in effect (the config wins on current Android), but the release manifest should not say `true` |
| iOS ATS | `NSAllowsLocalNetworking` + a `localhost` exception only | App `iosApp/iosApp/Info.plist:7-15` | OK |
| Edge TLS, HSTS | No `server.ssl`, no HSTS header anywhere in the services; gateway trusts `X-Forwarded-*` only from `GATEWAY_TRUSTED_PROXIES` | BE `services/api-gateway/src/main/resources/application.properties:123`; grep for `hsts`/`server.ssl` finds nothing | **Gap**: TLS termination, HSTS and TLS versions are not a go-live row |
| Gateway → services | Every route defaults to `http://localhost:<port>` (env override) | BE `services/api-gateway/src/main/resources/application.properties:6-95` | **Gap**: no rule that internal hops use TLS or a private network |
| Service → service (machine clients, audit, platform) | `http://` defaults for `*_SERVICE_URL`; machine tokens (5 min) protect authorization, not the wire | BE `services/accounts-service/src/main/resources/application.properties:2-5,61`; `services/hr-service/.../application.properties:4-9`; tokens: `docs/modules/auth-sessions/tokens-and-sessions.md:20-24` | **Gap** (same as above). Bearer tokens and HR data travel in clear on the internal network |
| Services → Postgres | JDBC URLs have no `sslmode`; no `ssl` setting in any service | BE `services/*/src/main/resources/application-local.properties` (`spring.datasource.url=jdbc:postgresql://localhost:5432/...`); `docs/operations/deployment-settings.md` has no sslmode | **Gap**: hosted DB connections must be `sslmode=verify-full` |
| realtime-service LISTEN connection | Direct, non-pooled DB connection | BE hosting row P-29 | Same sslmode gap |
| Keycloak | Dev: `KC_HTTP_ENABLED: "true"`, `KC_HOSTNAME: http://...:8082`. Realm `sslRequired` from env: staging `external`, prod `all`. Keycloak's own DB URL has no sslmode | BE `infra/compose.yml:65,70-75`; `infra/keycloak/realm/neoerp-realm.yaml:36`; `infra/keycloak/realm/env/prod.env.example:2`, `staging.env.example:2` | Realm setting good. No production Keycloak deployment config exists yet |
| Keycloak / auth SMTP | Prod example `KC_SMTP_STARTTLS=true` | BE `infra/keycloak/realm/env/prod.env.example:10-11`; realm `:345-357` | OK |
| Outside systems (FBR, banks, e-invoice, email) | ADR-016 amendment: PKIX + hostname check, never trust-all, pinning optional, no wire logging | BE `docs/adr/ADR-016-security-model-and-scopes.md:142-150` | Good rule; applies only to outside calls |
| S3 / object store | Endpoint taken from config as is (any URI); local SeaweedFS is `http://127.0.0.1:9000` | BE `services/accounts-service/.../configuration/files/AccountsFileStoreConfig.kt:75,329`; `infra/compose.yml:211,240` | **Gap (small)**: refuse a non-`https` endpoint outside local/test. Content is app-encrypted anyway |
| Redis | Not used | `infra/compose.yml` has no Redis | n/a (P-32a may add a shared counter later) |
| Realtime | Server-sent events on `/api/stream` through the gateway (not WebSocket); payloads are ids only for pay, health, national id | BE hosting row P-28; WS `docs/drafts/ADR-025-realtime-notifications.md:9,108` | Rides the edge TLS; no extra work |

## 2. At rest

### 2a. Disks, volumes, backups

| Item | What is there | Evidence | Verdict |
|---|---|---|---|
| Database disk encryption | Not stated anywhere | grep of hosting doc for "encrypt" finds only file-store and bank rows | **Gap** |
| Backups | "Database point-in-time + bucket versions to the same time; keys backed up apart from data" | BE `docs/operations/hosting-and-go-live-requirements.md:31` (P-7); `docs/adr/ADR-020-file-store.md:160-167` | Good, but **does not require the backups themselves to be encrypted** |
| Bucket encryption | App-side envelope encryption; bucket SSE "as an extra layer, never relied on" | BE `docs/adr/ADR-020-file-store.md:82-89` | Good design; SSE not yet a row |
| Region / key separation | One EU/EEA region for Nordic; PK separate with its own keys | BE hosting rows H-1, H-5, H-6 (`:11,15,16`) | Decided, provider not picked |

### 2b. Column-level encryption (built)

Shared library `:shared:field-cipher`: AES-256-GCM (Tink), random nonce, key id in the blob, associated data binds
company, table, column, row (and owner), so a blob copied elsewhere does not open. Masks (`last4`) stored beside the
blob. HMAC-SHA256 fingerprint as a **blind index** for uniqueness (company-scoped, per kind).
Evidence: BE `docs/modules/shared/field-cipher.md` (API, Format, Rotation sections).

| Data | Where | Evidence |
|---|---|---|
| Supplier / customer bank routes + change requests | `accounts.suppliers/customers/supplier_bank_change_requests.bank_ct`, fingerprint `bank_fp`; **plaintext columns already dropped** by V72 (refuses to run while any plaintext row remains) | BE `services/accounts-service/src/main/resources/db/migration/V35__bank_details_sealed.sql`, `V54__m5_customer_bank_requests.sql:6`, `V72__sec1_drop_plaintext_bank_columns.sql:1-31,181-208` |
| HR national id, date of birth, legal sex | `hr.employee_sensitive.*_cipher`; national-id fingerprint `national_id_index` used for per-company uniqueness (`hr.national_id_claims`) | BE `services/hr-service/src/main/resources/db/migration/V14__hrv2_personal_sensitive.sql:91-114,130-140` |
| HR employee bank account, PK social-security refs | `hr.employee_pay_details.bank_account_cipher`, `social_security_refs_cipher` | same file `:171-183` |
| HR self-service pending values, notice recipient | `new_value_cipher`, `recipient_cipher` | BE `V17__hr_self_service_links.sql:23,163` |
| Files (attachments, exports, staging, HR documents) | Per-file DEK, AES-256-GCM streaming (Tink `AesGcmHkdfStreaming`, 1 MB segments); DEK wrapped by a per-service KEK ring with key id; associated data binds service + company + file id | BE `shared/file-store/src/main/kotlin/com/neovatus/files/crypto/EnvelopeCrypto.kt:43-87,105`; ADR-020 D5 |
| Reveal | Plain values only through an audited reveal; Enter company (platform staff) gets 403 on every sensitive endpoint | BE `docs/api/hrms-v2-h1.md:49,51,62,138` (H1-14, D-113) |
| Machine-client secrets | BCrypt in auth-service | BE `services/auth-service/.../security/CommonSecurityBeans.kt:12`; production validator refuses dev defaults `AuthProductionSecretValidator.kt:166-169` |
| Rotated refresh tokens | Stored as SHA-256 hash only | BE `services/auth-service/src/main/resources/db/migration/V11__rotated_refresh_tokens.sql:1-10` |

### 2c. Plaintext data that is high risk (not built / gaps)

| Data | Where | Evidence | Risk |
|---|---|---|---|
| **CNIC of individual customers and suppliers** (PK national id) | `accounts.customers.cnic`, `accounts.suppliers.cnic` plain `VARCHAR(15)`; also in AP payee snapshots (JSONB) | BE `V26__b_receivables.sql:51`; `V31__c_payables.sql:49,291-293` | National id of a person, plaintext. HR seals the same kind of value |
| **Trade-union membership** (GDPR Art. 9) | `hr.employee_pay_details.union_code`, `union_name` plain | BE `V14__hrv2_personal_sensitive.sql:180-181` | Special-category data. The H1 contract still lists union, pension and tax residence as "encrypted at rest" (`docs/api/hrms-v2-h1.md:106`); BE-2a narrowed the sealed set (V14 comment `:91`). Contract and schema disagree |
| Pension provider, tax residence | same table `:177-179` | as above | Lower risk; contract drift as above |
| Live access and refresh tokens (7-day refresh) | `oauth2_authorization` via Spring `JdbcOAuth2AuthorizationService` (stores token values as given) | BE `services/auth-service/.../security/AuthorizationServerJdbcConfig.kt:35`; `docs/modules/auth-sessions/tokens-and-sessions.md:27` | Anyone who reads the auth DB or a backup can take over live sessions. **Needs a check of the actual column contents on a local DB** (I did not query it) |
| Health-related absences | HR leave and attendance tables, plain; screens label them "Away" unless permitted | BE `docs/api/hrms-v2-h3.md:80` | Art. 9 health data; protected by permission + RLS only. Acceptable if disk encryption is required (see gaps) |
| Salary / pay amounts | Not modelled yet (payroll v2 is foundation only) | BE `services/payroll-service/src/main/resources/db/migration/V7__payrollv2_foundation.sql` | Decision needed before payroll builds tables (see §8) |
| Audit payloads | `audit_events.payload_text` plain text, kept long | BE `services/audit-service/src/main/resources/db/migration/V1__audit_events.sql:11` | HR writes masks for sensitive fields (`docs/api/hrms-v2-h1.md:63`); personal fields (address, phone) go in as before/after. Accounts budget events carry no amounts (`docs/security/audit-catalogue.md:167`). No cross-producer test that bans raw sensitive values |
| Third-party credentials (FBR token, bank API keys) | Designed: app-encrypted per record, write-only (ADR-016 amendment) | BE `docs/adr/ADR-016-security-model-and-scopes.md:134-141` | **Not built yet** (no table found). Must exist before FBR / e-invoice goes live |
| Keycloak TOTP seeds, WebAuthn data | In Keycloak's own database | BE `infra/compose.yml:64-65` | As far as I know Keycloak stores OTP secrets unencrypted in its DB (not verified here). Protected by disk encryption only |
| XLSX export temp files | POI spools plaintext rows to gzip temp files in `java.io.tmpdir` | BE hosting row P-33(d) (`:57`) | Known, tracked |
| Service logs | Local plain files `NeoERP-BackEnd/logs/*.log`; no logback config; no hosted log policy | BE `logs/` listing | Rules exist per contract ("never in logs"), no central policy |

## 3. Keys

| Topic | State | Evidence |
|---|---|---|
| Where keys live | Env vars / mounted secrets per service: `NEOERP_ACCOUNTS_BANK_CRYPTO_*`, `HR_FIELD_*`, `NEOERP_FILES_KEK_*`, cursor keys. Secret store is a go-live row, still **Open** | BE `docs/operations/deployment-settings.md:7,15-17,63-64,89-90`; hosting P-4 (`:28`), P-31 (`:55`), P-33 (`:57`) |
| KMS | Not chosen. ADR-020 has a `KeyWrapper` port ready for a KMS; field cipher has no KMS port (keys loaded raw into the JVM) | BE hosting P-2 (`:26`, Open with C4); `docs/adr/ADR-020-file-store.md:86-88,214` |
| KEK/DEK model | Files: per-file DEK + per-service KEK (envelope). Fields: direct AES keys from a ring (no per-record DEK) | ADR-020 D5; field-cipher.md |
| Scope of keys | One key ring **per service per environment/region**, never shared between services. **Global across companies**; company id is bound in associated data, not in the key | `docs/operations/field-cipher-keys.md:5-6`; ADR-020 Q2 (`:215`: per-company KEKs "not now") |
| Start-up key checks | Accounts `bank_key_checks`, HR `hr.field_key_checks`: refuse to start when a known key id has different material; ephemeral keys locally refuse writes | `docs/operations/bank-key-rotation.md:3-14`; `field-cipher-keys.md:53-60` |
| Rotation, AEAD | Accounts: ring + `BankDetailsReencryption` job, runbook done. HR: ring ready, **reseal job not built** (P-32b). Files: `EnvelopeDekRewrapper` exists in the library, **no scheduled job wired** in accounts or hr (grep finds none) | `bank-key-rotation.md:16-40`; hosting P-32 (`:56`); `EnvelopeCrypto.kt:79-87` |
| Rotation, fingerprint (blind index) keys | Not supported (accounts C22-FP-ROTATION; HR "never rotated") | `bank-key-rotation.md:64-74`; `field-cipher-keys.md:14-15`; hosting ACC-R14 (`:93`) |
| JWT signing key | **Generated in memory at every start** (RSA 2048, random kid). Not in a secret store; restart invalidates access tokens; two instances sign with different keys; no rotation overlap | BE `services/auth-service/.../security/JwkConfig.kt:20-35`; `docs/modules/auth-sessions/tokens-and-sessions.md:192-196`; WS `docs/backlog.md:102` (backlog, **no go-live row**) |
| Key backup / restore | Rule: keys backed up apart from data, old key versions kept as long as backups need them. No drill that restores DB + buckets + every key ring together | hosting P-7, P-31; ADR-020 `:167`; ACC-R13 (`:92`) covers bank columns only |
| Who can decrypt | The running service process (holds keys). A DB admin without the secret store sees ciphertext for sealed columns, but **plaintext** for everything in §2c. Platform staff via Enter company: refused on HR sensitive endpoints | `bank-key-rotation.md:56-58` ("Keep DB and secret-store access separate"); `docs/api/hrms-v2-h1.md:62` |
| Dev keys in the repo | Committed for the local stack; hosted stacks must generate their own; deploy check against the dev key fingerprint | hosting ERP-Q5 (`:148`) |

## 4. App / device

| Topic | State | Evidence |
|---|---|---|
| iOS tokens | Keychain, `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly` (not in backups, not migrated to a new device) | App `core/network/src/iosMain/kotlin/com/neovatus/neoerp/app/core/network/NeoErpTokenStore.ios.kt:47,143-144` |
| Android tokens | AES-256-GCM key in Android Keystore (hardware-backed where available), only ciphertext in SharedPreferences | App `core/network/src/androidMain/.../NeoErpTokenStore.android.kt:38-52` |
| Desktop tokens | AES-256-GCM file, owner-only permissions, **but the key file sits next to the token file** (the code comment says OS keychain is the real fix) | App `core/network/src/jvmMain/.../NeoErpTokenStore.jvm.kt:24-46` |
| Android backup | `android:allowBackup="true"`; tokens are safe (Keystore key not restorable), other prefs go into backups | App `composeApp/src/androidMain/AndroidManifest.xml:6` |
| Cached data | No offline database or HTTP cache. Plain key-value store (UserDefaults / SharedPreferences / java.util.prefs) for recents, report filters, preferences | App `core/common/src/commonMain/kotlin/com/neovatus/neoerp/app/core/storage/NeoKeyValueStore.kt:14`; users `composeApp/.../NeoSmartContentArea.kt:147`, `NeoAppDi.kt:587` |
| Downloads | Exports and files saved to the device as the user chooses; iOS picker copies into Caches | App `core/common/src/iosMain/.../NeoFilePicker.ios.kt:40` | 
| Planned payroll cache | Payslip summaries "cached ... in the app's encrypted" store (planned) | BE `docs/api/payroll-v2-p3.md:613` |
| Screenshots / app switcher | **No protection** (no `FLAG_SECURE`, no iOS snapshot cover) on reveal, bank or payslip screens | grep finds none |
| App logs | Network logging `Disabled` in production, `Metadata` elsewhere | `NeoErpEnvironment.kt:51,63,81,100` |
| iOS dev session file | Debug binaries only | App `composeApp/src/iosMain/kotlin/com/neovatus/neoerp/app/MainViewController.kt:18` |

## 5. Passwords and credentials

| Topic | State | Evidence |
|---|---|---|
| User passwords | Keycloak only (auth-service removed local credentials, V10). Hashing algorithm not set in the policy, so Keycloak's default applies (my understanding: Argon2 for non-FIPS since Keycloak 24; **verify on the hosted instance**) | BE `services/auth-service/src/main/resources/db/migration/V10__remove_local_credentials.sql`; `infra/keycloak/realm/neoerp-realm.yaml:317` |
| Password policy | Length 12, upper, digit, special, not username, history 3 (staging/prod examples) | `infra/keycloak/realm/env/prod.env.example:5` |
| Brute force | On; waits up to 15 min | realm `:56-63` |
| TOTP | 6 digits, 30 s, HmacSHA1 (the RFC 6238 default; authenticator apps expect it), no reuse | realm `:66-73` |
| Passkeys / recovery codes | Enabled; passkey user verification required; 12 single-use recovery codes | realm `:75-78,303-304`; `infra/compose.yml:82` |
| Machine clients | BCrypt-hashed secrets; dev defaults refused in production | §2b above; hosting P-25 |
| Keycloak version | 26.8.2 | `infra/compose.yml:49` |

## 6. Requirements (law and standards)

Cited only at the level I am sure of. "Check" = confirm with counsel or the source text.

- **GDPR Art. 32** asks for security "appropriate to the risk" and names pseudonymisation and encryption as examples,
  plus the ability to restore availability and regular testing. It does not mandate a specific cipher.
- **GDPR Art. 34(3)(a)**: no need to notify affected people of a breach if the data was made unintelligible (for example
  encrypted) to anyone not authorised. This is the main practical payoff of field encryption + separate keys.
- **GDPR Art. 9** special categories include **health** and **trade-union membership**. Union codes and health-related
  absences fall here. Pay and national ids are not Art. 9 but are treated as high risk in practice.
- **GDPR Art. 87** lets member states set conditions for national identification numbers.
  Norway: personopplysningsloven § 12 limits use of fødselsnummer to cases with a need for secure identification
  (check exact wording). Sweden has a similar rule for personnummer in the GDPR supplementary act (check section).
- **Datatilsynet (NO)**: publishes guidance on information security and internal control; I am not sure of a specific
  encryption mandate. Treat as "risk-based, encryption expected for sensitive data on portable media and in transit".
  **Check.**
- **Bokføringsloven / bokføringsforskriften (NO)**: retention 5 years, storage in Norway or EEA/UK/CH with notice
  (already in BE hosting rows H-3, ACC-R6). Encryption is not forbidden, but records must stay **readable and printable
  for the full retention period**, so keys must outlive the records (ties to key backup gaps below).
- **Other Nordic** bookkeeping retention and residency: already in BE hosting doc ACC-R6 table (`:115-126`).
- **Pakistan**: PECA 2016 (Prevention of Electronic Crimes Act) covers offences such as unauthorised access and data
  interference; it is not a data-protection law with encryption duties as far as I know. A Personal Data Protection
  Bill has been drafted (several versions); **I am not sure it has been enacted. Check.** State Bank of Pakistan rules
  bind banks and payment providers; they would reach us only through a bank's outsourcing contract. **Check** if a PK
  bank or PSP becomes a customer or integration partner.
- **PCI DSS: out of scope today.** No card numbers, CVV or cardholder data are stored or processed (no such columns).
  It becomes in scope only if we ever accept or store card payments ourselves; use a provider's hosted fields instead.
- **ISAE 3402 / SOC 1** (hosting P-19) and the pen test (ERP-Q2) will ask for evidence of encryption in transit and at
  rest, key management and restore tests. The gaps below are what an auditor will find first.

## 7. Gap list

Size: S = up to 2 days, M = up to a week, L = 1–3 weeks. "New row" = proposed for
`NeoERP-BackEnd/docs/operations/hosting-and-go-live-requirements.md` (not edited).

### HIGH

| # | Gap | Recommendation (industry standard) | Repo | Size | Gate / row |
|---|---|---|---|---|---|
| E1 | **No TLS rule inside the platform.** Gateway → services, service → service, services → Postgres (no `sslmode`), Keycloak → its DB, all plain by default. Bearer tokens and HR data cross the internal network in clear | TLS everywhere: edge TLS 1.2+ (1.3 preferred) with HSTS at the load balancer; internal hops on a private network **and** TLS (managed platform mTLS or per-service certificates); Postgres `sslmode=verify-full` with the provider CA; Keycloak HTTPS only (`KC_HTTP_ENABLED=false`, https hostname). Add a start-up check that refuses `http://` / missing sslmode outside `local`/`test` | BE (config + checks), infra | M | **New row P-35** "TLS on every hop", gate: first hosted environment |
| E2 | **Encrypted disks and backups are not a written requirement.** P-7 covers backup timing and key separation only | Use the provider's managed Postgres and buckets with storage encryption on (provider KMS keys), encrypted snapshots/PITR, encrypted log storage, bucket SSE-KMS as the extra layer ADR-020 already wants. Extend P-7 wording or add a row | BE docs (row), hosting | S | **New row P-36** "encryption at rest for DB volumes, backups, buckets, logs", gate: first deployment |
| E3 | **No KMS; keys are raw env values** in the same process and secret store as DB credentials | Pick the provider KMS with C4 (P-2). Files: implement `KeyWrapper` with the KMS (DEKs wrapped by KMS, as ADR-020 plans). Fields: load the field rings from the secret manager with access logging, separate from DB admin access; optionally wrap the rings with KMS at start-up | BE | M–L | Existing **P-2, P-4, P-31, P-33** (no new row) |
| E4 | **JWT signing key generated at every start**, not stored, not rotatable; blocks multi-instance and makes every restart a sign-out of access tokens | Persist the RSA/EC key in the secret store (or KMS asymmetric signing); JWKS publishes current + previous key; rotation runbook with overlap | BE auth | M | **New row P-37**, gate: first hosted environment (today only in WS `docs/backlog.md:102`) |
| E5 | **High-risk personal data in plaintext:** PK CNIC on individual customers/suppliers (+ payee snapshots); HR trade-union code/name (Art. 9). Contract H1 line 106 still says union/pension/tax residence are encrypted | Seal CNIC with `:shared:field-cipher` + fingerprint (blind index) for uniqueness, mask in snapshots; seal union (or store only a code that is sealed) and fix the contract line to match. Same migration pattern as V35/V72 | BE accounts + hr | M | **New row ACC-R22 / H-row**: before the first PK customer with individual customers; before the first real HR data (with P-31) |

### MEDIUM

| # | Gap | Recommendation | Repo | Size | Gate / row |
|---|---|---|---|---|---|
| E6 | Live refresh/access tokens likely stored as-is in `oauth2_authorization` (Spring default) | Verify on a local DB. Then store only a hash of the refresh token (custom authorization service) or encrypt the token columns with a field key | BE auth | S–M | **New row P-38**, before the pen test (ERP-Q2) |
| E7 | Rotation incomplete: HR reseal job missing; file-store KEK re-wrap job not wired (library has `EnvelopeDekRewrapper`); blind-index keys cannot rotate | Build the HR job (P-32b) and one shared file re-wrap job; for fingerprint keys write a "key compromised" procedure (re-fingerprint migration) rather than routine rotation | BE | M | Existing P-32b, ACC-R14; **extend P-33** with the file re-wrap job |
| E8 | No restore drill that brings back DB + buckets + **all** key rings together, and proves old records still decrypt | One drill on the production-like stage: restore to a point in time, start every service with the backed-up key versions, open a sample of sealed rows and files. Keep evidence for P-19 | BE ops | S–M | **New row P-39**, first production customer (widens ACC-R13) |
| E9 | Third-party credential encryption (ADR-016 amendment) designed but not built | Build it with the field cipher (write-only API, last 4 shown) before any FBR / e-invoice / bank API key is accepted | BE accounts | M | **New row ACC-R23**, before FBR or e-invoice goes live |
| E10 | Desktop token key stored beside the token file | Use the OS store: macOS Keychain, Windows Credential Manager / DPAPI, libsecret on Linux | App | M | **New row P-40**, before desktop is given to customers |
| E11 | No screenshot / app-switcher protection on sensitive screens | Android `FLAG_SECURE` and iOS snapshot cover on reveal, bank, payslip, national-id screens | App | S | Add to P-18 (store readiness) or new App row |

### LOW

| # | Gap | Recommendation | Repo | Size | Gate / row |
|---|---|---|---|---|---|
| E12 | Android `allowBackup="true"` and `usesCleartextTraffic="true"` in the release manifest | `allowBackup="false"` (or data-extraction rules that exclude prefs); remove the cleartext attribute in release | App | S | P-18 |
| E13 | No hosted log policy: retention, encryption, ban on personal values | Central log store with encryption and 30–90 day retention; a test that fails on known sensitive field names in log lines | BE | S | **New row P-41**, first hosted environment |
| E14 | Audit payloads plaintext and long-lived; no cross-producer rule test | Contract test per producer: no sealed field value in `payload_text`; masks only (HR already does this) | BE | S | Before the pen test |
| E15 | S3 endpoint not forced to `https` outside local | Refuse non-https endpoint at start-up outside local/test; turn bucket SSE on | BE | S | Add to P-11 |
| E16 | Keycloak: password hash algorithm and OTP seed storage not checked on a hosted build | Check the hosted realm uses Argon2 (or PBKDF2-SHA512 with current iterations); accept that OTP seeds rely on DB disk encryption (E2) | BE infra | S | Part of P-35/P-36 checks |
| E17 | Local Postgres published on all interfaces (`5432:5432`) | Bind to `127.0.0.1` in compose | BE infra | S | Dev hygiene, no gate |

Already tracked, no new row needed: dev secrets in repo (ERP-Q5), XLSX temp spool (P-33d), reveal counters
per instance (P-32a, ACC-R16).

**Stale row:** ACC-R13 says plaintext bank columns are dropped "only after" a decrypt and restore test; V72 has
already dropped them (dev, Jabran D-205, 2026-11-16). The restore part of ACC-R13 is still open for hosted
environments; reword it to "restore proof on the production-like stage" (fits E8).

## 8. Decisions for Jabran (product / cost only)

1. **Hosting provider and its KMS (with C4).** Recommendation: a major provider with an EU/EEA region, its managed
   Postgres (encrypted storage, PITR) and its native KMS. Cheaper and less work than running Vault ourselves; the
   KMS cost is small (cents per key per month plus per-call fees). Needed before E2/E3.
2. **Per-company keys.** Recommendation: **not now**. Keep one key ring per service per region, company bound in the
   associated data (already built). Offer per-company keys later as a feature (crypto-shredding on exit) when a large
   customer asks; the ADR-020 columns already allow it.
3. **Customer-managed keys (BYOK) for large customers.** Recommendation: later feature in the backlog, priced as an
   enterprise add-on. It adds support cost (customer key outage = their data unreadable). Do not promise it in sales yet.
4. **Field-encrypt salary and pay amounts?** Recommendation: **no**. Payroll needs sums and reports in SQL. Protect
   amounts with permissions, row-level security and encrypted disks/backups. Field-encrypt only ids, bank routes,
   Art. 9 data and documents (payslip PDFs are files, so already encrypted).
5. **Trade-union and health data: keep, minimise or seal.** Recommendation: seal the union code (E5) and keep health
   absences as labels with permission checks only. Confirm we need union names at all (payroll deduction needs the
   union reference, not always the name).
6. **Pakistan region and law check.** Recommendation: decide the PK hosting region before the first PK customer (H-6
   is already open) and pay for one short local legal check on the data-protection bill status and any SBP outsourcing
   rules if a bank is involved.
7. **Desktop app timing.** If desktop ships to customers soon, fund E10 (OS keychain) now; otherwise keep it as a
   desktop launch gate.
