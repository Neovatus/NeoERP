# PK practitioner questions: official-source check · 2026-12-04

Research only. This covers the open questions in `NeoERP-worktrees/payroll-p1/docs/agents/payroll-p1/pk-2026-1-sources.md`
§12, §14 and §15. Q2, Q7, Q8, Q16 are closed and Q17 was not in scope. D-numbers refer to that sheet's document list.
All dates checked: **2026-12-04**.

Rules followed: only official sources (statute, government, court, authority) count as an answer. A news or
wage-tracker page appears only as **UNVERIFIED (secondary: url)**. No PDF was fetched from the web. Local texts that
were already extracted were searched: the ITO 2001 (D1, FBR, amended up to 30 June 2026), the ITR 2002 (D7), the PAS
Sindh Acts (D8–D12) and the Ombudsman EOBI report (D13). These copies sit in the session scratchpad and were read only.

Reachability on 2026-12-04: these sites did not answer from this network: eobi.gov.pk, pessi.punjab.gov.pk,
labour.punjab.gov.pk, punjablaws.gov.pk, labour.kp.gov.pk, kpessi.gov.pk, beessi, sindhlaws.gov.pk,
pakistancode.gov.pk and fcc.gov.pk. supremecourt.gov.pk returned 403. These sites answered: lhr.sindh.gov.pk (curl
only; WebFetch failed TLS), sessi.gov.pk (pages are rendered by script, so no content), labour.balochistan.gov.pk,
ophrd.gov.pk and ictadministration.gov.pk (nothing on wages).

Status key: ANSWERED-OFFICIAL / PARTLY / UNVERIFIED / NOT FOUND / NEEDS PDF.

## Answers

