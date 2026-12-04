function [bcc,bcf,fOc,fRc,fRf,fbcRc,fbcRf,...
    wave_specOc,wave_specRc,wave_specRf,wave_specbcRc,...
    wave_specbcRf] = wbcRun(xOc,xRc,xRf,t,v,pr,uplim,lolim)

% Algorithm of WBC - Wavelet-based Bias Correction (continuous wavelet
% transform, bump wavelet) - for
% current and future climates
% t = time scale
% v = type of variables
% pr = bias correction approach for precipitation -- 1: WBC, 2: WBC-QM,
% 3: WBC-disaggregated (from monthly)

% Choose the time scale: 1 = daily; 2 = monthly
time = t;

% Choose the type of variable: 1 = unbounded variables, 2 =
% bounded variable, i.e. relative humidity, 3 = mixed distribution, i.e.
% precipitation

var = v;

fprintf('WBC is running...\n');

% Define the input time series
Obsc = xOc;
Rawc = xRc;
Rawf = xRf;

n = time;
if n == 1
    tc = xRc(:,1:3);
    tf = xRf(:,1:3);
    xOc = xOc(:,4)';
    xRc = xRc(:,4)';
    xRf = xRf(:,4)';
elseif n == 2
    tc = xRc(:,1:2);
    tf = xRf(:,1:2);
    xOc = xOc(:,3)';
    xRc = xRc(:,3)';
    xRf = xRf(:,3)';
end

% Perform the bias correction for current and future climate using WBC
% [bc_xRc,bc_xRf] = wbcCore(xOc,xRc,xRf,numVar);
[bc_xRc,bc_xRf,fOc,fRc,fRf,fbcRc,fbcRf,...
    wave_specOc,wave_specRc,wave_specRf,wave_specbcRc,...
    wave_specbcRf] = wbcCore(xOc,xRc,xRf);

% Bias-corrected current climate - WBC
bc_xRc = bc_xRc';

% Bias-corrected future climate - WBC
bc_xRf = bc_xRf';

bcc_0 = [tc bc_xRc];
bcf_0 = [tf bc_xRf];

if var == 1 && n == 1
    bcc = bcc_0;
    bcf = bcf_0;
elseif var == 1 && n == 2
    bcc = bcc_0;
    bcf = bcf_0;
elseif var == 2 && n == 1
    [adj_bcc,adj_bcf] = adjBndVar(bc_xRc,bc_xRf,uplim,lolim);
    bcc = [bcc_0(:,1:3) adj_bcc];
    bcf = [bcf_0(:,1:3) adj_bcf];
elseif var == 2 && n == 2
    [adj_bcc,adj_bcf] = adjBndVar(bc_xRc,bc_xRf,uplim,lolim);
    bcc = [bcc_0(:,1:2) adj_bcc];
    bcf = [bcf_0(:,1:2) adj_bcf];
elseif var == 3 && n == 1 && pr == 1
    bcc = bcc_0;
    bcf = bcf_0;
elseif var == 3 && n == 1 && pr == 2
    [wbcQM_bc,wbcQM_bf] = wbcQM(Obsc,Rawc,Rawf,bcc_0,bcf_0);
    bcc = [wbcQM_bc(:,2:5)];
    bcf = [wbcQM_bf(:,2:5)];
elseif var == 3 && n == 1 && pr == 3
    [day_wbcCurr,day_wbcFut] = wbcDisagg(Obsc,Rawc,Rawf);
    bcc = day_wbcCurr;
    bcf = day_wbcFut;
elseif var == 3 && n == 2
    [adjMean_moncRawc,adjMean_moncRawf] = zeroNmeanMonadj(bcc_0,bcf_0);
    bcc = adjMean_moncRawc;
    bcf = adjMean_moncRawf;
end

% Spectral density of the FINAL bias-corrected series (after clipping of
% bounded variables, or after WBC-QM / WBC-disaggregated for precipitation),
% computed as in wbcCore.m, so that the plots match the output files.
% For unbounded variables the final series is the WBC series itself.
if var ~= 1
    [cwtbcc,fbcRc] = cwt(bcc(:,end)','bump');
    wave_specbcRc = mean(abs(cwtbcc).^2,2);
    [cwtbcf,fbcRf] = cwt(bcf(:,end)','bump');
    wave_specbcRf = mean(abs(cwtbcf).^2,2);
end

end
