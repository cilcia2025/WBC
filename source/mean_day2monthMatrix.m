%It is used to calculate the average of consecutive daily data into monthly

function [monData] = mean_day2monthMatrix(data)

n = size(data,2);
for i = 1:1:n-3
    [a,~,c] = unique(data(:,1:2),'rows');
    r(:,i) = [accumarray(c,data(:,i+3),[],@mean)];
end

monData = [a r];

end
