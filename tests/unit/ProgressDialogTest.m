classdef ProgressDialogTest < matlab.unittest.TestCase
    %PROGRESSDIALOGTEST  quant4d.ProgressDialog, the uiprogressdlg wrapper that
    %   replaced waitbar() (whose Java figure ran out of memory on GPU-less Windows).

    properties
        Fig
    end

    methods (TestClassSetup)
        function setup(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (TestMethodSetup)
        function makeFigure(tc)
            % uiprogressdlg only opens on a visible figure
            tc.Fig = uifigure("Visible", "on");
            tc.addTeardown(@() delete(tc.Fig(isvalid(tc.Fig))));
        end
    end

    methods (Test)
        function uninterruptibleIsIndeterminateWithoutCancel(tc)
            d = quant4d.ProgressDialog(tc.Fig, "msg", "title", false);
            tc.addTeardown(@delete, d);
            tc.verifyTrue(d.Dialog.Indeterminate);
            tc.verifyFalse(d.Dialog.Cancelable);
            tc.verifyFalse(d.Cancelled);
        end

        function interruptibleUpdatesValueAndMessage(tc)
            d = quant4d.ProgressDialog(tc.Fig, "start", "title", true);
            tc.addTeardown(@delete, d);
            tc.verifyTrue(d.Dialog.Cancelable);
            d.update(0.25, "quarter");
            tc.verifyEqual(d.Dialog.Value, 0.25, AbsTol=1e-12);
            tc.verifyEqual(string(d.Dialog.Message), "quarter");
            d.update(7);                                   % clamped to [0, 1]
            tc.verifyEqual(d.Dialog.Value, 1);
            tc.verifyEqual(string(d.Dialog.Message), "quarter");
        end

        function hiddenPreferredWindowFallsBackToVisibleOne(tc)
            % the app's Diffraction/Preview windows can be hidden (e.g. GPU transfer on import)
            hidden = uifigure("Visible", "off");
            tc.addTeardown(@delete, hidden);
            d = quant4d.ProgressDialog([hidden; tc.Fig], "msg", "title", true);
            tc.addTeardown(@delete, d);
            tc.verifyNotEmpty(d.Dialog);
            tc.verifyFalse(d.Cancelled);
            delete(tc.Fig);                        % it lives on the visible window ...
            tc.verifyTrue(d.Cancelled);            % ... so it goes away with it
        end

        function noVisibleWindowRunsSilentlyAndNeverCancels(tc)
            hidden = uifigure("Visible", "off");
            tc.addTeardown(@delete, hidden);
            d = quant4d.ProgressDialog(hidden, "msg", "title", true);
            tc.verifyEmpty(d.Dialog);
            tc.verifyFalse(d.Cancelled);           % an export must not cancel itself
            d.update(0.5, "no error without a dialog");
            delete(d);
        end

        function deleteClosesDialogAndRunsDeleteFcn(tc)
            d = quant4d.ProgressDialog(tc.Fig, "msg", "title", true);
            dlg = d.Dialog;
            calls = {};
            function record(~, ~, tag), calls{end+1} = tag; end
            d.DeleteFcn = {@record, "cell form"};
            delete(d);
            tc.verifyFalse(isvalid(dlg));
            tc.verifyEqual(calls, {"cell form"});
        end

        function cancelledOnceItsWindowIsGone(tc)
            % the export loop stops if the dialog disappears with its window
            d = quant4d.ProgressDialog(tc.Fig, "msg", "title", true);
            tc.addTeardown(@delete, d);
            delete(tc.Fig);
            tc.verifyTrue(d.Cancelled);
            d.update(0.5, "no error after the window closed");
        end
    end
end
