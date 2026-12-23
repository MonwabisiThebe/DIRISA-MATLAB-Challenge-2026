function auc = aucScore(y, p)
%AUCSCORE Area under the ROC curve.
%   The chance that a random defaulter gets a higher p than a random
%   repayer (ties count half). 0.5 is guessing, 1 is perfect.
    r = tiedRank(p);
    nPos = sum(y == 1);
    nNeg = sum(y == 0);
    auc = (sum(r(y == 1)) - nPos * (nPos + 1) / 2) / (nPos * nNeg);
end

function r = tiedRank(x)
    [xs, order] = sort(x);
    n = numel(x);
    r = zeros(n, 1);
    i = 1;
    while i <= n
        j = i;
        while j < n && xs(j + 1) == xs(i)
            j = j + 1;
        end
        r(order(i:j)) = (i + j) / 2;   % average rank for a tie
        i = j + 1;
    end
end
