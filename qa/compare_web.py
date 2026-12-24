"""Compare two local Godot 4.8 release builds of this game.

The packed scene's sole node has no assigned node ID in main.tscn.
Export therefore allocates a local ID. A previous Godot import can also
retain UIDs for backgrounds now loaded by file path in Keep mode.
Only those fields, the order of the UID cache, and the resulting HTML
size field are allowed to vary. Never modify either input.
"""
import argparse
from pathlib import Path
import re
import struct

FILES = ('index.js', 'index.wasm', 'index.html', 'index.pck',
         'index.apple-touch-icon.png', 'index.icon.png', 'index.png',
         'index.audio.position.worklet.js', 'index.audio.worklet.js')
CACHE = '.godot/uid_cache.bin'


def require(ok, description):
    if not ok:
        raise ValueError(description)


def read_pack(path):
    data = path.read_bytes()
    # Godot 4.8, version 4 unencrypted PCK, relative file offsets.
    require(data[:4] == b'GDPC' and struct.unpack_from('<5I', data, 4) == (4, 4, 8, 0, 2),
            'This check expects a Godot 4.8 Web pack')
    base, directory = struct.unpack_from('<QQ', data, 24)
    count, = struct.unpack_from('<I', data, directory)
    i = directory + 4
    files = {}
    for _ in range(count):
        length, = struct.unpack_from('<I', data, i)
        i += 4
        name = data[i:i + length].rstrip(b'\0').decode()
        i += length
        offset, size, flags = struct.unpack_from('<QQ16xI', data, i)
        i += 36
        require(name and name not in files and not flags and base + offset + size <= directory,
                'Invalid pack entry ' + name)
        files[name] = data[base + offset:base + offset + size]
    return files


def uid_cache(data):
    count, = struct.unpack_from('<I', data)
    start = 4
    entries = {}
    for _ in range(count):
        uid, size = struct.unpack_from('<QI', data, start)
        start += 12
        name = data[start:start + size].decode()
        start += size
        require(name not in entries, 'Duplicate path ' + name)
        entries[name] = uid
    require(start == len(data), 'Unexpected cache structure')
    return entries


def scene(data):
    # One packed int32 array containing the root's ID.
    tag = b'node_ids\0' + struct.pack('<II', 32, 1)
    require(data.count(tag) == 1 and b'AfterHours\0' in data, 'Unexpected main scene')
    start = data.index(tag) + len(tag)
    return data[:start] + bytes(4) + data[start + 4:]


def compare_packs(a, b):
    require(a.keys() == b.keys(), 'Pack entries differ ' + str(sorted(a.keys() ^ b.keys())))
    equal = sum(a[key] == b[key] for key in a)
    print('Pack files:', len(a), 'byte-identical:', equal)
    print('Scripts:', sum(p.endswith('.gdc') for p in a),
          'WebP:', sum(p.endswith('.webp') for p in a))
    for key in sorted(a):
        if a[key] == b[key]:
            continue
        if key == CACHE:
            left, right = uid_cache(a[key]), uid_cache(b[key])
            changed = sorted(k for k in left.keys() | right.keys() if left.get(k) != right.get(k))
            # The raw WebPs themselves must be present and byte-identical.
            for name in changed:
                require(re.fullmatch(r'res://art/back/[a-z_]+\.webp', name)
                        and name[6:] in a and (name in left) != (name in right),
                        'Unexpected UID difference ' + name)
            print('UID cache entries for path-loaded backgrounds:', len(changed))
            if changed:
                print(' '.join(n.rsplit('/', 1)[1] for n in changed))
        elif key.startswith('.godot/exported/') and key.endswith('-main.scn'):
            require(scene(a[key]) == scene(b[key]), 'Scene data changed')
            print('Only the generated root node ID differs in main.scn')
        else:
            raise ValueError('File changed ' + key)


def page(folder):
    size = (folder/'index.pck').stat().st_size
    raw = (folder/'index.html').read_bytes()
    marker = f'"index.pck":{size},'.encode()
    require(raw.count(marker) == 1, 'Pack size not declared correctly')
    return raw.replace(marker, b'"index.pck":SIZE,')


def compare(a, b):
    for name in FILES:
        if name == 'index.pck':
            continue
        if name == 'index.html':
            require(page(a) == page(b), 'HTML changed')
        else:
            require((a/name).read_bytes() == (b/name).read_bytes(), 'File changed ' + name)
    print('Web files outside PCK match after validating the declared pack sizes.')
    compare_packs(read_pack(a/'index.pck'), read_pack(b/'index.pck'))
    print('PASS')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('original', type=Path)
    parser.add_argument('rebuilt', type=Path)
    args = parser.parse_args()
    compare(args.original, args.rebuilt)
