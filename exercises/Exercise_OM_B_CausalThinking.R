# =============================================================================
# Exercise Module B: Causal Thinking -- What the Arrows Leave Out
# Optional Module | ~35 minutes
# =============================================================================
# In this exercise you will:
#   (A) See what measurement error does to a regression coefficient,
#       and how SEM removes the bias (attenuation)
#   (B) Draw a DAG and identify adjustment sets
#   (C) Simulate the "bad controls" (collider) problem
#   (D) Translate a DAG into a lavaan SEM specification
#   BONUS: bias spreading to a perfectly measured predictor
# =============================================================================

pacman::p_load(lavaan, dagitty, ggdag, ggplot2)

# =============================================================================
# Part A: Measurement Error Consequences (10 min)
# =============================================================================
# Bollen (2026, Ch. 1 & 3.9): ignoring measurement error in explanatory
# variables biases coefficient estimates -- usually downward -- and the
# error behaves like an unobserved confounder. Here we make the bias
# visible at three reliability levels of the X SCALE (the mean of three
# items). Both coefficients below are standardized, so they are on the
# same footing: the standardized OLS slope is the correlation of the two
# scale means, the standardized SEM slope is the latent correlation.

set.seed(2026)
scale_rel <- c(0.50, 0.70, 0.90)   # reliability of the 3-item X scale
true_beta <- 0.50                  # true standardized coefficient
n <- 2000
rel_y <- 0.965                     # Y scale: 3 items with loading .95

results <- data.frame(
  reliability_X = scale_rel,
  ols_beta_std = NA,
  sem_beta_std = NA,
  expected_ols = round(true_beta * sqrt(scale_rel * rel_y), 3)
)

