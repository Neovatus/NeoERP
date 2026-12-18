# FBR quotes for PACK-INV S2 (PK rows) — old-Mac lead, 2026-12-18

Jabran approved the download in the old-Mac chat (2026-12-18, "Yes"). Two files from FBR's official site, extracted locally with macOS PDFKit, then deleted:
- **STA:** Sales Tax Act 1990, amended up to 30-06-2026, 229 pages: https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf
- **DI:** FBR/PRAL Digital Invoicing technical documentation, Document Version 1.12, 51 pages: https://download1.fbr.gov.pk/Docs/20257301172130815TechnicalDocumentationforDIAPIV1.12.pdf

Page numbers below are the PDF page. The quotes are short; read the full section at build if a row needs more.

## Sales Tax Act 1990 (closes the Define §3 "PK sales tax" Not verified row)

| Provision | PDF page | Quote | Use in S2 |
|---|---|---|---|
| s.3(1) standard rate | 28 | "sales tax at the rate of [eighteen] per cent of the value" | STANDARD = 18 % |
| s.3(1A) further tax | 28 | "a further tax at the rate of [four] percent of the value" (supplies to an unregistered person or one "not an active taxpayer"); "In addition to the rate specified in sub sections (1), (1B), (2), (5), (6) and section 4" | the `ADDITIONAL` line (M1); it applies on top of every rate under (1), (1B), (2) — which includes (2)(aa), the Eighth Schedule — (5), (6) and s.4. Corrected 2026-12-18 (L-652): REDUCED gets it too. The only exclusion route is the proviso "the Federal Govt. may, by notification in the official Gazette, specify the taxable supplies in respect of which the further tax shall not be charged" (an SRO, outside the Act); no Eighth Schedule serial (pp 205–215) mentions further tax or s.3(1A) |
| s.3(2)(a) Third Schedule | 30 | "specified in the Third Schedule shall be charged to tax at the rate of [eighteen] per cent of the retail price" | THIRD_SCHEDULE: 18 % of the printed retail price |
| s.3(2)(aa) Eighth Schedule | 30 | "goods specified in the Eighth schedule shall be charged to tax at such rates and subject to such conditions" | REDUCED: the rate comes from the serial |
| s.4 zero rating | 34 | "shall be charged to tax at the rate of zero per cent", "(a) goods exported, or the goods specified in the Fifth Schedule" | ZERO: exports plus the Fifth Schedule |
| s.13(1) exemption | 50 | "goods specified in the Sixth Schedule shall … be exempt from tax under this Act" | EXEMPT: the Sixth Schedule |
| Eighth Schedule, Table-1 | 205–210 | Column (4) is "Rate of Sales Tax", per serial. Live serials carry different forms, e.g. S. 44 "5%", S. 57 "10%", S. 56 "18% alongwith rupees 60 per kilogram", S. 47 a rupee amount | **confirms M3:** one company rate is wrong; the rate is per serial, and some rates are mixed (percent plus Rs. per unit). `rate_rule` must allow "percent + per-unit amount" or "rate not set" |

## FBR Digital Invoicing v1.12 (closes the Define §3 "PK FBR DI" Not verified row)

- **The field:** `saleType`, String, **Required**, "Type of Sale", sample "Goods at standard rate (default)" (DI p 12). Error 0162: "Sale Type cannot be empty/Invalid" (p 45). Error 0163: a sale type can be "not allowed for Manufacturer" (p 45), so the allowed set depends on the business activity (§10 "Applicable Scenarios based on Business Activity", p 47).
- **The authoritative list is the API, not the document.**
  - §5.5 returns transaction types (`transactioN_TYPE_ID`, `transactioN_DESC`, p 27).
  - §5.8 `SaleTypeToRate` (GET `https://gw.fbr.gov.pk/pdi/v2/SaleTypeToRate?date=…&transTypeId=…&originationSupplier=…`, p 30) returns the rates per transaction type, date and province. Its sample is `"ratE_DESC": "18% along with rupees 60 per kilogram"`.
  - The `rate` field takes "ratE_DESC from reference API 5.8" (p 11).
- **Sale types named in the document** (§9 sandbox scenarios, p 46, the "Sale Type" column; 24 distinct values):
  - general rates: Goods at Standard Rate (default) · Goods at Reduced Rate · Exempt Goods · Goods at zero-rate · 3rd Schedule Goods;
  - FED in ST mode: Goods (FED in ST Mode) · Services (FED in ST Mode);
  - services: Services · Telecommunication services;
  - steel and metals: Steel Melting and re-rolling · Ship breaking · Toll Manufacturing;
  - energy and fuel: Petroleum Products · Electricity Supply to Retailers · Gas to CNG stations · CNG Sales;
  - named goods: Mobile Phones · Electric Vehicle · Cement /Concrete Block · Potassium Chlorate;
  - other: Cotton Ginners (purchase type) · Processing/ Conversion of Goods · Goods as per SRO.297(|)/2023 · Non-Adjustable Supplies (drugs, Eighth Schedule serial 81).
  - Retailer-only, per the note on p 46: scenarios 26–28 use Standard, 3rd Schedule and Reduced.

**Recommendation for S2 (new-Mac decision).**
- Ship the five general sale types as pack rows: Standard, Reduced, Exempt, Zero-rate, 3rd Schedule. Each carries its DI value text exactly as above, with the source DI p 46.
- Mark the sector-specific ones as "read from FBR at go-live" through the FBR connector, from the §5.5 and §5.8 reference APIs. The document gives only the sandbox scenarios and says nothing to show the list is complete.
- Keep N2: refuse any other value with 422 until the connector list exists.

## Added 2026-12-18 (L-657 checks; same approved file re-read, then deleted)

| Item | PDF page | Quote | Note |
|---|---|---|---|
| s.7(1) input tax | 37 | "a registered person shall … be entitled to deduct input tax" (for "taxable supplies made during a tax period"; subject to sections 8, 8B and 73) | PK purchase rows can cite s.7(1), p 37 |
| Cover / text date | 1 | "As amended up to 30th June, 2026"; "The amendments made through Finance Act, 2026 have been shown in Red" | The cover gives no commencement date, and **2026-07-01 is not stated** anywhere in the text read |
| Serials 44 / 56 / 57 | 205–208 | S.56 footnotes: rate "substituted by Finance (Supplementary) Act, 2023", the Rs. 60 figure "substituted by Finance Act, 2022" | No Finance Act 2026 footnote on 44, 56 or 57. The FA 2026 changes in the Schedule are other serials (e.g. S.80 "substituted through Finance Act, 2026", p 210) |

## SRO 1223(I)/2021 (Jabran approved 2026-12-18; 2 pages; deleted after extraction)
Source: https://download1.fbr.gov.pk/SROs/20219172293046818SRONOS.1222AND1223OF2021BOTHDATED17.09.2021.pdf (dated 17 September 2021).

**What it proves:**
- **SRO 648(I)/2013 exists.** It is dated "the 9th July, 2013" and issued under "the proviso to sub-section (1A) of section 3 of the Sales Tax Act, 1990".
- **It was still being amended in 2021.** 1223 adds two rows to its Table after S. No. 13: "14. Supplies by steel sector" and "15. Supplies by edible oil sector."
- **The Table lists exclusions**, by supply type or sector, from further tax.

**What it does NOT show:**
- The Table's S. No. 1–13, so whether Third Schedule goods are on it.
- Any change after 2021.
- That SRO 648 is in force at 30-06-2026.

**Same file, also seen:** SRO 1222(I)/2021 sets the extra tax on electricity and gas for unregistered industrial and commercial users, under s.3(5). That is not part of the S2 scope.
