% Algorithm: WBC - Wavelet Bias Correction
% Created date: 11/07/2023

close all
clear all
clc

% Display text about WBC algorithm
disp ('=======================================================================')
disp ('WBC Package v1.1 - A bias correction approach in time-frequency domain')
disp (' ')
disp ('Reference: https://doi.org/10.1029/2022GL100550')
disp (' ')
disp ('Written in October 2024 by Cilcia Kusumastuti')
disp ('=======================================================================')
disp (' ')
disp (' ')

% Define the number of variable
numVar = input ('Number of variable(s) = ');
disp(' ');

% Define the time scale, 1 = daily; 2 = monthly
t = input('Define time scale (1 = daily; 2 = monthly) = ');
disp(' ');

% Method: WBC 1.0 by default; pressing Enter (no answer) means WBC 1.0
method = input('Choose the method (1 = WBC 1.0; 2 = WBC 2.0; Enter = WBC 1.0) = ');
if isempty(method) || method ~= 2
    method = 1;
end
disp(' ');
setappdata(0, 'WBC_method', method);

% Optional delta function (WBC 1.0 only), off by default: pressing Enter
% (no answer) means NO
useDelta = 1;
if method == 1
    useDelta = input('Use the delta function? (1 = NO; 2 = YES; Enter = NO) = ');
    if isempty(useDelta)
        useDelta = 1;
    end
    disp(' ');
end
setappdata(0, 'WBC_useDelta', useDelta == 2);

% Create cell arrays to store outputs
outputcRc = cell(1, numVar);
outputcRf = cell(1, numVar);

% Read file name and define the title of the output files
[xOcAll, xRcAll, xRfAll] = readInputFiles;
xRcAllmod = [xOcAll(:,1:3) xRcAll(:,4:end)];
xRfAllmod = [xOcAll(:,1:3) xRfAll(:,4:end)];

% Initialize storage for variable-specific parameters
varParams = struct();

% First loop: Define all variables
for i = 1:numVar
    % Extract current variables
    xOc = [xOcAll(:,[1:3,i+3])];
    xRc = [xRcAllmod(:,[1:3,i+3])];
    xRf = [xRfAllmod(:,[1:3,i+3])];
    
    % Define the type of variable
    var = input(['Define type of variable for variable ', num2str(i), ' (1 = unbounded; 2 = bounded;' ...
    ' 3 = mixed distribution): ']);
    disp(' ');

    % Define the BC procedure if t = 1 & var = 3
    if t == 1 && var == 3
        pr = input('Define bias correction procedure (1 = WBC; 2 = WBC-QM; 3 = WBC-disaggregated) = ');
        disp(' ')
    else
        pr = 0;
    end

    % Define the lower and upper limit if var = 2 
    if var == 2
        precc = input('Is it precipitation? (1 = NO; 2 = YES) = ');
        disp(' ');
        lolim = input('Define lower limit = ');
        disp(' ');
        uplim = input('Define upper limit = ');
        disp(' ')
    else
        precc = 0;
        lolim = -10000000;
        uplim = 10000000;
    end

    % Store parameters for this variable
    varParams(i).xOc = xOc;
    varParams(i).xRc = xRc;
    varParams(i).xRf = xRf;
    varParams(i).var = var;
    varParams(i).pr = pr;
    varParams(i).precc = precc;
    varParams(i).lolim = lolim;
    varParams(i).uplim = uplim;
end

% Define output file names
output_file_cRc = input('Bias-corrected file name of current climate: ', 's');
output_file_cRf = input('Bias-corrected file name of future climate: ', 's');

