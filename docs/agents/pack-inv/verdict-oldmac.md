# Cross-lead verdict (old Mac): PACK-INV + UNITS-REF Define (BE #141)

**Verdict: GAPS.** There are 4 MEDIUM and 7 LOW findings. Each one is a change to the Define. None narrows a decision
Jabran approved, and nothing goes to him. When M1–M4 are folded in, the old Mac re-checks only those diffs. The LOWs
fold in without a re-check.

**What was read**
- The Define: BE `origin/pack/pack-inv` `db415513`, `docs/agents/pack-inv/define.md` (444 lines).
- The code: BE `origin/develop` `09928ee4`:
  - `packs/2026.1`, `2026.2`, `2026.4` and `2026.5` (account roles, tax codes, `se-bas.csv`);
  - `V85__spreading_pack_roles.sql`;
  - `shared/pack-core` (`FileKindSpec.kt`, `PackReader.kt`, `Effective.kt`).
- The INV-1 Define on develop (`:294-317`, `:348`, `:583-585`).
- WS:
  - `docs/inbox/leads.md` L-604, L-607, L-610, L-611 and L-636;
  - `docs/drafts/accounts-roadmap.md:233`, `:236`, `:246`;
  - `docs/drafts/items-inventory-scope.md` decisions 19 and 23, and `:665`;
  - `docs/drafts/purchase-scope.md` IX11, PUR-0, PUR-11 and NO5 (`:1199`);
  - `docs/drafts/sales-scope.md` TX7 and PK-2;
  - BE `docs/adr/ADR-037` D4 and D8 (`TaxCalculator`).
- Official pages, re-read on 2026-12-18:
  - Lovdata STV 2025-12-18-2752;
  - Riksdagen SkU9;
  - the FBR FED Act PDF. The URL resolves to a 103-page PDF. Its text could not be extracted here, so the FED
    quote was not checked.

**Checked and fine**
- **One role list (Q5).**
  - 2026.2 has 77 roles. V85 adds `PREPAID_COST` and `DEFERRED_INCOME`, and no other migration inserts a role.
  - 77 + 2 + `INVENTORY_PROVISION` + `ACCRUED_PURCHASES` = 81.
  - After S3, Accounts takes roles and units only from the shared reference. The S1 parity test is the only copy, and
    S3 deletes it. This is D6 / M3 of my INV-1 verdict, done correctly. 2026.1–2026.5 are not edited.
- **Every mapped tax code exists.** All 44 codes in §4.3 exist in the 2026.1/2/4/5 tax-code files, with the right kind
  and side. `PK-ST-RED` and `PK-PST-IN` are `active=false`, as §4.3 says.
- **NO and SE rates match the official sources.**
  - Lovdata §2 "beregnes med 25 pst.", §3 "15 pst. … av næringsmidler", §4 "12 pst. av … tjenester".
  - Riksdagen: "från och med den 1 april 2026 till och med den 31 december 2027". The Riksdag adopted it on
    2026-02-25.
  - The SE FOOD dated rows and S2 test 4 are right.
  - The restaurant/catering 12 % point stays in §10 "Not verified", as written.
- **Slot roles fit the role attributes.**
  - COGS, `INVENTORY_ADJUSTMENT`, PPV and `PURCHASES_DEFAULT` are EXPENSE.
  - `INVENTORY` is ASSET with control `INVENTORY`.
  - The revenue roles are INCOME.
  - The five stock slots match INV-1.2's `inventory/cogs/adjustment/price_variance/write_down_role`.
- **C6 against decision 23.** The mapping moves from "beside the tax codes" to the shared country release, but the
  substance holds: the company picks only a class, the Accounts lead owns the mapping, and the codes and rates stay in
  Accounts. Two approved decisions (decision 23 and D-212 J-1/D6) are reconciled, and neither is narrowed. C7's
  correction of the "posts FED" line is right (F21).
- **Purchase and INV-1.2 deferrals.**
  - `ACCRUED_PURCHASES` sits in S3, so PUR-11 is covered.
  - `LANDED_COST_CLEARING` goes with ACC-CONTROL-KINDS, before INV-3 and PUR-4. That avoids changing the role twice.
  - RETENTION-REF comes before PUR-0, where IX11 becomes cross-cutting.
  - INV-1.2 needs only S1 and S2, and both carry everything it checks: units, roles incl. the write-down role, slots,
    classes, FED headings and sale types.
