classdef AppFileLayoutTest < matlab.unittest.TestCase
    %APPFILELAYOUTTEST  The app classdefs keep App Designer's plain-text layout.
    %   App Designer (and the app runtime that reads Quant4D.m with Quant4D.xml) keeps only the
    %   blocks it knows: properties, the public methods before the callbacks, the callbacks block
    %   and the "App creation" block. A methods block anywhere else, or a local function after the
    %   classdef, is dropped when the app opens in App Designer, and the app then fails at startup
    %   with "Unrecognized function or variable". Helpers go in the methods block before the
    %   callbacks, or in +quant4d/+internal.

    properties (TestParameter)
        app = {"Quant4D", "Quant4DExport", "Quant4DImport", "Quant4DSettings"}
    end

    methods (Test)
        function methodsOnlyBeforeTheCallbacks(tc, app)
            lines = AppFileLayoutTest.read(app);
            heads = find(startsWith(lines, "    methods"));
            callbacks = find(lines == "    methods");
            tc.assertNumElements(callbacks, 1, "one callbacks block");
            creation = heads(end);
            tc.verifyTrue(contains(lines(creation - 1), "App creation"), "the last methods block is App creation");
            between = heads(heads > callbacks & heads < creation);
            tc.verifyEmpty(between, "no methods block between the callbacks and App creation");
        end

        function noLocalFunctions(tc, app)
            lines = AppFileLayoutTest.read(app);
            classEnd = find(lines == "end", 1);
            rest = strip(lines(classEnd + 1:end));
            tc.verifyTrue(all(rest == ""), "nothing after the classdef (no local functions)");
        end
    end

    methods (Static, Access = private)
        function lines = read(app)
            tests = fileparts(fileparts(mfilename("fullpath")));
            text = string(fileread(fullfile(fileparts(tests), "src", app + ".m")));
            lines = splitlines(replace(text, sprintf('\r\n'), newline));
        end
    end
end
