"""Check the actual stereo audio of a Godot movie, in dBFS. No synthesis."""
import argparse
import math
import subprocess

import numpy as np

# Times for the default, uncut qa/movie.gd run at 30 fps.
ROUTE = [('title', .2, 1.80), ('bar', 2.30, 19.50), ('street', 21, 45),
         ('park', 46.55, 94.1), ('stall', 96.5, 108.9), ('cinema', 111, 154.3),
         ('hotel', 155, 173.6), ('salon', 175, 197), ('station', 198.4, 210),
         ('train', 214.5, 223.0), ('home', 228, 242), ('black', 247, 252),
         ('chase', 253, 268.3), ('light', 269, 280.7)]


def db(amp):
    return round(20 * math.log10(max(amp, 1e-7)), 1)


def rms(samples):
    return db(float(np.sqrt(np.mean(samples ** 2))))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('movie')
    parser.add_argument('--whole', action='store_true', help='Report the uncut default playthrough by area.')
    args = parser.parse_args()
    rate = 48000
    raw = subprocess.check_output(['ffmpeg', '-v', 'error', '-i', args.movie,
                                  '-map', '0:a:0', '-ac', '2', '-ar', str(rate),
                                  '-f', 'f32le', 'pipe:1'])
    data = np.frombuffer(raw, dtype='<f4').reshape(-1, 2)
    seconds = len(data) / rate
    assert seconds > 0 and np.isfinite(data).all(), 'No audio or invalid samples'
    peak = float(np.abs(data).max())
    print('length', round(seconds, 3), 'peak', db(peak), 'dBFS')
    assert peak < 1., 'Full scale reached'
    if args.whole:
        assert seconds >= ROUTE[-1][-1], 'Route analysis needs the complete playthrough'
    for name, a, b in (ROUTE if args.whole else [('all', 0, seconds)]):
        section = data[round(rate * a):round(rate * b)]
        left, right = rms(section[:, 0]), rms(section[:, 1])
        print(name, 'peak', db(float(abs(section).max())), 'rms L/R', left, right)
        if name not in ['title', 'light', 'black']:
            assert min(left, right) > -50, f'Unexpected quiet channel in {name}'
        if name in ['light', 'black']:
            assert min(left, right) > -72, f'No steps or breathing in {name}'


if __name__ == '__main__':
    main()
