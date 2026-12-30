function showInfo(F, B, L, R, v, d, pct, t, X, Y, psi, a, b, w)
% Draws the rover at its TRUE size (body, nose, 4 sensors), its path,
% and the live readout. The distance line is green below 15 % error, red otherwise.
fig = findall(0, 'Type', 'figure', 'Name', 'Rover View');
if isempty(fig), return; end
ax = findall(fig(1), 'Type', 'axes');  ax = ax(1);
c = cos(psi);  s = sin(psi);
toW = @(dx, dy) deal(Y + dx*s + dy*c, X + dx*c - dy*s);  % rover frame -> plot (horizontal, vertical)

% ---- body outline and nose (rover frame: dx forward, dy left) ----
% Every size below is a fraction of the rover's own size, so the drawing scales with it.
m  = 0.15*w;                                         % body margin around the sensors [m]
bx = [a+m  a+m  -b-m  -b-m  a+m];   by = [w/2+m  -w/2-m  -w/2-m  w/2+m  w/2+m];
[bh, bv] = toW(bx, by);
[nh, nv] = toW([a+m  a+m+0.3*(a+b)  a+m], [w/4  0  -w/4]);
% ---- sensors: F, B, L, R, drawn as circles of radius r (in metres, not screen points) ----
r  = 0.08*w;
th = linspace(0, 2*pi, 16)';
[ch, cv] = toW([a  -b  0  0], [0  0  w/2  -w/2]);    % sensor centres
sh = ch + r*cos(th);   sv = cv + r*sin(th);          % one circle per column

hB = findall(ax, 'Tag', 'body');
if isempty(hB)
    plot(ax, Y, X, 'b-', 'LineWidth', 1.2, 'Tag', 'path');
    patch(ax, bh, bv, [0.2 0.8 0.2], 'FaceAlpha', 0.8, 'Tag', 'body');
    patch(ax, nh, nv, 'k', 'Tag', 'nose');
else
    hP = findall(ax, 'Tag', 'path');
    set(hP, 'XData', [get(hP, 'XData') Y], 'YData', [get(hP, 'YData') X]);
    set(hB, 'XData', bh, 'YData', bv);
    set(findall(ax, 'Tag', 'nose'), 'XData', nh, 'YData', nv);
end
delete(findall(ax, 'Tag', 'sens'));                  % redraw the 4 sensor circles each update
patch(ax, sh, sv, 'c', 'EdgeColor', 'k', 'Tag', 'sens');

% ---- readout ----
if pct < 15, col = '\color[rgb]{0 0.6 0}\bf'; else, col = '\color{red}\rm'; end
str = sprintf(['t = %.1f s\n' 'F = %4d   B = %4d\n' 'L = %4d   R = %4d\n' ...
               'v = %5.2f m/s\n' '%sd = %5.2f m  (%.1f%%)'], t, F, B, L, R, v, col, d, pct);
h = findall(ax, 'Tag', 'info');
if isempty(h)
    text(ax, 0.02, 0.98, str, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
         'FontName', 'Consolas', 'FontSize', 9, 'BackgroundColor', 'w', ...
         'Interpreter', 'tex', 'Tag', 'info');
else
    set(h(1), 'String', str);
end
drawnow limitrate;
end