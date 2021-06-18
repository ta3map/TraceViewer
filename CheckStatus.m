function collection = CheckStatus(collection, Protocol)
    
    avaliable_t1_list = [collection.ID];
    global wb
    wb = waitbar(0,'1','Name','collecting traces...');
    wb.Position = [10 500 270 63];
    experiments = numel(avaliable_t1_list);
    experiment_n = 0;
    for t1 = avaliable_t1_list
        waitbar(experiment_n/experiments,wb,sprintf('%12.9f',''))
        experiment_n = experiment_n+1;
            protocol_index = T_index(t1, Protocol);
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
end
    