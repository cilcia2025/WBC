function [Mean,SD,Min,Max,lag,crossCor,upValxcorr] = AllStatWBC_noToolbox(data)

%  statistics: means and stdevs

Mean = mean(data);
SD = std(data);
Min = min(data);
Max = max(data);

numCols = size(data, 2);
lag1 = zeros(1,numCols);  % Preallocate arrays
lag2 = zeros(1,numCols);
lag = zeros(2,numCols);    % Preallocate a 2xN matrix for lag values

% for i = 1:numCols
%     [acf, lags] = autocorr(data(:,i));  % Compute the autocorrelation
%     lag1(i) = acf(2);  % First lag value (lag 1)
%     lag2(i) = acf(3);  % Second lag value (lag 2)
%     lag(:,i) = [lag1(i) lag2(i)];  % Store lag1 and lag2 in a 2-column matrix
% end

for i = 1:numCols

    x = data(:,i);
    x = x(:);
    x = x(~isnan(x));    % optional but recommended

    % Remove mean
    x = x - mean(x);
    n = length(x);
    denom = sum(x.^2);

    % Autocorrelation at lag 1 and 2
    lag1(i) = sum(x(1:n-1) .* x(2:n)) / denom;
    lag2(i) = sum(x(1:n-2) .* x(3:n)) / denom;

    % Store lag1 and lag2 as two columns
    lag(:,i) = [lag1(i); lag2(i)];

end


Lag = lag;

subset_data = data(:, 1:end);

crossCor = corrcoef(subset_data);
upValxcorr = crossCor(triu(true(size(crossCor)), 1));

end
