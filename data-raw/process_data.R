# Build internal package data from raw source files.
#
# Run this script manually whenever the source data changes:
#   source("data-raw/process_data.R")
#
# Source files (not distributed with the package; from the Electoral Atlas
# "Final Datasets" export):
#   Municipality-level shares : dataset_muni_vote_shares.csv   (1936 bundled;
#                                1933 rows are dropped, see step 2 below)
#   District-level shares     : dataset_district_vote_shares.csv (1931, 1933, 1936)
#   District-level candidates : dataset_district_raw_long.csv    (1931, 1933, 1936)
#   Referendum (Basque Statute): estatuto_*_mun_1933_c.csv (Alava/Gipuzkoa/Bizkaia)
#                                -- read but NOT bundled; see step 6 below
#   Municipal map   : map_muni_es_1930.shp
#   District maps   : map_cst_31_clean.shp (1931), map_cst_33-36_clean.shp (1933, 1936)
#
# Municipality-level 1933 election results and the 1933 Basque Country
# Statute referendum are excluded from the bundled data: that source data is
# not yet ready for public release. District-level 1933 election data is
# unaffected and remains bundled. Remove the exclusions below once the
# municipality-level 1933 data and the 1933 referendum are ready.
#
# Precinct-level files (dataset_precinct_long/wide.csv) and the raw
# dataset_master_long.csv are intentionally NOT bundled: they are 100-260MB,
# far beyond what an R package should ship, and there is no precinct-level
# shapefile to map them against. They remain available as a future
# download-on-demand feature if needed.
#
# Output: R/sysdata.rda (internal, not exported to package users)

library(readr)
library(tidyr)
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

# New source files use ";" as the field delimiter and "," as the decimal mark.
eu_locale <- readr::locale(decimal_mark = ",", grouping_mark = "")

# ── 1. Municipal boundaries ───────────────────────────────────────────────────
message("Reading municipal shapefile...")
muni_shp <- st_read(file.path(MAPS_DIR, "map_muni_es_1930.shp"), quiet = TRUE) |>
  select(cod_ine, geometry) |>
  rename(cod_muni = cod_ine)

if (any(!st_is_valid(muni_shp))) {
  muni_shp <- st_make_valid(muni_shp)
}

# ── 2. Municipality-level vote shares (1933, 1936) ────────────────────────────
message("Reading municipality-level vote shares...")
muni_raw <- read_delim(
  file.path(DATA_DIR, "dataset_muni_vote_shares.csv"),
  delim  = ";",
  locale = eu_locale,
  show_col_types = FALSE
)

# A handful of municipalities (e.g. cod_mun 16004 in 1933) carry two
# conflicting sets of records with different `total_votes` totals. We keep
# the higher-total_votes version deterministically so every platform row for
# a given municipality-year stays internally consistent.
safe_max <- function(x) if (all(is.na(x))) NA_real_ else max(x, na.rm = TRUE)

muni_clean <- muni_raw |>
  group_by(year, cod_mun) |>
  filter(is.na(total_votes) | total_votes == safe_max(total_votes)) |>
  ungroup()

muni_scalar <- muni_clean |>
  distinct(year, cod_mun, .keep_all = TRUE) |>
  select(
    ccaa, cod_ccaa, prov, cod_prov, prov_cap, island, PJ, PJ_cap,
    elect_round, year, date, circuns, total_seats, majority_seats,
    mun, cod_mun, elect, votant, elect_est, turnout_real, turnout_est,
    total_votes, total_sections, missing_sections, completeness_pct,
    data_source, first_platform
  )

muni_platform_wide <- muni_clean |>
  filter(!is.na(platform_summ)) |>
  select(
    year, cod_mun, platform_summ,
    sum_votes, mean_votes, pct_original, pct_sumbased, pct_meanbased, pct_combined
  ) |>
  pivot_wider(
    id_cols   = c(year, cod_mun),
    names_from = platform_summ,
    values_from = c(sum_votes, mean_votes, pct_original, pct_sumbased, pct_meanbased, pct_combined),
    names_glue  = "{.value}_{platform_summ}"
  )

muni_df <- muni_scalar |>
  left_join(muni_platform_wide, by = c("year", "cod_mun")) |>
  rename(region = ccaa, district = circuns, cod_muni = cod_mun) |>
  mutate(cod_muni = sprintf("%05d", as.integer(cod_muni)))

message("Joining municipality data with geometry...")
spain2rep_muni <- muni_shp |>
  inner_join(muni_df, by = "cod_muni") |>
  # Municipality-level 1933 election data is not yet ready for public
  # release; only 1936 is bundled at this level (district-level 1933 is
  # unaffected, see step 4 below).
  filter(year != 1933)

