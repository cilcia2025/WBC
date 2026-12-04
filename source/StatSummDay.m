function [T,Tmon,Tseas,Tyr,day_data,mon_data,seas_data,yr_data] = StatSummDay(Oc,Rc,bc_Rc,Rf,bc_Rf,v,precc)
% 18092024: I add mon_data, seas_data, yr_data in the left hand-side as
% output

% Algorithm: aggregate time series and calculate the statistics of the time series

% Choose the type of variable: 1 = unbounded variables, 2 =
% bounded variables, 3 = mixed distribution

var = v;

day_data = [Oc(:,4) Rc(:,4) bc_Rc(:,4) Rf(:,4) bc_Rf(:,4)];

% Aggregate the time series
if var == 1 || (var == 2 && precc == 1)
    Oc_Mon = mean_day2monthMatrix(Oc);
    Rc_Mon = mean_day2monthMatrix(Rc);
    cRc_Mon = mean_day2monthMatrix(bc_Rc);
    Rf_Mon = mean_day2monthMatrix(Rf);
    cRf_Mon = mean_day2monthMatrix(bc_Rf);
    Oc_Seas = mean_mon2seas(Oc_Mon);
    Rc_Seas = mean_mon2seas(Rc_Mon);
    cRc_Seas = mean_mon2seas(cRc_Mon);
    Rf_Seas = mean_mon2seas(Rf_Mon);
    cRf_Seas = mean_mon2seas(cRf_Mon);
    Oc_Yr = mean_month2annMatrix(Oc_Mon);
    Rc_Yr = mean_month2annMatrix(Rc_Mon);
    cRc_Yr = mean_month2annMatrix(cRc_Mon);
    Rf_Yr = mean_month2annMatrix(Rf_Mon);
    cRf_Yr = mean_month2annMatrix(cRf_Mon);
    mon_data = [Oc_Mon(:,3) Rc_Mon(:,3) Rf_Mon(:,3) cRc_Mon(:,3) cRf_Mon(:,3)];
    seas_data = [Oc_Seas Rc_Seas Rf_Seas cRc_Seas cRf_Seas];
    yr_data = [Oc_Yr(:,2) Rc_Yr(:,2) Rf_Yr(:,2) cRc_Yr(:,2) cRf_Yr(:,2)];
elseif var == 3 || (var == 2 && precc == 2)
    Oc_Mon = sum_day2monthMatrix(Oc);
    Rc_Mon = sum_day2monthMatrix(Rc);
    cRc_Mon = sum_day2monthMatrix(bc_Rc);
    Rf_Mon = sum_day2monthMatrix(Rf);
    cRf_Mon = sum_day2monthMatrix(bc_Rf);
    Oc_Seas = sum_mon2seas(Oc_Mon);
    Rc_Seas = sum_mon2seas(Rc_Mon);
    cRc_Seas = sum_mon2seas(cRc_Mon);
    Rf_Seas = sum_mon2seas(Rf_Mon);
    cRf_Seas = sum_mon2seas(cRf_Mon);
    Oc_Yr = sum_month2annMatrix(Oc_Mon);
    Rc_Yr = sum_month2annMatrix(Rc_Mon);
    cRc_Yr = sum_month2annMatrix(cRc_Mon);
    Rf_Yr = sum_month2annMatrix(Rf_Mon);
    cRf_Yr = sum_month2annMatrix(cRf_Mon);
    mon_data = [Oc_Mon(:,3) Rc_Mon(:,3) Rf_Mon(:,3) cRc_Mon(:,3) cRf_Mon(:,3)];
    seas_data = [Oc_Seas Rc_Seas Rf_Seas cRc_Seas cRf_Seas];
    yr_data = [Oc_Yr(:,2) Rc_Yr(:,2) Rf_Yr(:,2) cRc_Yr(:,2) cRf_Yr(:,2)];
end

% Calculate the statistics
xOc = Oc(:,4);
xRc = Rc(:,4);
xRf = Rf(:,4);

bc_xRc = bc_Rc(:,4);
bc_xRf = bc_Rf(:,4);

if var == 1 || var == 2
    [T] = stats_noToolBox(xOc, xRc, xRf, bc_xRc, bc_xRf);
    [Tmon] = stats_noToolBox(mon_data(:,1),mon_data(:,2),mon_data(:,3),mon_data(:,4),mon_data(:,5));
    [Tseas] = stats_noToolBox(seas_data(:,1),seas_data(:,2),seas_data(:,3),seas_data(:,4),seas_data(:,5));
    [Tyr] = stats_noToolBox(yr_data(:,1),yr_data(:,2),yr_data(:,3),yr_data(:,4),yr_data(:,5));
elseif var == 3
    [T] = stats_noToolBoxRain(xOc, xRc, xRf, bc_xRc, bc_xRf);
    [Tmon] = stats_noToolBoxRain(mon_data(:,1),mon_data(:,2),mon_data(:,3),mon_data(:,4),mon_data(:,5));
    [Tseas] = stats_noToolBoxRain(seas_data(:,1),seas_data(:,2),seas_data(:,3),seas_data(:,4),seas_data(:,5));
    [Tyr] = stats_noToolBoxRain(yr_data(:,1),yr_data(:,2),yr_data(:,3),yr_data(:,4),yr_data(:,5));
end
end
