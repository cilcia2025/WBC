function plotStatLog(datadayOc, datadayRc, datamonOc, datamonRc, ...
                                   dataseasOc, dataseasRc, datayrOc, datayrRc, ...
                                   minVal, maxVal)
    % Scatter plots with different markers and colors
    scatter(datadayOc, datadayRc, 50, 'square', 'k','LineWidth',1.5); hold on;
    scatter(datamonOc, datamonRc, 50, 'o', 'k','LineWidth',1.5);
    scatter(dataseasOc, dataseasRc, 50, '^', 'k','LineWidth',1.5);
    scatter(datayrOc, datayrRc, 50, '+', 'k','LineWidth',1.5);
    
    % Plot the 45-degree line
    plot([minVal-0.2, maxVal+0.2], [minVal-0.2, maxVal+0.2], 'k-', 'LineWidth', 1.5);
    
    % Set the same limits for x and y axes
    xlim ([min(minVal-0.2) max(maxVal+0.2)]);  % Sets both x and y limits to the same range
    ylim ([min(minVal-0.2) max(maxVal+0.2)]);
    
    % Customize plot
    xlabel('Observed');
    ylabel('Simulated');
    legend({'Daily', 'Monthly', 'Seasonal', 'Annual'}, 'Location', 'northwest');
    legend box off;
    
    % Set box on to create a border around the plot area
    set(gca, 'Box', 'on', 'LineWidth', 1.5);
    
    hold off;
end