| ID | Question in plain words | Status | Answer | Source + quote (≤15 words) + date | Changes the shipped pack reading? |
|---|---|---|---|---|---|
| Q1 | Should payroll always use the salaried table (Div. I para (2)), or must it know the employee's other income? | ANSWERED-OFFICIAL (statutory reading; practitioner to confirm) | s.149(2) computes the average rate as if the estimated **salary** were the employee's whole taxable income ("A is the tax … if … B were the employee's taxable income"). Salary is then 100 % of that income, above the 75 % test, so para (2) always applies to the s.149 deduction. Para (1) matters only at assessment. | D1 s.149(2), p. 315: "if the amount referred to in component B were the employee's taxable income"; para (2), p. 506: "exceeds seventy-five per cent of his taxable income" (2026-12-04) | No. It supports the shipped `PK.TAX.SALARY` (para 2) reading. |
| Q3 | May or must the employer count a previous employer's salary and tax in the s.149 estimate? | PARTLY | Tax side: s.149(1)(i) adjusts for "tax withheld from the employee under this Ordinance during the tax year", which is not limited to this employer, so previous-employer tax is covered "after obtaining documentary evidence". Income side: the estimate is "income … chargeable under the head 'Salary' for the tax year", also not limited to this employer, but the text does not say "must". Neither the ITR nor the FBR circulars (C2 2026-27, C1 2025-26) mention a previous employer. | D1 s.149(1), pp. 314–315: "tax withheld from the employee under this Ordinance during the tax year" (2026-12-04) | No change to the fields. The practitioner should confirm whether the declaration is mandatory (MUST) or optional (MAY). |
| Q4 | May the employer deduct Zakat in the s.149 estimate? | PARTLY | s.149(1) names only the "tax credit admissible under section 61 and 63". The Finance Act 2022 narrowed this from "62, 63 and 64" (footnote 9), and s.60 was never listed. s.60 is a deductible allowance under s.9, applied when computing taxable income. s.151 (profit on debt) states a Zakat reduction expressly, and s.149 does not. On the text, reading 2 (Zakat is claimed in the return only) is the stronger one. No FBR statement either way was found. | D1 s.149(1), p. 314: "tax credit admissible under section 61 [and 63]"; s.60(1), p. 118: "deductible allowance for the amount of any Zakat paid" (2026-12-04) | Possibly the `ZAKAT` tax-card row: if the pack applies reading 1 (the employer deducts), the statute text leans against it. The practitioner decides. |
| Q5 | Which adjustable withholding taxes the employee paid elsewhere (vehicle, electricity, phone) can the employer credit under s.149(1)? | ANSWERED-OFFICIAL (statute; FBR TY2027 card silent, 2026-12-05) | Adjustable for an individual: s.236 (telephone/internet, by s.168(2); not final under s.168(3)), s.231B, s.234, s.236K, s.231AB, and s.236C unless the property was bought and sold in the same tax year (then minimum tax). s.235 electricity (non-company): tax on bills up to Rs 360,000 a year is minimum tax with no refund; only tax on the monthly bill above Rs 30,000 is adjustable. ATL domestic consumers are not charged under s.235. The FBR TY2027 WHT card has no adjustable/minimum/final column. See "FBR withholding card findings (Q5)". | D1 s.231B(5): "The advance tax collected under this section shall be adjustable"; s.235(4)(b): "tax collected on monthly bill over and above thirty thousand rupees … adjustable" (2026-12-04); s.168(2), s.234(5), s.236C(2), s.236K(2), s.231AB(1) (2026-12-05) | Yes. `WHT_ADJUSTABLE` needs a per-section list, the electricity rule (above Rs 30,000 a month only, individuals) and the s.236C same-year exclusion. |
| Q6 | Does s.219 rounding apply to each monthly deduction or only to the annual tax, and how are contributions rounded? | PARTLY (tax) / NOT FOUND (contributions) | s.219 applies "in the determination of any amount of tax … payable under this Ordinance". On its words this covers each s.149 deduction, not only the annual figure: under 50 paisa is dropped, 50 paisa or more counts as one rupee. No rounding rule was found in the EOBI, SEOBI or SESSI texts read (D8–D11, D13). | D1 s.219, p. 471: "fractions of a rupee less than fifty paisa shall be disregarded" (2026-12-04) | No for tax: the shipped ANNUAL and LINE rows both fit, but LINE (each deduction) has the textual support. Contributions stay a design row. |
| Q9 | s.165 statements need each payee's CNIC/NTN. Where does P4 get it? | ANSWERED-OFFICIAL (legal part); design for storage | s.165(1)(a) requires "name, Computerized National Identity Card Number, National Tax Number and address" of each payee, in a quarterly statement. s.165(2) due dates: 20 Apr, 20 Jul, 20 Oct, 20 Jan. A statement is due even when no tax was deducted (first proviso). Where to store the ID is a NeoERP design question (HR sensitive block), not a legal one. | D1 s.165(1)(a), p. 349: "Computerized National Identity Card Number, National Tax Number"; s.165(2)(a): "on or before the 20th day of April" (2026-12-04) | Partly. It confirms the s.165 cadence row (quarterly, 20th). The "return cadence" row can be filled from s.165(2). P4 needs a CNIC/NTN source; P1 tax cards stay ID-free (L7). |
| Q15 | Can the employer withhold arrears at prior-year rates (s.12(7)), or is that only the employee's election? | ANSWERED-OFFICIAL | Only the employee's election. "The employee may, by notice in writing to the Commissioner, elect …". s.12(8) sets the deadline: the due date of the return "or employer certificate". The employer has no power to apply prior-year rates. | D1 s.12(7), p. 51: "the employee may, by notice in writing to the Commissioner, elect" (2026-12-04) | No. It confirms the pk-07 reading (arrears election is informational). |
| Q10 / B1 | EOBI: which text is in force after Soneri Bank (SHC), was it appealed or re-enacted, and what are the rate, base, coverage, minimum wage, age, proration and due date? | PARTLY + UNVERIFIED | **Official (OP&HRD, the parent ministry):** employer 5 %, employee 1 %; base "six percent of minimum wages as notified by the Federal Government"; coverage "ten or more employees"; pension age 60 men / 55 women; contribution "payable every month". **Minimum-wage amount for EOBI:** no official figure found for 2025-26 or 2026-27. **Court status:** not found on any official site (SC 403, FCC unreachable). D13 says the SHC order (3/10/2012) made the Finance Act amendments ultra vires. **Due date / proration:** not found; D13 notes a Rule 4 surcharge of 2 % a month on late payment, without the day. | ophrd.gov.pk EOBI page: "six percent of minimum wages as notified by the Federal Government"; "ten or more employees is mandatory to be registered" (2026-12-04). UNVERIFIED (secondary): Supreme Court, 10 Nov 2016 (WWF v. East Pakistan Chrome Tannery), held that the Finance Act money-bill amendments of 2006/2008 were unlawful, the levy being a fee (https://www.brecorder.com/news/amp/4451129, https://thenews.com.pk/print/165447-SC-verdict-puts-EOBI-WWF-in-a-quandary). Dawn 25 Jul 2025 reports an SC (Mar 2021) view that contributions follow the prevailing minimum wage, while LHC/IHC/PHC hold 6 % of Rs 3,000, SHC/BHC hold 6 % of the minimum wage, and employers' SC appeals are pending (https://www.dawn.com/news/1926471). The federal minimum wage was not raised in 2025-26 (same Dawn piece; Rs 37,000 implied). ICT/federal Rs 40,700 from 1 Jul 2026, notified 19 Aug 2026 (https://wageindicator.org/ai/work/minimum-wage/updates/2026/minimum-wage-increased-in-islamabad-pakistan-from-01-july-2026-august-20-2026/) | Not yet. The official page supports the **shipped** 10 / 5 % / 1 % / minimum-wage-base / 60-55 rows (and it postdates the Finance Act changes). The base **amount** (`PK.MIN_WAGE.EOBI`) is still unread. If the secondary reports hold, it is Rs 37,000 for 2025-26 and Rs 40,700 from 1 Jul 2026. The split court position (Rs 3,000 base in Punjab/ICT/KP courts) is a real risk the practitioner must rule on. |
| Q11 / B4 | Sindh: SEOBI or EOBI? SEOBI base? SESSI base and coverage? Sindh minimum wage 2025-26? | PARTLY (2026-12-05: 2026-27 category wages ANSWERED-OFFICIAL from P8, see PDF findings) | **SESSI coverage:** answered. The 2018 amendment says a worker above the upper wage limit does **not** drop out: "shall not cease to be an employee", and contributions are not payable on wages above the upper limit. **SESSI base:** the LHR page says "@ 6% on Minimum Wage"; the 2018 amendment (s.20 proviso) ties the rate to the minimum wage "prevailing at the time" and fixes the Self-Assessment Scheme at "six percent of the lower wage limit". Both support the minimum-wage reading. **SEOBI vs EOBI:** no official statement found. **Sindh minimum wage 2025-26:** not on the LHR notification list. The list shows 2026-27 unskilled Rs 43,000 (posted 17 Aug 2026; D5), then nothing between 2023 and 2026. | lhr.sindh.gov.pk SESSI page: "Collection of Social Security Contributions @ 6% on Minimum Wage from Employers" (2026-12-04); D11 s.2(9)(e): "an employee shall not cease to be an employee for the reason" (2026-12-04); lhr.sindh.gov.pk/notifications?show=notification, item 3, posted 17 Aug 2026 (2026-12-04). UNVERIFIED (secondary): Sindh Rs 40,000 from 1 Jul 2025 under the Sindh Minimum Wages Act 2015 (https://www.brecorder.com/news/amp/40375416, https://profit.pakistantoday.com.pk/2025/07/31/sindh-govt-sets-new-minimum-wage-for-workers-effective-july-2025/) | Yes, a small one. `PK.SESSI.COVERAGE_LIMIT` reading 1 (no drop-out) is now official, so contested point 8 (coverage half) closes. The SESSI base leans to the minimum wage (it could be either "min wage" or "actual capped"; the 2018 text supports the min-wage figure). `PK.MIN_WAGE.PK-SD` 2025-26 stays unread (B4). |
| Q12 / B2 / B3 | Punjab: PESSI rate, base, ceiling, coverage; Punjab minimum wage 2025-26 and 2026-27? | UNVERIFIED | No official Punjab site answered. Secondary: the Punjab LHR department gazette-notified a PESSI monthly **wage ceiling equal to the Rs 40,000 minimum wage** under s.2(8)(f) and s.20 of the 1965 Ordinance. The PESSI Commissioner said "once covered, always covered", and contributions continue above that wage (Dawn, 9 Mar 2026). Punjab minimum wage Rs 40,000 for 26 days, notified Sep 2025 (from 1 Jul 2025). 2026-27: reported as kept at Rs 40,000; no notification found. PESSI rate: not found. | UNVERIFIED (secondary: https://www.dawn.com/news/1979914, https://www.dawn.com/news/1940817, https://wageindicator.org/en-pk/work-in-pakistan/minimum-wage) | Would change B2 and B3 once verified: `PK.PESSI.WAGE_CEILING` = minimum wage (Rs 40,000), coverage = no drop-out, `PK.MIN_WAGE.PK-PB` = Rs 40,000 from 2025-07-01. The rate is still missing. Do not load from secondary sources. |
| Q13 / B5 (Sindh) | Sindh: pay-day, overtime, notice pay, leave encashment, gratuity, sick pay | PARTLY (all but sick pay answered) | From the Sindh Terms of Employment (Standing Orders) Act 2015 (D12): **pay-day** by the 7th day after the wage period (≤1,000 workers) or the 10th (>1,000), SO 10(2). **Overtime** in commercial establishments beyond 9 h a day or 48 h a week is paid at "twice the normal rate", SO 10(3). **Notice pay**, permanent workers only: one month's notice, or one month's wages "calculated on the basis of average wages earned … during the last three months"; temporary workers, probationers, badli and contract workers get none, SO 16(1)–(2). **Leave encashment**: unavailed leave is paid with final dues "before the expiry of the second working day", SO 16(4). **Gratuity**: one month's wages per completed year or part over six months, SO 16(6). The proviso says **no gratuity** for periods when an employer PF exists with an employer contribution ≥ the worker's. **Sick leave**: SO 9(1)(a) refers to Chapter IV-A of the Factories Act 1934. The rate is not in D12. SESSI sickness benefit is "at such rate as may be" set by regulations (Act VI s.36), not read. | D12 (PAS Sindh Act XI of 2016, local copy) SO 10(3): "the wage twice the normal rate of wage admissible to him"; SO 16(1): "One month's wages calculated on the basis of average wages" (2026-12-04) | **Yes.** These PK-SD rows can be filled from D12 (already an official text): overtime 200 % (commercial, >9 h/48 h), notice pay (permanent only, three-month average), leave encashment (with final pay), pay-day (7/10 days). The **PK-SD gratuity row** needs the PF-exemption proviso. Sick pay stays unread. |
| Q13 / B5 (Punjab) | Punjab: the same items | NOT FOUND | punjablaws.gov.pk and labour.punjab.gov.pk did not answer. Secondary pointers only: the 1968 Standing Orders Ordinance as adapted by Punjab (2012 amendment); the Punjab Industrial Establishments (Holidays, Casual and Sick Leave) Act 1965; the Punjab Shops and Establishments Ordinance 1969. | UNVERIFIED (secondary: https://wageindicator.org/en-pk/work-in-pakistan/labour-law/social-security/gratuity-law-in-pakistan) | No (stays "not read"). |
| Q14 | KP, Balochistan, Islamabad: minimum wages and social security schemes | UNVERIFIED (PARTLY for scheme names; 2026-12-05: Balochistan PARTLY, BESSI structure from P16, P15 has no amount; see PDF findings) | **KP:** Rs 40,000 notified Sep 2025; 2026-27 Rs 45,000 proposed in the June 2026 budget, notification not confirmed. **Balochistan:** no notification found. The official labour site lists "Balochistan Minimum Wages Rules 2025" (PDF) and names a "Commissioner BESSI" (scheme: BESSI). **ICT:** Rs 40,700 from 1 Jul 2026, notified 19 Aug 2026 (secondary). The ICT social-security scheme was not found. | labour.balochistan.gov.pk/labor-laws-regulations/: "Balochistan Minimum Wages Rules 2025" (2026-12-04). UNVERIFIED (secondary: https://profit.pakistantoday.com.pk/2025/09/10/kp-govt-notifies-rs40000-minimum-monthly-wage-for-workers, https://propakistani.pk/2026/06/19/kp-govt-increases-minimum-wage-to-rs-45000-per-month/, https://wageindicator.org/ai/work/minimum-wage/updates/2026/minimum-wage-increased-in-islamabad-pakistan-from-01-july-2026-august-20-2026/) | No. The PK-KP/BA/IS region rows stay unread. |
| §12.9 | SEOBI base: the 1961 Ordinance notification or the Sindh 2015 Act notification? | NOT FOUND | No official text resolves this beyond D9. The SESSI 2018 amendment did replace "Minimum Wages Ordinance, 1961" with the Sindh Minimum Wages Act 2015 for SESSI (D11 s.2(32)). That shows the legislature's pattern, not the SEOBI rule. | D11 s.2(32): "for the words … 'Minimum Wages Ordinance, 1961' … 'Sindh Minimum Wages Act, 2015'" (2026-12-04) | No. |

## PDFs needed (not fetched; the lead asks Jabran before any download)

| # | Title | URL (if known) | Why |
|---|---|---|---|
| P1 | Employees' Old-Age Benefits Act 1976, current text | pakistancode.gov.pk (unreachable; no URL) | Q10: the in-force s.9 / s.9B text after the court rulings |
| P2 | EOBI (Contribution) Rules | eobi.gov.pk (unreachable) | Q10: payment due date, proration |
| P3 | Supreme Court judgment, WWF v. East Pakistan Chrome Tannery (10 Nov 2016) and connected EOBI appeals | supremecourt.gov.pk (403) | Q10: was Soneri Bank upheld? Which EOBI text survives? |
| P4 | Supreme Court judgment, Mar 2021 (social security / EOBI minimum-wage base), name unknown | supremecourt.gov.pk | Q10: the base (minimum wage vs Rs 3,000) |
| P5 | SHC judgment, Soneri Bank v. EOBI (3 Oct 2012, 2013 PLC 134) | caselaw.shc.gov.pk (file links found by search; not opened) | Q10/Q11: the exact operative order |
| P6 | Federal minimum-wage notification for EOBI / ICT, 19 Aug 2026 (Rs 40,700) and the 2025-26 position | ophrd.gov.pk or the ICT gazette (no URL found) | B1: `PK.MIN_WAGE.EOBI` |
| P7 | Sindh minimum wage notification 2025-26 (Rs 40,000, Jul 2025) | Sindh Gazette (not on lhr.sindh.gov.pk) | B4 |
| P8 | Sindh LHR notification, skilled / semi-skilled / highly skilled, 17 Aug 2026 | https://lhr.sindh.gov.pk/storage/notification/0iEj67Lb1ahRdATsc5mkuLtnGNQDmcJJ7kpevyZS.pdf | Other wage categories for 2026-27 |
| P9 | Sindh Factories Act 2015 and Sindh Payment of Wages Act 2015 | pas.gov.pk uploads/acts (number not found) | Q13: sick leave rate, pay-day under the Sindh Acts (D5 cond. iv/xvi) |
| P10 | SESSI regulations on sickness benefit rate | sessi.gov.pk acts page (script-rendered) | Q13: Sindh sick pay |
| P11 | Punjab minimum wage notifications, Sep 2025 and 2026-27 | Punjab Gazette / labour.punjab.gov.pk (unreachable) | B3 |
| P12 | Punjab PESSI wage-ceiling notification (s.2(8)(f), s.20), 2026, and the PESSI contribution-rate notification | pessi.punjab.gov.pk (unreachable) | B2 |
| P13 | Punjab Standing Orders law (1968 Ordinance as amended by Punjab 2012); Punjab Industrial Establishments (Holidays, Casual and Sick Leave) Act 1965; Punjab Shops and Establishments Ordinance 1969 | punjablaws.gov.pk (unreachable) | B5: Punjab gratuity, notice, sick pay, overtime |
| P14 | KP minimum wage notifications (Sep 2025; 2026-27) and the KPESSI rate | labour.kp.gov.pk (unreachable) | Q14 |
| P15 | Balochistan Minimum Wages Rules 2025 | https://labour.balochistan.gov.pk/wp-content/uploads/2026/11/Balochistan-Minimum-Wages-Rules-2025.pdf | Q14 |
| P16 | Balochistan Provincial Employees' Social Security Ordinance 1965 (provincial copy) | https://balochistan.gov.pk/wp-content/uploads/2024/10/Provincial-Employee-social-security-ordinance-1965.pdf | Q14: BESSI rate and base |

## Still for the practitioner

1. **Q10 EOBI base and court position.** The official ministry page says 6 % of the federally notified minimum wage and
   10+ employees. Secondary reports say that the LHC, IHC and PHC hold 6 % of Rs 3,000, that SC appeals are pending,
   and that EOBI's minimum-wage figure is unconfirmed. This decides every EOBI line for Punjab/ICT/KP employers.
2. **Q4 Zakat.** The text leans to "return only". Confirm before any employer deduction ships.
3. **Q3 previous employer.** The text allows the credit with evidence. Is counting a previous employer's salary
   mandatory, or only on declaration?
4. **Q5 adjustable WHT (narrowed, 2026-12-05).** The statute settles the list (see the Q5 card findings). Left to
   confirm: practice for s.235 between the annual Rs 360,000 and the monthly Rs 30,000 tests, and what evidence
   employers accept for s.236 mobile/internet tax.
5. **Q6 rounding.** s.219 reads per deduction. Confirm the practice, and give a rule for contributions (none found).
6. **Q11 SEOBI vs EOBI** for Sindh employers, and the SEOBI base notification (§12.9).
7. **Q12 Punjab PESSI rate**, and confirmation of the 2026 ceiling notification and the Rs 40,000 minimum wages.
8. **Q13 sick pay** (Sindh and Punjab), and the Punjab gratuity / notice / overtime rules.
9. **Q14 KP 2026-27** (was Rs 45,000 notified?), the Balochistan wage amount (P15 is procedure only), the BESSI rate,
   current ceiling and due date (not in the 1965 text, P16), and the ICT social-security scheme.
10. **Q17** (out of scope here): how to correct runs already approved after the retroactive Sindh 2026-27 wage.
   P8 confirms the retroactive effect (17 Aug 2026 notice, effective 1 Jul 2026) and gives no arrears rule.
11. **Sindh Schedule-A** (P8): has the occupational classification for semi-skilled / skilled / highly skilled been notified?

## PDF findings (P8, P15, P16), 2026-12-05

Jabran approved the three downloads. The PDFs were read with the Read tool only (P8 is a signed scan, P15 and P16 are
text PDFs); nothing in their folders was run. Page numbers are PDF pages. Quotes are ≤15 words.

### P8: Sindh minimum wages, semi-skilled / skilled / highly skilled, 2026-27

URL: https://lhr.sindh.gov.pk/storage/notification/0iEj67Lb1ahRdATsc5mkuLtnGNQDmcJJ7kpevyZS.pdf (4 pages, signed and stamped).

| Fact | Value | Page | Quote (≤15 words) |
|---|---|---|---|
| Issuer, number, date | Govt of Sindh, LHR Dept, No. SO(L-II)/13-3/2016-II, Karachi, 17 Aug 2026; signed by the Secretary | 1, 4 | "No. SO(L-II)/13-3/2016-II … Karachi, dated 17th August 2026" |
| Legal basis | s.6(1)(a) Sindh Minimum Wages Act 2015; Board recommendation; Gazette publication 6 Jul 2026 (Rule 19, 2021 Rules) | 1 | "published in the Official Gazette dated 06th July, 2026" |
| Effective date | **1 Jul 2026** (retroactive: notified ~7 weeks later) | 1 | "with effect from 1st July, 2026" |
| Semi-skilled | **Rs 44,484 per month** | 1 | "Semi-Skilled Worker Rs. 44,484/-" |
| Skilled | **Rs 53,350 per month** | 1 | "Skilled Worker Rs. 53,350/-" |
| Highly skilled | **Rs 55,626 per month** | 1 | "Highly Skilled Worker Rs. 55,626/-" |
| Increase | up to 7.5 % over the previous rates | 1 | "an increase of up to seven and a half per cent (7.5%)" |
| Daily / hourly figures | **none given**; only monthly. Wages are "calculated on the basis of an eight-hour working day" (cond. ii). A daily rate would be a derived figure, not an official one. | 1, 2 | "calculated on the basis of an eight-hour working day" |
| Unskilled | **not included** (this notification covers only the three categories). Unskilled stays the separate D5 notification (Rs 43,000 / Rs 1,654 per day / Rs 207 per hour, from 1 Jul 2026). | 1 | "minimum rates of wages for semi-skilled, skilled and highly skilled workers" |
| Scope | Workers in the **60 listed industries** throughout Sindh, all categories (permanent, probationary, temporary, piece-rated, contract, casual …) | 2 | "apply to all workers employed in the above-mentioned industries" |
| Pending Schedule-A | The occupational classification (which job is which category) was still to be notified within one month. **UNVERIFIED** whether Schedule-A has been issued. Where an occupation is missing, the employer picks the most analogous category (cond. iii). | 1, 2, 4 | "notified within one (01) month from the date of publication" |
| What counts toward the floor | Only notified basic pay and statutory allowances; variable pay, attendance bonus, incentives, non-statutory allowances do not count (cond. vii, viii) | 3 | "shall include only the notified basic pay and statutory allowances" |
| Other conditions | Floor, not maximum (v); equal pay men/women (x); existing benefits incl. EOBI and social security not set off (xi); higher wages not reduced (xii); records per 2021 Rules (xiii); **pay by cross cheque or bank transfer** for registered establishments (xiv) | 3 | "payment of wages through cross cheque or bank transfer" |
| Retroactivity / arrears | The text sets the 1 Jul 2026 effective date but says **nothing** about how arrears for Jul–Aug 2026 are paid or when. **UNVERIFIED** (Q17 stays open). | 1 | — |
| Oddity | The table header reads "Proposed Minimum Wage (Per Month)" although the operative paragraph "declare[s]" the rates. Read as declared rates; the practitioner may confirm. | 1 | "Proposed Minimum Wage (Per Month)" |

### P15: Balochistan Minimum Wages Rules 2025

URL: https://labour.balochistan.gov.pk/wp-content/uploads/2026/11/Balochistan-Minimum-Wages-Rules-2025.pdf (13 pages).

| Fact | Value | Page | Quote (≤15 words) |
|---|---|---|---|
| Amount fixed? | **No.** Procedure only; no wage amount and no effective date of any rate anywhere in the 13 pages. | 1–13 | — |
| Status of this copy | Unnumbered and undated ("Dated Quetta the ____, 2025"; the copy block says "____, 2022"); headed "To be published in the extra ordinary issue". Read it as a draft/unsigned copy. **UNVERIFIED** whether and when it was gazetted. | 1, 8 | "TO BE PUBLISHED IN THE EXTRA ORDINARY ISSUE OF BALOCHISTAN GAZETTEE" |
| Parent law | Balochistan Minimum Wages Act 2021 (Act X of 2021), s.16 | 1 | "Balochistan Minimum Wages Act, 2021 (Act X of 2021)" |
| Who sets the wage | Government refers to the Minimum Wages Board (s.4/5); the Board publishes proposals in the Gazette for 30 days of objections, then recommends; Government declares (s.6) | 4 | "publish the proposed minimum rates of wages … in the Official Gazette" |
| Rest-day work | Pay at double the minimum rate, or a substitute rest day within six days (r.13(4)(d)) | 5 | "pay the worker at a rate double the minimum rate" |
| Records | Wage register Form-B, wage slip Form-C to every worker; keep three years (r.18) | 6 | "preserved by the employer for at least three years" |
| Annual return | Form-D to the Director General Labour by 31 January (r.19) | 6 | "Annual Returns at the end of calendar year by 31st January" |
| Repeal | West Pakistan Minimum Wages Rules 1962 repealed for Balochistan (r.24) | 8 | "hereby repealed to the extent of the Balochistan Province" |

So the Balochistan **amount** still needs the Government of Balochistan's s.6 notification under the 2021 Act (not found).

### P16: Provincial Employees' Social Security Ordinance 1965 (Balochistan Government copy)

URL: https://balochistan.gov.pk/wp-content/uploads/2024/10/Provincial-Employee-social-security-ordinance-1965.pdf
(the reader returned 43 PDF pages; the Ordinance text ends with s.82 on p.42, so all needed sections were read).

The copy carries amendments only up to Federal Ordinance CIV of 2002, plus footnotes to 1993 Balochistan rules and
1995 regulations. It shows **no Balochistan amendment after 2002**. Any later Balochistan amendment, rate notification
or ceiling notification is not in this text. **UNVERIFIED** whether a later Balochistan law replaces it.

| Fact | Value | Page | Quote (≤15 words) |
|---|---|---|---|
| Contribution rate | **Not in the text.** Set "as may be prescribed", i.e. by rules (footnote: Provincial Employees' Social Security (Contributions) Rules 1993, Notification 2807-3006, 25-7-1993) and later notifications. Rate **UNVERIFIED**. | 16, 38 | "at such times, at such rate and subject to such conditions as may be prescribed" |
| Who pays | **Employer only.** The employer may not deduct it from wages or recover it (s.20(3)); deducting is an offence (s.66(1)(c)). Exception: the self-assessment scheme (below). | 17, 35 | "shall not be entitled, to deduct his own share of contribution" |
| Base ("wages") | Remuneration in cash or kind, **not less than** the minimum-wage remuneration; includes DA/cost-of-living and paid leave; **excludes** overtime, special-expense payments, gratuity on discharge, bonus (s.2(30)). The minimum-wage reference is still to the 1961 Ordinance in this copy. | 11 | "not being less than remuneration based on the minimum rates of wage" |
| Contribution ceiling | No contribution on wages above **Rs 200/day or Rs 5,000/month** (s.20(1) proviso, 2002 text). Clearly out of date; the current Balochistan figure would be in a s.71 notification. **UNVERIFIED** current ceiling. | 16 | "in excess of two hundred rupees per day or five thousand rupees per month" |
| Coverage limit | s.2(8)(f) excludes persons on wages above Rs 5,000/month at entry, but the proviso keeps an existing employee covered above it ("once covered, always covered", same as Sindh 2018). Current entry limit **UNVERIFIED**. | 8–9 | "shall not cease to be an employee for the reason that his monthly wages exceed" |
| Applicability | Applies only to areas, classes, industries or establishments notified by Government (s.1(3)) | 6–7 | "shall apply only to such areas, classes of persons, industries or establishments" |
| Due date | **Not in the text.** "At such times … as may be prescribed" (rules). Late payment raises the amount by a prescribed percentage, capped at 50 %, not passed to employees (s.23). Due date **UNVERIFIED**. | 16, 19 | "in no case shall such increase exceed fifty per centum" |
| Self-assessment scheme | Optional fixed amount per secured employee per month: s.20-A(1) says **Rs 210**, s.2(25a) says Rs 110 (the copy contradicts itself); employee pays **Rs 20/month** through the employer (s.20-A(3)). 2001/2002 figures; current status **UNVERIFIED**. | 10, 17–18 | "a contribution of two hundred ten rupees per month per secured employee" |
| Annual review | The Governing Body reviews wage limits and rates each January; Government notifies changes (s.71) | 36–37 | "In January of each year, the Governing Body shall review the wage limits" |

**Conclusion for BESSI:** the 1965 text settles the **structure** (employer-only, minimum-wage floor on the base,
overtime/bonus excluded, ceiling exists, no drop-out once covered) but **not the numbers**: the rate, the current
ceiling and the due date are set by rules and notifications not in this text. The same 1965 Ordinance is the parent law
of PESSI (Punjab), so the structure reading also supports Q12, but not the Punjab numbers.

### Effect on the questions and the pack (no pack or code edited)

- **Q11 (Sindh):** the 2026-27 category wages are now official (P8). The 2025-26 Sindh figure (B4) and SEOBI vs EOBI stay open.
- **Q12 (Punjab):** P8 does not touch Punjab. P16 supports only the PESSI structure (employer-only, ceiling, no drop-out) from the shared 1965 text. Status unchanged (UNVERIFIED).
- **Q14 (Balochistan):** PARTLY. BESSI structure answered from the official text; rate, current ceiling, due date and the Balochistan minimum wage amount still open.
- **Q17:** P8 confirms the retroactive effect (notified 17 Aug, effective 1 Jul 2026) but gives no arrears rule.

Pack rows a payroll slice could now fill (official, from P8):
- New category rows next to `PK.MIN_WAGE.PK-SD` (today the unskilled row): semi-skilled Rs 44,484, skilled Rs 53,350,
  highly skilled Rs 55,626 per month, valid from 2026-07-01, scope = the 60 listed industries. Monthly only: no
  official per-day or per-hour figures. The mapping of jobs to categories waits for Schedule-A (UNVERIFIED if issued).
- The minimum-wage check should count only basic pay + statutory allowances (cond. vii/viii), the same rule as D5 cond. (xiii).
- `PK.BESSI` (structure only, from P16): employer-only, base floor = minimum wage, overtime/bonus/gratuity excluded,
  ceiling exists, no drop-out once covered. Rate, ceiling amount and due date must stay "not read".
- No row can be filled from P15 (no amount).

## FBR withholding card findings (Q5), 2026-12-05

Jabran approved this one download. The PDF was read with the Read tool only; nothing in its folder was run.

- Card page (official, read 2026-12-05): https://fbr.gov.pk/withholding-taxes-rate-card/174298/174301 lists it as the
  current card, "Withholding Tax Rate Card for Tax Year 2027", updated up to 30-06-2026 as per Finance Act 2026.
- PDF: https://download1.fbr.gov.pk/Docs/202681113864992WithholdingTaxRatesCard2027.pdf (18 pages). It covers
  **tax year 2027 (FY 2026-27)**. Header: "UPDATED UP TO JUNE 30, 2026 AS PER FINANCE ACT, 2026" (p. 1).
- The page also offers an XLSX of the same card (not downloaded):
  https://download1.fbr.gov.pk/Docs/2026811148258398WithholdingTaxRatesCard2027.xlsx

**Main finding: the TY2027 card does not answer Q5 by itself.** Its columns are Section, Ancillary Information A/B,
ATL rate, Non-ATL rate and Reference for Rates. Unlike older FBR "Withholding Tax Regime" cards, it has **no
"nature of tax" (adjustable / minimum / final) column**. Its own disclaimer says the statute prevails (every page).
So the adjustability column below comes from the **ITO 2001 text (D1, amended up to 30 June 2026)**, already
extracted locally, and the card gives only the TY2027 rates and who is charged. ITO pages are the printed page numbers
(the same numbering as the earlier rows: s.149(1) = p. 314).

General rule (ITO): s.168(2) gives a tax credit for any tax collected under Chapter XII (which holds ss.231AB–236Z),
unless s.168(3) lists it as final tax. s.168(3) lists only s.152(1E), s.152A(2), s.154A(2), s.156(3), s.156A(2) and
s.236Z(7). None of the sections below is on that list (pp. 357–359). s.149(1) lets the employer adjust "tax withheld
from employee under other heads … after obtaining documentary evidence" (p. 314).

| Section | Card TY2027 (rate, page) | Adjustable for an individual / salaried person? | Threshold or condition | ITO page + quote (≤15 words) |
|---|---|---|---|---|
| s.235 electricity (domestic) | Non-ATL domestic: Rs 0 if monthly bill < Rs 25,000; **7.5 %** if ≥ Rs 25,000 (card pp. 15–16). No ATL domestic row. | **Partly.** Tax up to Rs 360,000 of bills a year is **minimum tax, no refund**; only tax on the monthly bill **above Rs 30,000** is adjustable. Companies: fully adjustable. | **ATL domestic consumers are not charged at all** (s.235(1) proviso, p. 479), so for an ATL employee there is normally nothing to credit. Commercial/industrial bills (card p. 15) follow the same s.235(4). | p. 480: "monthly bill over and above thirty thousand rupees per month shall be adjustable"; p. 479: "shall not apply to a domestic consumer … on the Active Taxpayers' List" |
| s.236 telephone / mobile / internet | Landline: 10 % of the bill above Rs 1,000; mobile, internet, prepaid cards: **15 %** of the bill or price; no ATL/non-ATL split (card p. 16) | **Yes, adjustable** by the general rule: s.236 has no adjustability or final-tax clause of its own, and it is not in s.168(3). | None in the section. Evidence: bills or the operator's certificate. | p. 481 (s.236 has no such clause); p. 357, s.168(2): "the person shall be allowed a tax credit for that tax" |
| s.231B motor vehicle registration / purchase / transfer | (1),(3): 0.5 %–12 % of value ATL, 1.5 %–36 % non-ATL by cc; (2) transfer: Rs 5,000–62,500 ATL; (2A) pre-registration resale: Rs 100,000–400,000 ATL (card pp. 11–13, endnotes p. 18) | **Yes, adjustable.** | (2) not collected after 5 years from first registration; (2) amount falls 10 % a year (endnote 2, card p. 18). | p. 474: "The advance tax collected under this section shall be adjustable" |
| s.234 motor vehicle token tax (private cars) | By engine cc: Rs 800 (≤1000 cc) to Rs 10,000 (≥2000 cc) ATL; lump sum Rs 10,000–120,000 ATL; non-ATL double (card pp. 13–15) | **Yes, adjustable.** (The old "final tax" rule for goods-transport owners was replaced in 2013.) | Private cars: not collected after 10 years in Pakistan (s.234(2A)). | p. 478: "Advance tax collected under this section shall be adjustable." |
| s.236C property sale / transfer (seller) | **2.75 %** ATL, 11.5 % non-ATL, all value bands (card p. 16) | **Yes, adjustable**, except **minimum tax** if the property was bought and sold in the same tax year. | Same-year acquisition and disposal turns it into minimum tax. | p. 484: "shall be adjustable"; proviso: "acquired and disposed of within the same tax year … minimum tax" |
| s.236K property purchase (buyer) | **1.25 %** ATL; non-ATL 10.5 % / 14.5 % / 18.5 % by fair market value (card p. 17) | **Yes, adjustable.** | Non-resident POC/NICOP holders via FCVA/NRVA: special treatment (proviso). | p. 488: "The advance tax collected under sub-section (1) shall be adjustable" |
| s.231AB cash withdrawal | **Non-ATL only, 0.8 %**; ATL "-" (card p. 10) | **Yes, adjustable** ("advance adjustable tax"). | Charged only to persons not on the ATL. | p. 472: "deduct advance adjustable tax at the rate of 0.8% of the cash withdrawal" |

Other card rows a salaried person may meet: s.236Y (remittance abroad by card, 0.5 % ATL / 1 % non-ATL, card p. 17)
and s.236CB (functions, card p. 16). Their adjustability was **not checked** in the ITO text in this pass.

### Effect on Q5 and the pack (no pack or code edited)

- **Q5 status: ANSWERED-OFFICIAL (statute; the FBR card is silent on adjustability).** Adjustable for an individual:
  s.236, s.231B, s.234, s.236K, s.231AB, s.236C (except same-year buy-and-sell). Electricity s.235 is only partly
  adjustable for individuals (above Rs 30,000 a month), and ATL domestic consumers are not charged.
- **Pack row affected: `WHT_ADJUSTABLE`.** One flag per WHT type is not enough. It needs at least: a per-section list
  (235, 236, 231B, 234, 236C, 236K, 231AB); an electricity rule "only tax on the monthly bill above Rs 30,000 counts"
  (individual, s.235(4)(b)); and a s.236C exclusion when the property was bought and sold in the same tax year.
  Evidence must be on file before the credit is used (s.149(1)).
- If an older-style FBR card **with** a "nature of tax" column is wanted as a second source, the latest found is the
  TY2022 "Withholding Tax Regime" PDF (https://download1.fbr.gov.pk/Docs/20218151182834653202189138454560UPDATEDWHTRateCardupto30thJune2021.pdf).
  It is 4 years old. It is listed here, not downloaded.

## X (neither) EOBI/SEOBI age limit, 2026-12-04 (Jabran OK to download the 2018 Act)

Source read: Transgender Persons (Protection of Rights) Act 2018, Act XIII of 2018, Gazette of Pakistan Extraordinary,
24 May 2018 (https://na.gov.pk/uploads/documents/1614147088_465.pdf, downloaded 2026-12-04). The pakistancode.gov.pk
copy and eobi.gov.pk, ophrd.gov.pk (www), pessi/punjablaws/labour.kp/kpcode were unreachable again (TLS errors or timeouts).

| Point | Finding | Quote (≤15 words) |
|---|---|---|
| Pension or retirement age | **None.** The Act sets no pension, retirement or contribution age for any gender identity. | — |
| Employment benefits | s.9(3)(c): an employer may not deny or limit benefits on the ground of gender identity. | "denying the employee access, or limiting the employee's access … benefits associated with employment" |
| Only gender-split rule | s.7(3) inheritance: "neither" gets the average of a man's and a woman's share. Inheritance only; not a pension rule. | "average of two separate distributions for a man and a woman" |
| Court status (secondary, UNVERIFIED) | The Federal Shariat Court (19 May 2023) held s.2(f), s.2(n)(iii), s.3 and s.7 un-Islamic; appeals to the Shariat Appellate Bench are pending, and under Art. 203D(2) the judgment has no effect until they are decided. s.9 was not struck. | Dawn 1754516, Jurist 2023-05 |

**Lead decision (stays, now with sources):** X uses the EOBI general rule, age 60. The ministry page gives 60 as the
general rule and 55 only for women; the 2018 Act adds no age rule. Using the general rule is not a limit on benefits
by gender identity under s.9(3)(c). Status: **PARTLY** (official texts read, no X-specific rule exists). The practitioner
confirms how EOBI itself registers an X-CNIC insured person (EOB Act text and EOBI practice are not reachable from here).
