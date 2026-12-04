function opts = wbcSettings()
% WBC 1.0 run options. The delta function is chosen when WBC_main asks
% "Use the delta function?" (1 = NO, default; 2 = YES). The answer is kept
% for the current run only.

opts.useDelta = false;
if isappdata(0, 'WBC_useDelta')
    opts.useDelta = logical(getappdata(0, 'WBC_useDelta'));
end

end
