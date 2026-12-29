# Sources of the reference tables

Every value in the CSV files of this directory was read in a document opened
on 2026-11-12, at the place given in the `location` column of its row. A row
is `verified` when its value was read in the document; `pending` when it was
not (the reason is in `location`). Only `verified` rows are shipped
(`data-raw/reference.R`). The maintainer checks the `pending` rows.

The md5 of each CSV is registered in `data-raw/MD5` and checked by
`tests/testthat/test-reference-data.R`. Changing a value means changing the
CSV, its row here if needed, and its md5, in the same commit.

The values were also compared with the parameter files of the original
analysis (`analisis_ENGIH2018`, `data/raw/` and `scripts/04_equivalente_adulto.R`):
every value used there agrees with the document.

## Documents

| Key | Document | Opened at |
|---|---|---|
| FAO/WHO/UNU 2004 | FAO. 2004. *Human energy requirements. Report of a Joint FAO/WHO/UNU Expert Consultation, Rome, 17–24 October 2001.* FAO Food and Nutrition Technical Report Series 1. | <https://www.fao.org/4/y5686e/y5686e00.htm> (chapters 3, 4 and 5: `y5686e05.htm`, `y5686e06.htm`, `y5686e07.htm`; chapters 6 and 7, `y5686e0a.htm` and `y5686e0b.htm`, opened 2026-11-16) |
| IOM 1998 | Institute of Medicine. 1998. *Dietary Reference Intakes for Thiamin, Riboflavin, Niacin, Vitamin B6, Folate, Vitamin B12, Pantothenic Acid, Biotin, and Choline.* Washington, DC: The National Academies Press. doi:10.17226/6015 | <https://nap.nationalacademies.org/read/6015> |
| IOM 2000 | Institute of Medicine. 2000. *Dietary Reference Intakes for Vitamin C, Vitamin E, Selenium, and Carotenoids.* Washington, DC: The National Academies Press. doi:10.17226/9810 | <https://nap.nationalacademies.org/read/9810> |
| IOM 2000b | Institute of Medicine. 2000b. *Dietary Reference Intakes: Applications in Dietary Assessment.* Washington, DC: The National Academies Press. doi:10.17226/9956 | <https://nap.nationalacademies.org/read/9956> (chapter 4, pp. 73–105: `/read/9956/chapter/10`) |
| IOM 2001 | Institute of Medicine. 2001. *Dietary Reference Intakes for Vitamin A, Vitamin K, Arsenic, Boron, Chromium, Copper, Iodine, Iron, Manganese, Molybdenum, Nickel, Silicon, Vanadium, and Zinc.* Washington, DC: The National Academies Press. doi:10.17226/10026 | <https://nap.nationalacademies.org/read/10026> |
| IOM 2011 | Institute of Medicine. 2011. *Dietary Reference Intakes for Calcium and Vitamin D.* Washington, DC: The National Academies Press. doi:10.17226/13050 | <https://nap.nationalacademies.org/read/13050> |
| NCHS 2017 | Parker JD, Talih M, Malec DJ, et al. 2017. *National Center for Health Statistics Data Presentation Standards for Proportions.* Vital and Health Statistics, Series 2, No. 175. Hyattsville, MD: National Center for Health Statistics. (Revision of 1 November 2018; Table II updated 8 April 2021.) | <https://www.cdc.gov/nchs/data/series/sr_02/sr02_175.pdf> (PDF, md5 `2ae6002af069bb55f555e2e271f1908d`; opened 2026-11-14) |
| WHO 2009 | World Health Organization. 2009. *Recommendations on wheat and maize flour fortification. Meeting report: interim consensus statement.* WHO/NMH/NHD/MNM/09.1. Geneva. | <https://iris.who.int/handle/10665/111837> (PDF of 3 pages, md5 `9cf668a20a2cf32a8c35b676bb9993d4`) |

Page numbers of the IOM reports are those printed in the books, as shown by
the online reader. The FAO report online has no page numbers; tables are
cited by number.

## Tables

