classdef RealSpaceRoiNumbersTest < q4dtest.AppTestCase
    %REALSPACEROINUMBERSTEST  Numbers for the real-space ROI (2026-12-17), as the Python version
    %   (tests/integration/test_realspace_roi_numbers.py): an Edit button flaps out the centre (a point:
    %   its position), the size (rectangle: width, height; ellipse: axis 1, axis 2, full lengths), the
    %   angle, polygon vertices and a Calibrated units tick box (off by default); with no scan step a link
    %   opens the scan step field. Sizes between frame edges; the angle from +x towards +y (scan rotation).

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
        end
    end

    methods
        function shape(tc, value)
            tc.App.mock_UI_callbacks(tc.App.RealROIShape, value);
            drawnow
        end

        function setField(tc, name, value, which)
            n = tc.App.roi_numbers;
            n.(name).Value = value;
            tc.App.apply_real_roi_numbers(which);
            drawnow
        end
    end

    methods (Test)
        function chosenROIIsSelectedForTheArrowKeys(tc)
            % feedback 2026-12-23: the arrow keys move a just-chosen ROI without a click first
            for value = ["rectangle" "ellipse" "point"]
                tc.shape(value);
                tc.verifyTrue(tc.App.core.annotations.RealROI.Real.Selected, value);
            end
        end

        function pointROIStaysOnTheScan(tc)
            % feedback 2026-12-23: frames 1..n, typed, dragged or moved with the keys
            tc.shape("point");
            app = tc.App;
            n = app.core.dataset_parameters.n_frames;
            tc.verifyEqual(app.RealROIFrameX.Limits, [1 n(1)]);
            tc.verifyEqual(app.RealROIFrameY.Limits, [1 n(2)]);
            roi = app.core.annotations.RealROI.Real;
            for k = 1:3
                app.nudge_selected_annotation("Real", [-10 10]);   % left, up (towards frame 1, 1)
            end
            drawnow
            tc.verifyEqual(roi.Position, [1 1]);
            tc.verifyEqual([app.RealROIFrameX.Value app.RealROIFrameY.Value], [1 1]);
            for k = 1:3
                app.nudge_selected_annotation("Real", [10 -10]);
            end
            drawnow
            tc.verifyEqual(roi.Position, double(n));
        end

        function roiFromFileInverts(tc)
            % feedback 2026-12-23: a real-space ROI from a file can be inverted
            m = false(tc.SCAN);  m(2:4, 2:3) = true;
            tc.App.enable_windows(false);              % as while the "Mask Imported" note is up
            tc.App.RealROIInvert.Enable = true;
            tc.App.enable_windows(true);
            tc.App.RealROIShape.Value = "file";
            tc.App.enable_windows(true);
            tc.verifyTrue(logical(tc.App.RealROIInvert.Enable), "kept on re-enabling");
            tc.App.RealROIShape.Value = "full";
            tc.App.enable_windows(true);
            f = fullfile(tc.TempDir, "roi.png");
            imwrite(m.', f);                           % images are stored row-major (y, x)
            q4dtest.dialogs("queue", "file", f);
            tc.shape("file");
            tc.verifyEqual(string(tc.App.RealROIShape.Value), "file");
            tc.verifyTrue(logical(tc.App.RealROIInvert.Enable));
            tc.verifyEqual(logical(tc.App.core.masks.real), m);
            before = tc.App.core.images.Diffraction;
            tc.uiPress(tc.App.RealROIInvert);
            tc.verifyTrue(logical(tc.App.RealROIInvert.Value));
            tc.verifyEqual(logical(tc.App.core.masks.real), ~m);
            tc.verifyNotEqual(tc.App.core.images.Diffraction, before);
            tc.uiPress(tc.App.RealROIInvert);
            tc.verifyEqual(logical(tc.App.core.masks.real), m);
        end

        function arrowKeysMoveTheSelectedROI(tc)
            % feedback 2026-12-22: arrow keys move the selected annotation, as a drag would
            tc.shape("rectangle");
            roi = tc.App.core.annotations.RealROI.Real;
            roi.Selected = true;
            p0 = roi.Position;
            tc.verifyTrue(tc.App.nudge_selected_annotation("Real", [1 0]));
            tc.verifyEqual(roi.Position(1:2), p0(1:2) + [1 0], "AbsTol", 1e-9);
            ax = tc.App.core.image_axes.Real;
            down = 1 - 2*(ax.YDir == "normal");                                 % screen up: y - 1 on an image
            tc.verifyTrue(tc.App.nudge_selected_annotation("Real", [0 10]));
            tc.verifyEqual(roi.Position(2), p0(2) - 10*down, "AbsTol", 1e-9);
            tc.verifyEqual(tc.App.RealROIFrameX.Value, round(roi.Position(1) + roi.Position(3)/2));
            roi.Selected = false;
            tc.verifyFalse(tc.App.nudge_selected_annotation("Real", [1 0]));   % nothing selected
            tc.shape("full");
        end

        function pointROISitsOnWholeFrames(tc)
            tc.shape("point");
            roi = tc.App.core.annotations.RealROI.Real;
            roi.Position = [3.4 2.6];               % the scan is 6 x 4 frames
            roi.Selected = true;
            tc.App.nudge_selected_annotation("Real", [1 0]);
            tc.verifyEqual(roi.Position, [4 3]);
            tc.shape("full");
        end

        function rowHasOnlyTheEditButton(tc)
            n = tc.App.roi_numbers;
            tc.shape("point");
            tc.verifyFalse(logical(tc.App.RealROIGrid.Visible), "the Frame X / Y spinners' grid is hidden");
            tc.verifyTrue(logical(n.Edit.Enable));
            % laid out in the row (it once sat beside zero-width columns, drawn at its default
            % position where clicks never reached it)
            drawnow
            tc.verifyEqual(n.Edit.Parent, tc.App.RealGrid);
            tc.verifyGreaterThanOrEqual(n.Edit.Position(3), 30);
            tc.verifyLessThanOrEqual(n.Edit.Position(3), 50);
            tc.shape("rectangle");
            tc.verifyEqual(string({n.WLabel.Text n.HLabel.Text}), ["Width" "Height"]);
            tc.shape("ellipse");
            tc.verifyEqual(string({n.WLabel.Text n.HLabel.Text}), ["Axis 1" "Axis 2"]);
            tc.shape("full");
            tc.verifyFalse(logical(n.Edit.Enable));
        end

        function editOpensAndClosesTheFlap(tc)
            tc.shape("rectangle");
            n = tc.App.roi_numbers;
            tc.uiPress(n.Edit);
            tc.verifyTrue(logical(n.Flap.Visible), "first press opens the flap");
            tc.verifyGreaterThan(tc.App.RealGrid.RowHeight{2}, 0);
            tc.verifyGreaterThan(tc.App.Quant4D_FigGrid.RowHeight{3}, 54, "the main window's ROI row grows");
            tc.verifyTrue(logical(n.W.Visible));
            tc.uiPress(n.Edit);
            tc.verifyFalse(logical(n.Flap.Visible), "second press closes it");
            tc.verifyEqual(tc.App.Quant4D_FigGrid.RowHeight{3}, 54);
        end

        function statusSummarisesTheRoi(tc)
            tc.shape("point");
            tc.setField("Cx", 3, "centre");
            tc.setField("Cy", 2, "centre");
            tc.verifyEqual(string(tc.App.RealROIStatus.Text), "(3, 2)");
            tc.shape("rectangle");
            tc.setField("W", 4, "size");
            tc.setField("H", 2, "size");
            tc.setField("Angle", 30, "angle");
            tc.verifyEqual(string(tc.App.RealROIStatus.Text), "(2, 4, 30°)", "height, width, angle");
            tc.shape("ellipse");
            tc.setField("W", 4, "size");
            tc.setField("H", 2, "size");
            tc.setField("Angle", 10, "angle");
            tc.verifyEqual(string(tc.App.RealROIStatus.Text), "(4, 2, 10°)", "axis 1, axis 2, angle");
            tc.shape("full");
            tc.verifyEqual(string(tc.App.RealROIStatus.Text), "");
        end

        function linkOpensTheScanStepField(tc)
            tc.shape("rectangle");
            n = tc.App.roi_numbers;
            tc.verifyTrue(logical(n.ScanStepLink.Visible), "no scan step: the link shows");
            tc.verifyFalse(logical(n.Calibrated.Enable));
            settings = tc.App.core.SettingsApp;
            settings.Settings_Fig.Visible = "off";
            tc.App.open_scan_step();
            tc.verifyEqual(string(settings.Settings_Fig.Visible), "on");
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.WindowsTab);
            tc.verifyEqual(settings.WindowResizeTabGroup.SelectedTab, settings.RealspaceTab);
        end

        function uncalibratedByDefault(tc)
            tc.verifyFalse(tc.App.roi_numbers.Calibrated.Value);
            [step, unit] = tc.App.real_roi_units();
            tc.verifyEqual([step string(unit)], [1 "fr"]);
        end

        function rectangleNumbersSetTheRoiAndTheMask(tc)
            tc.shape("rectangle");
            tc.App.roi_numbers.Edit.UserData = true;
            tc.App.refresh_real_roi_numbers();
            tc.setField("Cx", 3, "centre");         % 1-based frames, as Frame X/Y
            tc.setField("Cy", 2, "centre");
            tc.setField("W", 4, "size");            % between frame edges: 4 frames wide
            tc.setField("H", 2, "size");
            roi = tc.App.core.annotations.RealROI.Real;
            tc.verifyEqual(roi.Position(3:4), [4 2], "AbsTol", 1e-9);
            tc.verifyEqual(roi.Position(1:2) + roi.Position(3:4)/2, [3 2], "AbsTol", 1e-9);
            % a frame is inside when its centre is: x in [1, 5] and y in [1, 3] give 5 x 3 centres on the
            % edges or inside; the count depends on how createMask treats the edges, so check the area
            mask = logical(tc.App.core.images.RealMask);
            tc.verifyGreaterThanOrEqual(nnz(mask), 8);
            tc.verifyLessThanOrEqual(nnz(mask), 15);
        end

        function ellipseAxesAreFullLengthsAndAngleAsTheScanRotation(tc)
            tc.shape("ellipse");
            tc.setField("W", 4, "size");
            tc.setField("H", 2, "size");
            tc.setField("Angle", 30, "angle");
            roi = tc.App.core.annotations.RealROI.Real;
            tc.verifyEqual(roi.SemiAxes, [2 1], "AbsTol", 1e-9);
            g = tc.App.real_roi_geometry();
            tc.verifyEqual(g.angle, 30, "AbsTol", 1e-6);
            % the vertex farthest from the centre lies along +x turned towards +y by 30 degrees
            d = roi.Vertices - roi.Center;
            [~, k] = max(vecnorm(d, 2, 2));
            tc.verifyEqual(mod(atan2d(d(k, 2), d(k, 1)), 180), 30, "AbsTol", 3);
        end

        function calibratedUnitsScaleByTheScanStep(tc)
            tc.shape("rectangle");
            tc.setField("W", 4, "size");
            tc.App.core.dataset_parameters.scan_step = 0.5;
            tc.App.core.dataset_parameters.scan_units = "nm";
            tc.App.roi_numbers.Calibrated.Value = true;
            tc.App.refresh_real_roi_numbers();
            tc.verifyEqual(tc.App.roi_numbers.W.Value, 2, "AbsTol", 1e-9);
            tc.setField("W", 3, "size");
            roi = tc.App.core.annotations.RealROI.Real;
            tc.verifyEqual(roi.Position(3), 6, "AbsTol", 1e-9);
        end

        function pointPositionFromTheFlap(tc)
            tc.shape("point");
            tc.setField("Cx", 4, "centre");
            tc.setField("Cy", 2, "centre");
            tc.verifyEqual([tc.App.RealROIFrameX.Value tc.App.RealROIFrameY.Value], [4 2]);
            tc.verifyTrue(logical(tc.App.core.images.RealMask(4, 2)));
        end
    end
end
