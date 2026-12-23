function p = predictLogistic(model, X)
%PREDICTLOGISTIC Default probability for each row of X.
    Z = [ones(size(X, 1), 1), (X - model.mu) ./ model.sd];
    p = 1 ./ (1 + exp(-Z * model.beta));
end