for (i in seq_along(scale_rel)) {
  R <- scale_rel[i]
  # Three parallel items whose mean has reliability R (Spearman-Brown):
  # item reliability r = R / (3 - 2R); standardized loading = sqrt(r)
  r_item <- R / (3 - 2 * R)
  lam <- round(sqrt(r_item), 3)

  sim_model <- paste0("
    LX =~ ", lam, "*X1 + ", lam, "*X2 + ", lam, "*X3
    LY =~ 0.95*Y1 + 0.95*Y2 + 0.95*Y3
    LY ~ ", true_beta, "*LX
    LY ~~ 0.75*LY
    X1 ~~ ", round(1 - r_item, 3), "*X1
    X2 ~~ ", round(1 - r_item, 3), "*X2
    X3 ~~ ", round(1 - r_item, 3), "*X3
    Y1 ~~ 0.0975*Y1
    Y2 ~~ 0.0975*Y2
    Y3 ~~ 0.0975*Y3
  ")

  d <- simulateData(sim_model, sample.nobs = n)

  # OLS regression with (standardized) scale means -- ignores measurement error
  d$X_mean <- scale(rowMeans(d[, c("X1", "X2", "X3")]))
  d$Y_mean <- scale(rowMeans(d[, c("Y1", "Y2", "Y3")]))
  results$ols_beta_std[i] <- coef(lm(Y_mean ~ X_mean, data = d))["X_mean"]

  # SEM with latent variables -- models measurement error
  sem_spec <- "
    LX =~ X1 + X2 + X3
    LY =~ Y1 + Y2 + Y3
    LY ~ LX
  "
  fit <- sem(sem_spec, data = d, std.lv = TRUE)
  ss <- standardizedSolution(fit)
  results$sem_beta_std[i] <- subset(ss, lhs == "LY" & op == "~" &
                                      rhs == "LX")$est.std
}

cat("\n--- Measurement Error Consequences ---\n")
cat("True standardized beta = 0.50\n\n")
print(round(results, 3), row.names = FALSE)

# Q1: What happens to the OLS estimate as the reliability of X decreases?
#     Does the SEM estimate show the same bias? Why not?
#     The attenuation formula from Day 1: the observed correlation is
#     r_true * sqrt(rel_X * rel_Y). Compare the expected_ols column.


# (Simulation note: LY ~~ 0.75*LY makes Var(LY) = 0.25 + 0.75 = 1, so the
#  standardized and unstandardized beta coincide at 0.50.)


# =============================================================================
# Part B: Draw a DAG (10 min)
# =============================================================================
# The Bollen (2026, Ch. 1) example: X1 causes Y1, and both cause Y2.
# Simplified DAG (ignoring the latent variables for now):

dag <- dagitty('dag {
  X1 -> Y1
  X1 -> Y2
  Y1 -> Y2
}')

ggdag(dag, layout = "sugiyama") +
  theme_dag()

# Task B1: What should we adjust for when estimating X1 -> Y1?
adjustmentSets(dag, exposure = "X1", outcome = "Y1")

# Q2: What does dagitty recommend? Is Y2 in the adjustment set?
#     Why or why not?

# Task B2: Now add a confounder C that affects both X1 and Y1
dag2 <- dagitty('dag {
  X1 -> Y1
  X1 -> Y2
  Y1 -> Y2
  C -> X1
  C -> Y1
}')

ggdag(dag2, layout = "sugiyama") +
  theme_dag()

adjustmentSets(dag2, exposure = "X1", outcome = "Y1")

# Q3: Now what does dagitty recommend? How does C change things?


# =============================================================================
# Part C: Simulate the "bad controls" problem (5 min)
# =============================================================================
# Reproduce Bollen's example with simulation

set.seed(42)
n <- 5000
true_beta <- 0.50

# True data-generating model: X1 -> Y1 with beta = 0.5
# Y2 is caused by both X1 and Y1 (Y2 is a collider)
X1 <- rnorm(n)
Y1 <- true_beta * X1 + rnorm(n)
Y2 <- 0.3 * X1 + 0.4 * Y1 + rnorm(n)

sim_data <- data.frame(X1, Y1, Y2)

# Correct model: Y1 ~ X1 only
fit_correct <- lm(Y1 ~ X1, data = sim_data)
cat("Correct model (Y1 ~ X1):\n")
cat("  beta =", round(coef(fit_correct)["X1"], 3), "\n\n")

# Wrong model: Y1 ~ X1 + Y2 (controlling for the collider)
fit_wrong <- lm(Y1 ~ X1 + Y2, data = sim_data)
cat("Wrong model (Y1 ~ X1 + Y2):\n")
cat("  beta_X1 =", round(coef(fit_wrong)["X1"], 3), "\n")
cat("  beta_Y2 =", round(coef(fit_wrong)["Y2"], 3), "\n\n")

# Q4: Which model recovers the true beta = 0.50?
#     Why does the wrong model give a biased estimate?
#     What does the coefficient of Y2 represent?


# =============================================================================
# Part D: DAG to SEM (10 min)
# =============================================================================
# Now translate the DAG into an SEM with measurement models.
# Assume X1 and Y1 are latent variables, each measured with 3 indicators.

# Task D1: Define the lavaan model
sem_model <- "
  # Measurement models
  LX =~ X1_1 + X1_2 + X1_3
  LY =~ Y1_1 + Y1_2 + Y1_3

  # Structural model (from the DAG)
  LY ~ LX
"

# Task D2: Simulate data from this model and fit it
sim_sem <- "
  LX =~ 0.7*X1_1 + 0.7*X1_2 + 0.7*X1_3
  LY =~ 0.8*Y1_1 + 0.8*Y1_2 + 0.8*Y1_3
  LY ~ 0.5*LX
"

d <- simulateData(sim_sem, sample.nobs = 500)

fit <- sem(sem_model, data = d, std.lv = TRUE)
summary(fit, standardized = TRUE, fit.measures = TRUE)

# Task D3: Compare the SEM estimate to regression with scale means
d$X_mean <- rowMeans(d[, c("X1_1", "X1_2", "X1_3")])
d$Y_mean <- rowMeans(d[, c("Y1_1", "Y1_2", "Y1_3")])

fit_ols <- lm(Y_mean ~ X_mean, data = d)

pe <- parameterEstimates(fit)
sem_beta <- subset(pe, lhs == "LY" & op == "~" & rhs == "LX")$est

cat("\n--- Comparison ---\n")
cat("True beta:   0.50\n")
cat("OLS beta:   ", round(coef(fit_ols)["X_mean"], 3), "\n")
cat("SEM beta:   ", round(sem_beta, 3), "\n")

# Q5: Which estimate is closer to the true value? Two things went into
#     this answer: the DAG (which variables belong in the equation) and
#     the measurement model (which removes the attenuation from Part A).


# =============================================================================
# BONUS (take-home): Bias Spreading
# =============================================================================
# Bollen (2026, Section 3.9): measurement error in one predictor can bias
# the coefficient of ANOTHER predictor, even if that one is measured
# perfectly.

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
# cat("\nOLS with two predictors (true: 0.3 and 0.4):\n")
# print(round(coef(fit_ols2), 3))
#
# # Q: Is the coefficient of X2 (perfectly measured) also biased?
