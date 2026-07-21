# CLAUDE.md

## Project Overview

`spain2Rep` is an R package designed to provide easy programmatic access to the Electoral Atlas of the Spanish Second Republic.

The package allows users to download, filter, map, and work with electoral and contextual data from the Spanish Second Republic (1931–1936), including future updates as new years and geographic units are incorporated.

Primary data sources:

* Electoral Atlas of the Spanish Second Republic:
  https://www.tonirodon.cat/second-republic-atlas/en/

* CORA repository (official archival repository for downloadable datasets)

The package should follow modern R package development standards and be compatible with CRAN submission in the future.

---

# Core Goals

The package should:

1. Provide simple access to electoral data
2. Allow filtering by:

   * election year
   * electoral district
   * autonomous community
   * geographic level (municipality or district)
3. Support spatial data and shapefiles
4. Return tidy data frames (`tibble`) or spatial objects (`sf`)
5. Include built-in plotting functionality
6. Be lightweight and dependency-conscious
7. Include clear metadata and documentation
8. Be extensible as new years and variables are added

---

# Current Data Coverage

Election data is available at two geographic levels (`rep_data(level = ...)`),
since the underlying candidate-level source data does not cover every year at
every level:

* `level = "municipality"` (default): 1936 — vote shares grouped by
  ideological platform, one row per municipality. 1933 municipality-level
  election data is intentionally **not** bundled: that source data is not
  yet ready for public release (see `data-raw/process_data.R`, step 2).
* `level = "district"`: 1931, 1933, 1936 — vote shares grouped by platform
  (`detail = "shares"`, default), or one row per candidate
  (`detail = "candidates"`, no geometry support). District-level 1933 data
  is unaffected by the municipality-level exclusion above.

Referendum data (`type = "referendum"`), municipality level only:

* 1936 Galicia Statute. The source archive has no municipality code, only
  historical-spelling municipality names, so 21 of 335 municipalities
  (annexed, created post-1936, or otherwise unresolvable to the 1930
  municipal shapefile) are returned in tabular form but have no bundled
  geometry.
* 1933 Basque Country Statute referendum is intentionally **not** bundled
  for the same reason as 1933 municipality-level election data: not yet
  ready for public release. The source data is still read and processed in
  `data-raw/process_data.R` (step 6) but excluded from `usethis::use_data()`
  (step 8), so it can be re-enabled by adding it back to that call.

Precinct-level raw results exist in the source Electoral Atlas but are **not**
bundled with the package: the raw CSVs are 100-260MB (far beyond what an R
package should ship) and there is no precinct-level shapefile to map them
against. They are a candidate for a future download-on-demand feature, not
for `data-raw/` bundling.

The package architecture should already anticipate further multi-year and
multi-level support (e.g. province/CCAA aggregates) as new data becomes
available.

---

# Package Philosophy

The package should follow a modern tidyverse-style API:

* one main user-facing data function
* pipe-friendly workflows
* tidy outputs
* intuitive filtering via arguments
* minimal cognitive overhead
* easy spatial integration

The package should prioritize simplicity over a large number of specialized functions.

---

# Main User-Facing Function

## `rep_data()`

Primary function for downloading, loading, and filtering the dataset.

### Arguments

* `year = NULL` — defaults to the most recent year available for the requested `type`/`level`
* `district = NULL`
* `region = NULL`
* `type = "election"` — `"election"` or `"referendum"`
* `level = "municipality"` — `"municipality"` or `"district"` (election data only)
* `detail = "shares"` — `"shares"` (platform-grouped vote shares) or `"candidates"` (one row per candidate; `level = "district"` only, no geometry support)
* `geometry = FALSE`
* `refresh = FALSE`

### Behaviour

* Bundled with the package; no download required for currently supported data
* Returns a tibble when `geometry = FALSE`
* Returns an `sf` object when `geometry = TRUE` (not available for `detail = "candidates"`)
* Filters data according to supplied arguments
* Validates geographic consistency
* Automatically joins electoral data with shapefiles when spatial output is requested

### Examples

```r id="n4f4b7"
library(spain2Rep)

# Load full dataset (municipality level, most recent year)
data <- rep_data()

# Filter by year
data_1936 <- rep_data(year = 1936)

# Filter by district
barcelona <- rep_data(district = "Barcelona_capital")

# Filter by autonomous community
catalonia <- rep_data(region = "Cataluña")

# Combined filters
filtered <- rep_data(
  year = 1936,
  district = "Barcelona_capital",
  region = "Cataluña"
)

# Load spatial data
map_data <- rep_data(
  year = 1936,
  geometry = TRUE
)

# District-level data, including 1931 (municipality level only covers 1936)
dist_1931 <- rep_data(year = 1931, level = "district")

# District-level candidate detail (no geometry)
candidates <- rep_data(year = 1936, level = "district", detail = "candidates")
```

