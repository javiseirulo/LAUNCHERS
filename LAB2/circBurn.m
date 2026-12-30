function [t_burn2, DeltaV_circ] = circBurn(r, v, m)
% Second burn at apoapsisi
% time from the propellant given by Tsiolkovsky, but assume instantaneous
% DV application
global mu_earth T2 mdot2

[a, e] = KeplerianElementsFromPosVel(r, v);
ra = a*(1 + e);                                            % [m]


DeltaV_circ = sqrt(mu_earth/ra) - sqrt(mu_earth*(2/ra - 1/a));   % [m/s]

m_prop      = m*(1 - exp(-DeltaV_circ/(T2/mdot2)));        % [kg]
t_burn2     = m_prop/mdot2;                                % [s]
end
