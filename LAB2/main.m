%% ASSIGNMENT 2
% Ascent trajectory of the two-stage launcher sized in Assignment 1,
% from lift-off to payload release in a 300 km circular orbit.

clear;
clc;
close all;
format long;

% Constants 
global mu_earth R_earth omega_earth Cd S_ref h_endo
global initMassExo T2 mdot2 state0 h_orbit            % used in the exo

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

% Maximum dynamic pressure allowed: 54 kPa of a similar launcher (Federici et
% al., AAS 19-424) with the yield factor of 1.1 of ECSS-E-ST-32-10C.
q_limit = 54e3/1.1;                 % [Pa]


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

%% 3. OPTIMISATION OF THE ENDO
% Y = [vertical ascent (s); kick angle (deg)] that uses the least propellant
% without going over q_limit. Each try needs the best exo from that endo
endoSim = @(Y) endoFlight(Y(1), deg2rad(Y(2)), x0, T1_vac, Ae1, mdot1, T2, mdot2, t_max, M0(2));

Yguess = [11; 2];                  % it is below the pressure limit

options = optimset('Display', 'final', 'TolX', 1e-2, 'TolFun', 1e-2);
[Yopt, ~, exitflag] = fminsearch(@(Y) endoObjFun(Y, endoSim, t_max(2), q_limit), Yguess, options);
if exitflag <= 0
    error('fminsearch does not find a solution for the endo.');
end

%% 4. ENDOATMOSPHERIC FLIGHT
% fminsearch only gives the best vertical ascent and kick angle, not the
% trajectory, so the endo and the exo are run once more with them.
t_vr = Yopt(1);                      % [s]
chi  = deg2rad(Yopt(2));             % [rad]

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
fprintf('Maximum dynamic pressure: %.2f kPa at %.1f s, limit %.2f kPa\n', q_max/1e3, endo.t(i_q), q_limit/1e3);
fprintf('Propellant left in the second stage: %.0f kg\n', initMassExo - (M0(2) - Mp(2)));

%% 5. OPTIMISATION OF THE EXO
t_left = (initMassExo - (M0(2) - Mp(2)))/mdot2;      % burn time left in the second stage [s]

[Xopt, t_burn_tot, exitflag] = exoOptim(t_left);
if exitflag <= 0
    error('fmincon does not find a solution for the exo.');
end

t_burn1 = Xopt(1);                                   % [s]
t_burn2 = t_burn_tot - t_burn1;                      % [s]
[c, ceq] = exoConFun(Xopt);

fprintf('\n===== OPTIMISATION OF THE EXO =====\n');
fprintf('First burn: %.1f s, second burn: %.1f s, available: %.1f s\n', t_burn1, t_burn2, t_left);
fprintf('Error in the apoapsis: %.3f m\n', abs(ceq)*1e6);
fprintf('Lowest altitude of the coasting: %.1f km\n', (h_endo - c*1e6)/1e3);
fprintf('Propellant left after the second burn: %.1f kg\n', mdot2*(t_left - t_burn_tot));

%% 6. EXOATMOSPHERIC FLIGHT
% First burn, integrated again with the solution of fmincon.
options = odeset('RelTol', 1e-8, 'AbsTol', 1e-6);
[t_b1, state_b1] = ode45(@exoFlightDeriv, [0 t_burn1], [state0; Xopt(2:7)], options);
m_b1 = initMassExo - mdot2*t_b1;                     % [kg]

%coasting upp to apoapsis
r_b1 = state_b1(end, 1:3)';                          % [m]
v_b1 = state_b1(end, 4:6)';                          % [m/s]
a_b1 = KeplerianElementsFromPosVel(r_b1, v_b1);      % [m]
T_orbit = 2*pi*sqrt(a_b1^3/mu_earth);                % [s]

options = odeset('RelTol', 1e-8, 'AbsTol', 1e-6, 'Events', @coastEvent);
[t_c, state_c] = ode45(@coastDeriv, [0 T_orbit], [r_b1; v_b1], options);

