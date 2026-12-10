clear all
clc

%% Define Experiment Session

standard_dur = 120; %120/170/210 standard duration
shift_method = 'Horz_Shift'; % Horz_Shift/Vert_Shift

%% Define file directories

epoch_data_fd = [cd filesep '2_Epoched' filesep num2str(standard_dur) '_ms' filesep shift_method];
downsample_fd = [cd filesep '3_Downsampled_Normed' filesep num2str(standard_dur) '_ms' filesep shift_method];
deconv_fd = [cd filesep '4_Deconvolved' filesep num2str(standard_dur) '_ms' filesep shift_method];

if (~exist(deconv_fd, 'dir'))
    mkdir(deconv_fd);
end

% Specify Subjects to Analyse
xls_file = [cd filesep 'Subject List for Analysis.xlsx'];
subj_list_all = xlsread(xls_file, shift_method);

[rows, cols] = find(subj_list_all(1,:) == standard_dur);
subj_list_temp = subj_list_all(2:end, cols);
subj_list = subj_list_temp(~isnan(subj_list_temp)); % remove rows with NaN

n_sub = size(subj_list,1);

%% Other Experiment Parameters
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

ISI = 0.21*1000;
downsamp_freq = 100;
period = (1/downsamp_freq)*1000; % in ms
n_iter = 400; % no of iterations to run the pupil deconvolution

%%

