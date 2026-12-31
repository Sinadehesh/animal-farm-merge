#!/usr/bin/env python3
"""Join Opal downloads locally. Usage: python3 restore.py [android|linux|source|gallery]"""
import argparse
import hashlib
from pathlib import Path
import tempfile

ROOT = Path(__file__).resolve().parent
BASE = 'Merge-Keeper-Bloom-Opal'
FILES = {'android': BASE + '.apk', 'linux': BASE + '-Linux.zip',
         'source': BASE + '-Source.zip', 'gallery': BASE + '-Gallery.html'}

def copy_and_hash(src, dst=None):
    digest = hashlib.sha256()
    for path in src:
        with path.open('rb') as handle:
            for block in iter(lambda: handle.read(1024 * 1024), b''):
                digest.update(block)
                if dst is not None:
                    dst.write(block)
    return digest.hexdigest()

def restore(name, expected):
    target = ROOT / name
    if target.exists():
        if copy_and_hash([target]) != expected:
            raise SystemExit(f'Checksum failed for {target}. Move it aside before retrying.')
        print('Verified', name)
        return
    parts = sorted((ROOT / 'parts').glob(name + '.[0-9][0-9][0-9]'))
    if not parts:
        raise SystemExit(f'Missing {name}. Download the complete Opal folder.')
    with tempfile.TemporaryDirectory(dir=ROOT) as folder:
        joined = Path(folder) / name
        with joined.open('wb') as output:
            if copy_and_hash(parts, output) != expected:
                raise SystemExit(f'Incomplete or damaged parts for {name}. Check the download.')
        joined.rename(target)
    print('Restored and verified', name)

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('target', nargs='?', choices=['all', *FILES], default='all')
    choice = parser.parse_args().target
    records = (ROOT / 'SHA256SUMS').read_text(encoding='ascii').splitlines()
    checksums = {name: digest for digest, name in (line.split('  ', 1) for line in records)}
    for filename in (checksums if choice == 'all' else [FILES[choice]]):
        if Path(filename).name != filename or not filename.startswith(BASE):
            raise SystemExit('Invalid filename in SHA256SUMS')
        restore(filename, checksums[filename])
