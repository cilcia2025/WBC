function [bcc, bcf] = adjBndVar(bcc_0, bcf_0, uplim, lolim)

% Bounded variables (e.g. relative humidity): clip the bias-corrected
% current and future values to the lower and upper limits.

bcc = max(lolim, min(bcc_0, uplim));
bcf = max(lolim, min(bcf_0, uplim));

end
