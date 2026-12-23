function checkSubmission(S, T, P)
%CHECKSUBMISSION Stop with an error if the submission breaks a rule.
%   S has fields customer_id, p, L, n; T is the test data.
    N = numel(T.customer_id);
    Lmax = min(P.arpuMultiple * T.monthly_arpu, P.maxLoan);
    offered = S.L > 0;
    rules = {
        numel(S.customer_id) == N,                         'one row per test customer'
        isequal(sort(S.customer_id), sort(T.customer_id)), 'same customer ids as test.csv'
        all(S.p >= 0 & S.p <= 1),                          'p between 0 and 1'
        all(S.L == 0 | S.L >= P.minLoan),                  'loan is 0 or at least R100'
        all(S.L <= Lmax + 1e-9),                           'loan at most L_max'
        all(ismember(S.n(offered), P.terms)),              'term is 6 or 12 when a loan is offered'
        all(S.n(~offered) == 0),                           'term is 0 when no loan'
        sum(S.L) <= P.capital,                             'total lent within R1m'
    };
    for r = 1:size(rules, 1)
        if ~rules{r, 1}
            error('checkSubmission:rule', 'Rule broken: %s', rules{r, 2});
        end
    end
    fprintf('All %d submission checks passed\n', size(rules, 1));
end
