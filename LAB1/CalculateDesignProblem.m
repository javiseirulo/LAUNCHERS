function [M0_vec, DeltaV_vec, Mp_vec ,Ms_vec] = CalculateDesignProblem(Isp_vec, epsilon_vec, Mu, N_stages, DeltaV_tot)
    % Design problem: minimize M0
    g = 9.80665;
    c_vec = g*Isp_vec;
    % optimization
    c_identical = mean(c_vec);
    epsilon_identical = mean(epsilon_vec);
    
    p_guess = 1./(c_identical.*(epsilon_identical.*exp(DeltaV_tot./(N_stages*c_identical)) - 1)); %assume identical stages for the initial guess
    
    fraction = @(p) (1 + p.*c_vec) ./ (p.*c_vec.*epsilon_vec);
    fun = @(p) sum(c_vec .* log(fraction(p))) - DeltaV_tot;
    
    p_opt = fzero(fun, p_guess);
    
    % calculate parameters over all stages
    for k = 1:N_stages
    
        fprintf('Calculating stage: %0.2f \n', k)
    
        % mass ratio for stage
        Lambda_vec(k) = (1+ p_opt.*c_vec(k))./(p_opt.*c_vec(k).*epsilon_vec(k));
    
        % checkk that it is really a minimum
    
        d2f_dLambda = - (1 + p_opt.*c_vec(k))./(Lambda_vec(k)^2) + (   (epsilon_vec(k))./(1 - epsilon_vec(k).*Lambda_vec(k))   )^2;
        if d2f_dLambda > 0 
            fprintf('Minimum obtained \n')
        else
            fprintf('Minimum not obtained with the current configuration \n')
        end
    
        lambda_vec(k) = ( 1 - Lambda_vec(k)*epsilon_vec(k))./(  (1-epsilon_vec(k)).*Lambda_vec(k)   );
    
        fprintf('Lambda: %0.2f \n', Lambda_vec(k))
        fprintf('lambda: %0.2f \n', lambda_vec(k))
    
    end
    
    
    for k = 1:N_stages
        lambda_tot(k)= prod(lambda_vec(k:end));
    end 
    
    
    M0_Mu= 1./lambda_tot;
    
    M_useful(N_stages) = Mu;
    for k = N_stages:-1:2
        M0_vec(k) = M0_Mu(k)* Mu;
        M_useful(k-1) = M0_vec(k);
    
        if ~ (M0_vec >0)
            fprintf('Resulting total mass not valid for stage %0.2f', k)
            return
        end
    
    end
    M0_vec(1) = M0_Mu(1)* Mu;
    fprintf('Lift Off Mass: %.2f kg\n', M0_vec(1));
    
    
    Mp_vec = M0_vec.*(1 - 1./Lambda_vec);
    Ms_vec = epsilon_vec./(1-epsilon_vec).*Mp_vec;
    
    DeltaV_vec = g.*Isp_vec.*log(Lambda_vec);

end