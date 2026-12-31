function F = exoObjFun(X)
% Total burning time of the exo, X = [t_burn1; pr0; pv0]. The mass flow is
% constant, so this is the same as maximising the final mass.
global state0 initMassExo mdot2

options = odeset('RelTol', 1e-8, 'AbsTol', 1e-6);
[~, stateExo] = ode45(@exoFlightDeriv, [0 X(1)], [state0; X(2:7)], options);

r = stateExo(end, 1:3)';             % [m]
v = stateExo(end, 4:6)';             % [m/s]
m = initMassExo - mdot2*X(1);        % [kg]

tburn1 = X(1);
tburn2 = circBurn(r, v, m);

F = tburn1 + tburn2;        % [s] , objective is to minimize F
end
