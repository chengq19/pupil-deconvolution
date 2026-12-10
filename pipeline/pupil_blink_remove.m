% Purpose:
% 1. To remove segments of data with eye blinks

clear all;
clc;

%% Define Experiment Session

standard_dur = 210; %120/170/210 standard duration
shift_method = 'Vert_Shift'; % Horz_Shift/Vert_Shift

%% Setting up file directories

samples_fd = [cd filesep 'Raw Data (MAT)' filesep num2str(standard_dur) '_ms' filesep shift_method];
blink_remove_fd = [cd filesep '1_Blink_Removed' filesep num2str(standard_dur) '_ms' filesep shift_method];

if (~exist(blink_remove_fd, 'dir'))
    mkdir(blink_remove_fd);
end

% Specify Subjects to Analyse
xls_file = [cd filesep 'Subject List for Analysis.xlsx'];
subj_list_all = xlsread(xls_file, shift_method);

[rows, cols] = find(subj_list_all(1,:) == standard_dur);
subj_list_temp = subj_list_all(2:end, cols);
subj_list = subj_list_temp(~isnan(subj_list_temp)); % remove rows with NaN

n_sub = size(subj_list,1);

cd ../..
events_fd = [cd filesep 'Raw Data (Events)' filesep num2str(standard_dur) '_ms' filesep shift_method];

% Other Experiment Parameters
edfblk = cellstr(['a'; 'b'; 'c']);
ntrials = 180;
n_block = size(edfblk,1);

%% Identifying the rows (blinks datapts) to be eliminated and eliminating
% them at the same time

for i_sub = 1:n_sub
    
    subject = num2str(subj_list(i_sub,:));
    
    for i_blk = 1:n_block
        
        % open events .asc file
        blk = char(edfblk(i_blk,:));
        evt_path = [events_fd filesep num2str(subject) filesep 'B' num2str(i_blk) filesep 'Sub_', num2str(subject), blk, '.asc'];
        fid = fopen(evt_path);
        evt_data = textscan(fid, '%s', 'Delimiter', '\n');
        fclose(fid);
        
        % open samples .mat file
        samp_data_path = [samples_fd filesep num2str(subject) filesep 'Sample_Data_', num2str(subject), blk, '.mat'];
        load (samp_data_path);
        
        blink_datapt = [];
        blinkflag = [];
        
        % find start and end of eye blinks data points
        for line = 1:length(evt_data{:})
            
            if ~isempty( strfind(evt_data{:}{line,1}, 'SSACC') )   %found start of saccade
                
                curr_str = strsplit(strtrim(evt_data{:}{line,1}));
                data_pt_start = str2double(curr_str{3,:});
                
                ind = line;
                
                while isempty(strfind(evt_data{:}{ind,1}, 'ESACC')) %as long as ESACC not found, keep going down .asc file
                    ind = ind + 1;
                    if ~isempty(strfind(evt_data{:}{ind,1}, 'SBLINK')) || ~isempty( strfind(evt_data{:}{ind,1}, 'EBLINK') )
                        blinkflag = 1; % blink detected, not a saccade but blink encapsulated within saccade
                    end
                end
                
                if blinkflag == 1
                    curr_str = strsplit(strtrim(evt_data{:}{ind,1}));
                    data_pt_end = str2double(curr_str{4,:});
                    blink_datapt = [blink_datapt; data_pt_start data_pt_end]; % data interval range that was removed for each blk and subject
                    blinkflag = []; % reset blinkflag
                end
                
            end
        end
        
        % removing eye blinks from sample data using identified datapoints from event data
        for i_blink = 1:size(blink_datapt,1)
            
            blink_start = blink_datapt(i_blink, 1);
            blink_end = blink_datapt(i_blink, 2);
            
            [r_s] = find(data_raw(:,1) == blink_start);
            [r_e] = find(data_raw(:,1) == blink_end);
            
            data_raw(r_s:r_e,:) = [];
            
        end

        data_blink_del = data_raw;
        blink_matdir = [blink_remove_fd filesep num2str(subject)];
        
        if (~exist(blink_matdir, 'dir'))
            mkdir(blink_matdir);
        end
        
        blink_matpath = [blink_matdir filesep 'blink_index_' num2str(subject), blk, '.mat'];
        save(blink_matpath, 'blink_datapt');
        
        data_rem_path = [blink_matdir filesep 'blink_removed_' num2str(subject), blk, '.mat'];
        save(data_rem_path, 'data_blink_del');
        
    end
end




