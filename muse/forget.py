"""Delete this wearer's pairing with one watch face and everything said on it from the relay. It cannot be undone.

  python3 -B muse/forget.py yes             Lulu
  python3 -B muse/forget.py yes jolly       Jolly

On your own relay, put this file beside WristTools.py.
"""
import sys
from urllib.error import HTTPError

try:
    import lulu
except ImportError:
    import WristTools as lulu

if sys.argv[1:2] != ['yes'] or len(sys.argv) > 3:
    raise SystemExit(__doc__)
name, known = (sys.argv[2:] or ['lulu'])[0], lulu.entries()
if name not in known:
    raise SystemExit(f'This Muse is not paired with {name}, so there is nothing it may delete.')
client, address = lulu.face_client(known[name]), lulu.ROOT/'faces'/(name+'.json')
if not client.KEY.is_file():
    address.unlink(missing_ok=True)
    raise SystemExit(f'This Muse is not paired with {name}, so there is nothing it may delete.')
try:
    answer = client.call('/pair', 'DELETE')
except HTTPError as error:
    if error.code != 401:
        raise
    client.KEY.unlink()
    address.unlink(missing_ok=True)
    raise SystemExit(f'The relay no longer accepts the pairing with {name}, so nothing could be deleted there. It is removed here.')
if answer != {'deleted': True}:
    raise SystemExit('The relay did not confirm. Nothing was removed here.')
client.KEY.unlink()
address.unlink(missing_ok=True)  # The same face may come back with another relay.
print('Deleted from the relay. Still on this computer:', client.HOME, 'and', lulu.ROOT)
