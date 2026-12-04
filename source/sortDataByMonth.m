function month_matrices = sortDataByMonth(xOc)

% A function to sort the same month data for QM

% Extract month values from the second column of xOc
months = unique(xOc(:, 2)); % Unique month values

% % index of each value from the beginning of the data to the end
% idx = 1:length(xOc);
% xOc = [idx' xOc];

% Initialize variables to store matrices for each month
month_matrices = cell(1, length(months));

% Loop through each unique month
for i = 1:length(months)
    % Get the current month value
    current_month = months(i);
    
    % Find rows where the month matches the current month value
    month_indices = xOc(:, 2) == current_month;
    
    % Filter data for other months from xOc (columns: index, year, day, value)
    month_data = xOc(month_indices, [1, 2, 3, 4]); % Extracting year, day, value
    
    % Store the matrices in the cell array for other months
    month_matrices{i} = [find(month_indices), month_data];
end

end
