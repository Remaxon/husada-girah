"""Buat suara isapan kuali dari derau, resonansi cairan, dan gema stereo."""
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve


RATE = 48000
rng = np.random.default_rng(392)
t = np.arange(int(1.86 * RATE)) / RATE
tau = 2 * np.pi


def band(low, high):
    filt = butter(2, [low, high], fs=RATE, btype="bandpass", output="sos")
    sig = sosfilt(filt, rng.standard_normal(t.size))
    return sig / sig.std()


def swell(center, rise, fall):
    return np.exp(-((t - center) / np.where(t < center, rise, fall)) ** 2)


def phase(freq):
    return tau * np.cumsum(freq) / RATE


# Air rushes inward, then abruptly loses its high frequencies under water.
wind = sum(amp * band(lo, hi) * swell(at, rise, fall) for lo, hi, amp, at, rise, fall in [
    (56, 161, .28, .79, .34, .23),
    (145, 420, .25, .72, .31, .10),
    (390, 940, .17, .66, .23, .075),
    (910, 2110, .09, .60, .22, .085),
    (2000, 6500, .045, .57, .20, .10),
])
# Hollow double gulp and low impact, with a short resonant decay.
p = phase(49 + 102 * swell(.73, .21, .081))
body = (.95 * np.sin(p) + .24 * np.sin(2*p)) * swell(.80, .068, .26)
for at, pitch, amp in [(.682, 310, .27), (.766, 213, .53)]:
    q = phase(pitch * (1 + .68*swell(at, .026, .032) - .43*swell(at+.06, .04, .16)))
    body += amp * (np.sin(q) + .24*np.sin(2*q)) * swell(at, .022, .065)

channels = []
for side in range(2):
    layer = .08 * band(320, 2700) * swell(.61, .33, .11)
    layer += .09 * band(100, 425) * swell(.87, .16, .35)
    for _ in range(35):
        at = rng.uniform(.54, 1.18)
        freq = rng.uniform(260, 930)
        q = phase(freq * (1 + .47 * np.tanh((t-at)*45)))
        layer += rng.uniform(.015, .086) * np.sin(q) * swell(at, .006, .024)
    dry = body + wind + layer
    impulse = band(130, 2350) * np.exp(-t*7.2) * np.clip((t-.027)/.02, 0, 1)
    wet = fftconvolve(dry, impulse / np.linalg.norm(impulse))[:t.size]
    channels.append(dry + .085 * wet)

mix = np.column_stack(channels)
mix *= (np.clip(t/.12, 0, 1) * np.clip((t[-1]-t)/.32, 0, 1))[:, None]
mix = np.tanh(mix * .73)
with wave.open(str(Path(__file__).resolve().parents[1] / "isapan_kabut.wav"), "wb") as out:
    out.setparams((2, 2, RATE, 0, "NONE", "not compressed"))
    out.writeframes((mix * (28000 / np.max(np.abs(mix)))).astype("<i2").tobytes())
