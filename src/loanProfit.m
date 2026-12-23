function profit = loanProfit(L, n, risk, P)
%LOANPROFIT Profit of each loan under the brief's formula.
%   profit = loanProfit(L, n, p, P)  expected profit, with p the default probability
%   profit = loanProfit(L, n, y, P)  realised profit, with y the true outcome (0/1)
%   L = 0 (no loan) gives 0.
%
%   Interest - expected loss - cost of funds - origination fee:
%   L*apr*n/12 - risk*L*(1-recovery) - L*costOfFunds*n/12 - fee
    profit = L .* (P.apr - P.costOfFunds) .* n / 12 ...
           - risk .* L .* (1 - P.recovery) ...
           - P.fee;
    profit(L == 0) = 0;
end
