function F = endoObjFun(Y, endoSim, t_max2, q_limit)
% Total burning time of the second stage, Y = [vertical ascent (s); kick (deg)].
% The first stage always uses all its propellant, so it is not included.
global state0 initMassExo

endo = endoSim(Y);
if ~endo.reached
    F = 2*t_max2;                    % it falls back, so it cannot be the minimum
    return
end

state0      = endo.state(end, 1:6)';                    % [m, m/s]
initMassExo = endo.state(end, 7);                       % [kg]
t_burn_endo = endo.t(end) - endo.t(endo.last(3));       % [s] from separation to 86 km

[~, t_burn_exo, exitflag] = exoOptim(t_max2 - t_burn_endo);
if exitflag <= 0
    F = 2*t_max2;                    % no exo found from this point
    return
end

% fminsearch has no constraints, so going over the pressure limit is punished
% with a large value: 100 s per kPa, when 1 kPa only saves around 1 s of burn.
penalty = 100*max(0, max(endo.q) - q_limit)/1e3;        % [s]

F = t_burn_endo + t_burn_exo + penalty;                 % [s]
end
