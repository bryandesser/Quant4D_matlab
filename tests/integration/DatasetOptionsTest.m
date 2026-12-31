classdef DatasetOptionsTest < q4dtest.AppTestCase
    %DATASETOPTIONSTEST  Settings > Data Info: swap byte order / swap X-Y, NaN handling
    %   (Python: tests/integration/test_dataset_options.py).

    methods (Test)
        function swapDiffractionXYExchangesTheSizes(tc)
            % a detector that is not square: the data are read with the two sizes exchanged, as in
            % the Python version (test_swap_diffraction_xy)
            tc.importSynthetic();
            before = tc.App.core.images.Diffraction;
            data = gather(tc.App.core.data);
            tc.showInfoTab();
            tc.uiPress(tc.App.SwapDiffractionXYMenu);
            tc.verifyEqual(tc.App.core.dataset_parameters.n_pixels, fliplr(tc.DET));
            tc.verifyEqual(gather(tc.App.core.data), data);
            tc.verifyEqual(tc.App.core.images.Diffraction, reshape(before, fliplr(tc.DET)), "RelTol", 1e-5);
            tc.verifyEqual(string(tc.App.Mode.Value), "Alignment");
            tc.verifyFalse(isfield(tc.App.capture_state("mode").dataset.import, "transposed"));
            tc.uiPress(tc.App.SwapDiffractionXYMenu);
            tc.verifyDataEquals(tc.Data);
        end

        function swapDiffractionXYRepairsSizesEnteredTheWrongWayRound(tc)
            tc.importSynthetic();
            right = tc.App.core.images.Diffraction;
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "wrong.bin"), tc.Data);
            tc.importFile(p, Dims=[fliplr(tc.DET) tc.SCAN]);
            tc.uiPress(tc.App.SwapDiffractionXYMenu);
            tc.verifyEqual(tc.App.core.images.Diffraction, right, "RelTol", 1e-5);
            tc.verifyDataEquals(tc.Data);
        end

        function aSquareSwapIsKeptBySessions(tc)
            data = q4dtest.makeDataset(6, 4, 20, 20);
            app = tc.App;
            tc.importSquare(data);
            tc.chooseMode("Virtual Aperture");
            s = app.capture_state("virtual");
            s.virtual.centre_px = [4 12];
            s.virtual.radius_px = 3;
            app.apply_state(s, "virtual");
            plain = app.capture_state();
            image = app.core.images.Real;
            q4dtest.dialogs("queue", "quest", "Yes");
            tc.uiPress(app.SwapDiffractionXYMenu);
            tc.verifyEqual(app.core.images.Real, image, "RelTol", single(1e-5));
            tc.verifyDataEquals(permute(data, [2 1 3 4]));
            path = app.save_session(fullfile(tc.TempDir, "swapped"));

            app.apply_state(plain);                 % the loaded data are turned back
            tc.verifyDataEquals(data);
            tc.verifyEqual(app.core.images.Real, image, "RelTol", single(1e-5));

            tc.importSquare(data);                  % and swapped after a new import
            tc.verifyTrue(app.open_session(path, ask=false));
            tc.verifyDataEquals(permute(data, [2 1 3 4]));
            tc.verifyEqual(app.core.images.Real, image, "RelTol", single(1e-5));
        end

        function customMasksGoWithThePatternsWhateverTheAnswer(tc)
            app = tc.App;
            for answer = ["Yes" "No. Align Again"]
                tc.importSquare(q4dtest.makeDataset(6, 4, 20, 20));
                tc.chooseMode("Custom");
                tc.uiPress(app.CustomDetectorNewCircle);
                s = app.capture_state(["custom" "mode"]);
                s.custom.masks{1}.p1 = [4 12];
                s.custom.masks{1}.r1 = 2;
                app.apply_state(s, ["custom" "mode"]);
                tc.chooseMode("Annular");
                q4dtest.dialogs("queue", "quest", answer);
                tc.uiPress(app.SwapDiffractionXYMenu);
                tc.verifyEqual(string(app.Mode.Value) == "Annular", answer == "Yes");
                after = app.capture_state("custom");
                tc.verifyEqual(after.custom.masks{1}.p1, [12 4], "AbsTol", 1e-6);
            end
        end

        function aMaskFromAFileGoesWithThePatterns(tc)
            app = tc.App;
            tc.importSquare(q4dtest.makeDataset(6, 4, 20, 20));
            tc.chooseMode("Custom");
            m = false(20); m(3:6, 10:17) = true;                % [kx ky]
            f = fullfile(tc.TempDir, "mask.png");
            imwrite(m.', f);
            q4dtest.dialogs("queue", "file", f);
            tc.uiPress(app.CustomDetectorNewFromFile);
            q4dtest.dialogs("queue", "quest", "Yes");
            tc.uiPress(app.SwapDiffractionXYMenu);
            tc.verifyEqual(logical(app.core.masks.Custom.A), m.');
        end

        function aSwappedSquareDatasetIsReplacedByASwappedOne(tc)
            data = q4dtest.makeDataset(6, 4, 20, 20);
            app = tc.App;
            tc.importSquare(data);
            q4dtest.dialogs("queue", "quest", "Yes");
            tc.uiPress(app.SwapDiffractionXYMenu);
            beam = app.capture_state("calibration").calibration.beam_centre_px;
            tc.uiPress(app.SwapDatasetMenu);
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "other.bin"), 2*data);
            tc.fillImportForm(p, Dims=[20 20 6 4]);
            app.core.ImportApp.SwapDataset.Value = true;
            tc.uiPress(app.core.ImportApp.ImportData);
            drawnow
            tc.verifyDataEquals(2*permute(data, [2 1 3 4]));
            tc.verifyEqual(app.capture_state("calibration").calibration.beam_centre_px, beam, "AbsTol", 1e-6);
        end

        function swapSquareDiffractionKeepsTheAlignmentWhenConfirmed(tc)
            % feedback 2026-12-22: a square detector keeps its alignment and mode (Yes) or is
            % aligned again (No); a non-square one goes straight to Alignment
            data = q4dtest.makeDataset(6, 4, 20, 20);
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "square.bin"), data);
            tc.importFile(p, Dims=[20 20 6 4]);
            app = tc.App;
            tc.chooseMode("Annular");
            before = app.capture_state(["calibration" "annular"]);
            tc.showInfoTab();
            q4dtest.dialogs("queue", "quest", "Yes");
            tc.uiPress(app.SwapDiffractionXYMenu);
            tc.verifyEqual(string(app.Mode.Value), "Annular");
            after = app.capture_state("calibration");
            tc.verifyEqual(after.calibration.beam_centre_px, fliplr(before.calibration.beam_centre_px), "AbsTol", 1e-6);
            q4dtest.dialogs("queue", "quest", "No. Align Again");
            tc.uiPress(app.SwapDiffractionXYMenu);
            tc.verifyEqual(string(app.Mode.Value), "Alignment");
        end

        function swapRealXYTransposesImages(tc)
            tc.importSynthetic();
            before = tc.App.core.images.Real;
            tc.showInfoTab();
            tc.uiPress(tc.App.SwapRealspaceXYMenu);
            tc.verifyEqual(tc.App.core.dataset_parameters.n_frames, fliplr(tc.SCAN));
            tc.verifyEqual(tc.App.core.images.Real, before.', "RelTol", 1e-5);
        end

        function swapByteOrderTwiceIsIdentity(tc)
            tc.importSynthetic();
            tc.showInfoTab();
            q4dtest.dialogs("queue", "quest", "Yes");
            tc.uiPress(tc.App.SwapByteOrderMenu);
            q4dtest.dialogs("queue", "quest", "Yes");
            tc.uiPress(tc.App.SwapByteOrderMenu);
            tc.verifyDataEquals(tc.Data);
        end

        function nanDataWithContinueStillAligns(tc)
            % check_NaN(.., false) read dataset_parameters.pixel_binning (field is pixels_binning)
            data = q4dtest.makeDataset();
            data(1, 1, 1, 1) = NaN;
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "nan.bin"), data);
            q4dtest.dialogs("queue", "quest", "Continue");   % NaN found while reading
            tc.importFile(p);
            tc.verifyEqual(string(tc.App.Mode.Value), "Alignment");
            shown = q4dtest.dialogs("shown");
            tc.verifyEqual(nnz([shown.title] == "NaN/Inf in Data!"), 1);
            q4dtest.dialogs("queue", "quest", "No");      % don't swap bytes
            tc.verifyWarningFree(@() tc.App.check_NaN(tc.App.core.images.Diffraction, false));
        end

        function previewWaitsForAnIconAndRefreshesWhenByteOrderChanges(tc)
            data = q4dtest.makeDataset();
            data(1, 1, :, :) = swapbytes(single(NaN));
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "endian.bin"), data);
            app = tc.App;
            importer = app.core.ImportApp;
            windows = app.core.figures;
            highlight = app.core.sys_constants.highlight_color;
            tc.verifyNotEqual(app.ShowImportWindow.BackgroundColor, highlight, "the toolbar icon is not highlighted");
            tc.verifyEqual(app.EmptyDatasetImport.BackgroundColor, highlight);
            tc.fillImportForm(p);
            tc.verifyEqual(string(windows.Settings.Visible), "off");
            tc.verifyEqual(string(windows.Preview.Visible), "off");
            tc.verifyNotEqual(importer.ImportFileSelect.BackgroundColor, highlight);
            tc.verifyEqual(importer.ImportData.BackgroundColor, highlight);
            tc.uiPress(app.PreviewFrame_1_1);
            tc.verifyEqual(string(windows.Settings.Visible), "on");
            tc.verifyEqual(string(windows.Preview.Visible), "on");
            tc.verifyEqual(app.core.images.Preview, data(:, :, 1, 1));

            q4dtest.dialogs("queue", "quest", "Set NaNs to 0");
            tc.uiChoose(importer.ImportByteOrder, "Big Endian");
            tc.verifyEqual(app.core.images.Preview(1, 1), single(0));
            tc.uiPress(app.PreviewFrame_X_Y);
            tc.verifyEqual(app.core.images.Preview(1, 1), single(0));
            shown = q4dtest.dialogs("shown");
            tc.verifyEqual(nnz([shown.title] == "NaN/Inf in Data!"), 1);

            tc.uiChoose(importer.ImportByteOrder, "Little Endian");
            tc.verifyEqual(app.core.images.Preview, data(:, :, end, end));
            tc.uiPress(importer.ImportData);
            tc.verifyDataEquals(data);
            tc.verifyNotEqual(app.ShowImportWindow.BackgroundColor, highlight);
        end

        function previewSetNaNsToZeroFixesThePreview(tc)
            % the PreviewButton branch zeroed NaNs in app.data (the loaded dataset), not the preview
            data = q4dtest.makeDataset();
            data(1:4, :, :, :) = NaN;
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "nan_preview.bin"), data);
            tc.fillImportForm(p);
            q4dtest.dialogs("queue", "quest", "Set NaNs to 0");
            % PreviewButton is hidden; users preview with the frame-position buttons
            tc.uiPress(tc.App.PreviewFrame_1_1);
            tc.verifyFalse(any(isnan(tc.App.core.images.Preview), "all"));
        end
    end

    methods
        function importSquare(tc, data)
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "square.bin"), data);
            tc.importFile(p, Dims=[20 20 6 4]);
        end

        function showInfoTab(tc)
            figure(tc.App.core.figures.Settings);
            tc.App.core.SettingsApp.SettingsTabGroup.SelectedTab = tc.App.core.SettingsApp.InfoTab;
            drawnow
        end
    end
end
