# =============================================================================
# SEM Workshop -- package setup
# Run this script once before the workshop. It installs everything the
# exercises use and reports anything that could not be installed.
# =============================================================================

required <- c(
  # core SEM
  "lavaan", "semTools", "semPlot", "blavaan",
  # data handling and helpers used in the exercise scripts
  "pacman", "here", "readxl", "psych", "corrplot",
  # optional module B (causal thinking)
  "dagitty", "ggdag", "ggplot2",
  # power analysis (mentioned in Day 2)
  "semPower"
)

missing <- setdiff(required, rownames(installed.packages()))

if (length(missing) > 0) {
  message("Installing: ", paste(missing, collapse = ", "))
  install.packages(missing)
} else {
  message("All required packages are already installed.")
}

# blavaan needs a working Stan toolchain (it installs rstan/cmdstanr as
# dependencies). If the line below fails, the frequentist parts of the
# workshop still work; only Module D (Bayesian SEM) needs blavaan.
still_missing <- setdiff(required, rownames(installed.packages()))
if (length(still_missing) > 0) {
  message("Could NOT install: ", paste(still_missing, collapse = ", "),
          "\nPlease bring this message to the first session.")
} else {
  message("Setup complete. lavaan version: ",
          as.character(packageVersion("lavaan")))
}
