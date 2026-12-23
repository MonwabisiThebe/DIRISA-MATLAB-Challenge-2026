function P = loanParams()
%LOANPARAMS Financial terms from the challenge brief, in one place.
    P.apr          = 0.20;      % interest charged per year
    P.costOfFunds  = 0.05;      % cost of the lender's money per year
    P.recovery     = 0.30;      % share of principal recovered on default
    P.fee          = 30;        % origination cost per loan (rand)
    P.minLoan      = 100;       % smallest loan allowed (rand)
    P.maxLoan      = 10000;     % largest loan allowed (rand)
    P.arpuMultiple = 2;         % L_max = min(2 x monthly ARPU, R10,000)
    P.terms        = [6 12];    % months
    P.capital      = 1e6;       % total that can be lent (rand)
end
