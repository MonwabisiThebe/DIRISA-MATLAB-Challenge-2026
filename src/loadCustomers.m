function D = loadCustomers(file)
%LOADCUSTOMERS Read a customer CSV into a struct of column vectors.
%   D = loadCustomers('data/train.csv') returns one field per column.
%   contract_type becomes D.postpaid (1 = postpaid, 0 = prepaid).
%   label_default_12m is read only if the file has it (train.csv does,
%   test.csv does not).
%
%   textscan is used instead of readtable so the same code also runs in
%   GNU Octave, which has no readtable.

    fid = fopen(file, 'r');
    if fid < 0
        error('loadCustomers:missing', 'Cannot open %s. Put the data in data/.', file);
    end
    header = strtrim(fgetl(fid));
    names = strsplit(header, ',');
    hasLabel = any(strcmp(names, 'label_default_12m'));

    % 8 columns in test.csv, 9 in train.csv; contract_type is text
    fmt = '%f %f %f %s %f %f %f %f';
    if hasLabel
        fmt = [fmt ' %f'];
    end
    C = textscan(fid, fmt, 'Delimiter', ',');
    fclose(fid);

    D.customer_id             = C{1};
    D.monthly_arpu            = C{2};
    D.tenure_months           = C{3};
    D.postpaid                = double(strcmpi(strtrim(C{4}), 'postpaid'));
    D.num_late_payments_12m   = C{5};
    D.days_since_last_payment = C{6};
    D.outstanding_balance     = C{7};
    D.complaints_count        = C{8};
    if hasLabel
        D.default = C{9};
    end

    % Fail loudly if anything did not parse
    numeric = {'monthly_arpu', 'tenure_months', 'num_late_payments_12m', ...
               'days_since_last_payment', 'outstanding_balance', 'complaints_count'};
    for k = 1:numel(numeric)
        if any(isnan(D.(numeric{k})))
            error('loadCustomers:nan', 'Missing or non-numeric values in %s', numeric{k});
        end
    end
    contract = strtrim(lower(C{4}));
    if ~all(strcmp(contract, 'postpaid') | strcmp(contract, 'prepaid'))
        error('loadCustomers:contract', 'Unexpected contract_type value');
    end
end
