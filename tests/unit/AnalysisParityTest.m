classdef AnalysisParityTest < matlab.unittest.TestCase
    % Compare the analysis kernels with numerical outputs from Python Quant4D.
    properties
        Fixture
    end

    methods (TestClassSetup)
        function loadFixture(tc)
            tests = fileparts(fileparts(mfilename("fullpath")));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(fileparts(tests), "src")));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(tests, "parity")));
            tc.Fixture = jsondecode(fileread(fullfile(tests, "parity", "analysis.json")));
        end
    end

    methods (Test)
        function lineProfiles(tc)
            for c = reshape(tc.Fixture.profiles, 1, [])
                [x, y] = quant4d.lineProfile(c.image, c.start.', c.finish.', c.width);
                tc.verifyEqual(x, c.distance.', AbsTol=2e-12)
                tc.verifyEqual(isnan(y), isnan(c.values.'))
                tc.verifyEqual(y(isfinite(y)), c.values(isfinite(c.values)).', AbsTol=2e-12)
            end
        end

        function complexTransformsAndDisplay(tc)
            for c = reshape(tc.Fixture.transforms, 1, [])
                crop = quant4d.fftCrop(c.image, c.center.', c.size.', c.rotation);
                actual = quant4d.regionFFT(crop);
                tc.verifyEqual(actual, complex(c.real, c.imaginary), AbsTol=2e-12)
                [rgb, kx, ky, ~, limits] = quant4d.fftDisplay(actual, ...
                    Mode="Phase", Log=c.log, Bin=c.bin, Binning=c.binning, PixelSize=0.25);
                tc.verifyEqual(kx, c.kx.', AbsTol=2e-12)
                tc.verifyEqual(ky, c.ky.', AbsTol=2e-12)
                tc.verifyEqual(rgb, c.rgb, AbsTol=2e-10)
                tc.verifyEqual(limits, c.limits.', AbsTol=2e-10)
            end
        end

        function diskFits(tc)
            for c = reshape(tc.Fixture.disks, 1, [])
                fit = quant4d.fitDisk(c.image, c.near.' + 1, c.expected, Adapt=c.adapt);   % 1-based here
                tc.verifyEqual(fit.found, c.found)
                tc.verifyEqual(fit.center - 1, c.center.', AbsTol=1e-6)
                tc.verifyEqual(fit.radius, c.radius, AbsTol=1e-6)
                tc.verifyEqual(fit.score, c.score, RelTol=1e-6)
                tc.verifyEqual(fit.coverage, c.coverage, AbsTol=1e-6)
            end
        end

        function latticeFits(tc)
            for c = reshape(tc.Fixture.lattices, 1, [])
                fit = quant4d.fitLattice(c.image, c.start(1, :) + 1, c.start(2, :) + 1, c.start(3, :) + 1, c.radius);
                tc.verifyEqual(fit.found, c.found)
                tc.verifyEqual([fit.origin - 1; fit.a; fit.b], [c.origin.'; c.a.'; c.b.'], AbsTol=0.02)     % ties in rounding add up
                tc.verifyEqual([size(fit.disks, 1), fit.looked], [c.n, c.looked])
                tc.verifyEqual(fit.rms, c.rms, AbsTol=0.02)
            end
        end

        function aDiffuseRingIsNoLattice(tc)
            [x, y] = meshgrid(1:96);
            d = hypot(x - 48.3, y - 47.6);
            noise = 6*sin(12.9*x + 78.2*y).*cos(4.1*x.*y);                      % repeatable
            image = 5e4*0.5*(1 - tanh((d - 8)/0.6)) + 150*exp(-(d - 25).^2/32) + 20 + noise;
            p = @(t) [48.3 47.6] + 25*[cosd(t) sind(t)];
            for turn = [10 40 70]
                tc.verifyFalse(quant4d.fitLattice(image, [48.3 47.6], p(turn), p(turn + 60), 8).found)
            end
        end

        function latticeFitRefusesImpossibleStarts(tc)
            image = magic(64);
            tc.verifyFalse(quant4d.fitLattice(image, [30 30], [40 30], [50 30], 3).found, "on one line")
            tc.verifyFalse(quant4d.fitLattice(image, [30 30], [31 30], [30 31], 3).found, "closer than a radius")
            tc.verifyFalse(quant4d.fitLattice(image, [30 30], [NaN 30], [30 40], 3).found)
        end

        function diskFitOutsideThePattern(tc)
            % a point beside the pattern (an aperture dragged off it) is refused, never an error
            image = magic(64);
            for y = -30:0
                tc.verifyFalse(quant4d.fitDisk(image, [30 y], 5).found)
                tc.verifyFalse(quant4d.fitDisk(image, [y 30], 5).found)
                tc.verifyFalse(quant4d.fitDisk(image, [30 65-y], 5).found)
            end
        end

        function weightedFrameReductions(tc)
            data = [-10 -2 90; 8 4 -40];
            weights = [0.5 2 0];
            tc.verifyEqual(quant4d.combineFrames(data, weights), [-3.6; 4.8], AbsTol=1e-12)
            tc.verifyEqual(quant4d.combineFrames(data, weights, "max"), [-4; 8])
            tc.verifyEqual(quant4d.combineFrames(data, weights, "std"), [1; 4]/sqrt(2), AbsTol=1e-12)
            tc.verifyEqual(quant4d.combineFrames(data, [0 0 0]), [0; 0])
            tc.verifyEqual(quant4d.combineFrames(data, [0 0 1], "std"), [0; 0])
        end

        function wholePatternCacheTracksIndexedMutation(tc)
            core = quant4d.Session;
            core.data = [2 4; 6 8];
            tc.verifyEqual(core.diffractionPattern([1 1], "mean", true), [3; 7])
            generation = core.dataRevision;
            core.data(1, 1) = 10;
            tc.verifyGreaterThan(core.dataRevision, generation)
            tc.verifyEqual(core.diffractionPattern([1 1], "mean", true), [7; 7])
        end

        function roiPatternCacheTracksSelectionModeAndData(tc)
            core = quant4d.Session;
            core.data = [2 4 20; 6 8 40];
            mask = [1 1 0];
            tc.verifyEqual(core.diffractionPattern(mask, "mean", false, true), [3; 7])
            tc.verifyEqual(core.diffractionPattern(mask, "mean", false, true), [3; 7])
            tc.verifyEqual(core.diffractionPattern(mask, "sum", false, true), [6; 14])
            tc.verifyEqual(core.diffractionPattern([0 1 1], "sum", false, true), [24; 48])
            core.data(1, 2) = -2;
            tc.verifyEqual(core.diffractionPattern([0 1 1], "sum", false, true), [18; 48])
        end

        function ringMomentsMatchDirectDetector(tc)
            nPixels = [7 5];
            center = [3.25 2.5];
            data = reshape(single(mod(0:7*5*4-1, 19)), prod(nPixels), []);
            data(:,1) = 0;
            [ring, edges] = quant4d.internal.ringIndex(nPixels, center, 0.85, 6);
            rings = 2:4;
            mask = reshape(ismember(ring, rings), nPixels);
            [x, y] = quant4d.centerOfMass(data, mask, center, [4 1]);
            moments = quant4d.ringMoments(data, ring, numel(edges)-1, nPixels, center, WorkBytes=256);
            power = max(sum(moments.intensity(:,rings), 2), eps("single"));
            tc.verifyEqual(sum(moments.x(:,rings), 2)./power, x, AbsTol=single(2e-6))
            tc.verifyEqual(sum(moments.y(:,rings), 2)./power, y, AbsTol=single(2e-6))
            tc.verifyEqual([x(1) y(1)], single([0 0]))
        end

        function nonfiniteMutationLeavesMappedDataUntouched(tc)
            core = quant4d.Session;
            core.data = [NaN 10; Inf -Inf];
            tc.verifyTrue(core.zeroNonfinite());
            tc.verifyEqual(core.data, [0 10; 0 0])
            core.data = [1 NaN];
            core.memfile = true;
            tc.verifyFalse(core.zeroNonfinite())
            tc.verifyEqual(core.data, [1 NaN])
        end

        function empadDetectionHonoursRecordSizeAndName(tc)
            v1 = quant4d.detectEmpad("scan_x4_y6.raw", 24*66560);
            tc.verifyEqual(v1.footer, 1024)
            tc.verifyEqual(v1.scan, [4 6])
            v2 = quant4d.detectEmpad("other.raw", 24*65536);
            tc.verifyEqual(v2.footer, 0)
            tc.verifyEqual(v2.scan, [4 6])
            [v1, note] = quant4d.detectEmpad("other.raw", 128*66560);
            tc.verifyEqual(v1.version, 1)
            tc.verifyTrue(contains(note, "Both"))
            tc.verifyEmpty(quant4d.detectEmpad("scan_x4_y6.raw", 24*66560-1))
        end

        function csvAndMatPreserveComplexValues(tc)
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            spectrum = complex([1 2; 3 4], [5 6; 7 8]);
            result = struct("spectrum", spectrum, "kx", [-0.5 0], "ky", [-1 0], ...
                "metadata", struct("frequency_units", "cycles/px"));
            file = fullfile(folder, "test.mat");
            quant4d.exportAnalysis(file, result)
            stored = load(file);
            tc.verifyEqual(stored.spectrum, spectrum)
            tc.verifyEqual(stored.kx, result.kx)
            tc.verifyEqual(stored.ky, result.ky)
            tc.verifyEqual(stored.metadata.frequency_units, result.metadata.frequency_units)
            file = fullfile(folder, "test.csv");
            quant4d.exportAnalysis(file, result)
            csv = readtable(file);
            tc.verifyEqual(csv.real + 1i*csv.imaginary, reshape(spectrum.', [], 1))
            meta = jsondecode(fileread(fullfile(folder, "test.csv.json")));
            tc.verifyEqual(meta.kx.', result.kx)
            tc.verifyEqual(meta.ky.', result.ky)
            quant4d.exportAnalysis(fullfile(folder, "test.npy"), result)
            tc.verifyEqual(readExportNpy(fullfile(folder, "test.npy")), spectrum)
            tc.verifyEqual(readExportNpy(fullfile(folder, "test_kx.npy")).', result.kx)
            tc.verifyEqual(readExportNpy(fullfile(folder, "test_ky.npy")).', result.ky)
        end
    end
end
