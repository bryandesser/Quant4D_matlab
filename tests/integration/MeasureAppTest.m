classdef MeasureAppTest < q4dtest.AppTestCase
    %MEASUREAPPTEST  Measure and Region Statistics in the image windows' right-click menu, and
    %   the median/min choices of the diffraction window's pattern list
    %   (Python: tests/integration/test_measure_tools.py).

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
        end
    end

    methods (Test)
        function menuHasTheTools(tc)
            % the Python version's order, with the keys shown (feedback 2026-12-23)
            for id = ["Diffraction" "Real"]
                items = flip(tc.App.core.image_axes.(id).ContextMenu.Children);
                tc.verifyEqual(string({items.Tag}), ...
                    ["ResetImageView" "LineProfile" "RegionFFT" "Measure" "RegionStats"], id);
                tc.verifyTrue(logical(items(2).Separator), id);
                tc.verifyTrue(endsWith(string(items(2).Text), "+L)"), id);
                tc.verifyTrue(endsWith(string(items(3).Text), "+F)"), id);
                tc.verifyTrue(endsWith(string(items(4).Text), "+M)"), id);
            end
        end

        function measureALine(tc)
            tc.App.open_image_analysis("Diffraction", "Measure");
            tool = tc.App.core.analysis.Diffraction.Measure;
            tc.verifyEmpty(findall(tool.Figure, "Type", "uilabel", "Text", "Label"), "no label without a text");
            tool.ROI.Position = [5 5; 11 13];                    % 1-based: 6 x 8 px
            tool.refresh(tc.App.analysis_image("Diffraction"), true);     % as a move of the line does
            r = tool.result();
            tc.verifyEqual(r.measure.length_px, 10, "AbsTol", 1e-9);
            tc.verifySubstring(char(tool.tableText(sprintf('\t'))), sprintf('Length (px)\t10'));
            delete(tool)
            tc.verifyFalse(isvalid(tool));
        end

        function realSpaceUnitsAreShownAsSymbols(tc)
            % the scan step's "A" is written Å in the tool windows; the metadata keeps the code
            app = tc.App;
            app.core.dataset_parameters.scan_units = "A";
            app.core.dataset_parameters.scan_step = 0.5;
            app.open_image_analysis("Real", "Line Profile");
            tool = app.core.analysis.Real.LineProfile;
            ax = findobj(tool.Figure, "Type", "axes");
            tc.verifyEqual(string(ax.XLabel.String), "Distance (Å)");
            tc.verifyEqual(string(tool.result().metadata.distance_units), "A");
            app.open_image_analysis("Real", "FFT of Region");
            tool = app.core.analysis.Real.FFTOfRegion;
            ax = findobj(tool.Figure, "Type", "axes");
            tc.verifyEqual(string(ax.XLabel.String), "kx (1/Å)");
            tc.verifyEqual(string(tool.result().metadata.frequency_units), "1/A");
            app.open_image_analysis("Real", "Measure");
            tool = app.core.analysis.Real.Measure;
            tc.verifySubstring(char(tool.tableText(",")), 'Length (Å)');
        end

        function regionStatisticsAndCsv(tc)
            tc.App.open_image_analysis("Diffraction", "Region Statistics");
            tool = tc.App.core.analysis.Diffraction.RegionStatistics;
            r = tool.result();
            image = tc.App.analysis_image("Diffraction");
            p = tool.ROI.Position;
            mask = quant4d.rectMask(size(image), p(1:2) + p(3:4)/2 - 1, p(3:4), -tool.ROI.RotationAngle);
            tc.verifyEqual(r.stats.pixels, nnz(mask));
            tc.verifyEqual(r.stats.mean, mean(double(image(mask))), "AbsTol", 1e-9);
            path = fullfile(tc.TempDir, "stats.csv");
            tool.exportTable(path);
            text = fileread(path);
            tc.verifySubstring(text, 'Mean,');
            tc.verifySubstring(text, 'Pixels,');
        end

        function patternListKeepsEveryMode(tc)
            % min is there; median is not (too slow on a large ROI); a point ROI shows the frame
            % (sum) but keeps every mode in the list, and the choice comes back after it
            modes = ["sum" "mean" "max" "min" "std" "sqrt" "ln" "log10"];
            dd = tc.App.diffraction_dropdown;
            tc.verifyEqual(string(dd.Items), modes);
            dd.Value = 'max';
            tc.App.configure_pattern_modes(true);           % a point ROI: one frame
            tc.verifyEqual(string(dd.Items), modes);
            tc.verifyEqual(string(dd.Value), "sum");
            tc.App.configure_pattern_modes(false);
            tc.verifyEqual(string(dd.Value), "max");
        end
    end
end
