function file = iconFile(iconsDir, name, theme)
%ICONFILE  Full path of one of Quant4D's button icons, drawn for a light or dark theme.
%
%   The icons are the Python version's set (Phosphor and Material Design Icons glyphs, and
%   three drawn for Quant4D), as SVG files: dark glyphs for light themes in `icons`, light
%   glyphs for dark themes in `icons/dark`. An icon without a dark copy uses the light one.
%
% Parameters:
%    iconsDir (str) : the `icons` folder next to the apps
%    name (str) : file name, e.g. "save.svg"
%    theme (str) : "light" or "dark" (see quant4d.figureTheme)
%
% Returns:
%    file (char) : full path of the icon file

    arguments
        iconsDir {mustBeTextScalar}
        name {mustBeTextScalar}
        theme {mustBeTextScalar} = "light"
    end

    file = fullfile(iconsDir, name);
    if string(theme) == "dark"
        dark = fullfile(iconsDir, "dark", name);
        if isfile(dark)
            file = dark;
        end
    end
    file = char(file);
end
