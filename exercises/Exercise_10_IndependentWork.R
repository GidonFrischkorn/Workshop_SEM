# =============================================================================
# Exercise 10: Independent Assignment Work
# Day 3 Afternoon | ~90 minutes
# =============================================================================
# Use this time to work on your assignment independently. The instructor
# is available for questions and troubleshooting.
#
# Below are templates for optional extensions you can explore.
# =============================================================================

pacman::p_load(lavaan, blavaan, semPlot, readxl, here)

# Missing scores are stored as the text "NA" in the spreadsheet -- tell
# read_xlsx() so, otherwise every column is read as character.
dat <- read_xlsx(here("data", "Data_Assignment.xlsx"), na = c("", "NA"))

# =============================================================================
# Option A: Measurement Invariance Across Universities
# =============================================================================
# Test whether the measurement model works equivalently across
# universities. Use what you learned in Exercise 7.

# model_3factor <- "
#   WMC =~ SymSpanScore_Z + RotspanPartialScore_Z +
#          ReadSpanFacScore_Z + LNSscore_Z
#   UPD =~ SpatialNback_Z + LetterNback_Z +
#          Keeptrack_Z + ToneMonitoring_Z
#   REA =~ Ravens_Z + Cattels_Z +
#          LetterSets_Z + NumSeries_Z
# "
#
# fit_config <- cfa(model_3factor, data = dat, group = "uni",
#                   std.lv = TRUE, missing = "fiml")
# fit_metric <- cfa(model_3factor, data = dat, group = "uni",
#                   std.lv = TRUE, missing = "fiml",
#                   group.equal = "loadings")
# fit_scalar <- cfa(model_3factor, data = dat, group = "uni",
#                   std.lv = TRUE, missing = "fiml",
#                   group.equal = c("loadings", "intercepts"))
#
# lavTestLRT(fit_config, fit_metric, fit_scalar)


# =============================================================================
# Option B: Alternative Factor Structures
# =============================================================================
# Test whether a bifactor or hierarchical model fits better. Remember
# Exercise 3: a full bifactor with few indicators per specific factor can
# be empirically underidentified (Heywood cases, huge SEs). If that
# happens here, drop one specific factor (bifactor-(S-1)) and justify
# which domain serves as the reference.

# model_bifactor <- "
#   # General WM factor
#   gWM =~ SymSpanScore_Z + RotspanPartialScore_Z +
#          ReadSpanFacScore_Z + LNSscore_Z +
#          SpatialNback_Z + LetterNback_Z +
#          Keeptrack_Z + ToneMonitoring_Z
#
#   # Specific factors
#   sWMC =~ SymSpanScore_Z + RotspanPartialScore_Z +
#           ReadSpanFacScore_Z + LNSscore_Z
#   sUPD =~ SpatialNback_Z + LetterNback_Z +
#           Keeptrack_Z + ToneMonitoring_Z
#
#   # Reasoning
#   REA =~ Ravens_Z + Cattels_Z +
#          LetterSets_Z + NumSeries_Z
#
#   # Structural: only general WM predicts reasoning
#   REA ~ gWM
# "
#
# fit_bifactor <- sem(model_bifactor, data = dat, std.lv = TRUE,
#                     orthogonal = TRUE, missing = "fiml")
# summary(fit_bifactor, fit.measures = TRUE, standardized = TRUE)


# =============================================================================
# Option C: Bayesian Estimation of Your Preferred Model
# =============================================================================
# Re-estimate your best model using blavaan.

# fit_bayes <- bsem(model_structural, data = dat, std.lv = TRUE,
#                   missing = "fiml", sample = 1000, burnin = 500)
# summary(fit_bayes, standardized = TRUE)


# =============================================================================
# Option D: Latent Change Score Model (Bonus)
# =============================================================================
# If you're interested in longitudinal SEM, try the latent change model
# using the BMW3 dataset. This is an advanced topic not covered in
# the main lectures -- see the background_literature folder for references.

# data_lc <- read.table(here("data", "LatChange_data.txt"),
#                       header = TRUE, sep = "\t")
# model_lc <- readLines(here("models", "LatChangeModel.txt"))
# fit_lc <- sem(model_lc, data = data_lc)
# summary(fit_lc, fit.measures = TRUE, standardized = TRUE)


# =============================================================================
# Checklist for Your Assignment Submission
# =============================================================================
# [ ] Methods section describing your sample, measures, and analytic
#     approach (which models, which estimator, how you handle missing data)
# [ ] Results section with:
#     [ ] Descriptive statistics and correlations
#     [ ] Measurement model evaluation (fit indices, loadings)
#     [ ] Structural model results (path coefficients, R-squared)
#     [ ] Optional: measurement invariance or alternative models
# [ ] Figures: at least one path diagram
# [ ] Tables: fit indices comparison, parameter estimates
# [ ] R script that reproduces all analyses
# [ ] Data file (Data_Assignment.xlsx or your own data)
# [ ] Everything zipped into one archive
