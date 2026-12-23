# DIRISA MATLAB Challenge 2026: short-term loan decisions

A telco wants to offer short-term loans. For each of 2,000 test customers, decide whether to offer a loan, how much and for how long (6 or 12 months), so that expected portfolio profit is as high as possible within a R1,000,000 capital pool.

A personal project based on the DIRISA MATLAB Challenge 2026 brief, rebuilt from scratch after the challenge ended in December 2026. It is not a competition entry.

## Rules in short (from the challenge brief)

| Item | Rule |
| --- | --- |
| Loan amount | 0, or R100 up to L_max = min(2 × monthly ARPU, R10,000) |
| Term | 6 or 12 months (0 when no loan) |
| Finance | APR 20%, cost of funds 5%, recovery 30%, origination R30 per loan |
| Expected profit | L·APR·n/12 − p·L·(1−RR) − L·cost·n/12 − 30 |
| Capital | Total lent ≤ R1,000,000 |
| Output | One MATLAB script that writes `submission.csv` (customer_id, p_i, L_i, n_i) |

## Result

| Measure | Value |
| --- | --- |
| Model | Logistic regression on 9 features, fitted by Newton's method |
| Out-of-fold AUC | 0.751 (0.5 = guessing, 1 = perfect) |
| Calibration | Predicted and observed default within 1.9 points in every tenth |
| Realised profit, out of fold | R73,082 per R1m of lending (raw features R66,313; perfect foresight R134,298) |
| Test decisions | 756 loans, R999,868 lent, all 12 months |
| Expected profit on test | R67,648 |

![Who gets funded](results/fig2_who_gets_funded.png)

## Approach

1. **Explore** (`explore.m`). Nothing needed cleaning. Late payments carry most of the signal: 10.5% default at 0 late payments, 25% at 1, 48% at 2, 62% at 3. New customers (4 months or less) default at 28% against about 17%.
2. **Model** (`validate.m`, `src/fitLogistic.m`). Logistic regression, because the profit formula needs calibrated probabilities. Features: the 7 columns, late payments capped at 4, a new-customer flag, and balance divided by ARPU. Each addition was kept only if it improved out-of-fold AUC and log-loss.
3. **Judge in rand** (`validate.m`). Every option was scored by realised profit on 5 folds of 2,000 customers, each given the full R1m, so each fold looks like the test set.
4. **Decide** (`src/decideLoans.m`). Profit per rand rises with the loan amount, so every funded customer gets L_max. 12 months always beats 6, because interest grows with the term while the expected loss does not. Customers with expected profit above zero are ranked by profit per rand and funded until the R1m runs out.
5. **Check and write** (`solution.m`, `src/checkSubmission.m`). 8 rule checks run before `submission.csv` is written.

## Run it

Put `train.csv` and `test.csv` in `data/`, then from the project folder in MATLAB (or GNU Octave):

```matlab
explore          % stage 1: the data
validate         % stages 2-3: model comparison, calibration, profit
solution         % final model, submission.csv, figure
run('tests/runTests.m')   % 12 hand-worked checks
```

Every number above comes from these scripts. They were run in GNU Octave 8.4; the code uses no toolbox functions, so MATLAB gives the same folds and numbers. A scikit-learn fit of the same model matches the probabilities to within 0.000001.

## Limits

- About 8 feature sets were compared on the same folds, so the out-of-fold numbers are slightly optimistic.
- The brief's formula keeps the full interest even when a loan defaults, which flatters every lender's profit.
- Expected profit is scored with the lender's own p, so it is only as honest as the model. These are the model's unadjusted probabilities.
- With one 12-month default label, the model cannot say whether risk differs between a 6- and a 12-month loan.

## Use of AI

This project was developed with AI assistance (Claude, by Anthropic). AI was used as a tool, not as a substitute for checking:

- every number in this README is produced by the scripts and can be reproduced by running them;
- 12 tests check the functions against answers worked out by hand;
- the model was cross-checked against an independent implementation (scikit-learn), which matches to within 0.000001;
- every modelling choice is recorded with its evidence, and the options rejected, in `notes/decisions.md`.

## Layout

| Folder | Contents |
| --- | --- |
| `data/` | Where `train.csv` and `test.csv` go (not published; see `data/README.md`) |
| `docs/` | Notes and figures for the write-up |
| `src/` | Functions used by the scripts |
| `notes/` | Decision log: every choice, the evidence and what was rejected |
| `tests/` | Hand-worked checks of the functions |
| `results/` | Figures |

## Progress

- [x] Explore the data and write down what I see (`explore.m`)
- [x] Default model: logistic regression, AUC 0.75 out of fold (`validate.m`)
- [x] Validate in money terms: R73,082 realised profit per R1m fold (`validate.m`)
- [x] Decision rule: L_max, 12 months, offer if expected profit > 0 (`src/decideLoans.m`)
- [x] Spend the R1m: rank by profit per rand, skip loans that do not fit
- [x] Write and check `submission.csv` (`solution.m`, 8 rule checks)
- [x] One figure (`results/fig2_who_gets_funded.png`)
- [x] Write up the approach and results
