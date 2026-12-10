% Purpose:
% 1. To read .asc raw data eyelink file
% 2. To write out data in the .txt file from strings into matrix form
% 3. To replace empty fields or fields with dots ('.') with NaN

clear all
clc;

%% Define Experiment Session

standard_dur = 210; %120/170/210 standard duration
shift_method = 'Horz_Shift'; % Horz_Shift/Vert_Shift

%% Setting up file directories

data_mat_fd = [cd filesep 'Raw Data (MAT)' filesep num2str(standard_dur) '_ms' filesep shift_method];

if (~exist(data_mat_fd, 'dir'))
    mkdir(data_mat_fd);
end

xls_file = [cd filesep 'Subject List for Analysis.xlsx'];

% Specify Subjects to Analyse

subj_list_all = xlsread(xls_file, shift_method);
[rows, cols] = find(subj_list_all(1,:) == standard_dur);
subj_list_temp = subj_list_all(2:end, cols);
subj_list = subj_list_temp(~isnan(subj_list_temp)); % remove rows with NaN

n_sub = size(subj_list,1);

cd ../..
samples_fd = [cd filesep 'Raw Data (Samples)']; 

% Other Experiment Parameters
edfblk = cellstr(['a'; 'b'; 'c']);
ntrials = 180;
n_block = size(edfblk,1);

%%

for i_sub = 1:n_sub
    
    subject = num2str(subj_list(i_sub,:));
    
    for i_blk = 1:n_block
        
        blk = char(edfblk(i_blk,:));
        
        sample_path = [samples_fd filesep 'Sub_', num2str(subject), blk, '.asc'];
        fid = fopen(sample_path);
        data_raw_temp = textscan(fid, '%s', 'Delimiter', '\n');
        fclose(fid);

        data_raw = [];   % reset between files
        
        blink_ind = [];
        blinkflag = [];
        
        for i_sampdata = 1:size(data_raw_temp{:},1)
            
            tok = strsplit(strtrim(data_raw_temp{:}{i_sampdata,:}));
            a = tok(1); b = tok(2); c = tok(3); d = tok(4); e = tok(5); f = tok(6);
            data_raw(i_sampdata,1) = str2double(a);
            data_raw(i_sampdata,4) = str2double(d);
            
            if str2double(d) == 0
                data_raw(i_sampdata,2) = NaN;
                data_raw(i_sampdata,3) = NaN;
                data_raw(i_sampdata,5) = NaN;
                data_raw(i_sampdata,6) = NaN;
            elseif strcmp(e, '.') == 1
                data_raw(i_sampdata,2) = str2double(b);
                data_raw(i_sampdata,3) = str2double(c);
                data_raw(i_sampdata,5) = NaN;
                data_raw(i_sampdata,6) = NaN;
            elseif strcmp(e, '.') == 0
                data_raw(i_sampdata,2) = str2double(b);
                data_raw(i_sampdata,3) = str2double(c);
                data_raw(i_sampdata,5) = str2double(e);
                data_raw(i_sampdata,6) = str2double(f);
            end
        end
        
        % store data in folder
        data_raw_fd = [data_mat_fd filesep num2str(subject)];
        
        if (~exist(data_raw_fd, 'dir'))
            mkdir(data_raw_fd);
        end
        
        data_raw_path = [data_raw_fd filesep 'Sample_Data_', num2str(subject), blk, '.mat'];
        save(data_raw_path, 'data_raw');
    end   
end 
        