% Second burn to circular orbit
r_f = state_c(end, 1:3)';                            % [m]
v_a = state_c(end, 4:6)';                            % [m/s] just before the burn
v_f = sqrt(mu_earth/norm(r_f))*v_a/norm(v_a);        % [m/s]
DeltaV_circ = norm(v_f - v_a);                       % [m/s]
m_f = m_b1(end)*exp(-DeltaV_circ/(Isp2*g0));         % [kg]

% final orbit
[a_f, e_f] = KeplerianElementsFromPosVel(r_f, v_f);
h_f   = cross(r_f, v_f);
inc_f = acosd(h_f(3)/norm(h_f));                     % [deg]

fprintf('\n===== EXOATMOSPHERIC FLIGHT =====\n');
fprintf('%-18s %8s %8s %10s %10s\n', 'End of', 't [s]', 'h [km]', 'v [m/s]', 'm [kg]');
fprintf('%-18s %8.1f %8.2f %10.1f %10.1f\n', 'Endo', t0_exo, (norm(state0(1:3)) - R_earth)/1e3, norm(state0(4:6)), initMassExo);
fprintf('%-18s %8.1f %8.2f %10.1f %10.1f\n', 'First burn', t0_exo + t_burn1, (norm(r_b1) - R_earth)/1e3, norm(v_b1), m_b1(end));
fprintf('%-18s %8.1f %8.2f %10.1f %10.1f\n', 'Coasting', t0_exo + t_burn1 + t_c(end), (norm(r_f) - R_earth)/1e3, norm(v_a), m_b1(end));
fprintf('%-18s %8.1f %8.2f %10.1f %10.1f\n', 'Circularisation', t0_exo + t_burn1 + t_c(end), (norm(r_f) - R_earth)/1e3, norm(v_f), m_f);
fprintf('Circularisation DeltaV: %.1f m/s\n', DeltaV_circ);
fprintf('Final orbit: %.2f km, e = %.1e, i = %.2f deg\n', (a_f - R_earth)/1e3, e_f, inc_f);
fprintf('Mass in orbit: %.1f kg = payload %.0f + structure %.1f + propellant left %.1f\n', m_f, m_pay, Ms(2), m_f - m_pay - Ms(2));

%% 7. LOSSES
% DeltaV given by the engines and all dv losses

% all trajectory until the apoapsis, before 2 burn.
t_all  = [endo.t; t0_exo + t_b1; t0_exo + t_burn1 + t_c];            % [s] all trajectory time
rv_all = [endo.state(:, 1:6); state_b1(:, 1:6); state_c]';
r_all  = rv_all(1:3, :);                                             % [m]
m_all  = [endo.state(:, 7); m_b1; m_b1(end)*ones(size(t_c))]';       % [kg]
W      = repmat(omega_earth, 1, numel(t_all));
v_all  = rv_all(4:6, :) - cross(W, r_all);                           % [m/s] relative


v_hat = v_all./max(vecnorm(v_all), 1e-6);            % velocity direction on all trajectory, the speed is zero on the pad, avoid dividing by zero

% THRUST of each part
n1 = 1:endo.last(2);                                 % first stage
n2 = endo.last(3)+1:numel(endo.t) + numel(t_b1);     % second stage, first burn

h_gp = R_earth*endo.h(n1)./(R_earth + endo.h(n1));   % [m]
pa   = zeros(size(h_gp));
in_atm = h_gp < 84852;
[~, ~, pa(in_atm)] = atmosisa(h_gp(in_atm));
T_all     = zeros(1, numel(t_all));                  % [N]
T_all(n1) = T1_vac - pa*Ae1;
T_all(n2) = T2;

g_all = mu_earth*r_all./vecnorm(r_all).^3;                                % [m/s^2]
loss_gravity = trapz(t_all, dot(g_all, v_hat));                           % [m/s]
loss_drag    = trapz(endo.t, endo.q*S_ref*Cd./endo.state(:, 7));          % [m/s]
loss_tot     = loss_gravity + loss_drag;                                  % [m/s]

