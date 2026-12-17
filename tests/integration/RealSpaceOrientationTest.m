classdef RealSpaceOrientationTest < q4dtest.AppTestCase
    %REALSPACEORIENTATIONTEST  Real-space images follow the microscope: probe position (1, 1) at the top left,
    %   the fast scan direction (x) left to right, the slow one (y) top to bottom, as the Python version
    %   (tests/integration/test_realspace_orientation.py). The startup used to apply the axis directions to
    %   the diffraction axes twice and never to the real-space ones, which kept YDir "normal" (row 1 at the
    %   bottom): the real-space images were upside down compared with Python.

    methods (TestMethodSetup)
        function load(tc)
            data = zeros([tc.DET tc.SCAN], "single");            % (kx, ky, rx, ry)
            [x, y] = ndgrid(1:tc.SCAN(1), 1:tc.SCAN(2));
            level = 1 + (x - 1) + 10*(y - 1);                    % probe position (x, y) -> 1 + x + 10 y (0-based)
            for ix = 1:tc.SCAN(1)
                for iy = 1:tc.SCAN(2)
                    data(:, :, ix, iy) = level(ix, iy);
                end
            end
            tc.Data = data;
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "orientation.bin"), data);
            tc.importFile(p);
        end
    end

    methods (Test)
        function realAxesAreTopDown(tc)
            for id = ["Real" "RealMask" "iCoM" "dCoM" "CoMX" "CoMY" "CoMMag" "CoMPh" "CoMPhMag"]
                if isfield(tc.App.core.image_axes, id)
                    tc.verifyEqual(string(tc.App.core.image_axes.(id).YDir), "reverse", id + ": row 1 at the top")
                    tc.verifyEqual(string(tc.App.core.image_axes.(id).XDir), "normal", id + ": column 1 at the left")
                end
            end
        end

        function imageRowsAreTheSlowScan(tc)
            % images.Real is (rx, ry); the display shows its transpose, rows = ry
            real = double(tc.App.core.images.Real);
            tc.verifySize(real, tc.SCAN);
            [x, y] = ndgrid(1:tc.SCAN(1), 1:tc.SCAN(2));
            ratio = real ./ (1 + (x - 1) + 10*(y - 1));
            tc.verifyEqual(ratio, ratio(1, 1)*ones(size(ratio)), "RelTol", 1e-5)
            cdata = tc.App.core.image_displays.Real.CData;
            tc.verifyLessThan(mean(cdata(1, :, 1)), mean(cdata(end, :, 1)), "slow scan: first row (dark) at the top")
        end
    end
end
