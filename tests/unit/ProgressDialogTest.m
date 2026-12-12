classdef ProgressDialogTest < matlab.unittest.TestCase & matlab.uitest.internal.GestureProvider
    %PROGRESSDIALOGTEST  quant4d.ProgressDialog, the progress window that
    %   replaced waitbar() (whose Java figure ran out of memory on GPU-less Windows).
    %   The dialog lives in its own small window, centred over a visible app window.
    % Exercise Cancel with a real gesture without locking newly created figures.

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
            tc.Fig = uifigure("Visible", "on", "Position", [200 200 300 600]);
            tc.addTeardown(@() delete(tc.Fig(isvalid(tc.Fig))));
        end
    end

    methods (Test)
        function uninterruptibleIsIndeterminateWithoutCancel(tc)
            d = quant4d.ProgressDialog(tc.Fig, "msg", "title", false);
            tc.addTeardown(@delete, d);
            tc.verifyTrue(d.Indeterminate);
            tc.verifyFalse(d.Cancelable);
            tc.verifyEmpty(d.CancelButton);
            tc.verifyFalse(d.Cancelled);
            close(d.Figure);                       % close request is ignored
            tc.verifyTrue(isvalid(d.Figure));
            tc.verifyFalse(d.Cancelled);
        end

        function interruptibleUpdatesValueAndMessage(tc)
            d = quant4d.ProgressDialog(tc.Fig, "start", "title", true);
            tc.addTeardown(@delete, d);
            tc.verifyTrue(d.Cancelable);
            d.update(0.25, "quarter");
            tc.verifyEqual(d.Value, 0.25, AbsTol=1e-12);
            tc.verifyEqual(d.Message, "quarter");
            d.update(7);                                   % clamped to [0, 1]
            tc.verifyEqual(d.Value, 1);
            tc.verifyEqual(d.Message, "quarter");
        end

        function opensInItsOwnWindowCentredOverTheAppWindow(tc)
            d = quant4d.ProgressDialog(tc.Fig, "msg", "My title", true);
            tc.addTeardown(@delete, d);
            tc.verifyNotSameHandle(d.Figure, tc.Fig);
            tc.verifyEqual(string(d.Figure.Name), "My title");
            tc.verifyEqual(string(d.Figure.Visible), "on");
            p = d.Figure.Position;  r = tc.Fig.Position;
            tc.verifyEqual(p(1) + p(3)/2, r(1) + r(3)/2, AbsTol=5);
            tc.verifyEqual(p(2) + p(4)/2, r(2) + r(4)/2, AbsTol=5);
            tc.verifyGreaterThan(p(3), r(3));     % wider than the narrow app window
        end

        function hiddenWindowsStillGetADialog(tc)
            % the app's Diffraction/Preview windows can be hidden (e.g. GPU transfer on import)
            hidden = uifigure("Visible", "off");
            tc.addTeardown(@delete, hidden);
            d = quant4d.ProgressDialog(hidden, "msg", "title", true);
            tc.addTeardown(@delete, d);
            tc.verifyEqual(string(d.Figure.Visible), "on");
            tc.verifyFalse(d.Cancelled);
            d.update(0.5, "half");
            tc.verifyEqual(d.Value, 0.5, AbsTol=1e-12);
        end

        function deleteClosesWindowAndRunsDeleteFcn(tc)
            d = quant4d.ProgressDialog(tc.Fig, "msg", "title", true);
            win = d.Figure;
            calls = {};
            function record(~, ~, tag), calls{end+1} = tag; end
            d.DeleteFcn = {@record, "cell form"};
            delete(d);
            tc.verifyFalse(isvalid(win));
            tc.verifyEqual(calls, {"cell form"});
            tc.verifyTrue(isvalid(tc.Fig));        % the app window is untouched
        end

        function cancelButtonCancels(tc)
            d = quant4d.ProgressDialog(tc.Fig, "msg", "title", true);
            tc.addTeardown(@delete, d);
            tc.verifyFalse(d.Cancelled);
            tc.press(d.CancelButton);
            tc.verifyTrue(d.Cancelled);
            tc.verifyEqual(string(d.CancelButton.Enable), "off");
        end

        function closingTheWindowCancels(tc)
            % the export loop stops if the user closes the progress window
            d = quant4d.ProgressDialog(tc.Fig, "msg", "title", true);
            tc.addTeardown(@delete, d);
            close(d.Figure);
            tc.verifyTrue(d.Cancelled);
            d.update(0.5, "no error after the window closed");
        end
    end
end
