classdef ConvenienceAppTest < q4dtest.AppTestCase
    %CONVENIENCEAPPTEST  File > Open Recent, Help > Keyboard Shortcuts and the calibrated data
    %   tips (Python: test_recent_files.py, test_shortcuts.py, test_readout.py).

    methods (TestMethodSetup)
        function keepUsersList(tc)
            if ispref("Quant4D", "RecentFiles")
                saved = getpref("Quant4D", "RecentFiles");
                tc.addTeardown(@() setpref("Quant4D", "RecentFiles", saved));
            else
                tc.addTeardown(@() rmpref("Quant4D", "RecentFiles"));
            end
            quant4d.internal.recentFiles("clear");
        end
    end

    methods (Test)
        function importAddsTheFileToOpenRecent(tc)
            tc.importSynthetic();
            list = quant4d.internal.recentFiles("list");
            tc.verifyTrue(endsWith(list(1).path, "synthetic.bin"));
            items = flip(tc.App.recent_menu.Children);
            tc.verifyEqual(string(items(1).UserData), list(1).path);
            tc.verifyEqual(string(items(end).Text), "Clear Recent");
        end

        function reopeningFillsInTheLastImportSettings(tc)
            tc.importSynthetic();
            path = string(tc.App.core.dataset_parameters.file_path);
            imp = tc.App.core.ImportApp;
            imp.ImportPixelsX.Value = 5;                   % pretend the form was changed since
            imp.ImportDataType.Value = "uint8";
            imp.core.tmp_variables.calibration_file = "";  % so the path counts as a new file
            tc.App.open_recent(path);
            drawnow
            tc.verifyEqual(imp.ImportPixelsX.Value, tc.DET(1));
            tc.verifyEqual(imp.ImportFramesY.Value, tc.SCAN(2));
            tc.verifyEqual(string(imp.ImportDataType.Value), "single");
            tc.verifySubstring(strjoin(string(imp.ImportSummary.Value), newline), "last import of this file");
        end

        function clearRecentEmptiesTheMenu(tc)
            tc.importSynthetic();
            tc.App.clear_recent();
            items = tc.App.recent_menu.Children;
            tc.verifyTrue(any(string({items.Text}) == "(No recent files)"));
        end

        function shortcutListHasTheMenuAccelerators(tc)
            list = tc.App.shortcut_list();
            tc.verifyTrue(any(endsWith(list.Key, "+O") & contains(list.Action, "Import")));
            tc.verifyTrue(any(list.Key == "F5"));
            tc.App.show_shortcuts();
            fig = tc.App.shortcuts_window;
            tc.addTeardown(@() delete(fig));
            tbl = findobj(fig, "Tag", "ShortcutTable");
            search = findobj(fig, "Tag", "ShortcutSearch");
            search.Value = "zoom";
            search.ValueChangedFcn(search, []);
            tc.verifyTrue(all(contains(lower(tbl.Data.Action), "zoom")));
            tc.verifyGreaterThanOrEqual(height(tbl.Data), 2);
        end

        function ctrlMMeasuresAndCtrlHomeIsTheDefaultLayout(tc)
            % feedback 2026-12-23: Ctrl+M is Measure (not Custom Aperture Maths); Ctrl+Home the
            % Default layout; Ctrl+L a line profile, as the Python version
            tc.importSynthetic();
            app = tc.App;
            tc.verifyEqual(string(app.CustomApertureMathsMenu.Accelerator), "");
            list = app.shortcut_list();
            tc.verifyTrue(any(endsWith(list.Key, "+M") & list.Action == "Measure"));
            tc.verifyTrue(any(endsWith(list.Key, "+L") & list.Action == "Line Profile"));
            tc.verifyTrue(any(endsWith(list.Key, "+Home") & contains(list.Action, "Default")));
            fig = app.core.figures.Real;
            app.annotation_shortcut(fig, struct("Key", "m", "Modifier", {{'control'}}));
            tc.verifyTrue(isfield(app.core.analysis, "Real") && isfield(app.core.analysis.Real, "Measure"));
            figs = app.core.figures;
            app.apply_layout("Default");
            drawnow
            place = figs.Real.Position;
            figs.Real.Position = place + [120 -80 0 0];
            app.annotation_shortcut(app.Quant4D_Fig, struct("Key", "home", "Modifier", {{'control'}}));
            drawnow
            tc.verifyEqual(figs.Real.Position, place, AbsTol=2);
        end

        function calibratedDataTipText(tc)
            tc.importSynthetic();
            tc.verifyEqual(tc.App.calibrated_text("Preview", 1, 1), "");
            tc.App.core.dataset_parameters.scan_units = "nm";
            tc.App.core.dataset_parameters.scan_step = 0.5;
            tc.verifyEqual(tc.App.calibrated_text("Real", 3, 5), "r=(1, 2) nm");
            tc.chooseMode("Annular");                % calibrates the pattern
            if tc.App.core.SettingsApp.detector_coordinate_unit() == "mrad"
                b = [tc.App.TransBeamX.Value tc.App.TransBeamY.Value];
                t = tc.App.calibrated_text("Diffraction", b(1) + 2, b(2));
                tc.verifySubstring(char(t), 'k=(');
                tc.verifySubstring(char(t), 'φ=0.0°');
            end
        end
    end
end
