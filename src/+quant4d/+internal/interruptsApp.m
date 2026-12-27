function tf = interruptsApp(stack, root)
%INTERRUPTSAPP  True in a timer callback that fired in the middle of Quant4D's own code.
%   MATLAB runs timer callbacks inside `drawnow`, `pause` and the like. A callback that draws too
%   can then start one draw inside another, and MATLAB can hang (seen in CI: a window was moved
%   while the progress window of an import was being drawn). Such a callback asks here first, and
%   tries again later.
%
%   stack (struct) : dbstack("-completenames"), innermost first. Default: of the caller
%   root (string) : folder of Quant4D's code. Default: the one this file is in
if nargin < 1
    stack = dbstack("-completenames");
end
if nargin < 2
    root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
end
callback = find(contains({stack.name}, 'timercb'), 1);
if isempty(callback)
    tf = false;                 % not in a timer callback
    return
end
% what is below the timer in the stack was running when it fired
below = {stack(callback+1:end).file};
tf = any(startsWith(below, [char(root) filesep]));
end
