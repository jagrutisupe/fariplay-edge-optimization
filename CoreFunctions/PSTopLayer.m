function [ppath, schedule, stay_node_list, completionTime, completionTime_iter, computeDuring] = PSTopLayer(device_list, parameter_list)
    % Input validation
    if nargin < 2
        error('Requires both device_list and parameter_list');
    end
    
    % Initialize parameters with defaults if missing
    if ~isfield(parameter_list, 'aging_factor')
        parameter_list.aging_factor = 0.1;
    end
    if ~isfield(parameter_list, 'max_age')
        parameter_list.max_age = 100;
    end
    
    % Get device count safely
    if isfield(parameter_list, 'device_count')
        device_count = parameter_list.device_count;
    else
        device_count = length(device_list);
        parameter_list.device_count = device_count;
    end
    
    % Initialize path and schedule
    ppath = [];
    for i = 1:device_count
        ppath = [ppath, i, i];
    end
    schedule = 1:device_count;
    
    % Initialize device structures safely
    for i = 1:device_count
        if length(device_list) < i
            device_list(i).num = i;
            device_list(i).inputsize = 30;
            device_list(i).computation = 100;
            device_list(i).storage = 20;
        end
        if ~isfield(device_list(i), 'last_visited') || isempty(device_list(i).last_visited)
            device_list(i).last_visited = 0;
        end
        if ~isfield(device_list(i), 'age_priority') || isempty(device_list(i).age_priority)
            device_list(i).age_priority = 0;
        end
    end
    
    % Tracking variables
    stay_node_list = [];
    completionTime = Inf;
    computeDuring = 0;
    last_completionTime = completionTime;
    completionTime_iter = zeros(1, parameter_list.iteration);
    
    % Main optimization loop
    for iter = 1:parameter_list.iteration
        % Update aging priorities safely
        current_time = last_completionTime;
        for i = 1:device_count
            if i <= length(device_list) && isfield(device_list(i), 'last_visited')
                age = (current_time - device_list(i).last_visited) * parameter_list.aging_factor;
                device_list(i).age_priority = min(age, parameter_list.max_age);
            end
        end
        
        % Schedule optimization with error handling
        try
            [current_schedule, current_stay, current_ct] = ComScheduling(...
                last_completionTime, ...
                schedule, ...
                ppath, ...
                device_list, ...
                parameter_list);
        catch
            current_schedule = schedule;
            current_stay = stay_node_list;
            current_ct = Inf;
        end
        
        % Path planning with error handling
        try
            [current_ppath, current_stay, current_ct, current_cd] = PathPlanning(...
                last_completionTime, ...
                ppath, ...
                current_schedule, ...
                current_stay, ...
                device_list, ...
                parameter_list);
        catch
            current_ppath = ppath;
            current_cd = 0;
        end
        
        % Probabilistic acceptance
        if isinf(current_ct)
            prob = 0;
        else
            delta_time = current_ct - last_completionTime;
            prob = 1/(1 + exp(delta_time/parameter_list.omega));
        end
        
        if rand() <= prob
            ppath = current_ppath;
            schedule = current_schedule;
            stay_node_list = current_stay;
            completionTime = current_ct;
            computeDuring = current_cd;
            last_completionTime = completionTime;
        end
        
        completionTime_iter(iter) = last_completionTime;
    end
end