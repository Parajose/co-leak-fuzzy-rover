function done = drawPlume(xs, ys, C0, sigma)
% Draws the gas field behind the vehicle. Returns true once it has drawn.
done = false;

figs = findall(0, 'Type', 'figure');
if isempty(figs), return; end
fig = figs(contains({figs.Name}, 'Vehicle', 'IgnoreCase', true));
if isempty(fig), return; end                % figure not open yet: try again next step
ax = findall(fig(1), 'Type', 'axes');  ax = ax(1);

delete(findall(ax, 'Tag', 'plume'));        % remove a plume left over from a previous run

xv = -20:0.5:80;                            % North range [m]
yv = -60:0.5:40;                            % lateral range [m]
[Yg, Xg] = meshgrid(yv, xv);
Cg = gasField(Xg, Yg, xs, ys, C0, sigma);

hold(ax, 'on');
h = imagesc(ax, yv, xv, Cg, 'Tag', 'plume');
set(h, 'AlphaData', Cg / C0);               % no gas = transparent, source = solid
uistack(h, 'bottom');
colormap(ax, flipud(autumn));               % faint yellow at the edge -> red at the source
% plot(ax, ys, xs, 'kx', 'MarkerSize', 12, 'Tag', 'plume');   % optional source marker
axis(ax, 'equal');
axis(ax, [min(yv) max(yv) min(xv) max(xv)]);
done = true;
end