% Second loop: Run WBC using previously defined variables
for i = 1:numVar
    xOc = varParams(i).xOc;
    xRc = varParams(i).xRc;
    xRf = varParams(i).xRf;
    var = varParams(i).var;
    pr = varParams(i).pr;
    precc = varParams(i).precc;
    lolim = varParams(i).lolim;
    uplim = varParams(i).uplim;

    disp(['Processing time series: ', num2str(i)]); % Debugging output

    % WBC processing
    [bc_xRc, bc_xRf, fOc, fRc, fRf, fbcRc, fbcRf, ...
     wave_specOc, wave_specRc, wave_specRf, wave_specbcRc, ...
     wave_specbcRf] = wbcRun(xOc, xRc, xRf, t, var, pr, uplim, lolim);

    if t == 1
        % Call the function for daily statistics
        [T, Tmon, Tseas, Tyr, day_data, mon_data, seas_data, yr_data] = StatSummDay(xOc, xRc, bc_xRc, xRf, bc_xRf, var, precc);
                
    elseif t == 2 && var == 1
        % Call the function for monthly statistics
        [Tmon, Tseas, Tyr, mon_data, seas_data, yr_data] = StatSummMon3(xOc, xRc, bc_xRc, xRf, bc_xRf);
    
    elseif t == 2 && var == 2 && precc == 1
        % Call the function for monthly statistics 
        [Tmon, Tseas, Tyr, mon_data, seas_data, yr_data] = StatSummMon3(xOc, xRc, bc_xRc, xRf, bc_xRf);

    elseif t == 2 && var == 2 && precc == 2
        % Call the function for monthly statistics
        [Tmon, Tseas, Tyr, mon_data, seas_data, yr_data] = StatSummMon5(xOc, xRc, bc_xRc, xRf, bc_xRf);
    
        elseif t == 2 && var == 3
            % Call the function for monthly statistics
            [Tmon, Tseas, Tyr, mon_data, seas_data, yr_data] = StatSummMon5(xOc, xRc, bc_xRc, xRf, bc_xRf);
    end
    
    % Store the output Tables from the first iteration and column 4 from all iterations
        file_name = 'WBC_StatsSum.txt';    
        if t == 1
         % Define the output file name
            if i == 1
                saveAllTablesDay(T, Tmon, Tseas, Tyr, i, file_name);
            elseif i > 1
                saveAllTablesDay(T, Tmon, Tseas, Tyr, i, file_name);
            end     
        elseif t == 2
            if i == 1
                saveAllTablesMon(Tmon, Tseas, Tyr, i, file_name);
            elseif i > 1
                saveAllTablesMon(Tmon, Tseas, Tyr, i, file_name);
            end  
        end

     % Store the first 3 columns from the first iteration and column 4 from all iterations
        if i == 1
            outputcRc_all = [xRcAll(:,1:3), bc_xRc(:,4)];
            outputcRf_all = [xRfAll(:,1:3), bc_xRf(:,4)];
            
            outputwaveOc_all = wave_specOc;
            outputwaveRc_all = wave_specRc;
            outputwavecRc_all = wave_specbcRc;
            
            % Add the statistics summaries
            outputT_all = T;
            outputTmon_all = Tmon;
            outputTseas_all = Tseas;
            outputTyr_all = Tyr;
        else
            outputcRc_all = [outputcRc_all, bc_xRc(:,4)];
            outputcRf_all = [outputcRf_all, bc_xRf(:,4)];
            
            outputwaveOc_all = [outputwaveOc_all, wave_specOc];
            outputwaveRc_all = [outputwaveRc_all, wave_specRc];
            outputwavecRc_all = [outputwavecRc_all, wave_specbcRc];
            
        end
        [figCurr,figFut] = plotSpecDens(fOc,fRc,fRf,fbcRc,fbcRf,...
        wave_specOc,wave_specRc,wave_specRf,wave_specbcRc,...
        wave_specbcRf,i);
      
        % Store the aggreagated time series from all iterations
        if i == 1 && t == 1
            day_Oc = day_data(:,1);
            day_Rc = day_data(:,2);
            day_Rf = day_data(:,3);
            day_cRc = day_data(:,4);
            day_cRf = day_data(:,5);
            mon_Oc = mon_data(:,1);
            mon_Rc = mon_data(:,2);
            mon_Rf = mon_data(:,3);
            mon_cRc = mon_data(:,4);
            mon_cRf = mon_data(:,5);
            seas_Oc = seas_data(:,1);
            seas_Rc = seas_data(:,2);
            seas_Rf = seas_data(:,3);
            seas_cRc = seas_data(:,4);
            seas_cRf = seas_data(:,5);
            yr_Oc = yr_data(:,1);
            yr_Rc = yr_data(:,2);
            yr_Rf = yr_data(:,3);
            yr_cRc = yr_data(:,4);
            yr_cRf = yr_data(:,5); 
            [MeandayOc,SDdayOc,MindayOc,MaxdayOc,LagdayOc] = StatNOxcorWBC_noToolBox(day_Oc);
            [MeandayRc,SDdayRc,MindayRc,MaxdayRc,LagdayRc] = StatNOxcorWBC_noToolBox(day_Rc);
            [MeandayRf,SDdayRf,MindayRf,MaxdayRf,LagdayRf] = StatNOxcorWBC_noToolBox(day_Rf);
            [MeandaycRc,SDdaycRc,MindaycRc,MaxdaycRc,LagdaycRc] = StatNOxcorWBC_noToolBox(day_cRc);
            [MeandaycRf,SDdaycRf,MindaycRf,MaxdaycRf,LagdaycRf] = StatNOxcorWBC_noToolBox(day_cRf);
            [MeanmonOc,SDmonOc,MinmonOc,MaxmonOc,LagmonOc] = StatNOxcorWBC_noToolBox(mon_Oc);
            [MeanmonRc,SDmonRc,MinmonRc,MaxmonRc,LagmonRc] = StatNOxcorWBC_noToolBox(mon_Rc);
            [MeanmonRf,SDmonRf,MinmonRf,MaxmonRf,LagmonRf] = StatNOxcorWBC_noToolBox(mon_Rf);
            [MeanmoncRc,SDmoncRc,MinmoncRc,MaxmoncRc,LagmoncRc] = StatNOxcorWBC_noToolBox(mon_cRc);
            [MeanmoncRf,SDmoncRf,MinmoncRf,MaxmoncRf,LagmoncRf] = StatNOxcorWBC_noToolBox(mon_cRf);
            [MeanseasOc,SDseasOc,MinseasOc,MaxseasOc,LagseasOc] = StatNOxcorWBC_noToolBox(seas_Oc);
            [MeanseasRc,SDseasRc,MinseasRc,MaxseasRc,LagseasRc] = StatNOxcorWBC_noToolBox(seas_Rc);
            [MeanseasRf,SDseasRf,MinseasRf,MaxseasRf,LagseasRf] = StatNOxcorWBC_noToolBox(seas_Rf);
            [MeanseascRc,SDseascRc,MinseascRc,MaxseascRc,LagseascRc] = StatNOxcorWBC_noToolBox(seas_cRc);
            [MeanseascRf,SDseascRf,MinseascRf,MaxseascRf,LagseascRf] = StatNOxcorWBC_noToolBox(seas_cRf);
            [MeanyrOc,SDyrOc,MinyrOc,MaxyrOc,LagyrOc] = StatNOxcorWBC_noToolBox(yr_Oc);
            [MeanyrRc,SDyrRc,MinyrRc,MaxyrRc,LagyrRc] = StatNOxcorWBC_noToolBox(yr_Rc);
            [MeanyrRf,SDyrRf,MinyrRf,MaxyrRf,LagyrRf] = StatNOxcorWBC_noToolBox(yr_Rf);
            [MeanyrcRc,SDyrcRc,MinyrcRc,MaxyrcRc,LagyrcRc] = StatNOxcorWBC_noToolBox(yr_cRc);
            [MeanyrcRf,SDyrcRf,MinyrcRf,MaxyrcRf,LagyrcRf] = StatNOxcorWBC_noToolBox(yr_cRf);
           
        elseif i > 1 && t == 1
            day_Oc = [day_Oc, day_data(:,1)];
            day_Rc = [day_Rc, day_data(:,2)];
            day_Rf = [day_Rf, day_data(:,3)];
            day_cRc = [day_cRc, day_data(:,4)];
            day_cRf = [day_cRf, day_data(:,5)];
            mon_Oc = [mon_Oc, mon_data(:,1)];
            mon_Rc = [mon_Rc, mon_data(:,2)];
            mon_Rf = [mon_Rf, mon_data(:,3)];
            mon_cRc = [mon_cRc, mon_data(:,4)];
            mon_cRf = [mon_cRf, mon_data(:,5)];
            seas_Oc = [seas_Oc, seas_data(:,1)];
            seas_Rc = [seas_Rc, seas_data(:,2)];
            seas_Rf = [seas_Rf, seas_data(:,3)];
            seas_cRc = [seas_cRc, seas_data(:,4)];
            seas_cRf = [seas_cRf, seas_data(:,5)];
            yr_Oc = [yr_Oc, yr_data(:,1)];
            yr_Rc = [yr_Rc, yr_data(:,2)];
            yr_Rf = [yr_Rf, yr_data(:,3)];
            yr_cRc = [yr_cRc, yr_data(:,4)];
            yr_cRf = [yr_cRf, yr_data(:,5)];
            [MeandayOc,SDdayOc,MindayOc,MaxdayOc,LagdayOc,crossdayCorOc,upValxcorrdayOc] = AllStatWBC_noToolbox(day_Oc);
            [MeandayRc,SDdayRc,MindayRc,MaxdayRc,LagdayRc,crossdayCorRc,upValxcorrdayRc] = AllStatWBC_noToolbox(day_Rc);
            [MeandayRf,SDdayRf,MindayRf,MaxdayRf,LagdayRf,crossdayCorRf,upValxcorrdayRf] = AllStatWBC_noToolbox(day_Rf);
            [MeandaycRc,SDdaycRc,MindaycRc,MaxdaycRc,LagdaycRc,crossdayCorcRc,upValxcorrdaycRc] = AllStatWBC_noToolbox(day_cRc);
            [MeandaycRf,SDdaycRf,MindaycRf,MaxdaycRf,LagdaycRf,crossdayCorcRf,upValxcorrdaycRf] = AllStatWBC_noToolbox(day_cRf);
            [MeanmonOc,SDmonOc,MinmonOc,MaxmonOc,LagmonOc,crossmonCorOc,upValxcorrmonOc] = AllStatWBC_noToolbox(mon_Oc);
            [MeanmonRc,SDmonRc,MinmonRc,MaxmonRc,LagmonRc,crossmonCorRc,upValxcorrmonRc] = AllStatWBC_noToolbox(mon_Rc);
            [MeanmonRf,SDmonRf,MinmonRf,MaxmonRf,LagmonRf,crossmonCorRf,upValxcorrmonRf] = AllStatWBC_noToolbox(mon_Rf);
            [MeanmoncRc,SDmoncRc,MinmoncRc,MaxmoncRc,LagmoncRc,crossmonCorcRc,upValxcorrmoncRc] = AllStatWBC_noToolbox(mon_cRc);
            [MeanmoncRf,SDmoncRf,MinmoncRf,MaxmoncRf,LagmoncRf,crossmonCorcRf,upValxcorrmoncRf] = AllStatWBC_noToolbox(mon_cRf);
            [MeanseasOc,SDseasOc,MinseasOc,MaxseasOc,LagseasOc,crossseasCorOc,upValxcorrseasOc] = AllStatWBC_noToolbox(seas_Oc);
            [MeanseasRc,SDseasRc,MinseasRc,MaxseasRc,LagseasRc,crossseasCorRc,upValxcorrseasRc] = AllStatWBC_noToolbox(seas_Rc);
            [MeanseasRf,SDseasRf,MinseasRf,MaxseasRf,LagseasRf,crossseasCorRf,upValxcorrseasRf] = AllStatWBC_noToolbox(seas_Rf);
            [MeanseascRc,SDseascRc,MinseascRc,MaxseascRc,LagseascRc,crossseasCorcRc,upValxcorrseascRc] = AllStatWBC_noToolbox(seas_cRc);
            [MeanseascRf,SDseascRf,MinseascRf,MaxseascRf,LagseascRf,crossseasCorcRf,upValxcorrseascRf] = AllStatWBC_noToolbox(seas_cRf);
            [MeanyrOc,SDyrOc,MinyrOc,MaxyrOc,LagyrOc,crossyrCorOc,upValxcorryrOc] = AllStatWBC_noToolbox(yr_Oc);
            [MeanyrRc,SDyrRc,MinyrRc,MaxyrRc,LagyrRc,crossyrCorRc,upValxcorryrRc] = AllStatWBC_noToolbox(yr_Rc);
            [MeanyrRf,SDyrRf,MinyrRf,MaxyrRf,LagyrRf,crossyrCorRf,upValxcorryrRf] = AllStatWBC_noToolbox(yr_Rf);
            [MeanyrcRc,SDyrcRc,MinyrcRc,MaxyrcRc,LagyrcRc,crossyrCorcRc,upValxcorryrcRc] = AllStatWBC_noToolbox(yr_cRc);
            [MeanyrcRf,SDyrcRf,MinyrcRf,MaxyrcRf,LagyrcRf,crossyrCorcRf,upValxcorryrcRf] = AllStatWBC_noToolbox(yr_cRf);
        elseif i == 1 && t == 2
            mon_Oc = mon_data(:,1);
            mon_Rc = mon_data(:,2);
            mon_Rf = mon_data(:,3);
            mon_cRc = mon_data(:,4);
            mon_cRf = mon_data(:,5);
            seas_Oc = seas_data(:,1);
            seas_Rc = seas_data(:,2);
            seas_Rf = seas_data(:,3);
            seas_cRc = seas_data(:,4);
            seas_cRf = seas_data(:,5);
            yr_Oc = yr_data(:,1);
            yr_Rc = yr_data(:,2);
            yr_Rf = yr_data(:,3);
            yr_cRc = yr_data(:,4);
            yr_cRf = yr_data(:,5);
            [MeanmonOc,SDmonOc,MinmonOc,MaxmonOc,LagmonOc] = StatNOxcorWBC_noToolBox(mon_Oc);
            [MeanmonRc,SDmonRc,MinmonRc,MaxmonRc,LagmonRc] = StatNOxcorWBC_noToolBox(mon_Rc);
            [MeanmonRf,SDmonRf,MinmonRf,MaxmonRf,LagmonRf] = StatNOxcorWBC_noToolBox(mon_Rf);
            [MeanmoncRc,SDmoncRc,MinmoncRc,MaxmoncRc,LagmoncRc] = StatNOxcorWBC_noToolBox(mon_cRc);
            [MeanmoncRf,SDmoncRf,MinmoncRf,MaxmoncRf,LagmoncRf] = StatNOxcorWBC_noToolBox(mon_cRf);
            [MeanseasOc,SDseasOc,MinseasOc,MaxseasOc,LagseasOc] = StatNOxcorWBC_noToolBox(seas_Oc);
            [MeanseasRc,SDseasRc,MinseasRc,MaxseasRc,LagseasRc] = StatNOxcorWBC_noToolBox(seas_Rc);
            [MeanseasRf,SDseasRf,MinseasRf,MaxseasRf,LagseasRf] = StatNOxcorWBC_noToolBox(seas_Rf);
            [MeanseascRc,SDseascRc,MinseascRc,MaxseascRc,LagseascRc] = StatNOxcorWBC_noToolBox(seas_cRc);
            [MeanseascRf,SDseascRf,MinseascRf,MaxseascRf,LagseascRf] = StatNOxcorWBC_noToolBox(seas_cRf);
            [MeanyrOc,SDyrOc,MinyrOc,MaxyrOc,LagyrOc] = StatNOxcorWBC_noToolBox(yr_Oc);
            [MeanyrRc,SDyrRc,MinyrRc,MaxyrRc,LagyrRc] = StatNOxcorWBC_noToolBox(yr_Rc);
            [MeanyrRf,SDyrRf,MinyrRf,MaxyrRf,LagyrRf] = StatNOxcorWBC_noToolBox(yr_Rf);
            [MeanyrcRc,SDyrcRc,MinyrcRc,MaxyrcRc,LagyrcRc] = StatNOxcorWBC_noToolBox(yr_cRc);
            [MeanyrcRf,SDyrcRf,MinyrcRf,MaxyrcRf,LagyrcRf] = StatNOxcorWBC_noToolBox(yr_cRf);
        elseif i > 1 && t == 2
            mon_Oc = [mon_Oc, mon_data(:,1)];
            mon_Rc = [mon_Rc, mon_data(:,2)];
            mon_Rf = [mon_Rf, mon_data(:,3)];
            mon_cRc = [mon_cRc, mon_data(:,4)];
            mon_cRf = [mon_cRf, mon_data(:,5)];
            seas_Oc = [seas_Oc, seas_data(:,1)];
            seas_Rc = [seas_Rc, seas_data(:,2)];
            seas_Rf = [seas_Rf, seas_data(:,3)];
            seas_cRc = [seas_cRc, seas_data(:,4)];
            seas_cRf = [seas_cRf, seas_data(:,5)];
            yr_Oc = [yr_Oc, yr_data(:,1)];
            yr_Rc = [yr_Rc, yr_data(:,2)];
            yr_Rf = [yr_Rf, yr_data(:,3)];
            yr_cRc = [yr_cRc, yr_data(:,4)];
            yr_cRf = [yr_cRf, yr_data(:,5)];
            [MeanmonOc,SDmonOc,MinmonOc,MaxmonOc,LagmonOc,crossmonCorOc,upValxcorrmonOc] = AllStatWBC_noToolbox(mon_Oc);
            [MeanmonRc,SDmonRc,MinmonRc,MaxmonRc,LagmonRc,crossmonCorRc,upValxcorrmonRc] = AllStatWBC_noToolbox(mon_Rc);
            [MeanmonRf,SDmonRf,MinmonRf,MaxmonRf,LagmonRf,crossmonCorRf,upValxcorrmonRf] = AllStatWBC_noToolbox(mon_Rf);
            [MeanmoncRc,SDmoncRc,MinmoncRc,MaxmoncRc,LagmoncRc,crossmonCorcRc,upValxcorrmoncRc] = AllStatWBC_noToolbox(mon_cRc);
            [MeanmoncRf,SDmoncRf,MinmoncRf,MaxmoncRf,LagmoncRf,crossmonCorcRf,upValxcorrmoncRf] = AllStatWBC_noToolbox(mon_cRf);
            [MeanseasOc,SDseasOc,MinseasOc,MaxseasOc,LagseasOc,crossseasCorOc,upValxcorrseasOc] = AllStatWBC_noToolbox(seas_Oc);
            [MeanseasRc,SDseasRc,MinseasRc,MaxseasRc,LagseasRc,crossseasCorRc,upValxcorrseasRc] = AllStatWBC_noToolbox(seas_Rc);
            [MeanseasRf,SDseasRf,MinseasRf,MaxseasRf,LagseasRf,crossseasCorRf,upValxcorrseasRf] = AllStatWBC_noToolbox(seas_Rf);
            [MeanseascRc,SDseascRc,MinseascRc,MaxseascRc,LagseascRc,crossseasCorcRc,upValxcorrseascRc] = AllStatWBC_noToolbox(seas_cRc);
            [MeanseascRf,SDseascRf,MinseascRf,MaxseascRf,LagseascRf,crossseasCorcRf,upValxcorrseascRf] = AllStatWBC_noToolbox(seas_cRf);
            [MeanyrOc,SDyrOc,MinyrOc,MaxyrOc,LagyrOc,crossyrCorOc,upValxcorryrOc] = AllStatWBC_noToolbox(yr_Oc);
            [MeanyrRc,SDyrRc,MinyrRc,MaxyrRc,LagyrRc,crossyrCorRc,upValxcorryrRc] = AllStatWBC_noToolbox(yr_Rc);
            [MeanyrRf,SDyrRf,MinyrRf,MaxyrRf,LagyrRf,crossyrCorRf,upValxcorryrRf] = AllStatWBC_noToolbox(yr_Rf);
            [MeanyrcRc,SDyrcRc,MinyrcRc,MaxyrcRc,LagyrcRc,crossyrCorcRc,upValxcorryrcRc] = AllStatWBC_noToolbox(yr_cRc);
            [MeanyrcRf,SDyrcRf,MinyrcRf,MaxyrcRf,LagyrcRf,crossyrCorcRf,upValxcorryrcRf] = AllStatWBC_noToolbox(yr_cRf);
        end
