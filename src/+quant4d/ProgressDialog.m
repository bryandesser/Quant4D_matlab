classdef ProgressDialog < handle
%PROGRESSDIALOG Progress bar shown inside one of the app's windows.
%
% Wraps uiprogressdlg with the small interface Quant4D used with waitbar():
%   d = quant4d.ProgressDialog(figs, msg, title, interruptible)
%   d.update(fraction, msg)      % instead of waitbar(fraction, d, msg)
%   d.Cancelled                  % true once Cancel was pressed (interruptible only)
%   d.DeleteFcn = fcn            % fcn(d, []) or {fcn, args...}, run on delete(d)
%   delete(d)                    % closes the dialog
%
% `figs` lists candidate windows in order of preference; the dialog opens on the
% first one that is visible (uiprogressdlg refuses hidden figures). With no visible
% window it shows nothing and the task runs on, never cancelled.
%
% waitbar() opens a separate Java figure; on Windows without a GPU (software
% rendering) that ran Java out of memory during image saving, so the dialog
% now lives in an existing uifigure instead.

    properties
        DeleteFcn = []
    end

    properties (SetAccess = private)
        Dialog = []
        Figure = []     % window the dialog lives on
    end

    properties (Dependent, SetAccess = private)
        Cancelled
    end

    methods
        function obj = ProgressDialog(figs, msg, title, interruptible)
            arguments
                figs
                msg {mustBeText} = ""
                title {mustBeText} = ""
                interruptible (1,1) logical = false
            end
            fig = quant4d.ProgressDialog.firstVisible(figs);
            if isempty(fig)
                return
            end
            % uninterruptible: indeterminate bar, no Cancel button;
            % interruptible: determinate bar (see update) with a Cancel button
            obj.Figure = fig;
            obj.Dialog = uiprogressdlg(fig, ...
                "Message", msg, ...
                "Title", title, ...
                "Indeterminate", ~interruptible, ...
                "Cancelable", interruptible);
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
            % Cancel pressed, or its window was closed (deleting a figure does
            % not delete its uiprogressdlg, so check the window too).
            % No dialog at all (no visible window): never cancelled.
            if isempty(obj.Dialog)
                tf = false;
            else
                tf = ~obj.isOpen() || obj.Dialog.CancelRequested;
            end
        end

        function delete(obj)
            fcn = obj.DeleteFcn;
            obj.DeleteFcn = [];
            if obj.isOpen()
                close(obj.Dialog);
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
            tf = ~isempty(obj.Dialog) && isvalid(obj.Dialog) && isvalid(obj.Figure);
        end
    end

    methods (Static, Access = private)
        function fig = firstVisible(figs)
            fig = [];
            for f = reshape(figs, 1, [])
                if isa(f, "matlab.ui.Figure") && isvalid(f) && f.Visible == "on"
                    fig = f;
                    return
                end
            end
        end
    end
end
