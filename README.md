# spain2Rep

<p align="center">
	<img src="images/spain2Rep_hex.png" alt="spain2Rep hex sticker" width="220" />
</p>

R package for accessing and mapping electoral data from the Spanish Second Republic.

## Project Goal

### Mapping democracy at the municipal level

This project provides a reproducible data interface to the Electoral Atlas of the Spanish Second Republic, making it easy to download, filter, and map election results at municipal and district scale.

The atlas presents the results of the three general elections held during the Spanish Second Republic at the municipality and electoral-district level. By mapping electoral geography across all of Spain, it reveals territorial patterns of political support and the deep political divisions that shaped the Republic's fate.

Public results are available here:

https://www.tonirodon.cat/second-republic-atlas/en/

### Electoral Atlas of the Spanish Second Republic

**Elections, municipality level** (`rep_data(level = "municipality")`, vote shares grouped by ideological platform):
- 1933, 1936 ✓ available

**Elections, district level** (`rep_data(level = "district")`, vote shares grouped by platform, plus optional `detail = "candidates"` for individual candidates):
- 1931, 1933, 1936 ✓ available

**Referendums** (municipal level):
- 1933 Basque Country Statute ✓ available
- 1936 Galicia Statute ✓ available

Approximately 9,000 municipalities and 60 electoral districts, years covered: 1931–1936. Precinct-level raw results exist in the underlying Atlas but are not bundled with this package (they are far larger than a package should ship and have no matching precinct-level map).

## Installation (development)

```r
# install.packages("pak")
pak::pak("tonirc/spain2Rep")
```

## Quick Example

```r
library(spain2Rep)

# 1936 election data, municipality level (default)
data_1936 <- rep_data(year = 1936)
map_1936  <- rep_data(year = 1936, geometry = TRUE)
rep_plot(map_1936, variable = "turnout_real")

# District-level data, including 1931 (not available at municipality level)
dist_1931 <- rep_data(year = 1931, level = "district")

# District-level candidate detail (no geometry)
candidates_1936 <- rep_data(year = 1936, level = "district", detail = "candidates")

# 1933 Basque Country Statute referendum
ref_1933     <- rep_data(year = 1933, type = "referendum")
ref_map_1933 <- rep_data(year = 1933, type = "referendum", geometry = TRUE)
rep_plot(ref_map_1933, variable = "pct_favorable")

# 1936 Galicia Statute referendum
ref_1936     <- rep_data(year = 1936, type = "referendum")
ref_map_1936 <- rep_data(year = 1936, type = "referendum", geometry = TRUE)
rep_plot(ref_map_1936, variable = "perc_ayes")
```

## Acknowledgments

<p>
	<img src="images/ministerio-logo.png" alt="Ministerio logo" width="260" />
	<img src="images/upf-logo.png" alt="UPF logo" width="260" />
</p>