end
   
if t == 1 && numVar > 1
     % Plot the statistics
    resmdayOc = logTransform(MeandayOc);
    resmdayRc = logTransform(MeandayRc);
    resmmonOc = logTransform(MeanmonOc);
    resmmonRc = logTransform(MeanmonRc);
    resmseasOc = logTransform(MeanseasOc);
    resmseasRc = logTransform(MeanseasRc);
    resmyrOc = logTransform(MeanyrOc);
    resmyrRc = logTransform(MeanyrRc);

    resmdaycRc = logTransform(MeandaycRc);
    resmmoncRc = logTransform(MeanmoncRc);
    resmseascRc = logTransform(MeanseascRc);
    resmyrcRc = logTransform(MeanyrcRc);

    resSDdayOc = logTransform(SDdayOc);
    resSDdayRc = logTransform(SDdayRc);
    resSDmonOc = logTransform(SDmonOc);
    resSDmonRc = logTransform(SDmonRc);
    resSDseasOc = logTransform(SDseasOc);
    resSDseasRc = logTransform(SDseasRc);
    resSDyrOc = logTransform(SDyrOc);
    resSDyrRc = logTransform(SDyrRc);

    resSDdaycRc = logTransform(SDdaycRc);
    resSDmoncRc = logTransform(SDmoncRc);
    resSDseascRc = logTransform(SDseascRc);
    resSDyrcRc = logTransform(SDyrcRc);

    % Combine all data for consistent axis limits
    allDatamCurRaw = [resmdayOc; resmdayRc; resmmonOc; resmmonRc; resmseasOc; resmseasRc; resmyrOc; resmyrRc];
    minValmCurRaw = min(allDatamCurRaw); % Find the minimum value
    maxValmCurRaw = max(allDatamCurRaw); % Find the maximum value

    allDatamCurBC = [resmdayOc; resmdaycRc; resmmonOc; resmmoncRc; resmseasOc; resmseascRc; resmyrOc; resmyrcRc];
    minValmCurBC = min(allDatamCurBC); % Find the minimum value
    maxValmCurBC = max(allDatamCurBC); % Find the maximum value

    allDataSDCurRaw = [resSDdayOc; resSDdayRc; resSDmonOc; resSDmonRc; resSDseasOc; resSDseasRc; resSDyrOc; resSDyrRc];
    minValSDCurRaw = min(allDataSDCurRaw); % Find the minimum value
    maxValSDCurRaw = max(allDataSDCurRaw); % Find the maximum value

    allDataSDCurBC = [resSDdayOc; resSDdaycRc; resSDmonOc; resSDmoncRc; resSDseasOc; resSDseascRc; resSDyrOc; resSDyrcRc];
    minValSDCurBC = min(allDataSDCurBC); % Find the minimum value
    maxValSDCurBC = max(allDataSDCurBC); % Find the maximum value

    fig50 = wbcFigure('Mean - raw');
    plotStatLog(resmdayOc, resmdayRc, resmmonOc, resmmonRc, ...
                           resmseasOc, resmseasRc, resmyrOc, resmyrRc, ...
                           minValmCurRaw, maxValmCurRaw);
    fig51 = wbcFigure('Mean - WBC');
    plotStatLog(resmdayOc, resmdaycRc, resmmonOc, resmmoncRc, ...
                           resmseasOc, resmseascRc, resmyrOc, resmyrcRc, ...
                           minValmCurBC, maxValmCurBC);
    fig52 = wbcFigure('Standard deviation - raw');
    plotStatLog(resSDdayOc, resSDdayRc, resSDmonOc, resSDmonRc, ...
                           resSDseasOc, resSDseasRc, resSDyrOc, resSDyrRc, ...
                           minValSDCurRaw, maxValSDCurRaw);
    fig53 = wbcFigure('Standard deviation - WBC');
    plotStatLog(resSDdayOc, resSDdaycRc, resSDmonOc, resSDmoncRc, ...
                           resSDseasOc, resSDseascRc, resSDyrOc, resSDyrcRc, ...
                           minValSDCurBC, maxValSDCurBC);
        
    % lag-1 autocorrelation
    fig54 = wbcFigure('Lag-1 autocorrelation - raw');
    plotCorr(LagdayOc(1,:), LagdayRc(1,:), LagmonOc(1,:), LagmonRc(1,:),...
        LagseasOc(1,:), LagseasRc(1,:), LagyrOc(1,:), LagyrRc(1,:));
    fig55 = wbcFigure('Lag-1 autocorrelation - WBC');
    plotCorr(LagdayOc(1,:), LagdaycRc(1,:), LagmonOc(1,:), LagmoncRc(1,:),...
        LagseasOc(1,:), LagseascRc(1,:), LagyrOc(1,:), LagyrcRc(1,:));
    
    % lag-2 autocorrelation
    fig56 = wbcFigure('Lag-2 autocorrelation - raw');
    plotCorr(LagdayOc(2,:), LagdayRc(2,:), LagmonOc(2,:), LagmonRc(2,:),...
        LagseasOc(2,:), LagseasRc(2,:), LagyrOc(2,:), LagyrRc(2,:));
    fig57 = wbcFigure('Lag-2 autocorrelation - WBC');
    plotCorr(LagdayOc(2,:), LagdaycRc(2,:), LagmonOc(2,:), LagmoncRc(2,:),...
        LagseasOc(2,:), LagseascRc(2,:), LagyrOc(2,:), LagyrcRc(2,:));
    
    % cross-correlation
    fig58 = wbcFigure('Cross-correlation - raw');
    plotCorr(upValxcorrdayOc, upValxcorrdayRc, upValxcorrmonOc,...
        upValxcorrmonRc, upValxcorrseasOc, upValxcorrseasRc,...
        upValxcorryrOc, upValxcorryrRc);
    fig59 = wbcFigure('Cross-correlation - WBC');
    plotCorr(upValxcorrdayOc, upValxcorrdaycRc, upValxcorrmonOc,...
        upValxcorrmoncRc, upValxcorrseasOc, upValxcorrseascRc,...
        upValxcorryrOc, upValxcorryrcRc);

