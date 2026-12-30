function steerDeg = spiralSteer(gasOn, T, dr, peakDeg, Lwb, dt)
%SPIRALSTEER  Outward spiral while NO gas is sensed.
%   Every T seconds the circle radius grows by dr metres.
%   gasOn : true while gas is sensed (restarts the spiral from the smallest circle)
%   T     : time between radius steps [s]
%   dr    : how much the radius grows at each step [m]
%   Lwb   : wheelbase a+b [m];  dt: block sample time [s]
%   steerDeg: steering command [deg], + = left

persistent tS                                    % time spent searching [s]
if isempty(tS) || gasOn, tS = 0; else, tS = tS + dt; end

r0 = Lwb/tand(peakDeg);                          % tightest circle the rover can drive [m]
r  = r0 + dr*floor(tS/T);                        % radius grows by dr every T seconds
steerDeg = atand(Lwb/r);                         % steering that drives a circle of radius r
end