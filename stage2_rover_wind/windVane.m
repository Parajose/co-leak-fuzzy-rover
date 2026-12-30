function windErr = windVane(psi, v, U, thW)
%WINDVANE  What a wind vane ON the rover reads: true wind minus the rover's own motion.
%   psi : rover heading [rad];  v: rover speed [m/s] (+ forward)
%   U   : true wind speed [m/s];  thW: direction the true wind blows TOWARD [deg]
%   windErr : direction the felt wind comes FROM, relative to the nose [rad], + = left
relX = U*cosd(thW) - v*cos(psi);        % felt air velocity, X component [m/s]
relY = U*sind(thW) - v*sin(psi);        % felt air velocity, Y component [m/s]
from = atan2(-relY, -relX);             % direction the felt wind comes FROM [rad]
windErr = atan2(sin(from - psi), cos(from - psi));   % relative to the nose, -pi..pi
end