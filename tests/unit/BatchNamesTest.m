classdef BatchNamesTest < matlab.unittest.TestCase
    %BATCHNAMESTEST  Output names of a batch run, and whether a file is a session's own
    %   (quant4d.internal.batchNames, quant4d.internal.sameDataset).

    properties
        Folder
    end

    methods (TestClassSetup)
        function addSrc(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (TestMethodSetup)
        function makeFiles(tc)
            fixture = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            tc.Folder = string(fixture.Folder);
            for sub = ["day1" "day2" "out"]
                mkdir(fullfile(tc.Folder, sub));
            end
        end
    end

    methods
        function path = touch(tc, varargin)
            path = fullfile(tc.Folder, varargin{:});
            fid = fopen(path, "w");
            fwrite(fid, 1:10);
            fclose(fid);
        end
    end

    methods (Test)
        function filesOfOneNameGetTheirFolders(tc)
            files = [tc.touch("day1", "scan.raw") tc.touch("day2", "scan.raw") tc.touch("day2", "other.raw")];
            stems = quant4d.internal.batchNames(files, fullfile(tc.Folder, "out"), files);
            tc.verifyEqual(stems, ["day1_scan" "day2_scan" "other"]);
        end

        function theSameFileTwiceGetsANumber(tc)
            file = tc.touch("day1", "scan.raw");
            stems = quant4d.internal.batchNames([file file], fullfile(tc.Folder, "out"), file);
            tc.verifyEqual(stems, ["day1_scan" "day1_scan_2"]);
        end

        function aUniqueNameIsKept(tc)
            files = [tc.touch("day1", "scan.raw") tc.touch("day2", "scan.raw") tc.touch("day2", "day1_scan.raw")];
            stems = quant4d.internal.batchNames(files, fullfile(tc.Folder, "out"), files);
            tc.verifyEqual(stems, ["day1_scan_2" "day2_scan" "day1_scan"]);
        end

        function theSessionIsNotWrittenOver(tc)
            file = tc.touch("day1", "scan.raw");
            session = tc.touch("day1", "scan.q4d.json");
            out = fullfile(tc.Folder, "day1");
            tc.verifyEqual(quant4d.internal.batchNames(file, out, [file session]), "day1_scan");
            tc.verifyEqual(quant4d.internal.batchNames(file, fullfile(tc.Folder, "out"), [file session]), "scan");
        end

        function aSessionsOwnFile(tc)
            same = @quant4d.internal.sameDataset;
            file = tc.touch("day1", "scan.raw");
            other = tc.touch("day2", "scan.raw");
            tc.verifyTrue(same(file, struct("path", file, "size_bytes", 10)));
            tc.verifyFalse(same(file, struct("path", file, "size_bytes", 11)), "changed since");
            tc.verifyFalse(same(other, struct("path", file, "size_bytes", 10)), "another file of that name");
            tc.verifyTrue(same(other, struct("path", "D:\gone\scan.raw", "size_bytes", 10)), "moved");
            tc.verifyFalse(same(other, struct("path", "D:\gone\scan2.raw", "size_bytes", 10)));
            tc.verifyFalse(same(file, struct()));
            mtime = quant4d.internal.recentFiles("fileInfo", other).mtime;
            moved = struct("path", "D:\gone\scan.raw", "size_bytes", 10, "mtime", mtime);
            tc.verifyTrue(same(other, moved));
            moved.mtime = mtime - 3600;
            tc.verifyFalse(same(other, moved), "another acquisition of that name and size");
        end
    end
end
