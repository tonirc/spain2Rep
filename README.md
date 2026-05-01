# spain2Rep

<p align="center">
	<img src="images/spain2Rep_hex.png" alt="spain2Rep hex sticker" width="220" />
</p>

R package for accessing and mapping electoral data from the Spanish Second Republic.

## Project Goal

### Mapping democracy at the municipal level

This project provides a reproducible data interface to the Electoral Atlas of the Spanish Second Republic, making it easy to download, filter, and map election results at municipal scale.

The atlas presents the results of the three general elections held during the Spanish Second Republic at the municipality level. By mapping electoral geography across all of Spain, it reveals territorial patterns of political support and the deep political divisions that shaped the Republic's fate.

Public results are available here:

https://www.tonirodon.cat/second-republic-atlas/en/

### Electoral Atlas of the Spanish Second Republic

- Municipal election results: 1931, 1933, 1936
- Elections: 3
- Municipalities: approximately 9,000
- Years covered: 1931-36

## Installation (development)

```r
# install.packages("pak")
pak::pak("tonirodon/spain2Rep")
```

## Data Source Path

During this initial architecture stage, data are expected in one of these locations:

1. `Sys.getenv("SPAIN2REP_DATA_DIR")`
2. `getOption("spain2Rep.data_dir")`
3. `../Website/data` relative to package root
4. `inst/extdata` inside the package

Set the option explicitly for reproducibility:

```r
options(spain2Rep.data_dir = "/absolute/path/to/Website/data")
```

## Quick Example

```r
library(spain2Rep)

data_1936 <- rep_data(year = 1936)
map_1936 <- rep_data(year = 1936, geometry = TRUE)

rep_plot(map_1936, variable = "turnout_1936")
```

## Acknowledgments

<p>
	<img src="images/ministerio-logo.png" alt="Ministerio logo" width="260" />
	<img src="images/upf-logo.png" alt="UPF logo" width="260" />
</p>
