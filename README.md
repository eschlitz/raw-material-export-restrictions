# Raw Material Export Restrictions

Many countries limit the export of the metals, minerals and wood that industry depends on. They do
it with bans, quotas, licences and taxes. This project uses R and OECD data to show who restricts
what, how they do it, and whether the restrictions are increasing.

## Questions

1. Which countries restrict the export of the largest number of raw materials?
2. Which materials are restricted by the largest number of countries, and with which measures?
3. How has the number of measures changed between 2018 and 2023?

## Main results

- In 2023, 58 countries applied 4,461 measures to industrial raw materials, 2.5% more than in 2022.
- Russia restricts the widest range of products (57 out of 65), followed by India (53) and China (40).
- Metal waste and scrap is the most restricted product: 50 countries limit its export.
- Licensing is the most common tool (38% of the measures), ahead of export taxes (19%).
- The largest increases between 2022 and 2023 were in Russia (79 more measures, +48.5%) and Zimbabwe (40 more, +42.6%).

## Contents

| File | Content |
|---|---|
| `R/functions.R` | Settings, data import and shared functions |
| `R/01_country_changes.R` | Changes over time (question 3) |
| `R/02_restrictions_by_product.R` | Countries, products and measures in 2023 (questions 1 and 2) |
| `data/raw/` | Original data |
| `data/DATA_SOURCES.txt` | Description of the data and variables |
| `output/country_changes.csv` | Measures by country in 2018, 2020, 2022 and 2023, with % changes |
| `output/restrictions_by_country_product.csv` | Measures applied by each country to each product |
| `output/country_ranking.csv` | Countries by number of products and codes restricted |
| `output/products.csv` | Products by number of countries that restrict them |
| `output/measure_types.csv` | Frequency of each type of measure |
| `output/measures_2023.csv` | All source records for 2023 |

## Method

- **What counts as one measure.** A type of measure applied by a country to one six-digit product code (HS6) counts once a year, even if the law was renewed or the source lists more detailed codes.
- **Eliminated measures.** Measures abolished during the year are not counted, unless they were introduced again later in the same year.
- **Products.** Each HS6 code is linked to one or more of 65 products. Some codes, especially for waste and residues, cover several metals and count for each of them.
- **Changes.** Percentages refer to the number of measures in the whole country. In `restrictions_by_country_product.csv`, `country_change_2022_2023` is therefore the same for all the products of a country.

## Usage

Install the packages, then run from the repository root (R 4.1 or later):

```r
install.packages(c("dplyr", "tidyr", "readxl"))
source("R/01_country_changes.R")
source("R/02_restrictions_by_product.R")
```

The year and the comparison years can be changed at the top of `R/functions.R`.

## Source

OECD Inventory of Export Restrictions on Industrial Raw Materials. See `data/DATA_SOURCES.txt`.
