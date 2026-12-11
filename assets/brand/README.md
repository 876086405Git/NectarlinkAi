# The Weavela mark

The Waggle Dance: two loops, the phone and the PC, around a drop of nectar,
tilted like the run of a honeybee's waggle dance, which is how bees tell each
other where to find nectar.

| File | What it is |
|---|---|
| `icon-master.png` | The single source the launcher PNGs are cut from (1024 × 1024) |
| `icon-mono.svg` | The mark alone in white, for one-color uses (notifications, themed icons) |

The apps draw the mark themselves from the same geometry:
`desktop/app/src/mark.rs` (the Windows icon, tray and notifications at every
size) and `android/app/src/main/res/drawable/ic_launcher_*.xml` and
`ic_notification.xml`.

Colors (Honey palette, `docs/design/tokens.json`): tile `#2C1600`, glow
`#693C00`, phone loop `#FFF8F3`, PC loop `#FFDDB8`, nectar and rim `#FFB95F`.

The name and the mark are covered by the [trademark policy](../../TRADEMARKS.md).
