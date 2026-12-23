# DIRISA MATLAB Challenge 2026: short-term loan decisions

A telco wants to offer short-term loans. For each of 2,000 test customers, decide whether to offer a loan, how much and for how long (6 or 12 months), so that expected portfolio profit is as high as possible within a R1,000,000 capital pool.

A personal project, written and run in MATLAB from scratch, based on the DIRISA MATLAB Challenge 2026 brief. The challenge itself ended in December 2026; this is my own solution, not a competition entry.

## Rules in short (from the challenge brief)

| Item | Rule |
| --- | --- |
| Loan amount | 0, or R100 up to L_max = min(2 × monthly ARPU, R10,000) |
| Term | 6 or 12 months (0 when no loan) |
| Finance | APR 20%, cost of funds 5%, recovery 30%, origination R30 per loan |
| Expected profit | L·APR·n/12 − p·L·(1−RR) − L·cost·n/12 − 30 |
| Capital | Total lent ≤ R1,000,000 |
| Output | One MATLAB script that writes `submission.csv` (customer_id, p_i, L_i, n_i) |

## Layout

| Folder | Contents |
| --- | --- |
| `data/` | Where `train.csv` and `test.csv` go (not published; see `data/README.md`) |
| `docs/` | Notes and figures for the write-up |
| `src/` | Functions used by the scripts |
| `notes/` | My decision log and AI log |
| `results/` | Figures and outputs |

## Progress

- [x] Explore the data and write down what I see (`explore.m`)
- [x] Default model: logistic regression, AUC 0.75 out of fold (`validate.m`)
- [x] Validate in money terms: R73,082 realised profit per R1m fold (`validate.m`)
- [x] Decision rule: L_max, 12 months, offer if expected profit > 0 (`src/decideLoans.m`)
- [x] Spend the R1m: rank by profit per rand, skip loans that do not fit
- [x] Write and check `submission.csv` (`solution.m`, 8 rule checks)
- [x] One figure (`results/fig2_who_gets_funded.png`)
- [ ] Write up the approach and results in my own words
