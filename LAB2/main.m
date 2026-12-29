%% ASSIGNMENT 2
% Ascent trajectory of the two-stage launcher sized in Assignment 1,
% from lift-off to payload release in a 300 km circular orbit.

clear;
clc;
close all;
format long;

% Constants needed inside the derivative functions. Everything that changes
% from one phase to another is passed as an input instead.
global mu_earth R_earth omega_earth Cd S_ref

%% 1. DATA
% Physical constants, the same ones used in Assignment 1. The z axis of the
% inertial frame is the rotation axis of the Earth.
g0          = 9.80665;               % [m/s^2]
mu_earth    = 3.986004418e14;        % [m^3/s^2]
R_earth     = 6378e3;                % [m]
omega_earth = [0; 0; 7.2921e-5];     % [rad/s]

% Launcher from Assignment 1. The staging function is called again instead of
% copying the masses, so if the losses turn out to be too low we only have to
% change them here and run everything again.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'LAB1'));
h_orbit = 300e3;                     % [m]
m_pay   = 1000;                      % [kg]
losses  = 1800;                      % [m/s]
Isp     = [300 344];                 % [s]
epsilon = [0.075 0.10];              % [-]

DeltaV_tot = sqrt(mu_earth/(R_earth + h_orbit)) + losses;
sizing     = CalculateDesignProblem(Isp, epsilon, m_pay, 2, DeltaV_tot, g0);
M0 = sizing.M0;                      % mass at the ignition of each stage [kg]
Mp = sizing.Mp;                      % propellant of each stage [kg]
Ms = sizing.Ms;                      % structure of each stage [kg]

% Thrust of a real engine of this size: nine Aquila engines at sea level in
% the first stage and one in vacuum in the second. It is taken as constant,
% and the mass flow comes from T = mdot*Isp*g0.
Thrust = [9*75e3, 95e3];             % [N]
mdot   = Thrust ./ (Isp*g0);         % [kg/s]
t_max  = Mp ./ mdot;                 % time to use all the propellant [s]

% Aerodynamics: drag coefficient and reference area (2.2 m diameter). The
% density comes from the standard atmosphere (atmosisa) in the derivatives.
Cd    = 0.3;                         % [-]
S_ref = pi*2.2^2/4;                  % [m^2]

fprintf('===== DATA =====\n');
fprintf('Stage   M0 [kg]   Mp [kg]   Ms [kg]   T [kN]   mdot [kg/s]   t_max [s]   T/W\n');
for k = 1:2
    fprintf('%3d   %9.0f %9.0f %9.0f %8.0f %13.1f %11.1f %5.2f\n', k, M0(k), ...
            Mp(k), Ms(k), Thrust(k)/1e3, mdot(k), t_max(k), Thrust(k)/(M0(k)*g0));
end
