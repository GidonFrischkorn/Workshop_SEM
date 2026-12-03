# Source of the console output on the opening slide of unit 07 ("Excellent fit
# indices do not make a model good"): a correctly specified 3 x 3 CFA with
# perfect fit and a negative residual variance (Heywood case) for item_3.
# Output pasted into units/_u07-estimation.qmd from lavaan 0.7-3, 2026-12-03.
library(lavaan)

pop <- "f1 =~ 0.7*item_1 + 0.75*item_2 + 0.99*item_3
        f2 =~ 0.7*item_4 + 0.7*item_5 + 0.7*item_6
        f3 =~ 0.7*item_7 + 0.7*item_8 + 0.7*item_9
        f1 ~~ 0.4*f2; f1 ~~ 0.3*f3; f2 ~~ 0.3*f3"
model <- "f1 =~ item_1 + item_2 + item_3
          f2 =~ item_4 + item_5 + item_6
          f3 =~ item_7 + item_8 + item_9"

dat <- simulateData(pop, sample.nobs = 150, standardized = TRUE, seed = 77)
fit <- cfa(model, data = dat) # warns: some estimated ov variances are negative
summary(fit, fit.measures = TRUE)
# chi2(24) = 21.053, p = .636, CFI = 1.000, RMSEA = 0.000; .item_3 variance -0.192
