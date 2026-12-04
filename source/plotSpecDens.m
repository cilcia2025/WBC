function [figCurr, figFut] = plotSpecDens(fOc, fRc, fRf, fbcRc, fbcRf, ...
                                           wave_specOc, wave_specRc, ...
                                           wave_specRf, wave_specbcRc, ...
                                           wave_specbcRf, i)

    % Optional: focus visually on low-frequency region
    fmax = 0.1; %change this based on the need - original function we do not define this

    % ==========================================
    % -------- CURRENT CLIMATE PSD ------------
    % ==========================================
    figCurr = wbcFigure(sprintf('Spectral density - variable %d - current', i), [5 5 14 10]);
    hold on;

    % semilogy(fOc, wave_specOc, ...
    %     'k-', 'LineWidth',1.8);
    % 
    % semilogy(fRc, wave_specRc, ...
    %     '-', 'Color',[0.6 0.6 0.6], 'LineWidth',1.5);
    % 
    % semilogy(fbcRc, wave_specbcRc, ...
    %     'b--', 'LineWidth',1.8);

    semilogy(fRc, wave_specRc,'Color',[0.6 0.6 0.6],'LineWidth',1.3)
    semilogy(fbcRc, wave_specbcRc,'b--','LineWidth',1.8)
    semilogy(fOc, wave_specOc,'k-','LineWidth',1.1)

    xlim([0 fmax]);   % focus on dominant region

    xlabel('Frequency (day^{-1})','FontSize',12,'FontWeight','bold');
    ylabel('Spectral Density','FontSize',12,'FontWeight','bold');

    set(gca,'FontSize',11,...
            'LineWidth',1.5,...
            'TickDir','out',...
            'Box','on');

    % grid on;
    % grid minor;

    % legend({'Observed','Raw Model','Bias-Corrected'}, ...
    %        'Location','northeast');
    legend({'Raw Model','Bias-Corrected','Observed'}, ...
           'Location','northeast');

    legend box off;

    hold off;

    filenameCurr = sprintf('SpecDens_Current_%d.jpg', i);
    % exportgraphics(figCurr, filenameCurr, 'ContentType','vector'); %this
    % one for output in pdf
    wbcExport(figCurr, filenameCurr);


    % ==========================================
    % -------- FUTURE CLIMATE PSD -------------
    % ==========================================
    figFut = wbcFigure(sprintf('Spectral density - variable %d - future', i), [5 5 14 10]);
    hold on;

    semilogy(fRf, wave_specRf, ...
        '-', 'Color',[0.6 0.6 0.6], 'LineWidth',1.3);

    semilogy(fbcRf, wave_specbcRf, ...
        'b--', 'LineWidth',1.8);

    xlim([0 fmax]);

    xlabel('Frequency (day^{-1})','FontSize',12,'FontWeight','bold');
    ylabel('Spectral Density','FontSize',12,'FontWeight','bold');

    set(gca,'FontSize',11,...
            'LineWidth',1.5,...
            'TickDir','out',...
            'Box','on');

    % grid on;
    % grid minor;

    legend({'Raw Future','Bias-Corrected Future'}, ...
           'Location','northeast');
    legend box off;

    hold off;

    filenameFut = sprintf('SpecDens_Future_%d.jpg', i);
    % exportgraphics(figFut, filenameFut, 'ContentType','vector');
    wbcExport(figFut, filenameFut);

end
