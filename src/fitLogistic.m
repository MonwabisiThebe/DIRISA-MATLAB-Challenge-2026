function model = fitLogistic(X, y)
%FITLOGISTIC Logistic regression fitted by Newton's method (IRLS).
%   model = fitLogistic(X, y) with X an n-by-k matrix and y 0/1.
%   Columns are standardised with the training mean and standard
%   deviation, which are stored so new data gets the same scaling.
%
%   This is what fitglm(X, y, 'Distribution', 'binomial') does; it is
%   written out so every step can be explained and so it runs in Octave.

    model.mu = mean(X, 1);
    model.sd = std(X, 0, 1);
    model.sd(model.sd == 0) = 1;
    Z = [ones(size(X, 1), 1), (X - model.mu) ./ model.sd];

    b = zeros(size(Z, 2), 1);
    for iter = 1:50
        p = 1 ./ (1 + exp(-Z * b));
        w = p .* (1 - p);                 % variance of each 0/1 outcome
        gradient = Z' * (y - p);          % slope of the log-likelihood
        hessian = Z' * (Z .* w);          % its curvature
        step = hessian \ gradient;
        b = b + step;
        if max(abs(step)) < 1e-10
            break
        end
    end
    model.beta = b;
    model.iterations = iter;
end
