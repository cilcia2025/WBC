function wbcExport(fig, fileName)
% Save a figure as a 300 dpi image, without the axes toolbar.
ax = findall(fig, 'Type', 'axes');
for k = 1:numel(ax)
    ax(k).Toolbar.Visible = 'off';
end
exportgraphics(fig, fileName, 'Resolution', 300);
end
