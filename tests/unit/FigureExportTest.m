classdef FigureExportTest < matlab.unittest.TestCase
    %FIGUREEXPORTTEST  Label templates and figure-panel descriptions of the annotated export
    %   (Python: tests/integration/test_figure_export.py).

    methods (Test)
        function labelFieldsAreFilledIn(tc)
            f = struct("mode", "Annular", "inner", "10", "outer", "40", "unit", "mrad");
            tc.verifyEqual(quant4d.formatLabel("{mode} {inner}-{outer} {unit}", f), "Annular 10-40 mrad");
        end

        function numbersAreWrittenShort(tc)
            tc.verifyEqual(quant4d.formatLabel("{voltage} kV", struct("voltage", 300)), "300 kV");
        end

        function unknownFieldsStay(tc)
            tc.verifyEqual(quant4d.formatLabel("{mode} {nope}", struct("mode", "CoM")), "CoM {nope}");
            tc.verifyEqual(quant4d.formatLabel("bad {", struct()), "bad {");
        end

        function panelDefaults(tc)
            s = quant4d.panelSpec();
            tc.verifyEqual(s.columns, 3);
            tc.verifyTrue(s.labels && s.titles);
            tc.verifyEqual(s.dpi, 300);
            tc.verifyEmpty(s.ids);
        end

        function panelTakesCellIds(tc)
            s = quant4d.panelSpec(struct("ids", {{'Real', 'Diffraction'}}, "columns", 0, "other", 1));
            tc.verifyEqual(s.ids, ["Real" "Diffraction"]);
            tc.verifyEqual(s.columns, 1, "at least one column");
            tc.verifyFalse(isfield(s, "other"));
        end
    end
end
