function selection = uiconfirm(fig, message, title, varargin)
%UICONFIRM  Use scripted answers during integration tests.
if ~q4dtest.dialogs("active")
    selection = q4dtest.callReal("uiconfirm", fig, message, title, varargin{:});
    return
end
options = struct(varargin{:});
q4dtest.dialogs("log", "quest", message, title);
selection = char(q4dtest.dialogs("next", "quest", options.Options(options.DefaultOption)));
end
