# HaikuDVR 1.0.55

## Fixed
- **Play in the web interface works for recordings with a `&`, `,` or `'` in the name.** The web page sends the file name percent-encoded, and the server looked for the encoded name instead of the real one, so it answered "not found" and the page did nothing (a recording such as "Rock & Roll Hall of Fame" would not start, while the same recording streamed from a media player through DLNA). The server now decodes the name, and the stream address in the playlist it sends is encoded too.

## Packages
- `HaikuDVR-1.0.55-1-x86_64.hpkg` for 64-bit Haiku and RenkuOS.
- `HaikuDVR-1.0.55-1-x86_gcc2.hpkg` for 32-bit Haiku (gcc 2 / hybrid).

## Install
Install `HaikuDVR-1.0.55-1-x86_64.hpkg` on 64-bit Haiku, or `HaikuDVR-1.0.55-1-x86_gcc2.hpkg` on 32-bit Haiku, for the whole system.
