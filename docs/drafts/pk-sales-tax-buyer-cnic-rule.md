# PK sales tax: buyer CNIC/NTN on invoices to unregistered buyers (research, 2026-12-04)

Researched from FBR's own texts (lead's research agent; "always check the sources first", Jabran 2026-12-04). FBR consolidations are marked not for court use; the Gazette Finance Acts are binding and were not checked.

## Sources read (primary)
- Sales Tax Act 1990, FBR consolidation up to 30.06.2026: https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf
- The same, up to 15.01.2022 (history): https://download1.fbr.gov.pk/Docs/20221281213957840SalesTaxAct,1990withIndexupdatedupto15.01.2022.pdf
- Sales Tax Rules 2006, consolidation up to 31.07.2026: https://download1.fbr.gov.pk/Docs/202691810951482SalesTaxRules.pdf
- FBR Digital Invoicing API, PRAL technical documentation v1.12: https://download1.fbr.gov.pk/Docs/20257301172130815TechnicalDocumentationforDIAPIV1.12.pdf
- SRO 709(I)/2025, 22 Apr 2025: https://download1.fbr.gov.pk/SROs/2025423124414622SRO709dated22April,2025.pdf
- FBR DI FAQ: https://fbr.gov.pk/faqs/173967/173969

## The rule today
- **STA s.23(1)(b), as substituted by Finance Act 2022:** a tax invoice shows the recipient's name, address and registration number. The **buyer's CNIC or NTN is required only when a manufacturer or importer supplies an unregistered distributor.** There is **no value threshold.**
- **STA s.8(1)(m):** input tax is disallowed pro rata on supplies to an unregistered distributor whose invoice lacks that CNIC/NTN.
- **Sales Tax Rules r.150R(13)** (Chapter XIV, SRO 69(I)/2025): the e-invoice lists the buyer's name, address and registration number. No CNIC rule for retail or e-invoices anywhere in the Rules.
- **FBR DI spec v1.12:** `buyerNTNCNIC` is "Required (Optional in case of Unregistered)", as a 13-digit CNIC or 7-digit NTN. `buyerRegistrationType`, buyer name, province and address are required for every buyer.
- **Further tax, STA s.3(1A):** 4 % on supplies to a buyer who is unregistered or not on the Active Taxpayers List (FA 2022, FA 2023). It turns on registration status, not on the CNIC.

## History (don't build)
- 1 Aug 2019 – 30 Jun 2022: the CNIC/NTN of any unregistered buyer was required. A retailer selling to an ordinary consumer was exempt up to Rs 50,000 (FA 2019), then Rs 100,000 (FA 2020), tax-inclusive. Card or digital payment was exempt from Jan 2022. Finance Act 2022 repealed it. The "Rs 50k/100k" figures in commentary come from this repealed rule.

## What the system enforces
1. **Seller is a manufacturer or importer, buyer is an unregistered distributor:** the buyer's CNIC (13) or NTN (7) is required on every invoice, with no threshold. Refuse the post when it is missing. It goes to DI `buyerNTNCNIC`.
2. **Every other unregistered buyer:** CNIC is optional at any value. Send it when known. Always send `buyerRegistrationType = Unregistered`, name, province and address.
3. **Registered buyers:** NTN/registration number required. Further tax at 4 % when the buyer is unregistered or not active (ATL).
4. **No Rs 50k/100k rule.**

## Open, for a Pakistani tax adviser to confirm (not to research)
- DI values for walk-in buyers with no name or address (the spec is silent).
- How DI codes the "unregistered distributor" type and its cut-off date (error 0030; the value list isn't in v1.12).
- The current integration schedule after SRO 709(I)/2025 (SRO 1413(I)/2025 and 1852(I)/2025 were seen only in secondary sources).
- Provincial sales tax on services (PRA, SRB, KPRA, BRA) and Income Tax Ordinance CNIC rules: out of this scope.
