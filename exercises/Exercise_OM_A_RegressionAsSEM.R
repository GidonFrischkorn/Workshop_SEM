# =============================================================================
# Exercise Module A: Regression as SEM & Measurement Error Consequences
# Optional Module | ~40 minutes
# =============================================================================
# In this exercise you will:
#   (A) See regression as a special case of SEM
#   (B) Demonstrate attenuation bias with simulation
#   (C) Show how SEM corrects the bias
#   (D) BONUS: Show bias spreading to other predictors
# =============================================================================

pacman::p_load(lavaan)

# =============================================================================
# Part A: Regression as SEM (10 min)
# =============================================================================
# When all variables are observed, SEM gives the same results as lm().

# Step 1: Fit a regression using lm()
data(PoliticalDemocracy, package = "lavaan")

fit_lm <- lm(y5 ~ x1 + x2 + x3, data = PoliticalDemocracy)
summary(fit_lm)

# Step 2: Fit the same model as SEM (all observed, no latent variables)
sem_model <- "
  y5 ~ x1 + x2 + x3
"
fit_sem <- sem(sem_model, data = PoliticalDemocracy)
summary(fit_sem)

# Q: Compare the coefficients. Are they the same?
#    This demonstrates Bollen's point: regression IS SEM with all observed.


# =============================================================================
# Part B: Attenuation Bias (15 min)
# =============================================================================
# Simulate data where X predicts Y with true beta = 0.50,
# but X is measured with different levels of reliability.

set.seed(123)
n <- 1000
true_beta <- 0.50
reliabilities <- c(0.50, 0.70, 0.90, 1.00)

results <- data.frame(
  reliability = reliabilities,
  ols_beta = NA,
  sem_beta = NA,
  ols_bias = NA,
  sem_bias = NA
)