elseif t == 2 && numVar > 1
    % Plot the statistics
    resmmonOc = logTransform(MeanmonOc);
    resmmonRc = logTransform(MeanmonRc);
    resmseasOc = logTransform(MeanseasOc);
    resmseasRc = logTransform(MeanseasRc);
    resmyrOc = logTransform(MeanyrOc);
    resmyrRc = logTransform(MeanyrRc);

    resmmoncRc = logTransform(MeanmoncRc);
    resmseascRc = logTransform(MeanseascRc);
    resmyrcRc = logTransform(MeanyrcRc);

    resSDmonOc = logTransform(SDmonOc);
    resSDmonRc = logTransform(SDmonRc);
    resSDseasOc = logTransform(SDseasOc);
    resSDseasRc = logTransform(SDseasRc);
    resSDyrOc = logTransform(SDyrOc);
    resSDyrRc = logTransform(SDyrRc);

    resSDmoncRc = logTransform(SDmoncRc);
    resSDseascRc = logTransform(SDseascRc);
    resSDyrcRc = logTransform(SDyrcRc);

    % Combine all data for consistent axis limits
    allDatamCurRaw = [resmmonOc; resmmonRc; resmseasOc; resmseasRc; resmyrOc; resmyrRc];
    minValmCurRaw = min(allDatamCurRaw); % Find the minimum value
    maxValmCurRaw = max(allDatamCurRaw); % Find the maximum value

    allDatamCurBC = [resmmonOc; resmmoncRc; resmseasOc; resmseascRc; resmyrOc; resmyrcRc];
    minValmCurBC = min(allDatamCurBC); % Find the minimum value
    maxValmCurBC = max(allDatamCurBC); % Find the maximum value

    allDataSDCurRaw = [resSDmonOc; resSDmonRc; resSDseasOc; resSDseasRc; resSDyrOc; resSDyrRc];
    minValSDCurRaw = min(allDataSDCurRaw); % Find the minimum value
    maxValSDCurRaw = max(allDataSDCurRaw); % Find the maximum value

    allDataSDCurBC = [resSDmonOc; resSDmoncRc; resSDseasOc; resSDseascRc; resSDyrOc; resSDyrcRc];
    minValSDCurBC = min(allDataSDCurBC); % Find the minimum value
    maxValSDCurBC = max(allDataSDCurBC); % Find the maximum value

    fig50 = wbcFigure('Mean - raw');
    plotStatLog(resmmonOc, resmmonRc, ...
                           resmseasOc, resmseasRc, resmyrOc, resmyrRc, ...
                           minValmCurRaw, maxValmCurRaw);
    fig51 = wbcFigure('Mean - WBC');
    plotStatLog(resmmonOc, resmmoncRc, ...
                           resmseasOc, resmseascRc, resmyrOc, resmyrcRc, ...
                           minValmCurBC, maxValmCurBC);
    fig52 = wbcFigure('Standard deviation - raw');
    plotStatLog(resSDmonOc, resSDmonRc, ...
                           resSDseasOc, resSDseasRc, resSDyrOc, resSDyrRc, ...
                           minValSDCurRaw, maxValSDCurRaw);
    fig53 = wbcFigure('Standard deviation - WBC');
    plotStatLog(resSDmonOc, resSDmoncRc, ...
                           resSDseasOc, resSDseascRc, resSDyrOc, resSDyrcRc, ...
                           minValSDCurBC, maxValSDCurBC);
        
    % lag-1 autocorrelation
    fig54 = wbcFigure('Lag-1 autocorrelation - raw');
    plotCorr(LagmonOc(1,:), LagmonRc(1,:),...
        LagseasOc(1,:), LagseasRc(1,:), LagyrOc(1,:), LagyrRc(1,:));
    fig55 = wbcFigure('Lag-1 autocorrelation - WBC');
    plotCorr(LagmonOc(1,:), LagmoncRc(1,:),...
        LagseasOc(1,:), LagseascRc(1,:), LagyrOc(1,:), LagyrcRc(1,:));
    
    % lag-2 autocorrelation
    fig56 = wbcFigure('Lag-2 autocorrelation - raw');
    plotCorr(LagmonOc(2,:), LagmonRc(2,:),...
        LagseasOc(2,:), LagseasRc(2,:), LagyrOc(2,:), LagyrRc(2,:));
    fig57 = wbcFigure('Lag-2 autocorrelation - WBC');
    plotCorr(LagmonOc(2,:), LagmoncRc(2,:),...
        LagseasOc(2,:), LagseascRc(2,:), LagyrOc(2,:), LagyrcRc(2,:));
    
    % cross-correlation
    fig58 = wbcFigure('Cross-correlation - raw');
    plotCorr(upValxcorrmonOc,...
        upValxcorrmonRc, upValxcorrseasOc, upValxcorrseasRc,...
        upValxcorryrOc, upValxcorryrRc);
    fig59 = wbcFigure('Cross-correlation - WBC');
    plotCorr(upValxcorrmonOc,...
        upValxcorrmoncRc, upValxcorrseasOc, upValxcorrseascRc,...
        upValxcorryrOc, upValxcorryrcRc);
