"""Start a watch face with a character of your own, beside Jolly and Lulu.

  python3 new_face.py Cactus

Makes cactus/watchface/ and adds Cactus to cloudflare/faces.mjs, so that the build, the relay and the tool for Muse
know it. It builds as it is and shows a round blob. What to change then is in docs/new-face.md.
"""
import json
from pathlib import Path
import re
from shutil import copy
import sys
from uuid import uuid4

import build

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT/'backend'))
from wrist_core import check_face  # noqa: E402

FACES = ROOT/'cloudflare/faces.mjs'
START = 'export const faces='
SHARED = ('Qr.mc', 'Seal.mc', 'Sync.mc', 'WristController.mc', 'WristInteraction.mc', 'WristText.mc', 'Config.mc.example')
MANIFEST = '''<iq:manifest xmlns:iq="http://www.garmin.com/xml/connectiq" version="3">
  <iq:application id="{id}" type="watchface" name="@Strings.AppName" entry="FaceApp" launcherIcon="@Drawables.Icon" minApiLevel="5.1.0" version="0.1.0">
    <iq:products>
{products}
    </iq:products>
    <iq:permissions><iq:uses-permission id="Background"/><iq:uses-permission id="Communications"/><iq:uses-permission id="ComplicationSubscriber"/></iq:permissions>
    <iq:languages><iq:language>eng</iq:language><iq:language>zht</iq:language><iq:language>zhs</iq:language></iq:languages>
    <iq:barrels/>
  </iq:application>
</iq:manifest>
'''


def describe(name):
    """What Muse may ask of the character in starter/Face.mc. Muse sees only these words, never the picture."""
    return dict(target=name, ref=name.lower()+'-main', label=name, moods=True, text=20, choice=3, replies=True, more=90, hold=8,
                actions=dict(sit='Sits and blinks now and then. The everyday pose.', wave='Waves hello.',
                             tilt='Rocks from side to side and looks around.', jump='Jumps for joy.',
                             nap='Closes its eyes and naps.', walk='Walks to one side and comes back.'),
                gestures=dict(greet=dict(action='wave'), tease=dict(action='tilt'), celebrate=dict(action='jump'),
                              relax=dict(action='nap'), leave=dict(action='walk')))


def main(name):
    if not re.fullmatch('[A-Z][a-z]{1,23}', name):
        raise SystemExit('Give one name in plain letters that starts with a capital, such as Cactus.')
    key, rows = name.lower(), json.loads(FACES.read_text(encoding='utf-8').removeprefix(START))
    home = ROOT/key/'watchface'
    if key in rows or (ROOT/key).exists():
        raise SystemExit(f'{key} is taken here. Choose another name.')
    face = check_face(describe(name))
    source, resources = home/'source', home/'resources'
    source.mkdir(parents=True)
    for file in SHARED:
        copy(ROOT/'watchface/source'/file, source)
    for folder in ('resources', 'resources-zhs', 'resources-zht'):
        (home/folder).mkdir()
        copy(ROOT/'watchface'/folder/'wrist-strings.xml', home/folder)
    copy(ROOT/'watchface/resources/wrist-properties.xml', resources)
    copy(ROOT/'watchface/monkey.jungle', home)
    copy(ROOT/'starter/Face.mc', source)
    copy(ROOT/'starter/icon.png', resources)
    text = dict(encoding='utf-8', newline='\n')
    (resources/'strings.xml').write_text(f'<strings>\n  <string id="AppName">{name}</string>\n</strings>\n', **text)
    (resources/'drawables.xml').write_text('<drawables>\n  <bitmap id="Icon" filename="icon.png"/>\n</drawables>\n', **text)
    products = '\n'.join(f'      <iq:product id="{device}"/>' for device in build.devices('jolly'))
    (home/'manifest.xml').write_text(MANIFEST.format(id=uuid4().hex, products=products), **text)
    rows[key] = dict(ref=face['ref'], face=face)
    FACES.write_text(START+json.dumps(rows, ensure_ascii=False, indent=1)+'\n', **text)
    print(f'{name} is in {key}/watchface/. Next: docs/new-face.md')


if __name__ == '__main__':
    build.utf8()
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    main(sys.argv[1])
