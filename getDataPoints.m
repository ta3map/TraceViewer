function DataPoints = getDataPoints(collection, type_number, time_minutes)
DataPoints = [];
for experiment_n = 1:size(collection,2)

    current_AD_time = collection(experiment_n).aSD_time;
    current_time = collection(experiment_n).all_data(type_number).time;
    current_time_relevant_to_AD = (current_time - current_AD_time);
    current_data = collection(experiment_n).all_data(type_number).data;

%     baseline_time = -min_AD_delay;
%     [~,current_baseline_index] = min(abs(current_time_relevant_to_AD - baseline_time));
%     if (numel(current_data)>current_baseline_index+10)
%         current_baseline = nanmean(current_data(current_baseline_index: current_baseline_index + 10));
%     else
%         current_baseline = 0;
%     end
%     if type_number ~= 1
%         current_baseline = 0;% what if cells have no baseline correction
%     end

    if time_minutes > current_time_relevant_to_AD(1)
        [~,current_time_index] = min(abs(current_time_relevant_to_AD - time_minutes));
        current_data_point = current_data(current_time_index);% - current_baseline;
    else 
        current_time_index = nan;
        current_data_point = nan;
    end

    DataPoints(experiment_n) = current_data_point;
    %baselines(experiment_n) = current_baseline;
end