function [value, isterminal, direction] = endoEvent(~, state, varargin)
% Stops the integration when the end of the atmosphere is reached going up.
global R_earth h_endo

value      = norm(state(1:3)) - R_earth - h_endo;   % [m]
isterminal = 1; % que pare de integrar cuando se cumpla la condición de value pasando por 0 (cuando la altura llegue a 86)
direction  = 1; % que pare cuando cruza los 86km y el cohete va subiendo, no cayendo.
end