| CSV | Shipped as | Rows (verified / pending) | Source and place |
|---|---|---|---|
| `requirements.csv` | `ref_requirements` | 7 / 0 | IOM 1998, 2000, 2000b, 2001, 2011; EAR for women 19–30 years and UL for adults; place per row |
| `iron_requirement_percentiles.csv` | `ref_iron_requirements` | 182 / 0 | IOM 2001, Appendix Tables I-3 (p. 699) and I-4 (p. 700); bioavailability from the table footnotes (I-3) and chapter 9, pp. 315–316 and 343 (I-4) |
| `energy_requirements.csv` | `ref_energy_requirements` | 58 / 0 | FAO/WHO/UNU 2004, Table 3.2 (infants, by month), Tables 4.2 (boys) and 4.3 (girls), column "Daily energy requirement, kcal/d" |
| `energy_additions.csv` | `ref_energy_additions` | 7 / 0 | FAO/WHO/UNU 2004, section 6.3 (pregnancy: 85, 285 and 475 kcal per day by trimester for healthy well-nourished women with an average gestational weight gain of 12 kg; 360 kcal per day in the second trimester as the recommendation for societies where many women do not seek prenatal advice before the second or third month) and section 7.2 (lactation: 505 and 675 kcal per day in the first six months, conclusion; 460 kcal per day after six months with partial breastfeeding). Read on 2026-11-16 |
| `bmr_equations.csv` | `ref_bmr_equations` | 12 / 0 | FAO/WHO/UNU 2004, Table 5.2 (Schofield equations, kcal/day) |
| `nutrient_conversions.csv` | `ref_conversions` | 7 / 1 | IOM 1998 (DFE), IOM 2001 (RAE, IU) |
| `who2009_wheat_flour_levels.csv` | `ref_who2009_flour` | 40 / 0 | WHO 2009, Table 1, with its footnotes |
| `presentation_standard.csv` | `ref_presentation_standard` | 7 / 0 | NCHS 2017, Table, p. 2; definitions on pp. 3–4. Added 2026-11-14 (task 12d.2) |

## Pending values (not shipped)

| CSV | Row | Value | Why pending | How to check |
|---|---|---|---|---|
| `requirements.csv` | `zinc` | `ear_bioavailability` (left missing; the row is shipped) | The absorption assumed by the zinc EAR was not read. | Read IOM 2001, chapter 12 (derivation of the EAR); enter the fraction if one is stated. |
| `nutrient_conversions.csv` | `retinyl_palmitate` | no value | No document opened gives a factor from mass of retinyl palmitate to retinol activity (analysis map, E8). A value derived from molecular weights is a computation, not a source. | Give a document with the factor, or decide that scenario levels for vitamin A must be given as retinol. |

## Upper-level unit and form (added 2026-11-12, task 10)

`requirements.csv` gains `ul_unit`, the unit of `ul`, and
`nutrient_conversions.csv` gains `ul_form` and `ul_form_location`, the upper
level a form counts towards. Read in the documents on 2026-11-12:

| Value | Place |
|---|---|
| Folate UL in µg of folic acid (not DFE); applies to folate from fortified food or supplements | IOM 1998, chapter 8, p. 280 (UL for adults of 1 mg/day, LOAEL 5 mg/day divided by a UF of 5) and p. 282 ("the UL of 1,000 µg/day of folic acid") |
| Vitamin A UL in µg of preformed vitamin A (not RAE); applies to preformed vitamin A from food, fortified food and supplements | IOM 2001, chapter 4, p. 142 (3,000 µg/day of preformed vitamin A, women 19–50 years), pp. 142–143 (ULs given as µg/day of preformed vitamin A) and p. 126 |
| Iron, zinc: UL in mg, the unit of the EAR (total intake) | the places already given for their UL |
| Vitamin E: UL in mg of supplementary alpha-tocopherol | IOM 2000, chapter 6, p. 258, already given |

The folate UL was cited at p. 281 before; the value is stated on p. 280.

## Validity of the cut-point (added 2026-11-12, task 11b.2)

`requirements.csv` gains `cutpoint_valid` and `ear_bioavailability`, read
in the documents on 2026-11-12:

| Value | Place |
|---|---|
| The EAR cut-point "simply requires the distribution of requirements to be symmetrical"; it "does not work … with iron requirements in menstruating women where the requirement distribution is known to be highly skewed" | IOM 2000b, chapter 4, p. 81 |
| "In the absence of additional information about the shape of the requirement distribution of a nutrient, it is implicitly assumed … that the unknown distribution is symmetrical around the median requirement (the EAR)"; for iron in menstruating women "the probability approach, not the EAR cut-point method, is recommended" | IOM 2000b, chapter 4, p. 91 |
| Iron: `cutpoint_valid = FALSE` (the row is women 19–30 years, a menstruating group); `ear_bioavailability = 0.18` | IOM 2000b, pp. 81 and 91; 0.18: IOM 2001, chapter 9, pp. 315–316 and 343, the places already given for Table I-4 |
| Other nutrients: `cutpoint_valid = TRUE` | IOM 2000b, p. 91: no skewed requirement recorded, symmetry assumed by default. `TRUE` is that assumption, not a positive finding. |
| Zinc: `ear_bioavailability` missing | `# SOURCE PENDING`: the absorption the IOM zinc EAR assumes was not read (IOM 2001, chapter 12). The column is informative only (`inadequacy()` writes it in the log); a missing value changes no result. |

