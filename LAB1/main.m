%% ASSIGNMENT 1
% Min GLOM of a two-stage launcher to a 300 km circular VLEO.

clear; 
clc; 
close all;
format long;

%figures
fig_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

%% CONSTANTS
g0       = 9.80665;          
mu_earth = 3.986004418e14;   
R_earth  = 6378e3;           

v_circ = @(h) sqrt(mu_earth ./ (R_earth + h));   % circular velocity at altitude h [m/s]

%% SLIDES EXAMPLE
%DeltaV = 9700 m/s, payload 1500 kg.
g0_slides = 9.81;

val2 = CalculateDesignProblem([400 430], [0.10 0.13], 1500, 2, 9700, g0_slides);
val1 = CalculateDesignProblem(400, 0.08, 1500, 1, 9700, g0_slides);

fprintf('===== VALIDATION WITH SLIDES=====\n');
fprintf('Two stages:   GLOM = %8.0f kg  (slides: 32 986 kg)\n', val2.GLOM);
fprintf('              Mp   = %6.0f / %6.0f kg  (slides: 23 680 / 4 503)\n', val2.Mp);
fprintf('              DV   = %6.0f / %6.0f m/s (slides: 4 966 / 4 735)\n', val2.DeltaV);
fprintf('Single stage: GLOM = %8.0f kg  (slides: 312 315 kg)\n\n', val1.GLOM);

%% 2. BASELINE TWO-STAGE LAUNCHER
h_base      = 300e3;          % orbit altitude [m]
Mu          = 1000;           % payload [kg]
losses_base = 1800;           % gravity + drag + pressure losses [m/s]
Isp_base    = [300 344];      % [s]
eps_base    = [0.075 0.10];   % no units

DV_base = v_circ(h_base) + losses_base;
base    = CalculateDesignProblem(Isp_base, eps_base, Mu, 2, DV_base, g0);

fprintf('===== BASELINE: 2 stages, %.0f km, %.0f kg payload =====\n', h_base/1e3, Mu);
fprintf('v_orbit = %.0f m/s, DeltaV_TOT = %.0f m/s\n', v_circ(h_base), DV_base);
print_stages(base);

%% 3. NUMBER OF STAGES

Isp_N = {300, [300 344], [300 344 344]};
eps_N = {0.075, [0.075 0.10], [0.075 0.10 0.11]};

fprintf('===== NUMBER OF STAGES =====\n');
GLOM_N = zeros(1,3);
for N = 1:3
    r = CalculateDesignProblem(Isp_N{N}, eps_N{N}, Mu, N, DV_base, g0);
    GLOM_N(N) = r.GLOM;
    if r.feasible
        fprintf('N = %d: GLOM = %8.0f kg\n', N, r.GLOM);
        print_stages(r);
    else
        fprintf('N = %d: NOT FEASIBLE. Max DeltaV = %.0f m/s < required %.0f m/s\n\n', ...
                N, r.DeltaV_max, DV_base);
    end
end

new_figure('Number of stages');
bar(2:3, GLOM_N(2:3)/1e3, 0.5);
hold on;
text(1, 3, 'Not feasible', 'HorizontalAlignment','center');
text(2:3, GLOM_N(2:3)/1e3 + 1.5, compose('%.1f t', GLOM_N(2:3)/1e3), ...
     'HorizontalAlignment','center');
ylim([0 1.15*GLOM_N(2)/1e3]);
xlim([0.5 3.5]); xticks(1:3);
xlabel('Number of stages N'); ylabel('GLOM [t]');
title('Minimum GLOM against number of stages'); grid on;
exportgraphics(gcf, fullfile(fig_dir,'number_of_stages.png'), 'Resolution', 300);

%% 4. SENSITIVITY
eps1_vec   = linspace(0.06, 0.09, 31);
eps2_vec   = linspace(0.08, 0.13, 51);
losses_vec = linspace(1500, 2000, 51);

GLOM_eps1   = zeros(size(eps1_vec));
GLOM_eps2   = zeros(size(eps2_vec));
GLOM_losses = zeros(size(losses_vec));

for k = 1:numel(eps1_vec)
    r = CalculateDesignProblem(Isp_base, [eps1_vec(k) eps_base(2)], Mu, 2, DV_base, g0);
    GLOM_eps1(k) = r.GLOM;
end
for k = 1:numel(eps2_vec)
    r = CalculateDesignProblem(Isp_base, [eps_base(1) eps2_vec(k)], Mu, 2, DV_base, g0);
    GLOM_eps2(k) = r.GLOM;
end
for k = 1:numel(losses_vec)
    r = CalculateDesignProblem(Isp_base, eps_base, Mu, 2, v_circ(h_base) + losses_vec(k), g0);
    GLOM_losses(k) = r.GLOM;
end

fprintf('===== SENSITIVITY =====\n');
fprintf('eps1 %.3f -> %.3f : GLOM %6.0f -> %6.0f kg\n', eps1_vec([1 end]), GLOM_eps1([1 end]));
fprintf('eps2 %.3f -> %.3f : GLOM %6.0f -> %6.0f kg\n', eps2_vec([1 end]), GLOM_eps2([1 end]));
fprintf('loss %4.0f -> %4.0f : GLOM %6.0f -> %6.0f kg\n\n', losses_vec([1 end]), GLOM_losses([1 end]));

f = new_figure('Sensitivity');
f.Position(3:4) = [900 350];
subplot(1,2,1);
plot(eps1_vec, GLOM_eps1/1e3, 'LineWidth', 1.5); hold on;
plot(eps2_vec, GLOM_eps2/1e3, 'LineWidth', 1.5);
plot(eps_base, [base.GLOM base.GLOM]/1e3, 'ko', 'MarkerFaceColor', 'k');
xlabel('Structural coefficient \epsilon [-]'); ylabel('GLOM [t]');
legend('\epsilon_1 varied', '\epsilon_2 varied', 'Baseline', 'Location', 'northwest');
title('Structural coefficients'); grid on;