if (any(!st_is_valid(spain2rep_muni))) {
  spain2rep_muni <- st_make_valid(spain2rep_muni)
}

message(sprintf(
  "Municipality dataset: %d rows (years %s), %d columns",
  nrow(spain2rep_muni),
  paste(sort(unique(spain2rep_muni$year)), collapse = ", "),
  ncol(spain2rep_muni)
))

# ── 3. District boundaries ────────────────────────────────────────────────────
message("Reading district shapefiles...")
dist_1931_shp <- st_read(file.path(MAPS_DIR, "map_cst_31_clean.shp"), quiet = TRUE) |>
  filter(!is.na(dist31))

dist_3336_shp <- st_read(file.path(MAPS_DIR, "map_cst_33-36_clean.shp"), quiet = TRUE) |>
  filter(!is.na(dist33_36))

if (any(!st_is_valid(dist_1931_shp)))  dist_1931_shp  <- st_make_valid(dist_1931_shp)
if (any(!st_is_valid(dist_3336_shp)))  dist_3336_shp  <- st_make_valid(dist_3336_shp)

# The electoral CSVs spell districts as e.g. "Barcelona_capital" / "Alicante",
# while the shapefiles use the co-official regional-language province names
# and "(capital)"/"(provincia)" suffixes, e.g. "Barcelona (capital)" /
# "Alacant". This crosswalk normalises the CSV spelling to the shapefile
# spelling so the two can be joined by district name.
district_name_overrides <- c(
  "Alicante"             = "Alacant",
  "Almeria"              = "Almería",
  "Alava"                = "Araba",
  "Baleares"             = "Balears",
  "Caceres"              = "Cáceres",
  "Cadiz"                = "Cádiz",
  "Castellon"            = "Castelló",
  "Cordoba"              = "Córdoba",
  "Cordoba_capital"      = "Córdoba (capital)",
  "Cordoba_provincia"    = "Córdoba (provincia)",
  "Granada_capital"      = "Granada (capital)",
  "Granada_provincia"    = "Granada (provincia)",
  "Guipuzcoa"            = "Gipuzkoa",
  "Jaen"                 = "Jaén",
  "Leon"                 = "León",
  "Malaga_capital"       = "Málaga (capital)",
  "Malaga_provincia"     = "Málaga (provincia)",
  "Sta_Cruz_de_Tenerife" = "Santa Cruz de Tenerife",
  "Vizcaya_capital"      = "Bilbao",
  "Vizcaya_provincia"    = "Bizkaia"
)

to_shapefile_district_name <- function(x) {
  out <- district_name_overrides[x]
  out <- ifelse(is.na(out), x, out)
  out <- gsub("_capital$", " (capital)", out)
  out <- gsub("_provincia$", " (provincia)", out)
  gsub("_", " ", out)
}

# ── 4. District-level vote shares (1931, 1933, 1936) ──────────────────────────
message("Reading district-level vote shares...")
district_raw <- read_delim(
  file.path(DATA_DIR, "dataset_district_vote_shares.csv"),
  delim  = ";",
  locale = eu_locale,
  show_col_types = FALSE
)

district_scalar <- district_raw |>
  distinct(year, circuns, .keep_all = TRUE) |>
  select(
    ccaa, cod_ccaa, prov, cod_prov, year, date, election_round, circuns,
    total_seats, majority_seats, elect, votant, turnout, total_votes, data_source
  )

district_platform_wide <- district_raw |>
  filter(!is.na(platform_summ)) |>
  select(year, circuns, platform_summ, sum_votes, mean_votes, pct_sumbased, pct_meanbased, elected_candidates) |>
  pivot_wider(
    id_cols     = c(year, circuns),
    names_from  = platform_summ,
    values_from = c(sum_votes, mean_votes, pct_sumbased, pct_meanbased, elected_candidates),
    names_glue  = "{.value}_{platform_summ}"
  )

district_df <- district_scalar |>
  left_join(district_platform_wide, by = c("year", "circuns")) |>
  rename(region = ccaa, district = circuns) |>
  mutate(
    cod_prov          = sprintf("%02d", as.integer(cod_prov)),
    district_shp_name = to_shapefile_district_name(district)
  )

message("Joining district data with geometry...")
spain2rep_district <- bind_rows(
  dist_1931_shp |>
    inner_join(
      filter(district_df, year == 1931),
      by = c("dist31" = "district_shp_name")
    ) |>
    select(-dist31),
  dist_3336_shp |>
    inner_join(
      filter(district_df, year %in% c(1933, 1936)),
      by = c("dist33_36" = "district_shp_name")
    ) |>
    select(-dist33_36)
)

