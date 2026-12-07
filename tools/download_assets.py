"""Download, resume, verify and optionally extract this repository's game assets."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import tarfile
import time
import urllib.request

ROOT = Path(__file__).resolve().parents[1]

def checksum(path):
    digest = hashlib.sha256()
    with path.open('rb') as source:
        for chunk in iter(lambda: source.read(4 * 1024 * 1024), b''):
            digest.update(chunk)
    return digest.hexdigest()

def fetch(item, directory):
    target = directory / item['file']
    if target.exists():
        if target.stat().st_size == item['bytes'] and checksum(target) == item['sha256']:
            print('Verified existing:', target.name, flush=True)
            return target
        raise RuntimeError('Existing completed file failed verification: ' + str(target))
    partial = target.with_name(target.name + '.part')
    for attempt in range(1, 7):
        try:
            offset = partial.stat().st_size if partial.exists() else 0
            if offset > item['bytes']:
                raise ValueError('Partial file is too large: ' + str(partial))
            if offset < item['bytes']:
                headers = {'User-Agent': 'ice-mir-assets'}
                if offset:
                    headers['Range'] = 'bytes=%d-' % offset
                with urllib.request.urlopen(urllib.request.Request(item['source'], headers=headers), timeout=60) as response:
                    append = bool(offset and response.status == 206)
                    if append and not response.headers.get('Content-Range', '').startswith('bytes %d-' % offset):
                        raise ValueError('Unexpected resume range')
                    with partial.open('ab' if append else 'wb') as output:
                        shutil.copyfileobj(response, output, 1024 * 1024)
            if partial.stat().st_size != item['bytes']:
                raise IOError('Incomplete download; retrying with resume')
            if checksum(partial) != item['sha256']:
                raise ValueError('SHA-256 mismatch; rename the partial file and retry: ' + str(partial))
            partial.replace(target)
            print('Downloaded and verified:', target.name, flush=True)
            return target
        except ValueError:
            raise
        except (OSError, TimeoutError) as error:
            if attempt == 6:
                raise
            print('Retry %d/6: %s' % (attempt, error), flush=True)
            time.sleep(min(2 * attempt, 10))

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--directory', type=Path, default=ROOT / 'downloads')
    parser.add_argument('--extract', action='store_true')
    parser.add_argument('--verify-only', action='store_true', help='Verify six local parts without downloading')
    args = parser.parse_args()
    args.directory.mkdir(parents=True, exist_ok=True)
    manifest = json.loads((ROOT / 'assets-manifest.json').read_text(encoding='utf-8'))
    files = []
    for item in manifest:
        if args.verify_only:
            path = args.directory / item['file']
            if path.stat().st_size != item['bytes'] or checksum(path) != item['sha256']:
                raise ValueError('Verification failed: ' + str(path))
            print('Verified:', path.name, flush=True)
            files.append(path)
        else:
            files.append(fetch(item, args.directory))
    if not args.extract:
        return
    archive = args.directory / 'bx-assets-20261201.tar'
    temporary = archive.with_suffix('.tar.partial')
    with temporary.open('wb') as output:
        for path in files:
            with path.open('rb') as source:
                shutil.copyfileobj(source, output, 8 * 1024 * 1024)
    temporary.replace(archive)
    destination = ROOT / 'www/wwwroot/GameApp2'
    with tarfile.open(archive) as source:
        if not hasattr(tarfile, 'data_filter'):
            raise RuntimeError('Use an updated Python 3.11+ with tarfile.data_filter, or follow docs/INSTALL.md for manual extraction')
        source.extractall(destination, filter='data')
    print('Extracted map/ and res/ into:', destination, flush=True)
    print('On Linux run: chmod -R a+rX "' + str(destination / 'map') + '" "' + str(destination / 'res') + '"')

if __name__ == '__main__':
    main()
