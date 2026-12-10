% Purpose:
% 1. To extract out timepoints for baseline and experiment duration for the
% different blocks

clear all
clc;

%% Define Experiment Session

standard_dur = 120; %120/170/210 standard duration
shift_method = 'Horz_Shift'; % Horz_Shift/Vert_Shift

%% Setting up file directories

epoch_data_fd = [cd filesep '2_Epoched' filesep num2str(standard_dur) '_ms' filesep shift_method];

if (~exist(epoch_data_fd, 'dir'))
    mkdir(epoch_data_fd);
end

% Specify Subjects to Analyse
xls_file = [cd filesep 'Subject List for Analysis.xlsx'];
subj_list_all = xlsread(xls_file, shift_method);

[rows, cols] = find(subj_list_all(1,:) == standard_dur);
subj_list_temp = subj_list_all(2:end, cols);
subj_list = subj_list_temp(~isnan(subj_list_temp)); % remove rows with NaN

n_sub = size(subj_list,1);

cd ../..
events_fd = [cd filesep 'Results' filesep num2str(standard_dur) '_ms' filesep shift_method];

% Other Experiment Parameters
edfblk = cellstr(['a'; 'b'; 'c']);
ntrials = 180;
n_block = size(edfblk,1);
eccen_cond = [3 6 9];
n_eccent = length(eccen_cond);

if standard_dur == 120
    tar_dur = [0.02 0.06 0.1 0.14 0.18 0.22];
elseif standard_dur == 170
    tar_dur = [0.028 0.085 0.142 0.198 0.255 0.312];
elseif standard_dur == 210
    tar_dur = [0.035 0.105 0.175 0.245 0.315 0.385];
end

n_dur = length(tar_dur);

%%
% Get sampling rate, standard and target onset as well as expt parameters
% and combine then into a single matrix

for i_sub = 1:n_sub
    
    subject = subj_list(i_sub,:);
    
    for i_blk = 1:n_block
        
        blk = char(edfblk(i_blk,:));
        
        % open .mat file with behaviour parameters
        beh_path = [events_fd filesep num2str(subject) filesep 'B' num2str(i_blk) filesep num2str(subject,'%03d'), '-B', num2str(i_blk), '.mat'];
        load(beh_path);
        
        % open events .asc file
        evt_path = [events_fd filesep num2str(subject) filesep 'B' num2str(i_blk) filesep 'Sub_', num2str(subject), blk, '.asc'];
        fid = fopen(evt_path, 'r');
        
        for i_trial = 1:ntrials
            
            curr_trial = i_trial;
            curr_eccent = A(i_trial, 6);
            curr_tar_dur = A(i_trial, 4);
            data_para(i_trial,:) = [i_blk i_trial curr_eccent standard_dur/1000 curr_tar_dur];
            
            str_trial = ['TRIALID ' num2str(curr_trial)];
            str_standard = ['STANDARD Trial No ' num2str(curr_trial)];
            str_target = ['TARGET Trial No ' num2str(curr_trial)];
            
            row_start = 1;
            str = fgetl(fid);
            while isempty(strfind(str, str_trial))
                str = fgetl(fid);
                row_start = row_start + 1;
            end
            
            str_temp = strsplit(strtrim(str));
            trial_start = str2double(str_temp(2,:));
            
            while isempty(strfind(str, 'TRACKING'))
                str = fgetl(fid);
                row_start = row_start + 1;
            end
            
            str_temp = strsplit(strtrim(str));
            samp_rate_curr = str2double(str_temp(6,:)); % column 6 = current sampling rate
            
            while isempty(strfind(str, str_standard))
                str = fgetl(fid);
                row_start = row_start + 1;
            end
            
            str_temp = strsplit(strtrim(str));
            standard_ost = str2double(str_temp(2,:));
            
            while isempty(strfind(str, str_target))
                str = fgetl(fid);
                row_start = row_start + 1;
            end
            
            str_temp = strsplit(strtrim(str));
            target_ost = str2double(str_temp(2,:));
            
            while isempty(strfind(str, 'BLANK SCREEN'))
                str = fgetl(fid);
                row_start = row_start + 1;
            end
            
            str_temp = strsplit(strtrim(str));
            blank_ost = str2double(str_temp(2,:));
            
            datapt_sum(i_trial,:) = [samp_rate_curr trial_start standard_ost target_ost blank_ost];% for what each column means
            
        end
        
        fclose(fid);

        data_sum = [data_para datapt_sum]; % to save
        
        data_sum_fd = [epoch_data_fd filesep num2str(subject)];
        
        if (~exist(data_sum_fd, 'dir'))
            mkdir(data_sum_fd);
        end
        
        data_sum_path = [data_sum_fd filesep 'data_parameters_', num2str(subject), blk, '.mat']; % for each block, still need to combine them together later
        save(data_sum_path, 'data_sum');
        
    end
        
end

