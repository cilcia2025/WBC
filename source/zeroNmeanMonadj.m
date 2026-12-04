function [adjMean_moncRawc,adjMean_moncRawf] = zeroNmeanMonadj(moncRawc,moncRawf)
% Adjusting the negative values in the bias corrected monthly precipitation
% using WBC
% Adjusting the mean after negative values adjustment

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

end
