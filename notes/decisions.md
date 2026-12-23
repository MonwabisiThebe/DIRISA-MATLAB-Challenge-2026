# Decision log

One entry per decision: what I chose, why, the evidence, and what I rejected.

| Date | Decision | Why | Evidence | Alternatives rejected |
| --- | --- | --- | --- | --- |
| Stage 1 | Load CSVs with `textscan` into a struct, not `readtable` | The same code then also runs in GNU Octave | `loadCustomers` checks for missing values and unknown contract types and stops if it finds any | `readtable` (MATLAB only) |
| Stage 1 | No cleaning step | Nothing to clean: no missing values, duplicates or odd categories, and test looks like train | `explore.m` summary: means of train and test match to within 2% | Writing imputation code for problems the data does not have |
| Stage 1 | Late payments, days since last payment, tenure and complaints are the variables to watch | Default rate 10.5% at 0 late payments, 25% at 1, 48% at 2, 62% at 3; 14% to 26% across fifths of days since payment; 28% for tenure of 4 months or less vs about 17% after; 18% to 36% by complaints | `explore.m` output, figure 1 | |
| Stage 1 | ARPU and outstanding balance look weak on their own | Default rate flat (18% to 20%) across their fifths | `explore.m` output | Dropping them before testing them in a model |
