# =============================================================================
# Exercise Module C: Ordinal Indicators -- When Items Are Not Rulers
# Optional Module | ~35 minutes
# =============================================================================
# In this exercise you will:
#   (A) Look at item distributions; compare Pearson and polychoric correlations
#   (B) Fit the same CFA treating the items as continuous (MLR) and as
#       ordinal (WLSMV); compare loadings and factor correlations
#   (C) Read thresholds
#   (D) Decide which estimator your own data need, and say why
#   BONUS: measurement invariance with ordinal items
# =============================================================================

pacman::p_load(lavaan, psych, semTools, ggplot2)

# Same items as Exercise 7: three Big Five factors, four items each.
data(bfi)
dat <- bfi
items <- c("N1", "N2", "N3", "N4", "E1", "E2", "E3", "E4", "A2", "A3", "A4", "A5")

model <- "
  N =~ N1 + N2 + N3 + N4
  E =~ E1 + E2 + E3 + E4
  A =~ A2 + A3 + A4 + A5
"


# =============================================================================
# Part A: Distributions and correlations (10 min)
# =============================================================================

# Response distributions (1 = very inaccurate ... 6 = very accurate)
long <- stack(dat[, items])
names(long) <- c("resp", "item")
ggplot(long[!is.na(long$resp), ], aes(factor(resp))) +
  geom_bar(aes(y = after_stat(prop), group = 1), fill = "#0028a5") +
  facet_wrap(~item, ncol = 4) +
  labs(x = "response category", y = "proportion") +
  theme_minimal()

# Q1: Which items are roughly symmetric? Which pile up at one end
#     (ceiling or floor)? Would you call any of them "approximately
#     continuous and normal"?

# Pearson correlations (what ML uses) vs. polychoric correlations (what the
# ordinal estimator uses)
r_pearson <- cor(dat[, items], use = "pairwise.complete.obs")
r_poly    <- lavCor(dat[, items], ordered = TRUE)

round(r_pearson[1:4, 1:4], 2)
round(r_poly[1:4, 1:4], 2)

# How much larger is the polychoric correlation, item pair by item pair?
diff_r <- r_poly - r_pearson
round(diff_r[upper.tri(diff_r)][order(-abs(diff_r[upper.tri(diff_r)]))][1:6], 3)

# Q2: Are the polychoric correlations always larger in absolute value?
#     For which pairs is the difference largest -- and are those the
#     skewed items from Q1?


# =============================================================================
# Part B: Continuous vs. ordinal CFA (10 min)
# =============================================================================

# Continuous treatment with robust ML (what Exercise 7 did)
fit_ml <- cfa(model, data = dat, std.lv = TRUE,
              estimator = "MLR", missing = "fiml")

# Ordinal treatment: ordered = TRUE switches on thresholds, polychoric
# correlations and the WLSMV estimator. FIML is not available here; lavaan
# uses pairwise deletion for the cross-tables.
fit_ord <- cfa(model, data = dat, std.lv = TRUE,
               ordered = TRUE, estimator = "WLSMV")

# Loadings and factor correlations side by side. The ordinal solution has
# extra rows (thresholds "|", scaling factors "~*~"), so merge on the
# parameter, do not rely on row order.
s_ml  <- standardizedSolution(fit_ml)[, c("lhs", "op", "rhs", "est.std")]
s_ord <- standardizedSolution(fit_ord)[, c("lhs", "op", "rhs", "est.std")]
both <- merge(s_ml, s_ord, by = c("lhs", "op", "rhs"),
              suffixes = c("_MLR", "_WLSMV"))
both <- both[both$op %in% c("=~", "~~") & both$lhs != both$rhs, ]
both[, 4:5] <- round(both[, 4:5], 2)
both[order(both$op, both$lhs), ]

# Q3: Which estimates change most? Is the direction of the change what
#     Part A predicted?

# Fit -- read the SCALED versions
round(fitMeasures(fit_ml,  c("chisq.scaled", "df", "cfi.robust", "rmsea.robust", "srmr")), 3)
round(fitMeasures(fit_ord, c("chisq.scaled", "df", "cfi.scaled", "rmsea.scaled", "srmr")), 3)

# Q4: CFI is higher and RMSEA is higher under WLSMV. Which model "fits
#     better"? (Trick question: the two chi-squares have different
#     distributions and different baseline models. Fit indices are not
#     comparable across estimators. Choose the estimator from the data,
#     then judge fit within that choice.)


# =============================================================================
# Part C: Thresholds (5 min)
# =============================================================================
# Six categories -> five thresholds per item: the cut points on the
# underlying continuous tendency y*. Intercepts are gone; the thresholds
# carry the location.

pe <- parameterEstimates(fit_ord)
pe[pe$op == "|" & pe$lhs %in% c("N1", "A5"), c("lhs", "rhs", "est")]

# Q5: For A5 most thresholds are negative; for N1 they are spread around
#     zero. Match this to the bar charts from Part A. What does a
#     threshold of -2.0 mean in words?


# =============================================================================
# Part D: Decide (5 min)
# =============================================================================
# Q6: Write two sentences for a methods section that (a) name the
#     estimator you would use for these items and (b) justify it with the
#     number of categories and the distributions. Then do the same for the
#     items in YOUR OWN research.
#
# Your two sentences:
#
#


# =============================================================================
# BONUS: Ordinal invariance across gender (take-home)
# =============================================================================
# With ordinal items the invariance ladder gets an extra rung: thresholds.
# semTools::measEq.syntax() writes the lavaan syntax for each step.

# dat$gender <- factor(dat$gender, labels = c("male", "female"))
# cfg <- measEq.syntax(configural.model = model, data = dat, ordered = items,
#                      parameterization = "delta", ID.fac = "std.lv",
#                      ID.cat = "Wu.Estabrook.2016", group = "gender",
#                      group.equal = "configural", return.fit = TRUE)
# thr <- measEq.syntax(configural.model = model, data = dat, ordered = items,
#                      parameterization = "delta", ID.fac = "std.lv",
#                      ID.cat = "Wu.Estabrook.2016", group = "gender",
#                      group.equal = c("thresholds"), return.fit = TRUE)
# ldg <- measEq.syntax(configural.model = model, data = dat, ordered = items,
#                      parameterization = "delta", ID.fac = "std.lv",
#                      ID.cat = "Wu.Estabrook.2016", group = "gender",
#                      group.equal = c("thresholds", "loadings"), return.fit = TRUE)
# lavTestLRT(cfg, thr, ldg)
