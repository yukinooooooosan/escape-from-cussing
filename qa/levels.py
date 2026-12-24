"""Check the actual stereo audio of a Godot movie, in dBFS. No synthesis."""
import argparse
import math
import subprocess

import numpy as np

# These times refer to the uncut Dawn route captured by qa/movie.gd.
DAWN = [('title', .2, 2.), ('salon', 2.4, 28), ('lockers', 29, 47),
        ('park', 49, 92), ('cinema', 95, 133), ('tower', 136, 178),
        ('nightmare', 181, 220), ('exit', 223, 241)]


def db(amp):
    return round(20 * math.log10(max(amp, 1e-7)), 1)


def rms(samples):
    return db(float(np.sqrt(np.mean(samples ** 2))))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('movie')
    parser.add_argument('--dawn', action='store_true', help='Report the uncut Dawn route by area.')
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
    if args.dawn:
        assert seconds >= DAWN[-1][-1], 'Dawn analysis needs the complete playthrough'
    for name, a, b in (DAWN if args.dawn else [('all', 0, seconds)]):
        section = data[round(rate * a):round(rate * b)]
        left, right = rms(section[:, 0]), rms(section[:, 1])
        print(name, 'peak', db(float(abs(section).max())), 'rms L/R', left, right)
        if name != 'title':
            assert min(left, right) > -50, f'Unexpected quiet channel in {name}'


if __name__ == '__main__':
    main()
