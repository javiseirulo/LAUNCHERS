function [value, isterminal, direction] = endoEvent(~, state, varargin)
% Stops the integration when the end of the atmosphere is reached going up, or
% when the launcher falls back to the ground (second value).
global R_earth h_endo

h = norm(state(1:3)) - R_earth;   % [m]

value      = [h - h_endo; h];   % [m]
isterminal = [1; 1]; % que pare de integrar cuando se cumpla la condición de value pasando por 0 (cuando la altura llegue a 86)
direction  = [1; -1]; % que pare cuando cruza los 86km y el cohete va subiendo. Tambien que pare si h pasa a negativo y por tanto toca el suelo.
end
