function [total_finishtime, node_finishtime, stay_node_list, computeDuring] = ComputeNodeCompleteTime(ddllist, stoplist, ppath, ranklist, node, devicelist, parameterlist)
    computeDuring = 0;    
    time = 0;
    tasks = [];
    stay_node_list = [];
    
    % Update last visited time for current node
    devicelist(node).last_visited = time;
    
    endp = find(ppath == node);
    nodep = endp(end);
    
    p = 1;
    while p < 2 * length(devicelist)
        if p == nodep
            node_finishtime = time;
        end

        staytime = stoplist(1, p);
        movetime = parameterlist.distance(ppath(1, p), ppath(1, p + 1)) / parameterlist.move_speed;

        if ddllist(1, ppath(1,p)) ~= -1
            computetime = staytime + movetime;
        else
            computetime = movetime;
        end
        
        surplustime = 0;
        
        if ~isempty(tasks)
            ret = find(tasks(1, :) == ppath(1, p));
        else
            ret = [];
        end
        
        if isempty(ret)
            tasks(1, end + 1) = ppath(1, p);
            tasks(2, end + 1) = ranklist(1, ppath(1, p));
            tasks(3, end + 1) = devicelist(1, ppath(1, p)).computation / parameterlist.compute_freq;
            tasks(4, end + 1) = 0;

            temp_tasks = tasks';
            temp_tasks = sortrows(temp_tasks, 2);
            tasks = temp_tasks';
        else
            temp_tasks = tasks';
            temp_tasks = sortrows(temp_tasks, 2);
            tasks = temp_tasks';

            [~, col] = size(tasks);
            for i = 1:col
                if computetime >= tasks(3, i)
                    computetime = computetime - tasks(3, i);
                    tasks(4, i) = 1;
                    computeDuring = computeDuring + tasks(3,i);
                else
                    computeDuring = computeDuring + computetime;
                    tasks(3, i) = tasks(3, i) - computetime;                    
                    computetime = 0;
                    break;
                end
            end

            if tasks(4, ret) == 1
                tasks(:, ret) = [];
            else
                for i = 1:ret
                    if tasks(4, i) == 0
                        surplustime = surplustime + tasks(3, i);
                        computeDuring = computeDuring + tasks(3,i);
                        tasks(3, i) = 0;
                        tasks(4, i) = 1;
                    end
                end
                tasks(:, ret) = [];
                stay_node_list(1, end + 1) = ppath(1, p);
                stay_node_list(2, end) = surplustime;
            end
        end

        time = time + staytime + movetime + surplustime;
        
        % Update last visited time for current node
        devicelist(ppath(p)).last_visited = time;
        
        p = p + 1;
    end

    total_finishtime = time;
    if nodep == 2*length(devicelist)
        node_finishtime = time;
    end
end