function steerDeg = bendSteer(windErr, side, gasOn, Tb, beta, peakDeg, dt)
%BENDSTEER  Head toward the wind source, bending +beta / -beta every Tb seconds,
%   while NO gas is sensed. If the plume was seen before (side ~= 0), sweep back
%   toward it as the original controller does.
%   windErr : direction the wind comes FROM relative to the nose [rad], + = left
%   gasOn   : true while gas is sensed (restarts the bend timer)
%   Tb      : time between bends [s];  beta: bend angle either side of the wind [deg]
%   steerDeg: steering command [deg], + = left

persistent tS                                    % time spent searching [s]
if isempty(tS) || gasOn, tS = 0; else, tS = tS + dt; end

if side ~= 0
    target = sign(side)*100;                     % plume seen before: sweep back to it
else
    k = floor(tS/Tb);                            % which Tb-second leg we are on
    target = beta*(1 - 2*mod(k, 2));             % +beta, -beta, +beta, ...
end
e = (windErr*180/pi + target)/45;
steerDeg = peakDeg*min(max(e, -1), 1);
end