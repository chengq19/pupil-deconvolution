clear all; 
clc;

%% Define Experiment Session

standard_dur = 120; %120/170/210 standard duration
shift_method = 'Horz_Shift'; % Horz_Shift/Vert_Shift

%% Defining file directories

deconv_fd = [cd filesep '4_Deconvolved' filesep num2str(standard_dur) '_ms' filesep shift_method];
dvp_fd = [deconv_fd filesep 'Figures' filesep 'Model_Vs_Data_Plots'];

if (~exist(dvp_fd, 'dir'))
    mkdir(dvp_fd);
end

pupil_streng_fd = [deconv_fd filesep 'Figures' filesep 'Pupil_Strength_Plots'];

if (~exist(pupil_streng_fd, 'dir'))
    mkdir(pupil_streng_fd);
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
n_trials = 30; %trials per condition
pulse_loc = [2 35];

%%

for i_sub = 1:n_sub
    
    subject = subj_list(i_sub);
    
    for i_eccent = 1:n_eccent
        
        eccent = eccen_cond(i_eccent);
        data_in_fd = [deconv_fd filesep num2str(subject) filesep 'Sub_' num2str(subject) '_Eccent_' num2str(eccent) '.mat'];
        
        load(data_in_fd);
        
        for i_dur = 1:n_dur
            
            tar_curr = tar_dur(i_dur)*1000;
            
            curr_model_data = model_data{i_dur};
            curr_model_pred = model_pred{i_dur};
            
            time_actual = curr_model_data(:,1);
            min_time = min(time_actual);
            max_time = max(time_actual);
            time_datapt = [min_time:50:max_time];
            pupil_size_actual = curr_model_data(:,2);
            
            pupil_size_pred = curr_model_pred(:,2);
            
            figure
            
            % plot actual data
            pupil_actual = plot(time_actual,pupil_size_actual,'g-','linewidth', 3);
            set(gca,'fontsize',16);
            set(gca,'Xtick',time_datapt); % produced a graph with only the specified ticks on the x-axis
            axis([min(time_datapt) max(time_datapt) -0.05 0.05]);
            hold on;
            
            %plot predicted data
            pupil_pred = plot(time_actual,pupil_size_pred, 'LineStyle', '-', 'Color', [1 0.5 0],'linewidth', 3);
            set(gca,'fontsize',16);
            set(gca,'Xtick',time_datapt); % produced a graph with only the specified ticks on the x-axis
            axis([min(time_datapt) max(time_datapt) -0.05 0.05]);
            hold on;
            
            xlabel('Time(ms)');
            ylabel('Pupil Dilation(normalised)');
            title(['Model Vs. Data - Subject ' num2str(subject)]);
            legend ([pupil_actual, pupil_pred], 'Actual Data', 'Predicted Data','Location', 'NorthWest');
            
            data_vs_pred_path = [dvp_fd filesep 'Sub_' num2str(subject) '_Eccent_' num2str(eccent) '_Dur_' num2str(tar_curr) '_ms'];
            hgsave(gcf, data_vs_pred_path);
            saveas(gcf, [data_vs_pred_path '.jpg']);
            
            curr_pulse_streng = pulse_strength{i_dur}(:,2);
            st_dev = std(fit_param_all{i_dur}(:,1:2));
            sem_temp = st_dev/(sqrt(size(curr_pulse_streng,1)));
            
            sem = zeros(1,size(curr_pulse_streng,1));
            sem(pulse_loc) = sem_temp;
            pulse_sem_plus = curr_pulse_streng + sem';
            pulse_sem_minus = curr_pulse_streng - sem';
            
            figure;
            
            % Pulse strength
            pupil_strength = plot(time_actual,curr_pulse_streng, 'LineStyle', '-', 'Color', [1 0.5 0],'linewidth', 3);
            set(gca,'fontsize',16);
            set(gca,'Xtick',time_datapt); % produced a graph with only the specified ticks on the x-axis
            axis([min(time_datapt) max(time_datapt) -0.2 0.9]);
            hold on
            
            % Plot Standard Error
            plot(time_actual, pulse_sem_plus, 'LineStyle', '--', 'Color', [1 0.5 0],'linewidth', 2);
            hold on
            plot(time_actual, pulse_sem_minus, 'LineStyle', '--', 'Color', [1 0.5 0],'linewidth', 2);
            set(gca,'fontsize',16);
            set(gca,'Xtick',time_datapt); % produced a graph with only the specified ticks on the x-axis
            axis([min(time_datapt) max(time_datapt) -0.2 0.9]);
            
            xlabel('Time(ms)');
            ylabel('Pulse Strength');
            title(['Pulse Strength - Subject ' num2str(subject)]);
            legend ([pupil_strength], 'Predicted','Location', 'NorthWest');
            
            pulse_path = [pupil_streng_fd filesep 'Sub_' num2str(subject) '_Eccent_' num2str(eccent) '_Dur_' num2str(tar_curr) '_ms'];
            hgsave(gcf, pulse_path);
            saveas(gcf, [pulse_path '.jpg']);
            
        end
    end
end
            
            
            



























