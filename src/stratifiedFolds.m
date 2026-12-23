function fold = stratifiedFolds(y, id, k)
%STRATIFIEDFOLDS Assign each customer to one of k folds.
%   Defaulters and repayers are each sorted by customer_id and dealt out
%   1, 2, ..., k, 1, 2, ... so every fold has the same default rate.
%   No random numbers are used, so MATLAB and Octave give identical folds.
    fold = zeros(numel(y), 1);
    for cls = [0 1]
        idx = find(y == cls);
        [~, order] = sort(id(idx));
        idx = idx(order);
        fold(idx) = mod((0:numel(idx) - 1)', k) + 1;
    end
end
