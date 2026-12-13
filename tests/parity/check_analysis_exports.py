"""Check MATLAB CSV, v7 MAT and NPY analysis export round-trips in Python."""
import csv
import json
from pathlib import Path
import sys

import numpy as np
from scipy.io import loadmat


folder = Path(sys.argv[1])
profile = np.array([[0.625, 3.0], [1.875, np.nan]])
spectrum = np.array([[1 + 5j, 2 + 6j, 3 + 7j], [4 + 8j, 5 + 9j, 6 + 10j]])
kx = np.array([-0.25, 0, 0.25])
ky = np.array([-0.5, 0])

np.testing.assert_equal(np.load(folder / "profile.npy", allow_pickle=False), profile)
np.testing.assert_equal(np.load(folder / "fft.npy", allow_pickle=False), spectrum)
np.testing.assert_equal(np.load(folder / "fft_kx.npy", allow_pickle=False), kx)
np.testing.assert_equal(np.load(folder / "fft_ky.npy", allow_pickle=False), ky)
for stem in ("profile", "fft"):
    with (folder / f"{stem}.csv").open(newline="") as handle:
        rows = list(csv.DictReader(handle))
    mat = loadmat(folder / f"{stem}.mat", simplify_cells=True)
    notes = json.loads(mat["metadata_json"])
    assert notes["schema_version"] == 1
    assert notes["provenance"]["source_image"] == "test"
    companion = json.loads((folder / f"{stem}.npy.json").read_text(encoding="utf-8"))
    assert companion["schema_version"] == notes["schema_version"]
    if stem == "profile":
        values = [[float(r["distance"]), float(r["intensity"] or "nan")] for r in rows]
        np.testing.assert_equal(values, profile)
        np.testing.assert_equal(mat["distance"], profile[:, 0])
        np.testing.assert_equal(mat["intensity"], profile[:, 1])
    else:
        rebuilt = np.zeros_like(spectrum)
        for r in rows:
            i, j = int(r["row"]), int(r["column"])
            rebuilt[i, j] = complex(float(r["real"]), float(r["imaginary"]))
            assert float(r["kx"]) == kx[j] and float(r["ky"]) == ky[i]
        np.testing.assert_equal(rebuilt, spectrum)
        np.testing.assert_equal(mat["spectrum"], spectrum)
        np.testing.assert_equal(mat["kx"], kx)
        np.testing.assert_equal(mat["ky"], ky)
        assert companion["array_roles"]["kx"] == "fft_kx.npy"
print("Profile and complex FFT exports verified in Python.")
