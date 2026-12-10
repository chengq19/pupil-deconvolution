% Purpose
% To rename files in ascending order and to delete the existing files

clear all
clc

%% Define Experiment Session

standard_dur = 120; %120/170/210 standard duration
shift_method = 'Horz_Shift'; % Horz_Shift/Vert_Shift

%% Defining file directories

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

%%
for i_sub = 1:n_sub
    
    subject = subj_list(i_sub);
    
    for i_eccent = 1:n_eccent
        
        eccent = eccen_cond(i_eccent);
        
        for i_dur = 1:n_dur
            
            tar_curr = tar_dur(i_dur)*1000;
            
            data_in_path = [epoch_data_fd filesep num2str(subject) filesep num2str(eccent) '_deg_org' filesep num2str(tar_curr) '_ms'];
            data_in_dir = dir(fullfile(data_in_path, '*.mat'));
            trial_no_per_cond = size(data_in_dir,1); % no of trials remaining after the trial omission
            
            data_out_dir = [epoch_data_fd filesep num2str(subject) filesep num2str(eccent) '_deg_renamed' filesep num2str(tar_curr) '_ms'];
            
            if (~exist(data_out_dir, 'dir'))
                mkdir(data_out_dir);
            end
            
%             curr_row = 0 + (i_eccent-1)*n_dur + i_dur;
            
            trial_size_temp(i_dur,:) = [eccent tar_curr trial_no_per_cond];
            
            for i_file = 1:size(data_in_dir, 1)
                
                data_old_name = data_in_dir(i_file).name;
                data_old_path = [data_in_path filesep data_old_name];
                data_new_path = [data_out_dir filesep 'Target_', num2str(tar_curr), '_ms_Trial_', num2str(i_file, '%03d'), '.mat'];
                
                copyfile(data_old_path, data_new_path);
                
            end
        end
        
        trial_size(:,:,i_eccent) = trial_size_temp; %save
        
    end
    
    trial_size_path = [epoch_data_fd filesep num2str(subject) filesep 'trial_size_summary.mat'];
    save(trial_size_path,'trial_size')
    
end



