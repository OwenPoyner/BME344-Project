mdl = "no_derivative_filter";
P = 1.0218;
I = 421.3585;
D = 0.0014;

threshold = 50;
cost_weights = [50, 100, 1, 0.01];

test_signal = readmatrix("Processed Data/verticaljump.csv");

[data, output] = run_model(mdl, test_signal(:, 1), test_signal(:, 2), P, I, D, 0, threshold);
plot_model_data(data, "Torques vs. Time Under Vertical Jumping Test Case", threshold)

[total, terms] = model_cost(data(:, 1), data(:, 2), data(:, 3), data(:, 4), threshold, cost_weights);
[ise, iae, peak] = get_performance_indices(data(:, 1), data(:, 2), data(:, 4), threshold);

fprintf("Cost terms (pre-scaled):\nIAE Term: %f       Threshold Breaks %f     Overbracing: %f     Kick: %f        \n Total Cost: %f\n", [terms, total])
fprintf("Performance Indices:\nISE: %f      IAE: %f     Peak human torque: %f\n", [ise, iae, peak])