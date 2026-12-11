function restore = dialogIcon(kind)
%DIALOGICON  Give the dialogs MATLAB opens (questdlg, listdlg, msgbox, errordlg...) a Quant4D
%   title-bar icon instead of MATLAB's: sets the default figure Icon until `restore` is
%   cleared or goes out of scope.
%
%   restore = quant4d.dialogIcon();   % then open the dialog
%
% Parameters:
%    kind (str) : window icon, see quant4d.windowIcon (default "app")
%
% Returns:
%    restore (onCleanup) : puts the previous default back

    arguments
        kind {mustBeTextScalar} = "app"
    end
    restore = onCleanup(@() []);
    try
        old = get(groot, "DefaultFigureIcon");
        set(groot, "DefaultFigureIcon", quant4d.windowIcon(kind));
        restore = onCleanup(@() set(groot, "DefaultFigureIcon", old));
    catch
        % figures of this MATLAB release have no Icon default: keep MATLAB's icon
    end
end
