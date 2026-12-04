function [SumSeason] = sum_mon2seas(Var1)
% Calculate the seasonal average from montly data
% Input: matrix data of [year mon Var1 Var2 Var3...Varn]

clim = Var1(:,3:end);
n = 3;             % 3 months data for 4 season in a year
b = [];
for k=1:n:size(clim,1)-n+1
  b = [b;sum(clim(k:k+n-1,:))];
end
SumSeason = b;

end
