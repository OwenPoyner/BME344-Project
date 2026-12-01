%Basic idea: take set of .csv files of raw joint moments for set of
%movements. Multiply by subject mass to get actual moments. Zero out
%negative moments and NaN values. Smooth ends of trials to zero (somehow)
%keep .csv movement files separate for graphing/specific tests, but
%concatenate for tuning run

mass11 = 65.1; %AB11 mass in kilograms
datarate = 0.005; %period of data points

%load tables
walktable = readtable("Data/AB11_normal_walk_1_0-6_moment.csv");
runtable = readtable("Data/AB11_normal_walk_1_2-5_moment.csv");
squattable = readtable("Data/AB11_squats_1_0lbs_moment.csv");
lungetable = readtable("Data/AB11_lunges_1_moment.csv");
forwardbacktable = readtable("Data/AB11_jump_1_fb_moment.csv");
hoptable = readtable("Data/AB11_jump_1_hop_moment.csv");
vertjumptable = readtable("Data/AB11_jump_1_vertical_moment.csv");

%extract left knee data only (common between all tables) and process
walkdata = processLeftKnee(walktable, mass11, datarate);
rundata = processLeftKnee(runtable, mass11, datarate);
squatdata = processLeftKnee(squattable, mass11, datarate);
lungedata = processLeftKnee(lungetable, mass11, datarate);
forwardbackdata = processLeftKnee(forwardbacktable, mass11, datarate);
hopdata = processLeftKnee(hoptable, mass11, datarate);
vertjumpdata = processLeftKnee(vertjumptable, mass11, datarate);


%plot everything
clf;
tile = tiledlayout(4, 2);

walkaxis = nexttile;
plot(walkdata(:, 1), walkdata(:, 3), walkdata(:, 1), walkdata(:, 2))
title("Walking")

runaxis = nexttile;
plot(rundata(:, 1), rundata(:, 3), rundata(:, 1), rundata(:, 2))
title("Running")

squataxis = nexttile;
plot(squatdata(:, 1), squatdata(:, 3), squatdata(:, 1), squatdata(:, 2))
title("Air Squats")

lungeaxis = nexttile;
plot(lungedata(:, 1), lungedata(:, 3), lungedata(:, 1), lungedata(:, 2))
title("Lunging")

forwardbackaxis = nexttile;
plot(forwardbackdata(:, 1), forwardbackdata(:, 3), forwardbackdata(:, 1), forwardbackdata(:, 2))
title("Jumping Forward/Backwards")

hopaxis = nexttile;
plot(hopdata(:, 1), hopdata(:, 3), hopdata(:, 1), hopdata(:, 2))
title("Hopping")

vertjumpaxis = nexttile;
plot(vertjumpdata(:, 1), vertjumpdata(:, 3), vertjumpdata(:, 1), vertjumpdata(:, 2))
title("Vertical Jumps (for maximum height)")

legendaxis = nexttile;
legend({"Complete Moment", "Extension Momement Only"})
legend(legendaxis, "off");
colors = walkaxis.ColorOrder(1:2, :);
h = plot(legendaxis, NaN, NaN, NaN, NaN, "LineWidth", 1.5);
h(1).Color = colors(1, :);
h(2).Color = colors(2, :);
axis(legendaxis, "off");

lgd = legend(legendaxis, h, ...
    {"Flexion Torque", "Extension Torque"}, ...
    "FontSize", 12, "Box", "off");
lgd.Units = "normalized";
drawnow;

axpos = legendaxis.Position;
lgdpos = lgd.Position;
lgd.Position = [ ...
    axpos(1) + (axpos(3) - lgdpos(3))/2, ...
    axpos(2) + (axpos(4) - lgdpos(4))/2, ...
    lgdpos(3), lgdpos(4)];


title(tile, "Processed Knee Extension Torques vs. Time In Different Movements")
xlabel(tile, "Time (s)")
ylabel(tile, "Knee torque in N*m (extension is positive)")

%export
writematrix(walkdata, "Processed Data/walk.csv");
writematrix(rundata, "Processed Data/run.csv");
writematrix(squatdata, "Processed Data/squat.csv");
writematrix(lungedata, "Processed Data/lunge.csv");
writematrix(forwardbackdata, "Processed Data/forwardbackjump.csv");
writematrix(hopdata, "Processed Data/hop.csv");
writematrix(vertjumpdata, "Processed Data/verticaljump.csv");

function dataout = processLeftKnee(intable, mass, datarate)
    data = intable{:, ["time", "knee_angle_l_moment"]}; %grab desired data
    data(:, 2) = data(:, 2) .* mass; %convert relative moments to torque
    data(:, 2) = fillmissing(data(:, 2), "linear"); %interpolate missing values
    
    %create padding with linear ramping for 0.5s and 0.5s of zeros
    startpad = [zeros(round(0.5/datarate), 2); 
                [zeros(round(0.5/datarate), 1), NaN(round(0.5/datarate), 1)]];
    endpad = flip(startpad, 1);

    data = [startpad; data; endpad];
    data(:, 2) = fillmissing(data(:, 2), "pchip"); %interpolate for ramp
    
    %regenerate time values, starting from 0
    data(:, 1) = (0:datarate:(datarate*(size(data, 1)-1)))';

    %resample to 2000hz
    t_resampled = (data(1, 1):0.0005:data(end, 1))';
    data = [t_resampled, interp1(data(:, 1), data(:, 2), t_resampled, "pchip")];

    %copy data and extract only extension moments for one copy
    data = [data, data(:, 2)];
    data(:, 2) = max(data(:, 2), 0);

    dataout = data;
end