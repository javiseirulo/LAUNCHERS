function [Xopt, t_burn_tot, exitflag] = exoOptim(t_left)
% Best exo from state0 and initMassExo, with t_left seconds of burn available.
% X = [t_burn1; pr0; pv0]: duration of the first burn and co-states at the
% beginning of the exo, that give the thrust direction.
global state0 omega_earth

r_exo = state0(1:3);                                 % [m]
v_exo = state0(4:6);                                 % [m/s]

% Initial guess
t_burn_guess = 0.9*t_left;                           % [s]
pv0_guess    = v_exo - cross(omega_earth, r_exo);    % along the relative velocity
omega_orbit  = cross(r_exo, v_exo)/norm(r_exo)^2;    % [rad/s]
pr0_guess    = cross(pv0_guess/norm(pv0_guess), omega_orbit);
pr0_guess    = pr0_guess/norm(pr0_guess);
initialGuess = [t_burn_guess; pr0_guess; pv0_guess];

Xlb = [1; -inf(6, 1)];
Xub = [t_left; inf(6, 1)];

% The variables have very different sizes, so fmincon works with X./scale.
scale   = [100; 1; 1; 1; 1e3; 1e3; 1e3];
options = optimoptions('fmincon', 'Algorithm', 'sqp', 'Display', 'off', ...
    'MaxFunctionEvaluations', 3000);
[Xopt, t_burn_tot, exitflag] = fmincon(@(X) exoObjFun(X.*scale), initialGuess./scale, ...
    [], [], [], [], Xlb./scale, Xub./scale, @(X) exoConFun(X.*scale), options);
Xopt = Xopt.*scale;
end
