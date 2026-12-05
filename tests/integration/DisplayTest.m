classdef DisplayTest < q4dtest.AppTestCase
    %DISPLAYTEST  Brightness/contrast/gamma, colormaps, histogram, zoom
    %   (Python: tests/integration/test_display.py, tests/unit/test_histbox.py).

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
        end
    end

    methods (Test)
        function displayedDataIsNormalised(tc)
            cdata = tc.App.image_displays.Real.CData;
            tc.verifyGreaterThanOrEqual(min(cdata, [], "all"), 0);
            tc.verifyLessThanOrEqual(max(cdata, [], "all"), 1);
        end

        function constantImageIsNormalised(tc)
            % plot_image's "(high <= 1 || high >= 0)" is always true, so a constant image of 5
            % was displayed unscaled
            tc.App.images.Real = 5*ones(tc.SCAN, "single");
            tc.App.plot_image(tc.event(tc.App.UpdateImages), "Real");
            cdata = tc.App.image_displays.Real.CData;
            tc.verifyLessThanOrEqual(max(cdata, [], "all"), 1);
        end

        function brightnessSliderUpdatesUserData(tc)
            tc.App.DisplayImage.Value = 'Real';
            tc.uiType(tc.App.DisplayBrightnessSpinner, 70);
            tc.verifyEqual(tc.App.image_axes.Real.UserData.brightness, 70);
            tc.verifyEqual(tc.App.DisplayBrightness.Value, 70);
        end

        function histogramBoxDragChangesContrast(tc)
            % drag the histogram range box's right edge inwards: contrast must go up
            tc.uiChoose(tc.App.DisplayImage, 'Real-space');
            before = tc.App.DisplayContrast.Value;
            box = tc.App.annotations.hist.Hi;
            tc.drag(tc.App.HistogramAxes, box.Position, box.Position - [0.3*box.Position(1) 0]);
            tc.verifyGreaterThan(tc.App.DisplayContrast.Value, before);
        end

        function gammaHandleSetsGamma(tc)
            % as the Python version: a handle on the gamma curve, dragged up/down; at 0.7 of
            % the height the curve's middle is 0.5^gamma = 0.7
            tc.uiChoose(tc.App.DisplayImage, 'Real-space');
            g = tc.App.annotations.hist.Gamma;
            y = tc.App.HistogramAxes.YLim;
            tc.verifyEqual(double(g.Position(2)), mean(y), "RelTol", 1e-6, "gamma 1 sits half-way up (ROI positions are single)");
            tc.drag(tc.App.HistogramAxes, g.Position, [g.Position(1), y(1) + 0.7*diff(y)]);
            expected = log(0.7)/log(0.5);
            tc.verifyEqual(tc.App.DisplayGamma.Value, expected, "AbsTol", 0.05);
            tc.verifyEqual(tc.App.image_axes.Real.UserData.gamma, tc.App.DisplayGamma.Value);
        end

        function histogramMarginIsFivePercent(tc)
            tc.uiChoose(tc.App.DisplayImage, 'Real-space');
            im = double(tc.App.images.Real);
            r = max(im, [], "all") - min(im, [], "all");
            tc.verifyEqual(double(tc.App.HistogramAxes.XLim), [min(im, [], "all") max(im, [], "all")] + [-1 1]*0.05*r, ...
                           "RelTol", 1e-6);   % the limits follow the single-precision image
        end

        function doubleClickHistogramResetsDisplay(tc)
            tc.uiChoose(tc.App.DisplayImage, 'Real-space');
            tc.uiType(tc.App.DisplayBrightnessSpinner, 70);
            tc.uiType(tc.App.DisplayContrastSpinner, 30);
            tc.uiType(tc.App.DisplayGammaSpinner, 1.5);
            ax = tc.App.HistogramAxes;
            % in the margin left of the range box, half-way up
            tc.press(ax, [ax.XLim(1) + 0.01*diff(ax.XLim), mean(ax.YLim)], "SelectionType", "open");
            ud = tc.App.image_axes.Real.UserData;
            tc.verifyEqual([ud.brightness ud.contrast ud.gamma], [50 50 1]);
            tc.verifyEqual([tc.App.DisplayBrightness.Value tc.App.DisplayContrast.Value tc.App.DisplayGamma.Value], [50 50 1]);
        end

        function maskButtonResetsOpacity(tc)
            % as the Python version: the mask button beside the opacity slider resets it
            tc.uiChoose(tc.App.DisplayImage, 'Real-space');
            tc.uiType(tc.App.DisplayMaskOpacitySpinner, 40);
            tc.verifyEqual(tc.App.image_axes.Real.UserData.mask_opacity, 40);
            tc.uiPress(tc.App.ShowMaskWindow);
            tc.verifyEqual(tc.App.image_axes.Real.UserData.mask_opacity, 0);
            tc.verifyEqual(tc.App.DisplayMaskOpacitySpinner.Value, 0);
        end

        function zoomKeys(tc)
            % + / = zoom in, - zooms out, Home shows the whole image (main keyboard keys)
            f = tc.App.figures.Real;
            ax = tc.App.image_axes.Real;
            whole = [ax.XLim ax.YLim];
            key = @(k, c) f.KeyPressFcn(f, struct("Key", k, "Character", c, "Modifier", {{}}));
            key('equal', '+');
            tc.verifyLessThan(diff(ax.XLim), whole(2) - whole(1), "+ zooms in");
            zoomed = diff(ax.XLim);
            key('hyphen', '-');
            tc.verifyGreaterThan(diff(ax.XLim), zoomed, "- zooms out");
            key('equal', '=');
            key('home', '');
            tc.verifyEqual([ax.XLim ax.YLim], tc.App.common_parameters.real_axes_limit, "AbsTol", 1e-9);
        end

        function shortcutsWorkInImageWindows(tc)
            % F5, Ctrl+O, Ctrl+S: the same in every window
            f = tc.App.figures.Real;
            f.KeyPressFcn(f, struct("Key", "o", "Character", char(15), "Modifier", {{'control'}}));
            drawnow
            tc.verifyEqual(string(tc.App.figures.Import.Visible), "on");
        end

        function scrollWheelZoomInEveryWindow(tc)
            % scroll_figure had no limits for the Preview/ColorWheel windows ('lim' undefined)
            for id = ["Diffraction" "Real" "Preview"]
                f = tc.App.figures.(id);
                tc.verifyWarningFree(@() f.WindowScrollWheelFcn(f, struct("VerticalScrollCount", -1)), id);
            end
        end

        function axisFlipButtons(tc)
            tc.uiPress(tc.App.ReverseRealX);
            tc.verifyEqual(string(tc.App.image_axes.Real.XDir), "reverse");
            tc.verifyEqual(string(tc.App.image_axes.ColorWheel.XDir), "reverse", "colour wheel follows real space");
        end
    end
end