elseif t == 1 && numVar == 1
     % Plot the statistics
    resmdayOc = logTransform(MeandayOc);
    resmdayRc = logTransform(MeandayRc);
    resmmonOc = logTransform(MeanmonOc);
    resmmonRc = logTransform(MeanmonRc);
    resmseasOc = logTransform(MeanseasOc);
    resmseasRc = logTransform(MeanseasRc);
    resmyrOc = logTransform(MeanyrOc);
    resmyrRc = logTransform(MeanyrRc);

    resmdaycRc = logTransform(MeandaycRc);
    resmmoncRc = logTransform(MeanmoncRc);
    resmseascRc = logTransform(MeanseascRc);
    resmyrcRc = logTransform(MeanyrcRc);

    resSDdayOc = logTransform(SDdayOc);
    resSDdayRc = logTransform(SDdayRc);
    resSDmonOc = logTransform(SDmonOc);
    resSDmonRc = logTransform(SDmonRc);
    resSDseasOc = logTransform(SDseasOc);
    resSDseasRc = logTransform(SDseasRc);
    resSDyrOc = logTransform(SDyrOc);
    resSDyrRc = logTransform(SDyrRc);

    resSDdaycRc = logTransform(SDdaycRc);
    resSDmoncRc = logTransform(SDmoncRc);
    resSDseascRc = logTransform(SDseascRc);
    resSDyrcRc = logTransform(SDyrcRc);

    % Combine all data for consistent axis limits
    allDatamCurRaw = [resmdayOc; resmdayRc; resmmonOc; resmmonRc; resmseasOc; resmseasRc; resmyrOc; resmyrRc];
    minValmCurRaw = min(allDatamCurRaw); % Find the minimum value
    maxValmCurRaw = max(allDatamCurRaw); % Find the maximum value

    allDatamCurBC = [resmdayOc; resmdaycRc; resmmonOc; resmmoncRc; resmseasOc; resmseascRc; resmyrOc; resmyrcRc];
    minValmCurBC = min(allDatamCurBC); % Find the minimum value
    maxValmCurBC = max(allDatamCurBC); % Find the maximum value

    allDataSDCurRaw = [resSDdayOc; resSDdayRc; resSDmonOc; resSDmonRc; resSDseasOc; resSDseasRc; resSDyrOc; resSDyrRc];
    minValSDCurRaw = min(allDataSDCurRaw); % Find the minimum value
    maxValSDCurRaw = max(allDataSDCurRaw); % Find the maximum value

    allDataSDCurBC = [resSDdayOc; resSDdaycRc; resSDmonOc; resSDmoncRc; resSDseasOc; resSDseascRc; resSDyrOc; resSDyrcRc];
    minValSDCurBC = min(allDataSDCurBC); % Find the minimum value
    maxValSDCurBC = max(allDataSDCurBC); % Find the maximum value

    fig50 = wbcFigure('Mean - raw');
    plotStatLog(resmdayOc, resmdayRc, resmmonOc, resmmonRc, ...
                           resmseasOc, resmseasRc, resmyrOc, resmyrRc, ...
                           minValmCurRaw, maxValmCurRaw);
    fig51 = wbcFigure('Mean - WBC');
    plotStatLog(resmdayOc, resmdaycRc, resmmonOc, resmmoncRc, ...
                           resmseasOc, resmseascRc, resmyrOc, resmyrcRc, ...
                           minValmCurBC, maxValmCurBC);
    fig52 = wbcFigure('Standard deviation - raw');
    plotStatLog(resSDdayOc, resSDdayRc, resSDmonOc, resSDmonRc, ...
                           resSDseasOc, resSDseasRc, resSDyrOc, resSDyrRc, ...
                           minValSDCurRaw, maxValSDCurRaw);
    fig53 = wbcFigure('Standard deviation - WBC');
    plotStatLog(resSDdayOc, resSDdaycRc, resSDmonOc, resSDmoncRc, ...
                           resSDseasOc, resSDseascRc, resSDyrOc, resSDyrcRc, ...
                           minValSDCurBC, maxValSDCurBC);
        
    % lag-1 autocorrelation
    fig54 = wbcFigure('Lag-1 autocorrelation - raw');
    plotCorr(LagdayOc(1,:), LagdayRc(1,:), LagmonOc(1,:), LagmonRc(1,:),...
        LagseasOc(1,:), LagseasRc(1,:), LagyrOc(1,:), LagyrRc(1,:));
    fig55 = wbcFigure('Lag-1 autocorrelation - WBC');
    plotCorr(LagdayOc(1,:), LagdaycRc(1,:), LagmonOc(1,:), LagmoncRc(1,:),...
        LagseasOc(1,:), LagseascRc(1,:), LagyrOc(1,:), LagyrcRc(1,:));
    
    % lag-2 autocorrelation
    fig56 = wbcFigure('Lag-2 autocorrelation - raw');
    plotCorr(LagdayOc(2,:), LagdayRc(2,:), LagmonOc(2,:), LagmonRc(2,:),...
        LagseasOc(2,:), LagseasRc(2,:), LagyrOc(2,:), LagyrRc(2,:));
    fig57 = wbcFigure('Lag-2 autocorrelation - WBC');
    plotCorr(LagdayOc(2,:), LagdaycRc(2,:), LagmonOc(2,:), LagmoncRc(2,:),...
        LagseasOc(2,:), LagseascRc(2,:), LagyrOc(2,:), LagyrcRc(2,:));
