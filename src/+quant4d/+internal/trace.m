function trace(step)
%TRACE  Print a step in the Command Window when the environment variable QUANT4D_TRACE is set.
%   For GUI tests on a CI machine: if MATLAB hangs, the last line in the log says where.
if ~isempty(getenv("QUANT4D_TRACE"))
    fprintf("      trace: %s\n", step);
end
end
