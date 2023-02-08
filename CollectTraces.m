function [sub, collection, avaliable_t1_list] =  CollectTraces(t1_list, Protocol, save_folder)
    % collect data
    
    %% wait bar
    global wb
    wb = waitbar(0,'1','Name','collecting traces...');
    wb.Position = [10 500 270 63];
    avaliable_t1_list = t1_list;
    
    experiment_n = 0;
    experiments = numel(t1_list);
    Subs = [];
    for t1 = t1_list
        % update wait bar
        waitbar(experiment_n/experiments,wb,sprintf('%12.9f',''))
        
        experiment_n = experiment_n+1;
        protocol_index = T_index(t1, Protocol);

        sub = [];

        sub(1).type = 'CDS_baseline';
        sub(2).type = 'lfp_mv';
        sub(3).type = 'cellsR';
        sub(4).type = 'tissue_resistance';
        sub(5).type = 'OIS_trace';
        sub(6).type = 'borders_expansion';
        sub(7).type = 'small_spikes';


        sub(1).name = '';
        sub(2).name = '';
        sub(3).name = '';
        sub(4).name = '';
        sub(5).name = '';
        sub(6).name = '';
        sub(7).name = '';

        % check if the data is present
        valid_flag = true;
        for i = 1:size(sub,2)
            filename = [num2str(t1) '_' sub(i).type sub(i).name];
            filepath = [save_folder '\' sub(i).type '\' filename '.mat'];
            if exist(filepath) == 2
                sub(i).mat = load(filepath, 'CDS_baseline', 'CBL_time','lfp_mv', ...
                    'Resistance', 'SignalsIOS', 'distance', 'Resistance_time', 'Time', ...
                    'peak_prom', 'CBL_time');
            else
                sub(i).mat = [];
                %avaliable_t1_list(avaliable_t1_list == t1) = [];
                %valid_flag = false;                                
            end
            close all
        end
        
        if valid_flag
            %CDS_baseline
            if isfield(sub(1).mat, 'CDS_baseline') && isfield(sub(1).mat, 'CBL_time')               
                sub(1).data = sub(1).mat.CDS_baseline;
                sub(1).time = sub(1).mat.CBL_time';
            elseif isfield(sub(3).mat, 'CDS_baseline')
            % option 2 - from CellsR            
                sub(1).data = sub(3).mat.CDS_baseline;
                sub(1).time = sub(3).mat.Resistance_time';
            else
                sub(1).data = nan;
                sub(1).time = nan;
            end           

            %lfp_mv
            if isfield(sub(2).mat, 'lfp_mv')
                sub(2).data = sub(2).mat.lfp_mv;
                sub(2).time = sub(3).mat.Resistance_time';
            else
                sub(2).data = nan;
                sub(2).time = nan;
            end
            %cellsR
            if isfield(sub(3).mat, 'Resistance')
                sub(3).data = sub(3).mat.Resistance;
                sub(3).time = sub(3).mat.Resistance_time';
            else
                sub(3).data = nan;
                sub(3).time = nan;
            end
            %tissue_resistance
            if isfield(sub(4).mat, 'Resistance')
                sub(4).data = sub(4).mat.Resistance;
                sub(4).time = sub(4).mat.Resistance_time';
            else
                sub(4).data = nan;
                sub(4).time = nan;
            end
            %OIS_trace
            if isfield(sub(5).mat, 'SignalsIOS')
                sub(5).data = sub(5).mat.SignalsIOS(1,:);
                sub(5).time = sub(5).mat.Time;
            else
                sub(5).data = nan;
                sub(5).time = nan;
            end
            %borders_expansion
            if isfield(sub(6).mat, 'distance')
                sub(6).data = sub(6).mat.distance';     
                sub(6).time = sub(6).mat.Time';
            else
                sub(6).data = nan;     
                sub(6).time = nan;                
            end

            %spiking component
            if isfield(sub(7).mat, 'peak_prom')
                sub(7).data = sub(7).mat.peak_prom;     
                sub(7).time = sub(7).mat.CBL_time';
            else
                sub(7).data = nan;     
                sub(7).time = nan;                
            end
            
            sub = rmfield(sub, 'mat');
            sub = rmfield(sub, 'name');

            Subs = [Subs; sub];
        end
    end
    % adding info about the experiment
    experiments = numel(avaliable_t1_list);
    experiment_n = 0;
    for t1 = avaliable_t1_list
        waitbar(experiment_n/experiments,wb,sprintf('%12.9f',''))
        experiment_n = experiment_n+1;
        protocol_index = T_index(t1, Protocol);
        sub = Subs(experiment_n, :);        
        collection(experiment_n).ID = t1;
        %collection(experiment_n).name = Protocol.name{protocol_index};
        collection(experiment_n).ExperimentTime = sub(1).time(end);
        collection(experiment_n).aSD_time = Protocol.aSD_time(protocol_index);
%         collection(experiment_n).Valley_time = Protocol.Valley_time(protocol_index);
        collection(experiment_n).SW_time = Protocol.SW_time(protocol_index);
        collection(experiment_n).OGD_time = Protocol.OGD_time(protocol_index);
        collection(experiment_n).all_data = sub;
        collection(experiment_n).wash_delay = Protocol.wash_delay(protocol_index);
        collection(experiment_n).wash_time = Protocol.wash_time(protocol_index);
        collection(experiment_n).age = Protocol.age(protocol_index);
        
        filepath = [save_folder '\MP_events\' num2str(t1) '_MP_events.mat'];
        if exist(filepath) == 2
            clear event_table
            load(filepath, 'event_table');
            if ismember('Valley_time',event_table.Properties.VariableNames)
                collection(experiment_n).Valley_time = event_table.Valley_time;
            else
                collection(experiment_n).Valley_time = nan;
            end
        end
        
%         t1
%         protocol_index
        Protocol.abf_file_path{protocol_index};
        [~,name,~] = fileparts(Protocol.abf_file_path{protocol_index});
        collection(experiment_n).name = name;
        Status = Protocol.Status_0_unknown_1_outside_out_2_Survived_(protocol_index);
        if Status == 0
            st_text = 'unknown';
        elseif Status == 1
            st_text = 'outside_out';
        elseif Status == 2
            st_text = 'Survived';
        else
            st_text = 'NaN';
        end
        collection(experiment_n).spikes = Status;
        collection(experiment_n).Status = st_text;
    end
     delete(wb)
     sub = rmfield(sub, 'data');
     sub = rmfield(sub, 'time');
end