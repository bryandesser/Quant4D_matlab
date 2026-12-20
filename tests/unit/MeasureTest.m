classdef MeasureTest < matlab.unittest.TestCase
    %MEASURETEST  quant4d.measureLine, rectMask, regionStats and the median/min patterns
    %   (Python: tests/integration/test_measure_tools.py, same numbers).

    methods (TestClassSetup)
        function addSrc(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (Test)
        function measureLineNumbers(tc)
            r = quant4d.measureLine([1 1], [4 5]);
            tc.verifyEqual(r.length_px, 5, "AbsTol", 1e-12);
            tc.verifyEqual(r.angle_deg, atan2d(4, 3), "AbsTol", 1e-12);
            tc.verifyFalse(isfield(r, "length"));
            r = quant4d.measureLine([0 0], [10 0], 0.5, "mrad", 300);
            tc.verifyEqual(r.length, 5, "AbsTol", 1e-12);
            tc.verifyEqual(r.d_A, 0.019687/5e-3, "RelTol", 1e-3);
        end

        function rectMaskAndStats(tc)
            img = reshape(0:19, 5, 4).';                       % rows y, columns x: img(y+1, x+1) = 5y + x
            m = quant4d.rectMask([4 5], [2 1.5], [3 2]);
            tc.verifyEqual(nnz(m), 6);
            tc.verifyTrue(m(2, 2) && m(3, 4) && ~m(1, 2) && ~m(2, 1));
            s = quant4d.regionStats(img, m);
            vals = img(2:3, 2:4);
            tc.verifyEqual(s.pixels, 6);
            tc.verifyEqual(s.mean, mean(vals, "all"), "AbsTol", 1e-12);
            tc.verifyEqual(s.median, median(vals, "all"), "AbsTol", 1e-12);
            tc.verifyEqual(s.std, std(vals(:)), "AbsTol", 1e-12);
            tc.verifyEqual([s.min s.max s.sum], [min(vals(:)) max(vals(:)) sum(vals(:))]);
            turned = quant4d.rectMask([4 5], [2 1.5], [3 2], 90);
            tc.verifyEqual(nnz(turned), 6);
            tc.verifyTrue(turned(1, 3) && ~turned(2, 2));
            tc.verifyEqual(quant4d.regionStats(img, false(4, 5)).pixels, 0);
        end

        function medianAndMinPatterns(tc)
            rng(1)
            data = single(rand(7, 12));                     % detector pixels x frames
            w = zeros(1, 12);
            w([2 5 6 10]) = 1;
            tc.verifyEqual(quant4d.combineFrames(data, w, "median"), median(data(:, [2 5 6 10]), 2), "AbsTol", 1e-6);
            tc.verifyEqual(quant4d.combineFrames(data, w, "min"), min(data(:, [2 5 6 10]), [], 2), "AbsTol", 1e-6);
        end
    end
end
