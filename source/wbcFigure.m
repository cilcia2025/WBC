function fig = wbcFigure(name, position)
% Open a figure window with a descriptive name instead of a number.
if nargin < 2
    fig = figure('Name', name, 'NumberTitle', 'off');
else
    fig = figure('Name', name, 'NumberTitle', 'off', 'Units', 'centimeters', 'Position', position);
end
end
