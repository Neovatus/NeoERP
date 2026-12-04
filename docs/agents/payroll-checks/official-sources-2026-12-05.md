# Payroll checks against official sources (2026-12-05)

Research agent, 2026-12-04/05. Only official sources count as evidence.
Status per fact: CONFIRMS / CONTRADICTS / NOT VERIFIED (official page could not be read).

Access problems:
- `swift.com` and `sbp.org.pk` (including `archive.sbp.org.pk`) returned **HTTP 403** to the fetch tool on every page.
- The FBR Income Tax Ordinance is only a PDF. The fetch tool could not read it as a page (binary). Per the brief, these items stopped there.
- Where noted, a line is a **search-engine snippet of an official PDF**: the snippet text came from the official URL, but the agent did not open the PDF. Treat those as leads, not verified text.

## 1. Pakistan IBAN structure: NOT VERIFIED (official source blocked)

- Official source: SWIFT IBAN Registry (PDF), https://www.swift.com/sites/default/files/files/iban-registry_4.pdf (403 and a PDF). The search index lists PK as entry 2.64 in Release 103 (Sep 2026).
- SBP source: IBAN Guidelines, PSD Circular 02 of 2012, https://www.sbp.org.pk/psd/2012/IBAN-Guidelines-CL02-2012.pdf (403 and a PDF).
- Secondary only (not evidence): bank-code.net gives IBAN `PK2!n4!a16!c`, BBAN `4!a16!c`, length 24. Wise says "16-digit account number". The SBP 2012 snippet says a "24 digit IBAN" with the first four letters of the SWIFT BIC as the bank code.
- Against NeoERP's assumption (4 letters + 16 alphanumeric, 24 in total): consistent with secondary sources, **not verified officially**. The open point is whether the 16 characters are `c` (alphanumeric) or digits only. That needs the SWIFT registry PDF.

## 2. IBAN mandatory in Pakistan: NOT VERIFIED (official source blocked)

- Official pages found but blocked (403):
  - PSD Circular 02 of 2012 (IBAN implementation, May 2012): https://www.sbp.org.pk/circulars/psd-circular-no-02-of-2012
  - PSD Circular Letter 01 of 2015 (IBAN for home remittances): https://www.sbp.org.pk/psd/2015/CL1.htm
- Search-snippet leads (not read):
  - 2012 guidelines: banks were to generate and notify IBANs to all customers by December 2012, with operational use by June 2013.
  - Home remittances: IBAN optional until 30 June 2015, then mandatory. The deadline was later moved to 31 Dec 2015, and a 2016 circular (PSD CL5 2016) set 31 Dec 2016.
  - PRISM Operating Rules 2018: interbank customer transfers (MT103/MT102) must use IBAN. Source seen only via propakistani.pk, not on an SBP page.
- No official text found that says a plain account number is rejected for interbank salary or vendor transfers (IBFT/RAAST/bulk).
- Against NeoERP's assumption (IBAN-only payee accounts): **plausible, not verified.** Needs an SBP page the user can open, or the PRISM rules.

## 3. ITO 2001 s.12(1) and arrears: NOT VERIFIED from the statute text (PDF only)

- Official source (PDF, not readable as a page): Income Tax Ordinance 2001, amended up to 30.06.2026, https://download1.fbr.gov.pk/Docs/2026724177725705IncomeTaxOrdinanace2001.pdf
  - The fetch tool saved this binary automatically to the session `tool-results` folder. The agent did **not** open it.
- Index page (read, official): https://www.fbr.gov.pk/categ/income-tax-ordinance/326 lists the 30.06.2026 consolidation as the latest.
- s.12(1) wording, from a secondary quote (pkrevenue.com, not evidence): "Any salary received by an employee in a tax year ... shall be chargeable to tax in that year". It is consistent with FBR-hosted guidance.
- Search snippet of FBR PDFs (not opened), on arrears:
  - s.12(7) begins: "any amount chargeable under the head 'Salary' is paid to an employee in arrears".
  - The employee may, by notice to the Commissioner by the return due date, elect to have the arrears taxed at the rates of the year the salary was earned, where receipt would otherwise mean higher rates (s.12(7)/(8)).
  - FBR "Basic Concepts" snippet: arrears received in a lump sum are taxed in the year received.
  - Circular No. 12 of 2002 (HTML, official): https://download1.fbr.gov.pk/Docs/20101211012416152002cir12.htm describes the same option. It was seen only as a snippet.
