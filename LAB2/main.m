%% ASSIGNMENT 2
% Ascent trajectory of the two-stage launcher sized in Assignment 1,
% from lift-off to payload release in a 300 km circular orbit.

clear;
clc;
close all;
format long;

% Constants 
global mu_earth R_earth omega_earth Cd S_ref h_endo

%% 1. DATA
g0          = 9.80665;               % [m/s^2]
mu_earth    = 3.986004418e14;        % [m^3/s^2]
R_earth     = 6378e3;                % [m]
omega_earth = [0; 0; 7.2921e-5];     % [rad/s] (The z axis of the inertial frame is the rotation axis of the Earth.)

% drag coefficient and reference area.
Cd    = 0.3;                         % [-]
S_ref = pi*2.2^2/4;                  % [m^2]


% Launcher from Assignment 1. 
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'LAB1'));
h_orbit = 300e3;                     % [m]
m_pay   = 1000;                      % [kg]
losses  = 1800;                      % [m/s]
Isp     = [300 344];                 % [s]
epsilon = [0.075 0.10];              % [-]

DeltaV_tot = sqrt(mu_earth/(R_earth + h_orbit)) + losses;
sizing     = CalculateDesignProblem(Isp, epsilon, m_pay, 2, DeltaV_tot, g0); % recalculated to not need to run assig.1 manually
M0 = sizing.M0;                      % mass at the ignition of each stage [kg]
Mp = sizing.Mp;                      % propellant of each stage [kg]
Ms = sizing.Ms;                      % structure of each stage [kg]

% First stage: nine Aquila engines with the thrust at sea level. Thrust
% changes with altitude.
Isp1_sl  = 284;                      % [s] sea level nozzle values
Isp1_vac = 315;                      % [s] sea level nozzle value (at vacuum)
p_sl     = 101325;                   % [Pa]
T1_sl    = 9*75e3;                   % [N]
mdot1    = T1_sl/(Isp1_sl*g0);       % [kg/s]
T1_vac   = mdot1*Isp1_vac*g0;        % [N]
Ae1      = (T1_vac - T1_sl)/p_sl;    % exit area of the nine nozzles [m^2]

% Second stage: one Aquila with the vacuum nozzle and constant thrust (no atm pressure).
Isp2  = Isp(2);                      % [s]
T2    = 95e3;                        % [N]
mdot2 = T2/(Isp2*g0);                % [kg/s]

% Time needed to use all the propellant of each stage.
t_max = [Mp(1)/mdot1, Mp(2)/mdot2];  % [s]


fprintf('===== DATA =====\n');
fprintf('Stage   M0 [kg]   Mp [kg]   Ms [kg]   mdot [kg/s]   t_max [s]\n');
mdot = [mdot1, mdot2];
for k = 1:2
    fprintf('%3d   %9.0f %9.0f %9.0f %13.1f %11.1f\n', ...
            k, M0(k), Mp(k), Ms(k), mdot(k), t_max(k));
end
fprintf('\nStage 1 thrust: %.0f kN at sea level, %.0f kN in vacuum\n', T1_sl/1e3, T1_vac/1e3);
fprintf('Stage 1 exit area: %.2f m^2\n', Ae1);
fprintf('Stage 2 thrust: %.0f kN\n', T2/1e3);
fprintf('Lift-off T/W: %.2f\n', T1_sl/(M0(1)*g0));

%% 2. INITIAL CONDITIONS
% starts on the pad in Kourou. 
lat = deg2rad(5.26);                 % [rad]

r0 = R_earth*[cos(lat); 0; sin(lat)];   % [m]
v0 = cross(omega_earth, r0);            % [m/s] initial velocity is that of the earth
m0 = M0(1);                             % [kg]
x0 = [r0; v0; m0];

% Relative velocity, the one used for the drag and the thrust direction.
% It has to be zero on the pad.
vrel0 = v0 - cross(omega_earth, r0);    % [m/s]

fprintf('\n===== INITIAL CONDITIONS =====\n');
fprintf('r0 = [%.1f  %.1f  %.1f] km\n', r0/1e3);
fprintf('v0 = [%.2f  %.2f  %.2f] m/s\n', v0);
fprintf('m0 = %.0f kg\n', m0);
fprintf('Inertial speed: %.1f m/s, relative speed: %.1f m/s\n', norm(v0), norm(vrel0));

%% 3. VERTICAL ASCENT
% straight up before the kick. 
t_vr    = 10;                        % [s]
options = odeset('RelTol', 1e-8, 'AbsTol', 1e-6);

