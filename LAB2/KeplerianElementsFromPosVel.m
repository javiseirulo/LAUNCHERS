function [a, e] = KeplerianElementsFromPosVel(r, v)
% SMA and eccentricity of the orbit from position and velocity.
global mu_earth

a = 1/(2/norm(r) - norm(v)^2/mu_earth);                    % [m]
e = norm(cross(v, cross(r, v))/mu_earth - r/norm(r));      % [-]
end
    