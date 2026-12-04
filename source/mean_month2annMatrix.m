%It is used to calculate the average of consecutive daily data into monthly

function [annData] = mean_month2annMatrix(data)

n = size(data,2);
for i = 1:1:n-2
    [a,~,c] = unique(data(:,1),'rows');
    r(:,i) = [accumarray(c,data(:,i+2),[],@mean)];
end
annData = [a r];

end
