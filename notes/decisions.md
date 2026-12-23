# Decision log

One entry per decision: what I chose, why, the evidence, and what I rejected.

| Stage | Decision | Why | Evidence | Alternatives rejected |
| --- | --- | --- | --- | --- |
| Stage 1 | Load CSVs with `textscan` into a struct, not `readtable` | The same code then also runs in GNU Octave | `loadCustomers` checks for missing values and unknown contract types and stops if it finds any | `readtable` (MATLAB only) |
| Stage 1 | No cleaning step | Nothing to clean: no missing values, duplicates or odd categories, and test looks like train | `explore.m` summary: means of train and test match to within 2% | Writing imputation code for problems the data does not have |
| Stage 1 | Late payments, days since last payment, tenure and complaints are the variables to watch | Default rate 10.5% at 0 late payments, 25% at 1, 48% at 2, 62% at 3; 14% to 26% across fifths of days since payment; 28% for tenure of 4 months or less vs about 17% after; 18% to 36% by complaints | `explore.m` output, figure 1 | |
| Stage 1 | ARPU and outstanding balance look weak on their own | Default rate flat (18% to 20%) across their fifths | `explore.m` output | Dropping them before testing them in a model |
| Stage 2 | Logistic regression, written out as Newton's method (`fitLogistic`) | Gives calibrated probabilities, which the profit formula needs; simple to explain; converges in 6 iterations | Calibration by tenth: largest gap 1.9 points | `fitglm` (same model, but a black box and MATLAB-only); trees (less calibrated, harder to explain) |
| Stage 2 | 5 folds dealt out by customer_id within each class, no random numbers | Same folds in MATLAB and Octave; every fold keeps the 18.9% default rate; customer_id is unrelated to the data (correlation with default −0.002) | `stratifiedFolds` | Random folds (`cvpartition`), which differ between MATLAB and Octave |
| Stage 2 | Final features: the 7 columns, late payments capped at 4, a new-customer flag (tenure 4 months or less), balance ÷ ARPU | Each step improves out-of-fold AUC and log-loss: raw 0.7390, capped 0.7390, + new customer 0.7462, + balance ÷ ARPU 0.7512 | `validate.m` | log(1+balance) 0.7495, log(1+ARPU) 0.7461, both logs 0.7493: all below the ratio |
| Stage 2 | Caveat | About 8 variants were compared on the same folds, so the final AUC is slightly optimistic | | |
