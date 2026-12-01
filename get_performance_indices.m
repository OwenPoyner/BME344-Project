function [ISE, IAE, peak] = ...
    get_performance_indices(time, t_desired, t_muscle, t_threshold)

e_ise = (t_muscle - min(t_desired, t_threshold)) .^ 2;
e_iae = abs(t_muscle - min(t_desired, t_threshold));

ISE = trapz(time, e_ise);
IAE = trapz(time, e_iae);
peak = max(t_muscle);

end