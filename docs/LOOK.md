# Look

Temperance draws with the suite's visual language, Itasca, whose one core sheet
is Kadunce's `docs/ITASCA-VISUAL-LANGUAGE.md`: colour, type, space, shape,
depth, states, motion and icons are set there and not repeated here. This page
names only Temperance's own parts, each a pick from those layers.
`qml/StatusColors.qml` holds the values and `qml/KeyFace.qml` draws raised,
sunk and main faces as one flat shade and two hairlines.

## Status pop-ups

- Every page of the pop-up is 384 px wide, a note with 12 px corners on Piano,
  its bottom padding equal to its sides.
- Control Center tiles are pills 44 px tall, laid flat on the pop-up with no
  tray behind them. Content is left-aligned, 16 px in: an 18 px icon, 12 px
  gap, the name in 13 Medium Ghost and a state line in 10 Regular.
- A tile that is on is a chosen key: its icon and state line take the
  Highlight, its name stays Ghost. Off, the state line is Secondary; a tile
  with no state shows no line.
- The tray's groups are headed in 12 DemiBold Secondary, 8 px above their
  tiles and 24 px between groups; tile names are 12 and may wrap to two
  lines. The window fits its tiles.
- Levels (volume, brightness) are a sunk track with a raised knob and a
  Highlight fill; the reading at the right end is 12 with even-width
  figures. Each level's settings button beside it is a raised circle as tall
  as the level, with a 12 px glyph. A switch is the same: sunk track, raised
  knob, Highlight when on.

## Tooltips

Every name shown over a control is the core sheet's one tooltip
(`qml/StatusToolTip.qml`, `qml/ToolTipWords.qml`), above the bar and inside the
pop-up alike. A tile with a name and a detail puts the detail under the name in
Regular Secondary. A tooltip never repeats words its control already shows
whole: such a line is left out, and with none left there is no tooltip. A
widget that brings a tooltip of its own keeps it.

## Rail and calendar

- The rail's icons sit close as one group, set 34 px apart (28 on a slim panel), and take the full
  panel height as their touch target.
- In the calendar the chosen day is a chosen key; today is marked in the
  Highlight.
- In the notification history, what came in during Do Not Disturb is edged in
  the yellow signal, with its word beside it.

## Protected marks

The animated Bell (Lucide's bell, redrawn for its clapper and slash) and the
Weather glyph keep their own drawing.