message(sprintf(
  "District dataset: %d rows (years %s), %d columns",
  nrow(spain2rep_district),
  paste(sort(unique(spain2rep_district$year)), collapse = ", "),
  ncol(spain2rep_district)
))

# ── 5. District-level candidate detail (1931, 1933, 1936) ─────────────────────
message("Reading district-level candidate data...")
spain2rep_district_candidates <- read_delim(
  file.path(DATA_DIR, "dataset_district_raw_long.csv"),
  delim  = ";",
  locale = eu_locale,
  show_col_types = FALSE
) |>
  rename(region = ccaa, district = circuns) |>
  mutate(cod_prov = sprintf("%02d", as.integer(cod_prov))) |>
  tibble::as_tibble()

message(sprintf(
  "District candidate dataset: %d rows (years %s), %d columns",
  nrow(spain2rep_district_candidates),
  paste(sort(unique(spain2rep_district_candidates$year)), collapse = ", "),
  ncol(spain2rep_district_candidates)
))

# ── 6. Basque Country Statute Referendum, 1933 ────────────────────────────────
# Computed for completeness but intentionally NOT bundled (see step 8): this
# source data is not yet ready for public release.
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

# Join with municipal geometry (same shapefile used for elections)
spain2rep_ref_1933 <- muni_shp |>
  dplyr::inner_join(ref_raw, by = "cod_muni")

if (any(!sf::st_is_valid(spain2rep_ref_1933))) {
  spain2rep_ref_1933 <- sf::st_make_valid(spain2rep_ref_1933)
}

message(sprintf(
  "1933 referendum dataset: %d municipalities, %d columns",
  nrow(spain2rep_ref_1933), ncol(spain2rep_ref_1933)
))

# ── 7. Galicia Statute Referendum, 1936 ───────────────────────────────────────
message("Reading 1936 Galicia referendum data...")

GAL_REF_DIR <- file.path(
  "/Users/tonirodon/Library/CloudStorage",
  "GoogleDrive-toni.rodon@upf.edu/My Drive/Recerca/Second_Republic",
  "Datasets/Referendums/Galícia"
)

gal_raw <- read.csv(
  file.path(GAL_REF_DIR, "galicia_1936_referendum.csv"),
  stringsAsFactors = FALSE
)

# The source file has no municipality code or province column, only the
# historical/exonym spelling used by the archive (e.g. "Corunha" for
# A Coruña, "Orense" for Ourense, "Puentedeume" for Pontedeume). Province is
# recovered from the companion archive workbook, which lists the same 333
# municipalities (in the same order) grouped by province; "Miño" and
# "Nieves" were added to the CSV after the workbook was produced and are
# assigned their (verified) province by hand.
gal_xlsx <- readxl::read_excel(
  file.path(GAL_REF_DIR, "Statute of Galicia, 1936 (dades arxiu USC).xlsx"),
  sheet = "Hoja2"
)

gal_province_lookup <- c(
  Corunha    = "Coruña, A",
  Lugo       = "Lugo",
  Orense     = "Ourense",
  Pontevedra = "Pontevedra"
)

gal_new_rows <- gal_raw$municipality %in% c("Miño", "Nieves")
stopifnot(sum(!gal_new_rows) == nrow(gal_xlsx))

gal_raw$prov_shp <- NA_character_
gal_raw$prov_shp[!gal_new_rows] <- gal_province_lookup[gal_xlsx$p.name]
gal_raw$prov_shp[gal_raw$municipality == "Miño"]   <- "Coruña, A"
gal_raw$prov_shp[gal_raw$municipality == "Nieves"] <- "Pontevedra"
stopifnot(!anyNA(gal_raw$prov_shp))

gal_shp_names <- st_read(file.path(MAPS_DIR, "map_muni_es_1930.shp"), quiet = TRUE) |>
  st_drop_geometry() |>
  filter(prov %in% unname(gal_province_lookup)) |>
  select(prov, muni, cod_ine)

# Normalise both sides for fuzzy matching: strip accents, lowercase, and
# undo the archive's "nh"/"lh" digraphs (its rendering of ñ/ll).
gal_normalise <- function(x) {
  x <- stringi::stri_trans_general(x, "Latin-ASCII")
  x <- tolower(x)
  x <- gsub("nh", "n", x)
  x <- gsub("lh", "ll", x)
  gsub("[^a-z]", "", x)
}

gal_shp_names$norm <- gal_normalise(gal_shp_names$muni)
gal_raw$norm        <- gal_normalise(gal_raw$municipality)

