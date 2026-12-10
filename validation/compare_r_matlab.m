% compare_r_matlab.m
%
% Verification that the MATLAB reimplementation of the pupil dilation
% deconvolution reproduces the behaviour of the original R implementation
% (Wierda, van Rijn, Taatgen & Martens), rather than assuming it does.
%
% Both implementations are fitted to the same pupil trace. The comparison is
% made on the residual sum of squares of the predicted trace against the
% measured one, so that the two are judged on the quantity each is actually
% minimising rather than on parameter values alone.
%
% Inputs (both in the working directory):
%   eye_data.csv  - two columns: time (ms), normalised pupil size
%   param_R.csv   - parameter output of the R implementation, one row per
%                   pulse per iteration; column 3 = pulse strength,
%                   column 4 = slope
%
% Requires: ../model on the MATLAB path, and fminsearchbnd (see README).

clear all                                                                  %#ok<CLALL>
clc

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'model'));

%% Parameters

n_iter    = 50;              % deconvolution runs for the MATLAB fit
pulse_loc = 1:5:170;         % 34 pulse locations
n_pulse   = numel(pulse_loc);

%% Load the measured trace

eye_data        = dlmread(fullfile(cd, 'eye_data.csv'));
timept          = eye_data(:,1);
norm_pupil_size = eye_data(:,2);

% Hoeks & Levelt pupillary response function, evaluated at each sample
h_pupil = zeros(numel(timept),1);
for i_timept = 1:numel(timept)
    h_pupil(i_timept) = func_prf(timept(i_timept));
end

%% MATLAB fit

fit_param = zeros(n_iter, n_pulse + 1);
SSE_all   = zeros(n_iter, 1);

t_start = tic;

for i_iter = 1:n_iter

    [hypo_func, ~, ~, ~, ~, SSE] = func_prf_deconvo(norm_pupil_size, h_pupil, pulse_loc);

    fit_param(i_iter,:) = hypo_func;
    SSE_all(i_iter,:)   = SSE;

    fprintf('MATLAB iteration %d of %d completed\n', i_iter, n_iter);

end

t_matlab = toc(t_start);

params_matlab = mean(fit_param, 1);
x_pred_matlab = func_pupil_model_strength(h_pupil, params_matlab, n_pulse, pulse_loc);

%% R fit, read back from file

output_R_raw = dlmread(fullfile(cd, 'param_R.csv'));

% Column 3 holds one strength per pulse per iteration; column 4 repeats the
% slope of that iteration across its pulses. Taking every n_pulse-th entry
% keeps one slope per iteration, in iteration order.
output_R_strength = reshape(output_R_raw(:,3), n_pulse, [])';
output_R_slope    = output_R_raw(1:n_pulse:end, 4);

params_R = mean([output_R_strength output_R_slope], 1);
x_pred_R = func_pupil_model_strength(h_pupil, params_R, n_pulse, pulse_loc);

%% Comparison

x_actual   = norm_pupil_size';
SSE_matlab = sum((x_pred_matlab - x_actual).^2);
SSE_R      = sum((x_pred_R      - x_actual).^2);

fprintf('\n');
fprintf('Residual sum of squares\n');
fprintf('  MATLAB : %.6g  (%d iterations, %.1f s)\n', SSE_matlab, n_iter, t_matlab);
fprintf('  R      : %.6g  (%d iterations)\n', SSE_R, size(output_R_strength,1));
fprintf('  ratio  : %.4f\n', SSE_matlab / SSE_R);

%% Plot both fits against the measured trace

figure;
plot(timept, x_actual, 'LineWidth', 2); hold on
plot(timept, x_pred_matlab, 'LineWidth', 2);
plot(timept, x_pred_R, '--', 'LineWidth', 2);
xlabel('Time (ms)');
ylabel('Pupil dilation (normalised)');
legend('Measured', 'MATLAB fit', 'R fit', 'Location', 'NorthWest');
title('Reimplementation checked against the original');
