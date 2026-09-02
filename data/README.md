# Data files

## `Data_Assignment.xlsx`

Cleaned scores of 1280 participants on 12 cognitive tasks (see `Codebook-Assignment.pdf`). Use the `_Z` (cleaned, z-scored) columns for all analyses.

**Missing values are stored as the text `"NA"`.** `readxl::read_xlsx()` does not treat that string as missing by default, so every score column is read as *character* and lavaan refuses the data with "Some model variables are of type character". Always load the file as

```r
dat <- read_xlsx(here("data", "Data_Assignment.xlsx"), na = c("", "NA"))
```

Facts worth knowing before you model: 145 of 1280 participants have at least one missing score (use `missing = "fiml"`); the grouping variable `uni` has five levels with n between 107 and 398.

## `LatChange_data.txt`

Tab-separated pre/post/follow-up scores for the optional latent change score model (`models/LatChangeModel.txt`). Load with `read.table(..., header = TRUE, sep = "\t")`.

## `BMW3_data.csv`

Header only (no rows). The Brief Mind Wandering Scale example on Day 1 is a diagram-only illustration; no data are shipped for it.