for i_sub = 1:n_sub
    
    subject = subj_list(i_sub);
    
    for i_eccent = 1:n_eccent
        
        eccent = eccen_cond(i_eccent);
        
        for i_dur = 1:n_dur
            
            norm_pupil_size_all = [];
            norm_pupil_size = [];
            h_pupil = [];
            
            tar_curr = tar_dur(i_dur)*1000;
            norm_pupil_size_all = [];
            data_in_fd = [downsample_fd filesep num2str(subject) filesep num2str(eccent) '_deg_norm' filesep num2str(tar_curr) '_ms'];
            
            %load trial summary
            trial_sum_path = [epoch_data_fd filesep num2str(subject) filesep 'trial_size_summary.mat'];
            load(trial_sum_path)
            
            n_trial = trial_size(i_dur,3,i_eccent);
            
            for i_trial = 1:n_trial
                
                data_in_path = [data_in_fd filesep 'Target_' num2str(tar_curr) '_ms_Trial_' num2str(i_trial, '%03d') '.mat'];
                load(data_in_path);
                
                norm_pupil_size_temp = pupil_data{5}(:,2);
                norm_pupil_size_all(:,i_trial) = norm_pupil_size_temp;
                
            end
            
            norm_pupil_size = nanmean(norm_pupil_size_all,2);
            timept = pupil_data{5}(:,1);
            
            for i_timept = 1:size(timept,1)
                
                time = timept(i_timept);
                h_pupil(i_timept,:) = func_prf(time);
                
            end
            
            real_loc = [20 20+standard_dur+ISI]; %real_locations
            datapt_stan = floor(real_loc(:,1)/period);
            datapt_tar = floor(real_loc(:,2)/period);
            pulse_loc = [datapt_stan datapt_tar];% pulse locations
            n_pulse = size(pulse_loc,2);
            
            fit_param = [];
            SSE_all = [];
                
            % repeating deconvolution process to obtain stable strength
            % averages of attentional pulses
            for i_iter = 1:n_iter
                
                [hypo_func,fval,exitflag,output,x_pred,SSE] = func_prf_deconvo(norm_pupil_size,h_pupil,pulse_loc); % perform pupil deconvolutuion for each trial
                fit_param_temp(i_iter,:) = hypo_func;
                SSE_all_temp(i_iter,:) = SSE;
                fprintf('Subject No %d - Eccentricity %d degrees, Target Duration %d ms, \n Iteration %d completed \n \n', subject, eccent, tar_curr, i_iter)
                
            end
            
            fit_param(:,:,i_dur) = fit_param_temp; %save
            SSE_all (:,:,i_dur) = SSE_all_temp; %save
            
            avg_fit_param_dur = nanmean(fit_param_temp,1);
            avg_SSE_dur = nanmean(SSE_all_temp,1);
            
            avg_fit_param_all(i_dur,:) = [subject eccent tar_curr avg_fit_param_dur avg_SSE_dur]; %save
            
            [x_pred_avg pulse] = func_pupil_model_strength(h_pupil, avg_fit_param_dur, n_pulse, pulse_loc);
            
            model_pred_temp = [timept x_pred_avg']; % predicted data
            model_pred{i_dur} = model_pred_temp; %save
            
            pulse_str_temp = [timept pulse']; % pulse strengths
            pulse_strength{i_dur} = pulse_str_temp; %save
            
            model_data_temp = [timept norm_pupil_size]; % actual data
            model_data{i_dur} = model_data_temp; %save 
            
        end
        
        model_fd = [deconv_fd filesep num2str(subject)];
        
        if (~exist(model_fd, 'dir'))
            mkdir(model_fd);
        end
        
        model_path = [model_fd filesep 'Eccent_' num2str(eccent) '_model_data.mat'];
        save(model_path,'pulse_strength', 'model_pred', 'model_data', 'pulse_loc');
        
        fit_param_path = [model_fd filesep 'Eccent_' num2str(eccent) '_fit_params.mat'];
        save(fit_param_path, 'fit_param', 'SSE_all', 'avg_fit_param_all');
        
        row_start_eccent = 1 + (i_eccent-1)*n_dur;
        row_end_eccent = n_dur + (i_eccent-1)*n_dur;
        fit_param_eccent(row_start_eccent:row_end_eccent,:) = avg_fit_param_all;
        
    end
    
    row_start_subj = 1 + (i_sub-1)*n_dur*n_eccent;
    row_end_subj = n_dur*n_eccent + (i_sub-1)*n_dur*n_eccent;
    fit_param_all_subj(row_start_subj:row_end_subj,:) = fit_param_eccent;
    
end

%%  Saving data

pupil_summary_fd = [deconv_fd filesep 'Summary Results'];

if (~exist(pupil_summary_fd, 'dir'))
    mkdir(pupil_summary_fd);
end

sum_mat_path = [pupil_summary_fd filesep 'fit_param_all_subj.mat'];
save(sum_mat_path, 'fit_param_all_subj');

sum_xls_path = [pupil_summary_fd filesep 'fit_param_all_subj.xls'];
Header = {'Sub_No', 'Eccentricity', 'Target_Dur', 'Pulse_S', 'Pulse_T', 'Slope', 'SSE'};
xlswrite(sum_xls_path, Header,'Sheet1','A1:G1');
xlswrite(sum_xls_path, fit_param_all_subj(:,:),'Sheet1','A2');

pulse_S = fit_param_all_subj(:,4);
pulse_T = fit_param_all_subj(:,5);

transpose_S_temp = (reshape(pulse_S, 18, 12))';
transpose_T_temp = (reshape(pulse_T, 18, 12))';

transpose_S = [subj_list transpose_S_temp];
transpose_T = [subj_list transpose_T_temp];

sum_xls_path2 = [pupil_summary_fd filesep 'transposed data params.xls'];

Header2 = {'Sub_No', ['Eccent_3_' num2str(tar_dur(:,1)*1000)], ['Eccent_3_' num2str(tar_dur(:,2)*1000)], ['Eccent_3_' num2str(tar_dur(:,3)*1000)]... 
    ['Eccent_3_' num2str(tar_dur(:,4)*1000)], ['Eccent_3_' num2str(tar_dur(:,5)*1000)], ['Eccent_3_' num2str(tar_dur(:,6)*1000)]...
    ['Eccent_6_' num2str(tar_dur(:,1)*1000)], ['Eccent_6_' num2str(tar_dur(:,2)*1000)], ['Eccent_6_' num2str(tar_dur(:,3)*1000)]... 
    ['Eccent_6_' num2str(tar_dur(:,4)*1000)], ['Eccent_6_' num2str(tar_dur(:,5)*1000)], ['Eccent_6_' num2str(tar_dur(:,6)*1000)]...
    ['Eccent_9_' num2str(tar_dur(:,1)*1000)], ['Eccent_9_' num2str(tar_dur(:,2)*1000)], ['Eccent_9_' num2str(tar_dur(:,3)*1000)]... 
    ['Eccent_9_' num2str(tar_dur(:,4)*1000)], ['Eccent_9_' num2str(tar_dur(:,5)*1000)], ['Eccent_9_' num2str(tar_dur(:,6)*1000)]};

xlswrite(sum_xls_path2, Header2,'Standard','A1:S1');
xlswrite(sum_xls_path2, transpose_S(:,:),'Standard','A2');

xlswrite(sum_xls_path2, Header2,'Target','A1:S1');
xlswrite(sum_xls_path2, transpose_T(:,:),'Target','A2');



