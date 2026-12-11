function placeWindows(figs, places)
%PLACEWINDOWS  Move windows to the given positions, skipping any that were closed meanwhile.
%   Run from a timer shortly after startup (Quant4D `place_app_windows()`): App Designer can
%   put a window back at its designed position when it is first drawn.
%
% Parameters:
%    figs (matlab.ui.Figure array) : the windows
%    places (cell) : their [left bottom width height] positions, in the same order
%
% Returns:
%    None

    for k = 1:numel(figs)
        if isvalid(figs(k)) && ~isequal(figs(k).Position, places{k})
            figs(k).Position = places{k};
        end
    end
end
