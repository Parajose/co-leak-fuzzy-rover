function done = drawPlume(gasX, gasY, gasC, xs, ys, thW)
% Opens the "Rover View" figure and draws the gas field and a wind arrow.
% Called once at the start of every run (it also clears the previous run).
fig = findall(0, 'Type', 'figure', 'Name', 'Rover View');
if isempty(fig)
    fig = figure('Name', 'Rover View', 'NumberTitle', 'off');
end
ax = findall(fig(1), 'Type', 'axes');
if isempty(ax), ax = axes(fig(1)); else, ax = ax(1); end
cla(ax);  hold(ax, 'on');                            % fresh plot for this run

Cshow = max(gasC(:));                                % full colour = strongest gas
h = imagesc(ax, gasY, gasX, gasC);
set(h, 'AlphaData', min(gasC/(0.3*Cshow), 1));       % clean air transparent
colormap(ax, flipud(autumn));  caxis(ax, [0 Cshow]);  colorbar(ax);

L  = 0.1*min(gasX(end) - gasX(1), gasY(end) - gasY(1));         % wind arrow
y0 = gasY(end) - 1.5*L;  x0 = gasX(end) - 1.5*L;
quiver(ax, y0 - L/2*sind(thW), x0 - L/2*cosd(thW), L*sind(thW), L*cosd(thW), 0, ...
       'k', 'LineWidth', 2, 'MaxHeadSize', 1);      % arrow centred on (y0, x0)
text(ax, y0, x0 + 0.9*L, 'wind', 'HorizontalAlignment', 'center');

axis(ax, 'equal');  grid(ax, 'on');
axis(ax, [gasY(1) gasY(end) gasX(1) gasX(end)]);
xlabel(ax, 'Y Distance [m]');  ylabel(ax, 'X Distance [m]');
done = true;
end