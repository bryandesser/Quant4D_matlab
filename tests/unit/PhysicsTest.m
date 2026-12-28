classdef PhysicsTest < matlab.unittest.TestCase
    %PHYSICSTEST  Pure maths, no GUI (Python equivalent: tests/unit/test_compute.py).
    %   Covers numerical functions in src/+quant4d.

    methods (TestClassSetup)
        function addSrc(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    properties (TestParameter)
        gridSize = struct("evenNonSquare", [64 48], "oddNonSquare", [63 47], "square", [32 32])
        nseg = struct("four", 4, "six", 6, "sixteen", 16)
    end

    methods (Test)
        function iCoMRecoversPotential(tc, gridSize)
            % CoM of a thin object is proportional to grad(phi); iCoM must give phi back,
            % with the same scale along x and y (the app's version did not for non-square scans).
            [phi, gx, gy] = PhysicsTest.periodicPotential(gridSize);
            icom = quant4d.integrateCoM(gx, gy, Boundary="periodic");
            tc.verifyEqual(icom, phi - mean(phi, "all"), "AbsTol", 1e-10);
        end

        function dCoMIsTheLaplacianOfICoM(tc, gridSize)
            % feedback 2026-12-22: dCoM by the Fourier derivative that the periodic integration inverts
            [~, gx, gy] = PhysicsTest.periodicPotential(gridSize);
            [icom, dcom] = quant4d.integrateCoM(gx, gy, Boundary="periodic");
            [nx, ny] = size(gx);
            kx = ifftshift((0:nx - 1) - floor(nx/2)).' / nx;
            ky = ifftshift((0:ny - 1) - floor(ny/2)) / ny;
            [KX, KY] = ndgrid(kx, ky);
            laplacian = real(ifft2(-(2*pi)^2*(KX.^2 + KY.^2).*fft2(icom)));
            tc.verifyEqual(dcom, laplacian, "AbsTol", 1e-9);
        end

        function bandPassRemovesOutOfBand(tc)
            [~, gx, gy] = PhysicsTest.periodicPotential([64 48]);   % modes at |k| ~ 0.06
            icom = quant4d.integrateCoM(gx, gy, [0.2 Inf], Boundary="periodic");
            tc.verifyLessThan(max(abs(icom), [], "all"), 1e-10);
        end

        function periodsToBandConverts(tc)
            tc.verifyEqual(quant4d.periodsToBand([2 200]), [0.005 0.5], "AbsTol", 1e-15);
            tc.verifyEqual(quant4d.periodsToBand([200 2]), [0.005 0.5], "AbsTol", 1e-15, "order");
            tc.verifyEqual(quant4d.periodsToBand([4 Inf]), [0 0.25]);
        end

        function featureSizeBandKeepsOnlyThoseFeatures(tc)
            % 16-px features along x and 6-px features along y on a non-square scan:
            % keeping 8..32 px must return the 16-px part and drop the 6-px part
            n = [64 48];
            [x, y] = ndgrid(0:n(1) - 1, 0:n(2) - 1);
            a = 2*pi/16;  b = 2*pi/6;
            keep = sin(a*x);       drop = cos(b*y);
            gx = a*cos(a*x);       gy = -b*sin(b*y);
            icom = quant4d.integrateCoM(gx, gy, quant4d.periodsToBand([8 32]), Boundary="periodic");
            tc.verifyEqual(icom, keep, "AbsTol", 1e-10);
            tc.verifyLessThan(abs(sum(icom(:).*drop(:))), 1e-8);
        end

        function defaultFeatureRangeIsNoFilter(tc, gridSize)
            % smallest feature 1 px, largest without limit (as the app's default); a limit of
            % the scan size does filter: the mirrored scan holds features twice as long
            [~, gx, gy] = PhysicsTest.periodicPotential(gridSize);
            filtered = quant4d.integrateCoM(gx, gy, quant4d.periodsToBand([1 Inf]));
            tc.verifyEqual(filtered, quant4d.integrateCoM(gx, gy), "AbsTol", 1e-12);
        end

        function iCoMOfAScanWhoseEdgesDoNotMatch(tc)
            % the scan and its mirror images are integrated: taken as periodic, a scan whose
            % opposite edges differ came out bent (60 % off here)
            [x, y] = ndgrid(0:59, 0:47);
            phi = zeros(60, 48);
            for cx = 3:9:60
                for cy = 5:8:48
                    phi = phi + exp(-((x - cx).^2 + (y - cy).^2)/8);
                end
            end
            phi = phi + 4*exp(-((x - 5).^2 + (y - 40).^2)/600);
            [gy, gx] = gradient(phi);
            expected = phi - mean(phi, "all");
            relative = @(icom) norm(icom - expected, "fro")/norm(expected, "fro");
            tc.verifyLessThan(relative(quant4d.integrateCoM(gx, gy)), 0.05);
            tc.verifyGreaterThan(relative(quant4d.integrateCoM(gx, gy, Boundary="periodic")), 0.1);
        end

        function planeBackgroundRemovesDescan(tc)
            % descan (a plane in CoM X and Y) must not reach iCoM; dCoM is of the field as measured
            [~, gx, gy] = PhysicsTest.periodicPotential([40 32]);
            [x, y] = ndgrid(0:39, 0:31);
            dx = 0.3 + 0.02*x - 0.01*y;
            dy = -0.2 + 0.015*x + 0.03*y;
            clean = quant4d.integrateCoM(gx, gy, Background="plane");
            [icom, dcom] = quant4d.integrateCoM(gx + dx, gy + dy, Background="plane");
            tc.verifyEqual(icom, clean, "AbsTol", 1e-9);
            [raw, rawDivergence] = quant4d.integrateCoM(gx + dx, gy + dy);
            tc.verifyGreaterThan(max(abs(raw - clean), [], "all"), 1);
            tc.verifyEqual(dcom, rawDivergence, "AbsTol", 1e-12);
        end

        function backgroundOfFewOrMissingPositions(tc)
            [x, y] = ndgrid(1:6, 1:4);
            f = 1 + 2*x - 3*y;
            f(2, 3) = NaN;
            out = quant4d.removeBackground(f, "plane");
            tc.verifyEqual(isnan(out), isnan(f));
            tc.verifyLessThan(max(abs(out), [], "all"), 1e-12);
            tc.verifyEqual(quant4d.removeBackground(f, "none"), f);
            tc.verifyEqual(mean(quant4d.removeBackground(f, "mean"), "all", "omitnan"), 0, "AbsTol", 1e-12);
            % a line scan: no slope across it; two positions: the mean only
            tc.verifyLessThan(max(abs(quant4d.removeBackground((1:9)*0.5 + 2, "plane"))), 1e-12);
            tc.verifyEqual(quant4d.removeBackground([1; 3], "plane"), [-1; 1], "AbsTol", 1e-12);
        end

        function sectorCentroidMatchesNumericIntegral(tc, nseg)
            r1 = 10; r2 = 30;
            v = quant4d.segmentCentroids(nseg, 1, r1, r2, 0);
            % brute-force centroid of segment 1 (centred on angle 0) on a fine polar grid
            r = linspace(r1, r2, 2001);
            t = linspace(-pi/nseg, pi/nseg, 2001);
            [R, T] = ndgrid(r, t);
            expected = trapz(t, trapz(r, R.^2.*cos(T), 1)) / trapz(t, trapz(r, R, 1));
            tc.verifyEqual(norm(v(1, :)), expected, "RelTol", 1e-4);
        end

        function segmentCentroidsFollowRotationOnce(tc)
            v0 = quant4d.segmentCentroids(4, 2, 5, 20, 0);
            v30 = quant4d.segmentCentroids(4, 2, 5, 20, 30);
            R = [cosd(30) sind(30); -sind(30) cosd(30)];   % Quant4D's rotation_matrix (row vectors)
            tc.verifyEqual(v30, v0*R, "AbsTol", 1e-12);
        end

        function segmentRowOrderMatchesMasks(tc)
            v = quant4d.segmentCentroids(4, 3, 0, 30, 0);
            tc.verifySize(v, [12 2]);
            rungRadius = vecnorm(v(1:4:end, :), 2, 2);      % segment 1 of each rung
            tc.verifyTrue(issorted(rungRadius), "rows must be rung-major, inner rung first");
        end
    end

    methods (Static)
        function [phi, gx, gy] = periodicPotential(n)
            [x, y] = ndgrid(0:n(1) - 1, 0:n(2) - 1);
            a = 2*pi*3/n(1);  b = 2*pi*2/n(2);
            phi = sin(a*x).*cos(b*y) + 0.5*cos(a*x);
            gx = a*cos(a*x).*cos(b*y) - 0.5*a*sin(a*x);
            gy = -b*sin(a*x).*sin(b*y);
        end
    end
end
