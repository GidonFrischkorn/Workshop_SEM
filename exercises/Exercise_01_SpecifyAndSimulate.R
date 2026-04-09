# =============================================================================
# Exercise 1: Specify & Simulate
# Day 1 Morning | ~45 minutes
# =============================================================================
# In this exercise you will:
#   (A) Write lavaan model syntax and examine model structures
#   (B) Simulate data from a known model and compare estimation approaches
#   (C) Compare implied covariance structures across different models
# =============================================================================

pacman::p_load(lavaan, here)

# =============================================================================
# Part A: Model Specification in lavaan (15 min)
# =============================================================================
# lavaan uses three key operators:
#   =~  defines latent variables (factor loadings)
#   ~~  defines (co)variances
#   ~   defines regressions
#
# Task A1: Read the model specification below and sketch the path diagram
#          on paper. How many observed variables? How many latent variables?
#          How many free parameters?

my_model <- readLines(here("models", "SimModel_Parameters.txt"))
cat(my_model, sep = "\n")

# Task A2: Now read Models 1-4. For each model, answer:
#   - How many latent variables does it have?
#   - How many observed variables?
#   - Are the parameters fixed or free?
#   - Sketch the path diagram on paper.

model1 <- readLines(here("models", "ModelSpec_Model1.txt"))
cat(model1, sep = "\n")

model2 <- readLines(here("models", "ModelSpec_Model2.txt"))
cat(model2, sep = "\n")

model3 <- readLines(here("models", "ModelSpec_Model3.txt"))
cat(model3, sep = "\n")

model4 <- readLines(here("models", "ModelSpec_Model4.txt"))
cat(model4, sep = "\n")

# Task A3: Write your own lavaan model syntax for a single-factor model
#   with 5 indicators (Y1 to Y5). Do NOT fix any parameters.
#   Store it in a variable called my_first_model.

my_first_model <- "
  # YOUR MODEL HERE
"


# =============================================================================
# Part B: Simulate Data & Compare Estimation Approaches (15 min)
# =============================================================================
# The true correlation between latent X and Y is 0.60 (see SimModel_Parameters).
# We will compare how well different approaches recover this true value.

# Step 1: Simulate one dataset from the known model
sim_data <- simulateData(model = my_model, sample.nobs = 200)

# Step 2: Check the empirical covariance structure
round(cov(sim_data), 2)
round(cor(sim_data), 2)

# Q: Do the observed correlations among X1-X3 and Y1-Y3 reflect the true
#    latent correlation of 0.60? Why or why not?

# Step 3: Compute the observed correlation using aggregated scores
sim_data$X <- rowMeans(sim_data[, c("X1", "X2", "X3")])
sim_data$Y <- rowMeans(sim_data[, c("Y1", "Y2", "Y3")])

obs_corr <- cor(sim_data$X, sim_data$Y)
obs_corr

# Q: Is this close to 0.60? What might explain the difference?

# Step 4: Correct for attenuation using Cronbach's alpha
alpha_X <- psych::alpha(sim_data[, c("X1", "X2", "X3")],
                        warnings = FALSE)$total$raw_alpha
alpha_Y <- psych::alpha(sim_data[, c("Y1", "Y2", "Y3")],
                        warnings = FALSE)$total$raw_alpha

corrected_corr <- obs_corr / sqrt(alpha_X * alpha_Y)
corrected_corr

# Q: Is this closer to 0.60?

# Step 5: Estimate the latent correlation using SEM
fit_model <- "
  varX =~ X1 + X2 + X3
  varY =~ Y1 + Y2 + Y3
"
fit <- sem(fit_model, data = sim_data, std.lv = TRUE)

parEst <- parameterEstimates(fit)
sem_corr <- subset(parEst, op == "~~" & lhs == "varX" & rhs == "varY")$est
sem_corr

# Step 6: Compare all three approaches
cat("\n--- Comparison of Approaches ---\n")
cat("True latent correlation:      0.60\n")
cat("Observed (aggregated):       ", round(obs_corr, 3), "\n")
cat("Corrected for attenuation:   ", round(corrected_corr, 3), "\n")
cat("SEM (latent variable model): ", round(sem_corr, 3), "\n")

# Q: Which approach comes closest to the true value?
#    Why does the observed correlation underestimate the true relationship?


# =============================================================================
# Part C: Compare Implied Covariance Structures (15 min)
# =============================================================================
# Different model specifications produce different implied covariance matrices.
# This is the key to understanding what a model "says" about the data.

# Model 1: Single factor with fixed loadings
cat("\n--- Model 1: Implied correlation matrix ---\n")
round(cov2cor(fitted(sem(model1))$cov), 2)

# Model 2: Single factor with free loadings (simulate data first)
data2 <- simulateData(model = model2, sample.nobs = 2000)
cat("\n--- Model 2: Empirical correlation matrix ---\n")
round(cor(data2), 2)
cat("\n--- Model 2: Implied correlation matrix ---\n")
round(cov2cor(fitted(sem(model2, data = data2))$cov), 2)

# Model 3: Hierarchical model with two first-order factors
cat("\n--- Model 3: Implied correlation matrix ---\n")
round(cov2cor(fitted(sem(model3))$cov), 2)

# Model 4: Regression model (S2 regressed on S1)
data4 <- simulateData(model = model4, sample.nobs = 2000)
cat("\n--- Model 4: Implied correlation matrix ---\n")
round(cov2cor(fitted(sem(model4, data = data4))$cov), 2)