DeltaV_engines = trapz(t_all, T_all./m_all) + DeltaV_circ;                % [m/s]

% The orbital velocity is inertial, so the rotation of the Earth helps.
vrel_f   = norm(v_f - cross(omega_earth, r_f));                           % [m/s]
rotation = norm(v_f) - vrel_f;                                            % [m/s]
balance  = DeltaV_engines - (norm(v_f) + loss_tot - rotation);            % [m/s] close to zero

DeltaV_left = Isp2*g0*log(m_f/(m_pay + Ms(2)));                           % [m/s]

fprintf('\n===== LOSSES =====\n');
fprintf('Gravity:  %7.1f m/s\n', loss_gravity);
fprintf('Drag:     %7.1f m/s\n', loss_drag);
fprintf('Total:    %7.1f m/s, assumed in Assignment 1: %.0f m/s\n', loss_tot, losses);
fprintf('Gained from the rotation of the Earth: %.1f m/s\n', rotation);
fprintf('DeltaV of the engines: %.1f m/s = %.1f orbit + %.1f losses - %.1f rotation\n', DeltaV_engines, norm(v_f), loss_tot, rotation);
fprintf('Error of the balance: %.2f m/s\n', balance);
fprintf('DeltaV left in the second stage: %.1f m/s\n', DeltaV_left);

