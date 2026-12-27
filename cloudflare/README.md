# The relay

The watch and Muse talk only to this service, never to each other. It is one Cloudflare Worker with one D1 database. To put it in your own account, follow [self-host.md](../docs/self-host.md#3-relay-and-watch-face).

- The watch makes a six-digit code that works for ten minutes, and Muse trades it for its own credential. The watch and Muse have separate credentials.
- The database keeps every message and answer. Nothing is deleted by itself. `DELETE /<face>/v1/muse/pair`, with the credential of Muse, deletes one pairing and everything said in it.
- `GET /faces.json` lists the faces, and `GET /<face>/face.json` says what one can do. Both are public and hold nothing personal. They come from `faces.mjs`.
- The first deployment makes a random `PAIRING_SECRET` and stores it in Cloudflare. Do not change it: new pairings may then fail, and the old ones are not revoked by it.
- `wrangler.toml` holds the id of your database after the first deployment.
- A relay that you set up this way is meant for yourself. If you open it to others, you are responsible for their data.
