# =============================================================================
# Exercise 7: Testing Measurement Invariance
# Day 2 Afternoon | ~45 minutes
# =============================================================================
# In this exercise you will:
#   (A) Fit a sequence of increasingly constrained multi-group CFA models
#   (B) Interpret at which level invariance holds or breaks down
#   (C) Explore partial invariance as a compromise
# =============================================================================

pacman::p_load(lavaan, here)

# =============================================================================
# Background
# =============================================================================
# Measurement invariance asks: Does the measurement model work the same
# way across groups? This is essential before comparing latent means or
# structural relationships across groups.
#
# The invariance hierarchy:
#   1. Configural:  Same factor structure across groups (same model, free params)
#   2. Metric:      + Equal factor loadings (same unit of measurement)
#   3. Scalar:      + Equal intercepts (same origin; needed for mean comparisons)
#   4. Strict:      + Equal residual variances (same measurement precision)
#
# We test this using HolzingerSwineford1939, comparing schools.

data <- HolzingerSwineford1939
table(data$school)

model_syntax <- readLines(here("models", "HS_model.txt"))


# =============================================================================
# Part A: Fit the Invariance Hierarchy (20 min)
# =============================================================================

# Step 1: Configural invariance (same structure, all parameters free)
fit_configural <- cfa(model_syntax, data = data, group = "school")

# Step 2: Metric invariance (equal loadings across groups)
fit_metric <- cfa(model_syntax, data = data, group = "school",
                  group.equal = "loadings")

# Step 3: Scalar invariance (equal loadings + intercepts)
fit_scalar <- cfa(model_syntax, data = data, group = "school",
                  group.equal = c("loadings", "intercepts"))

# Step 4: Strict invariance (equal loadings + intercepts + residuals)
fit_strict <- cfa(model_syntax, data = data, group = "school",
                  group.equal = c("loadings", "intercepts", "residuals"))

# Build a comparison table
models <- list(
  Configural = fit_configural,
  Metric     = fit_metric,
  Scalar     = fit_scalar,
  Strict     = fit_strict
)

fit_indices <- c("chisq", "df", "pvalue", "cfi", "rmsea")

comparison <- do.call(rbind, lapply(names(models), function(name) {
  fm <- fitMeasures(models[[name]], fit_indices)
  data.frame(Model = name, t(round(fm, 3)))
}))
print(comparison, row.names = FALSE)

# Likelihood ratio tests for each step
cat("\n--- Invariance Hierarchy: Step-by-step LRT ---\n")
lavTestLRT(fit_configural, fit_metric, fit_scalar, fit_strict)

# Q1: At which step does the model fit significantly worsen?
#     (Look for significant chi-square difference tests)
#
# Q2: Also check the change in CFI (delta-CFI). A common rule of thumb:
#     delta-CFI < .01 suggests invariance holds at that level.
#     Does this criterion agree with the LRT?

cat("\n--- Delta-CFI ---\n")
cfis <- sapply(models, function(m) fitMeasures(m, "cfi"))
delta_cfi <- diff(cfis)
print(round(data.frame(
  Step = c("Configural -> Metric", "Metric -> Scalar", "Scalar -> Strict"),
  delta_CFI = delta_cfi
), 4))


# =============================================================================
# Part B: Interpret the Results (15 min)
# =============================================================================

# Q3: Based on your analysis, what is the highest level of invariance
#     that holds? What does this mean in practical terms?
#
# Q4: If scalar invariance fails, what are the consequences?
#     Can you still compare:
#     - Factor loadings across groups? (yes / no / depends)
#     - Latent means across groups? (yes / no / depends)
#     - Structural relationships? (yes / no / depends)
#
# Q5: Examine the parameter estimates for the scalar model to see
#     WHERE invariance breaks down:

cat("\n--- Scalar Model: Parameter Estimates by Group ---\n")
summary(fit_scalar, standardized = TRUE)

# Look at modification indices for the scalar model
mi_scalar <- modindices(fit_scalar, sort. = TRUE, minimum.value = 5)
print(head(mi_scalar, 10))

# Q6: Which intercept(s) are causing the most misfit? These are the
#     parameters that differ most across groups.


# =============================================================================
# Part C: Partial Invariance (10 min)
# =============================================================================

# If full scalar invariance fails, you can test partial invariance by
# freeing specific intercepts that differ across groups.

# Option 1: Free just the most problematic intercept
# (You would identify this from the modification indices above)

# Option 2: Try a different compromise -- constrain loadings and
# residual variances but free intercepts
fit_compromise <- cfa(model_syntax, data = data, group = "school",
                      group.equal = c("loadings", "residuals",
                                      "lv.variances", "lv.covariances"))

cat("\n--- Compromise Model ---\n")
fitMeasures(fit_compromise, c("chisq", "df", "pvalue", "cfi", "rmsea"))

# Compare compromise to configural
cat("\n--- Compromise vs. Configural ---\n")
lavTestLRT(fit_configural, fit_metric, fit_compromise)

# Q7: Does the compromise model fit acceptably? What constraints are
#     imposed and which are relaxed?
#
# Q8: For the assignment data, measurement invariance across universities
#     is an optional analysis. Based on what you learned here:
#     - What sequence of models would you fit?
#     - What would you do if scalar invariance fails?
#     - How would you report the results?

# Summary: Write down which level of invariance holds and what this
# means for comparing groups on this measure.
#
# Your summary:
#
#
