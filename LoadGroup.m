function [group_t1_list, t1_list] =  LoadGroup(group_number, groups)
    %groups = readtable('groups.xlsx');
    t1_list_groups = groups{:,:};
    
    t1_list = unique(reshape(t1_list_groups.',1,[]),'first');
    t1_list(isnan(t1_list)) = [];
    
    
    group_t1_list = t1_list_groups(:, group_number)';
    group_t1_list(isnan(group_t1_list)) = [];