- **pack-core fit.**
  - `optionalKeyColumns` already supports the optional `jurisdiction` key.
  - `@supersedes` is supported (`PackReader.kt:11`, `:38`).
  - The pack-core API stays unchanged.
- **Slices and gates.**
  - The order S1 → S2 → INV-1.2 and S3 any time before INV-2 is sound.
  - Every slice is RISK with two seats and a red commit first. S3 has money invariants on the stack.
  - `shared/reference-pack/**` is added to the risk paths in the same commit.
  - Migration numbers are "next free at build".
  - S1 test 13 makes start-up fail closed.
  - §4.4 item 4 lists every item-tag path and adds a refusal test for each, which is good.
- **App knock-on.** C3 and §8 put the write-down slot row in the Items spec. The owner is the Items spec owner (new
  Mac), before the INV-1 App slice. See L6 for keeping the row visible.

---

## Findings

### MEDIUM

**M1. The `TAX_CLASS_CODES` shape cannot take ACC-SAL-TAX's "second code" without a header change, so §4.6 "Nothing in 2026.6 has to change" is false.**
- **Where:** §4.3 table row `TAX_CLASS_CODES` (`:159`), §4.6 (`:214-216`), §9 ACC-SAL-TAX (`:415`).
- **Evidence:**
  - ACC-SAL-TAX returns "tax code, **second code**, rate" (WS `accounts-roadmap.md:246`).
  - PK further tax is charged in addition to the standard rate for unregistered or non-active buyers. Sales-scope PK-2
    quotes STA s.3(1A): "further tax at the rate of [four] percent of the value". The code exists:
    `PK-ST-FURTHER`, `packs/2026.5/tax-additions/codes.csv`.
  - pack-core requires the header to match exactly: `ownColumns` are "exact names and order"
    (`FileKindSpec.kt:7`). A column added later breaks reading the 2026.6 file, or forces an edit of a released
    edition.
- **Change:**
  - Fix the columns now. Either:
    - add `line` (`PRIMARY`, `ADDITIONAL`) as an `optionalKeyColumns` entry, the payroll P1 S11 precedent; or
    - add an empty `additional_tax_code` column.
  - Write down the `profile` value set. 2026.6 has `DOMESTIC` only. Name the later values that ACC-SAL-TAX adds
    (for example a PK unregistered buyer, EU B2B, export, reverse charge).
  - Add a red test: `TaxClassReleaseTest.aProfileRowMayCarryAnAdditionalCodeOnTheSameKey`, using a fixture, not
    shipped data.
  - In §9, the ACC-SAL-TAX row says that it adds rows only, never columns.

**M2. PK statutory claims have no official URL and quote in the Define.**
- **Where:** §3 "Law read" (`:111-121`), §4.3 PK row (`:172`) and `FISCAL_SALE_TYPES` (`:161`), §10.
- **Evidence:**
  - The law table has no Sales Tax Act 1990 row. These mappings rest on the existing pack rows' `source` text
    (`UNCHECKED`) or on memory:
    - THIRD_SCHEDULE → retail price;
    - ZERO → Fifth Schedule;
    - EXEMPT → Sixth;
    - REDUCED → Eighth;
    - the four provincial authorities.
  - Sale types are "read at build" with no URL in the Define. The only link is in the scope (`items-inventory-scope.md:665`,
    the 2025 file `20257301172130815TechnicalDocumentationforDIAPIV1.12.pdf`).
  - The FED row quotes four words and paraphrases the schedule structure. FI is a fetch-tool summary.
  - The brief rule is official URL plus quote before a statutory decision.
- **Change:**
  - Add rows to §3:
    - Sales Tax Act 1990 (FBR, updated to 30-06-2026), with a URL and a short quote for s.3(2)(a) Third Schedule
      retail price, s.4 Fifth Schedule zero-rating, s.13 Sixth Schedule exemption and the Eighth Schedule reduced
      rates;
    - the FBR DI technical document. Use the newest version on fbr.gov.pk, and say if it is newer than v1.12. Give the
      section that lists `saleType`.
  - Add an S2 build rule: each PK list row carries its URL plus schedule/section in `source`, and stays `UNCHECKED`
    until a named person checks it (§7 rule 8).

**M3. PK REDUCED (Eighth Schedule) is one class, but its rates differ per serial. One company-set rate would mis-tax items at a different serial.**
- **Where:** §4.3 PK row (`:172`) and the paragraph at `:174-176`.
- **Evidence:**
  - `PK-ST-RED` note: "No default rate: rate is item-specific; code stays inactive until the company sets it"
    (`packs/2026.4`/`2026.5` tax-code rows).
  - The item already stores `sro_schedule_no` and `sro_item_serial_no` (INV-1 Define `:316-317`).
  - With one class and one code, the first rate the company activates applies to every REDUCED item.