%% 8. TABLE OF THE TRAJECTORY
% Time, position, velocity and mass of the whole flight, in the inertial frame.
trajectory = [t_all, r_all', rv_all(4:6, :)', m_all'];

events = {'Lift-off', 'Kick', 'Maximum q', 'First stage burnout', 'Separation', ...
          'End of the endo', 'End of the first burn', 'Apoapsis'};
rows   = [1, endo.last(1), i_q, endo.last(2), endo.last(3) + 1, endo.last(4), n2(end), numel(t_all)];

table_events = trajectory(rows, :);
table_events(end+1, :) = [t_all(end), r_f', v_f', m_f];              % after the second burn
events{end+1} = 'Final orbit';

fprintf('\n===== TRAJECTORY =====\n');
fprintf('%-22s %8s %8s %9s %9s %9s %9s %9s\n', '', 't [s]', 'h [km]', 'x [km]', 'y [km]', 'z [km]', 'v [m/s]', 'm [kg]');
for k = 1:numel(events)
    r_k = table_events(k, 2:4);
    fprintf('%-22s %8.1f %8.2f %9.1f %9.1f %9.1f %9.1f %9.1f\n', events{k}, table_events(k, 1), ...
            (norm(r_k) - R_earth)/1e3, r_k/1e3, norm(table_events(k, 5:7)), table_events(k, 8));
end

%% 9. PLOTS OF THE TRAJECTORY
fig_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end
blue = [0.05 0.25 0.55];
red  = [0.80 0.15 0.15];
grey = [0.55 0.55 0.55];

% Burnout of the first stage, end of the endo and end of the first burn.
t_marks = [endo.t(endo.last(2)), t0_exo, t0_exo + t_burn1];          % [s]

% Altitude, velocity and mass. The coasting is much longer than the rest, so it
% has its own time scale on the right.
t_plot = [t_all; t_all(end)];
y_plot = {[vecnorm(r_all) - R_earth, norm(r_f) - R_earth]/1e3, ...
          [vecnorm(rv_all(4:6, :)), norm(v_f)]/1e3, [m_all, m_f]/1e3};
y_name = {'Altitude [km]', 'Velocity [km/s]', 'Mass [t]'};

new_figure('Altitude, velocity and mass', [760 640]);
layout = tiledlayout(3, 5, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:3
    y_lim = [0, 1.08*max(y_plot{k})];

    nexttile([1 3]);
    plot(t_plot, y_plot{k}, 'Color', blue, 'LineWidth', 1.8); hold on;
    xline(t_marks, '--', 'Color', grey);
    xlim([0 340]); ylim(y_lim); grid on;
    ylabel(y_name{k});
    if k == 1
        title('Powered flight', 'FontWeight', 'normal');
        text(t_marks - 5, 0.97*y_lim(2)*[1 1 1], {'First stage burnout', 'End of the endo', 'End of the first burn'}, ...
             'Rotation', 90, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'FontSize', 8);
    end

    nexttile([1 2]);
    plot(t_plot, y_plot{k}, 'Color', blue, 'LineWidth', 1.8);
    xlim([340 1.02*t_all(end)]); ylim(y_lim); yticklabels({}); grid on;
    if k == 1, title('Coasting and circularisation', 'FontWeight', 'normal'); end
end
xlabel(layout, 'Time [s]');
exportgraphics(gcf, fullfile(fig_dir, 'altitude_velocity_mass.png'), 'Resolution', 300);

% Pitch of the thrust, 90 deg is vertical. In the exo it is the direction of pv.
u_exo     = state_b1(:, 10:12)'./vecnorm(state_b1(:, 10:12)');
pitch_exo = asind(dot(u_exo, r_all(:, numel(endo.t) + (1:numel(t_b1)))./vecnorm(state_b1(:, 1:3)')));  % [deg]
pitch_end = endo.pitch;
pitch_end(1:endo.last(1)) = 90;                      % vertical ascent
pitch_end(endo.last(2)+1:endo.last(3)) = NaN;        % no thrust in the separation

new_figure('Pitch', [760 400]);
plot([endo.t; t0_exo + t_b1], [pitch_end; pitch_exo'], 'Color', blue, 'LineWidth', 1.8); hold on;
xline(t_marks(1:2), '--', {'First stage burnout', 'End of the endo'}, 'Color', grey, 'FontSize', 8);
xlim([0 340]); ylim([0 95]); grid on;
xlabel('Time [s]'); ylabel('Pitch of the thrust [deg]');
exportgraphics(gcf, fullfile(fig_dir, 'pitch.png'), 'Resolution', 300);

% Dynamic pressure of the endo.
new_figure('Dynamic pressure', [760 400]);
plot(endo.t, endo.q/1e3, 'Color', blue, 'LineWidth', 1.8); hold on;
plot(endo.t(i_q), q_max/1e3, 'o', 'MarkerSize', 7, 'MarkerFaceColor', blue, 'MarkerEdgeColor', 'w');
yline(q_limit/1e3, '--', sprintf('Limit: %.1f kPa', q_limit/1e3), 'Color', red, 'LineWidth', 1.5);
text(endo.t(i_q) + 14, q_max/1e3 - 2, sprintf('Maximum at %.0f s, %.1f km', endo.t(i_q), endo.h(i_q)/1e3));
xlim([0 endo.t(end)]); ylim([0 55]); grid on;
xlabel('Time [s]'); ylabel('Dynamic pressure [kPa]');
exportgraphics(gcf, fullfile(fig_dir, 'dynamic_pressure.png'), 'Resolution', 300);

% Altitude and relative velocity, with the velocity that gives the limit of q.
h_lim = linspace(0, 40e3, 200);                      % [m]
[~, ~, ~, rho_lim] = atmosisa(R_earth*h_lim./(R_earth + h_lim));
v_lim = sqrt(2*q_limit./rho_lim);                    % [m/s]

new_figure('Altitude and velocity', [760 480]);
n_sep = endo.last(3);
h1 = plot(endo.vrel(1:n_sep), endo.h(1:n_sep)/1e3, 'Color', blue, 'LineWidth', 1.8); hold on;
h2 = plot(v_lim, h_lim/1e3, '--', 'Color', red, 'LineWidth', 1.5);
h3 = plot(endo.vrel(i_q), endo.h(i_q)/1e3, 'o', 'MarkerSize', 7, 'MarkerFaceColor', blue, 'MarkerEdgeColor', 'w');
text(2300, 12, sprintf('q > %.1f kPa', q_limit/1e3), 'Color', red);
xlim([0 4000]); ylim([0 70]); grid on;
xlabel('Relative velocity [m/s]'); ylabel('Altitude [km]');
legend([h1 h2 h3], {'Trajectory until the separation', 'Limit of dynamic pressure', 'Maximum dynamic pressure'}, 'Location', 'northwest');
exportgraphics(gcf, fullfile(fig_dir, 'altitude_vs_velocity.png'), 'Resolution', 300);

%% 10. MAP OF THE VERTICAL ASCENT AND THE KICK
% Propellant left for each pair of values, each one with its best exo. It
% takes around 5 minutes, set to false to skip it.
plot_map = false;

if plot_map
    t_vr_map = 8:0.5:12;                                % [s]
    n_chi    = 15;                                      % kicks for each vertical ascent
    chi_map  = nan(numel(t_vr_map), n_chi);             % [deg]
    left_map = chi_map;                                 % propellant left [kg]
    q_map    = chi_map;                                 % maximum dynamic pressure [kPa]

    for i = 1:numel(t_vr_map)
        % Largest kick that gets to 86 km, by bisection. The map ends there.
        chi_ok   = 1.4;
        chi_fall = 4;
        while chi_fall - chi_ok > 1e-3
            chi_mid  = (chi_ok + chi_fall)/2;
            endo_map = endoSim([t_vr_map(i); chi_mid]);
            if endo_map.reached
                chi_ok = chi_mid;
            else
                chi_fall = chi_mid;
            end
        end
        chi_map(i, :) = linspace(1.4, chi_ok, n_chi);

        for j = 1:n_chi
            endo_map = endoSim([t_vr_map(i); chi_map(i, j)]);
            q_map(i, j) = max(endo_map.q)/1e3;

            % without the penalty, to also see what is over the limit
            t_burn = endoObjFun([t_vr_map(i); chi_map(i, j)], endoSim, t_max(2), Inf);
            if t_burn < 2*t_max(2)
                left_map(i, j) = mdot2*(t_max(2) - t_burn);
            end
        end
    end

    new_figure('Map of the endo', [760 480]);
    contourf(chi_map, repmat(t_vr_map', 1, n_chi), left_map, 0:50:600, 'LineColor', 'w'); hold on;
    clim([0 600]);
    colormap(interp1([0 1], [0.93 0.96 1; blue], linspace(0, 1, 64)));
    cb = colorbar; cb.Label.String = 'Propellant left [kg]';

    % Kick that gives the maximum pressure allowed for each vertical ascent.
    chi_limit = nan(size(t_vr_map));                    % [deg]
    for i = 1:numel(t_vr_map)
        chi_limit(i) = interp1(q_map(i, :), chi_map(i, :), q_limit/1e3);
    end
    hq = plot(chi_limit, t_vr_map, 'Color', red, 'LineWidth', 2);
    ho = plot(Yopt(2), Yopt(1), 'p', 'MarkerSize', 15, 'MarkerFaceColor', [1 0.75 0], 'MarkerEdgeColor', 'k');
    text(3.05, 9.3, 'Falls back before 86 km', 'HorizontalAlignment', 'center');
    text(1.43, 11.7, {'Not enough', 'propellant'});
    xlabel('Kick angle [deg]'); ylabel('Vertical ascent [s]');
    legend([hq ho], {sprintf('Maximum q = %.1f kPa', q_limit/1e3), 'Optimum'}, 'Location', 'southoutside', 'Orientation', 'horizontal');
    grid on; box on;
    exportgraphics(gcf, fullfile(fig_dir, 'endo_map.png'), 'Resolution', 300);
end

%% FUNCTIONS
function new_figure(name, siz)
    f = figure('Name', name, 'Position', [100 100 siz]);
    theme(f, 'light');
end
