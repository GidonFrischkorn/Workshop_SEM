# =============================================================================
# Exercise 5: Fit, Evaluate, Compare
# Day 2 Morning | ~45 minutes
# =============================================================================
# In this exercise you will:
#   (A) Simulate data and fit competing models
#   (B) Extract and interpret fit indices
#   (C) Explore how sample size affects fit indices and parameter recovery
# =============================================================================

pacman::p_load(lavaan, here)

# =============================================================================
# Part A: Simulate Data & Fit Competing Models (15 min)
# =============================================================================

# Read the data-generating model (the "true" model)
genModel <- readLines(here("models", "ModelFit_GenModel1.txt"))
cat(genModel, sep = "\n")

# Simulate data with N = 1000
set.seed(2026)
simData <- simulateData(model = genModel, sample.nobs = 1000)

# Read and fit four candidate models
model1 <- readLines(here("models", "ModelFit_Model1.txt"))
model2 <- readLines(here("models", "ModelFit_Model2.txt"))
model3 <- readLines(here("models", "ModelFit_Model3.txt"))
model4 <- readLines(here("models", "ModelFit_Model4.txt"))

fit1 <- sem(model1, data = simData, std.lv = TRUE)
fit2 <- sem(model2, data = simData)
fit3 <- sem(model3, data = simData)
fit4 <- sem(model4, data = simData)

# Q: Before looking at fit indices, examine each model specification.
#    Which model do you expect to fit best? Why?


# =============================================================================
# Part B: Extract and Interpret Fit Indices (15 min)
# =============================================================================

# Build a comparison table
fit_indices <- c("chisq", "df", "pvalue", "cfi", "rmsea", "srmr", "aic", "bic")

comparison <- data.frame(
  Model = paste0("Model ", 1:4),
  do.call(rbind, lapply(
    list(fit1, fit2, fit3, fit4),
    function(f) round(fitMeasures(f, fit_indices), 3)
  ))
)
print(comparison, row.names = FALSE)

# Task: Fill in this interpretation (write your answers as comments):
#
# Q1: Which model(s) have a non-significant chi-square test (p > .05)?
#     What does a non-significant chi-square mean?
#     Answer:
#
# Q2: Which model has the best (highest) CFI? What is the conventional
#     threshold for "acceptable" and "good" fit?
#     Answer:
#
# Q3: Which model has the best (lowest) RMSEA? What are the thresholds?
#     Answer:
#
# Q4: Do AIC and BIC agree on which model is best? If not, why might
#     they disagree? (Hint: BIC penalizes complexity more heavily)
#     Answer:

# Nested model comparison using likelihood ratio test
cat("\n--- Likelihood Ratio Tests ---\n")
lavTestLRT(fit1, fit2, fit3, fit4)

# Q5: Are all four models nested? How can you tell from the degrees
#     of freedom? What does a significant LRT result mean?

# Check parameter estimates for the best-fitting model
cat("\n--- Parameter Estimates (Best Model) ---\n")
summary(fit1, standardized = TRUE)

# Q6: Are all parameter estimates significant? Are there any improper
#     solutions (negative variances, correlations > 1)?

# --- Local fit: WHERE does a model fail? ---
# Global indices summarise misfit in one number. The residual matrix
# S - Sigma(theta) shows which covariances the model gets wrong.
# Standardized residuals beyond about |2| deserve a look.
res2 <- lavResiduals(fit2)
round(res2$cov.z, 2)          # standardized residuals, Model 2
res2$summary                  # SRMR-type summaries

# Q6b: For the misspecified Model 2, which pair(s) of indicators carry the
#      largest residuals? Does that point to the parameter the generating
#      model has and Model 2 lacks? (Compare the two model files.)


# =============================================================================
# Part C: Sample Size Effects (15 min)
# =============================================================================
# How do fit indices and parameter estimates change with sample size?

sample_sizes <- c(50, 200, 1000)

cat("\n=== Sample Size Comparison ===\n")
for (n in sample_sizes) {
  set.seed(42)
  d <- simulateData(model = genModel, sample.nobs = n)
  f <- sem(model1, data = d, std.lv = TRUE)

  fm <- fitMeasures(f, c("chisq", "pvalue", "cfi", "rmsea"))
  cat(sprintf("\nN = %d:  chisq = %.2f  p = %.3f  CFI = %.3f  RMSEA = %.3f\n",
              n, fm["chisq"], fm["pvalue"], fm["cfi"], fm["rmsea"]))
}

# Q7: How does the chi-square test behave as sample size increases?
#     Is it more or less likely to reject a correctly specified model
#     with large N?
#
# Q8: Do CFI and RMSEA show the same sensitivity to sample size as
#     the chi-square test?
#
# Q9: What are the practical implications? If you have a very large
#     sample (N > 1000), which fit indices should you rely on?

# Bonus: Check parameter recovery across sample sizes
cat("\n=== Parameter Recovery ===\n")
cat("True generating parameters:\n")
cat(genModel, sep = "\n")

for (n in sample_sizes) {
  set.seed(42)
  d <- simulateData(model = genModel, sample.nobs = n)
  f <- sem(model1, data = d, std.lv = TRUE)

  pe <- parameterEstimates(f)
  loadings <- subset(pe, op == "=~")
  cat(sprintf("\nN = %d: Loadings = %s\n", n,
              paste(round(loadings$est, 3), collapse = ", ")))
}

# Q10: Are parameter estimates more precise (closer to true values)
#      with larger samples? What about the standard errors?
