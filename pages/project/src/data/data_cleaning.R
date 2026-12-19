# =============================================================================
# Data cleaning: Austin Animal Center Intakes
# Input:  pages/project/data/austin_intakes.Rds (raw data, created by
#         src/data/convert_raw_csv_to_rds.R)
# Output: pages/project/data/cleaned/intakes_cleaned.Rds
# =============================================================================

library(here)
library(tidyverse)
library(lubridate)

# Read raw data -----------------------------------------------------------------
raw <- readRDS(here("pages", "project", "data", "austin_intakes.Rds"))

# Clean -------------------------------------------------------------------------
intakes <- raw %>%
  rename_with(~ tolower(gsub(" ", "_", .x))) %>%
  mutate(
    datetime = mdy_hms(datetime),
    year     = year(datetime),
    month    = month(datetime, label = TRUE),
    species  = fct_other(animal_type, keep = c("Cat", "Dog")),
    
    age_num  = as.numeric(str_extract(age_upon_intake, "-?\\d+")),
    age_unit = str_extract(age_upon_intake, "[a-z]+"),
    age_yrs  = case_when(
      str_starts(age_unit, "year")  ~ age_num,
      str_starts(age_unit, "month") ~ age_num / 12,
      str_starts(age_unit, "week")  ~ age_num / 52,
      str_starts(age_unit, "day")   ~ age_num / 365
    ),
    age_group = factor(case_when(
      age_yrs < 1 ~ "Under 1",
      age_yrs < 3 ~ "1-3 years",
      TRUE        ~ "3+ years"
    ), levels = c("Under 1", "1-3 years", "3+ years")),
    
    fixed = str_detect(sex_upon_intake, "Spayed|Neutered"),
    
    city = found_location %>%
      str_remove(" \\(TX\\)$") %>%
      str_replace("^.*? in ", "") %>%
      str_trim(),
    area = factor(case_when(
      city == "Austin" ~ "City of Austin",
      city == "Travis" ~ "Unincorporated Travis County",
      TRUE             ~ "Other cities"
    ), levels = c("City of Austin", "Unincorporated Travis County", "Other cities")),
    
    base_color = word(str_extract(color, "^[^/]+"), 1)
  ) %>%
  filter(year >= 2014, year <= 2024)   # full calendar years only

# Write cleaned data --------------------------------------------------------------
dir.create(here("pages", "project", "data", "cleaned"),
           showWarnings = FALSE, recursive = TRUE)
saveRDS(intakes, here("pages", "project", "data", "cleaned", "intakes_cleaned.Rds"))
