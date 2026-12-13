function res = CalculateDesignProblem(Isp_vec, epsilon_vec, Mu, N_stages, DeltaV_tot, g0)
% CALCULATEDESIGNPROBLEM  Staging design problem: minimum GLOM for N stages.
%
% Inputs (one value per stage in the vectors, stage 1 = bottom stage):
%   Isp_vec     specific impulse of each stage [s]
%   epsilon_vec structural coefficient of each stage, Ms/(Ms+Mp) [-]
%   Mu          payload mass [kg]
%   N_stages    number of stages
%   DeltaV_tot  mission Delta-V, including losses [m/s]
%   g0          gravity constant used for c = Isp*g0 [m/s^2]
%
% Output: structure "res" with
%   res.feasible   true if the mission can be done with these stages
%   res.isMinimum  true if the second-derivative check (eq. 8) passes
%   res.GLOM       gross lift-off mass [kg]
%   res.M0         mass of each sub-rocket at ignition [kg]
%   res.Mp, res.Ms propellant and structural mass of each stage [kg]
%   res.Lambda     mass ratio of each stage
%   res.lambda     payload ratio of each stage
%   res.DeltaV     Delta-V provided by each stage [m/s]
%   res.DeltaV_max largest Delta-V these stages could ever give [m/s]
%
% Equation numbers refer to Section 3 of the report.

    c_vec = g0 .* Isp_vec;                       % exhaust velocities [m/s]

    % ---- 1. Feasibility (eq. 7) ---------------------------------------
    % Each stage can give at most -c*ln(eps) (stage with no payload).
    res.DeltaV_max = sum(-c_vec .* log(epsilon_vec));
    if DeltaV_tot >= res.DeltaV_max
        res.feasible  = false;
        res.isMinimum = false;
        res.GLOM = Inf;
        res.M0 = NaN(1,N_stages);  res.Mp = NaN(1,N_stages);
        res.Ms = NaN(1,N_stages);  res.Lambda = NaN(1,N_stages);
        res.lambda = NaN(1,N_stages);  res.DeltaV = NaN(1,N_stages);
        return
    end

    % ---- 2. Solve for the Lagrange multiplier p (eq. 5) ---------------
    % Initial guess: identical stages sharing the Delta-V equally (eq. 6)
    c_mean   = mean(c_vec);
    eps_mean = mean(epsilon_vec);
    p_guess  = 1 / (c_mean * (eps_mean * exp(DeltaV_tot/(N_stages*c_mean)) - 1));

    fun   = @(p) sum(c_vec .* log((1 + p.*c_vec) ./ (p.*c_vec.*epsilon_vec))) - DeltaV_tot;
    p_opt = fzero(fun, p_guess);

    % ---- 3. Mass ratios (eq. 4) and minimum check (eq. 8) -------------
    Lambda = (1 + p_opt.*c_vec) ./ (p_opt.*c_vec.*epsilon_vec);
    d2f    = -(1 + p_opt.*c_vec) ./ Lambda.^2 + (epsilon_vec ./ (1 - epsilon_vec.*Lambda)).^2;
    res.isMinimum = all(d2f > 0);

    % ---- 4. Payload ratios (eq. 1) and Delta-V of each stage ----------
    lambda = (1 - epsilon_vec.*Lambda) ./ ((1 - epsilon_vec) .* Lambda);
    DeltaV = c_vec .* log(Lambda);

    % ---- 5. Stage masses, from the top stage down ---------------------
    M0 = zeros(1, N_stages);
    M0(N_stages) = Mu / lambda(N_stages);
    for k = N_stages-1:-1:1
        M0(k) = M0(k+1) / lambda(k);
    end
    Mp = M0 .* (1 - 1./Lambda);                  % propellant
    Ms = epsilon_vec ./ (1 - epsilon_vec) .* Mp; % structure

    % ---- Store results --------------------------------------------------
    res.feasible = isreal(M0) && all(M0 > 0);
    res.GLOM   = M0(1);
    res.M0     = M0;
    res.Mp     = Mp;
    res.Ms     = Ms;
    res.Lambda = Lambda;
    res.lambda = lambda;
    res.DeltaV = DeltaV;
end
