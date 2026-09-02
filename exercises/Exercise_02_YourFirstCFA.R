# =============================================================================
# Exercise 2: Your First CFA
# Day 1 Afternoon | ~45 minutes
# =============================================================================
# In this exercise you will:
#   (A) Fit a 3-factor CFA to the classic HolzingerSwineford1939 dataset
#   (B) Interpret factor loadings and residual variances
#   (C) Compare to a single-factor alternative
# =============================================================================

pacman::p_load(lavaan, semPlot, here)

# =============================================================================
# The Data: HolzingerSwineford1939
# =============================================================================
# Classic dataset with 9 cognitive ability tests from 301 children.
# Tests measure three abilities: Visual, Textual, and Speed.
#
# x1: Visual perception      x4: Paragraph comprehension   x7: Speeded addition
# x2: Cubes                  x5: Sentence completion        x8: Speeded counting
# x3: Lozenges               x6: Word meaning               x9: Speeded discrimination

data <- HolzingerSwineford1939

# Task: Explore the data before modeling
summary(data[, paste0("x", 1:9)])
round(cor(data[, paste0("x", 1:9)]), 2)

# Q: Looking at the correlation matrix, can you see clusters of variables
#    that correlate more strongly with each other? Do these clusters match
#    the expected three-factor structure?


# =============================================================================
# Part A: Fit a 3-Factor CFA (15 min)
# =============================================================================

# Read the model specification
model_3factor <- readLines(here("models", "HS_model.txt"))
cat(model_3factor, sep = "\n")

# Fit the model
fit_3factor <- cfa(model_3factor, data = data, std.lv = TRUE)

# Examine the full output
summary(fit_3factor, fit.measures = TRUE, standardized = TRUE)

# Task: Answer these questions from the output:
#
# Q1: Which indicator has the highest standardized loading on the visual
#     factor? Which has the lowest? What does a low loading mean?
#
# Q2: Look at the residual variances (under "Variances:"). Which indicator
#     has the most unexplained variance? What does this suggest about that
#     test as a measure of its factor?
#
# Q3: What are the estimated correlations between the three latent factors?
#     Are they all equally related, or are some pairs more strongly correlated?

# Visualize the model
semPaths(fit_3factor,
         whatLabels = "std",
         layout = "tree",
         edge.label.cex = 1.2,
         sizeMan = 8,
         sizeLat = 12)


# =============================================================================
# Part B: Interpret Factor Loadings (15 min)
# =============================================================================

# Extract standardized parameter estimates
params <- standardizedSolution(fit_3factor)

# Look at factor loadings only
loadings <- subset(params, op == "=~")
loadings[, c("lhs", "rhs", "est.std", "ci.lower", "ci.upper")]

# Task: Calculate the proportion of variance explained by each factor
#   For standardized loadings, R-squared = loading^2
loadings$R2 <- loadings$est.std^2
loadings[, c("lhs", "rhs", "est.std", "R2")]

# Q4: Which indicator is best explained by its factor (highest R^2)?
# Q5: Which indicator is worst explained? Would you consider dropping it?
#     What would be a reasonable threshold?

# Reliability from the measurement model: omega uses exactly the loadings
# and residual variances you just estimated. Compare with Cronbach's alpha,
# which assumes all loadings are equal.
library(semTools)
compRelSEM(fit_3factor)   # omega per factor
AVE(fit_3factor)          # average variance extracted (share of an average
                          # item that is construct; < .50 = mostly noise)
psych::alpha(data[, paste0("x", 1:3)])$total$raw_alpha   # alpha, visual

# Q4b: Is omega higher or lower than alpha for the visual factor? Why?
#      (Hint: which assumption does alpha add?)

# Look at factor correlations
factor_cors <- subset(params, op == "~~" & lhs != rhs)
factor_cors[, c("lhs", "rhs", "est.std", "ci.lower", "ci.upper")]

# Q6: If the visual-textual correlation were 0.95, what would that suggest
#     about whether these are truly separate constructs?


# =============================================================================
# Part C: Compare to a Single-Factor Model (15 min)
# =============================================================================

# Read and fit the single-factor model
model_1factor <- readLines(here("models", "HS_singleFactor.txt"))
cat(model_1factor, sep = "\n")

fit_1factor <- cfa(model_1factor, data = data, std.lv = TRUE)

summary(fit_1factor, fit.measures = TRUE, standardized = TRUE)

# Compare the two models side by side
cat("\n--- Model Comparison ---\n")
cat("3-Factor Model:\n")
fitMeasures(fit_3factor, c("chisq", "df", "pvalue", "cfi", "rmsea"))
cat("\n1-Factor Model:\n")
fitMeasures(fit_1factor, c("chisq", "df", "pvalue", "cfi", "rmsea"))

# Since the 1-factor model is nested within the 3-factor model,
# we can use a likelihood ratio test:
lavTestLRT(fit_1factor, fit_3factor)

# Q7: Which model fits better? How can you tell from the fit indices?
# Q8: The 3-factor model has more parameters. Is the improved fit worth
#     the added complexity? How does the LRT help you decide?

# Compare loadings
cat("\n--- Standardized Loadings: 1-Factor Model ---\n")
loadings_1f <- standardizedSolution(fit_1factor)
loadings_1f <- subset(loadings_1f, op == "=~")
loadings_1f[, c("lhs", "rhs", "est.std")]

# Q9: In the single-factor model, which indicators load well on the
#     general factor and which load poorly? Do the poorly loading
#     indicators make sense given the three-factor structure?
