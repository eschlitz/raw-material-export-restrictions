# 02 - Who restricts what, and how, in the target year?
if (!exists("changes")) source("R/01_country_changes.R")

products <- read_products()
current  <- filter(measures, year == target_year)

# ---- Source records of the year ----------------------------------------------
records |>
  filter(year == target_year) |>
  save_output(paste0("measures_", target_year, ".csv"))

# ---- Restrictions by country and product -------------------------------------
last_change <- paste0("change_", max(compare_years), "_", target_year)

by_product <- current |>
  inner_join(products, by = "hs6_code", relationship = "many-to-many") |>
  group_by(country_code, country, product) |>
  summarise(
    hs6_codes = n_distinct(hs6_code),
    measures  = paste(intersect(measure_order, measure), collapse = "; "),
    .groups   = "drop"
  )
stopifnot(all(current$hs6_code %in% products$hs6_code), all(current$measure %in% measure_order))

# The last column refers to the whole country, not to the single product
by_product |>
  left_join(select(changes, country_code, all_of(last_change)), by = "country_code") |>
  rename("country_{last_change}" := all_of(last_change)) |>
  save_output("restrictions_by_country_product.csv")

# ---- Summaries ---------------------------------------------------------------
current |>
  count(measure, sort = TRUE) |>
  mutate(percent = round(100 * n / sum(n), 2)) |>
  save_output("measure_types.csv")

by_product |>
  count(product, name = "countries") |>
  arrange(desc(countries), product) |>
  save_output("products.csv")

current |>
  summarise(hs6_codes = n_distinct(hs6_code), .by = c(country_code, country)) |>
  left_join(count(by_product, country_code, name = "products"), by = "country_code") |>
  select(country_code, country, products, hs6_codes) |>
  arrange(desc(products), desc(hs6_codes), country) |>
  save_output("country_ranking.csv")
