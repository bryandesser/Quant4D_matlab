classdef ProgressDialog < handle
%PROGRESSDIALOG Progress bar in its own small, free-floating window.
%
% Wraps uiprogressdlg with the small interface Quant4D used with waitbar():
%   d = quant4d.ProgressDialog(figs, msg, title, interruptible)
%   d.update(fraction, msg)      % instead of waitbar(fraction, d, msg)
%   d.Cancelled                  % true once Cancel was pressed or the window closed
%   d.DeleteFcn = fcn            % fcn(d, []) or {fcn, args...}, run on delete(d)
%   delete(d)                    % closes the dialog and its window
%
% The dialog opens in a window of its own (property Figure), centred over the
% first visible window in `figs`, or over the screen if none is visible. The app's
% windows can be narrow or hidden, so the dialog is not drawn inside them.
%
% Interruptible: determinate bar with a Cancel button; closing the window also
% cancels. Uninterruptible: indeterminate bar, no Cancel, the window ignores close.
%
% waitbar() opened a Java figure that ran out of memory on Windows without a GPU
% (software rendering), so this uses a uifigure instead.

    properties
        DeleteFcn = []
    end

    properties (SetAccess = private)
        Dialog = []
        Figure = []     % the dialog's own window
    end

    properties (Dependent, SetAccess = private)
        Cancelled
    end

    properties (Constant, Access = private)
        Size = [460 170]
    end

    methods
        function obj = ProgressDialog(figs, msg, title, interruptible)
            arguments
                figs = []
                msg {mustBeText} = ""
                title {mustBeText} = ""
                interruptible (1,1) logical = false
            end
            obj.Figure = uifigure( ...
                "Name", title, ...
                "Position", quant4d.ProgressDialog.centredOn(figs, obj.Size), ...
                "Resize", "off", ...
                "WindowStyle", "alwaysontop", ...
                "HandleVisibility", "off", ...
                "Tag", "Quant4D_ProgressDialog");
            if interruptible
                obj.Figure.CloseRequestFcn = @(f, ~) delete(f);   % close = cancel
            else
                obj.Figure.CloseRequestFcn = @(~, ~) [];          % cannot be closed
            end
            % uninterruptible: indeterminate bar, no Cancel button;
            % interruptible: determinate bar (see update) with a Cancel button
            obj.Dialog = uiprogressdlg(obj.Figure, ...
                "Message", msg, ...
                "Indeterminate", ~interruptible, ...
                "Cancelable", interruptible);
            % A new window is drawn asynchronously; the caller usually starts blocking
            % work straight away, which left it blank. getframe returns only once the
            % window has been rendered, so wait for it (MATLAB has no "rendered" event).
            drawnow
            try
                getframe(obj.Figure);
            catch
            end
        end

        function update(obj, fraction, msg)
            % Set the bar to `fraction` (0..1) and optionally replace the message
            if ~obj.isOpen()
                return
            end
            if ~obj.Dialog.Indeterminate
                obj.Dialog.Value = min(max(double(fraction), 0), 1);
            end
            if nargin > 2
                obj.Dialog.Message = msg;
            end
        end

        function tf = get.Cancelled(obj)
            % Cancel pressed, or the window was closed (deleting a figure does
            % not delete its uiprogressdlg, so check the window too)
            tf = ~obj.isOpen() || obj.Dialog.CancelRequested;
        end

        function delete(obj)
            fcn = obj.DeleteFcn;
            obj.DeleteFcn = [];
            if obj.isOpen()
                close(obj.Dialog);
            end
            if ~isempty(obj.Figure) && isvalid(obj.Figure)
                delete(obj.Figure);
            end
            if iscell(fcn) && ~isempty(fcn)
                fcn{1}(obj, [], fcn{2:end});
            elseif isa(fcn, "function_handle")
                fcn(obj, []);
            end
        end
    end

    methods (Access = private)
        function tf = isOpen(obj)
            tf = ~isempty(obj.Dialog) && isvalid(obj.Dialog) ...
                && ~isempty(obj.Figure) && isvalid(obj.Figure);
        end
    end

    methods (Static, Access = private)
        function pos = centredOn(figs, sz)
            % Centre a window of size sz over the first visible figure, else the screen
            ref = [];
            for f = reshape(figs, 1, [])
                if isa(f, "matlab.ui.Figure") && isvalid(f) && f.Visible == "on"
                    old = f.Units;
                    f.Units = "pixels";
                    ref = f.Position;
                    f.Units = old;
                    break
                end
            end
            if isempty(ref)
                ref = get(groot, "ScreenSize");
            end
            pos = [ref(1) + (ref(3) - sz(1))/2, ref(2) + (ref(4) - sz(2))/2, sz];
            % keep the whole window on the screen the reference sits on
            mon = get(groot, "MonitorPositions");
            c = ref(1:2) + ref(3:4)/2;
            k = find(c(1) >= mon(:,1) & c(1) < mon(:,1) + mon(:,3) & ...
                     c(2) >= mon(:,2) & c(2) < mon(:,2) + mon(:,4), 1);
            if isempty(k), k = 1; end
            m = mon(k, :);
            pos(1) = min(max(pos(1), m(1)), m(1) + m(3) - sz(1));
            pos(2) = min(max(pos(2), m(2)), m(2) + m(4) - sz(2) - 40);  % room for title bar
            pos = round(pos);
        end
    end
end
