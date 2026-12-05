"""Render komposisi dan efek asli Stage 1.

Jalankan dengan Python, NumPy, SciPy, dan FFmpeg. Semua bunyi berasal dari
osilator atau derau yang dibuat di sini. Tidak ada rekaman atau sample eksternal.
"""
from pathlib import Path
import subprocess
import wave

import numpy as np
from scipy.signal import butter, sosfilt


RATE = 48000
OUT = Path(__file__).resolve().parent.parent
RNG = np.random.default_rng(218)
TAU = 2 * np.pi


def time(seconds):
    return np.arange(round(RATE * seconds)) / RATE


def frequency(midi):
    return 440 * 2 ** ((midi - 69) / 12)


def noise(t, low, high):
    filter_ = butter(2, [low, high], fs=RATE, btype="bandpass", output="sos")
    return sosfilt(filter_, RNG.normal(0, 1, t.size))


def shape(t, attack, release):
    return np.clip(t / attack, 0, 1) * np.clip((t[-1] - t) / release, 0, 1)


def struck(note, duration=0.78, kind="bronze"):
    t = time(duration)
    f = frequency(note)
    ratios, weights, decay = {
        "bronze": ([1, 2.01, 2.79, 4.11, 5.36], [1, .27, .16, .11, .05], 5.4),
        "wood": ([1, 2.68, 4.15], [1, .27, .13], 15),
        "gong": ([1, 1.54, 2.11, 3.12], [1, .47, .22, .13], 2.1),
    }[kind]
    tone = sum(
        gain * np.sin(TAU * (f * ratio * t + .1 * np.sin(TAU * 3 * t))) * np.exp(-(decay + index * 3.1) * t)
        for index, (ratio, gain) in enumerate(zip(ratios, weights))
    )
    return (tone + .13 * noise(t, 800, 4600) * np.exp(-92 * t)) * shape(t, .004, .045)


def flute(note, duration):
    t = time(duration)
    f = frequency(note)
    phase = TAU * f * t + .13 * np.sin(TAU * 4.2 * t)
    tone = np.sin(phase) + .21 * np.sin(2 * phase) + .06 * np.sin(3 * phase)
    return (tone + .17 * noise(t, 520, 3800)) * shape(t, .11, .24)


def sweep(seconds, low, high, f_start, f_end):
    t = time(seconds)
    phase = TAU * (f_start * t + (f_end - f_start) * t * t / (2 * seconds))
    return (noise(t, low, high) * .76 + .28 * np.sin(phase)) * shape(t, .022, .075) * np.exp(-2.2 * t / seconds)


def mix_at(buffer, sound, seconds, gain, pan=0.0, wrap=False):
    start = round(seconds * RATE)
    signal = sound[:, None] * gain * np.sqrt([.5 * (1 - pan), .5 * (1 + pan)])
    end = min(start + len(signal), len(buffer))
    buffer[start:end] += signal[:end - start]
    if wrap and end - start < len(signal):
        buffer[:len(signal) - (end - start)] += signal[end - start:]


def ornament(notes, seconds, kind="bronze", offset=0.084):
    mix = np.zeros((round(seconds * RATE), 2))
    for i, note in enumerate(notes):
        start = offset * i
        mix_at(mix, struck(note, seconds - start, kind), start, .75 / (1 + .12 * i), (-1) ** i * .22)
    return mix


def save(name, data, highest_peak, ext="wav"):
    peak = np.max(np.abs(data))
    pcm = np.round(data * (32767 * highest_peak / peak)).astype("<i2")
    channels = pcm.shape[1] if pcm.ndim == 2 else 1
    target = OUT / (name + "." + ext)
    if ext == "ogg":
        subprocess.run(
            ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-f", "s16le",
             "-ar", str(RATE), "-ac", str(channels), "-i", "pipe:0",
             "-c:a", "libvorbis", "-q:a", "5", str(target)],
            input=pcm.tobytes(), check=True,
        )
    else:
        with wave.open(str(target), "wb") as wav:
            wav.setnchannels(channels)
            wav.setsampwidth(2)
            wav.setframerate(RATE)
            wav.writeframes(pcm.tobytes())


