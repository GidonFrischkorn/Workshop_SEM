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
# If you're interested in longitudinal SEM, try the latent change score
# model on the example data in LatChange_data.txt: two indicators, each
# measured at pre, post and follow-up (n = 300). This is an advanced topic
# not covered in the main lectures -- the Day 3 outlook on models for
# change shows where it fits.

# data_lc <- read.table(here("data", "LatChange_data.txt"),
#                       header = TRUE, sep = "\t")
# model_lc <- readLines(here("models", "LatChangeModel.txt"))
# fit_lc <- sem(model_lc, data = data_lc)
# summary(fit_lc, fit.measures = TRUE, standardized = TRUE)


# =============================================================================
# Option E: Your Own Data
# =============================================================================
# Apply the workflow of Exercise 9 to a dataset of your own: the
# measurement model first, the structural model second. Bring
# de-identified data only and keep the file on your own machine.
#
# Three checks before the first model save most of the trouble:
#   1. Every model variable is numeric.
#   2. You know how much is missing per variable.
#   3. The variances are on a similar scale. lavaan warns when some are
#      more than 1000 times larger than others; rescale those variables
#      (for example from milliseconds to seconds).

# own  <- read.csv("path/to/your_data.csv")   # or read_xlsx(), haven::read_sav()
# vars <- c("item1", "item2", "item3", "item4", "item5", "item6")
#
# str(own[vars])
# nrow(own)
# colSums(is.na(own[vars]))
# round(vapply(own[vars], var, numeric(1), na.rm = TRUE), 2)
#
# # Step 1: measurement model. Replace the factor and item names with yours.
# model_own <- "
#   F1 =~ item1 + item2 + item3
#   F2 =~ item4 + item5 + item6
# "
#
# # Continuous indicators, or items with five or more categories and mild
# # skew: robust ML, with FIML for the missing values.
# fit_own <- cfa(model_own, data = own, std.lv = TRUE,
#                estimator = "MLR", missing = "fiml")
# summary(fit_own, fit.measures = TRUE, standardized = TRUE)
#
# # Items with four or fewer categories, or a strong ceiling or floor:
# # declare them as ordered (elective module C). lavaan then uses WLSMV and
# # drops incomplete cases, so compare the number of cases used with nrow(own).
# fit_own_ord <- cfa(model_own, data = own, std.lv = TRUE, ordered = vars)
# lavInspect(fit_own_ord, "nobs")
# summary(fit_own_ord, fit.measures = TRUE, standardized = TRUE)
#
# # Step 2: add the structural paths once the measurement model holds.
# model_own_sem <- paste(model_own, "F2 ~ F1", sep = "\n")
# fit_own_sem <- sem(model_own_sem, data = own, std.lv = TRUE,
#                    estimator = "MLR", missing = "fiml")
# summary(fit_own_sem, fit.measures = TRUE, standardized = TRUE)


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
