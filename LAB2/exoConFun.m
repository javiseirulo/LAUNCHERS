function [c, ceq] = exoConFun(X)
% Constraints of the exo, X = [t_burn1; pr0; pv0]:
% The apoapsis has to be at the final orbit (ceq = 0) without going back to the atmosphere (c <= 0).
global state0 R_earth h_orbit h_endo

options = odeset('RelTol', 1e-8, 'AbsTol', 1e-6);
[~, stateExo] = ode45(@exoFlightDeriv, [0 X(1)], [state0; X(2:7)], options);

r = stateExo(end, 1:3)';             % [m]
v = stateExo(end, 4:6)';             % [m/s]

[a, e] = KeplerianElementsFromPosVel(r, v);
ra  = a*(1 + e);                                  % [m]
ceq = (ra - (R_earth + h_orbit))*1e-6;

% Lowest point of the coasting: the burnout if it is going up, and the
% periapsis if it is going down.
r_min = norm(r);
if dot(r, v) < 0
    r_min = a*(1 - e);
end
c = (R_earth + h_endo - r_min)*1e-6;
end
