function [est_param,fval,exitflag,output,x_pred,SSE]  = func_pupil_optim_slope(norm_pupil_size,h_pupil,pulse_loc)

% global n_pulse input_length x_actual h_pupil 
% unnecessary to define global variables as variables as nested functions
% would be able to access all variables created in the parent function
x_actual = (norm_pupil_size)';

% create identity matrix of ones
n_pulse = length(pulse_loc);
ui = eye(n_pulse+1,n_pulse+1);

% set constraints
strength_ci = zeros(1,n_pulse);
slope_ci = -5;
ci = [strength_ci slope_ci]';

% Set starting point
strength_min = 0.1;
strength_max = 0.5;
strength_start = strength_min + rand(1,n_pulse)*(strength_max-strength_min);

% slope_min = -1;
% slope_max = -0.5;
% slope_start = slope_min + rand(1)*(slope_max-slope_min);
slope_start = -2;

startpoint = [strength_start slope_start]';

% set starting point again if not in feasible zone
tmp = ui*startpoint - ci;

while prod(tmp) <= 0
    
    strength_min = 0.1;
    strength_max = 0.5;
    strength_start = strength_min + rand(1,n_pulse)*(strength_max-strength_min);
    
%     slope_min = -1;
%     slope_max = -0.5;
%     slope_start = slope_min + rand(1)*(slope_max-slope_min);
    slope_start = -2;
    
    startpoint = [strength_start slope_start]';
    tmp = ui*startpoint - ci;
    
end

startpoint = startpoint';

fit_model = @err_func;

% defining options
% Generally set tolerances such as TolFun and TolX to be well above eps,
% and usually above 1e-14. Setting small tolerances does not always result in accurate results. 
% Instead, a solver can fail to recognize when it has converged, and can continue futile iterations. 
% A tolerance value smaller than eps effectively disables that stopping condition.
% A tolerance is a threshold which, if crossed, stops the iterations of a solver.

% For fmincon
% TolX: lower bound on the size of the step, default 1e-10
% TolFun:lower bound on the change in the value of the objective function during a step, default 1e-6
% TolCon:upper bound on the magnitude of any constraint functions. Default 1e-6
% options = optimset('Algorithm', 'interior-point','MaxFunEvals', 1e14, 'MaxIter', 1e14, 'TolFun', 1e-6, 'TolX', 1e-10, 'TolCon', 1e-6);

% For fminsearch
% TolFun and TolX default is 1e-4

options = optimset('MaxFunEvals', 1e20, 'MaxIter', 1e20, 'TolFun', 1e-11, 'TolX', 1e-11);

[est_param,fval,exitflag,output] = fminsearchbnd(fit_model, startpoint, ci, [], options);
% [est_param,fval,exitflag,output] = fmincon(fit_model, startpoint,[], [], [], [], ci, [], [], options);

[SSE, x_pred] = err_func(est_param); % to pull out SSE and x_pred

% defining the function to reduce
    function [SSE, x_pred] = err_func(params)
        
        x_pred = pupil_model_strength(h_pupil,params);
        SSE = sum((x_pred - x_actual).^2);
        
    end

    function x_pred = pupil_model_strength(h_pupil,params)
        
        % defining the actual function to fit
        
        strength = params(1:n_pulse);
        slope = params(n_pulse+1);
        
        i_strength = zeros(1,size(h_pupil,1));
        i_strength(pulse_loc) = strength;
        
        h_pupil = h_pupil';
        
        % function for fit
        conv_data_temp = conv(i_strength, h_pupil); % perform convolution, convolution by polynomial multiplication analogous to convolution by fft in R
        l = (1:1:size(conv_data_temp,2));
        temp_slope = conv(l, slope);
        x_pred = conv_data_temp + temp_slope;
%         x_pred = conv_data_temp + l.*slope;
        
        x_pred = x_pred(1:size(h_pupil,2));
        
    end

end