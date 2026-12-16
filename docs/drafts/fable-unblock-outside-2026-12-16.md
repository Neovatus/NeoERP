# Building without waiting for outside parties: independent verdict (2026-12-16, revision 2)

Draft, not committed. Read only: no code, no Gradle, nobody contacted.

Revision 2 applies three later instructions from Jabran: (a) no commercial vendor is contacted or chosen now, the
official route comes first; (b) every integration is a plugin behind one stable port; (c) the design "can fit to any
provider", so own access point versus a provider is **not decided now**.

Question (Jabran): build now from industry standards, official rules and our own product claims; when an outside
party is ready, do only the extra they need; operational things must not block development.

## Sources

Read in our own files (they say what was read and when): `JABRAN-TODO.md`; BE
`docs/operations/hosting-and-go-live-requirements.md` (L-1, L-3, L-5, ERP-Q1, BR-1, H-6, HR-R1, P-9); BE
`docs/api/accounts-docout.md` (C-8 to C-37); `docs/agents/vendor-choices/` (`requests.md`, `email-provider.md`,
`pk-fbr-route.md`); `docs/drafts/ds-person-standards-check.md`; `docs/drafts/fable-verdicts-2026-12-16.md`;
`docs/domain/RULES.md` §3; BE `FiscalProvider.kt`, `NoopFiscalProvider.kt`, `PayeeVerificationProvider.kt`,
`V26__b_receivables.sql` (`fiscal_registrations`); worktree `payroll-company-rate`: `define.md` and
`docs/agents/payroll-p1/pk-2026-1-sources.md` §12, §14, §15 (this file is only in the worktree).

Fetched today:

| Id | Source | What it says |
|---|---|---|
| W1 | OpenPeppol, Fees, https://peppol.org/join/fees/ | Service Provider fees in EUR, smallest tier (S1, 1–10 employees). Access point and SMP: sign-up 1,800, annual 2,750, certification 2,500. Access point only (S1–S2): sign-up 1,050, annual 1,850, certification 1,500. "These fees apply to all new members joining from 1 July 2025 onwards." The certification fee is "billed annually thereafter". |
| W2 | Web search summary of DFØ's access-point guide on anskaffelser.no (**the page itself answered 404, so not read; verify**) | DFØ is the Peppol Authority for Norway. Steps named: OpenPeppol membership; company certificate from Brønnøysund; a signed agreement sent to DFØ; test certificate; acceptance test in the Peppol testbed; production certificate; monthly reporting to OpenPeppol; certificate renewal every second year. No ISO 27001 demand was found in the summary. The summary still names the old "Transport Infrastructure Agreement"; the current agreement name must be checked. |

Not fetched: the OpenPeppol guide "How to set up a Peppol Access Point" v2.1 (found on peppol.org, not read); the
Swedish and Danish authority pages. Statements about them are general knowledge and marked **verify**.

Verdict words: **BUILD NOW** · **BUILD NOW BEHIND A GATE** · **TRULY BLOCKED**.

## Summary

| Item | Verdict | The gate holds back | Rework risk if we build now |
|---|---|---|---|
| PAY-PK | BUILD NOW BEHIND A GATE | Any non-parallel PK pay run, payslip or filing | Medium (low if both readings are data) |
| P1 e-invoicing (NO, SE, DK) | BUILD NOW BEHIND A GATE | The live network plugin and receiver registration | Low for the document, medium for the transport plugin |
| P3 e-mail | BUILD NOW | Real mail from a hosted stack | Low |
| K1 FBR | BUILD NOW BEHIND A GATE | Live FBR submission; the words "FBR integrated" | Medium |
| K3 PK tax question | BUILD NOW BEHIND A GATE | The first Pakistani customer contract | Low in code, medium in hosting |
| BR-1 trademark | BUILD NOW BEHIND A GATE | Store release, public site, final store IDs | Low if the name is one value |
| LAW-WHO | BUILD NOW (one switch stays off) | The anonymise job | Low |

Nothing is truly blocked for building. What stays blocked is never code: an agreement with an authority, a live
credential, a registered taxpayer, and the right to make a claim.

---

## A. Plug-and-play: ports, plugin status, enablement

### A1. Reuse the pattern that already exists

The backend already has the right pattern, built for FBR. Reuse it for every integration; do not invent a second one.

