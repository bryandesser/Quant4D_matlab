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

        function namesTranslateBothWays(tc)
            n = @quant4d.internal.stateNames;
            tc.verifyEqual(n("mode", "toJson", "Annular"), "AnnMod");
            tc.verifyEqual(n("mode", "fromJson", "VrApMod"), "Virtual");
            tc.verifyEqual(n("dtype", "toJson", "single"), "f4");
            tc.verifyEqual(n("dtype", "fromJson", "u2"), "uint16");
            tc.verifyEqual(n("image", "toJson", "Diffraction"), "Dfrn");
            tc.verifyEqual(n("image", "fromJson", "iCoM"), "iCoM");              % same in both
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
