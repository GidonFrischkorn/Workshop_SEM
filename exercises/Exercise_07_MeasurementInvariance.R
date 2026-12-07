# =============================================================================
# Exercise 7: Testing Measurement Invariance
# Day 2 Afternoon | ~45 minutes
# =============================================================================
# In this exercise you will:
#   (A) Fit a sequence of increasingly constrained multi-group CFA models
#   (B) Interpret at which level invariance holds or breaks down
#   (C) Rescue the comparison with partial invariance
#   (D) Cash in: compare latent means between the groups
#
# Data: the Big Five inventory in the psych package (bfi): N = 2800 adults,
# 25 Likert items (1-6), gender (1 = male, 2 = female). We use three of the
# five factors with four items each -- Neuroticism, Extraversion,
# Agreeableness -- and ask whether men and women can be compared on them.
#
# A note on the grouping variable: bfi records gender with two categories
# only (919 male, 1881 female, none missing). That is a limit of this
# dataset, not of the method: people outside the two categories cannot be
# identified here, so nothing in this exercise speaks about them. We use
# the variable because it gives two large groups to practise on. The same
# steps work for any grouping variable, with more than two groups as well
# (see Q9).
# =============================================================================

pacman::p_load(lavaan, psych, here)

data(bfi)
dat <- bfi
dat$gender <- factor(dat$gender, levels = c(1, 2), labels = c("male", "female"))
table(dat$gender)

# Item wording (see ?bfi). Note the REVERSE-keyed items E1, E2 (e.g. E1
# "Don't talk a lot"): their loadings will come out negative -- that is
# correct, not an error. Do not recode them; a CFA does not need you to.
model_syntax <- "
  N =~ N1 + N2 + N3 + N4
  E =~ E1 + E2 + E3 + E4
  A =~ A2 + A3 + A4 + A5
"

# Fitting choices for all models below:
#   std.lv = TRUE     latent variances fixed to 1 in the FIRST group only;
#                     with equal loadings lavaan frees them in group 2
#   missing = "fiml"  the items have a few missing responses
#   estimator = "MLR" 6-point Likert items are not normal: robust SEs and
#                     a scaled chi-square (Module C treats them as ordinal)


# =============================================================================
# Part A: Fit the Invariance Hierarchy (15 min)
# =============================================================================

fit_configural <- cfa(model_syntax, data = dat, group = "gender",
                      std.lv = TRUE, missing = "fiml", estimator = "MLR")

fit_metric <- cfa(model_syntax, data = dat, group = "gender",
                  std.lv = TRUE, missing = "fiml", estimator = "MLR",
                  group.equal = "loadings")

fit_scalar <- cfa(model_syntax, data = dat, group = "gender",
                  std.lv = TRUE, missing = "fiml", estimator = "MLR",
                  group.equal = c("loadings", "intercepts"))

fit_strict <- cfa(model_syntax, data = dat, group = "gender",
                  std.lv = TRUE, missing = "fiml", estimator = "MLR",
                  group.equal = c("loadings", "intercepts", "residuals"))

models <- list(
  Configural = fit_configural,
  Metric     = fit_metric,
  Scalar     = fit_scalar,
  Strict     = fit_strict
)

# With MLR, report the robust versions of the fit indices
fit_indices <- c("chisq.scaled", "df", "cfi.robust", "rmsea.robust", "srmr")

comparison <- do.call(rbind, lapply(names(models), function(name) {
  fm <- fitMeasures(models[[name]], fit_indices)
  data.frame(Model = name, t(round(fm, 3)))
}))
print(comparison, row.names = FALSE)

# Q1: Look at the CONFIGURAL model first. CFI is about .89, RMSEA about
#     .09: the three-factor model itself fits these items only moderately
#     (personality items usually do; see Module C for one reason). Why can
#     we still test invariance? (Hint: the ladder compares each model to
#     the one before it -- it asks whether the CONSTRAINTS hurt, not
#     whether the model is good in absolute terms. Both questions matter,
#     and you report both.)

# Likelihood ratio tests for each step
cat("\n--- Invariance Hierarchy: Step-by-step LRT ---\n")
lavTestLRT(fit_configural, fit_metric, fit_scalar, fit_strict)

# Q2: At which step does the fit worsen significantly?
#     Also check delta-CFI (rule of thumb: a drop of more than .01 means
#     the constraints are too strong; Cheung & Rensvold, 2002; Chen, 2007).
#     Do the two criteria agree?

