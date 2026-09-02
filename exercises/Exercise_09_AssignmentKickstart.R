# =============================================================================
# Exercise 9: Assignment Kickstart
# Day 3 Afternoon | ~60 minutes
# =============================================================================
# In this exercise you will work through the assignment analysis step by
# step. By the end, you should have a working analysis pipeline that you
# can refine for your final submission.
#
# Research questions:
#   1. Do complex span and updating tasks measure different aspects of
#      working memory capacity?
#   2. Do complex span and updating contribute EQUALLY to reasoning
#      ability? (A claim about the model -> test it with a constraint.)
#   (Optional) 3. Is the measurement model invariant across universities?
# =============================================================================

pacman::p_load(lavaan, semPlot, readxl, here)

# =============================================================================
# Step 1: Data Preparation (10 min)
# =============================================================================

# Missing scores are stored as the text "NA" in the spreadsheet -- tell
# read_xlsx() so, otherwise every column is read as character.
dat <- read_xlsx(here("data", "Data_Assignment.xlsx"), na = c("", "NA"))

# Define variable sets (using cleaned Z-scored versions)
wmc_vars <- c("SymSpanScore_Z", "RotspanPartialScore_Z",
              "ReadSpanFacScore_Z", "LNSscore_Z")

upd_vars <- c("SpatialNback_Z", "LetterNback_Z",
              "Keeptrack_Z", "ToneMonitoring_Z")

rea_vars <- c("Ravens_Z", "Cattels_Z",
              "LetterSets_Z", "NumSeries_Z")

all_vars <- c(wmc_vars, upd_vars, rea_vars)

# Check sample size and missing data
cat("Total N:", nrow(dat), "\n")
cat("Complete cases:", sum(complete.cases(dat[, all_vars])), "\n\n")

# Descriptive statistics
cat("--- Descriptive Statistics ---\n")
desc <- data.frame(
  Variable = all_vars,
  M = sapply(dat[, all_vars], mean, na.rm = TRUE),
  SD = sapply(dat[, all_vars], sd, na.rm = TRUE),
  Min = sapply(dat[, all_vars], min, na.rm = TRUE),
  Max = sapply(dat[, all_vars], max, na.rm = TRUE),
  N_miss = sapply(dat[, all_vars], function(x) sum(is.na(x)))
)
desc[, -1] <- round(desc[, -1], 2)
print(desc, row.names = FALSE)

# Correlation matrix
cat("\n--- Correlation Matrix ---\n")
round(cor(dat[, all_vars], use = "pairwise.complete.obs"), 2)


# =============================================================================
# Step 2: Separate Measurement Models (15 min)
# =============================================================================
# Start by checking each construct separately before combining.

# WMC measurement model
model_wmc <- "
  WMC =~ SymSpanScore_Z + RotspanPartialScore_Z +
         ReadSpanFacScore_Z + LNSscore_Z
"

fit_wmc <- cfa(model_wmc, data = dat, std.lv = TRUE,
               missing = "fiml")

cat("\n--- WMC Measurement Model ---\n")
summary(fit_wmc, fit.measures = TRUE, standardized = TRUE)

# Q: Are all loadings significant and in the expected direction?
#    Is the model just-identified (df = 2) or over-identified?
#    Note: with 4 indicators, a 1-factor CFA has only 2 df.

# Updating measurement model
model_upd <- "
  UPD =~ SpatialNback_Z + LetterNback_Z +
         Keeptrack_Z + ToneMonitoring_Z
"

fit_upd <- cfa(model_upd, data = dat, std.lv = TRUE,
               missing = "fiml")

cat("\n--- Updating Measurement Model ---\n")
summary(fit_upd, fit.measures = TRUE, standardized = TRUE)

# Reasoning measurement model
model_rea <- "
  REA =~ Ravens_Z + Cattels_Z +
         LetterSets_Z + NumSeries_Z
"

fit_rea <- cfa(model_rea, data = dat, std.lv = TRUE,
               missing = "fiml")

cat("\n--- Reasoning Measurement Model ---\n")
summary(fit_rea, fit.measures = TRUE, standardized = TRUE)


# =============================================================================
# Step 3: Combined 3-Factor CFA (15 min)
# =============================================================================
# Research Question 1: Do WMC and Updating measure different constructs?

model_3factor <- "
  # Measurement model
  WMC =~ SymSpanScore_Z + RotspanPartialScore_Z +
         ReadSpanFacScore_Z + LNSscore_Z
  UPD =~ SpatialNback_Z + LetterNback_Z +
         Keeptrack_Z + ToneMonitoring_Z
  REA =~ Ravens_Z + Cattels_Z +
         LetterSets_Z + NumSeries_Z
"

