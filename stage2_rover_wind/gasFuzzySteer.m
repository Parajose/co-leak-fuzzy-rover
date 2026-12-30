function [steerDeg, side, gasOn] = gasFuzzySteer(cL, cR, cF, cB, windErr, side, peakDeg)
%GASFUZZYSTEER  Fuzzy steering for a mini rover: 4 gas sensors + wind sensor.
%   No toolbox needed. Works in a Simulink MATLAB Function block
%   (feed "side" back through a Unit Delay, initial value 0).
%
%   cL,cR,cF,cB : gas readings [counts]
%   windErr     : direction the wind comes FROM relative to the nose [rad], + = left
%   side        : remembered plume side, -1..1 (+ = plume is left of upwind)
%   peakDeg     : peak steering angle [deg], e.g. 45
%   steerDeg    : steering command [deg], + = left

% ---- Settings (match the rover in InitFcn) ----
WS  = 0.13;     % left-right sensor spacing [m]  (= w)
LF  = 0.12;     % front-back sensor spacing [m]  (= a + b)
FS  = 0.25;     % normalised gas difference that counts as "full"
thr = 20;       % mean reading below this = plume lost [counts]

% ---- 1. Gas differences as ratios (cancels the overall gas level) ----
dLR = (cL - cR) / max(cL + cR, 1e-6);
dFB = (cF - cB) / max(cF + cB, 1e-6) * WS/LF;   % scaled to the same spacing

% ---- 2. Rotate into the wind frame: keep only the CROSSWIND part ----
%  Facing upwind (0 deg)  -> uses left/right
%  Sideways (+/-90 deg)   -> uses front/back, so there is no blind heading
cross = dLR*cos(windErr) - dFB*sin(windErr);

gasOn = (cL + cR + cF + cB)/4 > thr;     % gas sensed? (searchSteer takes over when false)
if gasOn
    side = min(max(cross/FS, -1), 1);
else                                  % plume lost: sweep back across the wind
    target = sign(side)*100;          % heading, degrees off upwind
    e = (windErr*180/pi + target)/45;
    steerDeg = peakDeg*min(max(e, -1), 1);
    return
end

% ---- 3. Fuzzify ----
muG = tri5(side,           [-1 -0.35 0 0.35 1]);   % plume side: NB NS ZE PS PB
muW = tri5(windErr*180/pi, [-90 -30 0 30 90]);     % wind angle: NB NS ZE PS PB

% ---- 4. Rules: fraction of peakDeg (+ = left) ----
%  Rows = plume side, columns = where the wind comes from
%  wind:   far R    R      ahead   L     far L
rules = [ -1.00   -1.00   -1.00  -0.67   0.67 ;    % plume far right
          -1.00   -1.00   -0.47   0.20   1.00 ;    % plume right
          -1.00   -0.67    0      0.67   1.00 ;    % centred -> turn upwind
          -1.00   -0.20    0.47   1.00   1.00 ;    % plume left
          -0.67    0.67    1.00   1.00   1.00 ];   % plume far left

% ---- 5. Weighted average (Sugeno defuzzification) ----
w = muG(:) * muW(:).';                % 25 rule strengths, always sum to 1
steerDeg = peakDeg * sum(sum(w .* rules));
end

function mu = tri5(x, c)
% Five overlapping triangles centred at c; memberships add up to 1
x = min(max(x, c(1)), c(5));
mu = zeros(1,5);
for k = 1:4
    if x <= c(k+1)
        t = (x - c(k)) / (c(k+1) - c(k));
        mu(k) = 1 - t;  mu(k+1) = t;
        return
    end
end
end