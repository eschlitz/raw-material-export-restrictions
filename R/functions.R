# Settings, data import and shared functions

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readxl)
})

# ---- Settings to change ------------------------------------------------------
data_dir      <- "data/raw"
output_dir    <- "output"
target_year   <- 2023                  # year described in detail
compare_years <- c(2018, 2020, 2022)   # years compared with target_year

# Types of measure, roughly from the most to the least restrictive.
# Used to order the list of measures applied to each product.
measure_order <- c(
  "Export prohibition",
  "Export quota",
  "Qualified exporters list",
  "Licensing requirement",
  "Domestic market obligation",
  "Captive mining",
  "Export surtax",
  "Export tax",
  "Fiscal tax on exports",
  "Minimum export price / price reference for exports",
  "VAT tax rebate reduction / withdrawal",
  "Restriction on customs clearance point for exports",
  "Other export measures"
)

# ---- Import ------------------------------------------------------------------

# All records, with short column names. The first data row of the sheet is a
# second header and is removed.
read_records <- function() {
  file <- file.path(data_dir, "oecd-industrial-raw-materials-complete-data_2024.xlsx")
  read_excel(file, col_types = "text")[-1, ] |>
    transmute(
      country_code        = `ISO3 country code`,
      country             = `Country name`,
      hs6_title           = `HS title`,
      hs6_code            = `HS6-digit-level code`,
      detailed_code       = `HS8 or HS10-digit-level code`,
      measure             = `Type of measure`,
      year                = as.integer(Year),
      direction_of_change = `Direction of change`,
      start_date          = `Date of introduction or change of measure`,
      end_date            = `Ending date of measure`,
      is_temporary        = tolower(`Is the measure temporary?`)
    )
}

# Products linked to each HS6 code (one code can be linked to several products)
read_products <- function() {
  read_excel(file.path(data_dir, "hs6_products.xlsx")) |>
    transmute(product = Product, hs6_code = sprintf("%06d", as.integer(HS6))) |>
    distinct()
}

# ---- Measures in force -------------------------------------------------------

# One row for each country, year, HS6 code and type of measure. The source has
# several rows for the same measure when it is renewed or split into more
# detailed codes. Measures eliminated during the year are left out, unless they
# were introduced again after the elimination.
measures_in_force <- function(records) {
  key     <- c("country_code", "year", "hs6_code", "detailed_code", "measure")
  records <- mutate(records, start = as.Date(start_date, "%d/%m/%Y"))

  eliminated <- records |>
    filter(direction_of_change == "elimination") |>
    summarise(eliminated_on = max(start), .by = all_of(key))

  records |>
    left_join(eliminated, by = key) |>
    filter(is.na(eliminated_on) |
             (direction_of_change != "elimination" & start > eliminated_on)) |>
    distinct(country_code, country, year, hs6_code, measure)
}

# Number of measures in each country and % change from each year to target_year.
# The change is empty when a country had no measures in the first year.
country_changes <- function(measures) {
  years  <- sort(unique(c(compare_years, target_year)))
  counts <- measures |>
    filter(year %in% years) |>
    count(country_code, country, year) |>
    complete(nesting(country_code, country), year = years, fill = list(n = 0L)) |>
    pivot_wider(names_from = year, values_from = n, names_prefix = "measures_")

  last <- counts[[paste0("measures_", target_year)]]
  for (y in setdiff(years, target_year)) {
    first <- counts[[paste0("measures_", y)]]
    counts[[paste0("change_", y, "_", target_year)]] <-
      if_else(first == 0, NA_real_, round(100 * (last - first) / first, 1))
  }
  counts[order(-last, counts$country), ]
}

save_output <- function(data, file) {
  write.csv(data, file.path(output_dir, file), row.names = FALSE, na = "")
  cat("\n", file, " (", nrow(data), " rows)\n", sep = "")
  print(head(as.data.frame(data), 10), right = FALSE)
}