elseif t == 2 && numVar == 1
    % Plot the statistics
    resmmonOc = logTransform(MeanmonOc);
    resmmonRc = logTransform(MeanmonRc);
    resmseasOc = logTransform(MeanseasOc);
    resmseasRc = logTransform(MeanseasRc);
    resmyrOc = logTransform(MeanyrOc);
    resmyrRc = logTransform(MeanyrRc);

    resmmoncRc = logTransform(MeanmoncRc);
    resmseascRc = logTransform(MeanseascRc);
    resmyrcRc = logTransform(MeanyrcRc);

    resSDmonOc = logTransform(SDmonOc);
    resSDmonRc = logTransform(SDmonRc);
    resSDseasOc = logTransform(SDseasOc);
    resSDseasRc = logTransform(SDseasRc);
    resSDyrOc = logTransform(SDyrOc);
    resSDyrRc = logTransform(SDyrRc);

    resSDmoncRc = logTransform(SDmoncRc);
    resSDseascRc = logTransform(SDseascRc);
    resSDyrcRc = logTransform(SDyrcRc);

    % Combine all data for consistent axis limits
    allDatamCurRaw = [resmmonOc; resmmonRc; resmseasOc; resmseasRc; resmyrOc; resmyrRc];
    minValmCurRaw = min(allDatamCurRaw); % Find the minimum value
    maxValmCurRaw = max(allDatamCurRaw); % Find the maximum value

    allDatamCurBC = [resmmonOc; resmmoncRc; resmseasOc; resmseascRc; resmyrOc; resmyrcRc];
    minValmCurBC = min(allDatamCurBC); % Find the minimum value
    maxValmCurBC = max(allDatamCurBC); % Find the maximum value

    allDataSDCurRaw = [resSDmonOc; resSDmonRc; resSDseasOc; resSDseasRc; resSDyrOc; resSDyrRc];
    minValSDCurRaw = min(allDataSDCurRaw); % Find the minimum value
    maxValSDCurRaw = max(allDataSDCurRaw); % Find the maximum value

    allDataSDCurBC = [resSDmonOc; resSDmoncRc; resSDseasOc; resSDseascRc; resSDyrOc; resSDyrcRc];
    minValSDCurBC = min(allDataSDCurBC); % Find the minimum value
    maxValSDCurBC = max(allDataSDCurBC); % Find the maximum value

    fig50 = wbcFigure('Mean - raw');
    plotStatLog(resmmonOc, resmmonRc, ...
                           resmseasOc, resmseasRc, resmyrOc, resmyrRc, ...
                           minValmCurRaw, maxValmCurRaw);
    fig51 = wbcFigure('Mean - WBC');
    plotStatLog(resmmonOc, resmmoncRc, ...
                           resmseasOc, resmseascRc, resmyrOc, resmyrcRc, ...
                           minValmCurBC, maxValmCurBC);
    fig52 = wbcFigure('Standard deviation - raw');
    plotStatLog(resSDmonOc, resSDmonRc, ...
                           resSDseasOc, resSDseasRc, resSDyrOc, resSDyrRc, ...
                           minValSDCurRaw, maxValSDCurRaw);
    fig53 = wbcFigure('Standard deviation - WBC');
    plotStatLog(resSDmonOc, resSDmoncRc, ...
                           resSDseasOc, resSDseascRc, resSDyrOc, resSDyrcRc, ...
                           minValSDCurBC, maxValSDCurBC);
        
    % lag-1 autocorrelation
    fig54 = wbcFigure('Lag-1 autocorrelation - raw');
    plotCorr(LagmonOc(1,:), LagmonRc(1,:),...
        LagseasOc(1,:), LagseasRc(1,:), LagyrOc(1,:), LagyrRc(1,:));
    fig55 = wbcFigure('Lag-1 autocorrelation - WBC');
    plotCorr(LagmonOc(1,:), LagmoncRc(1,:),...
        LagseasOc(1,:), LagseascRc(1,:), LagyrOc(1,:), LagyrcRc(1,:));
    
    % lag-2 autocorrelation
    fig56 = wbcFigure('Lag-2 autocorrelation - raw');
    plotCorr(LagmonOc(2,:), LagmonRc(2,:),...
        LagseasOc(2,:), LagseasRc(2,:), LagyrOc(2,:), LagyrRc(2,:));
    fig57 = wbcFigure('Lag-2 autocorrelation - WBC');
    plotCorr(LagmonOc(2,:), LagmoncRc(2,:),...
        LagseasOc(2,:), LagseascRc(2,:), LagyrOc(2,:), LagyrcRc(2,:));
