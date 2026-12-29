# 01 - How has the number of export restrictions changed in each country?
source("R/functions.R")

records  <- read_records()
measures <- measures_in_force(records)
changes  <- country_changes(measures)

save_output(changes, "country_changes.csv")
