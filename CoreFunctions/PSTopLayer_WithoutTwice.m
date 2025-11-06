function [ppath, schedule, stay_node_list, completionTime, completionTime_iter, computeDuring] = PSTopLayer_WithoutTwice(device_list, parameter_list)
    % Input validation
    if nargin < 2
        error('Requires both device_list and parameter_list');
    end
    
    % Initialize parameters with defaults if missing
    if ~isfield(parameter_list, 'aging_factor')
        parameter_list.aging_factor = 0.1; % Default value
    end
    if ~isfield(parameter_list, 'max_age')
        parameter_list.max_age = 100; % Default value
    end
    
    % Get device count safely
    device_count = parameter_list.device_count;
    
    % Initialize path (1,1,2,2,...,n,n)
    ppath = [];
    for i = 1:device_count
        ppath = [ppath, i, i];
    end
    
    % Initialize schedule and aging fields
    schedule = 1:device_count;
    for i = 1:device_count
        if ~isfield(device_list(i), 'last_visited')
            device_list(i).last_visited = 0;
        end
        if ~isfield(device_list(i), 'age_priority')
            device_list(i).age_priority = 0;
        end
    end
    
    % Tracking variables
    stay_node_list = [];
    completionTime = Inf;
    computeDuring = 0;
    last_completionTime = completionTime;
    completionTime_iter = zeros(1, parameter_list.iteration);
    
    % Main loop
    for iter = 1:parameter_list.iteration
        % Update aging priorities
        current_time = last_completionTime;
        for i = 1:device_count
            age = (current_time - device_list(i).last_visited) * parameter_list.aging_factor;
            device_list(i).age_priority = min(age, parameter_list.max_age);
        end
        
        % Simplified completion time calculation (no twice pass)
        total_time = 0;
        total_compute = 0;
        for i = 1:device_count
            % Upload time
            total_time = total_time + device_list(i).inputsize/parameter_list.trans;
            % Compute time
            compute_time = device_list(i).computation/parameter_list.compute_freq;
            total_time = total_time + compute_time;
            total_compute = total_compute + compute_time;
            % Movement time (except last device)
            if i < device_count
                total_time = total_time + parameter_list.distance(i,i+1)/parameter_list.move_speed;
            end
        end
        
        completionTime = total_time;
        computeDuring = total_compute;
        completionTime_iter(iter) = completionTime;
        
        % Update last visited times
        for i = 1:device_count
            device_list(i).last_visited = completionTime;
        end
    end
end