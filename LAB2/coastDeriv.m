function deriv = coastDeriv(~, state)
% Derivatives of the coasting, state = [r; v]. Only gravity, engine off.
global mu_earth

r = state(1:3);                      % [m]
v = state(4:6);                      % [m/s]

deriv = [v; -mu_earth/norm(r)^3*r];
end