gal_best_match <- function(name, norm, province) {
  cand <- gal_shp_names[gal_shp_names$prov == province, ]
  d    <- stringdist::stringdist(norm, cand$norm, method = "jw", p = 0.1)
  cand$muni[which.min(d)]
}

gal_raw$muni_shp_name <- mapply(
  gal_best_match, gal_raw$municipality, gal_raw$norm, gal_raw$prov_shp
)

# The nearest-neighbour match above resolves ~90% of names correctly (it
# mainly has to undo systematic historical respellings, e.g.
# "Puente-" -> "Ponte-", "Villa-" -> "Vila-", "Puebla" -> "A Pobra"). A
# number of municipalities were renamed or merged into a neighbour between
# 1936 and today in a way plain string distance gets wrong (or several
# archive names collide on one modern name); those are corrected here by
# hand, cross-checked against the shapefile's municipality list.
gal_reassign <- c(
  Cabana                     = "Cabana de Bergantiños",
  Son                        = "Porto do Son",
  Santiago                   = "Santiago de Compostela",
  "Puebla del Brollon"       = "A Pobra do Brollón",
  Nogales                    = "As Nogais",
  "San Vicente de Rabade"    = "Rábade",
  Caurel                     = "Folgoso do Courel",
  Barco                      = "O Barco de Valdeorras",
  Carballeda                 = "Carballeda de Valdeorras",
  Cea                        = "San Cristovo de Cea",
  Villamartin                = "Vilamartín de Valdeorras",
  Puentecesures              = "Pontecesures",
  "Puente-Caldelas"          = "Ponte Caldelas",
  Puenteareas                = "Ponteareas"
)
gal_raw$muni_shp_name[match(names(gal_reassign), gal_raw$municipality)] <- gal_reassign

# These municipalities cannot be confidently matched to a 1930-shapefile
# polygon: they were annexed by a neighbour before 1936 (e.g. "Bouzas" into
# Vigo in 1904), created only after 1936 (e.g. "A Pontenova" in 1943), refer
# to a parish rather than an independent municipality (e.g. "Carinho"), or
# are otherwise unresolved duplicate/ambiguous archive entries. They are
# kept in the tabular data with their original reported values but have no
# geometry. See package README/PR notes for the full list if a
# ground-truth crosswalk becomes available.
gal_drop <- c(
  "Bujan", "Carinho", "Conjo", "Oza de los Rios", "Castro",
  "Burela", "Pontenova", "Ribera de Piquin", "Riobarba", "Trasparga", "Villamea",
  "Moreiras", "Rio", "Freas de Eiras", "Villamea de Ramiranes", "Villanueva de los Infantes",
  "Bouzas", "Carril", "Carbia", "Setados", "Villajuan"
)
gal_raw$muni_shp_name[gal_raw$municipality %in% gal_drop] <- NA_character_

stopifnot(
  "Unexpected duplicate municipality-to-geometry matches in Galicia crosswalk" =
    !anyDuplicated(stats::na.omit(gal_raw$muni_shp_name))
)

gal_df <- gal_raw |>
  left_join(
    gal_shp_names |> select(muni, cod_ine),
    by = c("muni_shp_name" = "muni")
  ) |>
  transmute(
    cod_muni    = cod_ine,
    municipality,
    province    = dplyr::recode(prov_shp, "Coruña, A" = "A Coruña"),
    region      = "Galicia",
    year        = 1936L,
    perc_ayes, perc_nay, perc_blank, perc_turnout
  )

spain2rep_ref_1936 <- muni_shp |>
  right_join(gal_df, by = "cod_muni")

gal_has_geom <- !is.na(spain2rep_ref_1936$cod_muni)
if (any(!sf::st_is_valid(spain2rep_ref_1936[gal_has_geom, ]))) {
  spain2rep_ref_1936[gal_has_geom, ] <- sf::st_make_valid(spain2rep_ref_1936[gal_has_geom, ])
}

message(sprintf(
  "1936 Galicia referendum dataset: %d municipalities (%d without a matched geometry), %d columns",
  nrow(spain2rep_ref_1936), sum(is.na(spain2rep_ref_1936$cod_muni)), ncol(spain2rep_ref_1936)
))

# ── 8. Save as internal package data ─────────────────────────────────────────
# spain2rep_ref_1933 (built in step 6) is intentionally excluded: the 1933
# Basque Country Statute referendum data is not yet ready for public release.
message("Saving to R/sysdata.rda...")
usethis::use_data(
  spain2rep_muni,
  spain2rep_district,
  spain2rep_district_candidates,
  spain2rep_ref_1936,
  internal  = TRUE,
  overwrite = TRUE
)

message("Done.")
