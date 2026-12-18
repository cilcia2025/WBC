function [day_wbcCurr,day_wbcFut] = wbcDisagg(xOc,xRc,xRf)

% Option 3 for daily precipitation: WBC-disaggregated.
% Input and output are DAILY series. Internally, the daily values are
% summed to monthly totals, WBC corrects the monthly totals, and the
% corrected totals are disaggregated back to daily values with the raw
% daily pattern (Appendix B.2). The user does not need to do any of this.

% QM for daily precipitation - using the monthly separation
[QM_bc,QM_bf] = wbcQM(xOc,xRc,xRf,xRc,xRf);

% Aggregating QM-daily to monthly
monQMbc = sum_day2month(QM_bc(:,2:5));
monQMbf = sum_day2month(QM_bf(:,2:5));

% Aggregating daily precipitation to monthly - Observed and Raw models
monObsc = sum_day2month(xOc);
monRawc = sum_day2month(xRc);
monRawf = sum_day2month(xRf);

% WBC for daily precipitation to generate the daily spectral density
[bc_xRc,bc_xRf] = wbcCore(xOc(:,4)',xRc(:,4)',xRf(:,4)');

% WBC for monthly precipitation
opts = wbcSettings();
if opts.method == 2
    % WBC 2.0: correct the square root of the monthly totals, then square
    % back (keeps the corrected monthly totals non-negative)
    [sq_moncRc,sq_moncRf] = wbcCoreMon(sqrt(max(monObsc(:,3),0))',sqrt(max(monRawc(:,3),0))',sqrt(max(monRawf(:,3),0))');
    moncRc = max(sq_moncRc,0).^2;
    moncRf = max(sq_moncRf,0).^2;
else
    [moncRc,moncRf] = wbcCoreMon(monObsc(:,3)',monRawc(:,3)',monRawf(:,3)');
end
yearRc = unique(xRc(:, 1));
monthRc = unique(xRc(:, 2)); % Unique month values
yrRc = repelem(yearRc,12);
monRc = repmat(monthRc,numel(yearRc),1);
moncRawc = [yrRc monRc moncRc'];
yearRf = unique(xRf(:, 1));
monthRf = unique(xRf(:, 2)); % Unique month values
yrRf = repelem(yearRf,12);
monRf = repmat(monthRf,numel(yearRf),1);
moncRawf = [yrRf monRf moncRf'];

% Refine data to be used
dayQMbc = QM_bc(:,2:5);
dayQMbf = QM_bf(:,2:5);

% The negative values in monthly-wbc to be zeros
or_moncRawc = moncRawc;
neg_indcurr = moncRawc(:, 3) < 0;
moncRawc(neg_indcurr, 3) = 0;

or_moncRawf = moncRawf;
neg_indfut = moncRawf(:, 3) < 0;
moncRawf(neg_indfut, 3) = 0;

% adjusting the mean of monthly wbc without negatives
ratio_curr = mean(or_moncRawc(:,3))/mean(moncRawc(:,3));
adjMean_moncRawc = moncRawc(:,3)*ratio_curr;
adjMean_moncRawc = [or_moncRawc(:,1:2) adjMean_moncRawc];

ratio_fut = mean(or_moncRawf(:,3))/mean(moncRawf(:,3));
adjMean_moncRawf = moncRawf(:,3)*ratio_fut;
adjMean_moncRawf = [or_moncRawf(:,1:2) adjMean_moncRawf];

% Disaggregated to daily from monthly - current climate
[day_wbcCurr] = disaggMon2Day(dayQMbc,monQMbc,adjMean_moncRawc);

% Disaggregated to daily from monthly - current climate
[day_wbcFut] = disaggMon2Day(dayQMbf,monQMbf,adjMean_moncRawf);

end
