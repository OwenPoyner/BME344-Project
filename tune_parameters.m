%tuning function, allows for multiple test signals with varying weighted
%priorities, multiple threshold torques to be tested, and variable cost
%function weights. Uses bayesian optimization to avoid local minima and to
%allow for custom cost functions while also reducing waste trials (and
%missed valleys (as would happen with grid search)
%input PID parameters (and N) can be optimizableVariable type (with names
%p, i, d, n) to be tuned, or plain numbers to be fixed at that value
function [K_P, K_I, K_D, N] = ...
    tune_parameters(mdl, signals, K_P_in, K_I_in, K_D_in, N_in, ...
    threshold_torque, max_evaluations, ...
    cost_weights)
%load processed test signals (desired extension torques)
num_signals    = size(signals, 1);
signal_data    = cell(num_signals, 1);
signal_weights = zeros(num_signals, 1);
for load_idx = 1:num_signals
    csv_contents = readmatrix(signals{load_idx, 1});
    signal_data{load_idx} = csv_contents(:, 1:2);
    signal_weights(load_idx) = signals{load_idx, 2};
end
%build search space (only optimizableVariable inputs are tuned)
all_inputs = {K_P_in, K_I_in, K_D_in, N_in};
search_parameters = optimizableVariable.empty;
for input_idx = 1:numel(all_inputs)
    if isa(all_inputs{input_idx}, "optimizableVariable")
        search_parameters(end+1) = all_inputs{input_idx}; %#ok<AGROW>
    end
end
%Optimize using bayesian optimization, change acquisition function to
%non-time dependent one
optimisation_results = bayesopt(@objective, search_parameters, ...
    "MaxObjectiveEvaluations", max_evaluations, ...
    "IsObjectiveDeterministic", true, ...
    "AcquisitionFunctionName", "expected-improvement-plus", ...
    "UseParallel", false, ...
    "PlotFcn", []);
%get results for best cost function
best_point = bestPoint(optimisation_results, "Criterion", "min-observed");
K_P = parameter_value(K_P_in, best_point, "p");
K_I = parameter_value(K_I_in, best_point, "i");
K_D = parameter_value(K_D_in, best_point, "d");
N   = parameter_value(N_in,   best_point, "n");
%Objective function, uses cost function over multiple test signals
    function total_cost = objective(candidate_point)
        %set running cost to zero, models try to stay close to zero
        total_cost = 0;
        %loop over signals
        for signal_idx = 1:num_signals
            time           = signal_data{signal_idx}(:, 1);
            desired_torque = signal_data{signal_idx}(:, 2);
            duration       = time(end) - time(1);
            try
                sim_output = run_model(mdl, time, desired_torque, ...
                    parameter_value(K_P_in, candidate_point, "p"), ...
                    parameter_value(K_I_in, candidate_point, "i"), ...
                    parameter_value(K_D_in, candidate_point, "d"), ...
                    parameter_value(N_in,   candidate_point, "n"), ...
                    threshold_torque);
            catch
                total_cost = NaN; %catch and heavily punish failed simulations
                return
            end
            %add to running cost of all signals, normalized by signal duration
            total_cost = total_cost + ...
                (signal_weights(signal_idx) * model_cost(sim_output(:,1), sim_output(:,2), ...
                sim_output(:,3), sim_output(:,4), threshold_torque, cost_weights) / duration);
        end
    end
%returns the fixed number, or the tuned value from a bayesopt point
    function value = parameter_value(parameter_in, point, name)
        if isnumeric(parameter_in)
            value = parameter_in;
        else
            value = point.(name);
        end
    end
end