- Against NeoERP's assumption (tax year follows the pay date): **consistent (receipt basis), with an exception.** Payroll needs the s.12(7) election: arrears can be re-rated to the earning year at the employee's notice. Verify the exact wording in the 30.06.2026 PDF.

## 4. Cash basis for salary in Norway and Sweden: CONFIRMS

- Norway: Skatteetaten, Skatte-ABC E-7-1 (Håndbok fra Skattedirektoratet, published 07.01.2026), https://oppslag.rettskilder.skatteetaten.no/rettskilder2/type/handboker/skatte-abc/gjeldende/skatteabc-E-7
  - Quote: "Lønn ... er skattepliktig inntekt i det år lønns- eller pensjonsbeløpet utbetales" (skatteloven § 14-3 (1)).
  - Back pay is taxed in the year it is paid out. Lempning (tax relief) may apply in particularly unreasonable cases.
- Sweden: Skatteverket, "När ska jag lämna arbetsgivardeklarationen" (no page date; deadline tables for 2026), https://www.skatteverket.se/foretag/arbetsgivare/lamnaarbetsgivardeklaration/narskajaglamnaarbetsgivardeklaration.4.361dc8c15312eff6fd13c11.html
  - Quote: "När du har betalat ut lön i januari ska du redovisa den i arbetsgivardeklarationen för januari".
  - The deadline tables are keyed by "Utbetalningsmånad" (payout month). The page does not spell out "payment date, not earning period"; that follows from the example.

## 5. s.4AB surcharge on salary: CONTRADICTS for tax year 2027

- Search snippets of official FBR PDFs (not opened):
  - FBR Circular No. 2 of 2026-27: "the nine percent surcharge has been withdrawn in the case of a salaried individual"; 10 % continues for other individuals and AOPs. https://download1.fbr.gov.pk/Docs/202698139527880CircularNo.2of2026-27.pdf
  - Amended s.4AB proviso: for income under the head "Salary", "no surcharge shall be payable". Sources: the ITO consolidation 30.06.2026 (URL in §3), Finance Act 2026 at https://download1.fbr.gov.pk/Docs/20266291261044366FinanceAct2026.pdf, and Finance Bill 2026 at https://fbr.gov.pk/Budget2026-27/FinanceBill/Finance-Bill-2026.pdf.
  - Tax year 2026 (Jul 2025 to Jun 2026): FBR Circular 01 of 2025-26 says employers collect the s.4AB surcharge "at the rate of 9%", https://download1.fbr.gov.pk/Docs/2025841183918948CircularNo01of2025-26IncomeTax.pdf. That matches NeoERP for TY2026 only.
- Against NeoERP's assumption (9 % above Rs 10,000,000):
  - **CONTRADICTS for TY2027** (no surcharge on salary).
  - **Consistent for TY2026**, if the Rs 10 m threshold is right; the threshold comes from snippets only.
  - Verify the Finance Act 2026 commencement and the Circular 2 of 2026-27 text before changing rates.

## PDFs that need the user's OK to download and read

1. SWIFT IBAN Registry: https://www.swift.com/sites/default/files/files/iban-registry_4.pdf (fact 1)
2. SBP IBAN Guidelines 2012: https://www.sbp.org.pk/psd/2012/IBAN-Guidelines-CL02-2012.pdf (facts 1, 2). The site also blocks HTML pages, so a person must open SBP circulars in a browser.
3. ITO 2001, amended to 30.06.2026: https://download1.fbr.gov.pk/Docs/2026724177725705IncomeTaxOrdinanace2001.pdf (facts 3, 5)
4. FBR Circular No. 2 of 2026-27: https://download1.fbr.gov.pk/Docs/202698139527880CircularNo.2of2026-27.pdf (fact 5)
5. FBR Circular 01 of 2025-26: https://download1.fbr.gov.pk/Docs/2025841183918948CircularNo01of2025-26IncomeTax.pdf (fact 5, TY2026)

## Lead follow-up after Jabran's download OK (2026-12-05)

PDFs downloaded with Jabran's OK and read in the session's scratch folder (not in git). Text was extracted with macOS PDFKit.

