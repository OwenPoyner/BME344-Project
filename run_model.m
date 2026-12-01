function [data, out] = run_model(mdl, time, u, K_P, K_I, K_D, N, T_thresh)

%load model
load_system(mdl);
%input as a timetable for the From Workspace simin block
simin = timetable(seconds(time), u);
%config
in = Simulink.SimulationInput(mdl);
in = setVariable(in, "simin", simin);
in = setModelParameter(in, "StartTime", num2str(time(1)), ...
    "StopTime",  num2str(time(end)));
mws = get_param(mdl, "ModelWorkspace");
assignin(mws, "K_P",      K_P);
assignin(mws, "K_I",      K_I);
assignin(mws, "K_D",      K_D);
assignin(mws, "N",        N);
assignin(mws, "T_thresh", T_thresh);
%run simulation
try
    out = sim(in);
catch ME
    error("run_model:simFailed", "Simulation failed: %s", ME.message);
end
if ~isempty(out.ErrorMessage)
    error("run_model:simFailed", "Simulation failed: %s", out.ErrorMessage);
end
%get output
desired = out.logsout.get("desired_torque").Values;
brace   = out.logsout.get("brace_torque").Values;
muscle  = out.logsout.get("muscle_torque").Values;
pid     = out.logsout.get("raw_pid").Values;
data = [desired.Time, ...
    squeeze(desired.Data), ...
    squeeze(brace.Data), ...
    squeeze(muscle.Data), ...
    squeeze(pid.Data)];
end