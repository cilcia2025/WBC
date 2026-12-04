function [T] = stats_noToolBoxRain(xOc, xRc, xRf, bcc, bcf)

% Define data matrices and variable names
data = {xOc, xRc, xRf, bcc, bcf};
varNames = {'xOc', 'xRc', 'xRf', 'bcc', 'bcf'};

% Initialize arrays to store statistics
zerosPercent = zeros(1, numel(data));
means = zeros(1, numel(data));
stdDevs = zeros(1, numel(data));
mins = zeros(1, numel(data));
maxs = zeros(1, numel(data));
autocorrLags = zeros(2, numel(data));

% for i = 1:numel(data)
%     % Calculate % <= 0
%     zerosPercent(i) = sum(data{i} <= 0) / numel(data{i}) * 100;
% 
%     % Calculate mean, std deviation, min, and max
%     means(i) = mean(data{i});
%     stdDevs(i) = std(data{i});
%     mins(i) = min(data{i});
%     maxs(i) = max(data{i});
% 
%     % Calculate autocorrelation for lags 1 and 2
%     [autocorrVals, ~] = autocorr(data{i}, 'NumLags', 2);
%     autocorrLags(:, i) = autocorrVals(2:3);
% end

for i = 1:numel(data)

    x = data{i}(:);
    x = x(~isnan(x));   % optional but usually wise

    % % <= 0
    zerosPercent(i) = sum(x <= 0) / numel(x) * 100;

    % Basic statistics
    means(i)   = mean(x);
    stdDevs(i) = std(x);
    mins(i)    = min(x);
    maxs(i)    = max(x);

    % --- Autocorrelation for lags 1 and 2 ---
    x = x - mean(x);
    n = length(x);
    denom = sum(x.^2);

    r1 = sum(x(1:n-1) .* x(2:n)) / denom;  % lag 1
    r2 = sum(x(1:n-2) .* x(3:n)) / denom;  % lag 2

    autocorrLags(:, i) = [r1; r2];

end


% Create a matrix containing all statistics
S = [zerosPercent; means; stdDevs; mins; maxs; autocorrLags];

% Create a table for the statistics
T = array2table(S, 'VariableNames', varNames, 'RowNames', {'% <= 0', 'Mean', 'Stdev', 'Min', 'Max', 'Lag-1', 'Lag-2'});

% Round numeric values in the table
numericVars = vartype('numeric');
T{:, numericVars} = round(T{:, numericVars}, 4, 'significant');

% Rename and display the table
T.Properties.DimensionNames{1} = 'Statistics';

end
