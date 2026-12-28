# Look

Sizes, colors and icons for the parts only Temperance has. Everything it shares
with the other Good Input apps, such as type, color, spacing and motion, is in
[Itasca](https://github.com/Good-Input-Co/kadunce/blob/main/docs/ITASCA-VISUAL-LANGUAGE.md),
the shared visual language, in the Kadunce repository.

`qml/StatusColors.qml` holds the color values. `qml/KeyFace.qml` draws raised, sunk
and main buttons, each as one flat shade and two thin lines.

Words used here:

| Word | Meaning |
| --- | --- |
| Ghost | Ghost White, `#F8F8FF`, the main text color on a dark style. A light style uses the theme's text color |
| Secondary | The dimmer text color |
| Highlight | The highlight color chosen in the settings |
| Raised, sunk | Raised is something to press. Sunk takes input, such as a level's track |
| Chosen | A raised button drawn one step brighter |

## Status pop-ups

| Part | Look |
| --- | --- |
| Temperance's own pages | 384 px wide, in a window with 12 px corners |
| A widget's page | 384 px and the page's padding |
| Calendar | Sets its own width |
| Side margins | One line, 16 px in, for the title, the content and the header's last button |
| Bottom padding | 24 px on Notifications and Calendar |
| Spacing | 24 px between groups, less inside one |
| Control Center tile | A pill 44 px high, lying flat on the page |
| Inside a tile | From the left: 16 px, an 18 px icon, 12 px, then the text |
| Tile name | 13 px Medium, Ghost |
| Tile state line | 10 px Regular, Secondary. A tile with no state has none |
| Tile that is on | Chosen, with its icon and state line in the Highlight and its name still Ghost |
| Tray group heading | 12 px DemiBold, Secondary, 8 px above its tiles |
| Tray tile name | 12 px, up to two lines |
| Volume and brightness | A sunk pill with a Highlight fill and no knob. Press anywhere on it. The number at the right is 12 px, with figures of even width |
| Button beside a level | A raised circle as high as the level, with a 12 px icon |
| Performance's sliders | A thin sunk track, a Highlight fill and a raised 16 px knob |
| Performance's switches | Plasma's own |
| Header buttons | Gray pills. Back and More are gray circles. Do not disturb is filled with the Highlight while on |

A page is as high as its content, up to the height of the screen. Notification
cards, buttons and Control Center use the calendar's spacing and weights.

## Tooltips

Every tooltip uses the shared size and style (`qml/StatusToolTip.qml`,
`qml/ToolTipWords.qml`), above the bar and inside the pop-up.

- A detail goes under the name, in Regular Secondary.
- A tooltip never repeats words its control already shows in full. That line is
  left out. If no line is left, there is no tooltip.
- A widget that brings its own tooltip keeps it.

## Bar, calendar and history

- The bar's icons are 34 px apart, or 28 px on a slim panel. Each one's touch area
  is the full height of the panel.
- The bell and the wired port are outlines, 21 and 18 px, with a 1.75 px line. An
  outline looks larger than a filled icon of the same size, so they are kept to
  the size of the filled icons beside them.
- In the calendar, the chosen day is drawn as chosen. Today is in the Highlight.
- In the history, what came in during Do Not Disturb has an amber edge and a
  heading.

## Icons

- Temperance's button icons come from Lucide Static 1.46.0, and its status and
  weather icons from Colloid. All are copied into this repository.
- Application and provider icons stay with their sources.
- **Protected marks:** don't replace the animated bell, the weather icon or the
  tray's triangle when other icons change. The bell is Lucide's, redrawn so that
  its clapper and slash can move.

## Behavior

- Each control looks different at rest, hovered, pressed, focused and selected.
- An animation can be interrupted, and follows Plasma's animation setting. The
  clock's change of minute is the exception.
- When space is short, optional information goes before spacing gets tighter.
