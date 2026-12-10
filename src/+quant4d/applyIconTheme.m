function applyIconTheme(fig)
%APPLYICONTHEME  Swap every Quant4D button icon in a figure to the copy for its current theme.
%
%   Used as the figures' ThemeChangedFcn (see quant4d.fixIconPaths), so the icons follow
%   MATLAB's light and dark themes. Only icons from Quant4D's icon set (SVG files in an
%   `icons` folder or its `dark` subfolder) are changed; window icons and others are left.
%
% Parameters:
%    fig (matlab.ui.Figure) : the figure whose theme changed
%
% Returns:
%    None

    if isempty(fig) || ~isvalid(fig)
        return
    end
    theme = quant4d.figureTheme(fig);
    for obj = reshape(findall(fig), 1, [])
        for prop = ["Icon" "ImageSource"]
            if ~isprop(obj, prop)
                continue
            end
            value = obj.(prop);
            if ~(ischar(value) || isstring(value)) || ~endsWith(string(value), ".svg")
                continue
            end
            [folder, name, ext] = fileparts(char(value));
            [parent, leaf] = fileparts(folder);
            if leaf == "dark"
                folder = parent;
                [~, leaf] = fileparts(folder);
            end
            if leaf ~= "icons"
                continue
            end
            file = quant4d.iconFile(folder, [name ext], theme);
            if ~strcmp(file, value)
                obj.(prop) = file;
            end
        end
    end
end
