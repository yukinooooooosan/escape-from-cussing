"""Build the game assets in a new temporary workspace and compare to the shipped files.

Only the generation scripts and GDScript font corpus are copied. No existing
images, fonts or sound clips are used as intermediate inputs.
"""
from collections import Counter
from pathlib import Path
import argparse
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
TYPES = ('.otf', '.png', '.webp', '.wav', '.ogg')


def media(folder):
    return {p.relative_to(folder) for p in folder.rglob('*')
            if p.is_file() and p.suffix in TYPES and '.godot' not in p.parts}


def content(p):
    if p.suffix == '.ogg':
        # Vorbis pages have random stream serials. Compare the decoded audio.
        return subprocess.check_output(['ffmpeg', '-loglevel', 'error', '-i', p,
                                        '-vn', '-c:a', 'pcm_f32le', '-f', 'f32le', 'pipe:1'])
    return p.read_bytes()


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('originals', type=Path, help='Extracted Hatten-originals folder')
    ap.add_argument('--fonts', type=Path, default=Path('/usr/share/fonts/opentype/noto'))
    a = ap.parse_args()
    expected = ROOT/'game'
    with tempfile.TemporaryDirectory(prefix='cruising-materials-') as tmp:
        folder = Path(tmp)
        test = folder/'game'
        shutil.copytree(ROOT/'tools', folder/'tools', ignore=shutil.ignore_patterns('__pycache__'))
        shutil.copytree(expected/'scripts', test/'scripts')
        assert not media(test)
        subprocess.run([sys.executable, 'tools/rebuild.py', a.originals.resolve(),
                        '--fonts', a.fonts.resolve()], cwd=folder, check=True)
        original, regenerated = media(expected), media(test)
        if original != regenerated:
            raise AssertionError(('missing', sorted(original-regenerated),
                                  'extra', sorted(regenerated-original)))
        mismatched = [str(p) for p in sorted(original) if content(expected/p) != content(test/p)]
        if mismatched:
            raise AssertionError(('different contents', mismatched))
        print('Reproduced from empty folders:', len(original), 'files')
        for ext, count in sorted(Counter(p.suffix for p in original).items()):
            print(ext, count, 'PCM identical' if ext == '.ogg' else 'byte identical')


if __name__ == '__main__':
    main()
