classdef MplColormapTest < matlab.unittest.TestCase
    % quant4d.mplColormap: matplotlib's colormaps, so both versions of Quant4D show the same colours.
    methods (TestClassSetup)
        function addSource(tc)
            tests = fileparts(fileparts(mfilename("fullpath")));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(fileparts(tests), "src")));
        end
    end

    methods (Test)
        function namesInThePythonOrder(tc)
            tc.verifyEqual(quant4d.mplColormap(), ["gray" "inferno" "hsv" "jet" "viridis" "hot" "cool" ...
                "spring" "summer" "autumn" "winter" "bone" "copper" "pink"])
        end

        function everyMapIs256Colours(tc)
            for name = quant4d.mplColormap()
                cm = quant4d.mplColormap(name);
                tc.verifySize(cm, [256 3], name)
                tc.verifyGreaterThanOrEqual(cm, 0, name)
                tc.verifyLessThanOrEqual(cm, 1, name)
            end
        end

        function knownColours(tc)
            gray = quant4d.mplColormap("gray");
            tc.verifyEqual(gray([1 end], :), [0 0 0; 1 1 1])
            inferno = quant4d.mplColormap("inferno");
            tc.verifyEqual(inferno(1, :), [0 0 4]/255)          % matplotlib's first inferno colour
            jet = quant4d.mplColormap("jet");
            tc.verifyEqual(jet(end, :), [128 0 0]/255)          % matplotlib's jet ends at dark red
        end

        function resampled(tc)
            tc.verifySize(quant4d.mplColormap("viridis", 64), [64 3])
        end

        function unknownName(tc)
            tc.verifyError(@() quant4d.mplColormap("parula"), "Quant4D:colormap")
        end
    end
end
