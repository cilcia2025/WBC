%It is used to calculate the average of consecutive daily data into monthly

function [r] = sum_day2month(data)

[a,~,c] = unique(data(:,1:2),'rows');
r = [a, accumarray(c,data(:,4),[],@sum)];

end