fit_3factor <- cfa(model_3factor, data = dat, std.lv = TRUE,
                   missing = "fiml")

cat("\n--- 3-Factor CFA ---\n")
summary(fit_3factor, fit.measures = TRUE, standardized = TRUE)

# Visualize
semPaths(fit_3factor,
         whatLabels = "std",
         layout = "tree",
         edge.label.cex = 0.9,
         sizeMan = 6,
         sizeLat = 10)

# Compare to a 2-factor model (WMC + Updating combined)
model_2factor <- "
  # WMC and Updating combined into one factor
  WMCUPD =~ SymSpanScore_Z + RotspanPartialScore_Z +
            ReadSpanFacScore_Z + LNSscore_Z +
            SpatialNback_Z + LetterNback_Z +
            Keeptrack_Z + ToneMonitoring_Z
  REA =~ Ravens_Z + Cattels_Z +
         LetterSets_Z + NumSeries_Z
"

fit_2factor <- cfa(model_2factor, data = dat, std.lv = TRUE,
                   missing = "fiml")

cat("\n--- Model Comparison: 3-Factor vs. 2-Factor ---\n")
lavTestLRT(fit_2factor, fit_3factor)

cat("\n3-Factor fit:\n")
fitMeasures(fit_3factor, c("chisq", "df", "pvalue", "cfi", "rmsea", "srmr"))
cat("\n2-Factor fit:\n")
fitMeasures(fit_2factor, c("chisq", "df", "pvalue", "cfi", "rmsea", "srmr"))

# Q: Does the 3-factor model fit significantly better than the 2-factor
#    model? What does this tell you about Research Question 1?


# =============================================================================
# Step 4: Structural Model (15 min)
# =============================================================================
# Research Question 2: How do WMC and Updating relate to Reasoning?

model_structural <- "
  # Measurement model
  WMC =~ SymSpanScore_Z + RotspanPartialScore_Z +
         ReadSpanFacScore_Z + LNSscore_Z
  UPD =~ SpatialNback_Z + LetterNback_Z +
         Keeptrack_Z + ToneMonitoring_Z
  REA =~ Ravens_Z + Cattels_Z +
         LetterSets_Z + NumSeries_Z

  # Structural model: WMC and Updating predict Reasoning
  REA ~ WMC + UPD
"

fit_structural <- sem(model_structural, data = dat, std.lv = TRUE,
                      missing = "fiml")

cat("\n--- Structural Model ---\n")
summary(fit_structural, fit.measures = TRUE, standardized = TRUE)

semPaths(fit_structural,
         whatLabels = "std",
         layout = "tree2",
         edge.label.cex = 0.9,
         sizeMan = 6,
         sizeLat = 10)

# Q: Are both WMC and Updating significant predictors of Reasoning?
#    How much variance in Reasoning is explained (R-squared)?
#    Which LOOKS like the stronger predictor?

# "Equally" is a hypothesis about the model, so test it as one: give both
# paths the same label, which forces them to be equal, and compare the
# constrained model to the free one with a likelihood-ratio test.
model_equal <- "
  WMC =~ SymSpanScore_Z + RotspanPartialScore_Z +
         ReadSpanFacScore_Z + LNSscore_Z
  UPD =~ SpatialNback_Z + LetterNback_Z +
         Keeptrack_Z + ToneMonitoring_Z
  REA =~ Ravens_Z + Cattels_Z +
         LetterSets_Z + NumSeries_Z

  # Same label = same value: the equality claim
  REA ~ b*WMC + b*UPD
"

fit_equal <- sem(model_equal, data = dat, std.lv = TRUE,
                 missing = "fiml")

cat("\n--- RQ2: equal contributions? ---\n")
lavTestLRT(fit_equal, fit_structural)

# Q: Does constraining the two paths to be equal worsen fit
#    significantly? What is your answer to Research Question 2, and how
#    would you phrase it with the two unconstrained coefficients and the
#    test result together?


# =============================================================================
# Step 5: Troubleshooting & Next Steps (5 min)
# =============================================================================
# If your model doesn't fit well, consider:

# Check modification indices
mi <- modindices(fit_3factor, sort. = TRUE, minimum.value = 5)
cat("\n--- Top Modification Indices ---\n")
print(head(mi, 10))

# Discussion:
# - Are any cross-loadings suggested? Do they make substantive sense?
# - Should you consider allowing residual correlations between
#   indicators from the same task type (e.g., two N-back tasks)?
# - Would a bifactor model be appropriate here?
#
# For your assignment, you should now:
# 1. Decide on your final measurement model
# 2. Evaluate and report model fit
# 3. Test the structural relationships
# 4. (Optional) Test measurement invariance across universities
# 5. Write up Methods and Results (max 10 pages)
