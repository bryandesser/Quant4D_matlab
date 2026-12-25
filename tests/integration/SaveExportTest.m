classdef SaveExportTest < q4dtest.AppTestCase
    %SAVEEXPORTTEST  Save images (TIFF/PNG) and export data (raw/HDF5)
    %   (Python: tests/integration/test_save_export.py, tests/unit/test_export.py).

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
            tc.showWindow(tc.App.ShowSaveWindow);
            tc.App.core.ExportApp.SaveDirectoryPath.Value = char(tc.TempDir);
        end
    end

    methods (Test)
        function rawExportRoundTrip(tc, byteOrder)
            tc.selectExport("raw", byteOrder);
            tc.uiPress(tc.App.core.ExportApp.SaveExport);
            f = fullfile(tc.TempDir, tc.App.core.ExportApp.ExportFilename.Value + ".raw");
            fid = fopen(f, "r", byteOrder); c = onCleanup(@() fclose(fid));
            back = fread(fid, Inf, "single=>single");
            tc.verifyEqual(back, reshape(gather(tc.App.core.data), [], 1));
        end

        function hdf5ExportRoundTrip(tc)
            tc.selectExport("h5", "l");
            tc.uiPress(tc.App.core.ExportApp.SaveExport);
            f = fullfile(tc.TempDir, tc.App.core.ExportApp.ExportFilename.Value + ".h5");
            back = h5read(f, "/data");                  % MATLAB order (kx, ky, rx, ry)
            tc.verifyEqual(back, reshape(gather(tc.App.core.data), [tc.DET tc.SCAN]));
            tc.verifyEqual(size(tc.App.core.data), [prod(tc.DET) prod(tc.SCAN)], "data reshaped back to 2-D");
            % metadata as the Python version writes it
            tc.verifyEqual(h5readatt(f, "/metadata", "scan_step"), 1);
            tc.verifyEqual(double(h5readatt(f, "/metadata", "detector_xy_swapped")), 0);
            tc.verifyEqual(string(h5readatt(f, "/metadata", "scan_step_units")), "pixels");
            tc.verifyEqual(h5readatt(f, "/metadata", "accelerating_voltage_kV"), 300);
            tc.verifyEqual(double(h5readatt(f, "/metadata", "detector_count_xy"))', tc.DET);   % 1-D attributes read back as columns
        end

        function typedPartialRangeUpdatesTheSummary(tc)
            % the details follow a start or size typed in the fields, not only a dragged rectangle
            tc.selectExport("raw", "l");
            e = tc.App.core.ExportApp;
            notes = @() strjoin(string(e.ExportNotes.Value), newline);
            tc.uiPress(e.ExportPartialFrames);
            tc.uiType(e.RealPartialExportXStart, 3);
            tc.uiType(e.RealPartialExportX, 2);
            tc.verifySubstring(char(notes()), 'X = 3–4 (2 fr');
            tc.uiPress(e.ExportPartialPixels);
            tc.uiType(e.DiffractionPartialExportXStart, 5);
            tc.uiType(e.DiffractionPartialExportX, 10);
            tc.verifySubstring(char(notes()), 'X = 5–14 (10 px');
        end

        function emdExportRoundTrip(tc)
            % as the Python version: a py4DSTEM DataCube with its calibration, the images
            % selected on the Save Images tab and Quant4D's session record
            tc.App.core.ExportApp.SaveImageList.Value = {'Real'};
            tc.selectExport("emd", "l");
            tc.App.core.ExportApp.update_export_range(tc.event(tc.App.core.ExportApp.ExportDataType, "ValueChanged"));
            tc.verifyTrue(any(contains(string(tc.App.core.ExportApp.ExportNotes.Value), "py4DSTEM DataCube")));
            tc.uiPress(tc.App.core.ExportApp.SaveExport);
            f = fullfile(tc.TempDir, tc.App.core.ExportApp.ExportFilename.Value + ".h5");
            info = quant4d.readEmdInfo(f);
            tc.assertNotEmpty(info, "a py4DSTEM EMD file");
            tc.verifyEqual(info.dataset, "/quant4d_root/datacube/data");
            tc.verifyEqual(info.shape, [fliplr(tc.SCAN) fliplr(tc.DET)]);           % (ry, rx, py, px)
            tc.verifyEqual(h5read(f, info.dataset), reshape(gather(tc.App.core.data), [tc.DET tc.SCAN]));
            tc.verifyEqual(info.images, "/quant4d_root/datacube/Real");
            tc.verifyEqual(h5read(f, "/quant4d_root/datacube/Real/data"), single(gather(tc.App.core.images.Real)), "AbsTol", 1e-5);
            tc.verifyEqual(info.accelerating_voltage_kV, 300);
            tc.verifyEqual(info.calibration.r_units, "pixels");
            if tc.App.core.common_parameters.transmitted_beam_init
                tc.verifyEqual(info.calibration.beam_xy, tc.App.core.center - 1, "AbsTol", 1e-9);
                tc.verifyEqual(info.calibration.q_pixel_size, tc.App.mradPx.Value, "RelTol", 1e-12);
                tc.verifyEqual(info.calibration.q_units, "mrad");
            end
        end

        function emdExportImportsAgain(tc)
            % the DataCube is contiguous, so Quant4D reads it back, calibration and all
            tc.selectExport("emd", "l");
            tc.uiPress(tc.App.core.ExportApp.SaveExport);
            f = fullfile(tc.TempDir, tc.App.core.ExportApp.ExportFilename.Value + ".h5");
            before = gather(tc.App.core.data);
            beam = [tc.App.TransBeamX.Value tc.App.TransBeamY.Value];
            tc.importFile(f);
            tc.verifyEqual(gather(tc.App.core.data), before);
            if tc.App.core.common_parameters.transmitted_beam_init
                tc.verifyEqual([tc.App.TransBeamX.Value tc.App.TransBeamY.Value], beam, "AbsTol", 1e-6);
            end
        end

        function exportDoesNotOverwrite(tc)
            tc.selectExport("raw", "l");
            tc.uiPress(tc.App.core.ExportApp.SaveExport);
            tc.uiPress(tc.App.core.ExportApp.SaveExport);
            shown = q4dtest.dialogs("shown");
            tc.verifyTrue(any(contains([shown.message], "already exists")));
        end

        function tiffIsUnscaledFloat(tc)
            tc.saveImages("Real", tiff=true, png=false);
            im = imread(tc.imageFile("Real") + ".tif");
            tc.verifyClass(im, "single");
            tc.verifyEqual(im, single(tc.App.core.images.Real.'));
        end

        function dpcMaskStackDoesNotGrowOnResave(tc)
            % imwrite(...,"WriteMode","append") appended to the file left by the previous save
            tc.chooseMode("Segmented (DPC)");
            tc.showWindow(tc.App.ShowSaveWindow);
            tc.saveImages("DiffractionMask", tiff=true, png=false);
            tc.saveImages("DiffractionMask", tiff=true, png=false);
            n = numel(imfinfo(tc.imageFile("DiffractionMask") + ".tif"));
            tc.verifyEqual(n, tc.App.NSeg.Value*tc.App.NRung.Value);
        end

        function pngWithoutAnnotationsForConstantImage(tc)
            tc.App.core.images.Real = 5*ones(tc.SCAN, "single");
            tc.App.core.SettingsApp.plot_image(tc.event(tc.App.UpdateImages), "Real");
            tc.saveImages("Real", tiff=false, png=true);
            tc.verifyTrue(isfile(tc.imageFile("Real") + ".png"));
        end

        function pngWithAnnotationsExportsTheAxes(tc)
            % print() refused the image windows (they hold UI components) and left
            % the app locked; the annotated PNG now comes from exportgraphics
            tc.App.core.images.Real = reshape(single(1:prod(tc.SCAN)), tc.SCAN);
            tc.App.core.SettingsApp.plot_image(tc.event(tc.App.UpdateImages), "Real");
            tc.App.core.ExportApp.SaveImageDPI.Value = 72;
            tc.saveImages("Real", tiff=false, png=true, annotations=true);
            f = tc.imageFile("Real") + ".png";
            tc.assertTrue(isfile(f));
            tc.verifyEqual(size(imread(f), 3), 3);
            tc.verifyEqual(string(tc.App.core.ExportApp.SavePanel.Enable), "on", ...
                "windows are re-enabled after saving");
        end
    end

    properties (TestParameter)
        byteOrder = {"l", "b"}
    end

    methods
        function selectExport(tc, type, byteOrder)
            tc.App.core.ExportApp.SaveTabGroup.SelectedTab = tc.App.core.ExportApp.ExportDatasetTab;
            tc.App.core.ExportApp.ExportDataType.Value = char(type);
            tc.App.core.ExportApp.ExportByteOrder.Value = char(byteOrder);
            tc.App.core.ExportApp.ExportFilename.Value = 'export';
            tc.App.core.ExportApp.ExportDimensionSuffix.Value = false;
        end

        function saveImages(tc, id, opts)
            arguments
                tc; id (1,1) string; opts.tiff (1,1) logical; opts.png (1,1) logical
                opts.annotations (1,1) logical = false
            end
            tc.App.core.ExportApp.SaveTabGroup.SelectedTab = tc.App.core.ExportApp.SaveImagesTab;
            tc.App.core.ExportApp.SaveImageTIFF.Value = opts.tiff;
            tc.App.core.ExportApp.SaveImagePNG.Value = opts.png;
            tc.App.core.ExportApp.SaveImageAnnotations.Value = opts.annotations;
            tc.App.core.ExportApp.SaveImageList.Value = {char(id)};
            tc.uiPress(tc.App.core.ExportApp.SaveExport);
            tc.verifySaved();
        end

        function f = imageFile(tc, id)
            items = string(tc.App.core.ExportApp.SaveImageList.Items);
            f = fullfile(tc.TempDir, items(string(tc.App.core.ExportApp.SaveImageList.ItemsData) == id));
        end
    end
end
