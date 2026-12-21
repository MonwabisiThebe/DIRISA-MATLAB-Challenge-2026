# DIRISA MATLAB Challenge 2026: short-term loan decisions

A telco wants to offer short-term loans. For each of 2,000 test customers, decide whether to offer a loan, how much and for how long (6 or 12 months), so that expected portfolio profit is as high as possible within a R1,000,000 capital pool.

A personal project, written and run in MATLAB from scratch, based on the DIRISA MATLAB Challenge 2026 brief. The challenge itself ended in December 2026; this is my own solution, not a competition entry.

## Rules in short (full brief in `docs/Challenge_Brief.pdf`)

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
| `data/` | `train.csv` (10,000 customers, with `label_default_12m`) and `test.csv` (2,000 customers) |
| `docs/` | The challenge brief |
| `notes/` | My decision log and AI log |
| `results/` | Figures and outputs |

## Progress

- [ ] Explore the data and write down what I see
- [ ] Baseline default model
- [ ] Validate in money terms, not only accuracy
- [ ] Decision rule: amount, term, offer or not
- [ ] Spend the R1m: ranking and allocation
- [ ] Write and check `submission.csv`
- [ ] One figure
- [ ] Write up the approach and results in my own words
