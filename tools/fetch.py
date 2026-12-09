"""Fetch Capital (Moore-Aveling translation, public domain) as EPUB into sources/ and print SHA-256.

    python tools/fetch.py

Anna's Archive (annas-archive.gl, record md5:23c35f28c495e67fb31527c69e0df5f2, "The Capital:
All 3 Volumes", e-artnow 2018) and Mobilism both answer 403 to non-browser clients, so the
identical Moore-Aveling/Engels text is taken from the Marxists Internet Archive, which hosts
the same translation. See SOURCES.md. Sources are git-ignored; re-running is idempotent.
"""
import hashlib
import io
import pathlib
import urllib.request
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE = 'https://www.marxists.org/archive/marx/works/download/epub/'
FILES = {'capital-v1.epub': 'Capital Volume I (1867)', 'capital-v3.epub': 'Capital Volume III (1894)'}
EXPECTED_SHA256 = {
    'capital-v1.epub': '4e66772a11620e7db6579855ebe8744f1f15d601e271102b9b04879760746b5b',
    'capital-v3.epub': '72143083af90fa38c81db5d40eca9a3f3b49db7ea46cf32794546a9177a50dd2',
}


def main():
    dest = ROOT / 'sources'
    dest.mkdir(exist_ok=True)
    lines = []
    for name, label in FILES.items():
        path = dest / name
        req = urllib.request.Request(BASE + name, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
        if not zipfile.is_zipfile(io.BytesIO(data)):
            raise SystemExit(f'{name}: download is not an EPUB (zip): {len(data)} bytes')
        digest = hashlib.sha256(data).hexdigest()
        if digest != EXPECTED_SHA256[name]:
            raise SystemExit(f'{name}: SHA-256 {digest} != pinned {EXPECTED_SHA256[name]}; not writing')
        path.write_bytes(data)
        lines.append(f'{digest}  sources/{name}  ({label}, {len(data)} bytes)')
        print(lines[-1])
    (dest / 'SHA256SUMS.txt').write_text('\n'.join(lines) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
