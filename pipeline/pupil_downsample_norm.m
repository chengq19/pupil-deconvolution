% Purpose:
% 1. To downsample data
% 2. Calculate average baseline
% 3. To do normalisation on downsampled data

clear all
clc

%% Define Experiment Session

standard_dur = 120; %120/170/210 standard duration
shift_method = 'Horz_Shift'; % Horz_Shift/Vert_Shift

%% Defining file directories

epoch_data_fd = [cd filesep '2_Epoched' filesep num2str(standard_dur) '_ms' filesep shift_method];
downsample_fd = [cd filesep '3_Downsampled_Normed' filesep num2str(standard_dur) '_ms' filesep shift_method];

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
downsamp_freq = 100; % Hz

%% Averaging baseline, downsampling, data normalization

for i_sub = 1:n_sub
    
    subject = subj_list(i_sub);
    
    %load trial summary
    trial_sum_path = [epoch_data_fd filesep num2str(subject) filesep 'trial_size_summary.mat'];
    load(trial_sum_path)
    
    for i_eccent = 1:n_eccent
        
        eccent = eccen_cond(i_eccent);
        
        for i_dur = 1:n_dur
            
            tar_curr = tar_dur(i_dur)*1000;
            n_trial = trial_size(i_dur,3,i_eccent);
            
            data_in_fd = [epoch_data_fd filesep num2str(subject) filesep num2str(eccent) '_deg_renamed' filesep num2str(tar_curr) '_ms'];
            
            for i_trial = 1:n_trial
                
                data_in_path = [data_in_fd filesep 'Target_' num2str(tar_curr) '_ms_Trial_' num2str(i_trial, '%03d')];
                load(data_in_path);

                base_avg = mean(trial_pupil{1}); % mean of baseline
                
                org_data = trial_pupil{2}; % original data
                
                samp_rate_curr = trial_pupil{3}(:,6); % current sampling rate for the trial
                
                n_down = samp_rate_curr/downsamp_freq; 
                
                redu_data_temp = downsample(org_data,n_down); % downsampled data
                
                time_per_datapt = (1/downsamp_freq)*1000; % in ms
                time_int = (size(redu_data_temp,1))*time_per_datapt;
                timept_reset = [0:time_per_datapt:time_int-1]';
                
                redu_data = [timept_reset redu_data_temp(:,2)]; % downsampled data with recalculated datapoints, onset of standard set as 0
                
                norm_data = [redu_data(:,1) (redu_data(:,2) - base_avg)/base_avg]; % normalised data
                
                pupil_data{1} = base_avg;
                pupil_data{2} = org_data;
                pupil_data{3} = redu_data_temp;
                pupil_data{4} = redu_data;
                pupil_data{5} = norm_data;
                
                data_out_fd = [downsample_fd filesep num2str(subject) filesep num2str(eccent) '_deg_norm' filesep num2str(tar_curr) '_ms'];
                
                if (~exist(data_out_fd, 'dir'))
                    mkdir(data_out_fd)
                end
                
                data_out_path = [data_out_fd filesep 'Target_', num2str(tar_curr), '_ms_Trial_', num2str(i_trial, '%03d'), '.mat'];
                save(data_out_path, 'pupil_data', 'timepoint')
                
            end
        end
    end
end
                

