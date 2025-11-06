% Edge-Go V.S. Comparison Algorithm - IoT Scale Analysis
clear all; close all; clc;

% Initialize parameters WITH AGING FACTORS
parameter_list = struct(...
    'device_count', 10, ...
    'move_speed', 5, ...
    'storage_capacity', 100, ...
    'compute_freq', 8, ...
    'trans', 2.5, ...
    'epsilon', 0.00001, ...
    'iteration', 100, ...
    'omega', 0.0001, ...
    'aging_factor', 0.1, ...    % ADD THIS
    'max_age', 100, ...         % ADD THIS
    'distance', []);

max_device_count = 50;
device_num = [];
utilization_twice = [];
utilization_once = [];

% Initialize distance matrix (constant for all tests)
max_distance = 40;
min_distance = 20;
node_distance = zeros(max_device_count);
for i = 1:max_device_count
    for j = i+1:max_device_count
        d = randi(max_distance - min_distance) + min_distance;
        node_distance(i,j) = d;
        node_distance(j,i) = d;
    end
end

% Main test loop
for num = 2:2:max_device_count
    device_num(end+1) = num;
    parameter_list.device_count = num;
    
    % Initialize device list WITH AGING FIELDS
    device_list = struct(...
        'num', num2cell(1:num), ...
        'inputsize', num2cell(randi([10 30], 1, num)), ...
        'computation', num2cell(randi([100 130], 1, num)), ...
        'storage', num2cell(randi([5 20], 1, num)), ...
        'prior', num2cell(-ones(1, num)), ...
        'last_visited', num2cell(zeros(1, num)), ...
        'age_priority', num2cell(zeros(1, num)));
    
    % Set distance matrix for current device count
    parameter_list.distance = node_distance(1:num, 1:num);
    
    % With twice pass
    try
        [~, ~, ~, ct, ~, cd] = PSTopLayer(device_list, parameter_list);
        utilization_twice(end+1) = cd/ct;
    catch ME
        warning('Error in PSTopLayer: %s', ME.message);
        utilization_twice(end+1) = 0;
    end
    
    % Without twice pass
    try
        [~, ~, ~, ct2, ~, cd2] = PSTopLayer_WithoutTwice(device_list, parameter_list);
        utilization_once(end+1) = cd2/ct2;
    catch ME
        warning('Error in PSTopLayer_WithoutTwice: %s', ME.message);
        utilization_once(end+1) = 0;
    end
end

% Plot results
figure;
plot(device_num, utilization_twice, '-d', 'LineWidth', 2);
hold on;
plot(device_num, utilization_once, '--o', 'LineWidth', 2);
legend('With twice pass', 'Without twice pass');
xlabel('Number of IoT Devices');
ylabel('Computation Resource Utilization');
grid on;