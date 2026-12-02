classdef ProgressDialog < handle
%PROGRESSDIALOG Progress bar shown inside one of the app's windows.
%
% Wraps uiprogressdlg with the small interface Quant4D used with waitbar():
%   d = quant4d.ProgressDialog(fig, msg, title, interruptible)
%   d.update(fraction, msg)      % instead of waitbar(fraction, d, msg)
%   d.Cancelled                  % true once Cancel was pressed (interruptible only)
%   d.DeleteFcn = fcn            % fcn(d, []) or {fcn, args...}, run on delete(d)
%   delete(d)                    % closes the dialog
%
% waitbar() opens a separate Java figure; on Windows without a GPU (software
% rendering) that ran Java out of memory during image saving, so the dialog
% now lives in an existing uifigure instead.

    properties
        DeleteFcn = []
    end

    properties (SetAccess = private)
        Dialog = []
    end

    properties (Dependent, SetAccess = private)
        Cancelled
    end

    methods
        function obj = ProgressDialog(fig, msg, title, interruptible)
            arguments
                fig (1,1) matlab.ui.Figure
                msg {mustBeText} = ""
                title {mustBeText} = ""
                interruptible (1,1) logical = false
            end
            % uninterruptible: indeterminate bar, no Cancel button;
            % interruptible: determinate bar (see update) with a Cancel button
            obj.Dialog = uiprogressdlg(fig, ...
                "Message", msg, ...
                "Title", title, ...
                "Indeterminate", ~interruptible, ...
                "Cancelable", interruptible);
        end

        function update(obj, fraction, msg)
            % Set the bar to `fraction` (0..1) and optionally replace the message
            if isempty(obj.Dialog) || ~isvalid(obj.Dialog)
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
            % Cancel pressed, or the dialog went away with its window
            tf = isempty(obj.Dialog) || ~isvalid(obj.Dialog) || obj.Dialog.CancelRequested;
        end

        function delete(obj)
            fcn = obj.DeleteFcn;
            obj.DeleteFcn = [];
            if ~isempty(obj.Dialog) && isvalid(obj.Dialog)
                close(obj.Dialog);
            end
            if iscell(fcn) && ~isempty(fcn)
                fcn{1}(obj, [], fcn{2:end});
            elseif isa(fcn, "function_handle")
                fcn(obj, []);
            end
        end
    end
end
