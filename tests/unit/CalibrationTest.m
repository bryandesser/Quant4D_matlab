classdef CalibrationTest < matlab.unittest.TestCase
    %CALIBRATIONTEST  Calibration helpers in src/+quant4d (Python equivalent:
    %   callbacks/io/emd.py, io/dm.py, scan_step.py and scale_bar.py).

    methods (TestClassSetup)
        function addSrc(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (Test)
        function relativisticWavelength(tc)
            tc.verifyEqual(quant4d.electronWavelength(300), 0.019687, "AbsTol", 1e-6);
            tc.verifyEqual(quant4d.electronWavelength(200), 0.025079, "AbsTol", 1e-6);
        end

        function mradPerUnitConvertsAnglesAndFrequencies(tc)
            tc.verifyEqual(quant4d.mradPerUnit("mrad"), 1);
            tc.verifyEqual(quant4d.mradPerUnit("rad"), 1000);
            tc.verifyEqual(quant4d.mradPerUnit("µrad"), 1e-3);
            tc.verifyTrue(isnan(quant4d.mradPerUnit("A^-1")));            % needs a voltage
            lambda = quant4d.electronWavelength(300);
            tc.verifyEqual(quant4d.mradPerUnit("A^-1", 300), 1000*lambda, "RelTol", 1e-12);
            tc.verifyEqual(quant4d.mradPerUnit("1/nm", 300), 100*lambda, "RelTol", 1e-12);
            tc.verifyTrue(isnan(quant4d.mradPerUnit("pixels", 300)));
        end

        function scanUnitAliases(tc)
            [c, t] = quant4d.scanUnits("Å");
            tc.verifyEqual([c t], ["A" "Å"]);
            tc.verifyEqual(quant4d.scanUnits("px"), "pixels");
            tc.verifyEqual(quant4d.scanUnits("µm"), "um");
            [c, t] = quant4d.scanUnits("m");                               % unknown: kept
            tc.verifyEqual([c t], ["m" "m"]);
        end

        function niceLengthRoundsDownAndRelabels(tc)
            [s, u, len] = quant4d.niceLength(37, "px");
            tc.verifyEqual({s, u, len}, {20, "px", 20});
            [s, u, len] = quant4d.niceLength(4.3, "mrad");
            tc.verifyEqual({s, u, len}, {2, "mrad", 2});
            [s, u, len] = quant4d.niceLength(73, "A");                     % 7.3 nm -> 5 nm
            tc.verifyEqual({s, u}, {5, "nm"});
            tc.verifyEqual(len, 50, "RelTol", 1e-12);
            [s, u] = quant4d.niceLength(2500, "nm");                       % 2.5 µm -> 2 µm
            tc.verifyEqual({s, u}, {2, "µm"});
            tc.verifyError(@() quant4d.niceLength(0, "px"), "Quant4D:scaleBar");
        end

        function usableCalibrationConvertsOrDrops(tc)
            cal = quant4d.calibration(q_pixel_size=0.01, q_units="A^-1", probe_radius_px=10);
            out = quant4d.usableCalibration(cal, 300);
            q = 0.01*quant4d.mradPerUnit("A^-1", 300);
            tc.verifyEqual(out.q_units, "mrad");
            tc.verifyEqual(out.q_pixel_size, q, "RelTol", 1e-12);
            tc.verifyEqual(out.probe_semiangle_mrad, 10*q, "RelTol", 1e-12);   % radius at the scale
            out = quant4d.usableCalibration(cal);                            % no voltage
            tc.verifyEqual(out.q_units, "pixels");                            % kept: a disk radius
            tc.verifyEmpty(quant4d.usableCalibration(quant4d.calibration()));
        end

        function calibrationForRegionShiftsAndBins(tc)
            cal = quant4d.calibration(beam_xy=[64.5 60], q_pixel_size=0.5, q_units="mrad", probe_radius_px=8);
            out = quant4d.calibrationForRegion(cal, [16 8], 2);
            tc.verifyEqual(out.beam_xy, ([64.5 60] - [16 8] + 0.5)/2 - 0.5);
            tc.verifyEqual(out.q_pixel_size, 1);
            tc.verifyEqual(out.probe_radius_px, 4);
        end

        function scaleBarSitsBottomRight(tc)
            % image axes (y reversed), 400 x 200 px on screen showing 100 x 50 data pixels
            g = quant4d.scaleBarGeometry([0.5 100.5], [0.5 50.5], "normal", "reverse", 0, [400 200], 1, "px");
            tc.verifyEqual(g.label, "20 px");
            tc.verifyEqual(g.rect, [78.5 47.5 20 1], "AbsTol", 1e-12);
            tc.verifyEqual(g.text, [88.5 47], "AbsTol", 1e-12);
            g = quant4d.scaleBarGeometry([0.5 100.5], [0.5 50.5], "normal", "reverse", 90, [200 400], 0.5, "nm");
            tc.verifyEqual(g.rect(4), 10, "AbsTol", 1e-12);               % rotated: the bar runs along y
            tc.verifyEqual(g.label, "5 nm");
            tc.verifyEmpty(quant4d.scaleBarGeometry([0 1], [0 1], "normal", "normal", 0, [0 0], 1, "px"));
        end

        function readsPy4dstemDataCube(tc)
            file = CalibrationTest.writeEmd(tc);
            info = quant4d.readEmdInfo(file);
            tc.assertNotEmpty(info);
            tc.verifyEqual(info.dataset, "/root/datacube/data");
            tc.verifyEqual(info.shape, [3 4 8 10]);                         % (ry, rx, py, px)
            cal = info.calibration;
            tc.verifyEqual(cal.beam_xy, [4.5 3.25]);                         % (x, y) = (qy0, qx0)
            tc.verifyEqual(cal.q_pixel_size, 0.25);
            tc.verifyEqual(cal.q_units, "mrad");
            tc.verifyEqual(cal.r_pixel_size, 2);
            tc.verifyEqual(cal.r_units, "A");
            tc.verifyEqual(cal.probe_semiangle_mrad, 21.4);
            tc.verifyEqual(info.accelerating_voltage_kV, 200);
            tc.verifyEqual(info.images, "/root/datacube/bf");
            notes = quant4d.describeEmd(info, 200);
            tc.verifyTrue(contains(notes, "Scan step: 2 A"));
            tc.verifyTrue(contains(notes, "applied to the transmitted beam"));
        end

        function notEmdGivesEmpty(tc)
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            file = fullfile(folder, "plain.h5");
            h5create(file, "/data", [2 2 2 2]);
            tc.verifyEmpty(quant4d.readEmdInfo(file));
            tc.verifyEmpty(quant4d.readEmdInfo(fullfile(folder, "missing.h5")));
        end

        function dmCalibrationReadsDimensions(tc)
            img.Dimensions = {64, 64, 32, 16};
            dims = {struct("Scale", 0.02, "Units", {{'1/nm'}}), struct("Scale", 0.02, "Units", '1/nm'), ...
                    struct("Scale", 1.5, "Units", 'nm'), struct("Scale", 1.5, "Units", uint16('nm'))};
            img.Calibrations.Dimension = dims;
            img.Voltage = 300000;
            c = quant4d.dmCalibration(img);
            tc.verifyEqual(c.scan, {1.5, "nm"});
            tc.verifyEqual(c.scan_y, {1.5, "nm"});
            tc.verifyEqual(c.detector, {0.02, "1/nm"});
            tc.verifyEqual(c.voltage_kV, 300);
            img.Dimensions = {64, 64};                                       % a single image: nothing
            c = quant4d.dmCalibration(img);
            tc.verifyEmpty(c.scan);
            tc.verifyEmpty(c.detector);
        end

        function sessionOfAnotherImportIsNotTheSame(tc)
            % feedback 2026-12-22: Open Session imports again when the file was imported otherwise
            loaded = struct("detector", [64 64], "scan", [32 32], "detector_part", [], ...
                "scan_part", [], "sub_image", "", "axis_order", "kr");
            tc.verifyTrue(quant4d.internal.sameImport(loaded, jsondecode(jsonencode(loaded))));
            tc.verifyTrue(quant4d.internal.sameImport(loaded, struct("detector", [64; 64])));
            part = loaded;
            part.scan_part = struct("start", [0 0], "size", [16 16], "sampling", 1);
            tc.verifyFalse(quant4d.internal.sameImport(loaded, part));
            other = loaded;
            other.detector = [128 128];
            tc.verifyFalse(quant4d.internal.sameImport(loaded, other));
        end

        function savePathHasOneKindOfSeparator(tc)
            % feedback 2026-12-22: "C:/data/run1\" showed in the Save window
            s = filesep;
            tc.verifyEqual(quant4d.internal.cleanPath("C:/data/run1\"), "C:" + s + "data" + s + "run1");
            tc.verifyEqual(quant4d.internal.cleanPath("/home/me//data/"), s + "home" + s + "me" + s + "data");
            tc.verifyEqual(quant4d.internal.cleanPath("C:\"), "C:" + s);
            tc.verifyEqual(quant4d.internal.cleanPath(""), "");
        end

        function ringStepDividesTheBeamRadius(tc)
            % feedback 2026-12-22: a whole number of annular steps out to the beam's edge
            w = quant4d.internal.fitRingStep(1.37, 10.4);
            tc.verifyEqual(10.4/w, round(10.4/w), "AbsTol", 1e-9);
            tc.verifyEqual(round(10.4/w), 8);
            tc.verifyEqual(quant4d.internal.fitRingStep(20, 3), 3);         % at most the radius
            tc.verifyEqual(quant4d.internal.fitRingStep(1.5, 0), 1.5);      % no beam yet: unchanged
        end

        function ringStepPrefersARoundStepDividingAlpha(tc)
            % feedback 2026-12-23: alpha = 12.5 px * 0.8 mrad/px = 10 mrad
            mrad = @(asked) 0.8*quant4d.internal.fitRingStep(asked/0.8, 12.5, 0.8);
            tc.verifyEqual(mrad(0.3), 0.25, "AbsTol", 1e-12);
            tc.verifyEqual(mrad(0.5), 0.5, "AbsTol", 1e-12);
            tc.verifyEqual(mrad(0.1), 0.1, "AbsTol", 1e-12);
            % feedback 2026-12-23: alpha = 12 mrad from a rounded scale (12/7 and 0.429 before)
            tc.verifyEqual(1.6282*quant4d.internal.fitRingStep(1, 7.37, 1.6282), 2, "RelTol", 5e-3);
            tc.verifyEqual(0.4349*quant4d.internal.fitRingStep(1, 27.59, 0.4349), 0.5, "RelTol", 5e-3);
            % alpha = 12.37 mrad: only 0.01 divides it, too fine: radius/n
            tc.verifyEqual(quant4d.internal.fitRingStep(1, 40, 0.3093), 1, "AbsTol", 1e-12);
            % alpha = 9.855.. mrad: no round step fits, radius/n
            w = quant4d.internal.fitRingStep(0.3/0.7371, 13.37, 0.7371);
            tc.verifyEqual(13.37/w, round(13.37/w), "AbsTol", 1e-9);
        end
    end

    methods (Static)
        function file = writeEmd(tc)
            % A minimal py4DSTEM EMD 1.0 file, written the way h5py lays it out
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            file = fullfile(folder, "cube.h5");
            h5create(file, "/root/datacube/data", [10 8 4 3], "Datatype", "single");   % (ry,rx,py,px) in C order
            h5create(file, "/root/datacube/bf/data", [4 3]);
            c = "/root/metadatabundle/calibration/";
            num = struct("Q_pixel_size", 0.25, "R_pixel_size", 2, "qx0_mean", 3.25, "qy0_mean", 4.5, ...
                         "convergence_semiangle_mrad", 21.4);
            for k = string(fieldnames(num))'
                h5create(file, c + k, 1);
                h5write(file, c + k, num.(k));
            end
            for k = ["Q_pixel_units" "R_pixel_units"]
                h5create(file, c + k, 1, "Datatype", "string");
            end
            h5write(file, c + "Q_pixel_units", "mrad");
            h5write(file, c + "R_pixel_units", "A");
            h5create(file, "/root/metadatabundle/quant4d/accelerating_voltage_kV", 1);
            h5write(file, "/root/metadatabundle/quant4d/accelerating_voltage_kV", 200);
            h5writeatt(file, "/", "emd_group_type", "file");
            h5writeatt(file, "/", "authoring_program", "test");
            h5writeatt(file, "/root/datacube", "python_class", "DataCube");
            h5writeatt(file, "/root/datacube/bf", "emd_group_type", "array");
        end
    end
end
