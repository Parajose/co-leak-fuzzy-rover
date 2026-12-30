function [gasX, gasY, gasC] = gasSolve(dx, xs, ys, C0, s0, U, thW, K, Lp, view)
% Gas field for the mini rover, solved on a fine grid.
%   dx    : cell size [m]  <- smaller = more accurate, slower
%   xs,ys : leak position [m];  C0: reading at the leak [counts];  s0: leak radius [m]
%   U     : wind speed [m/s];   thW: direction the wind blows TOWARD [deg]
%   K     : spreading [m^2/s]   (smaller = narrower plume)
%   Lp    : plume length [m]    (how far the gas has travelled from the leak)
%   view  : area that must always be covered [xmin xmax ymin ymax] [m], e.g. the rover's start
% The solved area grows automatically to fit the plume, so any s0, K, Lp or wind angle works.
% Outputs: gasX (column, North), gasY (row, sideways), gasC(i,j) at (gasX(i), gasY(j)).

persistent lastIn lastX lastY lastC                  % skip re-solving if nothing changed
in = [dx xs ys C0 s0 U thW K Lp view];
if isequal(in, lastIn)
    gasX = lastX;  gasY = lastY;  gasC = lastC;  return
end
if U*dx/K > 2
    error('dx too large: use dx <= %.4f m for this wind and spreading.', 2*K/U);
end

% ---- 1. Area to solve: fit the plume, then add the view area ----
ux = cosd(thW);  uy = sind(thW);                     % downwind direction
spread = 4*sqrt(2*K*Lp/U);                           % how far gas spreads sideways by the end
up   = s0 + 0.5;                                     % behind the leak [m]
dn   = s0 + Lp + spread + 0.5;                       % in front of the leak [m]
half = s0 + spread + 0.5;                            % to each side [m]
[A, Bc] = ndgrid([-up dn], [-half half]);            % the 4 corners, in wind coordinates
cx = xs + A(:)*ux - Bc(:)*uy;   cy = ys + A(:)*uy + Bc(:)*ux;
box = [min([cx; view(1)]) max([cx; view(2)]) min([cy; view(3)]) max([cy; view(4)])];
box = [floor(box([1 3])/dx)*dx; ceil(box([2 4])/dx)*dx];   % snap to the grid
box = box(:)';                                       % [xmin xmax ymin ymax]

% ---- 2. Grid and leak ----
gasX = (box(1):dx:box(2))';  gasY = box(3):dx:box(4);
[Yg, Xg] = meshgrid(gasY, gasX);
nX = numel(gasX);  nY = numel(gasY);
leak = hypot(Xg - xs, Yg - ys) <= max(s0, 0.75*dx);  % cells inside the leak

% ---- 3. Time stepping: release gas for Lp/U seconds ----
dt = 0.8*min(dx^2/(4*K), 2*K/U^2);                   % stability limits, 20 % margin
N  = ceil(Lp/U/dt);
iN = [2:nX nX];  iS = [1 1:nX-1];  jE = [2:nY nY];  jW = [1 1:nY-1];
C = zeros(nX, nY);  C(leak) = C0;
for n = 1:N
    lap  = (C(iN,:) + C(iS,:) + C(:,jE) + C(:,jW) - 4*C) / dx^2;
    dCdX = (C(iN,:) - C(iS,:)) / (2*dx);
    dCdY = (C(:,jE) - C(:,jW)) / (2*dx);
    C = C + dt*(K*lap - U*ux*dCdX - U*uy*dCdY);
    C(leak) = C0;                                    % the leak keeps feeding gas
end
gasC = max(C, 0);

fprintf('Gas field: dx = %.3f m, %d x %d cells, area X %.1f..%.1f, Y %.1f..%.1f m\n', ...
        dx, nX, nY, box);
lastIn = in;  lastX = gasX;  lastY = gasY;  lastC = gasC;
end