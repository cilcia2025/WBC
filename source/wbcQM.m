function [wbcQM_bc,wbcQM_bf] = wbcQM(xOc,xRc,xRf,bcc_1,bcf_1)

% Option 2 for daily precipitation: WBC-QM.
% Input and output are DAILY series. After WBC, an empirical quantile
% matching is applied separately to each calendar month (Appendix B.1).
% The format of the data is nx4 matrices; for col.1 = year; col.2 = mon
% col.3 = day; col.4 = value

% Sort data by month after WBC - add indices
mon_matricesOc = sortDataByMonth(xOc);
mon_matricesRc = sortDataByMonth(xRc);
mon_matricesRf = sortDataByMonth(xRf);
mon_matriceswbcRc = sortDataByMonth(bcc_1);
mon_matriceswbcRf = sortDataByMonth(bcf_1);

% Initialize cell arrays to store results for each month
bcc = cell(1, 12);
bcf = cell(1, 12);

% Loop through each month
for i = 1:12
    % Get data for the current month
    current_month_Oc = mon_matricesOc{i};
    current_month_cRc = mon_matriceswbcRc{i};
    current_month_cRf = mon_matriceswbcRf{i};
    
    % Call QM function for the current month's data
    [bcc{i}, bcf{i}] = QM(current_month_Oc, current_month_cRc, current_month_cRf);
end

% Initialize cell arrays to store monthly data
month_cRc = cell(1, 12);
month_cRf = cell(1, 12);

% Loop through each month
for i = 1:12
    month_cRc{i} = bcc{i};  % Store bcc data for each month
    month_cRf{i} = bcf{i};  % Store bcf data for each month
end

% Concatenate data from all months
all_bcc = vertcat(month_cRc{:});
all_bcf = vertcat(month_cRf{:});

% Return the data to their initial position
wbcQM_bc = sortrows(all_bcc,1,'ascend');
wbcQM_bf = sortrows(all_bcf,1,'ascend');

end
