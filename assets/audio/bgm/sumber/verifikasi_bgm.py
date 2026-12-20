"""Quality gate DSP untuk aset BGM produksi di assets/audio/bgm/."""
from pathlib import Path
import sys
import wave

import numpy as np
import soundfile as sf

BGM_DIR = Path(__file__).resolve().parent.parent

LOOP_SPECS = [
    ("zona_aman.ogg", 24.5, 26.7),
    ("zona_hutan.ogg", 19.3, 21.5),
    ("boss_fase12.ogg", 39.0, 41.0),
    ("boss_fase3.ogg", 39.0, 41.0),
]


def check_loop_ogg(name: str, min_dur: float, max_dur: float) -> dict:
    path = BGM_DIR / name
    assert path.is_file(), f"Missing file: {path}"
    data, sr = sf.read(str(path), always_2d=True)
    assert sr == 48000, f"{name}: expected 48000 Hz, got {sr}"
    assert data.shape[1] == 2, f"{name}: expected stereo (2 ch), got {data.shape[1]}"
    dur = data.shape[0] / sr
    assert min_dur <= dur <= max_dur, f"{name}: duration {dur:.2f}s outside [{min_dur}, {max_dur}]"
    assert not np.isnan(data).any(), f"{name}: NaN detected"
    assert not np.isinf(data).any(), f"{name}: Inf detected"

    dc = float(np.max(np.abs(np.mean(data, axis=0))))
    assert dc < 0.005, f"{name}: DC offset too high ({dc:.6f})"

    peak = float(np.max(np.abs(data)))
    assert peak <= 0.92, f"{name}: peak {peak:.3f} exceeds 0.92"

    rms = float(np.sqrt(np.mean(data ** 2)))
    rms_db = 20.0 * np.log10(max(rms, 1e-9))
    assert -21.0 <= rms_db <= -11.0, f"{name}: RMS {rms_db:.2f} dB outside [-21.0, -11.0]"

    seam = float(np.max(np.abs(data[0] - data[-1])))
    assert seam < 0.03, f"{name}: loop seam discontinuity {seam:.5f} >= 0.03"

    return {
        "name": name,
        "sr": sr,
        "dur": dur,
        "rms_db": rms_db,
        "peak": peak,
        "dc": dc,
        "seam": seam,
    }


def check_gong_wav(name: str) -> dict:
    path = BGM_DIR / name
    assert path.is_file(), f"Missing file: {path}"
    with wave.open(str(path), "rb") as wf:
        ch = wf.getnchannels()
        sw = wf.getsampwidth()
        sr = wf.getframerate()
        nframes = wf.getnframes()
        raw = wf.readframes(nframes)

    assert ch == 2, f"{name}: expected stereo (2 ch), got {ch}"
    assert sw == 2, f"{name}: expected 16-bit PCM (sampwidth=2), got {sw}"
    assert sr == 48000, f"{name}: expected 48000 Hz, got {sr}"

    pcm = np.frombuffer(raw, dtype="<i2").reshape(-1, 2).astype(np.float64) / 32768.0
    assert not np.isnan(pcm).any(), f"{name}: NaN detected"
    assert not np.isinf(pcm).any(), f"{name}: Inf detected"

    dur = pcm.shape[0] / sr
    assert 4.5 <= dur <= 6.2, f"{name}: duration {dur:.2f}s outside [4.5, 6.2]"

    peak = float(np.max(np.abs(pcm)))
    assert 0.75 <= peak <= 0.90, f"{name}: peak {peak:.3f} outside [0.75, 0.90]"

    tail_n = int(round(0.2 * sr))
    tail_rms = float(np.sqrt(np.mean(pcm[-tail_n:] ** 2)))
    assert tail_rms < 0.01, f"{name}: tail RMS {tail_rms:.5f} >= 0.01"

    rms = float(np.sqrt(np.mean(pcm ** 2)))
    rms_db = 20.0 * np.log10(max(rms, 1e-9))

    return {
        "name": name,
        "sr": sr,
        "dur": dur,
        "rms_db": rms_db,
        "peak": peak,
        "tail_rms": tail_rms,
    }


def main() -> int:
    results = {}
    for fname, lo, hi in LOOP_SPECS:
        info = check_loop_ogg(fname, lo, hi)
        results[fname] = info
        print(
            f"{info['name']:18s} | {info['sr']}Hz 2ch | {info['dur']:6.2f}s | "
            f"RMS {info['rms_db']:6.2f} dB | peak {info['peak']:.3f} | "
            f"DC {info['dc']:.5f} | seam {info['seam']:.5f}"
        )

    f12 = results["boss_fase12.ogg"]
    f3 = results["boss_fase3.ogg"]
    dur_diff = abs(f12["dur"] - f3["dur"])
    assert dur_diff <= 0.05, f"Boss duration mismatch: {f12['dur']:.3f}s vs {f3['dur']:.3f}s"
    assert f3["rms_db"] > f12["rms_db"], (
        f"Expected boss_fase3 RMS ({f3['rms_db']:.2f}) > boss_fase12 RMS ({f12['rms_db']:.2f})"
    )

    gong = check_gong_wav("gong_fase3.wav")
    print(
        f"{gong['name']:18s} | {gong['sr']}Hz 2ch 16-bit | {gong['dur']:6.2f}s | "
        f"RMS {gong['rms_db']:6.2f} dB | peak {gong['peak']:.3f} | tail_rms {gong['tail_rms']:.5f}"
    )
    print(
        f"BOSS_SYNC_OK | diff={dur_diff:.4f}s | "
        f"escalation_rms=+{f3['rms_db'] - f12['rms_db']:.2f} dB"
    )
    print("AUDIO_DSP_GATE_PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