- **Change:** choose one and write it in §4.3 and in the §9 ACC-SAL-TAX row:
  - **(a)** REDUCED classes per Eighth Schedule rate band, each dated and sourced; or
  - **(b)** REDUCED maps to "rate from the item's SRO schedule and serial". ACC-SAL-TAX resolves it, and the proposal
    says "not set" when the serial is missing. It never applies one company rate across REDUCED items.

  Add the open point to §10.

**M4. Versioning: release semantics, how Accounts loads after S3, and rollback are not stated.**
- **Where:** §4.4 item 1 (`:183-186`), §7 (`:359-381`), S3 test 12 (`:298`).
- **Evidence and gaps:**
  - §7 does not say whether a shared release is a **full snapshot** or a **delta**. S1 test 3 implies a snapshot, and
    Accounts' 2026.3–2026.5 are deltas (F1).
  - After S3, Accounts "takes roles and units only from the shared reference". Nothing says that:
    - the S3 migration loads the **named** release `BASE/2026.6` rather than "the latest". A replay on a new
      database must load the same bytes;
    - a later BASE release that adds a role or unit (2026.7 adds `LANDED_COST_CLEARING`) must merge **together with**
      the Accounts migration that loads it. Otherwise S3 test 12 fails, or Inventory accepts a slot role that Accounts
      has not loaded.
  - "One calendar … 2026.6 in both" (rule 1) cannot hold once BASE needs a fix after S1 merges, because that fix is
    2026.7 under rule 2.
  - Rollback is not stated.
- **Change:**
  - Add to §7:
    - **Rule 10 (snapshot):** every shared release is a full snapshot per (module, country). Readers use the latest
      one. Older releases stay for verification only.
    - **Rule 11 (lockstep):** a release that adds roles or units merges in the same PR as the Accounts migration that
      loads that named release. Accounts records the reference release it last loaded.
      - S3 test 12 compares the tables with that recorded release.
      - A new test `ReferencePackLockstepTest.inventorysLatestBaseEqualsTheReleaseAccountsLoaded` keeps the two in
        step at build time.
    - **Rule 12 (rollback):**
      - Before S3's migration reaches any shared database: revert the PR.
      - After that: forward only. A later migration supersedes the added mappings (`superseded_at`), and removes PACK
        `item` rows only where no line uses them.
      - A wrong reference row is fixed by a new release with `valid_to`. Stored Inventory values stay as they are
        (rule 5).
      - A local database that already applied a draft follows the draft-migration rule.
  - Rule 1: edition numbers are per (module, country). "Same number in both" is a convenience, not a rule.

### LOW

**L1. Role attributes and product-name text.**
- **Where:** §4.2 `ACCOUNT_ROLES` (`:147`), `:151`, §4.4 item 2 (`:190`).
- **Evidence:**
  - The role CSV has `posted_by` and `payee_tag` (`account-roles.csv:1`), but V85's two roles have neither, because
    the table has no such columns (V85 `INSERT` column list).
  - Existing text says "NeoERP" in readable fields: `posted_by` "NeoERP accounts modules", `source` "NeoERP
    structure", and the SE notes "NeoERP extension …" (`se-bas.csv:82`, `:176`).
