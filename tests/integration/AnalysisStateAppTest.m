classdef AnalysisStateAppTest < q4dtest.AppTestCase
    %ANALYSISSTATEAPPTEST  Quant4D.capture_state / apply_state on a loaded dataset
    %   (Python: tests/integration/test_analysis_state.py).

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
        end
    end

    methods (Test)
        function captureHasEverySection(tc)
            s = tc.App.capture_state();
            for name = ["calibration" "mode" "annular" "virtual" "custom" "roi" "display" "windows" "dataset"]
                tc.verifyTrue(isfield(s, name), name);
            end
            tc.verifyEqual(s.dataset.import.detector, tc.DET);
            tc.verifyEqual(s.dataset.import.data_type, "f4");
            tc.verifyTrue(isfield(s.display, "Dfrn"));                        % the JSON's image names
        end

        function annularRoundTrip(tc)
            tc.chooseMode("Annular/Round");
            saved = tc.App.capture_state();
            tc.chooseMode("Virtual Aperture");
            tc.App.apply_state(saved);
            drawnow
            tc.verifyEqual(string(tc.App.Mode.Value), "Annular");
            again = tc.App.capture_state();
            tc.verifyEqual(again.calibration.beam_centre_px, saved.calibration.beam_centre_px, "AbsTol", 1e-9);
            tc.verifyEqual([again.annular.inner_px again.annular.outer_px], ...
                [saved.annular.inner_px saved.annular.outer_px], "AbsTol", 1e-9);
            tc.verifySize(tc.App.core.images.Real, tc.SCAN);
        end

        function jsonRoundTripThroughTheApp(tc)
            tc.chooseMode("Virtual Aperture");
            s = tc.App.capture_state();
            s.virtual.centre_px = [15 9];          % 0-based, as Python writes it
            s.virtual.radius_px = 3;
            s.virtual.invert = true;
            text = quant4d.internal.stateJson("encode", s);
            tc.App.apply_state(quant4d.internal.stateJson("decode", text));
            drawnow
            tc.verifyEqual(tc.App.core.common_parameters.virtual_aperture_center, [16 10], "AbsTol", 1e-9);  % 1-based
            v = tc.App.capture_state("virtual").virtual;
            tc.verifyEqual(v.centre_px, [15 9], "AbsTol", 1e-9);
            tc.verifyEqual(v.radius_px, 3, "AbsTol", 1e-9);
            tc.verifyTrue(v.invert);
        end

        function rectangleRoiRoundTrip(tc)
            tc.chooseMode("Annular/Round");
            s = tc.App.capture_state();
            s.roi = struct("shape", "rectangle", "invert", false, "pattern", "sum", "file_mask", [], ...
                "geometry", struct("center", [2.5 1.5], "size", [3 2], "angle", 0));
            tc.App.apply_state(s, "roi");
            drawnow
            r = tc.App.capture_state("roi").roi;
            tc.verifyEqual(r.shape, "rectangle");
            tc.verifyEqual(r.geometry.center, [2.5 1.5], "AbsTol", 1e-6);
            tc.verifyEqual(r.geometry.size, [3 2], "AbsTol", 1e-6);
        end

        function pythonFixtureApplies(tc)
            % a session written in the shared format (tests/fixtures/sessions) sets the MATLAB app
            root = fileparts(fileparts(mfilename("fullpath")));
            s = quant4d.internal.stateJson("decode", fileread(fullfile(root, "fixtures", "sessions", "annular_v1.q4d.json")));
            tc.App.apply_state(s, ["calibration" "mode" "annular"]);
            drawnow
            tc.verifyEqual(string(tc.App.Mode.Value), "Annular");
            tc.verifyEqual([tc.App.TransBeamX.Value tc.App.TransBeamY.Value], [15 7.5], "AbsTol", 1e-6);
        end

        function wrongDetectorSizeIsRefused(tc)
            s = tc.App.capture_state();
            s.dataset.import.detector = [64 64];
            tc.verifyError(@() tc.App.apply_state(s), "Quant4D:state");
        end
    end
end
