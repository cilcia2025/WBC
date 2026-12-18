function [bc_xRc,bc_xRf,fOc,fRc,fRf,fbcRc,fbcRf,...
    wave_specOc,wave_specRc,wave_specRf,wave_specbcRc,...
    wave_specbcRf] = wbcCore(xOc,xRc,xRf)

% WBC 2.0 (user option): stability-weighted WBC, see wbcCore2.m
opts = wbcSettings();
if opts.method == 2
    [bc_xRc,bc_xRf,fOc,fRc,fRf,fbcRc,fbcRf,...
        wave_specOc,wave_specRc,wave_specRf,wave_specbcRc,...
        wave_specbcRf] = wbcCore2(xOc,xRc,xRf);
    return
end

% Algorithm of WBC to raw current and future GCM based on the properties
% of current climate observation

% Observed-current-1st cwt extract the trend
[cwtcoefOc,fOc,coiOc] = cwt(xOc,'bump');
xROc = icwt(cwtcoefOc,'bump');

Amp_Oc = abs(cwtcoefOc);
Ph_Oc = angle(cwtcoefOc);
Real_Oc = real(cwtcoefOc);
Imag_Oc = imag(cwtcoefOc);
pow_Oc = Amp_Oc.^2;
wave_specOc = mean(pow_Oc,2);
specDensOc = [fOc wave_specOc];

% Observed-current-2nd cwt to be used for bias correcting the frequency
[cwtcoefROc,fROc,coiROc] = cwt(xROc,'bump');
% cwt(xROc,'bump');
xROc_notrend = icwt(cwtcoefROc,'bump');
% plot(xROc)
% plot(xROc_notrend)

Amp_ROc = abs(cwtcoefROc);
Ph_ROc = angle(cwtcoefROc);
Real_ROc = real(cwtcoefROc);
Imag_ROc = imag(cwtcoefROc);
pow_ROc = Amp_ROc.^2;
wave_specROc = mean(pow_ROc,2);

% Model-current-1st cwt extract the trend
[cwtcoefRc,fRc,coiRc] = cwt(xRc,'bump');
xRRc = icwt(cwtcoefRc,'bump');

Amp_Rc = abs(cwtcoefRc);
Ph_Rc = angle(cwtcoefRc);
Real_Rc = real(cwtcoefRc);
Imag_Rc = imag(cwtcoefRc);
pow_Rc = Amp_Rc.^2;
wave_specRc = mean(pow_Rc,2);
specDensRc = [fRc wave_specRc];

% Model-current-2nd cwt for bias correcting the frequency
[cwtcoefRRc,fRRc,coiRRc] = cwt(xRRc,'bump');
xRRc_notrend = icwt(cwtcoefRRc,'bump');

Amp_RRc = abs(cwtcoefRRc);
Ph_RRc = angle(cwtcoefRRc);
Real_RRc = real(cwtcoefRRc);
Imag_RRc = imag(cwtcoefRRc);
pow_RRc = Amp_RRc.^2;
wave_specRRc = mean(pow_RRc,2);

% Correct the frequency-current series
delta_fr = Ph_ROc - Ph_RRc;
bc_frRc = Ph_RRc + delta_fr;
checkfr = bc_frRc - Ph_ROc;

% Correct the amplitude-current series
delta_Amp = Amp_ROc - Amp_RRc;
bc_AmpRc = Amp_RRc + delta_Amp;
checkAmp = bc_AmpRc - Amp_ROc;

% Return to the time domain
icwt_xRc = icwt(bc_AmpRc.*cos(bc_frRc)+1i*bc_AmpRc.*sin(bc_frRc),'bump');
[cwtcoefcRc,fcRc,coicRc] = cwt(icwt_xRc,'bump');
Amp_cxRc = abs(cwtcoefcRc);
pow_cxRc = Amp_cxRc.^2;
wave_speccxRc = mean(pow_cxRc,2);

% Bias correct the trend-current series
res_xOc = xOc - xROc; % residual after the 1st cwt
mean_resOc = mean(res_xOc,2);
sd_resOc = std (res_xOc,0,2);
res_xRc = xRc - xRRc; % residual after the 1st cwt
mean_resRc = mean(res_xRc,2);
sd_resRc = std (res_xRc,0,2);
mean_delta = mean_resOc - mean_resRc;
sd_ratio = sd_resOc./sd_resRc;
bcmean_resRc = res_xRc + mean_delta;
mean_bcmeanresRc = mean(bcmean_resRc,2);
m_bcsd = mean(bcmean_resRc - mean_bcmeanresRc);
bcsd_resRc = (bcmean_resRc - mean_bcmeanresRc).*sd_ratio + mean_bcmeanresRc; % bias corrected residual

% Add the trend to the corrected frequency-current series
bc_xRc = bcsd_resRc + icwt_xRc;

% Model-future-1st cwt extract the trend
[cwtcoefRf,fRf,coiRf] = cwt(xRf,'bump');
xRRf = icwt(cwtcoefRf,'bump');

Amp_Rf = abs(cwtcoefRf);
Ph_Rf = angle(cwtcoefRf);
Real_Rf = real(cwtcoefRf);
Imag_Rf = imag(cwtcoefRf);
pow_Rf = Amp_Rf.^2;
wave_specRf = mean(pow_Rf,2);
specDensRf = [fRf wave_specRf];

