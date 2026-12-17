# Build-rules batch — plan (old Mac, 2026-12-17)

Starts after the leftovers merge (B3 App read lane + both promotions). Source rules:
PRINCIPLES 9–11 (connectors, SoC/SOLID/DRY, decide once at the source), L-468 (JUnit trap).
Every check: one rule for the whole repo, a baseline file that only shrinks, a red sample proving it fires.

## Already in place (do not rebuild)

- App wording duplicates: `build-rules/.../i18n/DuplicateEnglishTest.kt` (baseline `i18n/baseline/duplicate-english.txt`).
- App module and feature-import rules: `ModuleRuleTest`, `FeatureImportRuleTest`, `KoinBoundaryTest`.
- BE architecture rules: `NeoERP-BackEnd/architecture-tests` (ArchUnit-style, about 25 checks).

## Slices

| # | Repo | Check | Notes |
|---|---|---|---|
| R1 | BE | A `@Test` method whose return type is not `Unit`/`void` fails the build | JUnit 5 skips such methods silently (L-468). Add to `architecture-tests`; baseline to zero in the same slice (fix the bodies, never delete the test). App runs JUnit 4 and already fails loudly: no App slice. |
| R2 | BE + App | "Only the adapter imports X" | One table per repo, library → allowed package(s): e.g. AWS S3 client → the file-store adapter only; Keycloak admin → the identity adapter only. Foundation (Kotlin, Spring Boot, Compose MP, DB driver) is exempt. Baseline lists today's offenders (`AccountsFileStoreConfig.kt`, `HrFileStoreConfig.kt`, FBR files, auth-service Keycloak config). |
| R3 | BE + App | Duplicate logic | Token-based copy detection over `src/main` (window size and min-lines set in the slice brief after a dry run), with a baseline. Look-alike code that is different knowledge is allowed with a `// distinct: …` note, same as wording. Tool choice: our own scanner in the rules module, no new download (download = Jabran's call). |
| R5 | Workspace + both repos | Planning docs carry their sources (PRINCIPLES 12) | A script check (workspace `scripts/`, run by the leads before a scope/Define is posted for READY, and by `verify.sh` for the repos' `docs/agents/*/define.md`) fails when a scope, plan or Define has no "Sources" section or no "Not verified" section, or when it has an outside-fact claim with no URL. Baseline: today's files listed, shrink-only. |
| R4 | App | `ARCHITECTURE.md` section "Principles in code" | SoC/SOLID/DRY and connectors (port + adapter), pointing to PRINCIPLES 9–11 and the R2/R3 checks; no rule text copied. |

## Order and risk

R1 (small, BE only) → R2 → R3 → R4 (docs). All NORMAL risk (no money or security paths change); one reviewer each.
One Gradle job per repo; targeted rule-module runs only, no whole suite.

## Open before R2

- `keycloakSessionsEnded` → `providerSessionsEnded`: check App readers first (ADR-037 follow-up), then rename in the same slice as the identity adapter row.
