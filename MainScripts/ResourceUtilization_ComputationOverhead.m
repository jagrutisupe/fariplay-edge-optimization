% Edge-Go V.S. Comparison Algorithm 1 Without Twice
% Comparison Metric: Computation Resource Utilization
% Variable: Computation Size

% Initialize parameters
parameter_list = struct('device_count', 10, ...
    'move_speed', 5, ...
    'storage_capacity', 100, ...
    'compute_freq', 8, ...
    'trans', 2.5, ...
    'epsilon', 0.00001, ...
    'iteration', 50, ...
    'distance', [], ...
    'omega', 0.0001, ...
    'aging_factor', 0.1, ...
    'max_age', 100);

% Test parameters
max_computation = 200;
computation_num = [];
utilization_twice = [];
utilization_once = [];

device_count = parameter_list.device_count;
max_distance = 50;
min_distance = 20;

% Initialize distance matrix
node_distance = zeros(device_count, device_count);
for i = 1:device_count
    for j = 1:device_count
        d = randi(max_distance - min_distance) + min_distance;
        node_distance(i, j) = d;
        node_distance(j, i) = d;
        node_distance(i, i) = 0;
    end
end
parameter_list.distance = node_distance;

% Main test loop
for num = 0:5:max_computation
    computation_num(end + 1) = num;
    
    % Initialize device list with aging fields
    device_list = struct('num', 0, 'inputsize', 0, 'computation', 0, ...
                       'storage', 0, 'prior', -1, 'last_visited', 0, 'age_priority', 0);
    
    for i = 1:device_count
        device_list(i).num = i;
        device_list(i).inputsize = 30; % 20 + 10
        device_list(i).computation = 10 + num;
        device_list(i).storage = 20; % 15 + 5
    end

    % Run with twice pass
    try
        [~, ~, ~, completionTime, ~, computeDuring] = PSTopLayer(device_list, parameter_list);
        utilization_twice(end + 1) = computeDuring / completionTime;
    catch ME
        disp('Error in PSTopLayer:');
        disp(ME.message);
        utilization_twice(end + 1) = 0;
    end

    % Run without twice pass
    try
        [~, ~, ~, completionTime2, ~, computeDuring2] = PSTopLayer_WithoutTwice(device_list, parameter_list);
        utilization_once(end + 1) = computeDuring2 / completionTime2;
    catch ME
        disp('Error in PSTopLayer_WithoutTwice:');
        disp(ME.message);
        utilization_once(end + 1) = 0;
    end
end

% Plot results
figure;
plot(computation_num, utilization_twice, '-d', 'LineWidth', 2);
hold on;
plot(computation_num, utilization_once, '--o', 'LineWidth', 2);
legend('With twice pass', 'Without twice pass');
xlabel('Average Computation Overhead');
ylabel('Utilization of Computation Resource');
grid on;