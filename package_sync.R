# --- Export currently installed packages to a text file ---
installed <- rownames(installed.packages())
writeLines(installed, "installed_packages.txt")

# --- Import the list back in ---
required_packages <- readLines("installed_packages.txt")

# --- Compare against what's currently installed and install any that are missing ---
currently_installed <- rownames(installed.packages())
missing_packages <- setdiff(required_packages, currently_installed)

# --- Split missing packages into CRAN vs. non-CRAN ---
cran_available <- rownames(available.packages(repos = getOption("repos")))

missing_cran <- intersect(missing_packages, cran_available)
missing_non_cran <- setdiff(missing_packages, cran_available)

if (length(missing_cran) > 0) {
  install.packages(missing_cran)
} else {
  message("All CRAN packages are already installed.")
}

if (length(missing_non_cran) > 0) {
  message(
    "The following missing packages were not found on CRAN and were not installed:\n",
    paste(missing_non_cran, collapse = ", ")
  )
}
