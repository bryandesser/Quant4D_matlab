"""Regenerate analysis.json with the pinned Python checkout's src on PYTHONPATH."""
import json
from pathlib import Path

import numpy as np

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
fixture = Path(__file__).with_name("analysis.json")
fixture.write_text(json.dumps(dict(profiles=profiles, transforms=transforms), allow_nan=False) + "\n",
                   encoding="utf-8")
