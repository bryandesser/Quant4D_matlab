function callIfValid(app, fn)
% Run fn(app) from a timer, unless the app has closed; a timer must never raise
if isvalid(app)
    try
        fn(app);
    catch
    end
end
end