Also used: Tang et al. 2021 (*Ann N Y Acad Sci* 1508:105–122,
doi:10.1111/nyas.14697), notes of Figures 1 and 2, pp. 112–113: "iron
inadequacy cannot be defined using the … cut-point method due to the
nonnormal distribution of iron requirements". A secondary source, cited in
`docs/review-v0.1.md`, section 9.1; not needed for any value.

## Limits of the method and the tails of the iron probability (added 2026-11-15, task 12e.3)

Quoted in `?inadequacy`, `?above_ul`, the README and the vignette. Read in
the session of the review v0.2 (2026-11-15; `docs/review-v0.2.md`,
findings 3 and 16); Table I-7 was also opened in task 12e.2
(`nap.nationalacademies.org/books/10026/gif/703.gif`). Not reopened in
task 12e.3. No value of a reference table depends on them.

| Statement | Place |
|---|---|
| "To accurately determine the proportion of a group that has a usual intake of a nutrient less than the requirement, information on both usual intakes and nutrient requirements for each individual in the group is needed." | IOM 2000b, chapter 4, p. 73 |
| The cut-point "works well when: intakes are accurately measured; actual prevalence in the group is neither very low nor very high; estimated usual intakes of individuals are independent of each individual's requirement; the distribution of requirements is approximately symmetrical; variability in intakes among individuals in the group is greater than the variability in requirements of the individuals" | IOM 2000b, chapter 4, p. 81, Box 4-1 |
| "the variance of the estimated distribution will contain an unwanted day-to-day variability component. Therefore, estimates of the prevalence of nutrient inadequacy will be biased." | IOM 2000b, chapter 4, p. 99 |
| The probabilities "may be used … to evaluate adjusted distributions of usual intakes … Not to be applied in the assessment of individuals." | IOM 2001, Appendix I, Table I-7, p. 703, footnote a |
| "a probability of 1 has been assigned to all usual intakes falling below the two and one-half percentile of requirement and a probability of 0 has been assigned to all usual intakes falling above the ninety-seven and one-half percentile of requirement": the rule of `inadequacy()` beyond the percentiles of `ref_iron_requirements` | IOM 2001, Appendix I, Table I-7, p. 703, footnote d |

## Page citations re-read (2026-11-14, task 12d.1, P124)

Every page citation of the IOM reports in `requirements.csv`,
`iron_requirement_percentiles.csv` and `nutrient_conversions.csv` was
re-read on the scanned page image
(`https://nap.nationalacademies.org/books/<id>/gif/<page>.gif`, where the
file number is the printed page). Many earlier citations were one page too
high. No value changed; only `location` and `ul_form_location`.

