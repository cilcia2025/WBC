function [d] = disaggMon2Day(a,b,c)

% Disaggregate the monthly bias-corrected precipitation to daily values
% (Appendix B.2, Eq. B6): daily value = raw daily value x
% (corrected monthly total / raw monthly total).
% a = daily series [year, month, day, value]
% b = monthly totals of a [year, month, total]
% c = corrected monthly totals [year, month, total]
% A month with a raw total of zero stays dry (no division by zero).

% Initialize matrix d
d = [];

% Iterate through the rows of matrix a
for row = 1:size(a, 1)
    % Find corresponding rows in b and c based on year and month
    idx_b = find(b(:, 1) == a(row, 1) & b(:, 2) == a(row, 2));
    idx_c = find(c(:, 1) == a(row, 1) & c(:, 2) == a(row, 2));

    % Check if both b and c have corresponding values for the year and month
    if ~isempty(idx_b) && ~isempty(idx_c)
        if b(idx_b, 3) > 0
            new_row = [a(row, 1:3), a(row, 4)/b(idx_b, 3)*c(idx_c, 3)];
        else
            new_row = [a(row, 1:3), 0];   % raw month is dry
        end
        d = [d; new_row];
    else
        % If no corresponding values found in either b or c, insert NaNs in d
        d = [d; [a(row, 1:3), NaN]];
    end
end
end
