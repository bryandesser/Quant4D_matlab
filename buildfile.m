function plan = buildfile
%BUILDFILE  MATLAB build tool tasks (R2023b+). Python equivalent: pytest.ini + the CI jobs.
%
%   buildtool              % static checks and all unit and integration tests
%   buildtool testUnit     % unit tests
%   buildtool testGui      % integration shard selected by QUANT4D_GUI_SHARD and QUANT4D_GUI_SHARD_COUNT
%   buildtool testGPU      % GPU parity tests (self-hosted GPU runner)
%   buildtool package      % app installer app_installer/Quant4D.mltbx from everything in src
import matlab.buildtool.tasks.CodeIssuesTask
import matlab.buildtool.tasks.TestTask

root = fileparts(mfilename("fullpath"));
% +q4dtest and +quant4d live here, and src/icons as in the installed app (the apps' XML
% names icons bare, so they resolve on the path); remember which were not on the path
% already, so that `buildtool package` can take them off again (see packageTask)
build_paths = string({fullfile(root, "tests"); fullfile(root, "src"); fullfile(root, "src", "icons")});
on_path = ismember(build_paths, string(strsplit(path, pathsep)));
setappdata(0, "Quant4D_build_added_paths", build_paths(~on_path));
addpath(build_paths{:});

plan = buildplan(localfunctions);

% Static analysis of the app, dmInfo and the extracted +quant4d functions
plan("check") = CodeIssuesTask("src", ...
    Results = "results/code-issues.sarif");

% Code coverage (Cobertura XML for Codecov), only when QUANT4D_COVERAGE is set, as CI does:
% it slows the tests down and local runs do not need it. CodeCoverageResults is read-only
% once a TestTask exists, so the options go to the constructors (as "Name", value pairs:
% MATLAB does not allow them after Name=value arguments).
withCoverage = strlength(getenv("QUANT4D_COVERAGE")) > 0;
coverage = @(name) {};
if withCoverage
    coverage = @(name) {"SourceFiles", "src", "CodeCoverageResults", "results/coverage-" + name + ".xml"};
end

unitCoverage = coverage("unit");
plan("testUnit") = TestTask("tests/unit", ...
    "TestResults", "results/unit-results.xml", unitCoverage{:});

guiTests = "tests/integration";
plan("test") = TestTask(["tests/unit" guiTests], ...
    TestResults = "results/test-results.xml");
plan("test").Dependencies = "check";

guiShard = getenv("QUANT4D_GUI_SHARD");
if ~isempty(guiShard)
    shardCount = str2double(getenv("QUANT4D_GUI_SHARD_COUNT"));
    shard = str2double(guiShard);
    validateattributes(shardCount, {'numeric'}, {'scalar','integer','positive'}, mfilename, "QUANT4D_GUI_SHARD_COUNT");
    validateattributes(shard, {'numeric'}, {'scalar','integer','>=',1,'<=',shardCount}, mfilename, "QUANT4D_GUI_SHARD");

    % Spread each class and its parameterized cases across the runners.
    suite = testsuite(fullfile(root, guiTests), IncludeSubfolders=true);
    names = sort(string({suite.Name}));
    assert(numel(names) >= shardCount, "There must be at least one GUI test per shard.");
    namesInShard = names(shard:shardCount:end);
    expression = "^(?:" + join(regexptranslate("escape", namesInShard), "|") + ")$";
    selector = matlab.unittest.selectors.HasName(matlab.unittest.constraints.Matches(expression));
    guiCoverage = coverage("gui-" + shard);
    % name each test as it runs: with the default dots, the log of a job that hung did not say where
    plan("testGui") = TestTask(guiTests, "Selector", selector, "OutputDetail", "verbose", ...
        "TestResults", "results/gui-results-" + shard + ".xml", guiCoverage{:});
end

plan("testGPU") = TestTask("tests/gpu", ...
    TestResults = "results/gpu-results.xml");

plan("check").Dependencies = "iconPaths";
plan("package").Dependencies = "iconPaths";

plan.DefaultTasks = "test";
end

function iconPathsTask(~)
% Icon and image paths in the app XML files are bare file names in src/icons
% (App Designer sometimes saves them as './name.png')
root = fileparts(mfilename("fullpath"));
bad = strings(0, 1);
for f = dir(fullfile(root, "src", "*.xml"))'
    txt = string(fileread(fullfile(f.folder, f.name)));
    paths = regexp(txt, "<(?:Icon|ImageSource)>'([^']*)'</", "tokens");
    paths = string(cellfun(@(c) c{1}, paths, "UniformOutput", false));
    paths = paths(contains(paths, ["/" "\"]));
    bad = [bad; f.name + ": " + paths(:)]; %#ok<AGROW>
end
assert(isempty(bad), "Icon paths must be bare file names, e.g. 'save.svg'. Fix:" + newline + join(bad, newline))
end

function packageTask(~)
% Build the app installer from everything in src: the four apps (main window, Settings,
% Import, Save/Export) with their XML, +quant4d, dmInfo and every icon. src and src/icons go
% on the MATLAB path, so the apps' bare icon names resolve once installed.
root = fileparts(mfilename("fullpath"));
src = fullfile(root, "src");
% Take the src, src/icons and tests folders off the path again when done, if buildfile added them
cleanup = onCleanup(@() remove_build_paths()); %#ok<NASGU>

% App details from the main app's XML (read as text: readstruct chokes on its thumbnail)
xml = fileread(fullfile(src, "Quant4D.xml"));
detail = @(name) strtrim(string(regexp(xml, "<AppDetails>.*?<" + name + ">(.*?)</" + name + ">", "tokens", "once")));

opts = matlab.addons.toolbox.ToolboxOptions(src, "213edffb-75ce-46bd-be88-0801431b0be0");
opts.ToolboxName = "Quant4D";
opts.ToolboxVersion = detail("Version");
opts.AuthorName = detail("Author");
opts.Summary = detail("Summary");
opts.Description = regexprep(detail("Description"), "\s+", " ");
opts.MinimumMatlabRelease = "R2026b";
opts.ToolboxMatlabPath = [string(src); string(fullfile(src, "icons"))];
opts.AppGalleryFiles = fullfile(src, "Quant4D.m");
opts.ToolboxImageFile = fullfile(root, "docs", "_static", "screenshot.png");
opts.OutputFile = fullfile(root, "app_installer", "Quant4D.mltbx");
matlab.addons.toolbox.packageToolbox(opts);
fprintf("Packaged %s (version %s)\n", opts.OutputFile, opts.ToolboxVersion);

% The Apps gallery icon comes from src/resources/extensions.json ("icon": "./app.png", the main
% window's icon). Warn if the packager wrote its own file with MATLAB's generic app icon instead.
unpacked = tempname;
cleanupUnpacked = onCleanup(@() rmdir(unpacked, "s")); %#ok<NASGU>
unzip(opts.OutputFile, unpacked);
packaged = fullfile(unpacked, "fsroot", "resources", "extensions.json");
if isfile(packaged) && ~contains(fileread(packaged), "app.png")
    warning("Quant4D:package:appIcon", ...
        "The packaged resources/extensions.json does not use app.png: the Apps gallery shows the generic icon.");
end
end

function remove_build_paths()
% Remove the folders that buildfile put on the MATLAB path
added = getappdata(0, "Quant4D_build_added_paths");
for folder = reshape(string(added), 1, [])
    rmpath(folder);
end
if isappdata(0, "Quant4D_build_added_paths")
    rmappdata(0, "Quant4D_build_added_paths");
end
end
