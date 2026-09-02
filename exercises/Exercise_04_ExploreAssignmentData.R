# =============================================================================
# Exercise 4: Explore the Assignment Data
# Day 1 Afternoon | ~30 minutes
# =============================================================================
# In this exercise you will:
#   (A) Load and inspect the assignment dataset
#   (B) Examine descriptive statistics and correlations
#   (C) Sketch and specify a hypothesized measurement model
# =============================================================================

pacman::p_load(lavaan, readxl, here)

# =============================================================================
# Part A: Load and Inspect the Data (10 min)
# =============================================================================

# Load the assignment dataset
# Missing scores are stored as the text "NA" in the spreadsheet -- tell
# read_xlsx() so, otherwise every column is read as character.
dat <- read_xlsx(here("data", "Data_Assignment.xlsx"), na = c("", "NA"))

# Overview
str(dat)
head(dat)

# We will use the Z-scored (cleaned) variables for all analyses.
# Define the variable sets by construct:

wmc_vars <- c("SymSpanScore_Z", "RotspanPartialScore_Z",
              "ReadSpanFacScore_Z", "LNSscore_Z")

upd_vars <- c("SpatialNback_Z", "LetterNback_Z",
              "Keeptrack_Z", "ToneMonitoring_Z")

rea_vars <- c("Ravens_Z", "Cattels_Z",
              "LetterSets_Z", "NumSeries_Z")

all_vars <- c(wmc_vars, upd_vars, rea_vars)

# Check for missing data
cat("Sample size:", nrow(dat), "\n")
cat("Missing values per variable:\n")
colSums(is.na(dat[, all_vars]))

cat("\nComplete cases:", sum(complete.cases(dat[, all_vars])), "\n")

# Q: How much data is missing? Is it concentrated in specific variables?
#    How might missing data affect your SEM analyses?


# =============================================================================
# Part B: Descriptive Statistics and Correlations (10 min)
# =============================================================================

# Descriptives
summary(dat[, all_vars])

# Correlation matrix
cor_mat <- cor(dat[, all_vars], use = "pairwise.complete.obs")
round(cor_mat, 2)

# Visualize the correlation matrix
if (requireNamespace("corrplot", quietly = TRUE)) {
  corrplot::corrplot(cor_mat,
                     method = "color",
                     type = "lower",
                     addCoef.col = "black",
                     number.cex = 0.6,
                     tl.cex = 0.7,
                     tl.col = "black")
}

# Q1: Do variables within the same construct correlate more strongly
#     with each other than with variables from other constructs?
#
# Q2: Look at the WMC-Updating correlations. Are these constructs
#     clearly separable, or do they share substantial variance?
#
# Q3: How do WMC and Updating each relate to Reasoning?

# Check the grouping variable for measurement invariance
table(dat$uni)

# Q4: How many universities are represented? Are the group sizes
#     balanced enough for measurement invariance testing?


# =============================================================================
# Part C: Sketch and Specify a Measurement Model (10 min)
# =============================================================================

# Task: Based on the codebook and your data exploration, specify a
#   3-factor CFA model with:
#   - WMC measured by the 4 complex span + LNS tasks
#   - Updating measured by the 4 updating tasks
#   - Reasoning measured by the 4 reasoning tasks
#
# Write the lavaan syntax below. Do NOT fit the model yet -- we will
# do that on Day 3. For now, just practice the specification.

assignment_model <- "
  # Measurement model
  # WMC =~ ...
  # UPD =~ ...
  # REA =~ ...
"

# Once you've written it, check that the syntax parses correctly:
# lavaanify(assignment_model)

# Discussion questions for the group:
# Q5: The research question asks whether complex span and updating
#     measure different aspects of working memory. What does your
#     3-factor model assume about this?
#
# Q6: What alternative factor structures could you test?
#     (Hint: Think about what you learned in Exercise 3)
#
# Q7: How would you test the structural relationship between
#     WMC/Updating and Reasoning? What would you add to the model?
