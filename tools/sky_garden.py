"""Seamless wind for the third floor. No music or sampled recordings."""
import sys
import wave
import numpy as np

rate = 44100
seconds = 16
t = np.arange(rate * seconds) / rate
rng = np.random.default_rng(40)
freq = np.fft.rfftfreq(len(t), 1 / rate)


def wind(center, width):
    noise = np.fft.rfft(rng.standard_normal(len(t)))
    band = np.exp(-0.5 * ((freq - center) / width) ** 2)
    band[freq < 70] = 0
    signal = np.fft.irfft(noise * band)
    return signal / np.std(signal)


phase = t * 2 * np.pi / seconds
air = wind(290, 130) * (0.55 + 0.15 * np.sin(phase * 2))
air += wind(1050, 340) * (0.19 + 0.1 * np.cos(phase * 3))
air += wind(3300, 720) * (0.045 + 0.025 * np.sin(phase * 5))
with wave.open(sys.argv[1], "wb") as out:
    out.setparams((1, 2, rate, 0, "NONE", "NONE"))
    out.writeframes((air * (24000 / abs(air).max())).astype("<i2").tobytes())
