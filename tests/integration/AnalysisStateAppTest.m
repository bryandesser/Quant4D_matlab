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
            tc.verifyTrue(isfield(s.display, "Diffraction"));                 % the JSON's image names
        end

        function annularRoundTrip(tc)
            tc.chooseMode("Annular");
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

        function iCoMBackgroundRoundTrip(tc)
            tc.chooseMode("Center of Mass");
            tc.uiChoose(tc.App.icom_background, "Mean");
            s = tc.App.capture_state();
            tc.verifyEqual(s.annular.icom_background, "mean");
            tc.uiChoose(tc.App.icom_background, "None");
            tc.App.apply_state(s);
            tc.verifyEqual(string(tc.App.icom_background.Value), "mean");
            s.annular = rmfield(s.annular, "icom_background");         % an older session
            tc.App.apply_state(s);
            tc.verifyEqual(string(tc.App.icom_background.Value), "plane");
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
            tc.chooseMode("Annular");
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

        function fileRoiFromASessionCanBeInverted(tc)
            % feedback 2026-12-23: Invert stayed greyed after a session with an ROI from a file
            tc.chooseMode("Annular");
            m = zeros(tc.App.core.dataset_parameters.n_frames);  m(2:3, 2:4) = 1;
            s = tc.App.capture_state();
            s.roi = struct("shape", "file", "invert", false, "pattern", "sum", "file_mask", m, "geometry", []);
            tc.App.apply_state(s, "roi");
            drawnow
            tc.verifyEqual(string(tc.App.RealROIShape.Value), "file");
            tc.verifyTrue(logical(tc.App.RealROIInvert.Enable));
            tc.App.RealROIInvert.Value = true;
            tc.App.realspace_ROI_callbacks(struct("Source", tc.App.RealROIInvert, "EventName", "ValueChanged"));
            drawnow
            tc.verifyEqual(logical(tc.App.core.masks.real), ~logical(m));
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

        function customMasksRoundTrip(tc)
            % every mask type keeps its geometry, options, centre axis and formula (no warning)
            app = tc.App;
            tc.chooseMode("Custom Detectors");
            c = app.core.center;
            tc.uiPress(app.CustomDetectorNewGrid);
            tc.uiPress(app.CustomDetectorNewGridNoCenter);
            tc.uiPress(app.CustomDetectorNewBandpass);
            tc.uiPress(app.CustomDetectorNewWedge);
            app.core.tmp_variables.next_polygon = c + [-3 -2; 3 -2; 0 3];
            tc.uiPress(app.CustomDetectorNewPolygon);
            M = app.core.annotations.Custom;
            M.A{1}.Center = c + [4 1];  M.A{2}.Center = c + [-1 5];  set([M.A{1} M.A{2}], "Radius", 1.5);
            M.B{1}.Center = c + [3 3];  M.B{2}.Center = c + [-3 3];  set([M.B{1} M.B{2}], "Radius", 1.25);
            M.C{1}.Radius = 2;  M.C{2}.Radius = 6;
            M.D{1}.Position = c + [5 1];  M.D{2}.Position = c + [1 5];
            M.A{1}.UserData.Axis = c + [1 -1];
            M.B{1}.UserData.Color = [0.2 0.6 0.9];          % as the Color button does
            tc.uiPress(app.CustomDetectorNewMath);
            app.core.SettingsApp.MathFormula.Value = {'A | C'};
            tc.uiPress(app.core.SettingsApp.Evaluate);
            saved = app.capture_state("custom");
            tc.chooseMode("Annular");
            tc.chooseMode("Custom Detectors");
            tc.verifyWarningFree(@() app.apply_state(saved, "custom"));
            drawnow
            again = app.capture_state("custom").custom.masks;
            want = saved.custom.masks;
            tc.assertNumElements(again, numel(want));
            for k = 1:numel(want)
                w = want{k};  g = again{k};
                tc.verifyEqual([g.id g.type], [w.id w.type], "the saved ID (formulas name masks by it)");
                for name = ["p1" "p2" "r1" "r2" "vertices" "axis"]
                    tc.verifyEqual(double(g.(name)), double(w.(name)), "AbsTol", 1e-6, w.id + " " + name);
                end
                tc.verifyEqual([g.mirrored g.inverted], [w.mirrored w.inverted], w.id);
                tc.verifyEqual(g.color, w.color, "AbsTol", 1e-9, w.id + " color");
            end
            tc.verifyEqual(again{end}.formula, "A | C");
            tc.verifyEqual(again{2}.color, [0.2 0.6 0.9], "AbsTol", 1e-9);
            tc.verifyEqual(app.core.annotations.Custom.B{2}.Color, [0.2 0.6 0.9], "AbsTol", 1e-9, "drawn in it");
            tc.verifyTrue(any(app.core.masks.Custom.C(:)), "masks are computed again");
        end

        function windowsStayWhereTheyAre(tc)
            % a session says which windows are shown, but does not move them (that is a layout's job)
            fig = tc.App.core.figures.Diffraction;
            here = fig.Position;
            s = tc.App.capture_state();
            s.windows.Diffraction.geometry = here + [80 -60 0 0];
            tc.App.apply_state(s, "windows");
            drawnow
            tc.verifyEqual(fig.Position(1:2), here(1:2));
        end

        function wrongDetectorSizeIsRefused(tc)
            s = tc.App.capture_state();
            s.dataset.import.detector = [64 64];
            tc.verifyError(@() tc.App.apply_state(s), "Quant4D:state");
        end
    end
end
