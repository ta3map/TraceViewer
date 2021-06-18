function PlotMeanTrace(collection_of_mean, type_number, AD_after_OGD_Time)

group_data = collection_of_mean(type_number).data;
group_time = collection_of_mean(type_number).time + AD_after_OGD_Time;
plot(group_time, group_data, 'linewidth', 2, 'color', [0 0 0], 'DisplayName', ['mean trace'])
    