% demo_recover_known_pulses.m
%
% A self-contained check that the deconvolution does what it claims: build a
% pupil trace from pulses of known strength, add noise, then recover the
% pulses and compare them with the values used to generate the trace.
%
% This needs no participant data. Run it from this folder.


clear all                                                                  
clc

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'model'));

if exist('fminsearchbnd', 'file') ~= 2
    error(['fminsearchbnd was not found on the path. It is a third-party ' ...
           'function by John D''Errico; see the README for where to get it.']);
end

%% Ground truth

dt             = 10;                 % sample interval, ms
timept         = (0:dt:2000)';       % one trial, 2 s
n_samp         = numel(timept);

pulse_loc      = [5 60];             % sample indices of the two pulses
true_strength  = [0.35 0.22];
true_slope     = -1e-5;              % slow baseline drift
noise_sd       = 2e-4;

n_pulse        = numel(pulse_loc);
n_iter         = 20;                 % the fit is restarted from random seeds

%% Build the synthetic trace

h_pupil = zeros(n_samp,1);
for i_timept = 1:n_samp
    h_pupil(i_timept) = func_prf(timept(i_timept));
end

i_strength            = zeros(1, n_samp);
i_strength(pulse_loc) = true_strength;

conv_full       = conv(i_strength, h_pupil');
x_clean         = conv_full(1:n_samp) + (1:n_samp) * true_slope;
norm_pupil_size = (x_clean + noise_sd * randn(1, n_samp))';

%% Recover the pulses

fit_param = zeros(n_iter, n_pulse + 1);
SSE_all   = zeros(n_iter, 1);

for i_iter = 1:n_iter
    [hypo_func, ~, ~, ~, ~, SSE] = func_prf_deconvo(norm_pupil_size, h_pupil, pulse_loc);
    fit_param(i_iter,:) = hypo_func;
    SSE_all(i_iter,:)   = SSE;
    fprintf('Iteration %d of %d, SSE %.4g\n', i_iter, n_iter, SSE);
end

params     = mean(fit_param, 1);
recovered  = params(1:n_pulse);
rec_slope  = params(n_pulse + 1);
x_pred     = func_pupil_model_strength(h_pupil, params, n_pulse, pulse_loc);

%% Report

fprintf('\n');
fprintf('                pulse 1    pulse 2      slope\n');
fprintf('  true       : %8.4f   %8.4f   %10.3g\n', true_strength(1), true_strength(2), true_slope);
fprintf('  recovered  : %8.4f   %8.4f   %10.3g\n', recovered(1), recovered(2), rec_slope);
fprintf('  abs. error : %8.4f   %8.4f\n', ...
        abs(recovered(1) - true_strength(1)), abs(recovered(2) - true_strength(2)));
fprintf('\n  mean SSE over %d restarts: %.4g\n', n_iter, mean(SSE_all));

%% Plot

figure;

subplot(2,1,1);
plot(timept, norm_pupil_size, 'LineWidth', 1.5); hold on
plot(timept, x_pred, 'LineWidth', 2);
xlabel('Time (ms)'); ylabel('Pupil dilation (normalised)');
legend('Synthetic trace (with noise)', 'Model fit', 'Location', 'NorthWest');
title('Trace and fit');

subplot(2,1,2);
bar([true_strength(:) recovered(:)]);
set(gca, 'XTickLabel', {'pulse 1', 'pulse 2'});
ylabel('Strength');
legend('True', 'Recovered', 'Location', 'NorthEast');
title('Pulse strengths used to build the trace, and those recovered from it');
