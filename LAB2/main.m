%% ASSIGNMENT 2
% Ascent trajectory of the two-stage launcher sized in Assignment 1,
% from lift-off to payload release in a 300 km circular orbit.

clear;
clc;
close all;
format long;

% Constants 
global mu_earth R_earth omega_earth Cd S_ref h_endo
global initMassExo T2 mdot2            % used in the exo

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

%% 3. TUNING OF THE ENDO
% Trial and error with the two parameters of the endo: duration of the vertical
% ascent and kick angle. It takes some time, set to false to skip it.
tune_endo = true;

if tune_endo
    t_vr_try = 8:12;                 % [s]
    chi_try  = 1.6:0.1:3.0;          % [deg]
    burn_try  = nan(numel(t_vr_try), numel(chi_try));   % second stage burn needed to get to 86 km [s]
    q_max_try = burn_try;                               % peak of dynamic pressure [kPa]

    for i = 1:numel(t_vr_try)
        for j = 1:numel(chi_try)
            endo = endoFlight(t_vr_try(i), deg2rad(chi_try(j)), x0, T1_vac, Ae1, mdot1, T2, mdot2, t_max, M0(2));
            if ~endo.reached
                break;               % larger kicks fall back too
            end
            burn_try(i, j)  = endo.t(end) - endo.t(endo.last(3));
            q_max_try(i, j) = max(endo.q)/1e3;
        end
    end

    % 0 means that the first stage is enough, and "no" that the launcher does not
    % get to 86 km even with the second stage.
    fprintf('\n===== TUNING OF THE ENDO =====\n');
    fprintf('Rows: vertical ascent [s], columns: kick angle [deg]\n');
    fprintf('\nSecond stage burn needed to reach 86 km [s]\n');
    fprintf('%6s', ''); fprintf('%6.1f', chi_try); fprintf('\n');
    for i = 1:numel(t_vr_try)
        fprintf('%6.2f%s\n', t_vr_try(i), strrep(sprintf('%6.1f', burn_try(i, :)), 'NaN', ' no'));
    end
    fprintf('\nMaximum dynamic pressure [kPa]\n');
    fprintf('%6s', ''); fprintf('%6.1f', chi_try); fprintf('\n');
    for i = 1:numel(t_vr_try)
        fprintf('%6.2f%s\n', t_vr_try(i), strrep(sprintf('%6.1f', q_max_try(i, :)), 'NaN', ' no'));
    end
end

%% 4. ENDOATMOSPHERIC FLIGHT
% Combination chosen for now, to be reviewed with the propellant used in the exo.
t_vr = 10;                           % [s]
chi  = deg2rad(2.3);                 % [rad]

endo = endoFlight(t_vr, chi, x0, T1_vac, Ae1, mdot1, T2, mdot2, t_max, M0(2));
if ~endo.reached
    error('The launcher does not reach the end of the atmosphere.');
end

% Initial conditions of the exo.
t0_exo      = endo.t(end);                      % [s]
state0      = endo.state(end, 1:6)';            % [m, m/s]
initMassExo = endo.state(end, 7);               % [kg]

[q_max, i_q] = max(endo.q);

fprintf('\n===== ENDOATMOSPHERIC FLIGHT =====\n');
fprintf('Vertical ascent: %.1f s, kick angle: %.2f deg\n', t_vr, rad2deg(chi));
fprintf('%-18s %8s %8s %10s %10s %10s\n', 'End of', 't [s]', 'h [km]', 'vrel [m/s]', 'pitch [deg]', 'm [kg]');
names = {'Vertical ascent', 'First stage burn', 'Separation', 'Endo'};
for k = 1:4
    n = endo.last(k);
    fprintf('%-18s %8.1f %8.2f %10.0f %10.1f %10.0f\n', names{k}, endo.t(n), endo.h(n)/1e3, endo.vrel(n), endo.pitch(n), endo.state(n, 7));
end
fprintf('Maximum dynamic pressure: %.1f kPa at %.1f s\n', q_max/1e3, endo.t(i_q));
fprintf('Propellant left in the second stage: %.0f kg\n', initMassExo - (M0(2) - Mp(2)));
