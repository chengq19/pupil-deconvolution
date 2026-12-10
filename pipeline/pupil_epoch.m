% Purpose:
% 1. To epoch data according to the timepoints that were extracted out in
% pupil_extract.m
% 2. To save extracted sample data in different matix for different trials 

clear all; clc;

%% Define Experiment Session

standard_dur = 120; %120/170/210 standard duration
shift_method = 'Horz_Shift'; % Horz_Shift/Vert_Shift

%%

blink_remove_fd = [cd filesep '1_Blink_Removed' filesep num2str(standard_dur) '_ms' filesep shift_method];
epoch_data_fd = [cd filesep '2_Epoched' filesep num2str(standard_dur) '_ms' filesep shift_method];

% Specify Subjects to Analyse
xls_file = [cd filesep 'Subject List for Analysis.xlsx'];
subj_list_all = xlsread(xls_file, shift_method);

[rows, cols] = find(subj_list_all(1,:) == standard_dur);
subj_list_temp = subj_list_all(2:end, cols);
subj_list = subj_list_temp(~isnan(subj_list_temp)); % remove rows with NaN

n_sub = size(subj_list,1);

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

baseline = 0.2; % in milliseconds
ISI = 0.21;
add_targ_data = 5; % datapoints

%% Epoching

for i_sub = 1:n_sub
    
    subject = subj_list(i_sub,:);
    fprintf('Subject No %d \n', subject)
    
    count = 1;
    
    for i_blk = 1:n_block
        
        blk = char(edfblk(i_blk,:));
        
        % open .mat file with blink removed data
        blink_remove_path = [blink_remove_fd filesep num2str(subject) filesep 'blink_removed_', num2str(subject), blk, '.mat'];
        load(blink_remove_path)
        
        % open data parameters file
        data_sum_path = [epoch_data_fd filesep num2str(subject) filesep 'data_parameters_', num2str(subject), blk, '.mat'];
        load(data_sum_path)
        
        fprintf('Block %s \n', blk)
                
        for i_trial = 1:size(data_sum,1)
            
            fprintf('Trial No %d \n', i_trial)
            
            % target duration
            curr_tar_dur = data_sum(i_trial,5);
            eccent_curr = abs(data_sum(i_trial,3));
            
            % Determine number of datapoints for baseline
            
            samp_rate = data_sum(i_trial,6);
            n_base_datapt = samp_rate*baseline;
            
            % calculating datapoint to start taking baseline
            % (baseline_datapt:standard_curr)
            standard_curr = data_sum(i_trial,8);
            
            base_row_end = find(data_blink_del(:,1) == standard_curr);
            standard_curr_new = standard_curr;
            
            while isempty(base_row_end)
                standard_curr_new = standard_curr_new + 1;
                base_row_end = find(data_blink_del(:,1) == standard_curr_new);
            end
            
            if standard_curr == standard_curr_new
                stan_flag = 0; % match
            else
                stan_flag = 1; % no match
            end
            
            standard_chk_temp(i_trial,:) = [standard_curr standard_curr_new stan_flag eccent_curr curr_tar_dur*1000]; 
      
            base_row_start = base_row_end - n_base_datapt + 1;
            
            stan_row_start = base_row_end + 1 - 20; % taking 20 ms before onset and treating it as 0
            stan_row_end = base_row_end + (standard_dur/1000)*samp_rate + ISI*samp_rate + 1; 
            
            % Identify segments of target with blinks
            targ_curr = data_sum(i_trial,9);
            
            tar_row_start = find(data_blink_del(:,1) == targ_curr);
            targ_curr_new = targ_curr;
            
            while isempty(tar_row_start)
                targ_curr_new = targ_curr_new + 1;
                tar_row_start = find(data_blink_del(:,1) == targ_curr_new);
            end
            
            if targ_curr == targ_curr_new
                targ_flag = 0; % match
            else
                targ_flag = 1; % no match
            end
            
            target_chk_temp(i_trial,:) = [targ_curr targ_curr_new targ_flag eccent_curr curr_tar_dur*1000]; 
            
            tar_row_end = tar_row_start + curr_tar_dur*samp_rate + add_targ_data - 1;
          
            baseline_temp = data_blink_del(base_row_start:base_row_end,:);
            standard_temp = data_blink_del(stan_row_start:stan_row_end,:);
            target_temp = data_blink_del(tar_row_start:tar_row_end,:);
            
            trial_data_all{1} = baseline_temp;
            trial_data_all{2} = [standard_temp; target_temp];
            
            standard = [standard_temp(:,1) standard_temp(:,4)];
            
            target = [target_temp(:,1) target_temp(:,4)];
            
            trial_pupil{1} = baseline_temp(:,4);
            trial_pupil{2} = [standard;target];
            trial_pupil{3} = data_sum(i_trial,1:6);
            
            timepoint = data_sum(i_trial,8:10);
            
            trial_data_fd = [epoch_data_fd filesep num2str(subject) filesep num2str(eccent_curr) '_deg_org' filesep num2str(num2str(curr_tar_dur*1000)) '_ms']; % storing it trial by trial
            
            if (~exist(trial_data_fd, 'dir'))
                mkdir(trial_data_fd);
            end
            
            trial_data_path = [trial_data_fd filesep 'Eccent_' num2str(eccent_curr) '_Trial_' num2str(count, '%03d') '.mat'];
            save(trial_data_path, 'trial_data_all', 'trial_pupil', 'timepoint')
            
            count = count + 1;
            
        end
        
        standard_chk{i_blk} = standard_chk_temp; % to save, check for each participants before proceeding to analysis
        target_chk{i_blk} = target_chk_temp;% to save, check for each participants before proceeding to analysis
        
    end
    
    standard_chk_path = [epoch_data_fd filesep num2str(subject) filesep 'std_target_check_file.mat'];
    save(standard_chk_path, 'standard_chk', 'target_chk');
    
end
    
    
    
