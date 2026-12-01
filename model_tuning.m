%random seed
rng(42)

%test sets to use
test_set = {"Processed Data/forwardbackjump.csv", 1.0;
            "Processed Data/hop.csv", 1.0;
            "Processed Data/lunge.csv", 1.0;
            "Processed Data/run.csv", 1.0;
            "Processed Data/squat.csv", 1.0;
            "Processed Data/verticaljump.csv", 1.0;
            "Processed Data/walk.csv", 1.0
            };


%simulink model
mdl = "no_derivative_filter";

%optimization parameters and allowable ranges
P = optimizableVariable("p", [0, 100], "Type","real", "Optimize", true);
I = optimizableVariable("i", [0 2000], "Type", "real", "Optimize", true);
D = optimizableVariable("d", [0 10], "Type","real", "Optimize", true);
N = 0;

I=0;
D=0;

%threshold torque in N*m
threshold = 50;

%number of Bayesian search trials
evaluations = 100;

%order: IAE weight, over threshold (squared), over-bracing (flexion, squared also), brace "kick"
cost_weights = [50, 100, 1, 0.01];

[best_P, best_I, best_D, best_N] = ...
    tune_parameters(mdl, test_set, P, I, D, N, threshold, evaluations, cost_weights);

fprintf("Best (found) PID parameters: K_P = %.4f, K_I = %.4f, K_D = %.4f, N = %.4f\n", ...
    best_P, best_I, best_D, best_N);

test_signal = readmatrix("Processed Data/sine.csv");

[data, output] = run_model(mdl, test_signal(:, 1), test_signal(:, 2), best_P, best_I, best_D, best_N, 50);
plot_model_data(data, "Torques vs. Time Under Clipped Sine Ramp Test Case", threshold);