def make_music():
    beat = 60 / 90
    duration = 24 * 4 * beat
    mix = np.zeros((round(duration * RATE), 2))
    # Lima nada dengan warna gamelan stilisasi. Motif ditulis untuk cuplikan Girah.
    motifs = [
        ((0, 62), (1.5, 65), (2.3, 69), (3.4, 65)),
        ((.1, 62), (1.7, 60), (2.4, 62), (3.25, 67)),
        ((0, 69), (1.3, 67), (2.55, 65), (3.5, 62)),
        ((.25, 60), (1.8, 62), (2.8, 65)),
        ((0, 65), (1.6, 67), (2.7, 72), (3.6, 69)),
        ((0, 67), (1.4, 65), (2.45, 62), (3.4, 60)),
        ((.2, 62), (1.35, 69), (2.3, 67), (3.5, 65)),
        ((.15, 60), (1.8, 55), (2.9, 60)),
    ]
    banks = [
        [0, 1, 2, 3, 0, 7],
        [4, 5, 4, 6, 2, 7],
        [6, 3, 5, 1, 6, 7],
        [0, 2, 3, 1, 5, 7],
    ]
    for section, order in enumerate(banks):
        for local_bar, selection in enumerate(order):
            bar = section * 6 + local_bar
            start = bar * 4 * beat
            motif = motifs[selection]
            for i, (position, pitch) in enumerate(motif):
                stamp = start + position * beat
                pan = -.26 if i % 2 == 0 else .32
                voice = struck(pitch, 1.05)
                mix_at(mix, voice, stamp, .21 if i == 0 else .141, pan, True)
                mix_at(mix, voice, stamp + .105, .027, -pan, True)
                mix_at(mix, voice, stamp + .194, .016, pan, True)
                if section in (1, 3) and i == 1 and position < 2:
                    mix_at(mix, struck(pitch + 12, .6, "wood"), stamp + .26, .048, .37, True)

            if bar % 2 == 0:
                mix_at(mix, struck(38 if bar % 4 == 0 else 43, 3.4, "gong"), start + .033, .093, 0.0, True)
            mix_at(mix, struck(45 if local_bar in (0, 3) else 50, 1.2, "wood"), start + 2 * beat, .065, -.14, True)
            if local_bar in (1, 3, 4):
                mix_at(mix, flute(motif[0][1] + 12, 1.34), start + 1.34 * beat, .042, -.17, True)
    save("desa_girah", mix, .77, "ogg")


def make_effects():
    save("klik", ornament([72], .13, "wood"), .73)
    save("lontar", sweep(.26, 1050, 5200, 385, 210), .79)
    save("alih_tokoh", ornament([55, 62], .31, "wood", .094), .79)
    save("diagnosis", ornament([69, 74], .43), .82)

    t = time(.24)
    save("panen", noise(t, 800, 5000) * np.exp(-16*t) * shape(t, .004, .06) +
         .5 * struck(76, .24, "wood"), .8)
    save("panen_baru", ornament([74, 79], .41, "wood", .1), .83)

    pot = ornament([46, 45], .35, "wood", .102)
    save("lumpang", pot, .84)
    success = ornament([62, 65, 69], .55, offset=.083)
    save("racik_berhasil", success + pot_padded(pot, len(success)) * .24, .86)
    save("racik_gagal", ornament([48, 41], .47, "gong", .073), .86)
    t = time(.53)
    save("racik_toksik", sweep(.53, 520, 6400, 455, 145) + .54 * np.sin(TAU * 112 * t) *
         np.exp(-5*t) * shape(t, .024, .08), .86)
    heal = ornament([62, 67, 69, 74], .78, offset=.12)
    mix_at(heal, flute(74, .4), .36, .19, .25)
    save("sembuh", heal, .87)
    save("pulih_sebagian", ornament([64, 60], .42, offset=.1), .84)

    save("tebas", sweep(.18, 750, 6200, 510, 170), .79)
    hit_t = time(.15)
    save("kena", struck(43, .15, "wood") + 1.5 * noise(hit_t, 110, 1750) *
         shape(hit_t, .003, .028) * np.exp(-24*hit_t), .85)
    s = time(.24)
    save("dash", sweep(.24, 400, 4300, 114, 362) * shape(s, .018, .05), .80)
    save("hewan_kalah", ornament([48, 43], .36, "wood", .057), .76)

    save("gerbang_terkunci", ornament([42, 42], .33, "wood", .072), .82)
    gate = ornament([43, 55, 60, 67], 1.15, "gong", .135)
    mix_at(gate, struck(72, .55), .43, .17, -.2)
    save("gerbang_terbuka", gate, .87)
    save("gerbang_lewat", ornament([55, 60, 67, 72], 1.02, offset=.117), .85)
    save("wabah_penuh", ornament([50, 46, 39], 1.12, "gong", .137), .83)


def pot_padded(source, size):
    result = np.zeros((size, 2))
    result[:len(source)] = source
    return result


if __name__ == "__main__":
    make_music()
    make_effects()
