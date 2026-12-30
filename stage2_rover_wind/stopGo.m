function [windErrUsed, go] = stopGo(vaneErr, psi, gasOn, mode, Tmove, Tmeas, dt)
%STOPGO  Stop-and-measure wind search (modes 1 and 3 only, while no gas is sensed).
%   Cycle: stop for Tmeas s (measure the wind at standstill), then move for Tmove s
%   using that reading, corrected for how much the rover has turned since.
%   vaneErr : live vane reading [rad] (from windVane)
%   psi     : rover heading [rad] (on the real rover: from a gyro or wheel encoders)
%   go      : 1 = drive, 0 = stand still
%   windErrUsed : wind direction to steer by [rad], + = left

persistent t meas psiMeas
if isempty(t), t = 0; meas = vaneErr; psiMeas = psi; end

if gasOn || ~(mode == 1 || mode == 3)        % tracking, or spiral search: no stopping
    t = 0;  go = 1;  windErrUsed = vaneErr;
    return
end

t = t + dt;
if t > Tmeas + Tmove, t = dt; end            % start the next cycle with a stop
if t <= Tmeas
    go = 0;                                  % standing still: measure
    meas = vaneErr;  psiMeas = psi;          % last value at standstill is kept
    windErrUsed = vaneErr;
else
    go = 1;                                  % moving: use the stored reading
    turned = psi - psiMeas;                  % how much the rover turned since measuring
    windErrUsed = atan2(sin(meas - turned), cos(meas - turned));
end
end