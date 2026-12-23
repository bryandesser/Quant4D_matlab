classdef ImportPipelineTest < q4dtest.AppTestCase
    %IMPORTPIPELINETEST  File -> app.data, through the Import window
    %   (Python: tests/integration/test_import_pipeline.py, test_emd_import.py).
    %
    %   Every case compares app.data with the array that was written, so a wrong stride,
    %   byte order, axis order, type or binning shows up as a value mismatch.

    properties (TestParameter)
        intType = struct( ...
            "uint8",  {{"uint8",  "8-bit Unsigned"}}, ...
            "int16",  {{"int16",  "16-bit Signed"}}, ...
            "uint16", {{"uint16", "16-bit Unsigned"}}, ...
            "uint32", {{"uint32", "32-bit Unsigned"}}, ...
            "double", {{"double", "64-bit Real"}})
    end

    methods (Test)
        function float32FramesContiguous(tc)
            tc.importSynthetic();
            tc.verifyEqual(string(tc.App.Mode.Value), "Alignment");
            tc.verifyDataEquals(tc.Data);
        end

        function otherDataTypes(tc, intType)
            % read_file used a hard-coded 4-byte frame stride and kept integer data as integers
            [precision, label] = intType{:};
            expected = round(100*q4dtest.makeDataset());
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "typed.bin"), expected, Precision=precision);
            tc.importFile(p, DataType=label);
            tc.verifyDataEquals(expected, [], quant4d.internal.outputClass(precision));
            tc.verifyNotEmpty(tc.App.core.images.Real, "first image update failed (mtimes on integer data?)");
        end

        function bigEndian(tc)
            % read_file / preview_frame ignored the byte order (fread(..., "l"))
            expected = q4dtest.makeDataset();
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "be.bin"), expected, ByteOrder="b");
            tc.importFile(p, ByteOrder="Big Endian");
            tc.verifyDataEquals(expected);
        end

        function bigEndianUint16LikeMedipix(tc)
            expected = round(1000*q4dtest.makeDataset());
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "mib_like.bin"), expected, ...
                                 Precision="uint16", ByteOrder="b", Header=384);
            tc.importFile(p, DataType="16-bit Unsigned", ByteOrder="Big Endian", Header=384);
            tc.verifyDataEquals(single(expected));
        end

        function headerFooterAndOffset(tc)
            expected = q4dtest.makeDataset();
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "hf.bin"), expected, ...
                                 Header=32, Footer=1024, Offset=512);
            tc.importFile(p, Header=32, Footer=1024, Offset=512);
            tc.verifyDataEquals(expected);
        end

        function realSpaceMajorOrder(tc)
            expected = q4dtest.makeDataset();
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "rk.bin"), expected, Order="rk");
            % D1: the size fields stay detector/scan whatever the axis order
            tc.importFile(p, AxisOrder="(rₓ rᵧ kₓ kᵧ)");
            tc.verifyDataEquals(expected);
        end

        function binning2(tc)
            data = q4dtest.makeDataset();
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "bin.bin"), data);
            tc.importFile(p, Binning=2);
            sz = size(data);
            expected = squeeze(sum(reshape(data, [2 sz(1)/2 2 sz(2)/2 sz(3:4)]), [1 3]));
            tc.verifyDataEquals(reshape(expected, [sz(1:2)/2 sz(3:4)]), 1e-5);
        end

        function hdf5NonSquareDetector(tc)
            % read_file built the HDF5 file space as [.. n_pixels_total(2) n_pixels_total(2)]
            expected = q4dtest.makeDataset();
            p = q4dtest.writeHDF5(fullfile(tc.TempDir, "data.h5"), expected);
            tc.importFile(p);
            tc.verifyDataEquals(expected);
        end

        function hdf5ThreeDimensional(tc)
            % (N, ky, kx) datasets are common; the hand-built 4-D file space cannot read them
            data = q4dtest.makeDataset();
            sz = size(data);
            p = q4dtest.writeHDF5(fullfile(tc.TempDir, "data3d.h5"), reshape(data, sz(1), sz(2), []));
            tc.fillImportForm(p);
            tc.uiType(tc.App.core.ImportApp.ImportFramesX, sz(3));   % 24 frames: the sqrt guess gives 5 x 5
            tc.uiType(tc.App.core.ImportApp.ImportFramesY, sz(4));
            tc.uiPress(tc.App.core.ImportApp.ImportData);
            tc.verifyEqual(size(gather(tc.App.core.data)), [prod(sz(1:2)) prod(sz(3:4))]);
        end

        function importWindowHidesTheMaskWindows(tc)
            % feedback 2026-12-23: the real-space and diffraction masks stayed up
            tc.importSynthetic();
            figs = tc.App.core.figures;
            masks = [figs.RealMask figs.DiffractionMask];
            set(masks, "Visible", "on");
            tc.showWindow(tc.App.ShowImportWindow);
            tc.verifyEqual(string(get(masks, "Visible")), ["off"; "off"]);
            tc.verifyEqual(string(figs.Import.Visible), "on");
        end

        function hdf5SubDatasetListRefreshesWhenPathTyped(tc)
            two = q4dtest.writeHDF5(fullfile(tc.TempDir, "two.h5"), q4dtest.makeDataset());
            h5create(two, "/extra", [4 4]);
            one = q4dtest.writeHDF5(fullfile(tc.TempDir, "one.h5"), q4dtest.makeDataset());
            tc.showWindow(tc.App.ShowImportWindow);
            tc.uiType(tc.App.core.ImportApp.ImportFilePath, char(two));
            tc.uiType(tc.App.core.ImportApp.ImportFilePath, char(one));
            tc.verifyNumElements(tc.App.core.ImportApp.SubDataset.Items, 1, "stale items from the previous file");
        end

        function empadSizeCheckUsesBothScanAxes(tc)
            % A footerless 128-by-128 float32 scan is EMPAD v2. The
            % non-square scan distinguishes FramesX*FramesY from FramesX^2.
            data = q4dtest.makeDataset(8, 4, 128, 128);
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "scan_x8_y4.raw"), data);   % no footer
            tc.showWindow(tc.App.ShowImportWindow);
            tc.uiType(tc.App.core.ImportApp.ImportFilePath, char(p));
            importer = tc.App.core.ImportApp;
            tc.verifyEqual(importer.FileKind, "EMPAD", "recognized footerless EMPAD v2");
            tc.verifyEqual([importer.ImportFramesX.Value importer.ImportFramesY.Value], [8 4]);
            tc.verifyEqual(importer.DataFooter.Value, 0);
            tc.uiPress(importer.ImportData);
            tc.verifyDataEquals(data);
        end

        function secondImportKeepsScaleBarWorking(tc)
            % A second import clears common_parameters and sets the axes limits before the
            % transmitted beam is reset; the scale-bar zoom listener used to fail there.
            tc.importSynthetic();
            app = tc.App;
            tc.verifyNotEmpty(findobj(app.core.image_axes.Diffraction, "Tag", "ScaleBar"));
            saved = app.core.common_parameters;
            app.core.common_parameters = [];                % as import_data leaves it
            tc.verifyWarningFree(@() app.draw_scale_bar("Diffraction"));
            app.core.common_parameters = saved;
            tc.importSynthetic();
            bars = findobj(app.core.image_axes.Diffraction, "Tag", "ScaleBar");
            tc.verifyNumElements(bars, 1, "one scale bar after re-import");
            tc.verifyClass(bars.UserData, "event.proplistener");
            tc.verifyDataEquals(tc.Data);
        end

        function cancellingImportLeavesNothingLoaded(tc)
            tc.showWindow(tc.App.ShowImportWindow);
            close(tc.App.core.figures.Import);              % = CancelImport
            tc.verifyEmpty(tc.App.core.data);
            tc.verifyEqual(string(tc.App.Mode.Value), "Preview");
        end
    end
end
