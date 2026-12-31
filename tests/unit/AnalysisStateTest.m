classdef AnalysisStateTest < matlab.unittest.TestCase
    %ANALYSISSTATETEST  Analysis-state helpers in src/+quant4d/+internal (Python equivalent:
    %   tests/integration/test_analysis_state.py): names, JSON, migration and rescaling.

    methods (TestClassSetup)
        function addSrc(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (Test)
        function transposedDiffractionState(tc)
            % feedback 2026-12-22, as the Python test_swap_*: swapped positions, turned angles,
            % the scan direction +90 with the y flip set (the same scan-frame CoM field)
            s.calibration = struct("beam_centre_px", [10 20]);
            s.annular = struct("rotation_deg", 30, "scan_dir_deg", 10, "scan_y_flip", false);
            s.virtual = struct("centre_px", [3 4], "mirror_angle_deg", 0);
            s.custom = struct("combine", "Union", "masks", {{struct("p1", [1 2], "p2", [], ...
                "vertices", [0 1; 2 3], "axis", [5 6], "file_mask", [1 2; 3 4])}});
            t = quant4d.internal.transposeDiffractionState(s);
            tc.verifyEqual(t.calibration.beam_centre_px, [20 10]);
            tc.verifyEqual(t.annular.rotation_deg, 60);
            tc.verifyEqual(t.annular.scan_dir_deg, 100);
            tc.verifyTrue(t.annular.scan_y_flip);
            tc.verifyEqual(t.virtual.centre_px, [4 3]);
            tc.verifyEqual(t.virtual.mirror_angle_deg, 90);
            m = t.custom.masks{1};
            tc.verifyEqual(m.p1, [2 1]);
            tc.verifyEqual(m.vertices, [1 0; 3 2]);
            tc.verifyEqual(m.axis, [6 5]);
            tc.verifyEqual(m.file_mask, [1 3; 2 4]);
            % the CoM field: R(sd)*F^f*c is the same for the swapped components
            c = [0.3; -0.7];
            field = @(sd, f, v) [cosd(sd) -sind(sd); sind(sd) cosd(sd)]*diag([1, 1-2*f])*v;
            tc.verifyEqual(field(100, true, c([2 1])), field(10, false, c), "AbsTol", 1e-12);
            back = quant4d.internal.transposeDiffractionState(t);
            tc.verifyEqual(back.annular.scan_dir_deg, 10);
            tc.verifyFalse(back.annular.scan_y_flip);
        end

        function anotherFilesHeaderIsKept(tc)
            % a batch run used the offset, type and voltage of the session's file for all files
            header = struct("data_type", "u2", "byte_order", "l", "offset", 3072, "frame_header", 0, ...
                "frame_footer", 0, "detector", [8 6], "scan", [6 4], "frame_count", 24, "kV", 300, ...
                "scan_step", [], "scan_units", []);
            imp = struct("axis_order", "kr", "data_type", "i2", "byte_order", "b", "offset", 1024, ...
                "frame_header", 0, "frame_footer", 0, "detector", [8 6], "scan", [12 2], "kV", 80, ...
                "scan_step", 0.5, "scan_units", "nm", "memory", "Physical Memory");
            out = quant4d.internal.sessionImport(imp, header, false);
            tc.verifyEqual(out.offset, 3072);
            tc.verifyEqual(out.data_type, "u2");
            tc.verifyEqual(out.byte_order, "l");
            tc.verifyEqual(out.kV, 300);
            tc.verifyEqual(out.scan_step, 0.5, "not in the header");
            tc.verifyEqual(out.scan, [12 2], "a stack of 24 frames: the session's scan shape");
            tc.verifyEqual(out.memory, "Physical Memory");
            header.frame_count = 30;  header.scan = [6 5];
            tc.verifyEqual(quant4d.internal.sessionImport(imp, header, false).scan, [6 5]);
            tc.verifyEqual(quant4d.internal.sessionImport(imp, [], false), imp, "no header: the session's layout");
        end

        function bandpassFollowsTheScanSize(tc)
            % limits are cycles per scan width: a full filter of a 12 x 12 scan cut a 36 x 36 one
            f = @quant4d.internal.bandpassFor;
            imp = struct("scan", [12 12], "scan_step", 1, "scan_units", "nm");
            tc.verifyEqual(f([0 9], imp, [36 36], 1, "nm", 26), [0 26]);
            tc.verifyEqual(f([1 4], imp, [36 36], 1, "nm", 26), [3 12]);
            tc.verifyEqual(f([1 4], imp, [36 36], 0.5, "nm", 26), [1.5 6]);
            tc.verifyEqual(f([1 4], imp, [36 36], 5, "A", 26), [1.5 6]);
            tc.verifyEqual(f([1 4], imp, [12 12], 0.5, "nm", 9), [1 4], "the same scan size: as it was");
            tc.verifyEqual(f([1 4], struct(), [36 36], 1, "nm", 26), [1 4]);
        end

        function sizesFollowTheAxisOrder(tc)
            % the header gives the file's dimensions 1-2 and 3-4, the session detector and scan
            header = struct("data_type", "u2", "byte_order", "l", "offset", 0, "frame_header", 0, ...
                "frame_footer", 0, "detector", [6 5], "scan", [4 3], "frame_count", 0, "kV", [], ...
                "scan_step", 0.1, "scan_units", "1/nm");
            imp = struct("axis_order", "rk", "detector", [4 3], "scan", [6 5], "scan_step", 2, "scan_units", "nm");
            out = quant4d.internal.sessionImport(imp, header, false);
            tc.verifyEqual([out.detector out.scan], [4 3 6 5]);
            tc.verifyEqual(out.scan_step, 2, "the header's is of the detector");
            imp.axis_order = "rk_inv";
            out = quant4d.internal.sessionImport(imp, header, false);
            tc.verifyEqual([out.detector out.scan], [3 4 5 6]);
            imp.axis_order = "kr_inv";
            out = quant4d.internal.sessionImport(imp, header, false);
            tc.verifyEqual([out.detector out.scan], [5 6 3 4]);
            imp.axis_order = "rk";
            header.scan = [12 1];  header.frame_count = 12;         % a stack of 12 images
            out = quant4d.internal.sessionImport(imp, header, false);
            tc.verifyEqual([out.detector out.scan], [4 3 6 5]);
            header.ordered = false;  header.scan = [4 3];  header.frame_count = 0;      % HDF5
            out = quant4d.internal.sessionImport(imp, header, false);
            tc.verifyEqual([out.detector out.scan], [6 5 4 3]);
            tc.verifyEqual(out.scan_step, 0.1);
        end

        function theSessionsOwnFileGetsEverythingBack(tc)
            header = struct("data_type", "u2", "offset", 3072);
            imp = struct("data_type", "i2", "offset", 512);
            tc.verifyEqual(quant4d.internal.sessionImport(imp, header, true), imp);
            imp.data_type = "f4";                   % recorded by 3.8 and earlier for a file of integers
            tc.verifyEqual(quant4d.internal.sessionImport(imp, header, true).data_type, "u2");
            imp.offset = 1024;                      % recorded by 3.8 and earlier for every MRC file
            tc.verifyEqual(quant4d.internal.sessionImport(imp, header, true).offset, 3072);
            header.offset = 1024;                   % no extended header
            tc.verifyEqual(quant4d.internal.sessionImport(imp, header, true).offset, 1024);
        end

        function mathMasksAreEvaluatedInOrder(tc)
            order = @quant4d.internal.dependentMasks;
            tc.verifyEqual(order(["A" "B" "C" "D"], ["" "C | A" "A & 1" "2"], "A"), ["C" "B"]);
            tc.verifyEqual(order(["A" "B"], ["" "A"], "B"), strings(1, 0));
            tc.verifyEqual(order(["A" "AB" "C"], ["" "1" "AB"], "A"), strings(1, 0), "AB is not A and B");
            tc.verifyEqual(order(["A" "B" "C"], ["" "A + C" "B"], "A"), ["B" "C"], "a circle: once each");
        end

        function namesTranslateBothWays(tc)
            n = @quant4d.internal.stateNames;
            tc.verifyEqual(n("mode", "toJson", "Annular"), "AnnMod");
            tc.verifyEqual(n("mode", "fromJson", "VrApMod"), "Virtual");
            tc.verifyEqual(n("dtype", "toJson", "single"), "f4");
            tc.verifyEqual(n("dtype", "fromJson", "u2"), "uint16");
            tc.verifyError(@() n("image", "toJson", "Diffraction"), ?MException);   % the same in both
        end

        function jsonRoundTripWritesNullAndKeepsArrays(tc)
            s = struct("schema_version", 1, "calibration", struct("bandpass", [], "beam_centre_px", [3 4]), ...
                "custom", struct("combine", "Union", "masks", {{}}));
            text = quant4d.internal.stateJson("encode", s);
            tc.verifySubstring(char(text), '"bandpass": null');
            back = quant4d.internal.stateJson("decode", text);
            tc.verifyEmpty(back.calibration.bandpass);
            tc.verifyEqual(back.calibration.beam_centre_px(:).', [3 4]);
            tc.verifyEmpty(back.custom.masks);
        end

        function readsPythonsBase64Npy(tc)
            % {"__npy__": ...} as Python's state.dumps writes a large array: 2 x 3 float32, C order
            header = "{'descr': '<f4', 'fortran_order': False, 'shape': (2, 3), }";
            header = header + string(repmat(' ', 1, 64 - mod(10 + strlength(header) + 1, 64))) + newline;
            bytes = [uint8(147) uint8('NUMPY') uint8([1 0]) typecast(uint16(strlength(header)), "uint8") ...
                     uint8(char(header)) typecast(single([1 2 3 4 5 6]), "uint8")];
            text = sprintf('{"schema_version": 1, "m": {"__npy__": "%s"}}', matlab.net.base64encode(bytes));
            s = quant4d.internal.stateJson("decode", text);
            tc.verifyEqual(s.m, [1 2 3; 4 5 6]);
        end

        function newerSchemaIsRefused(tc)
            tc.verifyError(@() quant4d.internal.migrateState(struct("schema_version", 99)), "Quant4D:state");
            tc.verifyError(@() quant4d.internal.migrateState(struct()), "Quant4D:state");
        end

        function rescaleKeepsMradAndOffsets(tc)
            s = struct("calibration", struct("beam_centre_px", [10 10], "beam_radius_px", 4, "mrad_per_px", 1, ...
                           "convergence_mrad", 4), ...
                       "annular", struct("inner_px", 8, "outer_px", 20), ...
                       "virtual", struct("centre_px", [14 10], "radius_px", 2), ...
                       "custom", struct("masks", {{struct("p1", [12 10], "r1", 3, ...
                           "vertices", [10 10; 12 10; 10 12])}}));
            r = quant4d.internal.rescaleState(s, 0.5, [20 20]);
            tc.verifyEqual(r.calibration.beam_radius_px, 8);
            tc.verifyEqual(r.calibration.convergence_mrad, 4);
            tc.verifyEqual([r.annular.inner_px r.annular.outer_px], [16 40]);
            tc.verifyEqual(r.virtual.centre_px, [28 20]);
            tc.verifyEqual(r.custom.masks{1}.p1, [24 20]);
            tc.verifyEqual(r.custom.masks{1}.vertices(3,:), [20 24]);
            tc.verifyEqual(s.annular.inner_px, 8);                              % input unchanged
        end

        function sharedFixturesRead(tc)
            % the session files shared with Python Quant4D (tests/fixtures/sessions)
            root = fileparts(fileparts(mfilename("fullpath")));
            files = dir(fullfile(root, "fixtures", "sessions", "*.q4d.json"));
            tc.assumeNotEmpty(files);
            for f = reshape(files, 1, [])
                s = quant4d.internal.stateJson("decode", fileread(fullfile(f.folder, f.name)));
                tc.verifyLessThanOrEqual(s.schema_version, 1, f.name);
                mode = quant4d.internal.stateNames("mode", "fromJson", s.mode);
                tc.verifyTrue(ismember(mode, ["Preview" "Alignment" "Annular" "CoM" "DPC" "Virtual" "Custom"]), f.name);
            end
        end
    end
end