# Interpretation Questions:
# Q1: Compare Models 3 and 4. Do they produce the same implied correlations
#     among X1-X4? What does this tell you about model equivalence?
#
# Q2: How does the implied correlation structure of Model 1 (single factor)
#     differ from Model 3 (hierarchical)?
#
# Q3: Why might two models with different path diagrams produce identical
#     implied covariance matrices? What are the implications for model
#     selection?


# =============================================================================
# Part D: Measurement Error Consequences (Bollen, 2026) (10 min)
# =============================================================================
# Bollen (2026, Ch. 1 & 3.9) shows that ignoring measurement error in
# explanatory variables biases coefficient estimates -- often downward.
# Here we demonstrate the attenuation effect at different reliability levels.

# Step 1: Define a simple regression model: Y = 0.5*X + error
#   Reliability controls how much of X's variance is true vs. error.
#   Higher reliability -> loadings closer to 1, less error variance.

reliabilities <- c(0.50, 0.70, 0.90)
true_beta <- 0.50  # true regression coefficient
n <- 500

results <- data.frame(
  reliability = reliabilities,
  ols_beta = NA,
  sem_beta = NA
)

for (i in seq_along(reliabilities)) {
  rel <- reliabilities[i]
  # Loadings for 3 indicators: sqrt(reliability) gives standardized loading
  lam <- round(sqrt(rel), 2)

  sim_model <- paste0("
    LX =~ ", lam, "*X1 + ", lam, "*X2 + ", lam, "*X3
    LY =~ 0.8*Y1 + 0.8*Y2 + 0.8*Y3
    LY ~ ", true_beta, "*LX
    X1 ~~ ", round(1 - rel, 2), "*X1
    X2 ~~ ", round(1 - rel, 2), "*X2
    X3 ~~ ", round(1 - rel, 2), "*X3
    Y1 ~~ 0.36*Y1
    Y2 ~~ 0.36*Y2
    Y3 ~~ 0.36*Y3
  ")

  d <- simulateData(sim_model, sample.nobs = n)

  # OLS regression with scale means (ignores measurement error)
  d$X_mean <- rowMeans(d[, c("X1", "X2", "X3")])
  d$Y_mean <- rowMeans(d[, c("Y1", "Y2", "Y3")])
  results$ols_beta[i] <- coef(lm(Y_mean ~ X_mean, data = d))["X_mean"]

  # SEM with latent variables (models measurement error)
  sem_spec <- "
    LX =~ X1 + X2 + X3
    LY =~ Y1 + Y2 + Y3
    LY ~ LX
  "
  fit <- sem(sem_spec, data = d, std.lv = TRUE)
  pe <- parameterEstimates(fit)
  results$sem_beta[i] <- subset(pe, lhs == "LY" & op == "~" &
                                  rhs == "LX")$est
}

cat("\n--- Measurement Error Consequences ---\n")
cat("True beta = 0.50\n\n")
print(round(results, 3))

# Q: What happens to the OLS estimate as reliability decreases?
#    Does the SEM estimate show the same bias? Why?
#
# Key insight: OLS with scale means is biased downward when reliability
# is low. SEM recovers the true coefficient because measurement error
# is explicitly modeled. This is a core argument for using SEM
# (Bollen, 2026, Section 3.9).


# =============================================================================
# BONUS (Take-home): Replication Study
# =============================================================================
# Run 500 replications to see how the three estimation approaches compare
# in terms of bias and precision. This takes a few minutes to run.

# n_reps <- 500
# obs_cors <- corrected_cors <- sem_cors <- numeric(n_reps)
#
# for (i in 1:n_reps) {
#   d <- simulateData(model = my_model, sample.nobs = 100)
#   d$X <- rowMeans(d[, c("X1", "X2", "X3")])
#   d$Y <- rowMeans(d[, c("Y1", "Y2", "Y3")])
#
#   obs_cors[i] <- cor(d$X, d$Y)
#
#   aX <- psych::alpha(d[, c("X1", "X2", "X3")], warnings = FALSE)$total$raw_alpha
#   aY <- psych::alpha(d[, c("Y1", "Y2", "Y3")], warnings = FALSE)$total$raw_alpha
#   corrected_cors[i] <- obs_cors[i] / sqrt(aX * aY)
#
#   fit_i <- sem(fit_model, data = d, std.lv = TRUE)
#   pe <- parameterEstimates(fit_i)
#   sem_cors[i] <- subset(pe, op == "~~" & lhs == "varX" & rhs == "varY")$est
# }
#
# par(mfrow = c(1, 3))
# hist(obs_cors, breaks = 20, main = "Observed", xlim = c(0, 1.2))
# abline(v = 0.6, col = "red", lwd = 2)
# hist(corrected_cors, breaks = 20, main = "Corrected", xlim = c(0, 1.2))
# abline(v = 0.6, col = "red", lwd = 2)
# hist(sem_cors, breaks = 20, main = "SEM", xlim = c(0, 1.2))
# abline(v = 0.6, col = "red", lwd = 2)
# par(mfrow = c(1, 1))
#
# cat("Bias (Observed):", round(mean(obs_cors) - 0.6, 3), "\n")
# cat("Bias (Corrected):", round(mean(corrected_cors) - 0.6, 3), "\n")
# cat("Bias (SEM):", round(mean(sem_cors) - 0.6, 3), "\n")
# cat("SD (Observed):", round(sd(obs_cors), 3), "\n")
# cat("SD (Corrected):", round(sd(corrected_cors), 3), "\n")
# cat("SD (SEM):", round(sd(sem_cors), 3), "\n")
