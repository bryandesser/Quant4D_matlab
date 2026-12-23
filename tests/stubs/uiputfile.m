function varargout = uiputfile(varargin)
%UIPUTFILE  Test stub. Outside a test run it calls the real uiputfile. In a test it logs the
%   filters (the first one first) and the suggested name, and returns the queued "file" path, or
%   0 (= user cancelled).
if ~q4dtest.dialogs("active")
    [varargout{1:nargout}] = q4dtest.callReal("uiputfile", varargin{:});
    return
end
filters = "";
if nargin >= 1 && iscell(varargin{1})
    filters = strjoin(string(varargin{1}(:, 1)'), ";");
end
suggested = "";
if nargin >= 3
    suggested = string(varargin{3});
end
q4dtest.dialogs("log", "putfile", filters + "|" + suggested, "uiputfile");
p = string(q4dtest.dialogs("next", "file", ""));
if p == ""
    varargout = {0, 0, 0};
    return
end
[d, name, ext] = fileparts(p);
varargout = {char(name + ext), char(d + filesep), 1};
end
