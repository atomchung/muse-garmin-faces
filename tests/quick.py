"""Check in seconds what a change to the guides or the faces breaks most often. Needs only Python.

  python3 tests/quick.py

Links, the list of watches, the three languages of the README, the words on the watch in every language, what the
faces say about themselves, and whether the generated files are up to date. Writes nothing.
"""
import json
from pathlib import Path
import re
import sys
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
READMES = ('README.md', 'README.zh-CN.md', 'README.zh-TW.md')
FILE = re.compile(r'\[([A-Z]+)-(\w+)\.prg\]\((\S+?)\)')
faults = []


def read(name):
    return (ROOT/name).read_text(encoding='utf-8')


def want(ok, fault):
    if not ok:
        faults.append(fault)


def prose(text):
    return re.sub(r'^```.*?^```', '', text, flags=re.M | re.S)


def anchors(text):
    """The places in a page that a link can name, as GitHub makes them from the headings."""
    heads = re.findall(r'^#+ (.+)$', prose(text), re.M)
    return {re.sub(r'[^\w\- ]', '', head.lower()).replace(' ', '-') for head in heads} | set(re.findall(r'<a name="([^"]+)"', text))


def links(pages):
    for page in pages:
        text = prose(page.read_text(encoding='utf-8'))
        for link in re.findall(r'\]\(([^)\s]+)\)', text)+re.findall(r'src="([^"]+)"', text):
            if re.match(r'[a-z]+:', link):
                continue
            place, _, spot = unquote(link).partition('#')
            target = (page.parent/place).resolve() if place else page
            here = page.relative_to(ROOT)
            if not target.exists():
                want(False, f'{here} links to {link}, which is not there')
            elif spot:
                want(spot in anchors(target.read_text(encoding='utf-8')), f'{here} links to {link}, and that page has no such heading')


def watches(build):
    """Every file that a release makes is in the list, once, and nothing else is."""
    rows = [line for line in read('docs/watches.md').splitlines() if line.startswith('| ') and '`' in line]
    listed = [(face.lower(), device) for row in rows for face, device, _ in FILE.findall(row)]
    made = [(face, device) for face in ('jolly', 'lulu') for device in build.devices(face)]
    want(sorted(listed) == sorted(made), f'docs/watches.md differs from the manifests: {sorted(set(listed) ^ set(made))}')
    for row in rows:
        device = re.search(r'`(\w+)`', row)[1]
        for face, named, link in FILE.findall(row):
            want(named == device and link.endswith(f'/{face}-{device}.prg'), f'docs/watches.md has a wrong file for {device}')
    return {face: sum(name == face for name, _ in made) for face in ('jolly', 'lulu')}


def readmes(build, counts):
    """The same facts and the same shape in every language."""
    def shape(text):
        targets = [link for link in re.findall(r'\]\(([^)\s]+)\)', text) if not link.startswith('README')]
        return dict(headings=[len(head) for head in re.findall(r'^(#+) ', prose(text), re.M)], links=targets, rows=text.count('\n|'),
                    points=len(re.findall(r'^(?:- |\d\. )', text, re.M)), blocks=text.count('```'))
    first = shape(read(READMES[0]))
    for name in READMES:
        text = read(name)
        for part, value in shape(text).items():
            want(value == first[part], f'{name} and {READMES[0]} differ in their {part}')
        for face in ('jolly', 'lulu'):
            version = re.search(r'<iq:application [^>]*version="([^"]+)"', (build.faces()[face]/'manifest.xml').read_text(encoding='utf-8'))[1]
            want(version in text, f'{name} does not say {version}, the version of {face}')
            want(re.search(rf'\b{counts[face]}\b', text), f'{name} does not say that {face} has {counts[face]} files')
        for other in READMES:
            want(other == name or f']({other})' in text, f'{name} does not link to {other}')


def words(build):
    """Each face says the same things in every language that it claims."""
    for face, home in build.faces().items():
        claimed = set(re.findall(r'<iq:language>(\w+)<', (home/'manifest.xml').read_text(encoding='utf-8')))
        there = {'eng'} | {folder.name.removeprefix('resources-') for folder in home.glob('resources-???')}
        want(claimed == there, f'{face} claims the languages {sorted(claimed)} and has {sorted(there)}')
        ids = {folder.name: re.findall(r'<string id="(\w+)"', (folder/'wrist-strings.xml').read_text(encoding='utf-8'))
               for folder in [home/'resources', *home.glob('resources-???')]}
        want(len({tuple(sorted(names)) for names in ids.values()}) == 1, f'{face} does not have the same lines in every language')


def abilities(build, check_face, describe):
    """What Muse is told is what the tool accepts, and what a face made from starter/ draws."""
    for face, row in json.loads(read('cloudflare/faces.mjs').removeprefix('export const faces=')).items():
        try:
            check_face(row['face'])
        except ValueError:
            want(False, f'cloudflare/faces.mjs: the tool for Muse refuses the entry {face}')
            continue
        want(row['ref'] == row['face']['ref'] and face == row['face']['target'].lower(), f'cloudflare/faces.mjs: ref or name of {face} differ')
        source = build.faces()[face]/'source/Face.mc'
        if source.is_file():
            character(face, source.read_text(encoding='utf-8'), row['face'])
    text = read('starter/Face.mc')
    character('starter', text, describe('Starter'))
    want('const PREVIEW=false;' in text, 'starter/Face.mc: PREVIEW is on')


def character(face, text, told):
    """The names in Face.mc are the ones that Muse is told. The watch shows the everyday pose for any other name."""
    drawn = re.findall(r'"(\w+)"', re.search(r'const ACTIONS=\[(.*?)\]', text, re.S)[1])
    want(drawn == list(told['actions']), f'{face}: ACTIONS in Face.mc and actions in faces.mjs differ')
    played = dict(re.findall(r'"(\w+)"=>"(\w+)"', re.search(r'const GESTURES=\{(.*?)\}', text, re.S)[1]))
    want(played == {name: g['action'] for name, g in told['gestures'].items()}, f'{face}: GESTURES in Face.mc and gestures in faces.mjs differ')
    for name in re.findall(r'(?:action\.equals|play)\("(\w+)"\)', text):
        want(name in drawn, f'{face}: Face.mc names the action {name}, which is not in ACTIONS')


def generated(release, assemble, home):
    tool = read('muse/lulu.py')
    address = re.search(r'"url": "(https://[^"]+)"', tool)[1]
    want(tool == assemble(dict(url=address, ref=home['ref'], face=home)), 'muse/lulu.py is not what backend/ makes now: run release.py')
    want(read('SKILL.md') == release.skill(), 'SKILL.md is not what its templates make now: run release.py')


def main():
    sys.path[:0] = [str(ROOT), str(ROOT/'backend')]
    import build
    import release
    from new_face import describe
    from wink_muse import FACE
    from wrist_core import check_face
    from wrist_pack import assemble
    links([*ROOT.glob('*.md'), *(ROOT/'docs').glob('*.md'), ROOT/'cloudflare/README.md'])
    readmes(build, watches(build))
    words(build)
    abilities(build, check_face, describe)
    generated(release, assemble, FACE)
    if faults:
        raise SystemExit('\n'.join(faults))
    print('ok  guides, watches, languages and generated files')


if __name__ == '__main__':
    if not sys.flags.utf8_mode:  # wrist_pack reads its parts in the encoding of the system.
        import subprocess
        raise SystemExit(subprocess.run([sys.executable, '-X', 'utf8', '-B', *sys.argv]).returncode)
    main()
