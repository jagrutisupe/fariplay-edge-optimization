function [ ranklist ] = RankInsert( ranklist, node, device_list )
    node_rank = ranklist(1,node);
    if node_rank == 1
        return;
    end
    
    % Find candidate with higher priority but lower age priority
    candidates = find(ranklist < node_rank);
    best_candidate = -1;
    min_age_priority = inf;
    
    for i = 1:length(candidates)
        candidate = candidates(i);
        if device_list(candidate).age_priority < min_age_priority
            min_age_priority = device_list(candidate).age_priority;
            best_candidate = candidate;
        end
    end
    
    if best_candidate > 0
        % Swap ranks
        ranklist(1,node) = ranklist(1,best_candidate);
        ranklist(1,best_candidate) = node_rank;
    end
end