phase = 1;
[t1, state1] = ode45(@endoDeriv, [0 t_vr], x0, options, T1_vac, Ae1, mdot1, phase);

% State at the end of the vertical rise (vr), where the kick is applied.
r_vr    = state1(end, 1:3)';                    % [m]
v_vr    = state1(end, 4:6)';                    % [m/s]
m_vr    = state1(end, 7);                       % [kg]
vrel_vr = v_vr - cross(omega_earth, r_vr);      % [m/s]

% The relative velocity should still be radial (pitch of 90 deg).
pitch_vr = asind(dot(vrel_vr, r_vr)/(norm(vrel_vr)*norm(r_vr)));   % [deg]

fprintf('\n===== VERTICAL ASCENT =====\n');
fprintf('Duration: %.1f s\n', t_vr);
fprintf('Altitude: %.1f m\n', norm(r_vr) - R_earth);
fprintf('Relative speed: %.1f m/s, pitch: %.2f deg\n', norm(vrel_vr), pitch_vr);
fprintf('Mass: %.0f kg\n', m_vr);

%% 4. KICK AND GRAVITY TURN
% pitch over assumed instantaneous: the relative velocity keeps its
% value and turns the kick angle towards the East.
chi = deg2rad(2.3);                  % [rad]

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

%state at the burnout of the first stage.
r_bo    = state2(end, 1:3)';                    % [m]
v_bo    = state2(end, 4:6)';                    % [m/s]
m_bo    = state2(end, 7);                       % [kg]
vrel_bo = v_bo - cross(omega_earth, r_bo);      % [m/s]
pitch_bo = asind(dot(vrel_bo, r_bo)/(norm(vrel_bo)*norm(r_bo)));   % [deg]

fprintf('\n===== GRAVITY TURN =====\n');
fprintf('Kick angle: %.2f deg\n', rad2deg(chi));
fprintf('Burnout time: %.1f s\n', t2(end));
fprintf('Altitude: %.1f km\n', (norm(r_bo) - R_earth)/1e3);
fprintf('Relative speed: %.0f m/s, pitch: %.1f deg\n', norm(vrel_bo), pitch_bo);
fprintf('Mass: %.0f kg\n', m_bo);

%% 5. STAGE SEPARATION AND END OF THE ENDO
% thrust and mass flow are zero during the separation, since thrusters are off

t_sep = 5;    % [s]
[t3, state3] = ode45(@endoDeriv, t_max(1) + [0 t_sep], state2(end,:)', options, 0, 0, 0, phase); % same propagator but thruster with zero thrust and consumption

% The first stage is dropped, (same position and velocity,  mass of only the second stage.)
state_sep = [state3(end, 1:6)'; M0(2)];
h_sep     = norm(state_sep(1:3)) - R_earth;     % [m]

% Set endo end to that where the atmosphere model does (86 km)
% If the first stage did not get there, the second stage needs to finsh the
% gravity turn in the endospheric region before going to the exo part.


h_endo = R_earth*84852/(R_earth - 84852);       % [m]

if h_sep < h_endo
    options_end = odeset(options, 'Events', @endoEvent);
    [t4, state4, t_end] = ode45(@endoDeriv, t3(end) + [0 t_max(2)], state_sep, options_end, T2, 0, mdot2, phase);
    if isempty(t_end)
        error('The launcher does not reach the end of the atmosphere.');
    end
else
    t4     = t3(end);
    state4 = state_sep';
end

% Initial conditions of the exo.
t0_exo      = t4(end);                          % [s]
state0      = state4(end, 1:6)';                % [m, m/s]
initMassExo = state4(end, 7);                   % [kg]
vrel_exo    = state0(4:6) - cross(omega_earth, state0(1:3));   % [m/s]
pitch_exo   = asind(dot(vrel_exo, state0(1:3))/(norm(vrel_exo)*norm(state0(1:3))));   % [deg]

fprintf('\n===== SEPARATION AND END OF THE ENDO =====\n');
fprintf('Altitude after the separation: %.1f km\n', h_sep/1e3);
fprintf('Second stage burn in the endo: %.1f s\n', t4(end) - t4(1));
fprintf('End of the endo: %.1f s, %.1f km\n', t0_exo, (norm(state0(1:3)) - R_earth)/1e3);
fprintf('Relative speed: %.0f m/s, inertial speed: %.0f m/s, pitch: %.1f deg\n', norm(vrel_exo), norm(state0(4:6)), pitch_exo);
fprintf('Mass: %.0f kg, propellant left: %.0f kg\n', initMassExo, initMassExo - (M0(2) - Mp(2)));
