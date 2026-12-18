# BAS kontoplan 2026 (Sweden), reference copy

Kept so both leads can look up the Swedish standard chart without reaching bas.se (Jabran 2026-12-18: "download and
place so in future if needed we can look up").

| Field | Value |
|---|---|
| File | `BAS_kontoplan_2026_v2.pdf` (39 pages; the cover says "KONTOPLAN BAS 2026 v 1.1") |
| Source | `https://www.bas.se/wp-content/uploads/2026/04/BAS_kontoplan_2026_v2.pdf` (official BAS site) |
| Fetched | 2026-12-18 by the new-Mac lead, HTTP 200, `application/pdf`, 508 439 bytes |
| SHA-256 | `efcfa2ea9dd40e824ed0a5b9bf98be286a0f723129874abc262df0a301a6bfd6` |
| Rights | Published by BAS-intressenternas Förening. Internal reference only; never ship it in the product or a pack. Quote short excerpts with page numbers. |

Text extraction on macOS: PDFKit (`PDFDocument(url:).page(at:).string`); `pdftotext` is not installed.

## Excerpts used so far

**Group 14 "Lager, produkter i arbete och pågående arbeten", page 5** (for PACK-INV S3, the SE inventory write-down account):

- 1410 Lager av råvaror; 1419 Förändring av lager av råvaror
- 1440 Produkter i arbete; 1449 Förändring av produkter i arbete
- 1450 Lager av färdiga varor; 1459 Förändring av lager av färdiga varor
- 1460 Lager av handelsvaror; 1465 Lager av varor VMB; 1466 Nedskrivning av varor VMB; 1467 Lager av varor VMB förenklad;
  **1469 Förändring av lager av handelsvaror**
- 1490 Övriga lagertillgångar; 1491 Lager av värdepapper; 1492 Lager av fastigheter

Facts: 1469 exists in BAS 2026, named "Förändring av lager av handelsvaror" (change in inventory of trade goods). No
account in group 14 is named for obsolescence (inkurans); the only write-down account is 1466, which is for VMB (margin
scheme) goods only. 1490 is "other inventory assets", not a provision.
