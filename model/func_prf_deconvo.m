% perform deconvolution on normalised data to create a hypothetical
% pupillary response function

function [hypo_func,fval,exitflag,output,x_pred,SSE] = func_prf_deconvo(norm_pupil_size,h_pupil,pulse_loc)

[est_param,fval,exitflag,output,x_pred,SSE]  = func_pupil_optim_slope(norm_pupil_size,h_pupil,pulse_loc);

for i = 1:size(est_param,2)
    
    hypo_func(i) = est_param(i);
    
end

