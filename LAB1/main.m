clear;
clc;
format long;

%% CONSTANTS
g = 9.81;
mu_earth = 3.986004418e14; %m^2/s^2
R_earth = 6378000; %m

%% PARAMETERS

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% NOTA: CUANDO LE METAMOS MAS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% STAGES, HACERLO AÑADIENDO MAS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% COLUMNAS A ESTOS VECTORES


% analysis paramétrico (añadir en siguiente iteración)
% N_stages = 1
% epsilon_vec = linspace(0.08,0.12,4);
% c_vec = 3000;
% h_vec = 250:50:400; %km
% h_vec = h_vec*1000; %m
% r_orbit_vec = R_earth + h_vec;
% v_orbit_vec = sqrt(mu_earth./r_orbit_vec);

% v_losses = 0; %m/s
% DeltaV_vec = v_orbit_vec + v_losses;

N_stages = 2;
epsilon_vec = [0.1,0.13];
Mu = 1500; %kg (payload)
DeltaV_tot = 9700;
Isp_vec = [400, 430];
c_vec = g.*Isp_vec;


[M0_vec, DeltaV_vec, Mp_vec ,Ms_vec] = CalculateDesignProblem(Isp_vec, epsilon_vec, Mu, N_stages, DeltaV_tot);














% parametric analysis
% for c = c_vec
%     for epsilon = epsilon_vec
%         for DeltaV = DeltaV_vec
% 
% 
% 
%     end
% end


