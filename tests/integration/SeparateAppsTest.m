classdef SeparateAppsTest < q4dtest.AppTestCase
    %SEPARATEAPPSTEST  The Settings, Import and Save/Export windows are apps of their own.
    %
    %   Main window, Settings, Import and Save/Export are four apps (Quant4D, Quant4DSettings,
    %   Quant4DImport, Quant4DExport) that share one quant4d.Session.

    methods (Test)
        function fourAppsShareOneCore(tc)
            core = tc.App.core;
            tc.verifyClass(core, "quant4d.Session");
            tc.verifyClass(core.MainApp, "Quant4D");
            tc.verifyClass(core.SettingsApp, "Quant4DSettings");
            tc.verifyClass(core.ImportApp, "Quant4DImport");
            tc.verifyClass(core.ExportApp, "Quant4DExport");
            tc.verifyEqual(core.SettingsApp.core, core);
            tc.verifyEqual(core.ImportApp.core, core);
            tc.verifyEqual(core.ExportApp.core, core);
            tc.verifySameHandle(core.MainApp, tc.App);
        end

        function windowsAreTheAppsOwnFigures(tc)
            core = tc.App.core;
            tc.verifySameHandle(core.figures.Settings, core.SettingsApp.Settings_Fig);
            tc.verifySameHandle(core.figures.Import, core.ImportApp.Import_Fig);
            tc.verifySameHandle(core.figures.Save, core.ExportApp.Save_Fig);
            tc.verifyNotEqual(core.figures.Settings, core.figures.Import);
        end

        function enabledStateReachesEveryWindow(tc)
            core = tc.App.core;
            core.MainApp.enable_windows(false);
            tc.verifyEqual(string(core.SettingsApp.SettingsPanel.Enable), "off");
            tc.verifyEqual(string(core.ImportApp.ImportPanel.Enable), "off");
            tc.verifyEqual(string(core.ExportApp.SavePanel.Enable), "off");
            core.MainApp.enable_windows(true);
            tc.verifyEqual(string(core.SettingsApp.SettingsPanel.Enable), "on");
            tc.verifyEqual(string(core.ImportApp.ImportPanel.Enable), "on");
            tc.verifyEqual(string(core.ExportApp.SavePanel.Enable), "on");
        end

        function componentLookupFindsEveryApp(tc)
            core = tc.App.core;
            tc.verifySameHandle(core.component("ShowImportWindow"), tc.App.ShowImportWindow);
            tc.verifySameHandle(core.component("ImportData"), core.ImportApp.ImportData);
            tc.verifySameHandle(core.component("SaveCloseButton"), core.ExportApp.SaveCloseButton);
            tc.verifyError(@() core.component("NoSuchComponent"), "Quant4D:unknownComponent");
        end

        function settingsWindowHidesInsteadOfClosing(tc)
            fig = tc.App.core.figures.Settings;
            fig.Visible = "on";
            close(fig);
            tc.verifyTrue(isvalid(fig));
            tc.verifyEqual(string(fig.Visible), "off");
        end

        function closingTheMainWindowDeletesTheOtherApps(tc)
            core = tc.App.core;
            others = {core.SettingsApp, core.ImportApp, core.ExportApp};   % different classes: a cell, not an array
            figs = [core.figures.Settings core.figures.Import core.figures.Save];
            q4dtest.dialogs("queue", "quest", "Quit");
            close(tc.App.Quant4D_Fig);
            tc.verifyFalse(any(cellfun(@isvalid, others)));
            tc.verifyFalse(any(isvalid(figs)));
        end
    end
end
