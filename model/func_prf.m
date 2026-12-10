% Hoeks and Levelt pupillary response function
% Erlang gamma function 

% n + 1 = no of layers
% t_max = posiion of the response maximum
% f = scaling factor
% parameters n and t_max fix the form of the Erlang gamma function

function h_pupil = func_prf(time)

n = 10.1;
t_max = 930;
s = 1/(10^27);

if time <= 0
    
    h_pupil = 0;
    
else
    
    h_pupil = s*(time^n)*exp((-n*time)/t_max);
    
end

end