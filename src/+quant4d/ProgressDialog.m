classdef ProgressDialog < handle
%PROGRESSDIALOG Progress bar in its own small, free-floating window.
%
% Replaces waitbar() with the same small interface:
%   d = quant4d.ProgressDialog(figs, msg, title, interruptible)
%   d.update(fraction, msg)      % instead of waitbar(fraction, d, msg)
%   d.Cancelled                  % true once Cancel was pressed or the window closed
%   d.DeleteFcn = fcn            % fcn(d, []) or {fcn, args...}, run on delete(d)
%   delete(d)                    % closes the window
%
% The window is centred over the first visible window in `figs`, or over the
% screen if none is visible (the app's windows can be narrow or hidden).
%
% Interruptible: a bar that update() fills, and a Cancel button; closing the
% window also cancels. Uninterruptible: message only, the window ignores close.
%
% The window is built from plain components rather than uiprogressdlg: a
% uiprogressdlg in a freshly created window stayed blank while the app's
% blocking work ran. The constructor returns only once the window is drawn.
% (waitbar() itself ran out of Java memory on Windows without a GPU.)

    properties
        DeleteFcn = []
    end

    properties (SetAccess = private)
        Figure = []             % the dialog's own window
        Indeterminate (1,1) logical = true
        Cancelable (1,1) logical = false
        Value (1,1) double = 0
        CancelButton = []
    end

    properties (Dependent, SetAccess = private)
        Cancelled
        Message
    end

    properties (Access = private)
        Label = []
        Bar = []
        CancelPressed (1,1) logical = false
    end

    methods
        function obj = ProgressDialog(figs, msg, title, interruptible)
            arguments
                figs = []
                msg {mustBeText} = ""
                title {mustBeText} = ""
                interruptible (1,1) logical = false
            end
            obj.Indeterminate = ~interruptible;
            obj.Cancelable = interruptible;
            if interruptible
                sz = [460 170];
            else
                sz = [420 120];
            end

            obj.Figure = uifigure( ...
                "Name", title, ...
                "Position", quant4d.ProgressDialog.centredOn(figs, sz), ...
                "Resize", "off", ...
                "WindowStyle", "alwaysontop", ...
                "HandleVisibility", "off", ...
                "Tag", "Quant4D_ProgressDialog");
            obj.Figure.Icon = quant4d.windowIcon("app");   % also the startup splash
            if interruptible
                obj.Figure.CloseRequestFcn = @(f, ~) delete(f);   % close = cancel
            else
                obj.Figure.CloseRequestFcn = @(~, ~) [];          % cannot be closed
            end

            g = uigridlayout(obj.Figure, [3 2], ...
                "ColumnWidth", {'1x', 90}, ...
                "RowHeight", {'1x', 14, 26}, ...
                "Padding", [16 12 16 12], "RowSpacing", 10);
            obj.Label = uilabel(g, "Text", msg, "WordWrap", "on", ...
                "HorizontalAlignment", "left", "VerticalAlignment", "center");
            obj.Label.Layout.Row = 1;
            obj.Label.Layout.Column = [1 2];

            if interruptible
                obj.Bar = uigridlayout(g, [1 2], "Padding", [0 0 0 0], ...
                    "ColumnSpacing", 0, "RowHeight", {'1x'}, "ColumnWidth", {0, '1x'}, ...
                    "BackgroundColor", [0.88 0.88 0.88]);
                obj.Bar.Layout.Row = 2;
                obj.Bar.Layout.Column = [1 2];
                uipanel(obj.Bar, "BackgroundColor", [0.00 0.45 0.74], "BorderType", "none");
                uipanel(obj.Bar, "BackgroundColor", [0.88 0.88 0.88], "BorderType", "none");

                obj.CancelButton = uibutton(g, "Text", "Cancel", ...
                    "ButtonPushedFcn", @(~, ~) obj.requestCancel());
                obj.CancelButton.Layout.Row = 3;
                obj.CancelButton.Layout.Column = 2;
            else
                g.RowHeight = {'1x', 0, 0};
            end

            % A new window is drawn asynchronously and the caller usually starts
            % blocking work straight away. MATLAB has no "rendered" event, but
            % getframe returns only once the window has been drawn.
            quant4d.internal.trace("progress window: drawnow")
            drawnow
            quant4d.internal.trace("progress window: getframe")
            try
                getframe(obj.Figure);
            catch
                pause(0.5)
            end
            quant4d.internal.trace("progress window: drawn")
        end

        function update(obj, fraction, msg)
            % Set the bar to `fraction` (0..1) and optionally replace the message
            if ~obj.isOpen()
                return
            end
            if ~obj.Indeterminate
                obj.Value = min(max(double(fraction), 0), 1);
                if obj.Value <= 0
                    obj.Bar.ColumnWidth = {0, '1x'};
                elseif obj.Value >= 1
                    obj.Bar.ColumnWidth = {'1x', 0};
                else
                    obj.Bar.ColumnWidth = {sprintf('%.4gx', obj.Value), sprintf('%.4gx', 1 - obj.Value)};
                end
            end
            if nargin > 2
                obj.Label.Text = msg;
            end
            drawnow limitrate   % also lets a Cancel click through
        end

        function m = get.Message(obj)
            if isempty(obj.Label) || ~isvalid(obj.Label)
                m = "";
            else
                m = string(obj.Label.Text);
            end
        end

        function tf = get.Cancelled(obj)
            % Cancel pressed, or the window was closed
            tf = ~obj.isOpen() || obj.CancelPressed;
        end

        function delete(obj)
            fcn = obj.DeleteFcn;
            obj.DeleteFcn = [];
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
        function requestCancel(obj)
            obj.CancelPressed = true;
            if isvalid(obj.CancelButton)
                obj.CancelButton.Text = "Cancelling ...";
                obj.CancelButton.Enable = "off";
            end
        end

        function tf = isOpen(obj)
            tf = ~isempty(obj.Figure) && isvalid(obj.Figure);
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
