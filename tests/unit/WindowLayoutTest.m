classdef WindowLayoutTest < matlab.unittest.TestCase
    %WINDOWLAYOUTTEST  First layout of the image windows, and the disk a double-click picks
    %   (Python: tests/unit/test_window_layout.py, tests/integration/test_alignment.py).

    methods (TestClassSetup)
        function setup(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (Test)
        function workAreaOfTheMainWindowsMonitor(tc)
            % feedback 2026-12-22: the Default layout uses the monitor the main window is on
            monitors = [1 1 1920 1080; 1921 1 2560 1440];
            primaryArea = [1 41 1920 1040];                                     % taskbar at the bottom
            tc.verifyEqual(quant4d.internal.currentWorkArea([100 500 600 400], monitors, primaryArea), primaryArea);
            tc.verifyEqual(quant4d.internal.currentWorkArea([2500 600 600 400], monitors, primaryArea), ...
                [1921 41 2560 1400]);
            tc.verifyEqual(quant4d.internal.currentWorkArea([-5000 0 10 10], monitors, primaryArea), primaryArea);
        end

        function primaryIsTheMonitorAtTheOrigin(tc)
            % feedback 2026-12-23: a laptop left of the primary is listed first (at x = -1919)
            monitors = [-1919 0 1920 1200; 1 1 2560 1440; 2561 4 2560 1440];
            primaryArea = [1 49 2560 1392];                                     % 48 px taskbar
            areas = quant4d.internal.monitorWorkAreas(monitors, primaryArea);
            tc.verifyEqual(areas(2, :), primaryArea);
            tc.verifyEqual(areas(1, :), [-1919 48 1920 1152]);
            tc.verifyEqual(areas(3, :), [2561 52 2560 1392]);
            % a window on the laptop fits the laptop's (lower) top, not the primary's
            area = quant4d.internal.currentWorkArea([-1500 600 600 400], monitors, primaryArea);
            tc.verifyEqual(area, areas(1, :));
            fitted = quant4d.fitWindowToWorkArea([-1500 1000 600 400], area, 31, 39, 16, 60);
            tc.verifyLessThanOrEqual(fitted(2) + fitted(4) + 60, sum(area([2 4])));
            % centre off every monitor: the one it overlaps most
            tc.verifyEqual(quant4d.internal.currentWorkArea([-200 1300 600 400], monitors, primaryArea), ...
                primaryArea);
            % work areas given (screenInfo's, from Windows): used as they are
            given = areas + [0 10 0 -10];
            tc.verifyEqual(quant4d.internal.currentWorkArea([3000 600 600 400], monitors, primaryArea, given), ...
                given(3, :));
        end

        function columnsBesideSettings(tc)
            % 1920 x 1040 screen, Settings at the left: diffraction column right of it,
            % real-space column next, both at the top, primaries at the corner
            p = quant4d.imageWindowLayout([1 41 1920 1040], [400 500 300 540], 400, 30, 16);
            tc.verifyEqual(p.Diffraction, [400+300+8+8, 1081-30-400, 400, 400]);
            tc.verifyEqual(p.Real(1), p.Diffraction(1) + 416);
            tc.verifyEqual(p.Real(2), p.Diffraction(2));
            tc.verifyEqual(p.Preview, p.Diffraction);
        end

        function othersStaggeredByATitleBar(tc)
            p = quant4d.imageWindowLayout([1 41 1920 1040], [400 500 300 540], 400, 30, 16);
            step = 30 + 8;
            tc.verifyEqual(p.DiffractionMask - p.Diffraction, [step -step 0 0]);
            order = ["Real" "RealMask" "CoMPhMag" "iCoM" "dCoM" "CoMX" "CoMY" "CoMMag" "CoMPh"];
            for k = 2:numel(order)
                tc.verifyEqual(p.(order(k)) - p.(order(k-1)), [step -step 0 0], order(k));
            end
        end

        function staysOnANarrowScreen(tc)
            % Settings at the right edge: start from the left; the real-space column overlaps
            % rather than leave the screen, staggering back to the left
            avail = [1 1 1000 700];
            p = quant4d.imageWindowLayout(avail, [800 100 190 540], 400, 30, 16);
            tc.verifyEqual(p.Diffraction(1), 1 + 8);
            for id = string(fieldnames(p))'
                tc.verifyGreaterThanOrEqual(p.(id)(1) - 8, avail(1), id);
                tc.verifyLessThanOrEqual(p.(id)(1) + 400 + 8, avail(1) + avail(3), id);
                tc.verifyGreaterThanOrEqual(p.(id)(2), avail(2), id);
            end
        end

        function fitsInitialWindowAndFrameInsideOffsetWorkArea(tc)
            p = quant4d.fitWindowToWorkArea([1000 760 652 900], [201 31 1024 768], 31, 39, 16);
            tc.verifyEqual(p, [565 39 652 709]);
            tc.verifyEqual(quant4d.fitWindowToWorkArea(p, [201 31 1024 768], 31, 39, 16), p);
        end

        function doubleClickPicksTheDiskUnderIt(tc)
            centers = [10 10; 30 30];
            radii = [5; 4];
            tc.verifyEqual(quant4d.pickDisk(centers, radii, [13 12]), 1);
            tc.verifyEqual(quant4d.pickDisk(centers, radii, [31 35]), 2, "within 1.5 radii");
            tc.verifyEqual(quant4d.pickDisk(centers, radii, [50 50]), 0, "nothing there");
            tc.verifyEqual(quant4d.pickDisk(zeros(0, 2), zeros(0, 1), [5 5]), 0);
            tc.verifyEqual(quant4d.pickDisk([5 5], 1, [7 7]), 1, "at least 3 px");
        end
    end
end
