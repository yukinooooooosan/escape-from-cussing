"""Check every visible line and the Japanese subsets used by the exported game."""
from ast import literal_eval
from collections import Counter
from pathlib import Path
import re

from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / 'game/scripts'


def check():
    inventory = (ROOT / 'DIALOGUE.md').read_text(encoding='utf8')
    dialogue = (SCRIPTS / 'dialogue.gd').read_text(encoding='utf8')
    spoken = literal_eval(re.search(r'const WORDS := (\{.*?\})', dialogue, re.S)[1])
    hints = literal_eval(re.search(r'const HINTS := (\{.*?\})', dialogue, re.S)[1])
    # Both the friend and the pursuer say this. Check the two entries separately.
    entries = Counter(row.split('|')[2].strip() for row in inventory.splitlines()
                      if row.startswith('| ') and row.count('|') == 6 and '秒' in row)
    assert Counter(spoken.values()) == entries, (
        'In-game lines absent in DIALOGUE.md', Counter(spoken.values()) - entries,
        'Unused documented lines', entries - Counter(spoken.values()))
    assert spoken['bye'] == spoken['echo']
    sequence = (SCRIPTS / 'after/sequence.gd').read_text(encoding='utf8')
    ink = re.search(r'const INK\s*:=\s*\{([^}]+)\}', sequence)[1]
    causes = set(re.findall(r'"([^"]+)"\s*:', ink))
    assert causes == hints.keys(), ('Loss titles differ from ink cues', causes ^ hints.keys())
    titles = [title.strip() for title, _ in hints.values()]
    assert all(titles) and len(set(titles)) == len(titles), titles
    for title, hint in hints.values():
        assert '| ' + title + ' | ' + hint + ' |' in inventory, (title, hint)
    visible = []
    for name in ('dialogue.gd', 'cards.gd', 'messages.gd', 'inbox.gd', 'handset.gd', *sorted((SCRIPTS/'encounters').glob('*.gd'))):
        src = (SCRIPTS / name).read_text(encoding='utf8')
        visible.extend(s for s in re.findall(r'"([^"\n]+)"', src) if not s.isascii())
    assert not set(v for v in visible if v not in inventory), [v for v in visible if v not in inventory]
    print(len(spoken), 'story cues,', len(hints), 'loss cards and',
          len(set(visible)), 'distinct Japanese strings match DIALOGUE.md')
    all_text = ''.join(p.read_text(encoding='utf8') for p in SCRIPTS.rglob('*.gd'))
    codes = {ord(c) for c in all_text if ord(c) > 127}
    latin = set(map(ord, 'Escape from Cruising0123456789'))
    for name in ('mincho', 'inscription'):
        with TTFont(ROOT / ('game/ui/' + name + '.otf')) as font:
            cmap = font.getBestCmap()
            missing = sorted(chr(c) for c in codes | latin if cmap.get(c, '.notdef') == '.notdef')
            assert not missing, (name, missing)
            print(name, len(cmap), 'entries covering all', len(codes), 'non-ASCII characters + title')


if __name__ == '__main__':
    check()