end

% Save the figures
if numVar > 1
    filenamemeanRaw = sprintf('Mean_Raw.jpg');
    wbcExport(fig50, filenamemeanRaw);

    filenamemeanBC = sprintf('Mean_WBC.jpg');
    wbcExport(fig51, filenamemeanBC);

    filenamesdRaw = sprintf('SD_Raw.jpg');
    wbcExport(fig52, filenamesdRaw);

    filenamesdBC = sprintf('SD_WBC.jpg');
    wbcExport(fig53, filenamesdBC);

    filenamelag1Raw = sprintf('Lag1_Raw.jpg');
    wbcExport(fig54, filenamelag1Raw);

    filenamelag1BC = sprintf('Lag1_WBC.jpg');
    wbcExport(fig55, filenamelag1BC);

    filenamelag2Raw = sprintf('Lag2_Raw.jpg');
    wbcExport(fig56, filenamelag2Raw);

    filenamelag2BC = sprintf('Lag2_WBC.jpg');
    wbcExport(fig57, filenamelag2BC);

    filenamexcorRaw = sprintf('xCorr_Raw.jpg');
    wbcExport(fig58, filenamexcorRaw);

    filenamexcorBC = sprintf('xCorr_WBC.jpg');
    wbcExport(fig59, filenamexcorBC);