subplot(1,2,2);
plot(losses_vec/1e3, GLOM_losses/1e3, 'LineWidth', 1.5); hold on;
plot(losses_base/1e3, base.GLOM/1e3, 'ko', 'MarkerFaceColor', 'k');
xlabel('Ascent losses [km/s]'); ylabel('GLOM [t]');
title('Losses'); grid on;
exportgraphics(gcf, fullfile(fig_dir,'sensitivity.png'), 'Resolution', 300);
%% 4b. EXTRA STRUCTURAL MASS IN EACH STAGE
% Same extra kilograms dm in stage 1 or in stage 2, with the payload fixed.
% The extra mass is dead weight, so it acts like payload for its own stage:
%   stage 1: GLOM = (M02 + dm)/lambda1
%   stage 2: GLOM = (Mu  + dm)/(lambda1*lambda2)
% The mass ratios (Delta-V split) are kept at the baseline optimum.
dm_vec   = linspace(0, 200, 41);    % [kg]
GLOM_dm1 = (base.M0(2) + dm_vec) / base.lambda(1);
GLOM_dm2 = (Mu + dm_vec) / prod(base.lambda);

fprintf('===== EXTRA STRUCTURAL MASS =====\n');
fprintf('+1 kg in stage 1: GLOM +%.1f kg\n',   1/base.lambda(1));
fprintf('+1 kg in stage 2: GLOM +%.1f kg\n\n', 1/prod(base.lambda));

new_figure('Extra structural mass');
plot(dm_vec, GLOM_dm1/1e3, 'LineWidth', 1.5); hold on;
plot(dm_vec, GLOM_dm2/1e3, 'LineWidth', 1.5);
plot(0, base.GLOM/1e3, 'ko', 'MarkerFaceColor', 'k');
xlabel('Extra structural mass [kg]'); ylabel('GLOM [t]');
legend('Added to stage 1', 'Added to stage 2', 'Baseline', 'Location', 'northwest');
title(sprintf('Extra structural mass, payload = %.0f kg', Mu)); grid on;
exportgraphics(gcf, fullfile(fig_dir,'extra_structural_mass.png'), 'Resolution', 300);


%% 5. PAYLOAD AGAINST ALTITUDE

% The model DeltaV = v_circ + losses does not include the energy
% needed to climb, so it would make higher orbits look easier. Here the
% DV change with altitude is taken from the energy-equivalent velocity
% v_E(h) = sqrt(2*mu/R - mu/(R+h)), keeping the baseline value at 300 km.
v_E = @(h) sqrt(2*mu_earth/R_earth - mu_earth ./ (R_earth + h));

h_vec      = (200:10:600) * 1e3;    % [m]
losses_set = [1500 1800 2000];      % [m/s]
payload    = zeros(numel(losses_set), numel(h_vec));

for j = 1:numel(losses_set)
    DV_300 = v_circ(h_base) + losses_set(j);       % Delta-V at 300 km
    for k = 1:numel(h_vec)
        DV_h = DV_300 + v_E(h_vec(k)) - v_E(h_base);
        % M0 = Mu/lambda_tot, and lambda_tot does not depend on Mu. So, solving with
        % Mu = 1 kg gives M0/Mu, and payload(h) = GLOM_base / (M0/Mu).
        r = CalculateDesignProblem(Isp_base, eps_base, 1, 2, DV_h, g0);
        payload(j,k) = base.GLOM / r.GLOM;
    end
end

fprintf('===== PAYLOAD AGAINST ALTITUDE (GLOM fixed at %.0f kg) =====\n', base.GLOM);
for j = 1:numel(losses_set)
    fprintf('losses %.1f km/s: %4.0f kg at 200 km, %4.0f kg at 300 km, %4.0f kg at 600 km\n', ...
            losses_set(j)/1e3, payload(j,1), payload(j,h_vec==300e3), payload(j,end));
end

new_figure('Payload against altitude');
plot(h_vec/1e3, payload, 'LineWidth', 1.5); hold on;
xline(450, '--', 'VLEO limit', 'HandleVisibility', 'off');
plot(h_base/1e3, Mu, 'ko', 'MarkerFaceColor', 'k');
xlabel('Circular orbit altitude [km]'); ylabel('Payload mass [kg]');
legend('Losses 1.5 km/s', 'Losses 1.8 km/s', 'Losses 2.0 km/s', 'Baseline', ...
       'Location', 'northeast');
title(sprintf('Payload capacity for GLOM = %.1f t', base.GLOM/1e3)); grid on;
exportgraphics(gcf, fullfile(fig_dir,'payload_vs_altitude.png'), 'Resolution', 300);


%% funciones
function f = new_figure(name)
    f = figure('Name', name);
    try
        theme(f, 'light');
    catch
    end
end

% table with results
function print_stages(r)
    if ~r.isMinimum
        fprintf('WARNING: minimum check (eq. 8) failed\n');
    end
    fprintf('Stage   Lambda   lambda    DV [m/s]   M0 [kg]    Mp [kg]   Ms [kg]\n');
    for k = 1:numel(r.M0)
        fprintf('%3d   %7.3f  %7.4f   %8.0f  %9.0f  %9.0f  %8.0f\n', k, ...
                r.Lambda(k), r.lambda(k), r.DeltaV(k), r.M0(k), r.Mp(k), r.Ms(k));
    end
    fprintf('GLOM = %.0f kg\n\n', r.GLOM);
end