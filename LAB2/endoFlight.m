function endo = endoFlight(t_vr, chi, x0, T1_vac, Ae1, mdot1, T2, mdot2, t_max, m0_2)
% Whole endoatmospheric flight for a given duration of the vertical ascent and
% kick angle, the two parameters to tune.
global R_earth omega_earth Cd S_ref h_endo

%% VERTICAL ASCENT
% straight up before the kick. 
options = odeset('RelTol', 1e-8, 'AbsTol', 1e-6);

phase = 1;
[t1, state1] = ode45(@endoDeriv, [0 t_vr], x0, options, T1_vac, Ae1, mdot1, phase);

% State at the end of the vertical rise (vr), where the kick is applied.
r_vr    = state1(end, 1:3)';                    % [m]
v_vr    = state1(end, 4:6)';                    % [m/s]
m_vr    = state1(end, 7);                       % [kg]
vrel_vr = v_vr - cross(omega_earth, r_vr);      % [m/s]

%% KICK AND GRAVITY TURN
% pitch over assumed instantaneous: the relative velocity keeps its
% value and turns the kick angle towards the East.

r_hat = r_vr/norm(r_vr);
e_hat = cross(omega_earth, r_vr)/norm(cross(omega_earth, r_vr));

% assume it changes instantáneously (rocket pitches and instantaneously changes direction, without increasing angle of attack9
vrel_gt = norm(vrel_vr)*(sin(chi)*e_hat + cos(chi)*r_hat);   % [m/s] 
v_gt    = vrel_gt + cross(omega_earth, r_vr);                % [m/s] back to inertial


% Gravity turn until the first stage runs out of propellant. (skipped
% phases 2 and 3, so that phase 4, which is gravity turn, is now the phase
% 2 for simplification)
phase = 2; 
[t2, state2] = ode45(@endoDeriv, [t_vr t_max(1)], [r_vr; v_gt; m_vr], options, T1_vac, Ae1, mdot1, phase);

%% STAGE SEPARATION AND END OF THE ENDO
% thrust and mass flow are zero during the separation, since thrusters are off

t_sep = 5;    % [s]
[t3, state3] = ode45(@endoDeriv, t_max(1) + [0 t_sep], state2(end,:)', options, 0, 0, 0, phase); % same propagator but thruster with zero thrust and consumption

% The first stage is dropped, (same position and velocity,  mass of only the second stage.)
state_sep = [state3(end, 1:6)'; m0_2];
h_sep     = norm(state_sep(1:3)) - R_earth;     % [m]

% Set endo end to that where the atmosphere model does (86 km)
% If the first stage did not get there, the second stage needs to finsh the
% gravity turn in the endospheric region before going to the exo part.


h_endo = R_earth*84852/(R_earth - 84852);       % [m]

if h_sep < h_endo
    options_end = odeset(options, 'Events', @endoEvent);
    [t4, state4] = ode45(@endoDeriv, t3(end) + [0 t_max(2)], state_sep, options_end, T2, 0, mdot2, phase);
else
    t4     = t3(end);
    state4 = state_sep';
end

%% RESULTS
endo.t     = [t1; t2; t3; t4];
endo.state = [state1; state2; state3; state4];

% Row where each part of the flight ends: vertical ascent, burnout, separation, end.
endo.last  = cumsum([numel(t1), numel(t2), numel(t3), numel(t4)]);

% Relative speed, altitude, pitch and dynamic pressure along the flight.
r     = endo.state(:, 1:3)';
v_rel = endo.state(:, 4:6)' - cross(repmat(omega_earth, 1, size(r, 2)), r);
endo.h     = (vecnorm(r) - R_earth)';                              % [m]
endo.vrel  = vecnorm(v_rel)';                                      % [m/s]
endo.pitch = asind(dot(v_rel, r)./(vecnorm(v_rel).*vecnorm(r)))';  % [deg]

rho  = zeros(size(endo.h));
h_gp = R_earth*endo.h./(R_earth + endo.h);
in_atm = h_gp < 84852;
[~, ~, ~, rho(in_atm)] = atmosisa(h_gp(in_atm));
endo.q = 0.5*rho.*endo.vrel.^2;                                    % [Pa]

% Not all the combinations get to the end of the atmosphere, some fall back.
endo.reached = endo.h(end) > h_endo - 1;
end
