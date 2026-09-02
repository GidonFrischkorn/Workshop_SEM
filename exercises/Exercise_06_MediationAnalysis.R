# =============================================================================
# Exercise 6: Mediation Analysis
# Day 2 Afternoon | ~45 minutes
# =============================================================================
# In this exercise you will:
#   (A) Fit a mediation model with latent variables
#   (B) Interpret direct, indirect, and total effects
#   (C) Practice writing up SEM results for a paper
# =============================================================================

pacman::p_load(lavaan, semPlot, here)

# =============================================================================
# The Data: PoliticalDemocracy
# =============================================================================
# Classic SEM dataset from Bollen (1989) with three latent constructs:
#   eco60:  Industrialization in 1960 (indicators: x1, x2, x3)
#   dem60:  Democracy in 1960 (indicators: y1, y2, y3, y4)
#   dem65:  Democracy in 1965 (indicators: y5, y6, y7, y8)
#
# Research question: Does industrialization affect democracy in 1965
# directly, or is this effect mediated through democracy in 1960?

?PoliticalDemocracy
data <- PoliticalDemocracy
str(data)

# =============================================================================
# Part A: Fit the Mediation Model (15 min)
# =============================================================================

model_syntax <- readLines(here("models", "MediationModel.txt"))
cat(model_syntax, sep = "\n")

# Q: Before fitting, identify from the syntax:
#    - What is the predictor (X)?
#    - What is the mediator (M)?
#    - What is the outcome (Y)?
#    - What does 'a', 'b', 'c' label?
#    - What does 'med := a * b' compute?

# The product a*b is not normally distributed, so the default (delta-method)
# standard error and CI for the indirect effect are only approximations.
# Bootstrap the standard errors instead (1000 draws take about a minute;
# use 5000 for a paper).
fit_mediation <- sem(model_syntax, data = data,
                     se = "bootstrap", bootstrap = 1000)

summary(fit_mediation, fit.measures = TRUE, standardized = TRUE)

# Percentile bootstrap CIs for the defined parameters:
parameterEstimates(fit_mediation, boot.ci.type = "perc")[
  parameterEstimates(fit_mediation)$op == ":=", ]

# Visualize the model
semPaths(fit_mediation,
         whatLabels = "std",
         layout = "tree2",
         edge.label.cex = 1.0,
         sizeMan = 7,
         sizeLat = 10)

# Task: Extract the key effects
params <- parameterEstimates(fit_mediation)

cat("\n--- Key Path Coefficients ---\n")
key_params <- subset(params, label %in% c("a", "b", "c", "med", "total"))
print(key_params[, c("label", "est", "se", "z", "pvalue", "ci.lower", "ci.upper")])

# Q1: Is the indirect effect (med) significant? How large is it
#     compared to the direct effect (c)?
#
# Q2: Is the direct effect (c) still distinguishable from zero after
#     accounting for the indirect path? Report both effects with their
#     CIs -- the labels "full" and "partial" mediation are no longer
#     recommended (they turn a continuous quantity into a p-value verdict).
#
# Q2b: The indirect effect is a causal quantity only under assumptions the
#     data cannot check: no unmeasured confounding of X-M, X-Y and, above
#     all, M-Y. Which variables might confound dem60 -> dem65 here?
#
# Q3: What proportion of the total effect is mediated?
#     Compute: indirect / total

proportion_mediated <- subset(params, label == "med")$est /
                       subset(params, label == "total")$est
cat("\nProportion mediated:", round(proportion_mediated, 3), "\n")


# =============================================================================
# Part B: Modification Indices (15 min)
# =============================================================================

# Modification indices suggest how much chi-square would improve if you
# freed a currently fixed parameter.
mi <- modindices(fit_mediation, sort. = TRUE, minimum.value = 5)
print(head(mi, 15))

# Q4: Which parameters would most improve model fit if freed?
#     Do these suggestions make substantive sense?

# Q5: The residual correlations (y1 ~~ y5, y2 ~~ y6, etc.) are already
#     in the model. Why? (Hint: y1 and y5 measure the same thing at
#     different time points)

# Caution about modification indices:
# Q6: If you free every parameter suggested by modification indices,
#     what are the risks? When should you follow modification indices
#     vs. when should you resist? Think about:
#     - Theoretical justification
#     - Capitalization on chance
#     - Confirmatory vs. exploratory use of SEM


# =============================================================================
# Part C: Writing Up Results (15 min)
# =============================================================================
# Practice reporting SEM results as you would in a journal article.

# Collect all the numbers you need:
fm <- fitMeasures(fit_mediation,
                  c("chisq", "df", "pvalue", "cfi", "rmsea",
                    "rmsea.ci.lower", "rmsea.ci.upper", "srmr"))
cat("\n--- Fit Indices for Reporting ---\n")
print(round(fm, 3))

std_params <- standardizedSolution(fit_mediation)
std_paths <- subset(std_params, label %in% c("a", "b", "c", "med", "total"))
print(std_paths[, c("label", "est.std", "se", "pvalue", "ci.lower", "ci.upper")])

# Task: Write a brief Results paragraph (3-5 sentences) reporting:
#   1. Model fit (chi-square, df, p, CFI, RMSEA with CI, SRMR)
#   2. The direct effect of eco60 on dem65
#   3. The indirect effect through dem60, with its bootstrap CI
#   4. The proportion of the total effect that is indirect
#
# Use this template as a starting point:
#
# "The mediation model showed [acceptable/good/poor] fit to the data,
#  chi-square(df) = ___, p = ___, CFI = ___, RMSEA = ___ [90% CI: __, __],
#  SRMR = ___. Industrialization in 1960 had a direct effect on democracy
#  in 1965 of beta = ___, 95% bootstrap CI [___, ___], and an indirect
#  effect through democracy in 1960 of beta = ___, 95% bootstrap CI
#  [___, ___] (1000 bootstrap samples). Approximately ___% of the total
#  effect was indirect. The causal interpretation of the indirect effect
#  assumes no unmeasured confounding of the democracy-1960 to
#  democracy-1965 path."
#
# Write your paragraph here as a comment:
#
#
#
