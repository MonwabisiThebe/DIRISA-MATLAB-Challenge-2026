%% Short-term loan decisions: the final solution
% Run from the project folder. Fits the model on all of train.csv,
% predicts test.csv, decides who gets what loan, and writes
% submission.csv plus one figure. Choices are explained in
% notes/decisions.md; validate.m shows the evidence.

addpath('src');
P = loanParams();
D = loadCustomers('data/train.csv');
T = loadCustomers('data/test.csv');

%% 1. Fit the default model on all training customers
[Xtrain, names] = buildFeatures(D, 'final');
model = fitLogistic(Xtrain, D.default);
fprintf('Model fitted in %d iterations\n', model.iterations);
fprintf('%-24s %8s\n', 'feature', 'weight');
fprintf('%-24s %8.3f\n', 'intercept', model.beta(1));
for k = 1:numel(names)
    fprintf('%-24s %8.3f\n', names{k}, model.beta(k + 1));
end

%% 2. Predict default probability for the test customers
p = predictLogistic(model, buildFeatures(T, 'final'));
fprintf('\nTest p: mean %.3f, min %.3f, max %.3f\n', mean(p), min(p), max(p));

%% 3. Decide amount and term, and spend the R1m
[L, n, ep] = decideLoans(T.monthly_arpu, p, P, P.capital);
Lmax = min(P.arpuMultiple * T.monthly_arpu, P.maxLoan);
profitable = loanProfit(Lmax, 12, p, P) > 0;
fprintf('Profitable at L_max: %d customers, R%.0f of demand\n', sum(profitable), sum(Lmax(profitable)));
fprintf('Funded: %d loans, R%.0f lent, terms used: %s\n', sum(L > 0), sum(L), mat2str(unique(n(L > 0))'));
fprintf('Expected profit: R%.0f\n', sum(ep));
fprintf('Profitable but not funded (budget ran out): %d\n', sum(profitable & L == 0));

%% 4. Check and write submission.csv
S.customer_id = T.customer_id;
S.p = p;
S.L = L;
S.n = n;
checkSubmission(S, T, P);
fid = fopen('submission.csv', 'w');
fprintf(fid, 'customer_id,p_i,L_i,n_i\n');
for i = 1:numel(S.customer_id)
    fprintf(fid, '%d,%.6f,%.2f,%d\n', S.customer_id(i), S.p(i), S.L(i), S.n(i));
end
fclose(fid);
fprintf('Wrote submission.csv\n');

%% 5. One figure: who gets funded, and why
f = figure('Visible', 'off', 'Position', [100 100 900 380]);
funded = L > 0;
scatter(p(~funded), Lmax(~funded), 10, [0.75 0.75 0.75], 'filled'); hold on;
scatter(p(funded), Lmax(funded), 10, [0.15 0.35 0.6], 'filled');
pp = linspace(0.001, 0.25, 200);
breakeven = P.fee ./ ((P.apr - P.costOfFunds) - pp * (1 - P.recovery));
plot(pp, breakeven, 'k--', 'LineWidth', 1.2);
xlim([0 0.6]); ylim([0 10500]);
xlabel('Predicted default probability p'); ylabel('Largest loan allowed, L_{max} (R)');
legend({'Not funded', 'Funded', 'Break-even: expected profit = 0'}, 'Location', 'northeast');
title(sprintf('%d loans, R%.1fk of R1m lent, expected profit R%.1fk', sum(funded), sum(L) / 1e3, sum(ep) / 1e3));
grid on;
if ~exist('results', 'dir'), mkdir('results'); end
print(f, 'results/fig2_who_gets_funded.png', '-dpng', '-r110');
close(f);
fprintf('Saved results/fig2_who_gets_funded.png\n');
