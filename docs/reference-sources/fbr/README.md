# FBR (Pakistan) reference copies

Official texts from the Federal Board of Revenue's own download server, kept so both leads can look them up (Jabran
2026-12-18: "we can download the official sources and place for references"). Internal reference only; never shipped
in the product or a pack. Quote short excerpts with page numbers. Fetched 2026-12-18 by the new-Mac lead, all HTTP 200,
`application/pdf`. Text extraction on macOS: PDFKit (see `../bas/README.md`).

| File | What | Pages | URL | SHA-256 |
|---|---|---|---|---|
| `20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf` | Sales Tax Act 1990, consolidated "as amended up to 30th June, 2026" | 229 | `https://download1.fbr.gov.pk/Docs/20267171373418951SalesTaxAct1990updatedupto30.06.2026.pdf` | `97cfb09a7034b8a503987036526676ecc3133bc8aad7a106b91a327ae1dfd129` |
| `20267171373633512FEDAct2005updatedupto30-06-2026.pdf` | Federal Excise Act 2005, consolidated to 30-06-2026 (First Schedule pp 70–87) | 103 | `https://download1.fbr.gov.pk/Docs/20267171373633512FEDAct2005updatedupto30-06-2026.pdf` | `d43c2ce824b05fc1677466156fe88f1344cce68da5834bdd7dbe37e474f5c9b4` |
| `20257301172130815TechnicalDocumentationforDIAPIV1.12.pdf` | Digital Invoicing API technical documentation v1.12 (sale types p 46) | — | `https://download1.fbr.gov.pk/Docs/20257301172130815TechnicalDocumentationforDIAPIV1.12.pdf` | `7cb61c51f640c761fd223b5b271296664ed928c2e8a7454d72f75022101cf402` |
| `20219172293046818SRONOS.1222AND1223OF2021BOTHDATED17.09.2021.pdf` | SRO 1222(I)/2021 and 1223(I)/2021, both 17-09-2021 (1223 amends SRO 648(I)/2013's further-tax Table: rows 14 steel, 15 edible oil) | 2 | `https://download1.fbr.gov.pk/SROs/20219172293046818SRONOS.1222AND1223OF2021BOTHDATED17.09.2021.pdf` | `306e99602272fd10e42e4211c55888b0463319b334ed841fdd5fc56c0fc1bed3` |

## Where they are quoted

- `docs/agents/pack-inv/fbr-quotes-oldmac.md`: STA s.3(1), (1A) p 28, (2)(a), (2)(aa), s.4, s.7(1) p 37, s.13(1);
  Eighth Schedule serials 44, 56, 57 (pp 205–215); DI v1.12 sale types; SRO 1223(I)/2021.
- `docs/agents/pack-inv/fed-first-schedule-extract.md`: FED Act First Schedule Tables I, 1A, II, III and the Second
  Schedule.

## Not found on FBR

- SRO 648(I)/2013 (dated 9 July 2013; further-tax exclusions under the s.3(1A) proviso). No FBR-hosted copy found
  (old-Mac search 2026-12-18). Go-live gate: its full Table must be loaded and quoted before any PK customer goes live.
