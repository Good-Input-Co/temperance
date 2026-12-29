# Third-party icon assets

The action glyphs in `lucide/` are a pinned subset of Lucide
`lucide-static` version 1.46.0. Lucide is licensed under ISC; inherited Feather
icons retain their MIT notice. The complete upstream notice is in
`lucide/LICENSE`. Two more drawings are adapted from
Lucide in code: `qml/BellGlyph.qml`, whose parts are separate so that the clapper
and slash can move, and `qml/EthernetGlyph.qml`, the wired port. Provider,
application and other external identity icons come from their own sources.

Vendored SVG roots set `color="#F8F8FF"` (Ghost White) so Qt resolves the upstream `currentColor` strokes consistently; path geometry is unchanged.

## Colloid status icons

The status icons in `colloid/` (network, volume, microphone, Bluetooth, battery,
weather and the other Plasma status widgets Control Center shows) are copied from the
Colloid icon theme, https://github.com/vinceliuice/Colloid-icon-theme, at commit
`ceac6608ecd0e40025cbc2ebbd32bf0e0f4ebc6a`: its bold panel set, and its regular
set where the bold one has no drawing. `tools/status-glyphs.py` copies them and
paints Colloid's `#363636` Ghost White. The shapes, and the weather's few other
colors, are unchanged. Colloid is
licensed under the GNU General Public License version 3, in
`../../LICENSES/GPL-3.0-only.txt`.

## Good Input's own marks

`suite/` holds marks from Good Input's own window set, not Lucide:
`shuffle-expand` and `shuffle-make-smaller` grow and shrink the calendar. The
set draws a direction as one chevron in a rounded 2.25 line; the same names
mean the same action in every Good Input app.