---

# Plotting Function

## `rep_plot()`

Main plotting function for visualizing electoral and contextual data.

### Arguments

* `data`
* `variable`
* `palette = "viridis"`
* `title = NULL`
* `borders = TRUE`

Optional future arguments:

* `facet`
* `labels`
* `interactive = FALSE`

### Behaviour

* accepts `sf` objects
* creates publication-ready maps
* uses sensible defaults
* supports continuous and categorical variables
* integrates naturally with `ggplot2`

### Examples

```r id="67y4mj"
map_data <- rep_data(
  year = 1936,
  geometry = TRUE
)

# Plot turnout
rep_plot(
  map_data,
  variable = "turnout"
)

# Plot vote share
rep_plot(
  map_data,
  variable = "left_vote_share"
)
```

---

# Geographic Validation

The package should internally maintain a lookup table linking:

* districts
* provinces
* autonomous communities

Validation rules:

* if district and region are both supplied:

  * verify consistency
  * otherwise throw informative error

Example:

```r id="p7zfxh"
rep_data(
  district = "Seville",
  region = "Catalonia"
)
```

Returns:

```r id="vqjlwm"
Error:
District "Seville" does not belong to region "Catalonia".
```

---

# Spatial Data Support

Spatial support is a core feature of the package.

The package should support:

* municipal geometries
* district geometries
* province geometries
* autonomous community geometries

Spatial objects should use the `sf` format.

The package should:

* make mapping easy for non-specialists
* return valid `sf` objects
* avoid forcing users to manually join shapefiles
* provide clean default cartography

---

# Suggested Package Structure

spain2Rep/
├── DESCRIPTION
├── NAMESPACE
├── R/
│   ├── rep_data.R
│   ├── rep_plot.R
│   ├── download.R
│   ├── validation.R
│   ├── spatial.R
│   ├── utils.R
│   └── metadata.R
├── man/
├── tests/
├── data-raw/
├── README.md
├── LICENSE
├── vignettes/
└── inst/

---

# Data Philosophy

The package should:

* return tidy data
* preserve original values
* preserve original variable names whenever possible
* harmonize metadata across years
* make minimal assumptions about downstream analyses

The package should prioritize reproducibility and transparency.

---

# Suggested Dependencies

Core dependencies:

* dplyr
* tibble
* readr
* httr2
* cli
* sf
* ggplot2

Optional future dependencies:

* tmap
* leaflet
* plotly
* arrow

---

# Documentation Standards

Every exported function should include:

* Description
* Arguments
* Return value
* Examples
* Source attribution

The package should include:

* README examples
* introductory vignette
* data dictionary vignette
* mapping vignette

---

# Example User Workflow

```r id="4w3gvz"
library(spain2Rep)

# Load tabular data (municipality level)
data <- rep_data(year = 1936)

# Load spatial data
map_data <- rep_data(
  year = 1936,
  geometry = TRUE
)

# Pipe-friendly workflow (turnout and vote-share columns are on a 0-100 scale)
rep_data(year = 1936) |>
  dplyr::filter(turnout_real > 70)

# Plot turnout
rep_plot(
  map_data,
  variable = "turnout_real"
)

# Plot vote share
rep_plot(
  map_data,
  variable = "pct_combined_left_coalition"
)

# District-level data (the only level with 1931 coverage)
dist_1931 <- rep_data(year = 1931, level = "district")
```

---

# Design Principles

The package API should be:

* intuitive
* readable
* stable over time
* tidyverse-friendly
* easy for non-specialists

Prefer explicit and simple syntax over overly clever abstractions.

The package should emphasize:

* accessibility
* reproducibility
* transparency
* high-quality documentation

---

# Metadata and Citation

The package should include:

* citation information
* source URLs
* attribution to the Electoral Atlas project
* versioned dataset releases

Users should be encouraged to cite both:

* the package
* the Electoral Atlas project

---

# Testing

Use `testthat`.

Tests should cover:

* valid year filtering
* invalid years
* district-region validation
* download integrity
* spatial joins
* sf object validity
* plotting functions
* missing values
* backward compatibility

---

# Style Guide

Use:

* snake_case
* tidyverse style guide
* roxygen2 documentation
* explicit error messages via `cli`

Prefer readable code over compact code.

---

# Long-Term Vision

`spain2Rep` should become the canonical R interface for accessing, mapping, and analyzing electoral and contextual data from the Spanish Second Republic.
