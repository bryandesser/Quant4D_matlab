classdef SessionAppTest < q4dtest.AppTestCase
    %SESSIONAPPTEST  Sessions (.q4d.json), undo/redo and window layouts
    %   (Python: tests/integration/test_sessions.py).

    methods (TestMethodSetup)
        function keepUsersLayouts(tc)
            if ispref("Quant4D", "Layouts")
                saved = getpref("Quant4D", "Layouts");
                tc.addTeardown(@() setpref("Quant4D", "Layouts", saved));
            else
                tc.addTeardown(@() rmpref("Quant4D", "Layouts"));
            end
            setpref("Quant4D", "Layouts", "{}");
        end
    end

    methods (Test)
        function saveAndReopenOnTheLoadedDataset(tc)
            tc.importSynthetic();
            tc.chooseMode("Virtual Aperture");
            s = tc.App.capture_state("virtual");
            s.virtual.radius_px = 3;
            tc.App.apply_state(s, "virtual");
            path = tc.App.save_session(fullfile(tc.TempDir, "analysis"));
            tc.verifyTrue(endsWith(path, ".q4d.json"));
            raw = jsondecode(fileread(path));
            tc.verifyEqual(string(raw.mode), "VrApMod");
            tc.verifyTrue(isfield(raw.dataset, "import"));

            tc.chooseMode("Annular");
            tc.verifyTrue(tc.App.open_session(path));
            drawnow
            tc.verifyEqual(string(tc.App.Mode.Value), "Virtual");
            tc.verifyEqual(tc.App.capture_state("virtual").virtual.radius_px, 3, "AbsTol", 1e-9);
        end

        function brightnessAndContrastComeBack(tc)
            % feedback 2026-12-22: a session brings back each image's brightness and contrast
            tc.importSynthetic();
            settings = tc.App.core.SettingsApp;
            settings.DisplayImage.Value = 'Real';
            tc.uiType(settings.DisplayBrightnessSpinner, 70);
            tc.uiType(settings.DisplayContrastSpinner, 35);
            path = tc.App.save_session(fullfile(tc.TempDir, "display"));
            tc.uiType(settings.DisplayBrightnessSpinner, 50);
            tc.uiType(settings.DisplayContrastSpinner, 50);
            tc.verifyTrue(tc.App.open_session(path));
            drawnow
            ud = tc.App.core.image_axes.Real.UserData;
            tc.verifyEqual([ud.brightness ud.contrast], [70 35]);
            settings.DisplayImage.Value = 'Real';
            tc.App.mock_UI_callbacks(settings.DisplayImage);
            tc.verifyEqual([settings.DisplayBrightness.Value settings.DisplayContrast.Value], [70 35]);
        end

        function openingImportsTheSessionsDataset(tc)
            tc.importSynthetic();
            tc.chooseMode("Virtual Aperture");
            path = tc.App.save_session(fullfile(tc.TempDir, "s.q4d.json"));
            dataset = string(tc.App.core.dataset_parameters.file_path);
            % a fresh app, nothing loaded: the session imports the dataset first
            q4dtest.AppTestCase.closeApp(tc.App);
            tc.App = q4dtest.AppTestCase.newApp();
            tc.addTeardown(@q4dtest.AppTestCase.closeApp, tc.App);
            tc.waitForWindowPlacement();
            tc.verifyTrue(tc.App.open_session(path, ask=false));
            drawnow
            tc.verifyEqual(string(tc.App.core.dataset_parameters.file_path), dataset);
            tc.verifyEqual(double(tc.App.core.dataset_parameters.n_pixels(:)'), tc.DET);
            tc.verifyEqual(string(tc.App.Mode.Value), "Virtual");
            tc.verifyFalse(isfield(tc.App.core.tmp_variables, "after_import"));
        end

        function sessionOfAFileOfIntegers(tc)
            % the type of the data in memory ("f4") was recorded, and the file then read as that
            data = uint16(round(1000*q4dtest.makeDataset()/max(q4dtest.makeDataset(), [], "all")));
            file = q4dtest.writeRaw(fullfile(tc.TempDir, "integers.bin"), data, Precision="uint16");
            tc.importFile(file, DataType="16-bit Unsigned");
            tc.verifyClass(gather(tc.App.core.data), "single");
            state = tc.App.capture_state("mode");
            tc.verifyEqual(state.dataset.import.data_type, "u2");
            path = tc.App.save_session(fullfile(tc.TempDir, "integers"));
            tc.importSynthetic();
            tc.verifyTrue(tc.App.open_session(path, ask=false));
            drawnow
            tc.verifyDataEquals(double(data));
        end

        function notASessionIsRefused(tc)
            p = fullfile(tc.TempDir, "x.q4d.json");
            fid = fopen(p, "w"); fprintf(fid, '{"hello": 1}'); fclose(fid);
            tc.verifyFalse(tc.App.open_session(p, ask=false));
        end

        function autosaveWritesOnlyOnChange(tc)
            tc.importSynthetic();
            stop(tc.App.background_timers)          % the test does the autosaves itself
            tc.waitForWindowPlacement();            % window positions are part of the state
            before = tc.App.capture_state();
            tc.verifyTrue(tc.App.autosave_session());
            tc.verifyTrue(isfile(tc.App.autosave_path()));
            again = tc.App.autosave_session();
            after = tc.App.capture_state();
            names = string(fieldnames(before)).';
            changed = names(arrayfun(@(n) ~isequaln(before.(n), after.(n)), names));
            tc.verifyFalse(again, "changed between the autosaves: " + strjoin(changed, ", "));
            tc.chooseMode("Virtual Aperture");
            tc.verifyTrue(tc.App.autosave_session());
        end

        function undoAndRedoADetectorChange(tc)
            tc.importSynthetic();
            tc.chooseMode("Virtual Aperture");
            stop(tc.App.background_timers)          % the test takes the snapshots itself
            % the timer may have recorded the mode change already: start the history here
            h = tc.App.undo_history;
            h.dataset = "";
            tc.App.undo_history = h;
            settle = @() [tc.App.record_undo(), tc.App.record_undo()];
            settle(); settle();
            tc.verifyEqual(string(tc.App.session_menus.undo.Enable), "off");
            s = tc.App.capture_state("virtual");
            r = s.virtual.radius_px;
            s.virtual.radius_px = r + 2;
            tc.App.apply_state(s, "virtual");
            added = settle();
            tc.verifyTrue(any(added));
            tc.verifyEqual(string(tc.App.session_menus.undo.Enable), "on");
            tc.verifySubstring(char(tc.App.session_menus.undo.Text), 'Virtual');
            tc.verifyTrue(tc.App.undo_step());
            tc.verifyEqual(tc.App.capture_state("virtual").virtual.radius_px, r, "AbsTol", 1e-9);
            tc.verifyFalse(any(settle()));           % putting a snapshot back is not a new step
            tc.verifyTrue(tc.App.redo_step());
            tc.verifyEqual(tc.App.capture_state("virtual").virtual.radius_px, r + 2, "AbsTol", 1e-9);
        end

        function layoutSaveApplyDelete(tc)
            fig = tc.App.core.figures.Real;
            start = fig.Position;
            fig.Position = start + [40 -30 0 0];
            want = fig.Position;
            tc.App.save_layout("Mine");
            tc.verifyEqual(tc.App.layout_names(), "Mine");
            items = string({tc.App.session_menus.layouts.Children.Text});
            tc.verifyTrue(any(items == "Mine"));
            fig.Position = start;
            tc.verifyTrue(tc.App.apply_layout("Mine"));
            tc.verifyEqual(fig.Position(1:2), want(1:2));
            tc.App.delete_layout("Mine");
            tc.verifyEmpty(tc.App.layout_names());
            tc.verifyError(@() tc.App.save_layout("Default"), "Quant4D:layout");
        end

        function defaultLayoutRestoresTheStartupArrangement(tc)
            % feedback 2026-12-23: Windows > Layouts > Default seemed to do nothing
            figs = tc.App.core.figures;
            size0 = figs.Settings.Position(3:4);
            tc.App.apply_layout("Default");
            drawnow
            place = figs.Diffraction.Position;
            figs.Diffraction.Position = place + [200 -150 -100 -100];
            figs.Settings.Position(3:4) = size0 + [80 60];
            tc.verifyTrue(tc.App.apply_layout("Default"));
            drawnow
            tc.verifyEqual(figs.Diffraction.Position, place, AbsTol=2);
            tc.verifyEqual(figs.Settings.Position(3:4), size0, AbsTol=2);
            % the other diffraction images staggered behind it, not on top of each other
            ids = setdiff(tc.App.core.ui_groups.diffraction_id, ["Diffraction" "Preview" "DiffractionMask"]);
            if numel(ids) >= 2
                tc.verifyNotEqual(figs.(ids(1)).Position(1:2), figs.(ids(2)).Position(1:2));
            end
        end

        function settingsOpensLevelWithTheMainWindow(tc)
            % feedback 2026-12-23: on first show Settings came up a title bar lower than after
            % Window > Layouts > Default; while the main window is unmoved they now agree
            figs = tc.App.core.figures;
            tc.App.apply_layout("Default");
            drawnow
            want = figs.Settings.Position;
            figs.Settings.Position(2) = want(2) - 40;
            tc.App.align_settings_with_main();
            tc.verifyEqual(figs.Settings.Position(1:2), want(1:2), AbsTol=2);
        end

        function menusArePlaced(tc)
            m = tc.App.session_menus;
            fileItems = flip(tc.App.FileMenu.Children);
            % the session entries together, as the Python version
            tc.verifyEqual(find(fileItems == m.save), find(fileItems == m.open) + 1);
            tc.verifyLessThan(find(fileItems == m.save), find(fileItems == tc.App.SaveImagesMenu));
            kids = tc.App.Quant4D_Fig.Children;
            menus = flip(kids(arrayfun(@(c) isa(c, "matlab.ui.container.Menu"), kids)));
            tc.verifyEqual(find(menus == m.edit), find(menus == tc.App.FileMenu) + 1);
            list = tc.App.shortcut_list();
            tc.verifyTrue(any(contains(list.Action, "Undo")));
        end
    end
end
