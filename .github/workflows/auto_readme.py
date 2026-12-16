from pathlib import Path
import re
import subprocess


REPO_ROOT = Path(__file__).resolve().parents[2]
DOCS_SOURCE = REPO_ROOT / "docs" / "source"


def to_markdown(rst, heading_shift=0):
    result = subprocess.run(
        [
            "pandoc",
            "--from=rst",
            "--to=gfm-raw_html",
            "--wrap=preserve",
            "--eol=lf",
            f"--shift-heading-level-by={heading_shift}",
        ],
        input=rst.replace("../_static/", "docs/_static/"),
        capture_output=True,
        encoding="utf-8",
        check=True,
    )
    return result.stdout.strip()


def main():
    index = (DOCS_SOURCE / "index.rst").read_text(encoding="utf-8")
    # Keep the introduction above the Sphinx table of contents.
    introduction = re.split(r"^Contents\n\^+\s*$", index, maxsplit=1, flags=re.MULTILINE)[0]
    installation = (DOCS_SOURCE / "installation.rst").read_text(encoding="utf-8")
    acknowledgement = (DOCS_SOURCE / "acknowledgement.rst").read_text(encoding="utf-8")

    title, _, overview = to_markdown(introduction).partition("\n\n")
    sections = [
        f'{title}\n<img src="src/icons/windows/app.png" alt="Quant4D MATLAB app icon" '
        'width="112" align="right">',
        "[![Zenodo DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.15493503.svg)]"
        "(https://doi.org/10.5281/zenodo.15493503)"
        " [![MATLAB tests](https://github.com/bryandesser/Quant4D_matlab/actions/workflows/matlab-tests.yml/badge.svg)]"
        "(https://github.com/bryandesser/Quant4D_matlab/actions/workflows/matlab-tests.yml)"
        " [![codecov](https://codecov.io/gh/bryandesser/Quant4D_matlab/graph/badge.svg)]"
        "(https://codecov.io/gh/bryandesser/Quant4D_matlab)"
        " [![GitHub Pages](https://github.com/bryandesser/Quant4D_matlab/actions/workflows/gh-pages.yml/badge.svg)]"
        "(https://github.com/bryandesser/Quant4D_matlab/actions/workflows/gh-pages.yml)"
        " [![Automatic push actions](https://github.com/bryandesser/Quant4D_matlab/actions/workflows/push_actions.yml/badge.svg)]"
        "(https://github.com/bryandesser/Quant4D_matlab/actions/workflows/push_actions.yml)",
        overview,
        "## Documentation\n\n"
        "Quant4D documentation is available at "
        "[quant4d-matlab.readthedocs.io](https://quant4d-matlab.readthedocs.io/en/latest).",
        to_markdown(installation, heading_shift=1),
        to_markdown(acknowledgement, heading_shift=1),
    ]
    (REPO_ROOT / "README.md").write_text(
        "\n\n".join(sections) + "\n", encoding="utf-8", newline="\n"
    )


if __name__ == "__main__":
    main()