- **Change:**
  - Give `posted_by` and `payee_tag` for all four non-2026.2 roles.
  - State that parity compares the table's columns: `code, purpose, required, needed_from, allowed_types,
    normal_balance, control_kind, sort_order`, with V85's `sort_order` kept.
  - New rows and notes never say "NeoERP". Use "Extension inside the BAS group; confirm the number is free in the
    company's plan" and "known from edition 2026.6".
  - Also, verify whether BAS 2026 itself has 1469. This is from memory: BAS uses 14x9 "förändring av lager" accounts.
    If it does, 1469 is a BAS account, not an extension.

**L2. No RLS or encryption statement (D-130).**
- **Change:** add to §4:
  - No sealed data.
  - The reference is global data with no tenant rows.
  - S3 writes company rows (role mappings, PACK dimension rules) in a Flyway migration as V85 does, outside runtime
    RLS. The runtime role is unchanged (`RuntimeRoleCheck.kt`).
  - Give the `effective_from` of the new mappings. V85 uses the company's setup date; say whether S3 does the same.

**L3. The deferrals need roadmap rows with owners.**
- **Evidence:** `accounts-roadmap.md:233` still lists `LANDED_COST_CLEARING` and retention under PACK-INV. ACC-EXCISE
  and RETENTION-REF have no rows. `:236` ACC-CONTROL-KINDS does not yet carry the role.
- **Change (lead, WS):**
  - Rewrite the PACK-INV row to S1–S3.
  - Add ACC-EXCISE (before PK SAL-5) and RETENTION-REF (before PUR-0), each with owner, size and risk.
  - Add the role to ACC-CONTROL-KINDS.
  - Note for RETENTION-REF: the new NO § 13 text is already enacted (lov 19. juni 2026 nr. 39, `purchase-scope.md:1199`).
    It can therefore be written as dated rows whenever the slice runs. Deferring it is a timing choice, not a missing
    source. Change C8's reason to say so.

**L4. PK services mapping.**
- **Where:** `:172`, S2 test 2 and test 11.
- **Problem:**
  - The sales rows carry a `jurisdiction`, but the purchases row `PK-PST-IN` does not.
  - Islamabad Capital Territory services have no row. They are taxed federally under the ICT (Tax on Services)
    Ordinance 2001; **verify**, this is from memory.
- **Change:** state the no-gap rule per (class, side, jurisdiction-or-empty). Add
  `.aJurisdictionWithoutARowAnswersNone` so the proposal says "none" and never guesses. Record ICT in §10 with
  ACC-SAL-TAX as owner.

**L5. The new INV-1.2 reads need INV-1's fail-closed tests.**
- **Where:** §8 "Reads for the App" (`:401-403`).
- **Change:** name the INV-1.2 plan items:
  - class, excise, sale-type and slot-offer reads give 503 when the `ITEMS` area is missing from org's answer;
  - they give 503 when the company country is unreadable;
  - a non-PK company gets an empty excise list and an empty sale-type list.

**L6. Keep the App knock-on visible after the Define merges.**
- **Change:** add the write-down slot row (C3) and the dropdown and packaging-unit amendment (§8) as one open item in
  PROJECT-STATE, or the App follow-up list. Owner: the Items spec owner (new Mac). Due before the INV-1 App slice.

**L7. When Accounts gets the main dependency.**
- **Where:** S1 "Holds" (`:228-229`), §9 ACC-SAL-TAX.
- **Problem:** Accounts has `testImplementation` only until S3. ACC-SAL-TAX reads the mapping at runtime.
- **Change:** §9 says that if ACC-SAL-TAX lands before S3, it adds the main dependency itself. Reads stay in memory,
  and a broken reference fails start-up (S1 test 13 pattern, in Accounts).

---

**P13:** no forced change of course. The old Mac has no running work in `shared/`, accounts packs or inventory files.
NEEDS-1.1 touches `EntitlementCatalog.kt` only (§9 row "none shared" holds).

---

## Re-check

**Verdict: READY (cross-lead final). S1 and S3 may be built now. S2 may be built now, except the PK statutory
rows, which wait for the official texts.** This is the Define's own S2 build rule (§3): the PK rows need the two PDFs
read, which needs Jabran's yes to download them (list below). All four MEDIUM findings are closed. There are 2 new
LOW findings; they fold in without a re-check.

**What was read**
- The Define: BE `origin/pack/pack-inv` `7a9524ac`, `define.md` (577 lines). I read its "Changes after verdict"
  table, then §3, §4.3–§4.7, S2, §7 and §9–§11.
- The workspace: `docs/inbox/leads.md` L-641.

**Per finding**

| Finding | Status | Evidence in the Define |
|---|---|---|
| M1 second code | Closed | §4.3: `line` (PRIMARY/ADDITIONAL) is an optional key (`FileKindSpec.optionalKeyColumns`) and `rate_rule` is a column; "the header is final from 2026.6"; closed `profile` value set; ACC-SAL-TAX adds rows only (§9); §7 rule 13; tests 13 and 14 (fixture `PK-ST-18` + `PK-ST-FURTHER`) |
| M2 PK sources | Closed as a build gate | §3: FED tables quoted; ICT quoted from the FBR HTML page; the STA and FBR DI URLs given and openly marked **Not verified**, with what was tried. S2 build rule: URL + section in `source` on every PK row, rows stay UNCHECKED (test 16). Nothing rests on memory any more. The texts themselves are still unread (see "Sources" below) |
| M3 PK REDUCED | Closed | Option (b): `rate_rule = ITEM_SCHEDULE_SERIAL`; rate taken from the item's SRO schedule and serial; "rate not set" when missing; never one company rate; C14, §9 and §10 assign the serial-rate list to ACC-SAL-TAX; test 15 |
| M4 versioning | Closed | §7 rule 1 (numbers per module and country), 10 (snapshot + `@supersedes`), 11 (lockstep, `accounts.reference_releases`, the lockstep test), 12 (rollback: revert before any shared DB, forward only after, `superseded_at`, role rows stay), 13 (headers final). §4.4 item 1 loads the **named** release `REFERENCE BASE 2026.6`; item 5 compares the tables with the recorded release |

The LOW fixes (L1–L7) are in. L3's roadmap text in §11 is for the old-Mac lead to copy into
`accounts-roadmap.md`. L6 is for the old-Mac lead to note in PROJECT-STATE.

**New LOW findings**

**N1. Rule 11 (lockstep) conflicts with S1.**
- **Where:** §7 rule 11, S1.
- **Problem:** S1 releases BASE 2026.6, which adds `INVENTORY_PROVISION`, `ACCRUED_PURCHASES` and the packaging
  units. Accounts loads them only in S3, a later PR. Rule 11 forbids exactly that.
- **Change:** state the one exception in rule 11:
  - Between S1 and S3, the S1 parity test with its named difference stands in.
  - No other BASE release may add a role or unit before S3 merges.
  - The lockstep test arrives with S3.

**N2. The sale-type fallback weakens "never free text".**
- **Where:** §3 S2 build rule (`:150`), test 6, `default_sale_type`, §8 (`:505`).
- **Evidence:**
  - The fallback says "INV-1.2 keeps `sale_type` optional with a format check only".
  - The INV-1 Define says "never stored as free text" (`inv-1-define.md:583`). Values stored that way would never be
    re-checked later (§7 rule 5).
  - Test 6 (`everyPkClassNamesAListedSaleType`) cannot pass without the list.
- **Change:** if the list cannot ship:
  - INV-1.2 refuses any `sale_type` value (422), as it refuses excise for a country without a list (§8);
  - `default_sale_type` stays empty;
  - test 6 is skipped with a reason row.

  Once the list ships in a later PK release, the field opens.

**Sources (the coordinator's M2 ask; HTML only, nothing downloaded)**
- **Sales Tax Act 1990 (s.3(1A), s.3(2)(a), s.4, s.13, Eighth Schedule): no official HTML text found.**
  - Pakistan Code's page "Sales Tax Act, 1990 (Same as on the official website of FBR dated 30-06-2026)"
    (https://pakistancode.gov.pk/english/UY2FqaJw1-apaUY2Fqa-apaUY2JxaJw=-sg-jjjjjjjjjjjjj) is only a shell. Its
    sections load through a script call, which answered HTTP 500. The fetch tool also failed on this site's TLS
    certificate. The page offers only "Print/Download PDF".
  - FBR's listing page (https://www.fbr.gov.pk/categ/sales-tax-act/301) links only PDFs (and two old `.doc` files).
- **FBR DI sale-type list: no official HTML list found.**
  - The FBR FAQ HTML confirms two values (already in the Define).
  - A search snippet, not read on the page, shows the v1.12 table pairs a code with a text, for example
    "SN008 | Sale of 3rd schedule goods | 3rd Schedule Goods". This fits `FISCAL_SALE_TYPES (code, text)`; confirm it
    at build.
- **PDFs Jabran would need to approve (exact URLs):**
  1. Sales Tax Act 1990, amended up to 30-06-2026, on FBR:
     https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf
  2. The same Act on Pakistan Code. The page labels it "dated 30-06-2026"; the PDF's own date was not confirmed:
     https://pakistancode.gov.pk/pdffiles/administratorf6d20932403661e059756ab223d8542b.pdf
  3. FBR DI technical document v1.12, the newest the FBR DI page lists:
     https://download1.fbr.gov.pk/Docs/20257301172130815TechnicalDocumentationforDIAPIV1.12.pdf
  4. Optional, for ICT services: the ICT (Tax on Services) Ordinance 2001 on Pakistan Code:
     https://pakistancode.gov.pk/pdffiles/administrator92c8bd7e7b5c6d604f04d961154ec782(1).pdf
- **Note:** in the first pass, the fetch tool kept a copy of the FED Act PDF in this session's tool-results folder.
  I did not read it (no extractor). It is not a project file.

**P13:** unchanged. There is no forced change of course.
