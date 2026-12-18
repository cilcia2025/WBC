function opts = wbcSettings()
% WBC run options, chosen when WBC_main asks the questions; kept for the
% current run only.
%   method   : 1 = WBC 1.0 (default); 2 = WBC 2.0 (stability-weighted WBC)
%   useDelta : delta function (WBC 1.0 only), off by default

opts.method = 1;
if isappdata(0, 'WBC_method')
    opts.method = getappdata(0, 'WBC_method');
end

opts.useDelta = false;
if isappdata(0, 'WBC_useDelta')
    opts.useDelta = logical(getappdata(0, 'WBC_useDelta'));
end
if opts.method == 2
    opts.useDelta = false;   % WBC 2.0 has no delta function
end

end
