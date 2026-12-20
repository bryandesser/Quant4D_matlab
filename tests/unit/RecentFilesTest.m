classdef RecentFilesTest < matlab.unittest.TestCase
    %RECENTFILESTEST  quant4d.internal.recentFiles: the File > Open Recent list
    %   (Python: tests/integration/test_recent_files.py). The user's own list is put back after
    %   each test.

    properties
        Folder (1,1) string
    end

    methods (TestClassSetup)
        function addSrc(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (TestMethodSetup)
        function keepUsersList(tc)
            had = ispref("Quant4D", "RecentFiles");
            if had
                saved = getpref("Quant4D", "RecentFiles");
                tc.addTeardown(@() setpref("Quant4D", "RecentFiles", saved));
            else
                tc.addTeardown(@() rmpref_if("Quant4D", "RecentFiles"));
            end
            quant4d.internal.recentFiles("clear");
            tc.Folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
        end
    end

    methods (Test)
        function newestFirstWithoutDuplicates(tc)
            a = tc.entry("a.bin"); b = tc.entry("b.bin");
            quant4d.internal.recentFiles("note", a);
            quant4d.internal.recentFiles("note", b);
            quant4d.internal.recentFiles("note", a);
            list = quant4d.internal.recentFiles("list");
            tc.verifyEqual([list.path], [a.path b.path]);
        end

        function keepsTen(tc)
            for k = 1:12
                quant4d.internal.recentFiles("note", tc.entry(sprintf("f%d.bin", k)));
            end
            list = quant4d.internal.recentFiles("list");
            tc.verifyNumElements(list, 10);
            tc.verifyTrue(endsWith(list(1).path, "f12.bin"));
        end

        function rememberedOnlyWhileTheFileIsUnchanged(tc)
            e = tc.entry("data.bin");
            e.import.data_type = "u2";
            quant4d.internal.recentFiles("note", e);
            got = quant4d.internal.recentFiles("remembered", e.path);
            tc.verifyEqual(string(got.import.data_type), "u2");
            fid = fopen(e.path, "a"); fwrite(fid, uint8(1)); fclose(fid);     % the file changed
            tc.verifyEmpty(quant4d.internal.recentFiles("remembered", e.path));
        end

        function clearEmptiesTheList(tc)
            quant4d.internal.recentFiles("note", tc.entry("a.bin"));
            quant4d.internal.recentFiles("clear");
            tc.verifyEmpty(quant4d.internal.recentFiles("list"));
        end

        function readsPythonsEntryNames(tc)
            % The same entry layout as Python's QSettings "recent/files" list
            e = tc.entry("p.bin");
            text = jsonencode({struct("path", e.path, "size_bytes", e.size_bytes, "mtime", e.mtime, ...
                "import", struct("axis_order", "kr", "detector", [24 16], "detector_part", []))});
            setpref("Quant4D", "RecentFiles", text);
            got = quant4d.internal.recentFiles("remembered", e.path);
            tc.verifyEqual(double(got.import.detector(:)'), [24 16]);
        end
    end

    methods
        function e = entry(tc, name)
            path = fullfile(tc.Folder, name);
            fid = fopen(path, "w"); fwrite(fid, zeros(1, 16, "uint8")); fclose(fid);
            info = quant4d.internal.recentFiles("fileInfo", path);
            e = struct("path", string(path), "size_bytes", info.size_bytes, "mtime", info.mtime, ...
                       "import", struct("axis_order", "kr", "data_type", "f4"));
        end
    end
end

function rmpref_if(group, name)
if ispref(group, name)
    rmpref(group, name);
end
end
