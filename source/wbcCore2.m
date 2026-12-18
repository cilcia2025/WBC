function [bc_xRc,bc_xRf,fOc,fRc,fRf,fbcRc,fbcRf,...
    wave_specOc,wave_specRc,wave_specRf,wave_specbcRc,...
    wave_specbcRf] = wbcCore2(xOc,xRc,xRf)

% WBC 2.0: stability-weighted wavelet bias correction (user option).
% Same inputs and outputs as wbcCore.m (WBC 1.0). xOc, xRc, xRf are row
% vectors; the future series must not be longer than the current series.
%
% Notation: W(s,t) = bump CWT coefficient at frequency row s and time t,
% A = |W|, phi = arg(W). O = observation, R = raw model. As in WBC 1.0,
% x_R = icwt(cwt(x)) is the wavelet part, res = x - x_R is the residual
% (trend), and the coefficients of the second pass W = cwt(x_R) are used.
%
% Correction factors derived from the observation-model differences in the
% current (calibration) period:
%   1. Amplitude map per frequency row s: A_R -> A_O, quantile by quantile
%      (99 quantiles). It depends on the amplitude value, not on time.
%   2. Phase difference dphi(s,t) = phi_O - phi_R (wrapped to -pi..pi) and
%      its weight R(s) = |sum_t W_O conj(W_R)| / sum_t |W_O||W_R|
%      (0 = random phase difference, 1 = steady in time).
%   3. Residual: mean shift and standard deviation ratio, as in WBC 1.0.
%
% Applied in the same way to the current and to the future series:
%   A' = map_s(A_R),  phi' = phi_R + R(s) dphi(s,t)
%   corrected series = icwt(A' exp(i phi')) + corrected residual
% For the future series dphi(s,t) is taken at the same time index of the
% current period, as in WBC 1.0. WBC 2.0 has no delta function.

% Observed-current-1st cwt extract the trend
[cwtcoefOc,fOc] = cwt(xOc,'bump');
xROc = icwt(cwtcoefOc,'bump');
wave_specOc = mean(abs(cwtcoefOc).^2,2);

% Observed-current-2nd cwt
cwtcoefROc = cwt(xROc,'bump');
Amp_ROc = abs(cwtcoefROc);
Ph_ROc = angle(cwtcoefROc);

% Model-current-1st cwt extract the trend
[cwtcoefRc,fRc] = cwt(xRc,'bump');
xRRc = icwt(cwtcoefRc,'bump');
wave_specRc = mean(abs(cwtcoefRc).^2,2);

% Model-current-2nd cwt
cwtcoefRRc = cwt(xRRc,'bump');
Amp_RRc = abs(cwtcoefRRc);
Ph_RRc = angle(cwtcoefRRc);

% Model-future-1st cwt extract the trend
[cwtcoefRf,fRf] = cwt(xRf,'bump');
xRRf = icwt(cwtcoefRf,'bump');
wave_specRf = mean(abs(cwtcoefRf).^2,2);

% Model-future-2nd cwt
cwtcoefRRf = cwt(xRRf,'bump');
Amp_RRf = abs(cwtcoefRRf);
Ph_RRf = angle(cwtcoefRRf);

% Phase difference of the current period and its weight per frequency row
delta_fr = angle(exp(1i*(Ph_ROc - Ph_RRc)));                                 % wrapped to -pi..pi
Ralign = abs(sum(cwtcoefROc.*conj(cwtcoefRRc),2))./sum(Amp_ROc.*Amp_RRc,2);  % 0 = random, 1 = steady

% Correct the current series: amplitude map and weighted phase difference
bc_AmpRc = qmaprows(Amp_RRc,Amp_ROc,Amp_RRc);
bc_frRc = Ph_RRc + Ralign.*delta_fr;

% Correct the future series: the same amplitude map and weights
[mfut,nfut] = size(Ph_RRf);
bc_AmpRf = qmaprows(Amp_RRc,Amp_ROc,Amp_RRf);
bc_frRf = Ph_RRf + Ralign(1:mfut).*delta_fr(1:mfut,1:nfut);

% Return to the time domain
icwt_xRc = icwt(bc_AmpRc.*cos(bc_frRc)+1i*bc_AmpRc.*sin(bc_frRc),'bump');
icwt_xRf = icwt(bc_AmpRf.*cos(bc_frRf)+1i*bc_AmpRf.*sin(bc_frRf),'bump');

% Bias correct the trend-current series (residual after the 1st cwt)
res_xOc = xOc - xROc;
mean_resOc = mean(res_xOc,2);
sd_resOc = std(res_xOc,0,2);
res_xRc = xRc - xRRc;
mean_resRc = mean(res_xRc,2);
sd_resRc = std(res_xRc,0,2);
mean_delta = mean_resOc - mean_resRc;
sd_ratio = sd_resOc./sd_resRc;
bcmean_resRc = res_xRc + mean_delta;
mean_bcmeanresRc = mean(bcmean_resRc,2);
bcsd_resRc = (bcmean_resRc - mean_bcmeanresRc).*sd_ratio + mean_bcmeanresRc;

% Add the trend to the corrected current series
bc_xRc = bcsd_resRc + icwt_xRc;

% Bias correct the trend-future series
res_xRf = xRf - xRRf;
mres_Rf = res_xRf - mean(res_xRc) + mean(res_xOc);
adjbc_resRf = (mres_Rf-mean(mres_Rf)).*sd_ratio+mean(mres_Rf);

% Add the trend to the corrected future series
bc_xRf = adjbc_resRf + icwt_xRf;

% Spectral density of the bias-corrected series
[cwtcoefbcRc,fbcRc] = cwt(bc_xRc,'bump');
wave_specbcRc = mean(abs(cwtcoefbcRc).^2,2);

[cwtcoefbcRf,fbcRf] = cwt(bc_xRf,'bump');
wave_specbcRf = mean(abs(cwtcoefbcRf).^2,2);

end

function Am = qmaprows(AG,AO,AF)
% Quantile map per frequency row: AG model amplitude and AO observed
% amplitude of the current period, AF the amplitude to map.
nq = 99;   pq = (1:nq)/100;
Am = AF;
for s = 1:size(AF,1)
    g = sort(AG(s,:));   o = sort(AO(s,:));
    qg = g(max(1,min(numel(g),round(pq*numel(g)))));
    qo = o(max(1,min(numel(o),round(pq*numel(o)))));
    xc = qg(:).' + 1e-9*(1:nq);                                   % strictly increasing
    a  = AF(s,:);
    an = interp1(xc,qo(:).',a,'linear','extrap');
    lo = a < xc(1);   hi = a > xc(end);
    an(lo) = a(lo)*qo(1)/max(xc(1),eps);                          % below the 1st quantile: scale
    an(hi) = a(hi)*qo(end)/max(xc(end),eps);                      % above the 99th quantile: scale
    Am(s,:) = max(an,0);
end
end
