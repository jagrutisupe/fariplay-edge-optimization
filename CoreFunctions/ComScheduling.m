function [schedule, stay_node_list, completionTime] = ComScheduling(last_time, last_schedule, ppath, device_list, parameter_list)
    [ddl_list, temp_stop] = ComputeDDL(ppath, device_list, parameter_list);
    schedule = last_schedule;
    
    % Update aging priorities
    current_time = last_time;
    for i = 1:length(device_list)
        device_list(i).age_priority = min((current_time - device_list(i).last_visited) * parameter_list.aging_factor, parameter_list.max_age);
        device_list(i).combined_priority = schedule(i) + device_list(i).age_priority;
    end
    
    % Sort based on combined priority
    [~, sorted_indices] = sort([device_list.combined_priority]);
    for i = 1:length(device_list)
        schedule(sorted_indices(i)) = i;
    end

    for i = 1:length(device_list)
        if ddl_list(1, i) == -1
            continue;
        end

        [total_comptime, node_comptime, stay_node_list] = ComputeNodeCompleteTime(ddl_list, temp_stop, ppath, schedule, i, device_list, parameter_list);
        
        while node_comptime > ddl_list(1, i) && schedule(1, i) > 1
            % Use aging-aware rank insertion
            [schedule] = RankInsert(schedule, i, device_list);
            [total_comptime, node_comptime, stay_node_list] = ComputeNodeCompleteTime(ddl_list, temp_stop, ppath, schedule, i, device_list, parameter_list);
        end
    end

    completionTime = total_comptime;
    if last_time < total_comptime
        schedule = last_schedule;
        completionTime = last_time;
    end
end