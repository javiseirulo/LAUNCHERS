function [value, isterminal, direction] = coastEvent(~, state)
% Stops the integration at the apoapsis, where the launcher stops going up.
value      = dot(state(1:3), state(4:6));
isterminal = 1;
direction  = -1;                     % from going up to going down
end
