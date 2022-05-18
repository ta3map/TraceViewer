function TraceViewer

clear all
disk = 'D';
main_folder = [disk ':\Neurolab\Ischemia YG\'];
save_folder =  [main_folder 'Data\Traces'];
TV_catalogue = [main_folder 'analysis\TraceViewer']
cd(TV_catalogue)
trace_viever_data_file = 'trace_viever_data.mat';
groups = readtable('groups.xls');
   
if not(exist(trace_viever_data_file)==2)

    %cd([main_folder 'analysis'])
    protocol_path = [main_folder 'Protocol\T.xlsx'];
    Protocol = readtable(protocol_path);
    group_number = 1;
    [group_t1_list, t1_list] =  LoadGroup(group_number, groups);
%     groups = readtable([main_folder 'Protocol\groups.xls']);
%     t1_list_groups = groups{:,:};
%     
%     group_t1_list = t1_list_groups(:, group_number);
%     group_t1_list(isnan(group_t1_list)) = [];
%     %group_name = fn(group_number);
%     
%     t1_list = unique(reshape(t1_list_groups.',1,[]),'first');
%     t1_list(isnan(t1_list)) = [];
    
    %% collection of various types of data
    [sub, collection, t1_list] =  CollectTraces(t1_list, Protocol, save_folder);
    %%
    included = false(numel(t1_list), 1);
    [C,ia,ib] = intersect(t1_list, group_t1_list);
    included(ia) = true;
    %% average trace for all types of data
    collection_of_mean = MeanTraces(sub, collection(included));
    %%
    save(trace_viever_data_file)
else
    load(trace_viever_data_file)  
end

%%
AD_after_OGD_Time = (mean([collection(included).aSD_time]) - mean([collection(included).OGD_time]));
group_number = 1;
type_number = 1;
exp_numb = 1;

fn = groups.Properties.VariableNames;
group_name = fn(group_number);
mean_trace_recounted = false;

f = figure(1);
f.Position = [10  50  1200  750];
clf
ax = axes('position', [0.05 0.1 0.65 0.80]);
hold on
PlotAllTraces(type_number, collection_of_mean, collection(included), AD_after_OGD_Time, group_name)
%PlotSelectedTrace(type_number, exp_numb, collection(included), AD_after_OGD_Time, [1 0 0])

% Table
UIx_start = 850;
c18 = uicontrol;
c18.Style = 'text';
c18.FontWeight =  'bold';
c18.String = 'Experiments';
c18.Position = [UIx_start 560 80 30];

% Show mean trace
c8 = uicontrol;
c8.String = 'Show selected';
c8.Style = 'checkbox';
c8.Position = [UIx_start+80 568 150 30];
c8.Value = true;
c8.Callback = @ReDraw;

% https://www.mathworks.com/help//matlab/ref/uitable.html
IDs = t1_list';
uit = uitable(f);
%d = {'Male',true;'Male',true;'Female',false};
%included = true(numel(IDs), 1);
T = table(IDs, included, [collection.age]', {collection.name}');%, {collection.Status}', [collection.spikes]'
uit.Data = table2cell(T);
uit.Position = [UIx_start 100 350 470];
uit.ColumnName = {'ID','Included', 'Age', 'name'};%, 'Status'
uit.ColumnEditable = true;
uit.CellEditCallback = @updateData;
uit.CellSelectionCallback = @UITableCellSelection;

% Type
UItypeBase = 600;
c17 = uicontrol;
c17.Style = 'text';
c17.FontWeight =  'bold';
c17.String = 'Type';
c17.Position = [UIx_start+150 UItypeBase+42 80 30];

c15 = uicontrol;
c15.Style = 'text';
c15.String = sub(type_number).type;
c15.Position = [UIx_start+150 620 80 30];

% select type button
c0 = uicontrol;
c0.String = 'Select';
c0.Position = [UIx_start+165 600 50 30];
c0.Callback = @SelectType;

% Group
UI_group_base = 600;

c16 = uicontrol;
c16.Style = 'text';
c16.FontWeight =  'bold';
c16.String = 'Group';
c16.Position = [UIx_start UI_group_base+42 80 30];

% select group button
c1 = uicontrol;
c1.String = 'Select';
c1.Position = [UIx_start UI_group_base 50 30];
c1.Callback = @SelectGroup;

% save group button
c6 = uicontrol;
c6.String = 'Save';
c6.Position = [UIx_start+50 UI_group_base 50 30];
c6.Callback = @SaveGroup;

c10 = uicontrol;
c10.Style = 'edit';
c10.String = group_name;
c10.Position = [UIx_start UI_group_base+30 80 30];

% delete group
c11 = uicontrol;
c11.String = 'Delete';
c11.Position = [UIx_start+100 UI_group_base 50 30];
c11.Callback = @DeleteGroup;

% group name
% c7 = uicontrol;
% c7.String = ['Current group:' group_name];
% c7.Style = 'text';
% c7.Position = [UIxstart+160 600 80 30];

% select ID button
% c1 = uicontrol;
% c1.String = 'Select ID';
% c1.Position = [UIxstart 600 80 30];
% c1.Callback = @SelectID;

% UI for mean traces
UI_mean_base = 680;

c14 = uicontrol;
c14.Style = 'text';
c14.FontWeight =  'bold';
c14.String = 'Mean traces';
c14.Position = [UIx_start UI_mean_base+22 80 30];

% recount button
c2 = uicontrol;
c2.String = '(Re)count mean trace';
c2.Position = [UIx_start UI_mean_base 150 30];
c2.Callback = @RecountMeanTrace;

% redraw button
c3 = uicontrol;
c3.String = 'automatically';
c3.Style = 'checkbox';
c3.Position = [UIx_start+150 UI_mean_base 100 30];
%c3.Value = false;

c13 = uicontrol;
c13.String = 'Save to table';
c13.Position = [UIx_start+250 UI_mean_base 80 30];
c13.Callback = @Save2table;

% save state
c4 = uicontrol;
c4.String = 'Save state';
c4.Position = [UIx_start+250 600 80 30];
c4.Callback = @SaveState;



% Show mean trace
c5 = uicontrol;
c5.String = 'Show mean trace';
c5.Style = 'checkbox';
c5.Position = [UIx_start+80 UI_mean_base+30 300 30];
c5.Value = true;
c5.Callback = @ReDraw;

% save state
c9 = uicontrol;
c9.String = 'Save picture';
c9.Position = [UIx_start+250 630 80 30];
c9.Callback = @SavePicture;

% compare time-events
c12 = uicontrol;
c12.String = 'Time-event 1';
c12.Position = [UIx_start 70 150 30];
c12.Callback = @TimeEvent1;

c12t = uitable(f);
c12t.Position = [UIx_start 3 300 60];
c12t.ColumnName = {'time','value', 'p-value'};%, 'Status'

c12 = uicontrol;
c12.String = 'Time-event 2';
c12.Position = [UIx_start+150 70 150 30];
c12.Callback = @TimeEvent2;



% callbacks
%% Save to table
    function Save2table(source,event)
        group_data = collection_of_mean(type_number).data;
        group_time = collection_of_mean(type_number).time + AD_after_OGD_Time;
        data_type = sub(type_number).type;
        tempT = table(group_time', group_data');
        tempT.Properties.VariableNames = {'Time_min',data_type};
        writetable(tempT, [TV_catalogue '\Results\' char(group_name) ' mean ' data_type '.xls'])
        c13.String = 'SAVED';
        pause(0.5)
        c13.String = 'Save to table';
    end
%% compare time-events
Time_event1 = [];
DataPoints1 = [];
Time_event2 = [];
DataPoints2 = [];
    function TimeEvent1(source,event)
        if not(mean_trace_recounted)
            RecountMeanTrace()
        end
        c8.Value = false;        
        ReDraw()
        
        Time_event1 = ginput(1);
        Time_event1(:,2) = []
        DataPoints1 = getDataPoints(collection(included), type_number, Time_event1-AD_after_OGD_Time);
        stats_out1 = statistic_procedures(DataPoints1)
        c12t.Data = table2cell(table(Time_event1, stats_out1.string))
    end

    function TimeEvent2(source,event)
        if not(mean_trace_recounted)
            RecountMeanTrace()
        end
        c8.Value = false;        
        ReDraw()
        
        Time_event2 = ginput(1);
        Time_event2(:,2) = []
        DataPoints2 = getDataPoints(collection(included), type_number, Time_event2-AD_after_OGD_Time);
        stats_out1 = statistic_procedures(DataPoints1);
        stats_out2 = statistic_procedures(DataPoints2)
        p = ranksum(DataPoints1,DataPoints2)
        
        %scatter(Time_events(1), stats_out1.median, 'filled','ro')
        %scatter(Time_events(1)+zeros(numel(DataPoints1), 1), DataPoints1)
        %scatter(Time_events(2), stats_out2.median, 'filled','ro')
        Time_events = [Time_event1; Time_event2];
        Strings = [stats_out1.string; stats_out2.string]
        Pvalues = [{''}; {num2str(p)}]
        c12t.Data = table2cell(table(Time_events, Strings, Pvalues))
        %save('data', 'Data')
    end
%% Save picture
    function SavePicture(source,event)
        filename = strcat(group_name, ' group ', collection_of_mean(type_number).type);
        filepath = char(strcat(TV_catalogue, '\Results\', filename, '.svg'));
        saveas(f, filepath)
        filepath = char(strcat(TV_catalogue, '\Results\', filename, '.png'));
        saveas(f, filepath)
    end
%% Delete Group
    function DeleteGroup(source,event)
        groups;
        str_in = c10.String;
        group_number = findColumnByName(groups, str_in); 
        if group_number ==-1
            disp('no such group')
        else
            groups(:,group_number) = [];%table(NaN);% cleaning up column
            disp('group deleted')
        end       
        groups;
        folepath = [main_folder 'analysis\TraceViewer\groups.xls'];
        delete('groups.xls')
        writetable(groups,'groups.xls')
    end
%% Save Group
    function SaveGroup(source,event)
        groups;
        group_t1_list = t1_list(included);
        str_in = c10.String;
        group_number = findColumnByName(groups, str_in); 
        if group_number ==-1
            rows = size(groups, 1);
            newVar = zeros(rows,1)*NaN;% preparing new variable
            for n = 1:numel(group_t1_list)
            newVar(n, 1) = group_t1_list(n);% filling in
            end
            newTable = table(newVar, 'VariableNames',str_in);
            groups = [groups, newTable];
            %groups = addvars(groups,newVar, 'NewVariableNames',str_in);% adding to the table
        else
            groups(:,group_number) = table(NaN);% cleaning up column
            for n = 1:numel(group_t1_list)
            groups(n,group_number) = table(group_t1_list(n));
            end
        end       
        groups;
        writetable(groups,'groups.xls')
        c6.String = 'SAVED';
        pause(0.5)
        c6.String = 'Save';
    end
%% save state callback
    function SaveState(source,event)
        save(trace_viever_data_file);
    end
%% select ID callback
% https://www.mathworks.com/help/matlab/ref/listdlg.html
%     function SelectID(source,event)
%         Included_IDs = IDs(included);
%         fn = num2str(Included_IDs);
%         [indx,tf] = listdlg('PromptString',{'Select ID.'},...
%             'SelectionMode','single','ListString',fn);
% 
%         exp_numb = indx;
%         PlotSelectedTrace(type_number, exp_numb, collection(included), AD_after_OGD_Time)
%         ReDraw()
%     end
%% select group callback
    function SelectGroup(source,event)     
        groups = readtable('groups.xls');
        fn = groups.Properties.VariableNames;
        [group_number,~] = listdlg('PromptString',{'Select Group.'},...
            'SelectionMode','single','ListString',fn);
        group_name = fn(group_number);
        disp([char(group_name) ' group selected'])
        
        [group_t1_list, ~] =  LoadGroup(group_number, groups);
        included(:) = false;
        [C,ia,ib] = intersect(t1_list, group_t1_list);
        included(ia) = true;
        group_t1_list = C;
        
        for i = 1:numel(included)
        uit.Data{i,2} = included(i);
        end
        %c7.String = ['Current group:' group_name];
        c10.String = group_name;
        exp_numb = find(included, 1);
        mean_trace_recounted = false;
        ReDraw()
        %RecountMeanTrace()
    end

%% select type callback
% https://www.mathworks.com/help/matlab/ref/listdlg.html
    function SelectType(source,event)
        fn = {sub.type};
        [indx,tf] = listdlg('PromptString',{'Select type.'},...
            'SelectionMode','single','ListString',fn);

        type_number = indx;
        c15.String = sub(type_number).type;
        ReDraw()
    end
%% Re-count mean trace callback
    function RecountMeanTrace(source,event)
        disp('Recounting...')
        collection_of_mean = MeanTraces(sub, collection(included));
        AD_after_OGD_Time = (mean([collection(included).aSD_time]) - mean([collection(included).OGD_time]));
        %exp_numb = 0; % reset - do not PlotSelectedTrace
        mean_trace_recounted = true;
        ReDraw()
    end
%% Redraw callback
    function ReDraw(source,event)        
        axes(ax);
        cla
        hold on
        
        if c5.Value% plot all traces
            PlotAllTraces(type_number, collection_of_mean, collection(included), AD_after_OGD_Time, group_name)
        end
        
        if mean_trace_recounted
            PlotMeanTrace(collection_of_mean, type_number, AD_after_OGD_Time)
        end
        
        if exp_numb > 0 & c8.Value
            
            highlight_color = [255,0,0]/255;
%             if collection(exp_numb).spikes == 2
%                 highlight_color = [255,0,0]/255;
%             else
%                 highlight_color = [0,0,255]/255;
%             end
            
            if not(included(exp_numb))
                highlight_color = [0.3 0.3 0.3];
            end                     
            
            
            PlotSelectedTrace(type_number, exp_numb, collection, AD_after_OGD_Time, highlight_color)
        end
    end
%% Update
    function updateData(source,event)
        newSelection = [uit.Data{:,2}]';
        %if abs(sum(included - newSelection))>0
        included = newSelection;
        
        if c3.Value
            pause(0.5)
            RecountMeanTrace()            
        end        
    end
%% ID Selection
    function UITableCellSelection(app, event)
        exp_numb = event.Indices(1);
        ReDraw()
    end
end