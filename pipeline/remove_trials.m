% Purpose
% 1. To remove trials with saccades out of the pupil dilation analysis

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

cd ..

sacc_trial_fd = [cd filesep 'PSS Analysis' filesep 'Behaviour Data' filesep num2str(standard_dur) '_ms' filesep shift_method];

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

%% Removal of trials with saccades

for i_sub = 1:n_sub
    
    subject = subj_list(i_sub);
    
    for i_eccen = 1:n_eccent
        
        eccen = eccen_cond(i_eccen);
        
        % load trial_omission matrix 
        trial_omit_sacc_path = [sacc_trial_fd filesep num2str(subject) filesep 'trial_omission_merg_new.mat'];
        load (trial_omit_sacc_path)
        
        curr_sacc_trial_omit = omitted_trial_new{i_eccen};
        
        for i_omit_sacc = 1:size(curr_sacc_trial_omit,1)
            
            curr_tar_dur = curr_sacc_trial_omit(i_omit_sacc,5);
            curr_blk = curr_sacc_trial_omit(i_omit_sacc,2);
            curr_trial_del = curr_sacc_trial_omit(i_omit_sacc,3) + (curr_blk-1)*180;
            
            file_del_sacc_path = [epoch_data_fd filesep num2str(subject) filesep num2str(eccen) '_deg_org' filesep num2str(curr_tar_dur) '_ms' filesep 'Eccent_' num2str(eccen) '_Trial_' num2str(curr_trial_del, '%03d') '.mat'];
            
            if exist(file_del_sacc_path, 'file')
                delete(file_del_sacc_path)
            else 
                fprintf('Sacc - Subject %d, Eccentricity %d, Target Duration %d, Trial No %d does not exist \n', subject, eccen, curr_tar_dur, curr_trial_del)
            end
            
        end
    end
end
         
%% Removal of trials with eyeblinks occuring at standards

for i_sub = 1:n_sub
    
    subject = subj_list(i_sub);
    
    % load file
    trial_blink_path = [epoch_data_fd filesep num2str(subject) filesep 'std_target_check_file.mat'];
    load(trial_blink_path)
    
    for i_blk = 1:n_block
        
        curr_blk_blink = standard_chk{i_blk};
        
        row_blink_all = find(curr_blk_blink(:,3)==1);
        
        if ~isempty(row_blink_all)

            for i_row_blink = 1:size(row_blink_all,1)
                
                curr_row_blink = row_blink_all(i_row_blink);
                
                % getting all the necessary information for filename to
                % delete
                tar_dur_curr = curr_blk_blink(curr_row_blink,5);
                eccent_curr = curr_blk_blink(curr_row_blink,4);
                trial_no_curr = (i_blk-1)*180 + curr_row_blink;
                
                file_del_blink_path = [epoch_data_fd filesep num2str(subject) filesep num2str(eccent_curr) '_deg_org' filesep num2str(tar_dur_curr) '_ms' filesep 'Eccent_' num2str(eccent_curr) '_Trial_' num2str(trial_no_curr, '%03d') '.mat'];
                
                if exist(file_del_blink_path, 'file')
                    delete(file_del_blink_path)
                else
                    fprintf('Standard Blink - Subject %d, Eccentricity %d, Target Duration %d, Trial No %d does not exist \n', subject, eccent_curr, tar_dur_curr, trial_no_curr)
                end 
                
            end
        end
    end
end
        
%% Removal of trials with eyeblinks occuring at targets

for i_sub = 1:n_sub
    
    subject = subj_list(i_sub);
    
    % load file
    trial_blink_path = [epoch_data_fd filesep num2str(subject) filesep 'std_target_check_file.mat'];
    load(trial_blink_path)
    
    for i_blk = 1:n_block
        
        curr_blk_blink = target_chk{i_blk};
        
        row_blink_all = find(curr_blk_blink(:,3)==1);
        
        if ~isempty(row_blink_all)

            for i_row_blink = 1:size(row_blink_all,1)
                
                curr_row_blink = row_blink_all(i_row_blink);
                
                % getting all the necessary information for filename to
                % delete
                tar_dur_curr = curr_blk_blink(curr_row_blink,5);
                eccent_curr = curr_blk_blink(curr_row_blink,4);
                trial_no_curr = (i_blk-1)*180 + curr_row_blink;
                
                file_del_blink_path = [epoch_data_fd filesep num2str(subject) filesep num2str(eccent_curr) '_deg_org' filesep num2str(tar_dur_curr) '_ms' filesep 'Eccent_' num2str(eccent_curr) '_Trial_' num2str(trial_no_curr, '%03d') '.mat'];
                
                if exist(file_del_blink_path, 'file')
                    delete(file_del_blink_path)
                else
                    fprintf('Target Blink - Subject %d, Eccentricity %d, Target Duration %d, Trial No %d does not exist \n', subject, eccent_curr, tar_dur_curr, trial_no_curr)
                end 
                
            end
        end
    end
end    
    
 
