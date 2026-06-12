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
  "Datasets/Electoral_Atlas_Final_Datasets/main_data_files"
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

# ── 5. Basque Country Statute Referendum, 1933 ────────────────────────────────
message("Reading 1933 referendum data...")

REF_DIR <- file.path(
  "/Users/tonirodon/Library/CloudStorage",
  "GoogleDrive-toni.rodon@upf.edu/My Drive/Recerca/Second_Republic",
  "Datasets/Referendums/País Basc"
)

# Álava has 4 extra empty columns between BLANCOS and the PCT_* columns (15 cols total).
# Guipuzcoa and Bizkaia have the standard 12-column layout.
read_ref_csv <- function(path, n_cols, province) {
  common_names <- c(
    "municipio", "cod_muni", "n_electores",
    "favorable", "adverso", "blanco"
  )
  pct_names <- c(
    "pct_favorable", "pct_adverso", "pct_blanco", "pct_nulo", "pct_participacion"
  )

  if (n_cols == 15L) {
    col_names <- c(common_names, "nulo", "v8", "v9", "v10", pct_names)
  } else {
    col_names <- c(common_names, "nulo", pct_names)
  }

  df <- read.csv(
    path,
    sep         = ";",
    dec         = ".",
    fileEncoding = "latin1",
    header      = FALSE,
    skip        = 1,
    col.names   = col_names,
    na.strings  = c("", "NA", "-"),
    stringsAsFactors = FALSE
  )

  df$province <- province
  df[, c("municipio", "cod_muni", "n_electores",
         "favorable", "adverso", "blanco", "nulo",
         "pct_favorable", "pct_adverso", "pct_blanco",
         "pct_nulo", "pct_participacion", "province")]
}

ref_alava  <- read_ref_csv(file.path(REF_DIR, "estatuto_alava_mun_1933_c.csv"),
                            15L, "Álava")
ref_guip   <- read_ref_csv(file.path(REF_DIR, "estatuto_guipuzcoa_mun_1933_c.csv"),
                            12L, "Gipuzkoa")
ref_vizc   <- read_ref_csv(file.path(REF_DIR, "estatuto_vizcaya_mun_1933_c.csv"),
                            12L, "Bizkaia")

ref_raw <- rbind(ref_alava, ref_guip, ref_vizc)
ref_raw$region   <- "País Vasco"
ref_raw$year     <- 1933L
ref_raw$cod_muni <- sprintf("%05d", as.integer(ref_raw$cod_muni))

# Join with municipal geometry (same shapefile used for 1936)
spain2rep_ref_1933 <- muni_shp |>
  dplyr::inner_join(ref_raw, by = "cod_muni")

if (any(!sf::st_is_valid(spain2rep_ref_1933))) {
  spain2rep_ref_1933 <- sf::st_make_valid(spain2rep_ref_1933)
}

message(sprintf(
  "1933 referendum dataset: %d municipalities, %d columns",
  nrow(spain2rep_ref_1933), ncol(spain2rep_ref_1933)
))

# ── 6. Save as internal package data ─────────────────────────────────────────
message("Saving to R/sysdata.rda...")
usethis::use_data(
  spain2rep_1936,
  spain2rep_dist_1931,
  spain2rep_dist_33_36,
  spain2rep_ref_1933,
  internal  = TRUE,
  overwrite = TRUE
)

message("Done.")
