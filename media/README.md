# Sett brand assets

The mark is a badger sett in cross-section: two tunnel mouths on the surface, joined underground through a den. Two devices, one tunnel dug straight between them, no server in the way. Amber means exactly one thing: the live tunnel.

| File | Authored or generated | How |
| --- | --- | --- |
| `icon.svg` | authored | the mark on its plate (rx 56 of 256) |
| `card.src.svg` | authored | 1280x640 social card, live text in Young Serif |
| `card.svg` | generated | `usvg` outlines the text, so rendering needs no font |
| `preview.png` | generated | README header, repo social preview |
| `icon.png`, `fastlane/.../images/icon.png` | generated | 512 px icon for listings |
| `app/src/main/res/drawable/ic_launcher_*.xml` | authored | adaptive icon layers, same path data as `icon.svg` |
| `fonts/YoungSerif-Regular.ttf`, `fonts/OFL.txt` | vendored | SIL OFL 1.1, outlining permitted |

Rebuild: `nix shell nixpkgs#resvg -c ./media/build.sh` (also needs ImageMagick). It fails first if the mark's path data in any copy drifts from `icon.svg`.

## Easy to undo by mistake

- **The plate is part of the mark.** Sky above, earth below: without the ground the tunnel reads as a letter U, a magnet or a handbag handle. Every tried variant with a free-standing earth shape read as a bag.
- **The two mouths sit at different heights and the den is off-centre.** A symmetric version reads as a smile or a pendant.
- **The tunnel is clipped to the earth**, so it opens exactly at the horizon; the mouths are where amber meets sky, with no separate hole shapes (they read as eyes).
- **Android maps the 256 box onto the 72 dp visible area** (`scale 0.28125`, `translate 18`), matching `icon.svg`'s framing; the background layer overscans to -40..300 so masks never show an edge.
- **The monochrome (themed) icon is the tunnel and den only.** Without the horizon it reads as a hook; accepted, since the themed icon is a single tint.

## Dropped directions

- Badger blaze: reads as a skunk, and as a mascot.
- A single lit arch: the generic tunnel or VPN icon, and it loses the mesh.
- A ring of entrances meeting in a centre: a network graph, mush at small sizes.

## Known gaps

- At 16 px the mark is an amber hook on dark earth. Launcher sizes (48 px and up) read as a burrow.
- The status-bar notification icon comes from tunnetio/core's library (Android's padlock) and is not themable from the app yet.
