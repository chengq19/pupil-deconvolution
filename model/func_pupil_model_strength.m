function [x_pred i_strength] = func_pupil_model_strength(h_pupil,params,n_pulse,pulse_loc)

% defining the actual function to fit

strength = params(1:n_pulse);
slope = params(n_pulse+1);

i_strength = zeros(1,size(h_pupil,1));
i_strength(pulse_loc) = strength;

h_pupil = h_pupil';

% function for fit
conv_data_temp = conv(i_strength, h_pupil); % perform convolution, convolution by polynomial multiplication analogous to convolution by fft in R
l = (1:1:size(conv_data_temp,2));
x_pred = conv_data_temp + l.*slope;

x_pred = x_pred(1:size(h_pupil,2));

end