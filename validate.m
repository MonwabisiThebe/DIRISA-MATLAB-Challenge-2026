%% Stage 2: compare models with 5-fold cross-validation
% Each customer is scored by a model that never saw them (out-of-fold).

addpath('src');
D = loadCustomers('data/train.csv');
y = D.default;
K = 5;
fold = stratifiedFolds(y, D.customer_id, K);

sets = {'raw', 'late_capped', 'plus_new', 'final'};
oof = zeros(numel(y), numel(sets));

fprintf('%-16s %7s %9s %7s\n', 'features', 'AUC', 'log-loss', 'Brier');
for s = 1:numel(sets)
    X = buildFeatures(D, sets{s});
    for k = 1:K
        tr = fold ~= k;
        model = fitLogistic(X(tr, :), y(tr));
        oof(~tr, s) = predictLogistic(model, X(~tr, :));
    end
    p = oof(:, s);
    logloss = -mean(y .* log(p) + (1 - y) .* log(1 - p));
    brier = mean((p - y).^2);
    fprintf('%-16s %7.4f %9.4f %7.4f\n', sets{s}, aucScore(y, p), logloss, brier);
end

% For reference: everyone gets the base rate
p0 = repmat(mean(y), size(y));
fprintf('%-16s %7.4f %9.4f %7.4f\n', 'base rate only', 0.5, ...
    -mean(y .* log(p0) + (1 - y) .* log(1 - p0)), mean((p0 - y).^2));

%% Calibration of the final model: predicted vs observed default, by tenth
% p goes straight into the profit formula, so it has to be right on
% average, not only in order.
p = oof(:, strcmp(sets, 'final'));
[~, order] = sort(p);
decile = zeros(size(p));
decile(order) = ceil((1:numel(p))' / numel(p) * 10);
fprintf('\nCalibration (final model)\n%6s %10s %10s\n', 'tenth', 'predicted', 'observed');
gap = zeros(10, 1);
for d = 1:10
    in = decile == d;
    gap(d) = abs(mean(p(in)) - mean(y(in)));
    fprintf('%6d %9.1f%% %9.1f%%\n', d, 100*mean(p(in)), 100*mean(y(in)));
end
fprintf('Largest gap: %.1f points\n', 100*max(gap));
