# open README.rst file for writing
with open(file = "./README.rst", mode = "w") as outfile:

    # add DOI sheild at the top
    outfile.write(".. |zenodo-badge| image:: https://zenodo.org/badge/DOI/10.5281/zenodo.15493503.svg\n")
    outfile.write("  :target: https://doi.org/10.5281/zenodo.15493503\n")
    outfile.write(".. |matlab-badge| image:: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/matlab-tests.yml/badge.svg\n")
    outfile.write("  :target: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/matlab-tests.yml\n")
    outfile.write(".. |gh-badge| image:: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/gh-pages.yml/badge.svg\n")
    outfile.write("  :target: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/gh-pages.yml\n")
    outfile.write(".. |push-actions-badge| image:: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/push_actions.yml/badge.svg\n")
    outfile.write("  :target: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/push_actions.yml\n\n")
    outfile.write("|zenodo-badge| |matlab-badge| |gh-badge| |push-actions-badge|\n\n")

    # start with index page, make sure the Table of Contents toc tree is not
    # included
    with open(file = "./docs/source/index.rst", mode = "r") as infile:
        outfile.write(infile.read().split("Contents\n^^^^^^^^")[0].replace("../_static", "./docs/_static"))
        outfile.write("\n\n")
    
    # add a link to Read the Docs
    outfile.write("Documentation\n")
    outfile.write("=============\n\n")
    outfile.write("Quant4D documentation is available at `quant4d-matlab.readthedocs.io <https://quant4d-matlab.readthedocs.io/en/latest>`_.\n\n")

    # include installation documentation
    with open(file = "./docs/source/installation.rst", mode = "r") as infile:
        outfile.write(infile.read().replace("../_static", "./docs/_static"))
        outfile.write("\n\n")

    # include acknowledgement documentation
    with open(file = "./docs/source/acknowledgement.rst", mode = "r") as infile:
        outfile.write(infile.read().replace("../_static", "./docs/_static"))
