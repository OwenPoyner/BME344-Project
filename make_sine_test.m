
data = zeros([10/0.0005+1 2]);
data(:, 1) = 0:0.0005:10;
data(:, 2) = max(0, -sin(data(:, 1) .* 2 .* pi) .* (10 + 9 .* data(:, 1)));

writematrix(data, "Processed Data/sine.csv");