for (i in seq_along(reliabilities)) {
  rel <- reliabilities[i]
  loading <- round(sqrt(rel), 3)

  # Simulate data from a latent variable model
  sim_model <- paste0("
    LX =~ ", loading, "*X1 + ", loading, "*X2 + ", loading, "*X3
    LY =~ 0.85*Y1 + 0.85*Y2 + 0.85*Y3
    LY ~ ", true_beta, "*LX
    X1 ~~ ", round(1 - rel, 3), "*X1
    X2 ~~ ", round(1 - rel, 3), "*X2
    X3 ~~ ", round(1 - rel, 3), "*X3
    Y1 ~~ 0.2775*Y1
    Y2 ~~ 0.2775*Y2
    Y3 ~~ 0.2775*Y3
  ")

  d <- simulateData(sim_model, sample.nobs = n)

  # OLS regression with scale means
  d$X_mean <- rowMeans(d[, c("X1", "X2", "X3")])
  d$Y_mean <- rowMeans(d[, c("Y1", "Y2", "Y3")])
  results$ols_beta[i] <- coef(lm(Y_mean ~ X_mean, data = d))["X_mean"]

  # SEM with latent variables
  sem_spec <- "
    LX =~ X1 + X2 + X3
    LY =~ Y1 + Y2 + Y3
    LY ~ LX
  "
  fit <- sem(sem_spec, data = d, std.lv = TRUE)
  pe <- parameterEstimates(fit)
  results$sem_beta[i] <- subset(pe, lhs == "LY" & op == "~" &
                                  rhs == "LX")$est

  results$ols_bias[i] <- results$ols_beta[i] - true_beta
  results$sem_bias[i] <- results$sem_beta[i] - true_beta
}

cat("\n=== Attenuation Bias Demo ===\n")
cat("True beta = 0.50\n\n")
print(round(results, 3))

# Q: How does OLS bias change with reliability?
#    Does SEM show the same pattern?
#    At reliability = 1.0, are both the same? (Should be!)

# Visualize
plot(results$reliability, results$ols_beta,
     type = "b", pch = 16, col = "red", lwd = 2,
     ylim = c(0, 0.65), xlab = "Reliability of X",
     ylab = "Estimated beta",
     main = "Attenuation Bias: OLS vs. SEM")
lines(results$reliability, results$sem_beta,
      type = "b", pch = 17, col = "blue", lwd = 2)
abline(h = true_beta, lty = 2, col = "gray50")
legend("bottomright",
       legend = c("OLS (scale means)", "SEM (latent)", "True beta"),
       col = c("red", "blue", "gray50"),
       pch = c(16, 17, NA), lty = c(1, 1, 2), lwd = 2)


# =============================================================================
# Part C: Replication Study (10 min)
# =============================================================================
# Run 200 replications to see the distributions of estimates.

n_reps <- 200
ols_betas <- sem_betas <- numeric(n_reps)
rel <- 0.70  # moderate reliability
loading <- round(sqrt(rel), 3)

sim_model_rep <- paste0("
  LX =~ ", loading, "*X1 + ", loading, "*X2 + ", loading, "*X3
  LY =~ 0.85*Y1 + 0.85*Y2 + 0.85*Y3
  LY ~ ", true_beta, "*LX
  X1 ~~ ", round(1 - rel, 3), "*X1
  X2 ~~ ", round(1 - rel, 3), "*X2
  X3 ~~ ", round(1 - rel, 3), "*X3
  Y1 ~~ 0.2775*Y1
  Y2 ~~ 0.2775*Y2
  Y3 ~~ 0.2775*Y3
")

sem_spec <- "
  LX =~ X1 + X2 + X3
  LY =~ Y1 + Y2 + Y3
  LY ~ LX
"

for (i in 1:n_reps) {
  d <- simulateData(sim_model_rep, sample.nobs = 200)
  d$X_mean <- rowMeans(d[, c("X1", "X2", "X3")])
  d$Y_mean <- rowMeans(d[, c("Y1", "Y2", "Y3")])
  ols_betas[i] <- coef(lm(Y_mean ~ X_mean, data = d))["X_mean"]

  fit <- tryCatch(
    sem(sem_spec, data = d, std.lv = TRUE),
    warning = function(w) sem(sem_spec, data = d, std.lv = TRUE)
  )
  pe <- parameterEstimates(fit)
  sem_betas[i] <- subset(pe, lhs == "LY" & op == "~" & rhs == "LX")$est
}

par(mfrow = c(1, 2))
hist(ols_betas, breaks = 25, main = "OLS (rel = 0.70)",
     xlab = "beta", xlim = c(0, 0.8), col = "salmon")
abline(v = true_beta, col = "black", lwd = 2, lty = 2)
abline(v = mean(ols_betas), col = "red", lwd = 2)

hist(sem_betas, breaks = 25, main = "SEM (rel = 0.70)",
     xlab = "beta", xlim = c(0, 0.8), col = "lightblue")
abline(v = true_beta, col = "black", lwd = 2, lty = 2)
abline(v = mean(sem_betas), col = "blue", lwd = 2)
par(mfrow = c(1, 1))

cat("\nMean OLS beta:", round(mean(ols_betas), 3),
    "| Bias:", round(mean(ols_betas) - true_beta, 3), "\n")
cat("Mean SEM beta:", round(mean(sem_betas), 3),
    "| Bias:", round(mean(sem_betas) - true_beta, 3), "\n")


# =============================================================================
# BONUS Part D: Bias Spreading (take-home)
# =============================================================================
# Bollen (2026, Section 3.9): measurement error in one predictor
# can bias the coefficient of ANOTHER predictor, even if that
# predictor is measured perfectly.
#
# sim_model_2pred <- "
#   LX1 =~ 0.7*X1_1 + 0.7*X1_2 + 0.7*X1_3
#   LX2 =~ 1.0*X2_1 + 1.0*X2_2 + 1.0*X2_3  # perfect measurement
#   LY  =~ 0.85*Y1 + 0.85*Y2 + 0.85*Y3
#   LY ~ 0.3*LX1 + 0.4*LX2
#   LX1 ~~ 0.3*LX2
#   X1_1 ~~ 0.51*X1_1; X1_2 ~~ 0.51*X1_2; X1_3 ~~ 0.51*X1_3
#   X2_1 ~~ 0*X2_1; X2_2 ~~ 0*X2_2; X2_3 ~~ 0*X2_3
#   Y1 ~~ 0.2775*Y1; Y2 ~~ 0.2775*Y2; Y3 ~~ 0.2775*Y3
# "
#
# d2 <- simulateData(sim_model_2pred, sample.nobs = 1000)
# d2$X1_mean <- rowMeans(d2[, c("X1_1", "X1_2", "X1_3")])
# d2$X2_mean <- rowMeans(d2[, c("X2_1", "X2_2", "X2_3")])
# d2$Y_mean <- rowMeans(d2[, c("Y1", "Y2", "Y3")])
#
# fit_ols2 <- lm(Y_mean ~ X1_mean + X2_mean, data = d2)
# cat("\nOLS with two predictors:\n")
# print(round(coef(fit_ols2), 3))
#
# # Q: Is the coefficient of X2 (perfectly measured) also biased?
# #    This demonstrates Bollen's point about bias spreading.
