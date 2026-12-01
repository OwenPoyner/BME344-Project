function plot_model_data(data, custom_title, thresh)
clf
hold on

yline(thresh, "DisplayName", "Threshold Torque", "Color", "#aaaaaa")
plot(data(:,1), data(:,2), "-", "DisplayName", "Desired Torque", "LineWidth", 4)
plot(data(:,1), min(data(:,2), thresh), ":", "DisplayName", "Ideal Human Torque", LineWidth=0.1)
plot(data(:,1), data(:,4), "-", "DisplayName", "Human Torque", LineWidth=1.5)
plot(data(:,1), data(:,3), "-", "DisplayName", "Brace Torque", LineWidth=1.5)

%comment out unless you need to show windup
%plot(data(:,1), data(:,5), "-", "DisplayName", "PID Summation Output")



legend("show", "Location", "northeast")

title(custom_title)
ylabel("Torque (N*m), extension is positive")
xlabel("Time (s)")
hold off
end