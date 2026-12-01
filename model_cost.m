%things I want to use for cost function (in w-vector order)
%   IAE of human torque to min(desired torque, threshold torque)
%   squared error of human torque over threshold (not below)
%   (strong maybe) squared error of any negative human torque
%   2nd derivative of brace torque (to reduce "kick" of brace)


function [J, terms] = ...
    model_cost(time, t_desired, t_brace, t_muscle, t_threshold, w)

    e_iae = abs(t_muscle - min(t_desired, t_threshold));
    e_over_thresh = max(0, t_muscle - t_threshold) .^ 2;
    e_flexion = min(0, t_muscle) .^ 2;
    e_kick = abs(diff(t_brace,2) ./ (0.0005^2));

    terms = [w(1) * trapz(time, e_iae), ...
        w(2) * trapz(time, e_over_thresh), ...
        w(3) * trapz(time, e_flexion), ...
        w(4) * trapz(time(2:end-1), e_kick)];

    J = sum(terms);
end