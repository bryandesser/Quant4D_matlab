"""Regenerate analysis.json with the pinned Python checkout's src on PYTHONPATH."""
import json
from pathlib import Path

import numpy as np

from quant4d.callbacks.compute.disk_fit import fit_disk
from quant4d.callbacks.compute.fft import fft_display, roi_crop, roi_fft
from quant4d.callbacks.compute.profile import line_profile


def profile(source, start, finish, width):
    distance, values = line_profile(np.asarray(source, float), start, finish, width)
    return dict(image=source, start=start, finish=finish, width=width,
                distance=distance.tolist(),
                values=[None if np.isnan(x) else float(x) for x in values])


def fft(source, center, size, rotation, log, bin_width, binning):
    crop = roi_crop(np.asarray(source, float), center, size, rotation)
    spectrum = roi_fft(crop)
    shown = fft_display(spectrum, mode="phase", log=log, bin=bin_width,
                        binning=binning, pixel_size=0.25)
    return dict(image=source, center=center, size=size, rotation=rotation,
                log=log, bin=bin_width, binning=binning, kx=shown.kx.tolist(),
                ky=shown.ky.tolist(), real=spectrum.real.tolist(),
                imaginary=spectrum.imag.tolist(), rgb=shown.image.tolist(),
                limits=[shown.vmin, shown.vmax])


image = [[2, 5, 9, 4, 8], [3, 7, 1, 9, 2], [6, 0, 4, 6, 8],
         [8, 3, 5, 7, 0], [0, 5, 4, 1, 7]]
profiles = [
    profile(image, [0, 1], [2.5, 1], 2),
    profile(image, [3.6, 3.2], [-1.6, -0.4], 3),
    profile([[2, None, 5, 9]], [2, 0], [-1, 0], 1),
    profile([[3], [6], [9]], [0, 1], [0, 1], 2),
]
transforms = [
    fft(image, [1.5, 3.5], [4, 3], 0, True, 2, "max"),
    fft(image, [2, 2], [5, 3], 90, False, 1, "mean"),
    fft(image, [1.25, 3.7], [5, 5], -31, True, 2, "mean"),
    fft([[None, 5, 9], [3, 7, 1], [6, 0, None]], [1, 1], [3, 3], 0, True, 1, "mean"),
]


def disk(seed, center, radius, near, expected, spot=60, blank=False, adapt=False, gap=None):
    """A weak, uneven disk (none with spot=0) beside a strong beam, with noise and dead pixels."""
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:44, 0:56].astype(float)

    def edge(c, r):
        return 0.5 * (1 - np.tanh((np.hypot(xx - c[0], yy - c[1]) - r) / 0.7))
    uneven = np.clip(0.6 + 0.4 * (xx - center[0]) / radius, 0.05, None)
    source = rng.poisson(20 + 5000 * edge((12, 30), radius) + spot * uneven * edge(center, radius))
    source[rng.random(source.shape) < 0.004] = 0
    if blank:
        source[np.hypot(xx - 27.5, yy - 21.5) > 26] = 0         # outside a round detector
    if gap is not None:
        source[:, 40:42] = gap                                  # between detector modules
    found = fit_disk(source, near, expected, adapt=adapt)
    return dict(image=source.tolist(), near=near, expected=expected, adapt=adapt,
                center=found.center.tolist(), radius=float(found.radius), score=float(found.score),
                coverage=found.coverage, found=found.found)


disks = [
    disk(0, (38.4, 17.7), 5, [40, 16.2], 5),
    disk(1, (38.4, 17.7), 4, [37, 18.9], 4.8, spot=400),
    disk(2, (44.2, 14.3), 5, [43, 15], 5, blank=True),
    disk(3, (38.4, 17.7), 5, [38, 17], 5, spot=0),
    disk(4, (38.4, 17.7), 7, [39.5, 18], 4, spot=300, adapt=True),
    disk(5, (54.0, 20.0), 6, [51, 21], 6, spot=400),
    disk(6, (38.4, 17.7), 5, [37, 18.9], 5, spot=400, gap=-1),
    disk(7, (32.4, 21.7), 14, [35, 19], 15, spot=400),
]
fixture = Path(__file__).with_name("analysis.json")
fixture.write_text(json.dumps(dict(profiles=profiles, transforms=transforms, disks=disks), allow_nan=False) + "\n",
                   encoding="utf-8")
