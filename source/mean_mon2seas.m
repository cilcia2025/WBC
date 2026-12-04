function [AvgSeason] = mean_mon2seas(Var1)
% Calculate the seasonal average from montly data
% Input: column vector of monthly data

clim = Var1(:,3:end);
n = 3;             % 3 months data for 4 season in a year
b = [];
for k=1:n:size(clim,1)-n+1
  b = [b;mean(clim(k:k+n-1,:))];
end
AvgSeason = b;

end
