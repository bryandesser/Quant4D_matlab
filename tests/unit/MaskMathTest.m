classdef MaskMathTest < matlab.unittest.TestCase
    %MASKMATHTEST  The "Math" custom detector's formula parser, which replaced eval
    %   (Python: tests/unit/test_mask_math.py).

    properties
        M   % masks A, B (X x Y, as the app stores them)
    end

    methods (TestClassSetup)
        function setup(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (TestMethodSetup)
        function masks(tc)
            [x, y] = ndgrid(1:6, 1:4);
            tc.M = struct("A", double(hypot(x - 3, y - 2) < 2), "B", double(x > 3), "AB", x + 10*y);
        end
    end

    methods (Test)
        function formulasThatUseTheAxes(tc)
            % named when a square detector's axes are swapped (Python: _axisFormulas)
            A = false(8); A(2:4, 5:8) = true;
            masks = struct("A", A, "B", ~A);
            ids = ["C" "D" "E" "F" "G"];
            formulas = ["A - B" "A(1:3,:)" "fliplr(A)" "2" "A +"];
            tc.verifyEqual(quant4d.internal.axisFormulas(ids, formulas, masks), ["D" "E"]);
        end

        function sameAsMatlab(tc)
            A = tc.M.A; B = tc.M.B; AB = tc.M.AB; %#ok<NASGU> used in the formulas
            formulas = ["A & ~B", "A | B", "xor(A, B)", "A + 2*B", "A.*B - B./2", "AB.^2", ...
                        "-AB.^2", "-2^2", "2^-1", "2.*A", "2./(AB)", "A'", "AB.'", "(AB > 20) & ~A", ...
                        "A(1:3, :)", "AB(end, 2:end)", "AB(end)", "AB(:)", "[A, B]", "[A B; B A]", ...
                        "[A -B]", "[A - B]", "max(AB)", "max(A, B)", "sum(AB(:))", "rot90(AB)", ...
                        "circshift(A, 1)", "fliplr(AB)", "mod(AB, 7)", "abs(-AB)", "1:2:5", ...
                        "zeros(2, 3)", "ones(2)", "size(AB)", "numel(A)", "pi*A", "A == 1", "AB ~= 21", ...
                        "~A", "not(A)", "logical(AB)", "(1:3)", "sum(1:4)", "AB(2:3, [1 4])", "AB(AB > 30)'"];
            for f = formulas
                expected = eval(f);
                actual = quant4d.evalMaskFormula(f, tc.M);
                tc.verifyEqual(double(actual), double(expected), "AbsTol", 1e-12, f);
            end
        end

        function formulaLinesAreJoined(tc)
            % the Math box holds a cell array of lines
            v = quant4d.evalMaskFormula({'A &', '~B'}, tc.M);
            tc.verifyEqual(logical(v), logical(tc.M.A) & ~logical(tc.M.B));
        end

        function nothingElseRuns(tc)
            % eval ran whatever was typed: anything that is not a mask, a number, an operator
            % or one of the listed functions is refused
            for f = ["system('dir')", "delete('x')", "evalin('base', '1')", "app.data", ...
                     "A; B", "C + A", "fprintf(1)", "A(", "A)", "[A", "'text'", "A $ B", "", ...
                     "A(0, 1)", "A(7, 1)", "A(1.5, 1)", "end", "A / B", "[A; ones(1, 5)]"]
                tc.verifyError(@() quant4d.evalMaskFormula(f, tc.M), "Quant4D:maskMath", f);
            end
        end

        function previewButtons(tc)
            % the Preview location buttons ([X/2,Y] etc.) use it too
            v = quant4d.evalMaskFormula('[X/2,Y]', struct("X", 7, "Y", 4));
            tc.verifyEqual(v, [3.5 4]);
        end
    end
end
