# =============================================================================
# Exercise 8: Bayesian CFA
# Day 3 Morning | ~45 minutes
# =============================================================================
# In this exercise you will:
#   (A) Fit a Bayesian CFA using blavaan
#   (B) Examine MCMC diagnostics and posterior distributions
#   (C) Compare Bayesian and Frequentist results for the same models
# =============================================================================

pacman::p_load(lavaan, blavaan, here)

# =============================================================================
# Background
# =============================================================================
# blavaan mirrors lavaan's syntax but uses Bayesian estimation (MCMC).
# Key differences:
#   - Results are posterior distributions, not point estimates
#   - Fit evaluation uses PPp (posterior predictive p-value) and
#     Bayesian versions of CFI/RMSEA
#   - Model comparison uses LOO-IC or WAIC instead of chi-square LRT
#   - Priors can be specified (blavaan uses sensible defaults)

data <- HolzingerSwineford1939

# =============================================================================
# Part A: Fit Bayesian CFA Models (20 min)
# =============================================================================
# Note: MCMC sampling takes time. We use sample = 1000 for the workshop.
# For a real analysis, use at least sample = 5000 or more.

# First, fit the null model (needed for Bayesian CFI/TLI)
cat("Fitting null model (this takes a moment)...\n")
fit_null <- bcfa(
  model = readLines(here("models", "HS_NullModel.txt")),
  data = data, std.lv = TRUE,
  sample = 1000, burnin = 500
)

# Fit the 3-factor model
cat("Fitting 3-factor model...\n")
fit_3factor <- bcfa(
  model = readLines(here("models", "HS_model.txt")),
  data = data, std.lv = TRUE,
  sample = 1000, burnin = 500
)

# Fit the single-factor model
cat("Fitting 1-factor model...\n")
fit_1factor <- bcfa(
  model = readLines(here("models", "HS_singleFactor.txt")),
  data = data, std.lv = TRUE,
  sample = 1000, burnin = 500
)

# =============================================================================
# Part B: Examine MCMC Diagnostics (10 min)
# =============================================================================

# Check convergence: traceplots should look like "fuzzy caterpillars"
plot(fit_3factor, pars = 1:4, plot.type = "trace")

# Check convergence statistics
cat("\n--- 3-Factor Model Summary ---\n")
summary(fit_3factor, standardized = TRUE)

# Q1: Look at the PSR (Potential Scale Reduction) values in the summary.
#     Values close to 1.00 indicate convergence. Are all parameters
#     converged?
#
# Q2: Look at the neff (effective sample size) values. Low neff
#     indicates high autocorrelation. Are any parameters problematic?


# =============================================================================
# Part C: Bayesian Fit Indices & Model Comparison (15 min)
# =============================================================================

# Bayesian fit indices
cat("\n--- Bayesian Fit Indices: 3-Factor Model ---\n")
bfi_3f <- blavFitIndices(fit_3factor, baseline.model = fit_null)
summary(bfi_3f)

cat("\n--- Bayesian Fit Indices: 1-Factor Model ---\n")
bfi_1f <- blavFitIndices(fit_1factor, baseline.model = fit_null)
summary(bfi_1f)

# Q3: What is the PPp (posterior predictive p-value)? Values close to
#     0.5 indicate good fit; values near 0 or 1 indicate poor fit.
#     How do the two models compare?

# Model comparison using LOO-IC
cat("\n--- Bayesian Model Comparison (LOO) ---\n")
blavCompare(fit_3factor, fit_1factor)

# Q4: Which model is preferred? A negative difference in LOO-IC favors
#     the first model listed.

# Compare Bayesian vs. Frequentist results
cat("\n--- Frequentist 3-Factor (for comparison) ---\n")
fit_3f_freq <- cfa(
  model = readLines(here("models", "HS_model.txt")),
  data = data, std.lv = TRUE
)

# Side-by-side parameter comparison
bayes_params <- parameterEstimates(fit_3factor)
freq_params <- parameterEstimates(fit_3f_freq)

loadings_bayes <- subset(bayes_params, op == "=~")[, c("lhs", "rhs", "est")]
loadings_freq <- subset(freq_params, op == "=~")[, c("lhs", "rhs", "est")]

comparison <- merge(loadings_bayes, loadings_freq,
                    by = c("lhs", "rhs"), suffixes = c("_Bayes", "_Freq"))
comparison$difference <- comparison$est_Bayes - comparison$est_Freq
print(comparison)

# Q5: How similar are the Bayesian and Frequentist estimates? When would
#     you expect larger differences? (Hint: think about sample size and
#     prior influence)
#
# Q6: What are the advantages of the Bayesian approach?
#     Consider: small samples, prior information, interpretation of
#     credible intervals vs. confidence intervals.
#
# Q7: When would you choose Bayesian over Frequentist estimation for
#     your own research?
