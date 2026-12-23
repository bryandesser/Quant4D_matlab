classdef ImageAnalysisTest < q4dtest.AppTestCase
    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
        end
    end

    methods (Test)
        function profileZoomsAlongTheLineOnly(tc)
            % feedback 2026-12-23: pan and wheel zoom keep the y limits; Ctrl+drag scales
            app = tc.App;
            menu = app.core.image_axes.Diffraction.ContextMenu;
            profile = findobj(menu, "Tag", "LineProfile");
            hgfeval(profile.MenuSelectedFcn, profile, [])
            tool = app.core.analysis.Diffraction.LineProfile;
            ax = findobj(tool.Figure, "Type", "axes");
            dims = arrayfun(@(i) string(i.Dimensions), ax.Interactions);
            tc.verifyEqual(dims, ["x" "x"]);
            tc.verifyNotEmpty(tool.Figure.WindowButtonDownFcn, "Ctrl+drag scales the axes");
        end

        function menusOpenLiveAnalysisAndCloseWithSource(tc)
            app = tc.App;
            fig = app.core.figures.Diffraction;
            menu = app.core.image_axes.Diffraction.ContextMenu;
            profile = findobj(menu, "Tag", "LineProfile");
            hgfeval(profile.MenuSelectedFcn, profile, [])
            tool = app.core.analysis.Diffraction.LineProfile;
            tc.verifyEqual(tool.Mode, "Line Profile")
            tc.verifyEqual(string(tool.ROI.Tag), "LineProfileROI")
            arrow = findobj(app.core.image_axes.Diffraction, Tag="LineProfileArrow");
            tc.verifyEqual([arrow.XData(1), arrow.YData(1)], tool.ROI.Position(2,:))
            tc.verifyLessThan(mean(arrow.XData(2:3)), arrow.XData(1))
            tool.ROI.Position = flipud(tool.ROI.Position);
            app.refresh_image_analysis("Diffraction", true)
            tc.verifyEqual([arrow.XData(1), arrow.YData(1)], tool.ROI.Position(2,:))
            tc.verifyGreaterThan(mean(arrow.XData(2:3)), arrow.XData(1))
            line = findobj(tool.Figure, "Type", "line");
            oldValues = line.YData;
            app.core.images.Diffraction = app.core.images.Diffraction + 10;
            app.refresh_image_analysis("Diffraction", false)
            tc.verifyEqual(line.YData, oldValues+10, AbsTol=2e-4)
            fftMenu = findobj(menu, "Tag", "RegionFFT");
            hgfeval(fftMenu.MenuSelectedFcn, fftMenu, [])
            transform = app.core.analysis.Diffraction.FFTOfRegion;
            tc.verifyTrue(isvalid(tool))
            tc.verifyTrue(transform.ROI.Rotatable)
            hgfeval(fftMenu.MenuSelectedFcn, fftMenu, [])
            tc.verifyEqual(app.core.analysis.Diffraction.FFTOfRegion, transform)
            close(fig)
            tc.verifyTrue(isvalid(tool))
            app.unload_data()
            tc.verifyFalse(isvalid(tool))
            tc.verifyFalse(isgraphics(arrow))
            tc.verifyFalse(isvalid(transform))
        end

        function fftStartsLinearWithTheMeanAndIsCalibrated(tc)
            % feedback 2026-12-22: linear, the mean kept, a diffraction FFT in 1/mrad
            app = tc.App;
            menu = app.core.image_axes.Diffraction.ContextMenu;
            fftMenu = findobj(menu, "Tag", "RegionFFT");
            hgfeval(fftMenu.MenuSelectedFcn, fftMenu, [])
            tool = app.core.analysis.Diffraction.FFTOfRegion;
            boxes = findobj(tool.Figure, "Type", "uicheckbox");
            tc.verifyFalse(findobj(boxes, "Text", "Log").Value)
            tc.verifyFalse(findobj(boxes, "Text", "Subtract mean").Value)
            [px, units] = app.fft_scale("Diffraction");
            tc.verifyEqual(px, app.mradPx.Value, AbsTol=1e-12)
            tc.verifyEqual(string(units), "mrad")
            ax = findobj(tool.Figure, "Type", "axes");
            tc.verifySubstring(string(ax.XLabel.String), "1/mrad")
            tc.verifyEqual(string(findobj(tool.Figure, "Tag", "FFTCalibrate").Visible), "off")
        end

        function lineScanPreservesGapsAndTracksFrame(tc)
            app = tc.App;
            values = [1 2 NaN 4];
            app.RealROIFrameX.Value = 2;
            app.update_line_scan("Real", values)
            fig = app.core.figures.Real;
            line = findobj(fig, "Tag", "LineScanSignal");
            cursor = findobj(fig, "Tag", "LineScanCursor");
            tc.verifyEqual(line.XData, 0:3)
            tc.verifyEqual(line.YData, values)
            tc.verifyEqual(cursor.Value, 1)
            app.update_line_scan("Real", reshape(1:12, 3, 4))
            tc.verifyEqual(string(line.Visible), "off")
        end
    end
end
