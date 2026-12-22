classdef DatasetOptionsTest < q4dtest.AppTestCase
    %DATASETOPTIONSTEST  Settings > Data Info: swap byte order / swap X-Y, NaN handling
    %   (Python: tests/integration/test_dataset_options.py).

    methods (Test)
        function swapDiffractionXYTransposesPatterns(tc)
            % dataset_options_callbacks referenced dataset_parameters.n_pixels_file (no such field)
            tc.importSynthetic();
            before = tc.App.core.images.Diffraction;
            tc.showInfoTab();
            tc.uiPress(tc.App.SwapDiffractionXYMenu);
            tc.verifyEqual(tc.App.core.dataset_parameters.n_pixels, fliplr(tc.DET));
            tc.verifyEqual(tc.App.core.images.Diffraction, before.', "RelTol", 1e-5);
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
        function showInfoTab(tc)
            figure(tc.App.core.figures.Settings);
            tc.App.core.SettingsApp.SettingsTabGroup.SelectedTab = tc.App.core.SettingsApp.InfoTab;
            drawnow
        end
    end
end
