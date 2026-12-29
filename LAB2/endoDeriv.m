function deriv = endoDeriv(~, state, T_vac, Ae, mdot, phase)
% Derivatives of the endoatmospheric flight, state = [r; v; m] in the inertial frame. 
% phase = 1 - the vertical,  phase = 2 - gravity turn.
% During the stage separation no engine is on, so T_vac, Ae and mdot are 0.

global mu_earth R_earth omega_earth Cd S_ref

r = state(1:3);                      % [m]
v = state(4:6);                      % [m/s]
m = state(7);                        % [kg]

% Velocity relative to the atmosphere, which rotates with the Earth.
v_rel = v - cross(omega_earth, r);   % [m/s]

% Standard atmosphere. Real altitude, and the geopotential one that atmosisa
% asks for (it assumes constant gravity).
h    = norm(r) - R_earth;            % [m]
h_gp = R_earth*h/(R_earth + h);      % [m] atmosisa uses geopotential altitude
if h_gp < 84852 %limit of atmosisa model
    [~, ~, pa, rho] = atmosisa(h_gp);
else % assume no drag above that altitude
    pa  = 0;                         % [Pa]
    rho = 0;                         % [kg/m^3]
end

% Thrust direction: radial in the vertical ascent. along the relative
% velocity in the gravity turn (zero angle of attack).
if phase == 1
    u = r/norm(r);
else
    u = v_rel/norm(v_rel);
end
T = T_vac - pa*Ae;                   % [N]

gravity = -mu_earth/norm(r)^3*r;                    % [m/s^2]
thrust  = T/m*u;                                    % [m/s^2]
drag    = -rho*S_ref*Cd*norm(v_rel)/(2*m)*v_rel;    % [m/s^2]

rdot  = v;
vdot  = gravity + thrust + drag;
deriv = [rdot; vdot; -mdot];
end
