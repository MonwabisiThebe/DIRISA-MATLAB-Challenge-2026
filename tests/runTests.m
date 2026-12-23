%% Small checks on the functions, with answers worked out by hand
% Run from the project folder: run('tests/runTests.m')
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
P = loanParams();
passed = 0;

% loanProfit: R1,000 for 12 months at p = 0.05
% 1000*0.20 - 0.05*1000*0.70 - 1000*0.05 - 30 = 200 - 35 - 50 - 30 = 85
assert(abs(loanProfit(1000, 12, 0.05, P) - 85) < 1e-9); passed = passed + 1;
% Same loan defaults (y = 1): 200 - 700 - 50 - 30 = -580
assert(abs(loanProfit(1000, 12, 1, P) + 580) < 1e-9); passed = passed + 1;
% 6 months at p = 0.05: 100 - 35 - 25 - 30 = 10
assert(abs(loanProfit(1000, 6, 0.05, P) - 10) < 1e-9); passed = passed + 1;
% No loan, no profit (and no R30 fee)
assert(loanProfit(0, 0, 0.3, P) == 0); passed = passed + 1;

% decideLoans: L_max rule, 12 months, profitable only, budget respected
arpu = [500; 6000; 300; 40];
p    = [0.05; 0.05; 0.60; 0.05];
[L, n] = decideLoans(arpu, p, P, 1e6);
assert(isequal(L, [1000; 10000; 0; 0]));   % 2xARPU, capped at R10k; risky and tiny (R80) refused
assert(isequal(n, [12; 12; 0; 0])); passed = passed + 2;
[L, ~] = decideLoans(arpu, p, P, 5000);    % R10k loan no longer fits, R1k does
assert(isequal(L, [1000; 0; 0; 0])); passed = passed + 1;

% aucScore: perfect, reversed, all tied
assert(aucScore([0; 0; 1; 1], [0.1; 0.2; 0.8; 0.9]) == 1); passed = passed + 1;
assert(aucScore([0; 0; 1; 1], [0.9; 0.8; 0.2; 0.1]) == 0); passed = passed + 1;
assert(aucScore([0; 0; 1; 1], [0.5; 0.5; 0.5; 0.5]) == 0.5); passed = passed + 1;

% fitLogistic reaches the maximum likelihood: at the optimum the slope of
% the log-likelihood is zero, so for the intercept and every feature
% sum(x .* (y - p)) = 0. In particular mean(p) equals mean(y).
x = [(1:12)', mod((1:12)', 3)];
yy = [0 0 1 0 0 1 0 1 1 0 1 1]';
m = fitLogistic(x, yy);
pp = predictLogistic(m, x);
assert(abs(mean(pp) - mean(yy)) < 1e-8);
assert(all(abs(x' * (yy - pp)) < 1e-8)); passed = passed + 1;

% stratifiedFolds: every fold has the same number of defaulters (+/- 1)
y = [ones(37, 1); zeros(163, 1)];
f = stratifiedFolds(y, (1:200)', 5);
counts = arrayfun(@(k) sum(y(f == k)), 1:5);
assert(max(counts) - min(counts) <= 1); passed = passed + 1;

fprintf('All %d tests passed\n', passed);
