classdef InterruptsAppTest < matlab.unittest.TestCase
    %INTERRUPTSAPPTEST  quant4d.internal.interruptsApp: did a timer fire in the middle of the app's code?

    properties (Constant)
        ROOT = fullfile("home", "apps", "Quant4D")
    end

    methods (TestClassSetup)
        function addSource(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (Test)
        function appCodeBelowTheTimer(tc)
            % the stack of the CI job that hung on 2026-12-27
            stack = tc.stack(["interruptsApp" "Quant4D.settle" "@(~,~)place()" "timer.timercb" ...
                "ProgressDialog.ProgressDialog" "Quant4D.import_data" "SessionAppTest.autosave"], ...
                [tc.app("interruptsApp.m") tc.app("Quant4D.m") tc.app("Quant4D.m") "timercb.m" ...
                tc.app("ProgressDialog.m") tc.app("Quant4D.m") fullfile("tests", "SessionAppTest.m")]);
            tc.verifyTrue(quant4d.internal.interruptsApp(stack, tc.ROOT));
        end

        function idle(tc)
            % the timer's own callback is app code too, but above the timer in the stack
            stack = tc.stack(["Quant4D.settle" "@(~,~)place()" "timer.timercb"], ...
                [tc.app("Quant4D.m") tc.app("Quant4D.m") "timercb.m"]);
            tc.verifyFalse(quant4d.internal.interruptsApp(stack, tc.ROOT));
        end

        function otherCodeBelowTheTimer(tc)
            stack = tc.stack(["Quant4D.settle" "timer.timercb" "analysis" "helper"], ...
                [tc.app("Quant4D.m") "timercb.m" fullfile("home", "apps", "analysis.m") ...
                fullfile("home", "apps", "Quant4D_scripts", "helper.m")]);
            tc.verifyFalse(quant4d.internal.interruptsApp(stack, tc.ROOT));
        end

        function notInATimer(tc)
            stack = tc.stack(["Quant4D.settle" "Quant4D.import_data"], [tc.app("Quant4D.m") tc.app("Quant4D.m")]);
            tc.verifyFalse(quant4d.internal.interruptsApp(stack, tc.ROOT));
            tc.verifyFalse(quant4d.internal.interruptsApp());
        end

        function timerDuringAProgressWindow(tc)
            % with real timers: one that fires while the test waits, one while the app's code draws
            tc.verifyFalse(tc.askedFromATimer(@() pause(0.05)), "nothing of the app is running");
            dialog = quant4d.ProgressDialog([], "Working", "Test", true);
            tc.addTeardown(@() delete(dialog))
            tc.verifyTrue(tc.askedFromATimer(@() dialog.update(0.5, string(datetime("now", "Format", "ss.SSS")))), ...
                "the progress window is being drawn");
        end
    end

    methods
        function file = app(tc, name)
            file = fullfile(tc.ROOT, name);
        end

        function answer = askedFromATimer(tc, work)
            % interruptsApp in a timer callback that fires while `work` is repeated
            t = timer("StartDelay", 0.2, "ExecutionMode", "singleShot", "TimerFcn", @ask);
            tc.addTeardown(@() delete(t))
            answer = [];
            start(t)
            limit = tic;
            while isempty(answer) && toc(limit) < 20
                work();
            end
            tc.assertNotEmpty(answer, "the timer did not fire");

            function ask(~, ~)
                answer = quant4d.internal.interruptsApp();
            end
        end
    end

    methods (Static)
        function s = stack(names, files)
            s = struct("file", cellstr(files), "name", cellstr(names), "line", 1);
        end
    end
end