elseif numVar == 1
    filenamemeanRaw = sprintf('Mean_Raw.jpg');
    wbcExport(fig50, filenamemeanRaw);

    filenamemeanBC = sprintf('Mean_WBC.jpg');
    wbcExport(fig51, filenamemeanBC);

    filenamesdRaw = sprintf('SD_Raw.jpg');
    wbcExport(fig52, filenamesdRaw);

    filenamesdBC = sprintf('SD_WBC.jpg');
    wbcExport(fig53, filenamesdBC);

    filenamelag1Raw = sprintf('Lag1_Raw.jpg');
    wbcExport(fig54, filenamelag1Raw);

    filenamelag1BC = sprintf('Lag1_WBC.jpg');
    wbcExport(fig55, filenamelag1BC);

    filenamelag2Raw = sprintf('Lag2_Raw.jpg');
    wbcExport(fig56, filenamelag2Raw);

    filenamelag2BC = sprintf('Lag2_WBC.jpg');
    wbcExport(fig57, filenamelag2BC);

end

% % Define output file names
% output_file_cRc = input('Bias-corrected file name of current climate: ', 's');
% output_file_cRf = input('Bias-corrected file name of future climate: ', 's');

% Save the output matrices as text files
output_file_cRc_txt = strcat(output_file_cRc, '.txt');
dlmwrite(output_file_cRc_txt, outputcRc_all, '\t');

output_file_cRf_txt = strcat(output_file_cRf, '.txt');
dlmwrite(output_file_cRf_txt, outputcRf_all, '\t');


fprintf('WBC is successfully executed\n');

% In the standalone (.exe) version, keep the figure windows open until the
% user presses Enter
if isdeployed
    input('Press Enter to close the figures and exit. ', 's');
    close all force;   % with no figure left open, the program ends
end
