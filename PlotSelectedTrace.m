function PlotSelectedTrace(type_number, exp_numb, collection, AD_after_OGD_Time, highlight_color)
    %exp_numb = 1;
    ID = collection(exp_numb).ID;
    data = collection(exp_numb).all_data(type_number).data;
    time = collection(exp_numb).all_data(type_number).time - collection(exp_numb).aSD_time + AD_after_OGD_Time;
    Shift = collection(exp_numb).aSD_time - AD_after_OGD_Time;
    OGD_time = collection(exp_numb).OGD_time - Shift;
    wash_time = collection(exp_numb).wash_time - Shift;    
    aSD_time = collection(exp_numb).aSD_time - Shift;
    SW_time = collection(exp_numb).SW_time - Shift;
    %wash_index = ClosestTimeIndex(wash_time, time);
    %text(wash_time,data(wash_index), 'O')
    plot(time, data, 'DisplayName',num2str(ID), 'color', highlight_color, 'linewidth', 1.2)
    Lines(wash_time, [], [0 0 0], '--');
    Lines(OGD_time, [], [0.5 0.5 0.5], '--');
    Lines(aSD_time, [], [0.0 0 0.5], ':', 1.5);    
    Lines(SW_time, [], [0.5 0 0.0], ':', 1.5);    
    text(time(end), data(end), num2str(ID))