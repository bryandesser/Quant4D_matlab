function file = windowIcon(kind)
%WINDOWICON  Title-bar icon of a Quant4D window: icons/windows/<kind>.png.
%
% Parameters:
%    kind (str) : app, settings, import, export, diffraction, realspace, mask or com
%
% Returns:
%    file (str) : full path of the PNG

    arguments
        kind {mustBeTextScalar} = "app"
    end
    file = fullfile(fileparts(fileparts(mfilename("fullpath"))), "icons", "windows", kind + ".png");
end