cat("\n--- Delta-CFI (robust) ---\n")
cfis <- sapply(models, function(m) fitMeasures(m, "cfi.robust"))
print(data.frame(
  Step = c("Configural -> Metric", "Metric -> Scalar", "Scalar -> Strict"),
  delta_CFI = round(diff(cfis), 4)
), row.names = FALSE)


# =============================================================================
# Part B: Interpret the Results (10 min)
# =============================================================================

# Q3: Based on your analysis, what is the highest level of invariance
#     that holds without qualification? What does this mean in practice?
#
# Q4: Scalar invariance fails. Can you still compare between men and women
#     - factor loadings?                         (yes / no / depends)
#     - the N-E and N-A correlations?            (yes / no / depends)
#     - latent means?                            (yes / no / depends)
#     - raw sum scores?                          (yes / no / depends)

# Q5: WHERE does invariance break down? lavTestScore() tests each
#     equality constraint of the scalar model on its own. The .pXX. labels
#     refer to rows of parTable(fit_scalar); the second table translates.
score <- lavTestScore(fit_scalar)
print(head(score$uni[order(-score$uni$X2), ], 6))

pt <- parTable(fit_scalar)
pt[pt$op == "~1" & pt$group == 1 & pt$lhs %in% c("N1","N2","N3","N4","E1","E2","E3","E4","A2","A3","A4","A5"),
   c("lhs", "plabel")]

# Q6: Which two intercepts differ most between men and women? Look up
#     the item wording in ?bfi. Is there a plausible reason why that item
#     is "easier" for one group?


# =============================================================================
# Part C: Partial Invariance (10 min)
# =============================================================================
# Keep all intercepts equal except the ones that clearly differ. Rule of
# thumb (Byrne, Shavelson & Muthen, 1989): at least two invariant
# indicators per factor keep the latent means comparable. Free ONE at a
# time, re-test, and stop as soon as the constrained model is acceptable.

fit_partial1 <- cfa(model_syntax, data = dat, group = "gender",
                    std.lv = TRUE, missing = "fiml", estimator = "MLR",
                    group.equal = c("loadings", "intercepts"),
                    group.partial = c("N3 ~ 1"))

fit_partial2 <- cfa(model_syntax, data = dat, group = "gender",
                    std.lv = TRUE, missing = "fiml", estimator = "MLR",
                    group.equal = c("loadings", "intercepts"),
                    group.partial = c("N3 ~ 1", "E1 ~ 1"))

cat("\n--- Metric vs. partial scalar ---\n")
lavTestLRT(fit_metric, fit_partial1)
lavTestLRT(fit_metric, fit_partial2)

cat("\n--- Fit across the ladder ---\n")
round(sapply(list(metric = fit_metric, scalar = fit_scalar,
                  partial_N3 = fit_partial1, partial_N3_E1 = fit_partial2),
             fitMeasures, fit_indices), 3)

# Q7: With N = 2800 the LRT will flag even tiny intercept differences.
#     Which criterion do you trust more here, the LRT or delta-CFI, and
#     why? What would you free next, and when would you stop?


# =============================================================================
# Part D: The Payoff -- Latent Mean Differences (10 min)
# =============================================================================
# In a (partial) scalar model the latent mean is fixed to 0 for the first
# group (men) and estimated for the second (women): it IS the mean
# difference, on the latent scale, corrected for measurement error.

pe <- parameterEstimates(fit_partial2)
pe[pe$op == "~1" & pe$lhs %in% c("N", "E", "A") & pe$group == 2,
   c("lhs", "est", "se", "z", "pvalue", "ci.lower", "ci.upper")]

# Because std.lv = TRUE fixes the latent SD to 1 in the male group, the
# estimate reads directly as a standardized difference (roughly a Cohen d
# relative to men). For the E factor remember that E1 and E2 are
# reverse-keyed -- check the sign of the loadings before you interpret
# the direction of the difference.

# Q8: On which trait(s) do women score higher, on which lower? Which of
#     these differences would you have trusted from a t-test on sum scores
#     -- and what would that t-test have got wrong?
#
# Q9: For the assignment data, measurement invariance across universities
#     is an optional analysis. Based on what you learned here:
#     - What sequence of models would you fit? (five groups!)
#     - What would you do if scalar invariance fails?
#     - What would a latent-mean difference between universities mean?

# Summary: write down which level of invariance holds and what this
# means for comparing men and women on these three traits.
#
# Your summary:
#
#
