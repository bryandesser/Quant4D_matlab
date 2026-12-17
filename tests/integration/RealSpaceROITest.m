classdef RealSpaceROITest < q4dtest.AppTestCase
    %REALSPACEROITEST  Real-space ROI -> diffraction pattern
    %   (Python: tests/integration/test_realspace_roi.py).

    properties (TestParameter)
        shape = {"Full Image", "Point", "Ellipse", "Rectangle"}
        reducer = {"sum", "mean", "max", "std"}
        equalShape = struct("Ellipse", {{"Ellipse", "Fix Circle"}}, "Rectangle", {{"Rectangle", "Fix Square"}})
    end

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
        end
    end

    methods (Test)
        function diffractionMatchesRoi(tc, shape)
            tc.uiChoose(tc.App.RealROIShape, char(shape));
            tc.verifyDiffraction("mean");
        end

        function invertedRoi(tc, shape)
            % "Point" + Invert hit the single-frame fast path and failed to reshape N-1 frames
            tc.assumeNotEqual(shape, "Full Image", "Invert is disabled for the full image");
            tc.uiChoose(tc.App.RealROIShape, char(shape));
            tc.uiPress(tc.App.RealROIInvert);
            tc.verifyDiffraction("mean");
        end

        function reducersUseOnlyRoiFrames(tc, reducer)
            % max/std multiplied the data by the mask, so excluded frames counted as zeros
            tc.uiChoose(tc.App.RealROIShape, 'Rectangle');
            tc.uiChoose(tc.App.diffraction_dropdown, char(reducer));
            tc.verifyDiffraction(reducer);
        end

        function fixCircleOrSquare(tc, equalShape)
            % as the Python version: right-click "Fix Circle" / "Fix Square" makes the sides
            % equal (the longer one) on every real-space window and keeps them so
            tc.uiChoose(tc.App.RealROIShape, equalShape{1});
            roi = tc.App.core.annotations.RealROI.Real;
            menu = findobj(roi.ContextMenu, "Tag", "EqualSides");
            tc.assertNumElements(menu, 1);
            tc.verifyEqual(string(menu.Text), string(equalShape{2}));
            hgfeval(menu.MenuSelectedFcn, menu, struct("Source", menu, "EventName", "MenuSelected"));
            drawnow
            for r = struct2cell(tc.App.core.annotations.RealROI)'
                if isa(r{1}, "images.roi.Ellipse")
                    sides = r{1}.SemiAxes;
                else
                    sides = r{1}.Position(3:4);
                end
                tc.verifyEqual(sides(1), sides(2), "AbsTol", 1e-9);
                tc.verifyTrue(r{1}.FixedAspectRatio);
            end
            tc.verifyEqual(string(menu.Checked), "on");
            tc.verifyDiffraction("mean");

            hgfeval(menu.MenuSelectedFcn, menu, struct("Source", menu, "EventName", "MenuSelected"));
            tc.verifyFalse(roi.FixedAspectRatio, "unchecked: free again");
        end

        function draggingReusesImagesAndReducedModeUpdatesOnRelease(tc)
            app = tc.App;
            tc.uiChoose(app.RealROIShape, 'Rectangle');
            roi = app.core.annotations.RealROI.Real;
            app.core.figures.Diffraction.Visible = "on";
            app.core.figures.Real.Visible = "on";
            diffraction = app.core.image_displays.Diffraction;
            realImage = app.core.image_displays.Real;
            diffractionMask = app.core.image_displays.DiffractionMask;
            realAxes = app.core.image_axes.Real;
            display = realAxes.UserData;
            display.mask_opacity = 35;
            realAxes.UserData = display;

            roi.Position = [1.5 1.5 2 2];
            notify(roi, "MovingROI")
            drawnow
            tc.verifyDiffraction("mean");
            tc.verifyEqual(app.core.image_displays.Diffraction, diffraction);
            tc.verifyEqual(app.core.image_displays.Real, realImage);
            tc.verifyEqual(app.core.image_displays.DiffractionMask, diffractionMask);
            selected = logical(app.core.masks.real');
            tc.verifyEqual(realImage.AlphaData, 1 - 0.35*double(~selected));
            movingPattern = app.core.images.Diffraction;

            notify(roi, "ROIMoved")
            tc.verifyEqual(app.core.images.Diffraction, movingPattern);
            tc.uiPress(app.CalculationReducedMenu);
            diffraction = app.core.image_displays.Diffraction;
            roi.Position = [3.5 1.5 2 2];
            notify(roi, "MovingROI")
            tc.verifyEqual(app.core.images.Diffraction, movingPattern);
            notify(roi, "ROIMoved")
            tc.verifyNotEqual(app.core.images.Diffraction, movingPattern);
            tc.verifyDiffraction("mean");
            tc.verifyEqual(app.core.image_displays.Diffraction, diffraction);
        end

        function pointPositionFromTheEditFlapMovesTheRoi(tc)
            % (the Frame X / Y spinners are hidden since 2026-12-17: the Edit flap has the position)
            tc.uiChoose(tc.App.RealROIShape, 'Point');
            tc.uiPress(tc.App.roi_numbers.Edit);
            tc.uiType(tc.App.roi_numbers.Cx, 2);
            tc.uiType(tc.App.roi_numbers.Cy, 3);
            tc.verifyEqual([tc.App.RealROIFrameX.Value tc.App.RealROIFrameY.Value], [2 3]);
            tc.verifyEqual(tc.App.core.annotations.RealROI.Real.Position, [2 3]);
            tc.verifyDiffraction("mean");
        end
    end

    methods
        function verifyDiffraction(tc, reducer)
            m = logical(tc.App.core.masks.real(:));
            d = double(gather(tc.App.core.data(:, m)));
            switch reducer
                case "sum",  e = sum(d, 2);
                case "mean", e = mean(d, 2);
                case "max",  e = max(d, [], 2);
                case "std",  e = std(d, 0, 2);
            end
            tc.verifyEqual(double(tc.App.core.images.Diffraction), reshape(e, tc.DET), "RelTol", 1e-4);
        end
    end
end
