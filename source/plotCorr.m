function plotCorr(LagdayOc, LagdayRc, LagmonOc, LagmonRc, LaseasOc, LagseasRc, LagyrOc, LagyrRc)
    % Function to create scatter plots of lag values with a 45-degree line
    % Inputs:
    %   - LagdayOc, LagdayRc: Daily lag data for Oc and Rc
    %   - LagmonOc, LagmonRc: Monthly lag data for Oc and Rc
    %   - LaseasOc, LagseasRc: Seasonal lag data for Oc and Rc
    %   - LagyrOc, LagyrRc: Yearly lag data for Oc and Rc

    % Scatter plot for daily data
    scatter(LagdayOc(1,:), LagdayRc(1,:), 50, 'square', 'k','LineWidth',1.5);
    hold on;
    
    % Scatter plot for monthly data
    scatter(LagmonOc(1,:), LagmonRc(1,:), 50, 'o', 'k','LineWidth',1.5);
    
    % Scatter plot for seasonal data
    scatter(LaseasOc(1,:), LagseasRc(1,:), 50, '^', 'k','LineWidth',1.5);
    
    % Scatter plot for yearly data
    scatter(LagyrOc(1,:), LagyrRc(1,:), 50, '+', 'k','LineWidth',1.5);
    
    % Determine the minimum and maximum values across all data for consistent scaling
    minVal = min([LagdayOc(:); LagdayRc(:); LagmonOc(:); LagmonRc(:); LaseasOc(:); LagseasRc(:); LagyrOc(:); LagyrRc(:)]);
    maxVal = max([LagdayOc(:); LagdayRc(:); LagmonOc(:); LagmonRc(:); LaseasOc(:); LagseasRc(:); LagyrOc(:); LagyrRc(:)]);
    
    % Plot the 45-degree line
    plot([minVal-0.2, maxVal+0.2], [minVal-0.2, maxVal+0.2], 'k-', 'LineWidth', 1.5);
    
    % Set the same limits for x and y axes
    xlim([minVal-0.2, maxVal+0.2]);
    ylim([minVal-0.2, maxVal+0.2]);
    
    % Hold off to finish plotting
    hold off;
    
    % Add labels and legend
    xlabel('Observed');
    ylabel('Simulated');
    legend('Daily', 'Monthly', 'Seasonal', 'Annual','Location', 'northwest');
    legend box off
    
    % Set box on to create a border around the plot area
    set(gca, 'Box', 'on', 'LineWidth', 1.5);

end
