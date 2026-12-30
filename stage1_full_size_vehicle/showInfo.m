function showInfo(F, B, L, R, v, d, pct, t)
% Writes the live values in the top-left corner of the Vehicle Position plot.
% The distance line turns green once the error drops below 15 %.
figs = findall(0, 'Type', 'figure');
if isempty(figs), return; end
fig = figs(contains({figs.Name}, 'Vehicle', 'IgnoreCase', true));
if isempty(fig), return; end
ax = findall(fig(1), 'Type', 'axes');  ax = ax(1);

if pct < 15
    col = '\color[rgb]{0 0.6 0}\bf';    % green, bold: within 15 %
else
    col = '\color{red}\rm';           % normal
end

str = sprintf(['t = %.1f s\n' ...
               'F = %4d   B = %4d\n' ...
               'L = %4d   R = %4d\n' ...
               'v = %5.2f m/s\n' ...
               '%sd = %5.1f m  (%.1f%%)'], t, F, B, L, R, v, col, d, pct);

h = findall(ax, 'Tag', 'info');
if isempty(h)
    text(ax, 0.02, 0.98, str, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
         'FontName', 'Consolas', 'FontSize', 9, 'BackgroundColor', 'w', ...
         'Interpreter', 'tex', 'Tag', 'info');
else
    set(h(1), 'String', str);
end
end