- **s.4AB surcharge: CONFIRMED, and our pack is already right.** FBR Circular No. 02 of 2026-27 (8 Sep 2026, "Finance Act 2026 — explanation of important amendments"), item "Withdrawal of Surcharge on Salaried Individuals [Section 4AB]": "the nine percent surcharge has been withdrawn in the case of a salaried individual." The 10 % surcharge stays for other individuals and AOPs. PK 2026.1 `rates.csv` has `PK.TAX.SURCHARGE` 9 % valid 2025-07-01..2026-06-30 only, so tax year 2027 has no surcharge. No change is needed. Check that P1-A2 item 5 says "tax year 2026 only".
- **TY2027 salary slabs: CONFIRMED.** The same circular, item 8: 0 % to 600,000; 1 %; 6,000 + 11 %; 116,000 + 20 %; 316,000 + 25 %; 541,000 + 29 %; 976,000 + 32 %; 1,424,000 + 35 % above 7,000,000. This matches `brackets.csv` rows 2026-07-01..2027-06-30 exactly.
- **ITO s.12(1): CONFIRMED.** Income Tax Ordinance 2001 (FBR edition, amended up to 30 Jun 2026), s.12(1): "Any salary received by an employee in a tax year … shall be chargeable to tax in that year". The pay-date tax year (P1-A2 item 9) stands. s.12(7): when arrears push an employee into higher rates, the employee may elect, by notice to the Commissioner, to be taxed at the rates of the year the services were rendered. s.12(8) says the election is due by the return date. Payroll's `ARREARS_PRIOR_YEAR_RATES` (S8) supports this.
- **SWIFT IBAN Registry and SBP IBAN Guidelines 2012:** both return 403 to scripts. The SWIFT PDF opened a save dialog in the browser pane. It was not saved and not retried. The SBP check is running in the browser pane. Status: still UNVERIFIED.

## SBP pages read in the browser pane (2026-12-05)
- PSD Circular No. 02 of 2012 (15 May 2012) introduced IBAN in Pakistan for domestic and cross-border payments: "decided to implement International Bank Account Number (IBAN) standard in Pakistan". https://www.sbp.org.pk/circulars/psd-circular-no-02-of-2012 . The timelines and the format are only in the PDF annex, which SBP refuses to scripts (403).
- IBAN is compulsory by name only for PRI home remittances: PSD CL 05 of 2016 (30 Jun 2016), deadline 31 Dec 2016. https://www.sbp.org.pk/circulars/psd-circular-letter-no-05-of-2016
- Raast P2P accepts "either their International Bank Account Number (IBAN) or their Raast ID". DI&SD Circular 1 of 2022 (3 Feb 2022).
- No HTML page states the BBAN character set. The SWIFT registry and the SBP 2012 PDF remain unread.

**Lead decision (corrected wording).** Payroll payee accounts in PK stay IBAN-only as OUR product rule, not because SBP requires it for every transfer. The reasons:
- every Pakistani bank account has had an IBAN since the 2012 rollout;
- the IBAN carries a mod-97 checksum, so a mistyped account is caught;
- an IBAN is accepted for interbank and Raast payments.

"SBP made IBAN mandatory for all transfers" is **UNVERIFIED** and must not be cited. The BBAN character set (`[A-Z0-9]{16}`) is **UNVERIFIED** at SWIFT; mod-97 still guards each value. Jabran's to-do: open the SWIFT IBAN Registry (PK entry) in his own browser and confirm `16!c` or `16!n`.

## SWIFT IBAN Registry, PK entry: CONFIRMED (Jabran supplied the PDF, 2026-12-05)
The SWIFT IBAN Registry, Release 103 (Sep 2026), §2.64 PK – Pakistan, page 71 (PK entry last updated Oct-25):
- BBAN structure `4!a16!c`, BBAN length 20; IBAN structure `PK2!n4!a16!c`, IBAN length 24; effective date Dec-12.
- Official examples: IBAN `PK36SCBL0000001123456702`, BBAN `SCBL0000001123456702`, bank identifier `SCBL`.
- `16!c` means 16 alphanumeric characters, so letters are allowed. Our check `^PK[0-9]{2}[A-Z]{4}[A-Z0-9]{16}$` with mod-97 MATCHES the registry. No code change is needed.
- Follow-up: add the official example `PK36SCBL0000001123456702` as a test vector in the S9 fix round (payroll S6 payee test).
- The registry names the State Bank of Pakistan, Payment Systems, as the PK contact.
