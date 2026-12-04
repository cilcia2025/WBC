function [bcc,bcf] = QM(xOc,bcc_0,bcf_0)
% Adjust zeroes after WBC of daily or monthly precipitation - using QM
% (empirical, rank-based; applied to one calendar month at a time).
% Columns of the inputs: [index, year, month, day, value].
% Current and future climate adjustment (Appendix B.1).

% Shift (only when the corrected current series has negative values) and
% rank differences of the current climate (Eq. B1). Computed here so that
% they are also defined when only the future series has negative values.
shift = max(0, -min(bcc_0(:,5)));
bcc_s = bcc_0;
bcc_s(:,5) = bcc_s(:,5) + shift;
bcc1_ord1 = sortrows(bcc_s,5,'descend');
oc_ord1 = sortrows(xOc,5,'descend');
delta_p = oc_ord1(:,5) - bcc1_ord1(:,5);

if min(bcc_0(:,5)) < 0
    % adjust the values of the bias-corrected current climate (Eq. B2)
    bcc2_ord = bcc1_ord1(:,5) + delta_p;
    bcc2_ord1 = [bcc1_ord1(:,1:4) bcc2_ord];
    bcc = sortrows(bcc2_ord1,1,'ascend');
else
    bcc = bcc_0;
end

if min(bcf_0(:,5)) < 0
    bcf_0(:,5) = bcf_0(:,5) + shift;
    bcf1_ord1 = sortrows(bcf_0,5,'descend');   % sorted by value (column 5)
    % adjust the values of the bias-corrected future climate (Eq. B3)
    bcf2_ord = bcf1_ord1(:,5) + delta_p;
    bcf2_ord1 = [bcf1_ord1(:,1:4) bcf2_ord];
    bcf2 = sortrows(bcf2_ord1,1);
    bcf2_5 = bcf2(:,5);
    bcf2_5(bcf2_5<0) = 0;
    bcf = [bcf2(:,1:4) bcf2_5];
else
    bcf = bcf_0;
end

end