- A port in `application/port/outbound/…` with a `provider` key: `FiscalProvider.provider` (`FBR_DI`).
- A safe default plugin that sends nothing and claims nothing: `NoopFiscalProvider` ("never invents ACCEPTED, an FBR
  invoice number or a QR").
- A per-company, dated row that names the plugin: `accounts.fiscal_registrations.provider`, with valid-from and
  valid-to and a no-overlap rule.
- Credentials through the third-party credential rules (ADR-016 amendment, docout C-28, C-31): write-only, audited.
- The same shape again in `PayeeVerificationProvider`, and in Payroll's `PayrollCountryProvider` plus versioned packs
  with `check_state` (`UNCHECKED` / `CHECKED`) and release readiness (`PARALLEL_ONLY` / READY).

What is missing is one shared way for a plugin to state how far it has been proven (A3).

### A2. Recommended ports

| Port | What it does | What every plugin must supply | Exists? | Plugins now → later |
|---|---|---|---|---|
| `EInvoiceFormat` | Builds and validates one document format from the frozen snapshot | Format id and version; build; validate with the official rule set; rule ids on failure | In contract (C-9, C-10, C-14), not yet a named port | Peppol BIS Billing 3.0 (EHF in Norway) → OIOUBL, Finvoice |
| `EInvoiceTransport` | Carries a finished document to a network | `lookup`, `send` (Accepted / Rejected / Transient), `status`, `register` receiver; idempotent by our delivery id (C-36); its onboarding steps as data | In contract (C-15) | Fake access point → own access point, or any provider's API |
| `FiscalProvider` | Reports a document to a tax authority | `validate`, `submit`; never called inside a ledger transaction | **Built**, with Noop | Noop → FBR DI through PRAL → another licensed integrator if a tenant wants one |
| `MailSender` | Sends one message, reads bounce events | `send` with our `Message-ID`; `fetchEvents(since)` (C-34) | In contract (C-12) | SMTP (Mailpit sink locally) → SMTP to any relay; an events reader per relay |
| `SmsSender` | Sends one text | `send`, delivery state | Missing (HR-R1 needs it) | Local simulated → any gateway |
| `PayrollCountryProvider` + pack | Country pay rules as code shape plus versioned data | Blockers, lines, row references; pack rows with source and `check_state` | **Built** (PK) | PK → NO, SE, DK |
| `PayeeVerificationProvider` | Checks a payee's bank details | Verify, result with evidence | **Built** | Per country |
| `BankPaymentProvider`, `BankStatementFeed` (later) | Sends payment files or calls; reads statements | Submit, status, cancel if the rail allows; fetch statements | Not yet | File formats first (ISO 20022 pain.001 / camt.053, **verify** per bank) → bank or national APIs |

Rules for all ports:

1. The core imports the port only. An architecture test (the `architecture-tests` module) should fail if a core
   package imports a plugin package.
2. A port never carries a vendor's field names. If one plugin needs an extra field, it goes in that plugin's own
   settings, not in the port.
3. Format and transport are separate ports. That is what makes "fit to any provider" true: the document is ours and
   standard; only the last hop changes.
4. "Plug-and-play" here means chosen by configuration with no core change. It does not mean loading code at run time.
   A new plugin is still a normal reviewed release. Say this plainly so nobody expects a marketplace.

### A3. How a plugin declares its status

One enum, declared by the plugin in code and stored with evidence, read by the server and the App.

| Level | Meaning | Evidence that must be recorded | Allowed use |
|---|---|---|---|
| `SIMULATED` | A test double. Sends nothing | None | Local and test stacks only; a hosted stack refuses to load it |
| `BUILT` | Written to the published specification. Never run against the official system | Spec name and version | Hosted stack: visible as "not available yet"; cannot be enabled for a company |
| `TESTED_OFFICIAL` | Passed the official test system | Which system (Peppol testbed, FBR sandbox scenarios, relay sandbox), date, spec version, run reference | Can be enabled where the authority needs nothing more |
| `APPROVED` | The authority or scheme has approved it | Agreement or certificate reference, issuer, valid-to | Full use; the only level where approval words may appear |

- The level is platform data. A company cannot edit it. Each change is audited and names its evidence.
- It is per plugin version and per environment. Where the authority approves per taxpayer (FBR: each company passes
  its own sandbox scenarios), there is also a per-company state on the registration row.
- The server enforces the minimum level per port. The App builds its words from the level alone, with fixed copy per
  level. No free text can say "certified".
- Payroll packs keep their own finer states (`UNCHECKED` / `CHECKED`, `PARALLEL_ONLY` / READY). They map onto the same
  idea and already fail closed. Do not replace them.
- An expiring certificate or token drops the plugin back to "not available" by date, not by someone remembering
  (C-31 already does this for credentials).

### A4. Per-company enablement, and where it fits RULES §3

Keep two things apart. They answer different questions.

| Question | Where it lives | Who changes it |
|---|---|---|
| May this company use the feature (e-invoicing, fiscal reporting, payroll)? | The entitlement chain, RULES §3: agreement ceiling → company default → branch override → feature override | Sales and the company admin |
| Through which plugin does it go, from when? | A dated connection row per company and port (the `fiscal_registrations` pattern) | The company admin (credentials) and the platform (which plugins exist per country) |

- A plugin is **not** a module and must not become an entitlement row. Otherwise swapping a route would mean changing
  a customer's agreement.
- Effective answer = entitled **and** an active connection **and** the plugin's level allows it. Follow the §3
  consequence: show the resolved effect next to the control ("E-invoice: on · route: not connected yet").
- Connections are per company, because the legal person holds the registration (organisation number, NTN). Branches
  switch the feature on or off through §3; they do not pick a different route.
- Which plugins are offered in a country is platform data (a small country-to-plugin table), so "official route now, a
  provider later" is a new row, not a code change.

---

## B. Per item

### PAY-PK: Pakistani payroll rules

| Point | Answer |
|---|---|
| 1. Verdict | **BUILD NOW BEHIND A GATE.** |
| 2. Build now, from which source | The engine, the PK provider, both readings of every contested point (§12) as pack rows or policy keys, golden cases computed by hand from the statute. Sources read and listed in the sources sheet: Income Tax Ordinance 2001 (FBR consolidation to 30 June 2026, D1); Income Tax Rules 2002 (D7); FBR withholding rate cards (D2, D3, corroboration only); the Sindh Acts as published by the Provincial Assembly (D8–D12); the Sindh minimum-wage notification (D5). |
| 3. How we stay honest | The gate exists: PK 2026.2 is `PARALLEL_ONLY`, every row `UNCHECKED`; the loader refuses READY unless every row is CHECKED; a non-parallel run answers 422 `COUNTRY_RULES_NOT_CHECKED`. Keep the wider rule: a non-parallel run never uses an UNCHECKED row of any release. PESSI and EOBI figures are secondary-sourced (the PESSI base is from a newspaper) and must never be promoted without the official text. A company-confirmed rate says "set by company" wherever it is used. **Never claim** a PK payslip is correct or lawful, or that rates are verified. |
| 4. The later extra; rework risk | An official text for EOBI and PESSI (B1–B5), answers to Q1–Q17, a check of the golden cases, a parallel run on real data. **Risk: medium**; low if the two base shapes (fixed minimum wage, actual wages with a cap) are both built and chosen by a pack row. |
| 5. Ordering | Now: question pack, golden cases. After leftovers: the company-rate build. |

**Changed from this morning:** I said hold the company-rate build until the practitioner's round 1. The mechanism is
country-neutral and the key list is data, so build it after the leftovers on three conditions: key list as data, both
base shapes, notification upload as a gate row.

### P1: e-invoicing for Norway (and Sweden, Denmark)

| Point | Answer |
|---|---|
| 1. Verdict | **BUILD NOW BEHIND A GATE.** No transport choice is needed to build. |
| 2. Build now, from which source | The whole document side to the public standard: the UBL Invoice and CreditNote builder (C-14); local validation against XSD and schematron (C-10); delivery states (C-17); the send permission (C-18); the `EInvoiceTransport` port; a fake access point that answers Accepted, Rejected and Transient and plays status changes; a fake lookup. Sources: Peppol BIS Billing 3.0 and its validation artefacts (OpenPeppol, public; contract pins 3.0.21 with NO and DK rules, **verify the current release**); EN 16931 and the CEN schematron (**verify** source and licence); OASIS UBL 2.1; EHF Billing 3.0 is the Norwegian name of the same format (C-9). |
| 3. How we stay honest | The fake is `SIMULATED` and cannot load on a hosted stack. The `PEPPOL` channel cannot be enabled for a company until a transport plugin is at least `TESTED_OFFICIAL` and the company is registered. Until then `AUTO` resolves to e-mail or download. **Never claim** "Peppol certified", "Peppol access point", "connected to Peppol", or that the product meets the Norwegian e-invoice duty. **May claim**, because we can prove it locally: "creates invoices that pass the Peppol BIS Billing 3.0 validation rules". |
| 4. What any transport plugin must supply | **Contract shape:** the four calls of C-15; our delivery id as the idempotency key; our UBL accepted unchanged (a plugin that needs another body converts inside itself). **Status levels:** map to `SENT`, `DELIVERED`, `FAILED` and a rejection code; say whether status is pulled or pushed; Peppol delivery-status messages (MLS) when the network requires them (**verify** date). **Onboarding steps, as data:** proof that the company may be registered under its organisation number; receiver registration in an SMP; document types; exit (deregistration, export). **Risk: low** for the document, **medium** for the plugin. |
| 5. Ordering | Now: pin the validation artefacts; fixtures of valid and deliberately invalid invoices with expected rule ids; the fake access point's behaviour as a spec. After leftovers: builder, validator, port (Phase 5.1). |

**The official route, as facts for a later choice (not a decision now):**

| Topic | Own access point |
|---|---|
| Who approves | OpenPeppol membership as a Service Provider (W1) and an agreement with a Peppol Authority; for a Norwegian company that is DFØ (W2, **verify**: page not read; current agreement name to check) |
| Steps | Membership; company certificate; signed agreement; test PKI certificate; acceptance test in the Peppol testbed; production certificate; tell the authority before go-live (W2) |
| Fixed cost, smallest tier | Access point and SMP: 1,800 sign-up, then 2,750 + 2,500 = **5,250 EUR a year**. Access point only: 1,050 sign-up, then 1,850 + 1,500 = **3,350 EUR a year** (W1). Without our own SMP, receivers must be registered in someone else's SMP (in Norway the public ELMA register, **verify** who may register there) |
| Running duties | A reachable AS4 endpoint at all times; monthly reporting to OpenPeppol; certificate renewal every second year (W2); OpenPeppol's security requirements for service providers (**verify**; the yearly certification fee points to a certification scheme) |
| Build effort | AS4 messaging, SBDH envelope, SML/SMP lookup, reporting. Open-source AS4 and SMP implementations exist (**verify** names and licences). This is a real slice, larger than a provider's REST adapter, plus an operations duty that never ends |
| Unavoidable outside contact | Yes: the OpenPeppol membership and the authority agreement must be signed by Neovatus. There is no route into the Peppol network with no agreement at all |
| Sweden | Same Peppol network. One accreditation serves all Peppol countries; the Swedish authority is Digg (**verify**). No separate Swedish build |
| Denmark | Differs. NemHandel is a second network with OIOUBL 2.1, run by Erhvervsstyrelsen, and Danish bookkeeping law also asks for a registered digital bookkeeping system (**verify** both). Treat Denmark as its own format plugin and possibly its own transport plugin |

My direct view: "official route" removes a vendor, not the outside dependency or the cost. Own access point is a fixed
3,350–5,250 EUR a year plus a permanent operations duty; a provider is a per-document price. Which is cheaper depends
on volume, which nobody knows yet. The port makes that a later, reversible choice. That is the right reason not to
decide now.

Timing: the gate file gives the Norwegian duty from 2027-01-01. Either route has onboarding time that building ahead
cannot shorten.

### P3: e-mail

| Point | Answer |
|---|---|
| 1. Verdict | **BUILD NOW.** Only real sending from a hosted stack is gated. |
| 2. Build now, cheapest neutral design | `MailSender` with **one plain SMTP plugin**. Locally it talks to the Mailpit sink (already in `infra/compose.yml`). The same plugin reaches any relay or our own mail server by changing host and credentials. Bounce and complaint events are the only relay-specific part: a small `fetchEvents` reader per relay, with a fake that plays events. Sources: the internet mail standards (message format, SMTP, SPF, DKIM, DMARC; RFC numbers **verify**); the Gmail sender guidelines quoted in `email-provider.md` §2.1. |
| 3. How we stay honest | The sink is `SIMULATED`. A hosted stack refuses mail sending without a real relay (P-9, HR-R1). State stays SENT until a real relay confirms; never show "delivered" from the sink. Bank-change notices (HR-R1) must be proven to reach a real mailbox before go-live. |
| 4. Does SES still fit? | Yes. It is cloud infrastructure, like hosting, not a country intermediary: no contract negotiation, pay per message (**verify** current price), and it speaks SMTP, so it is only a configuration of the SMTP plugin plus one events reader. It still needs an AWS account and a production-access request, which is outside contact, though self-service. |
| 4b. Self-hosted alternative | Software cost is near zero. The cost is deliverability: a new sending IP has no reputation; many cloud hosts block or limit outgoing port 25; one blocklist entry stops invoices and security notices for every customer; we must handle bounces, complaints and Gmail's bulk-sender rules ourselves. For invoices, sign-in and bank-change notices that risk is high. Keep it possible (it is the same SMTP plugin) but do not go live on it without a warm-up period and monitoring. **Rework risk either way: low.** |
| 5. Ordering | After leftovers, with 5.1. Nothing to build ahead. |

### K1: Pakistan FBR Digital Invoicing

| Point | Answer |
|---|---|
| 1. Verdict | **BUILD NOW BEHIND A GATE.** |
| 2. The official route | The rules themselves require a licensed integrator: r.150XE(1) "no person shall carry out integration … unless he has obtained a license", "save as provided in rule 150XF". Rule 150XF makes **PRAL**, FBR's own state-owned company, the free integrator. So PRAL is the official route, not a commercial intermediary. There is no route that skips both. Cost: free (r.150XF(2); FBR FAQ: no fee to FBR). Neovatus as its own licensed integrator is out of reach (r.150XH: Pakistani company, three years of audited accounts, Rs 10 million capital). All from `pk-fbr-route.md`, read 2026-11-21. |
| 3. Build now, from which source | The `FBR_DI` plugin behind the existing `FiscalProvider`: payload builder, reference-data readers, QR, error-code mapping, the write-only token screen, and a local stub server that plays the published endpoints, sandbox scenarios and error codes. Sources: PRAL "Technical Specification for DI API" v1.12; PRAL "Digital Invoicing User Manual" v1.5; Sales Tax Rules 2006 Chapter XIV; SRO 1666(I)/2026; SRO 1852(I)/2025; STGO 01 of 2026; Sales Tax Act 1990 s.23 with the Finance Act 2026 change. |
| 4. What still needs a registered taxpayer | Everything live. The token belongs to the taxpayer, not the software (errors 0401/0402 bind it to the seller's registration number). Each company applies in its own IRIS account, names its ERP provider, whitelists our 1–3 static IPs, passes the sandbox scenarios, then gets a production token. So no Neovatus Pakistan entity is needed, but **one willing registered company is unavoidable** before the plugin can rise above `BUILT`. A first customer can be that company. |
| 5. How we stay honest; rework risk | Plugin stays `BUILT` and off; `NoopFiscalProvider` stays in place; per-company state on the registration row after that company's own scenarios pass. **Never claim** "FBR integrated/approved/compliant"; never print a QR or FBR number that did not come from FBR. **Risk: medium.** The specification contradicts itself (sandbox URLs) and omits cancel, status lookup, duplicate handling and the credit-note type, while STGO 01/2026 gives a 72-hour cancel window. Expect a real fix round after the first sandbox session. Build the unknowns as configuration and as "not supported yet" states. |
| 6. Ordering | Now: stub-server spec, scenario fixtures, question list. After leftovers: the plugin (Phase 5.4). |

### Advisers: PAY-PK practitioner, K3 and LAW-WHO lawyer, BR-1 trademark

These are advisers, not vendors. I know of no law that makes any of them a condition of real use (**verify**: I
did not find one, which is not proof). What the law does is place the liability. That decides how optional each is.

| Adviser | Required by law before real use? | Who carries the risk if skipped | My advice |
|---|---|---|---|
| Payroll practitioner (PAY-PK) | No law found that demands it. The employer is liable for correct withholding and contributions | Our customers, at once and for every employee, then us | **Keep it mandatory by our own rule** (L-5 and ERP-Q1 already say the human sign-off stays mandatory). Do not downgrade this one. The only honest alternative is that the company confirms each unverified figure itself ("set by company"), and Itqan claims nothing |
| PK tax question (K3) | The licence rule r.150XE(1) is law. The question is whether it applies to a SaaS provider on the PRAL route | Neovatus | Ask the authority first: a written question to PRAL/FBR through the DICRM support portal is the official route and is free. A lawyer is then optional. Hosting location and data questions: same |
| LAW-WHO | No. The bookkeeping laws put the duty on the company | The customer in an audit | Optional, because we build the stricter reading (write-time actor kind and staff reference, retention as country data). Keep the anonymise job off until someone qualified confirms the period |
| Trademark (BR-1) | No. Registration is not needed to use a name; the risk is infringing someone's earlier mark | Neovatus: a forced rename after launch | Do our own search in the official registers now (WIPO, EUIPO, and the Pakistan, Norway, Sweden and Denmark offices; **verify** each tool). A paid opinion is optional; the search is not. Never use ® and do not fix store IDs before it |

What is not an adviser and cannot be made optional: the OpenPeppol and authority agreement for any own access point;
a registered Pakistani taxpayer for FBR; DNS and a relay or mail host for e-mail.

Build verdicts for the three: K3 **BUILD NOW BEHIND A GATE** (no Pakistani customer contract before the licence
question has a written answer; rework low in code, medium in hosting if servers must be in Pakistan). BR-1 **BUILD NOW
BEHIND A GATE** (dev builds only; keep the name in one value; sweep for hard-coded uses now). LAW-WHO **BUILD NOW**
(after the leftovers, because it touches the same audit and person code as `ds-person-b2b`; record the actor kind at
write time as a release gate, since every act written before it stays ambiguous for good).

---

## C. Ordering

House rule: leftovers first; in parallel only work that does not overlap (docs, specs, fixtures).

| When | Work |
|---|---|
| Now, Jabran only (no vendor involved) | Own trademark search; open the question to PRAL/FBR; ask a willing registered Pakistani company; decide if and when to start OpenPeppol membership (the fee runs from joining) |
| Now, non-overlapping prep | The port and plugin-status spec (section A) as one short ADR; Peppol artefacts pinned and invoice fixtures; fake access point spec; FBR stub-server spec and fixtures; payroll question pack and golden cases; brand-name sweep; Define for write-time actor kind |
| After the leftovers merge | Plugin status and connection rows (shared); 5.1 document output (SMTP plugin, builder, validator, transport port, fake); write-time actor kind; Payroll company rate; 5.4 FBR plugin |
| Only when an outside step is done | A live transport plugin and receiver registration; relay events reader and DNS; FBR sandbox fix round; pack rows flipped to CHECKED; anonymise job on; final store IDs |

## D. Gate rows to add or tighten (for the lead; I did not edit the gate file)

- Plugin status levels enforced by the server; a hosted stack refuses `SIMULATED` plugins (new).
- E-invoice network channel off until a transport plugin is `TESTED_OFFICIAL` and the company is registered (new).
- FBR plugin off per company until that company's sandbox scenarios pass with its own token (tighten L-3).
- Notification upload before the first READY PK edition (company-rate Define, L4).
- Actor kind and staff reference recorded at write time (new).
- A claim rule: App strings, PDFs and the website use approval words only from a plugin's `APPROVED` level.

## E. Overall verdict

**I agree with the approach, and the plugin rule makes it stronger. Five limits.**

1. **Agree.** Build each document, rule and message to the public standard, behind a port, with a fake that plays the
   published behaviour. The backend already does this for FBR; reuse that pattern, do not design a new one.
2. **"No outside party" is not fully reachable.** Dropping commercial vendors is possible. Dropping outside contact is
   not: Peppol needs a signed membership and authority agreement, FBR needs a registered taxpayer, e-mail needs a relay
   or a mail host with reputation. The official route also has a price (3,350–5,250 EUR a year for an own access point).
3. **Money.** Payroll is built and parallel-run only. Keep the human sign-off mandatory before a real PK pay run. It is
   our rule, not the law's, and it is the right rule.
4. **Claims.** Words like certified, compliant, approved or integrated come only from a plugin's recorded status. The
   server decides; the App cannot over-claim.
5. **"Only the extra" is not always small.** For the lawyer questions and e-mail it is. For FBR and a live Peppol
   transport it is a real integration slice with a fix round. And every outside step has a waiting time that building
   ahead does not shorten, so the clocks should start now.
