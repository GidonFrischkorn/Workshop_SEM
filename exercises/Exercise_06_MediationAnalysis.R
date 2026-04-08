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

fit_mediation <- sem(model_syntax, data = data)

summary(fit_mediation, fit.measures = TRUE, standardized = TRUE)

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
# Q2: Is the direct effect (c) still significant after accounting for
#     mediation? What does this tell you about the type of mediation
#     (full vs. partial)?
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
#   3. The indirect effect through dem60
#   4. Whether mediation is full or partial
#
# Use this template as a starting point:
#
# "The mediation model showed [acceptable/good] fit to the data,
#  chi-square(df) = ___, p = ___, CFI = ___, RMSEA = ___ [90% CI: __, __],
#  SRMR = ___. Industrialization in 1960 had a significant [direct/indirect]
#  effect on democracy in 1965 (beta = ___, p = ___). The indirect effect
#  through democracy in 1960 was [significant/non-significant]
#  (beta = ___, 95% CI [___, ___]), suggesting [full/partial] mediation.
#  Approximately ___% of the total effect was mediated."
#
# Write your paragraph here as a comment:
#
#
#
