# =============================================================================
# Exercise Module B: DAGs, Causal Reasoning, and SEM
# Optional Module | ~30 minutes
# =============================================================================
# In this exercise you will:
#   (A) Draw a DAG and identify adjustment sets
#   (B) Simulate the "bad controls" problem
#   (C) Translate a DAG into a lavaan SEM specification
# =============================================================================

pacman::p_load(lavaan, dagitty, ggdag, ggplot2)

# =============================================================================
# Part A: Draw a DAG (10 min)
# =============================================================================
# The Bollen (2026, Ch. 1) example: X1 causes Y1, but both are also
# influenced by latent variables L1 and L2 through observed variable Y2.
# Simplified DAG (ignoring latent variables for now):

# Task A1: Create the DAG
dag <- dagitty('dag {
  X1 -> Y1
  X1 -> Y2
  Y1 -> Y2
}')

# Visualize it
ggdag(dag, layout = "sugiyama") +
  theme_dag()

# Task A2: What should we adjust for when estimating X1 -> Y1?
adjustmentSets(dag, exposure = "X1", outcome = "Y1")

# Q: What does dagitty recommend? Is Y2 in the adjustment set?
#    Why or why not?

# Task A3: Now add a confounder C that affects both X1 and Y1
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

# Q: Now what does dagitty recommend? How does C change things?


# =============================================================================
# Part B: Simulate the "bad controls" problem (10 min)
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

# Wrong model: Y1 ~ X1 + Y2 (controlling for collider)
fit_wrong <- lm(Y1 ~ X1 + Y2, data = sim_data)
cat("Wrong model (Y1 ~ X1 + Y2):\n")
cat("  beta_X1 =", round(coef(fit_wrong)["X1"], 3), "\n")
cat("  beta_Y2 =", round(coef(fit_wrong)["Y2"], 3), "\n\n")

# Q: Which model recovers the true beta = 0.50?
#    Why does the wrong model give a biased estimate?
#    What does the coefficient of Y2 represent?


# =============================================================================
# Part C: DAG to SEM (10 min)
# =============================================================================
# Now translate the DAG into an SEM with measurement models.
# Assume X1 and Y1 are latent variables, each measured with 3 indicators.

# Task C1: Define the lavaan model
sem_model <- "
  # Measurement models
  LX =~ X1_1 + X1_2 + X1_3
  LY =~ Y1_1 + Y1_2 + Y1_3

  # Structural model (from the DAG)
  LY ~ LX
"

# Task C2: Simulate data from this model and fit it
sim_sem <- "
  LX =~ 0.7*X1_1 + 0.7*X1_2 + 0.7*X1_3
  LY =~ 0.8*Y1_1 + 0.8*Y1_2 + 0.8*Y1_3
  LY ~ 0.5*LX
"

d <- simulateData(sim_sem, sample.nobs = 500)

fit <- sem(sem_model, data = d, std.lv = TRUE)
summary(fit, standardized = TRUE, fit.measures = TRUE)

# Task C3: Compare the SEM estimate to regression with scale means
d$X_mean <- rowMeans(d[, c("X1_1", "X1_2", "X1_3")])
d$Y_mean <- rowMeans(d[, c("Y1_1", "Y1_2", "Y1_3")])

fit_ols <- lm(Y_mean ~ X_mean, data = d)

pe <- parameterEstimates(fit)
sem_beta <- subset(pe, lhs == "LY" & op == "~" & rhs == "LX")$est

cat("\n--- Comparison ---\n")
cat("True beta:   0.50\n")
cat("OLS beta:   ", round(coef(fit_ols)["X_mean"], 3), "\n")
cat("SEM beta:   ", round(sem_beta, 3), "\n")

# Q: Which estimate is closer to the true value?
#    How does the DAG-informed SEM specification help?
