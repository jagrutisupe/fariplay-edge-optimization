% Edge-Go Resource Utilization vs Distance Analysis
% Clean workspace and figures
clear all;
close all;
clc;

% Initialize parameters with aging support
parameter_list = struct(...
    'device_count', 10, ...
    'move_speed', 5, ...
    'storage_capacity', 100, ...
    'compute_freq', 8, ...
    'trans', 2.5, ...
    'epsilon', 0.00001, ...
    'iteration', 30, ...
    'omega', 0.0001, ...
    'aging_factor', 0.1, ...
    'max_age', 100, ...
    'distance', []);

% Test parameters
max_distance = 250;
distance_num = 20:20:max_distance; % Start from 20 to avoid zero distance
utilization_twice = zeros(size(distance_num));
utilization_once = zeros(size(distance_num));

% Initialize device structure with aging fields
device_list = struct(...
    'num', num2cell(1:parameter_list.device_count), ...
    'inputsize', num2cell(randi([10 30], 1, parameter_list.device_count)), ...
    'computation', num2cell(randi([100 120], 1, parameter_list.device_count)), ...
    'storage', num2cell(randi([5 20], 1, parameter_list.device_count)), ...
    'prior', num2cell(-ones(1, parameter_list.device_count)), ...
    'last_visited', num2cell(zeros(1, parameter_list.device_count)), ...
    'age_priority', num2cell(zeros(1, parameter_list.device_count)));

% Main test loop
for d_idx = 1:length(distance_num)
    current_distance = distance_num(d_idx);
    
    % Initialize distance matrix
    node_distance = zeros(parameter_list.device_count);
    for i = 1:parameter_list.device_count
        for j = i+1:parameter_list.device_count
            node_distance(i,j) = current_distance;
            node_distance(j,i) = current_distance;
        end
    end
    parameter_list.distance = node_distance;
    
    % With twice pass
    try
        [~, ~, ~, ct, ~, cd] = PSTopLayer(device_list, parameter_list);
        utilization_twice(d_idx) = cd / ct;
    catch ME
        warning('PSTopLayer error: %s', ME.message);
        utilization_twice(d_idx) = 0;
    end
    
    % Without twice pass
    try
        [~, ~, ~, ct2, ~, cd2] = PSTopLayer_WithoutTwice(device_list, parameter_list);
        utilization_once(d_idx) = cd2 / ct2;
    catch ME
        warning('PSTopLayer_WithoutTwice error: %s', ME.message);
        utilization_once(d_idx) = 0;
    end
end

% Plot results
figure;
plot(distance_num, utilization_twice, '-d', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
plot(distance_num, utilization_once, '--o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('Distance Between Devices');
ylabel('Computation Resource Utilization');
title('Impact of Distance on Resource Utilization');
legend('With Twice Pass', 'Without Twice Pass', 'Location', 'best');
grid on;