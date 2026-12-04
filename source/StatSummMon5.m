function [Tmon,Tseas,Tyr,mon_data,seas_data,yr_data] = StatSummMon5(Oc,Rc,cRc,Rf,cRf)

% Algorithm: aggregate time series from monthly to 
% seasonal and annual time series then calculate the statistics of the time series

% Applicable only for precipitation

Oc_Mon = Oc(:,3);
Rc_Mon = Rc(:,3);
cRc_Mon = cRc(:,3);
Rf_Mon = Rf(:,3);
cRf_Mon = cRf(:,3);
Oc_Seas = sum_mon2seas(Oc);
Rc_Seas = sum_mon2seas(Rc);
cRc_Seas = sum_mon2seas(cRc);
Rf_Seas = sum_mon2seas(Rf);
cRf_Seas = sum_mon2seas(cRf);
Oc_Yr = sum_month2annMatrix(Oc);
Rc_Yr = sum_month2annMatrix(Rc);
cRc_Yr = sum_month2annMatrix(cRc);
Rf_Yr = sum_month2annMatrix(Rf);
cRf_Yr = sum_month2annMatrix(cRf);
mon_data = [Oc_Mon Rc_Mon Rf_Mon cRc_Mon cRf_Mon];
seas_data = [Oc_Seas Rc_Seas Rf_Seas cRc_Seas cRf_Seas];
yr_data = [Oc_Yr(:,2) Rc_Yr(:,2) Rf_Yr(:,2) cRc_Yr(:,2) cRf_Yr(:,2)];

% Calculate the statistics
[Tmon] = statsRain(mon_data(:,1),mon_data(:,2),mon_data(:,3),mon_data(:,4),mon_data(:,5));
[Tseas] = statsRain(seas_data(:,1),seas_data(:,2),seas_data(:,3),seas_data(:,4),seas_data(:,5));
[Tyr] = statsRain(yr_data(:,1),yr_data(:,2),yr_data(:,3),yr_data(:,4),yr_data(:,5));

end
