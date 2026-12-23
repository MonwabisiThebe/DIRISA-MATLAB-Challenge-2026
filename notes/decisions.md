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
| Stage 3 | Judge every model by realised profit on out-of-fold predictions, with R1m per 2,000-customer fold | That is what the lender cares about, and each fold is the same size as the test set | Final model R73,082 per fold, raw features R66,313, base rate R4,454, perfect foresight R134,298 | AUC alone |
| Stage 3 | Keep the final features | Beats raw features in all 5 folds (by R1,376 to R16,503) and has the smallest fold-to-fold spread (SD R1,536) | `validate.m` | |
| Stage 3 | Lend L_max to everyone who gets a loan | Profit per rand = (apr − cost)·n/12 − p·(1 − recovery) − 30/L rises with L, so the largest loan is best for every customer | Algebra in `decideLoans` | Smaller loans spread across more customers |
| Stage 3 | Always 12 months | With one p per customer, 12 months earns 0.075·L more than 6 months; `decideLoans` still compares both | | 6 months |
| Stage 3 | No safety margin (offer when expected profit > R0) | A R25 margin changes profit by R125 (noise); R50 or more loses money | Margin test in `validate.m` | Margins of R25 to R200 |
| Stage 3 | Fund down the profit-per-rand list, skipping a loan that no longer fits | Uses the budget almost fully (about R999,900 of R1m) without breaking the cap | | Stopping at the first loan that does not fit |
| Stage 4 | Fit the final model on all 10,000 training customers, then predict test | Cross-validation chose the recipe; the final model should use all the data | `solution.m` | Averaging the 5 fold models |
| Stage 4 | Submit the model's honest p | The brief scores expected profit with the submitted p, so a lower p would inflate the score without making a single loan safer | | Shading p down |
| Stage 4 | Check the submission against every rule before writing it | A broken rule should stop the script, not reach the judges | `checkSubmission`: 8 rules | |
| Stage 4 | Result | 756 loans, R999,868 lent, all 12 months, expected profit R67,648; 1,127 customers were profitable at L_max (R1.41m of demand), so 371 miss out when the R1m runs out | `solution.m` output | |
