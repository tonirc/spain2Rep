# Build internal package data from raw source files.
#
# Run this script manually whenever the source data changes:
#   source("data-raw/process_data.R")
#
# Source files (not distributed with the package):
#   Electoral data  : dataset_muni_vote_shares_1936_02.xlsx
#   Municipal map   : map_muni_es_1930.shp
#   District maps   : map_cst_31_clean.shp, map_cst_33-36_clean.shp
#
# Output: R/sysdata.rda (internal, not exported to package users)

library(readxl)
library(sf)
library(dplyr)

DATA_DIR <- file.path(
  "/Users/tonirodon/Library/CloudStorage",
  "GoogleDrive-toni.rodon@upf.edu/My Drive/Recerca/Second_Republic",
  "Datasets/Final_dataset1936"
)
MAPS_DIR <- file.path(
  "/Users/tonirodon/Library/CloudStorage",
  "GoogleDrive-toni.rodon@upf.edu/My Drive/Recerca/Second_Republic",
  "maps"
)

# ── 1. Electoral data (municipal vote shares, 1936) ───────────────────────────
message("Reading electoral data...")
df_raw <- read_excel(file.path(DATA_DIR, "dataset_muni_vote_shares_1936_02.xlsx"))

df <- df_raw |>
  rename(
    cod_muni = cod_mun,
    district = circuns,
    region   = ccaa
  )

# ── 2. Municipal boundaries ───────────────────────────────────────────────────
message("Reading municipal shapefile...")
muni_shp <- st_read(file.path(MAPS_DIR, "map_muni_es_1930.shp"), quiet = TRUE) |>
  select(cod_ine, geometry) |>
  rename(cod_muni = cod_ine)

# ── 3. Join: keep only municipalities present in both sources ─────────────────
message("Joining electoral data with geometry...")
spain2rep_1936 <- muni_shp |>
  inner_join(as.data.frame(df), by = "cod_muni")

if (any(!st_is_valid(spain2rep_1936))) {
  spain2rep_1936 <- st_make_valid(spain2rep_1936)
}

message(sprintf(
  "1936 dataset: %d municipalities, %d columns",
  nrow(spain2rep_1936), ncol(spain2rep_1936)
))

# ── 4. District boundaries ────────────────────────────────────────────────────
message("Reading district shapefiles...")
spain2rep_dist_1931  <- st_read(file.path(MAPS_DIR, "map_cst_31_clean.shp"),     quiet = TRUE)
spain2rep_dist_33_36 <- st_read(file.path(MAPS_DIR, "map_cst_33-36_clean.shp"),  quiet = TRUE)

# ── 5. Save as internal package data ─────────────────────────────────────────
message("Saving to R/sysdata.rda...")
usethis::use_data(
  spain2rep_1936,
  spain2rep_dist_1931,
  spain2rep_dist_33_36,
  internal  = TRUE,
  overwrite = TRUE
)

message("Done.")
