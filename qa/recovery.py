"""Compare the 16 replayed browser frames with the independent native gallery."""
import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[1]
REASONS = ('bench', 'gaze', 'late', 'early', 'row', 'room', 'glass', 'hands')


def load(filename):
    with Image.open(filename) as image:
        return image.convert('L').resize((320, 180))


def validate(gallery, output):
    count = 0
    for prefix, bounds, limit in [('lost', (67, 54, 253, 108), 20.0),
                                  ('retry', (0, 0, 320, 180), 21.0)]:
        known = {why: load(gallery / f'{prefix}_{why}.jpg').crop(bounds)
                 for why in REASONS}
        for reason in REASONS:
            stem = f'{prefix}_{reason}'
            actual = load(output / (stem + '.png')).crop(bounds)
            # The two toilet failures deliberately return to the same checkpoint.
            correct = {reason}
            if prefix == 'retry' and reason in ('early', 'late'):
                correct = {'early', 'late'}
            scores = {name: ImageStat.Stat(ImageChops.difference(actual, im)).mean[0]
                      for name, im in known.items()}
            nearest = min(scores, key=scores.get)
            alternative = min(value for why, value in scores.items() if why not in correct)
            print('%-14s expected %5.2f nearest different %5.2f' %
                  (stem, scores[reason], alternative))
            assert nearest in correct and scores[reason] < limit, scores
            count += 1
    print(count, 'failure/retry frames match the expected scene groups.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('frames', type=Path)
    parser.add_argument('--gallery', type=Path, default=ROOT/'outputs/gallery')
    args = parser.parse_args()
    validate(args.gallery, args.frames)
