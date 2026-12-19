# =============================================================================
# One-time script: convert the raw CSV to a compressed .Rds file
# The course requires .Rds (no CSV). Run once by hand; data_cleaning.R
# reads the .Rds this creates.
# Raw source: Austin Animal Center Intakes, City of Austin Open Data Portal
# (data.austintexas.gov), downloaded Nov 17, 2026; covers Oct 1, 2013 - May 5, 2025
# =============================================================================

library(here)
library(readr)

raw <- read_csv(here("pages", "project", "data", "austin_intakes.csv"),
                show_col_types = FALSE)

saveRDS(raw, here("pages", "project", "data", "austin_intakes.Rds"))

# file size in MB (must be under 25 to commit)
file.size(here("pages", "project", "data", "austin_intakes.Rds")) / 1e6
