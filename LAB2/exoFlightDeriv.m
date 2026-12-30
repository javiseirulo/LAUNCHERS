function deriv = exoFlightDeriv(t, state)
% Derivatives of the exoatmospheric flight
% state = [r; v; pr; pv]
% no drag, thrust follows the co-state of the velocity (optimal direction).

global mu_earth initMassExo T2 mdot2

m = initMassExo - mdot2*t;           % [kg]

r  = state(1:3);                     % [m]
v  = state(4:6);                     % [m/s]
pr = state(7:9);
pv = state(10:12);

grad_g = -mu_earth*(eye(3)/norm(r)^3 - 3*(r*r')/norm(r)^5); % grav gradient


rdot  = v;
vdot  = T2/m*pv/norm(pv) - mu_earth/norm(r)^3*r;
prdot = -grad_g*pv;
pvdot = -pr;
deriv = [rdot; vdot; prdot; pvdot];
end
