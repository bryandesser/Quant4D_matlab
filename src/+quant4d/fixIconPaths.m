function fixIconPaths(app, appdir, xmlname, refresh)
%FIXICONPATHS  Point an app's button icons and images at the `icons` folder next to it.
%
%   App Designer stores them in the app's XML as './././icons/<file>', which MATLAB resolves
%   against the current folder when the app is run from source, leaving empty buttons. (The
%   packaged app resolves them correctly.)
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
                if refresh
                    app.(owner).(prop) = '';
                end
                app.(owner).(prop) = file;
            end
        end
    catch err
        warning("Quant4D:icons", "Could not set button icons: %s", err.message)
    end
end
