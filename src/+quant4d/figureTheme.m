function theme = figureTheme(fig)
%FIGURETHEME  "dark" if a figure shows MATLAB's dark theme, else "light".
%
% Parameters:
%    fig (matlab.ui.Figure) : a figure (or any graphics object inside one)
%
% Returns:
%    theme (string) : "light" or "dark"

    theme = "light";
    try
        fig = ancestor(fig, "figure");
        if ~isempty(fig) && isprop(fig, "Theme") && ~isempty(fig.Theme) ...
                && string(fig.Theme.BaseColorStyle) == "dark"
            theme = "dark";
        end
    catch
        % releases or figures without themes: light
    end
end