| Report | Statement | Was | Is |
|---|---|---|---|
| IOM 2001 | Vitamin A EAR, women 19–30 years | 116 | 115 |
| IOM 2001 | Vitamin A UL, women 19–50 years | 143 | 142 |
| IOM 2001 | ULs in µg/day of preformed vitamin A | 143–145 | 142–143 |
| IOM 2001 | The UL applies to preformed vitamin A from food, fortified food and supplements | 127 | 126 |
| IOM 2001 | The UL for provitamin A carotenoids is addressed in IOM 2000 | 126–127 | 125–126 |
| IOM 2001 | Table 4-3 (RAE factors) and its note (1 µg retinol = 3.33 IU) | 93 | 92 |
| IOM 2001 | 1 IU = 0.3 µg of vitamin A (footnote b of Table 4-1) | 89 | 88 |
| IOM 2001 | UL represents total intake (Summary, table footnote a) | 27 | 26–27 |
| IOM 2001 | Iron: 18% bioavailability for the EAR | 316–317 | 315–316 |
| IOM 2001 | Iron: upper limit of 18% absorption | 343 | 343 (unchanged) |
| IOM 2001 | Iron EAR, women 19–30 years | 345 | 344 |
| IOM 2001 | Iron UL, adults | 376 | 375 |
| IOM 2001 | Zinc EAR, women 19–30 years | 476 | 475 |
| IOM 2001 | Zinc UL, adults (total intake) | 487 | 486 |
| IOM 2001 | Appendix Table I-3 | 700 | 699 |
| IOM 2001 | Appendix Table I-4 | 701 | 700 |
| IOM 1998 | DFE formula | 211 | 210 |
| IOM 1998 | DFE formula in a table footnote (b) | 223 | 222 |
| IOM 1998 | Folate EAR, women 19–30 years | 229 | 228 |
| IOM 1998 | Folate UL, adults; UL in µg of folic acid | 280, 282 | 280, 282 (unchanged) |
| IOM 1998 | Vitamin B12 EAR, women 19–30 years | 338 | 337 |
| IOM 1998 | No UL for B12 | 348 | 347 |
| IOM 2000 | Vitamin E EAR, women 19–30 years | 238 | 237 |
| IOM 2000 | Vitamin E UL, adults | 259 | 258 |
| IOM 2000b | Cut-point method (pp. 81, 91) | 81, 91 | 81, 91 (unchanged) |
| IOM 2011 | Vitamin D EAR 400 IU/day, adults 19–50 years | 388 | 389 |
| IOM 2011 | Vitamin D UL 4,000 IU/day, adults | 444 | 444–445 |

The IOM 2000 and 2011 rows were not in the scope of P124 (IOM 1998 and
2001) and were read because the same shift was found there.

## Vitamin D row verified (added 2026-11-20, adapter task A4.3)

The intake the vitamin D UL applies to was read in IOM 2011, opened in the
online reader on 2026-11-20 (`/read/13050/chapter/24` and `/chapter/10`):

- Summary Tables, "Tolerable Upper Intake Levels, Vitamins", p. 1112: the
  table's NOTE says that, unless otherwise specified, the UL represents
  total intake from food, water, and supplements. The vitamin D column
  (100 µg/d for women 19–30 years) has no footnote; the footnotes of the
  table qualify vitamin A (preformed only) and vitamin E, niacin and folate
  (synthetic forms) only.
- Chapter 8, p. 498: a vitamin D supplement is an option, "but total
  intake (foods plus supplements) should not exceed the Tolerable Upper
  Intake Level (UL)".

`ul_applies_to = total` is therefore verified and the row is shipped. The
EAR (Table 5-3, p. 363; text, p. 389) and the UL (Table 6-4, p. 441; text,
pp. 443–445) were re-read in the same session; no value changed.

## Notes on use

- `requirements.csv` covers one group (women 19–30 years), the reference
  group of the original analysis. Other life stages are not entered yet.
- Age intervals are `[age_from, age_to)`: `age_from` inclusive, `age_to`
  exclusive, in the unit of the table. FAO "1–2" years is `[1, 2)`; IOM
  "19–30 years" (completed years) is `[19, 31)`.
- `ref_bmr_equations`: "< 3" is `[0, 3)` and "≥ 60" is `[60, Inf)`.
- `who2009_wheat_flour_levels.csv`: availability categories are kept as
  printed (`<75`, `75-149`, `150-300`, `>300` g/day); the numeric bounds
  repeat the printed numbers and do not decide which category a boundary
  value belongs to. The text of the report (p. 1) gives the second range as
  "75-150 g/day"; `who2009_levels()` places 75 to below 150 in `75-149`
  and 300 in `150-300`. Basis, quoted with the PDF open (md5 above) on
  2026-11-12: the table header reads "estimated average per capita wheat
  flour availability (g/day)", and the ranges were proposed "based on
  available data from the Food Balance Sheets of FAO and World
  Bank-supported Household Income and Expenditure Surveys (HIES)". `NR` (not recommended) is a missing level with
  `recommended = FALSE`. The table header gives the "level of nutrient to be
  added in parts per million"; ppm is mg/kg.
- The iron requirement percentiles are of **dietary** iron at the stated
  bioavailability (absorbed requirement divided by the bioavailability).
- `example_foods.csv` is **not** a reference table: every value in it
  (probabilities, quantities, prices, composition, edible portions,
  vehicles) is invented for the synthetic example `hces_example` and has
  no source. It is in `MD5` so that `hces_example.R` builds from a checked
  file.
