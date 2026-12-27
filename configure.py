"""Point the watch face and the tool for Muse at your relay, and write what you give to Muse.

  python3 -B configure.py https://RELAY            your own relay, from deploy.py
  python3 -B configure.py https://RELAY/lulu      the same, or a relay that several faces share

Writes the Config.mc of every watch face, WristTools.py and Pair.txt. They hold the address of the relay and stay out
of Git. The tool finds the other faces of the relay by itself.
"""
from hashlib import sha256
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent
PLAIN = dict(encoding='utf-8', newline='\n')  # The same bytes on Windows, or the SHA256 in Pair.txt would be wrong.
sys.path.insert(0, str(ROOT/'backend'))
from build import faces, utf8  # noqa: E402
from wink_muse import FACE  # noqa: E402
from wrist_core import check_face  # noqa: E402
from wrist_pack import assemble  # noqa: E402


def rules():
    """How to talk on the watch: our own notes, then the text that Wrist Core has for every face."""
    text = (ROOT/'cloudflare/muse.md').read_text(encoding='utf-8')
    start = '## Every turn\n'
    if text.count(start) != 1:
        raise SystemExit('Review configure.py: cloudflare/muse.md has other headings now.')
    words = (ROOT/'Words.template').read_text(encoding='utf-8').strip()
    return words+'\n\n'+re.split(r'\n(?=## )', text[text.index(start):])[0].strip()


def muse_tool(address):
    """The tool for Muse on this relay, and the address with which it starts."""
    name = check_face(FACE)['target'].lower()
    url = address.rstrip('/').removesuffix('/'+name)+'/'+name
    if not re.fullmatch(r'https://[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+/'+name, url):
        raise SystemExit('Give the https address of the relay, without a path, a port or credentials.')
    return assemble(dict(url=url, ref=FACE['ref'], face=FACE)), url


def main(address):
    tool, url = muse_tool(address)
    name = url.rpartition('/')[2]
    for face, folder in faces().items():
        place = url.removesuffix(name)+face
        (folder/'source/Config.mc').write_text(f'// The relay this watch talks to.\n(:background) const BASE_URL = "{place}";\n', **PLAIN)
    (ROOT/'WristTools.py').write_text(tool, **PLAIN)
    letter = (ROOT/'Pair.template').read_text(encoding='utf-8')
    for mark, text in (('SHA256', sha256(tool.encode()).hexdigest()), ('FACES', ', '.join(f'`{face}`' for face in faces())), ('RULES', rules()),
                       ('RELAY', url.removesuffix('/'+name))):
        letter = letter.replace('{{'+mark+'}}', text)
    (ROOT/'Pair.txt').write_text(letter, **PLAIN)
    print('Wrote Config.mc, WristTools.py and Pair.txt for', url.removesuffix('/'+name))


if __name__ == '__main__':
    utf8()
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    main(sys.argv[1])
