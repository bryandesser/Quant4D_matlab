# Contributing to Quant4D (MATLAB)

Thanks for helping to improve Quant4D. Bug reports, feature requests, documentation fixes and code are all welcome. By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

This is the MATLAB version. The Python version lives at [Quant4D](https://github.com/bryandesser/Quant4D).

## Reporting bugs and requesting features

Search the [existing issues](https://github.com/bryandesser/Quant4D_matlab/issues) first, then open a new one using the matching template.

- Do not attach unpublished or confidential data. A description of the file (format, data type, scan and detector dimensions) or a small synthetic example is usually enough.
- Report security problems privately, as described in the [security policy](SECURITY.md).

Please open an issue before starting a large change, so that the approach can be agreed first.

## Development setup

You need MATLAB R2026b or later with the Image Processing Toolbox and Parallel Computing Toolbox. Fork the repository, then:

```bash
git clone https://github.com/<your-username>/Quant4D_matlab.git
```

In MATLAB, change to the repository root. Running `buildtool` adds the folders it needs to the path. To run the app from source, add `src` and its subfolders to the path and type `Quant4D`.

The app uses App Designer's plain-text format. Each window is a pair of files (`Quant4D.m` with `Quant4D.xml`, and the same for Settings, Import and Export); keep each pair together. Numerical functions and file readers live in `src/+quant4d/`.

App Designer keeps only the blocks it knows in a window's `.m` file: the properties blocks, the `methods (Access = public)` block before the callbacks, the callbacks block and the App creation block. Put new methods in the public block before the callbacks, and helper functions in `src/+quant4d/+internal/`. Do not add another `methods` block after the callbacks, or a local function after the `classdef`. App Designer drops them, and the app then fails at startup with "Unrecognized function or variable". `tests/unit/AppFileLayoutTest.m` checks this.

## Making a change

1. Branch from `master`, for example `fix/com-rotation` or `feature/new-reader`.
2. Keep each pull request to one fix or feature.
3. Add or update tests.
4. Add an entry to `docs/source/changelog.rst` for any change a user would notice.
5. Update the documentation in `docs/source/` if behaviour or the interface changed.

Short commit subjects with a prefix are preferred, for example `fix:`, `feat:`, `docs:` or `ci:`.

### Files to leave alone

- `README.md` is generated from `docs/source/` when changes reach `master`. Edit `index.rst`, `installation.rst` or `acknowledgement.rst` instead, or `.github/workflows/auto_readme.py` for the layout.
- `app_installer/Quant4D.mltbx` is rebuilt by the maintainer at release time.

### App Designer icon paths

Saving in App Designer can rewrite icon paths as `./name.png`. Every `<Icon>` and `<ImageSource>` entry in the `.xml` files must be a bare file name, such as `'import.png'`. `buildtool check` fails otherwise.

## Checks to run

From the repository root in MATLAB:

```matlab
buildtool            % static checks, unit and GUI tests
buildtool testUnit   % unit tests only, no windows
buildtool testGPU    % GPU parity tests
```

GPU tests run in CI only after a merge to `master`, so say in your pull request whether you ran them.

See [tests/README.md](tests/README.md) for the test layout and conventions. To build the documentation:

```bash
pip install -r docs/requirements.txt
cd docs
make html
```

## Parity with the Python version

The two versions are intended to give the same scientific results. If your change alters a numerical result or a workflow, say so in the pull request, so that it can be tracked in [Quant4D](https://github.com/bryandesser/Quant4D) too. You are not expected to change both.

## Licence

Quant4D is licensed under [GPL-3.0](LICENSE). Contributions are accepted under the same licence. Only submit code that you have the right to release this way, and credit the source of any adapted code.
