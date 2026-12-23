function [X, names] = buildFeatures(D, set)
%BUILDFEATURES Turn the customer struct into a numeric feature matrix.
%   [X, names] = buildFeatures(D, 'raw')   the 7 original columns
%   [X, names] = buildFeatures(D, 'final') the columns chosen in validate.m
%   'late_capped' and 'plus_new' are the steps in between.
%
%   Every feature uses only that customer's own row, so nothing learned
%   from other customers (or from the test set) leaks in.

    late = D.num_late_payments_12m;
    raw = [D.monthly_arpu, D.tenure_months, D.postpaid, late, ...
           D.days_since_last_payment, D.outstanding_balance, D.complaints_count];
    rawNames = {'monthly_arpu', 'tenure_months', 'postpaid', 'num_late_payments_12m', ...
                'days_since_last_payment', 'outstanding_balance', 'complaints_count'};

    switch set
        case 'raw'
            X = raw;
            names = rawNames;
        case 'late_capped'
            % 4 or more late payments are rare (25 customers); cap so they
            % do not pull the late-payment slope around
            X = raw;
            X(:, 4) = min(late, 4);
            names = rawNames;
        case 'plus_new'
            % late payments capped, plus a flag for new customers
            % (tenure of 4 months or less: 28% default vs about 17%)
            X = [raw, double(D.tenure_months <= 4)];
            X(:, 4) = min(late, 4);
            names = [rawNames, {'new_customer'}];
        case 'final'
            % as 'plus_new', plus balance relative to monthly bill:
            % R600 owed means more on a R300 plan than on a R3,000 plan
            X = [raw, double(D.tenure_months <= 4), D.outstanding_balance ./ D.monthly_arpu];
            X(:, 4) = min(late, 4);
            names = [rawNames, {'new_customer', 'balance_to_arpu'}];
        otherwise
            error('buildFeatures:set', 'Unknown feature set %s', set);
    end
end