% Model-future-2nd cwt for bias correcting the frequency
[cwtcoefRRf,fRRf,coiRRf] = cwt(xRRf,'bump');
xRf_notrend = icwt(cwtcoefRf,'bump');

Amp_RRf = abs(cwtcoefRRf);
Ph_RRf = angle(cwtcoefRRf);
Real_RRf = real(cwtcoefRRf);
Imag_RRf = imag(cwtcoefRRf);
pow_RRf = Amp_Rf.^2;
wave_specRRf = mean(pow_Rf,2);

% Correct the frequency-future series
[mfut,nfut] = size(Ph_Rf);
bc_frRf = Ph_RRf + delta_fr(1:mfut,1:nfut);

% Correct the amplitude-future series
bc_AmpRf = Amp_RRf + delta_Amp(1:mfut,1:nfut);

% Return to the time domain
icwt_xRf = icwt(bc_AmpRf.*cos(bc_frRf)+1i*bc_AmpRf.*sin(bc_frRf),'bump');
[cwtcoefcRf,fcRf,coicRf] = cwt(icwt_xRf,'bump');
Amp_cxRf = abs(cwtcoefcRf);
pow_cxRf = Amp_cxRf.^2;
wave_speccxRf = mean(pow_cxRf,2);

% Bias correct the trend-future series
res_xRf = xRf - xRRf; % residual after the 1st cwt
mean_resRf = mean(res_xRf,2);
sd_resRf = std (res_xRf,0,2);
bcmean_resRf = res_xRf + mean_delta;
mean_bcmeanresRf = mean(bcmean_resRf,2);
bcsd_resRf = (bcmean_resRf - mean_bcmeanresRf).*sd_ratio + mean_bcmeanresRf;

% Optional delta function (Kusumastuti et al., 2021), off by default.
% Switch it on in wbcSettings.m (useDelta = true). The delta function
% needs the Statistics and Machine Learning Toolbox (robustfit).
opts = wbcSettings();
if opts.useDelta
    Lrawc = length(xRc);
    xRawc = 1:1+Lrawc-1;
    endRawc = xRawc(end);
    Lrawf = length(xRf);
    startRawf = endRawc;
    xRawf = startRawf:startRawf+Lrawf;
    endResRc = res_xRc(end);

    % adjusted corrected future
    % delta last value of bias corrected residual rawc and rawc
    delta1 = abs(bcsd_resRc(end) - res_xRc(end));

    % delta time
    % xRf(1);
    % xRc(end)-1;
    % length(xRf)/2;
    delta3 = xRf(1)-xRc(end)-1+length(xRf)/2;

    % average of the last 10% data points of aprroximation wavelets
    % this 10% of recent data 
    length10 = round(0.1*length (bcsd_resRc))+1;
    % const1 = trendplotLinearRawf_extract (bcsd_resRc(end-length10:end));
    Lbcsd_resRc = length(bcsd_resRc);
    Lbcsd_resRc = 1:Lbcsd_resRc;
    const1R = robustfit(Lbcsd_resRc(end-length10:end),bcsd_resRc(end-length10:end));
    const1W = const1R(2,1);
    % const2 = trendplotLinearRawf_extract (res_xRc((end-length10):end));
    Lres_xRc = length(res_xRc);
    Lres_xRc = 1:Lres_xRc;
    const2R = robustfit(Lres_xRc(end-length10:end),res_xRc(end-length10:end));
    const2W = const2R(2,1);
    % delta2 = (const1-const2);
    delta2W = (const1W-const2W); % W for weighted least squares, fitted using robustfit 

    deltaA = delta1 + delta2W*delta3;
    mres_Rf = res_xRf - mean(res_xRc) + mean(res_xOc);
    adjbc_resRc = (mres_Rf-mean(mres_Rf)).*sd_ratio+mean(mres_Rf)+deltaA;

    % Add the trend to the corrected frequency-future series
    bc_xRf = adjbc_resRc + icwt_xRf; % with adjusted slope (delta)
else
    % Add the trend to the corrected frequency-future series
    bc_xRf = bcsd_resRf + icwt_xRf; % without adjusted slope (default)
end

% Generate spectral density of the bias corrected climate
% Current climate
[cwtcoefbcRc,fbcRc,coibcRc] = cwt(bc_xRc,'bump');

Amp_bcRc = abs(cwtcoefbcRc);
pow_bcRc = Amp_bcRc.^2;
wave_specbcRc = mean(pow_bcRc,2);

% Future climate
[cwtcoefbcRf,fbcRf,coibcRf] = cwt(bc_xRf,'bump');

Amp_bcRf = abs(cwtcoefbcRf);
pow_bcRf = Amp_bcRf.^2;
wave_specbcRf = mean(pow_bcRf,2);


% fig1 = figure(1);
% plot(fOc,(wave_specOc),'-k','LineWidth',1.5); hold on
% plot(fRc,(wave_specRc),'--','color',[0.8500 0.3250 0.0980],'LineWidth',0.5); hold on
% plot(fRf,(wave_specRf),'--b','LineWidth',0.5); hold off
% xlabel ('Frequency')
% ylabel ('Spectral Density')
% legend('Obsc','Rawc','Rawf','NumColumns',1,'location','best')
% legend box off
% 
% exportgraphics (fig1,'Spectral Density.jpg','Resolution',300);

end
