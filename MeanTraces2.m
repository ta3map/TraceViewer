function collection_of_mean = MeanTraces2(sub, collection, centering_time)
   
    
    % count all mean data
   % wait bar
    global wb
    wb = waitbar(0,'1','Name','calculating mean traces...');
    pause(.5)
    wb.Position = [10 500 270 63];
    pause(0.01)
    
    max_AD_delay = nanmax(centering_time);
    min_AD_delay = nanmin(centering_time);
    max_experiment_time = nanmax([collection.ExperimentTime]);
    min_experiment_time = nanmin([collection.ExperimentTime]);

    max_experiment_after_AD = max_experiment_time - max_AD_delay;

    dt = 0.1;
    time_for_mean = -max_AD_delay:dt:max_experiment_after_AD;

    collection_of_mean = [];

    collection_of_mean(1).count_baseline = 0;
    collection_of_mean(2).count_baseline = 1;
    collection_of_mean(3).count_baseline = 0;
    collection_of_mean(4).count_baseline = 0;
    collection_of_mean(5).count_baseline = 1;
    collection_of_mean(6).count_baseline = 1;
    collection_of_mean(7).count_baseline = 0;
    
    types = numel(sub);
    
    for type_number = 1:types
        
        % update wait bar
        waitbar(type_number/types,wb,sprintf('%12.9f',''))
        pause(0.01)
        collection_of_mean(type_number).type = sub(type_number).type;
        t = 0;
        for time_minutes = time_for_mean
            t = 1+t;

            DataPoints = [];
            for experiment_n = 1:size(collection,2)

                central_point = centering_time(experiment_n);
                current_time = collection(experiment_n).all_data(type_number).time;
                current_time_relevant_to_AD = (current_time - central_point);
                current_data = collection(experiment_n).all_data(type_number).data;

                baseline_time = -min_AD_delay;
                [~,current_baseline_index] = min(abs(current_time_relevant_to_AD - baseline_time));
                if (numel(current_data)>current_baseline_index+10)
                    current_baseline = nanmean(current_data(current_baseline_index: current_baseline_index + 10));
                else
                    current_baseline = 0;
                end
                if type_number ~= 1
                    current_baseline = 0;% what if cells have no baseline correction
                end

                if time_minutes > current_time_relevant_to_AD(1)
                    [~,current_time_index] = min(abs(current_time_relevant_to_AD - time_minutes));
                    current_data_point = current_data(current_time_index);% - current_baseline;
                else 
                    current_time_index = nan;
                    current_data_point = nan;
                end

                DataPoints(experiment_n) = current_data_point;
                baselines(experiment_n) = current_baseline;
    %             if collection_of_mean(type_number).count_baseline == 0
    %             DataPoints(experiment_n) = DataPoints(experiment_n) + current_baseline;
    %             end
            end

            collection_of_mean(type_number).data(t) = nanmedian(DataPoints);
            collection_of_mean(type_number).q25(t) = quantile(DataPoints,[0.25]);
            collection_of_mean(type_number).q75(t) = quantile(DataPoints,[0.75]);
            collection_of_mean(type_number).time(t) = time_minutes;
        end

    end
    delete(wb)
    
    collection_of_mean(1).type = 'Cell''s signal';
    collection_of_mean(2).type = 'LFP';
    collection_of_mean(3).type = 'Cell''s resistance';
    collection_of_mean(4).type = 'tissue''s resistance';
    collection_of_mean(5).type = 'OIS trace';
    collection_of_mean(6).type = 'borders expansion';
    collection_of_mean(7).type = 'spike prom';

    collection_of_mean(1).unit = 'cell (mV)';
    collection_of_mean(2).unit = 'LFP (mV)';
    collection_of_mean(3).unit = 'cell''s R (MOhm)';
    collection_of_mean(4).unit = 'tissue''s R (MOhm)';
    collection_of_mean(5).unit = 'OIS (%)';
    collection_of_mean(6).unit = 'expansion (\mum)';
    collection_of_mean(7).unit = 'prominence (mV)';
    
    for type_number = 1:7
        for experiment_n = 1:size(collection,2)
            collection_of_mean(type_number).origin(experiment_n).age = collection(experiment_n).age;
            collection_of_mean(type_number).origin(experiment_n).data = collection(experiment_n).all_data(type_number).data;
            collection_of_mean(type_number).origin(experiment_n).time = collection(experiment_n).all_data(type_number).time - centering_time(experiment_n);
            collection_of_mean(type_number).ID(experiment_n) = collection(experiment_n).ID;
            collection_of_mean(type_number).age(experiment_n) = collection(experiment_n).age;
        end
    end
end 