# =============================================================================
# Exercise 3: Competing Factor Structures
# Day 1 Afternoon | ~45 minutes
# =============================================================================
# In this exercise you will:
#   (A) Fit hierarchical and bifactor models to the HolzingerSwineford data
#   (B) Compare factor structures using fit indices
#   (C) Interpret what each structure implies about the constructs
# =============================================================================

pacman::p_load(lavaan, semPlot, here)

data <- HolzingerSwineford1939


# =============================================================================
# Part A: Hierarchical (Higher-Order) Model (15 min)
# =============================================================================
# A hierarchical model posits that the correlations between first-order
# factors (visual, textual, speed) are explained by a single higher-order
# factor (general ability).

model_hierarchical <- readLines(here("models", "HS_hierarchical.txt"))
cat(model_hierarchical, sep = "\n")

# Q: In this model, how does general ability influence observed test scores?
#    (Hint: the influence is indirect, through the first-order factors)

fit_hierarchical <- cfa(model_hierarchical, data = data, std.lv = TRUE)
summary(fit_hierarchical, fit.measures = TRUE, standardized = TRUE)

# Visualize the hierarchical structure
semPaths(fit_hierarchical,
         whatLabels = "std",
         layout = "tree2",
         edge.label.cex = 1.0,
         sizeMan = 7,
         sizeLat = 10,
         title = TRUE)

# Task: Extract the second-order loadings
params_hier <- standardizedSolution(fit_hierarchical)
second_order <- subset(params_hier, op == "=~" & lhs == "general")
second_order[, c("lhs", "rhs", "est.std", "ci.lower", "ci.upper")]

# Q1: Which first-order factor is most strongly related to general ability?
#     Which is least related?
# Q2: How much of each first-order factor's variance is explained by the
#     general factor? (Square the loading to get R^2)


# =============================================================================
# Part B: Bifactor Model (15 min)
# =============================================================================
# A bifactor model posits that each indicator loads on both a general factor
# AND a specific (group) factor. The general and specific factors are
# orthogonal (uncorrelated).

# Step 1: the textbook ("full") bifactor -- every domain gets a specific factor
model_bifactor_full <- "
  general =~ x1 + x2 + x3 + x4 + x5 + x6 + x7 + x8 + x9
  visual  =~ x1 + x2 + x3
  textual =~ x4 + x5 + x6
  speed   =~ x7 + x8 + x9
"

# Note: bifactor models require orthogonal = TRUE to constrain the
# correlations between general and specific factors to zero
fit_bifactor_full <- cfa(model_bifactor_full, data = data, std.lv = TRUE,
                         orthogonal = TRUE)

summary(fit_bifactor_full, fit.measures = TRUE, standardized = TRUE)

# Q: Read the warning and look at the visual loadings and the residual
#    variances. What went wrong? (Hint: visual -> x1 is about -1.2 with a
#    standard error above 3, and one residual variance is negative.)
#    The model has 18 df, so it is identified on paper -- but three weak
#    indicators leave nothing for the visual specific factor once the
#    general factor is in. This is EMPIRICAL underidentification.

# Step 2: the principled repair -- bifactor-(S-1) (Eid & Koch, 2014):
# one domain becomes the reference and gets no specific factor. The general
# factor is then "ability as measured by the visual tests", and the two
# specific factors are what textual and speed add beyond it.
model_bifactor <- readLines(here("models", "HS_BiFactor.txt"))
cat(model_bifactor, sep = "\n")

fit_bifactor <- cfa(model_bifactor, data = data, std.lv = TRUE,
                    orthogonal = TRUE)

summary(fit_bifactor, fit.measures = TRUE, standardized = TRUE)

# Q: Does this version converge without warnings? Why does dropping ONE
#    specific factor change the meaning of the general factor?

semPaths(fit_bifactor,
         whatLabels = "std",
         layout = "tree2",
         edge.label.cex = 1.0,
         sizeMan = 7,
         sizeLat = 10,
         bifactor = "genAbility")

# Task: Examine general and specific factor loadings
params_bi <- standardizedSolution(fit_bifactor)
bi_loadings <- subset(params_bi, op == "=~")
bi_loadings[, c("lhs", "rhs", "est.std", "pvalue")]

# Q3: For each indicator, compare the loading on the general factor vs.
#     the specific factor. Which indicators are driven more by general
#     ability, and which are more specific to their domain?
#
# Q4: If a specific factor's loadings are all near zero, what does this
#     mean? Is that specific factor adding value to the model?


# =============================================================================
# Part C: Compare All Factor Structures (15 min)
# =============================================================================
# Let's compare all models from Exercise 2 and this exercise.

# Re-fit the correlated 3-factor model for comparison
model_3factor <- readLines(here("models", "HS_model.txt"))
fit_3factor <- cfa(model_3factor, data = data, std.lv = TRUE)

model_1factor <- readLines(here("models", "HS_singleFactor.txt"))
fit_1factor <- cfa(model_1factor, data = data, std.lv = TRUE)

# Build a comparison table
models <- list(
  "1-Factor"      = fit_1factor,
  "3-Factor"      = fit_3factor,
  "Hierarchical"  = fit_hierarchical,
  "Bifactor"      = fit_bifactor
)

fit_indices <- c("chisq", "df", "pvalue", "cfi", "rmsea", "aic", "bic")

comparison <- do.call(rbind, lapply(names(models), function(name) {
  fm <- fitMeasures(models[[name]], fit_indices)
  data.frame(Model = name, t(round(fm, 3)))
}))
print(comparison, row.names = FALSE)

# Nested model comparisons where applicable:
cat("\n--- 1-Factor vs. 3-Factor ---\n")
lavTestLRT(fit_1factor, fit_3factor)

cat("\n--- 3-Factor vs. Hierarchical ---\n")
lavTestLRT(fit_3factor, fit_hierarchical)

# The hierarchical model IS nested in the bifactor model: a higher-order
# model is a bifactor model with a proportionality constraint on the
# general and specific loadings within each domain (Yung, Thissen &
# McLeod, 1999; Gignac, 2016). So the LRT is legitimate here too -- and the
# bifactor can never fit worse.
cat("\n--- Hierarchical vs. Bifactor-(S-1) ---\n")
lavTestLRT(fit_bifactor, fit_hierarchical)

# Interpretation Questions:
# Q5: Which model fits best according to CFI and RMSEA? Which fits best
#     according to AIC and BIC?
#
# Q6: The hierarchical model has the same fit as the 3-factor model.
#     Why? (Hint: count the degrees of freedom and think about what
#     constraints each model adds)
#
# Q7: When would you choose a hierarchical model over a correlated-factors
#     model? When would a bifactor model be more appropriate? Think about
#     what theoretical question each model answers -- and remember that
#     "the bifactor fits better" is not by itself an argument for it.
#
# Q8: For the assignment data (Working Memory, Updating, Reasoning):
#     Which factor structure would you hypothesize? Why?
