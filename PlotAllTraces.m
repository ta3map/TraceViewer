function PlotAllTraces(type_number, collection_of_mean, collection, AD_after_OGD_Time, group_name)
    
    %collection_of_mean = group.collection_of_mean;
    %min_AD_delay = group.min_AD_delay;
    %min_experiment_time = group.min_experiment_time;
    %collection = group.collection;
    
    type_name = collection_of_mean(type_number).unit;

    group_data = collection_of_mean(type_number).data;
    %q25 = collection_of_mean(type_number).q25;
    %q75 = collection_of_mean(type_number).q75;
    
    group_time = collection_of_mean(type_number).time + AD_after_OGD_Time;
    OGD_endTime = nanmean([collection.wash_delay]) + AD_after_OGD_Time;
    %group_color = group_colors(group_number, :);

    
    %plot(group_time, q25, '--','linewidth', 1, 'color', group_color)
    %plot(group_time, q75, '--','linewidth', 1, 'color', group_color)
    if true
    for exp_numb = 1:numel(collection);
        ID = collection(exp_numb).ID;
        
        data = collection(exp_numb).all_data(type_number).data;
        time = collection(exp_numb).all_data(type_number).time - collection(exp_numb).aSD_time + AD_after_OGD_Time;

        %wash_time = collection(exp_numb).wash_delay + AD_after_OGD_Time;
        %wash_index = ClosestTimeIndex(wash_time, time);
        %text(wash_time,data(wash_index), 'O')
        %data = medfilt1(data, 10);
        plot(time, data, 'DisplayName',num2str(ID), 'color', [0.8 0.8 0.8])
        %text(time(end), data(end), num2str(ID))
    end
    end
    %plot(group_time, group_data, 'linewidth', 2, 'color', [0.3 0.3 0.3], 'DisplayName', ['mean trace'])
    Ylims = ylim;    
    scatter(0, Ylims(2), 'V', 'linewidth', 2, 'markeredgecolor', [0.5 0.5 0.5], 'displayname', 'OGD start')
    scatter(AD_after_OGD_Time, Ylims(2), 'V', 'linewidth', 2, 'markeredgecolor', [0.5 0 0], 'displayname', 'aSD')
    scatter(OGD_endTime, Ylims(2), 'V', 'linewidth', 2, 'markeredgecolor', [0 0 0], 'displayname', ['OGD end'])
    %Lines(AD_after_OGD_Time, [],[0.5 0.5 0.5], '--', 'displayname', 'aSD')
    
%     aSD_mv = group_data(ClosestTimeIndex(18, group_time));
%     aSD_mv_q25 = q25(ClosestTimeIndex(18, group_time));
%     aSD_mv_q75 = q75(ClosestTimeIndex(18, group_time));
%     table(aSD_mv, aSD_mv_q25, aSD_mv_q75)



%legend show
%legend('location', 'southeastoutside')

% group_number = 0;
% for group = [old_group young_group]
%     group_number = group_number+1;
%     AD_after_OGD_Time = (mean([group.collection.aSD_time]) - mean([group.collection.OGD_time]));
%     OGD_endTime = mean([group.collection.wash_delay]) + AD_after_OGD_Time
%     group_color = group_colors(group_number, :);   
%     %text(0, Ylims(2), 'OGD')    
% end
%legend('old (>P12)', sprintf('young ( \x2264 P12)'), 'OGD end for old', 'OGD end for young' )
%xlim([-10 50])
xlabel('Time (min)')
ylabel(type_name)
title([group_name ' group: ' collection_of_mean(type_number).type], 'interpreter', 'none')