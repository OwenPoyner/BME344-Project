data1 = zeros([5/0.0005+1 2]);
data2 = zeros([5/0.0005+1 2]);
data1(:, 1) = 0:0.0005:5;
data2(:, 1) = 5:0.0005:10;
data2(:, 2) = 100;

writematrix([data1; data2], "Processed Data/step.csv");