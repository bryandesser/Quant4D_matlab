classdef IconTest < matlab.unittest.TestCase
    %ICONTEST  The icon set: every icon the apps name exists for both themes; quant4d.iconFile.

    properties
        Icons
    end

    methods (TestClassSetup)
        function locate(tc)
            tc.Icons = fullfile(fileparts(fileparts(fileparts(mfilename("fullpath")))), "src", "icons");
        end
    end

    methods (Test)
        function everyIconNamedInTheAppsExists(tc)
            src = fileparts(tc.Icons);
            for f = dir(fullfile(src, "Quant4D*.xml"))'
                txt = fileread(fullfile(f.folder, f.name));
                names = regexp(txt, "<(?:Icon|ImageSource)>'([^']*)'</", "tokens");
                for n = string(cellfun(@(c) c{1}, names, "UniformOutput", false))
                    tc.verifyTrue(isfile(fullfile(tc.Icons, n)), f.name + ": no src/icons/" + n);
                    if endsWith(n, ".svg")
                        tc.verifyTrue(isfile(fullfile(tc.Icons, "dark", n)), f.name + ": no src/icons/dark/" + n);
                    end
                end
            end
        end

        function lightAndDarkSetsMatch(tc)
            light = string({dir(fullfile(tc.Icons, "*.svg")).name});
            dark = string({dir(fullfile(tc.Icons, "dark", "*.svg")).name});
            tc.verifyEqual(sort(dark), sort(light));
        end

        function iconFilePicksTheThemeCopy(tc)
            tc.verifyEqual(string(quant4d.iconFile(tc.Icons, "save.svg", "light")), string(fullfile(tc.Icons, "save.svg")));
            tc.verifyEqual(string(quant4d.iconFile(tc.Icons, "save.svg", "dark")), string(fullfile(tc.Icons, "dark", "save.svg")));
            % no dark copy: the light one
            tc.verifyEqual(string(quant4d.iconFile(tc.Icons, "colorwheel.png", "dark")), string(fullfile(tc.Icons, "colorwheel.png")));
        end

        function figureThemeOfNothingIsLight(tc)
            tc.verifyEqual(quant4d.figureTheme([]), "light");
        end

        function windowIconsExist(tc)
            for kind = ["app" "settings" "import" "export" "diffraction" "realspace" "mask" "com"]
                tc.verifyTrue(isfile(quant4d.windowIcon(kind)), kind);
            end
        end

        function dialogIconIsRestored(tc)
            % the default figure icon is Quant4D's only while the returned object lives
            try
                before = get(groot, "DefaultFigureIcon");
            catch
                tc.assumeFail("figures of this release have no Icon default");
            end
            restore = quant4d.dialogIcon();
            tc.verifyEqual(string(get(groot, "DefaultFigureIcon")), string(quant4d.windowIcon("app")));
            clear restore
            tc.verifyEqual(get(groot, "DefaultFigureIcon"), before);
        end
    end
end
