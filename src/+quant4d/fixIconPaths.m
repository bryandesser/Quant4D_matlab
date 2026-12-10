function fixIconPaths(app, appdir, xmlname, refresh)
%FIXICONPATHS  Point an app's button icons and images at the `icons` folder next to it.
%
%   The app's XML stores them as bare file names (checked by `buildtool iconPaths`), which
%   resolve only when `icons` is on the MATLAB path, as in the installed app. This sets full
%   paths, in the copy drawn for each window's light or dark theme (quant4d.iconFile), and
%   makes each window swap its icons when its theme changes (quant4d.applyIconTheme).
%
% Parameters:
%    app : a Quant4D app (main, Settings, Import or Export)
%    appdir (str) : folder holding the app's .m file, its XML and `icons`
%    xmlname (str) : file name of the app's XML configuration, e.g. "Quant4DSettings.xml"
%    refresh (bool) : clear each icon before setting it, so a window that is already shown
%        redraws it even when the path is unchanged (default false)
%
% Returns:
%    None

    arguments
        app
        appdir {mustBeTextScalar}
        xmlname {mustBeTextScalar}
        refresh (1,1) logical = false
    end

    xmlfile = fullfile(appdir, xmlname);
    if ~isfile(xmlfile)
        return
    end
    try
        txt = fileread(xmlfile);
        % each <Icon>/<ImageSource> belongs to the last component named before it
        [name_at, names] = regexp(txt, "name='(\w+)'", 'start', 'tokens');
        [icon_at, icons] = regexp(txt, "<(Icon|ImageSource)>'[^']*?([^/']+)'</\1>", 'start', 'tokens');
        for k = 1:numel(icon_at)
            owner = names{find(name_at < icon_at(k), 1, 'last')}{1};
            prop = icons{k}{1};
            file = fullfile(appdir, 'icons', icons{k}{2});
            if ~isfile(file)
                warning("Quant4D:icons", "Icon file %s of %s not found.", file, owner)
            elseif isprop(app, owner) && isvalid(app.(owner)) && isprop(app.(owner), prop)
                fig = ancestor(app.(owner), "figure");
                file = quant4d.iconFile(fullfile(appdir, 'icons'), icons{k}{2}, quant4d.figureTheme(fig));
                if refresh
                    app.(owner).(prop) = '';
                end
                app.(owner).(prop) = file;
                follow_theme(fig)
            end
        end
    catch err
        warning("Quant4D:icons", "Could not set button icons: %s", err.message)
    end
end

function follow_theme(fig)
% Swap the window's icons when its theme changes (figures have ThemeChangedFcn from R2025a)
if ~isempty(fig) && isvalid(fig) && isprop(fig, "ThemeChangedFcn") && isempty(fig.ThemeChangedFcn)
    fig.ThemeChangedFcn = @(f, ~) quant4d.applyIconTheme(f);
end
end
