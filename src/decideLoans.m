function [L, n, ep] = decideLoans(arpu, p, P, budget, margin)
%DECIDELOANS Loan amount and term for every customer.
%   [L, n, ep] = decideLoans(arpu, p, P, budget, margin)
%   1. Largest loan allowed: L_max = min(2 x ARPU, R10,000).
%   2. Try every term and keep the one with the higher expected profit.
%   3. Keep customers whose expected profit is above margin (rand).
%   4. Rank them by expected profit per rand lent and fund down the list.
%      A loan that no longer fits in the budget is skipped, and the next
%      one that fits is funded instead.
%   L = 0 and n = 0 mean no loan. ep is the expected profit of each loan.

    if nargin < 5, margin = 0; end
    N = numel(p);
    Lmax = min(P.arpuMultiple * arpu, P.maxLoan);

    % Best term for each customer at L_max
    best = -inf(N, 1);
    bestTerm = zeros(N, 1);
    for t = P.terms
        e = loanProfit(Lmax, t, p, P);
        better = e > best;
        best(better) = e(better);
        bestTerm(better) = t;
    end

    % Profit per rand grows with the amount (the R30 fee is spread over
    % more rand), so L_max is also the best amount for every customer.
    eligible = best > margin & Lmax >= P.minLoan;
    ratio = best ./ Lmax;
    ratio(~eligible) = -inf;
    [~, order] = sort(ratio, 'descend');

    L = zeros(N, 1);
    n = zeros(N, 1);
    left = budget;
    for i = order'
        if ~eligible(i)
            break                       % the rest are not profitable
        end
        if Lmax(i) <= left
            L(i) = Lmax(i);
            n(i) = bestTerm(i);
            left = left - Lmax(i);
        end
    end
    ep = loanProfit(L, n, p, P);
end
