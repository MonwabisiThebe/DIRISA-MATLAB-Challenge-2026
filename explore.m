%% Stage 1: explore the training data
% Run from the project folder. Prints a summary, the default rate by each
% variable, and saves two figures to results/.

addpath('src');
D = loadCustomers('data/train.csv');
T = loadCustomers('data/test.csv');
y = D.default;
n = numel(y);

fprintf('Train: %d customers, %.1f%% default within 12 months\n', n, 100*mean(y));
fprintf('Test:  %d customers\n', numel(T.customer_id));
fprintf('Duplicate customer_id in train: %d\n\n', n - numel(unique(D.customer_id)));

%% Summary of each numeric column
vars = {'monthly_arpu', 'tenure_months', 'num_late_payments_12m', ...
        'days_since_last_payment', 'outstanding_balance', 'complaints_count'};
fprintf('%-24s %8s %8s %8s %8s %8s\n', 'variable', 'min', 'median', 'mean', 'max', 'test mean');
for k = 1:numel(vars)
    v = D.(vars{k});
    fprintf('%-24s %8.0f %8.0f %8.1f %8.0f %8.1f\n', vars{k}, min(v), median(v), mean(v), max(v), mean(T.(vars{k})));
end
fprintf('%-24s %8.1f%% postpaid in train, %.1f%% in test\n\n', 'contract', 100*mean(D.postpaid), 100*mean(T.postpaid));

%% Default rate by contract and by late payments
fprintf('Default rate by contract: prepaid %.1f%%, postpaid %.1f%%\n', ...
    100*mean(y(D.postpaid == 0)), 100*mean(y(D.postpaid == 1)));

late = min(D.num_late_payments_12m, 4);   % only 25 customers have 4 or more
fprintf('\nLate payments in last 12 months (4 = 4 or more)\n');
for k = 0:4
    in = late == k;
    fprintf('  %d: %5d customers, %5.1f%% default\n', k, sum(in), 100*mean(y(in)));
end

%% Default rate by fifths (quintiles) of each continuous variable
fprintf('\nDefault rate by fifth of each variable (lowest fifth first)\n');
cont = {'monthly_arpu', 'tenure_months', 'days_since_last_payment', 'outstanding_balance'};
for k = 1:numel(cont)
    v = D.(cont{k});
    [~, order] = sort(v);
    bin = zeros(n, 1);
    bin(order) = ceil((1:n)' / n * 5);
    rates = zeros(1, 5);
    for b = 1:5
        rates(b) = 100 * mean(y(bin == b));
    end
    fprintf('  %-24s %s\n', cont{k}, sprintf('%6.1f%%', rates));
end

%% Complaints: mostly zero, so count values instead of fifths
fprintf('\nDefault rate by complaints\n');
for k = 0:max(D.complaints_count)
    in = D.complaints_count == k;
    fprintf('  %d: %5d customers, %5.1f%% default\n', k, sum(in), 100*mean(y(in)));
end

%% Short tenure looked different, so look closer
fprintf('\nDefault rate by tenure band\n');
edges = [0 4 12 36 inf];
for b = 1:numel(edges) - 1
    in = D.tenure_months > edges(b) & D.tenure_months <= edges(b + 1);
    if b == 1, in = D.tenure_months <= edges(2); end
    fprintf('  %4g < tenure <= %-4g %5d customers, %5.1f%% default\n', edges(b), edges(b + 1), sum(in), 100*mean(y(in)));
end

%% Figure 1: default rate by late payments and by tenure
if ~exist('results', 'dir'), mkdir('results'); end
f = figure('Visible', 'off', 'Position', [100 100 900 360]);
subplot(1, 2, 1);
r = arrayfun(@(k) 100*mean(y(late == k)), 0:4);
bar(0:4, r, 'FaceColor', [0.15 0.35 0.6]);
xlabel('Late payments in last 12 months (4 = 4+)'); ylabel('Default rate (%)');
ylim([0 70]); title('Late payments carry most of the signal');
subplot(1, 2, 2);
tb = min(D.tenure_months, 60);
centres = 3:6:57;
r2 = arrayfun(@(c) 100*mean(y(tb > c - 3 & tb <= c + 3)), centres);
plot(centres, r2, '-o', 'Color', [0.15 0.35 0.6], 'LineWidth', 1.5);
xlabel('Tenure (months, capped at 60)'); ylabel('Default rate (%)');
ylim([0 30]); grid on;
title('New customers default more');
print(f, 'results/fig1_default_by_late_and_tenure.png', '-dpng', '-r110');
close(f);
fprintf('\nSaved results/fig1_default_by_late_and_tenure.png\n');
