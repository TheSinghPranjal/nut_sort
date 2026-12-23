"""Synthesises every sound in the game (original work, no samples).

    python3 tool/generate_audio.py

Needs numpy, and ffmpeg for the music track.
"""
import os, subprocess, tempfile, wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'audio')
rng = np.random.default_rng(7)


def write(path, x, peak):
    x = np.asarray(x, float)
    x = x / max(1e-9, np.abs(x).max()) * peak
    n = min(len(x), int(SR * .006))
    x.T[..., -n:] *= np.linspace(1, 0, n)
    with wave.open(path, 'wb') as w:
        w.setnchannels(x.shape[1] if x.ndim == 2 else 1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())


def sfx(name, x, peak):
    write(os.path.join(OUT, name + '.wav'), x, peak)


def t(sec):
    return np.arange(int(SR * sec)) / SR


def mix(*parts):
    """parts: (signal, start seconds, gain)"""
    n = max(len(s) + int(SR * at) for s, at, _ in parts)
    out = np.zeros(n)
    for s, at, g in parts:
        i = int(SR * at)
        out[i:i + len(s)] += s * g
    return out


def ring(f, dur, decay, partials=((1, 1), (2.76, .5), (5.40, .28), (8.93, .12))):
    """Struck metal: inharmonic partials, the high ones die first."""
    x = t(dur)
    out = sum(a * np.sin(2 * np.pi * f * k * x) * np.exp(-decay * (1 + .5 * (k - 1)) * x)
              for k, a in partials if f * k < SR * .45)
    return out * np.minimum(1, x / .0015)


def soft(f, dur, decay, attack=.004):
    """Rounded marimba-like tone."""
    x = t(dur)
    return (np.sin(2 * np.pi * f * x) + .25 * np.sin(2 * np.pi * f * 3.93 * x) * np.exp(-30 * x)) \
        * np.exp(-decay * x) * np.minimum(1, x / attack)


def sweep(a, b, dur, decay):
    x = t(dur)
    f = a * (b / a) ** (x / dur)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-decay * x) * np.minimum(1, x / .004)


def noise(dur, decay, smooth=3):
    x = t(dur)
    n = np.convolve(rng.standard_normal(len(x)), np.ones(smooth) / smooth, 'same')
    return n * np.exp(-decay * x)


def effects():
    sfx('tap', mix((soft(760, .07, 60), 0, 1), (noise(.012, 300), 0, .15)), .45)
    sfx('select', mix((ring(1480, .22, 22), 0, 1), (noise(.02, 220), 0, .2)), .5)
    # Unscrewing: three quick thread ticks that rise in pitch.
    sfx('lift', mix(*[(ring(1900 + 260 * i, .05, 90), i * .035, .5 + .2 * i) for i in range(3)],
                    (sweep(420, 900, .14, 16), 0, .35)), .4)
    # A metal nut seating on the stack: click, body thunk and short ring.
    sfx('land', mix((noise(.018, 260), 0, .5), (soft(210, .13, 34), 0, 1), (ring(1180, .26, 20), .004, .55)), .75)
    sfx('invalid', mix((soft(196, .13, 24), 0, 1), (soft(165, .18, 20), .085, 1)), .5)
    sfx('undo', mix((sweep(980, 480, .17, 13), 0, 1), (ring(1500, .06, 80), .13, .35)), .45)
    sfx('add_bolt', mix((soft(180, .18, 24), 0, .9), (ring(784, .5, 8), .06, .6), (ring(1175, .6, 7), .15, .5)), .6)
    sfx('hint', mix((soft(1047, .35, 11), 0, 1), (soft(1568, .5, 8), .10, .8)), .45)
    sfx('bolt_complete', mix(*[(ring(f, .7, 7), i * .07, .7) for i, f in enumerate((784, 988, 1175, 1568))]), .6)
    chord = [523.25, 659.25, 783.99, 1046.5, 1318.5, 1568]
    sfx('victory', mix(*[(soft(f, 1.2, 4.2), i * .095, 1) for i, f in enumerate(chord)],
                       *[(ring(f * 2, .8, 7), .62, .16) for f in chord[2:]],
                       *[(ring(rng.uniform(2600, 4600), .3, 16), .65 + i * .075, .14) for i in range(8)],
                       *[(soft(f, 1.5, 2.6), .62, .5) for f in (261.6, 392)]), .75)
    sfx('coin', mix((ring(1976, .12, 26), 0, .8), (ring(2637, .42, 11), .07, 1)), .45)
    sfx('build', mix(*[(soft(170 + 25 * i, .1, 36), i * .14, 1) for i in range(3)],
                     *[(noise(.02, 220), i * .14, .5) for i in range(3)],
                     *[(ring(f, .8, 6), .46, .5) for f in (784, 1175, 1568)]), .65)


def music():
    """48 second loop: warm pads, soft bass, and a sparse kalimba melody. Tails
    wrap around, so the end flows into the beginning."""
    bar = 3.0
    chords = [  # Cmaj9, Am9, Fmaj9, G6 ...
        (130.81, (261.63, 329.63, 392.0, 493.88)), (110.0, (261.63, 329.63, 392.0, 440.0)),
        (87.31, (220.0, 261.63, 329.63, 392.0)), (98.0, (246.94, 293.66, 329.63, 392.0)),
        (130.81, (261.63, 329.63, 392.0, 587.33)), (82.41, (246.94, 329.63, 392.0, 493.88)),
        (87.31, (220.0, 261.63, 349.23, 440.0)), (98.0, (246.94, 293.66, 392.0, 440.0)),
    ] * 2
    n = int(SR * bar * len(chords))
    out = np.zeros((n, 2))

    def add(sig, at, gain, pan=.5):
        idx = (np.arange(len(sig)) + int(at * SR)) % n
        np.add.at(out[:, 0], idx, sig * gain * np.sqrt(1 - pan))
        np.add.at(out[:, 1], idx, sig * gain * np.sqrt(pan))

    penta = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5]
    step = 2
    for i, (bass, notes) in enumerate(chords):
        at = i * bar
        x = t(bar * 1.5)
        env = np.sin(np.pi * np.clip(x / (bar * 1.5), 0, 1)) ** 1.2
        for j, f in enumerate(notes):
            for detune, pan in ((.9985, .25), (1.0015, .75)):
                pad = np.sin(2 * np.pi * f * detune * x) + .22 * np.sin(2 * np.pi * 2 * f * detune * x)
                add(pad * env, at, .055, pan)
        add(soft(bass, 2.6, 1.3, .03), at, .34)
        add(soft(bass * 1.5, 1.2, 2.4, .03), at + bar * .5, .14)
        for beat in range(6):
            if rng.random() < (.42 if i % 4 < 3 else .6):
                step = int(np.clip(step + rng.integers(-2, 3), 0, len(penta) - 1))
                pan = rng.uniform(.3, .7)
                note = soft(penta[step], 1.4, 4)
                when = at + beat * bar / 6
                add(note, when, .13, pan)
                add(note, when + bar / 4, .045, 1 - pan)
                add(note, when + bar / 2, .02, pan)
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, 'music.wav')
        write(path, out, .6)
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', path, '-c:a', 'aac', '-b:a', '96k',
                        os.path.join(OUT, 'music.m4a')], check=True)


os.makedirs(OUT, exist_ok=True)
effects()
music()
print('ok')
