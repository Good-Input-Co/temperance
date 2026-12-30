# Panels

How other programs talk to Temperance over D-Bus, and how Temperance fits the
panel it's in. `ARCHITECTURE.md` covers how the rest works.

## D-Bus interfaces

All of these are on the session bus, and all are optional. Without them, or with a
reply it can't read, Temperance works as on any panel.

| What it's for | Service | Path | Interface | Who provides it |
| --- | --- | --- | --- | --- |
| [Clock width](#clock-extent) | `co.goodinput.ContextBar` | `/ContextBar` | `co.goodinput.ContextBar` | A bar that draws its own clock |
| [Keep awake](#keep-awake) | `co.goodinput.Temperance` | `/KeepAwake` | `co.goodinput.Temperance.KeepAwake` | Temperance |
| [Control Center](#control-centers-door) | `co.goodinput.Temperance` | `/ControlCenter` | `co.goodinput.Temperance.ControlCenter` | Temperance |
| [Do Not Disturb](#split-rocks-core) | `io.github.carlsonjm.splitrock.Core` | `/Core` | `io.github.carlsonjm.SplitRock.Core` | Split Rock, which looks after the computer |

Display names, such as `eDP-1`, are the ones the system uses. An empty name means
the first bar, unless a table says otherwise.

### Clock extent

How wide Temperance may be beside a clock it didn't draw. Normally Temperance
measures to the next widget. A bar that draws its own clock has no clock widget to
measure to, so the bar says how much room is left.

| Member | What it does |
| --- | --- |
| `clockExtent(s outputName) → s` | Returns the clock's position on that display, as compact UTF-8 JSON |
| `clockExtentChanged(s outputName)` | Signal, sent when that changes |

```json
{"schema":"co.goodinput.shuffle.clock-extent","version":1,"output":"eDP-1","presenting":true,"bar":{"height":24},"clock":{"left":1240,"right":1292,"center":1266},"available":{"left":1224,"right":612}}
```

Positions are in the display's logical pixels, with x counted from its left edge.
`available.right` is the width from the clock's right edge, with the bar's 16 px
gap, to the display's right edge.

Temperance never polls. It asks without waiting for the answer:

- when it starts, naming the display its window is on
- when the signal names that display, or none
- when its window moves to another display
- when the service appears

Temperance uses `available.right` as its width if the reply has this schema,
version 1 and `presenting` set to true. Its own right margin is inside that width.
On any other reply, on an error, or when the service goes away, it measures to the
next widget again (`ARCHITECTURE.md` § Width). A fixed width stays fixed.

The code is in `src/clockextent.h`.

### Keep awake

Turn Keep awake on or off from another program, as Tettegouche's Search does.
It's one switch, shared by every Status Bar.

| Member | What it does |
| --- | --- |
| `Active() → b` | Whether Keep awake is on |
| `Until() → s` | When it ends, as ISO 8601. Empty when it's off or lasts until sign-out |
| `Set(b active, s until) → b` | Turns it on or off. An empty `until` means until sign-out. Returns false and changes nothing if `until` isn't a time in the future |
| `Changed(b active, s until)` | Signal, sent on every change |

An end time shows under the switch's name, such as "Until 5:00 PM". Tapping the
switch turns it off as usual.

The code is in `src/keepawake.h`.

### Control Center's door

Open or close Control Center from another program, as Shuffle's tour does.

| Member | What it does |
| --- | --- |
| `Shown() → b` | Whether Control Center is open on any bar |
| `Toggle(s output)` | Does the same as tapping the icons at the end of that display's bar |
| `VolumePlace() → as` | The volume level's x, y, width and height on the desktop. Empty while Control Center is closed |
| `Changed(b shown)` | Signal, sent on every open and close |

The code is in `src/controlcenterdoor.h`.

### The weather's door

Other programs show the temperature the bar reads as they reach Keep awake: at
`/Weather`, interface `co.goodinput.Temperance.Weather`. `Temperature() → s` is
the reading as the bar writes it, such as `24°`, empty while there is none or it
isn't shared; `Changed(s temperature)` follows it. The setting
`temperatureShared` turns it `on` or `off` apart from the bar's own weather;
unset, it goes by `showWeather`. Shared, the temperature is read while the bar
hides it. Shuffle's Core page uses the door; nothing needs it to be there
(`src/weatherdoor.h`).

### Split Rock's Core

Core is the background program of Split Rock, which looks after the computer. When
Do Not Disturb ends, Core shows once, in its island on the screen, how many
notifications came in. Temperance calls these methods on Core only while Core is
running, and never starts it.

| Method | When Temperance calls it | What Core does |
| --- | --- | --- |
| `FocusEnded(u count)` | Do Not Disturb ended | Shows the count |
| `FocusEndedInView(u count)` | It was turned off in the open history, where the person can already see the list | Shows nothing |
| `SharingEnded(u count)` | The quiet kept during a screen share ended | Shows the count, as "While you were sharing" |
| `SharingEndedInView(u count)` | The same, turned off in the open history | Shows nothing |
| `NotificationsSeen()` | The history was opened, Core has just started, or nothing that came in is left in the history | Removes its island |

`count` is the number of notifications the server marked as added during Do Not
Disturb. A Core without the two sharing methods gets the `Focus` ones instead.

Core sends one signal, `OpenNotifications(s screen)`, when the person taps its
island. The bar on that display opens the history at the top. If Core names no
display, every bar does.

The code is in `src/corefocus.h`.

## Do Not Disturb

Temperance uses Plasma's own Do Not Disturb setting: an end time in
`plasmanotifyrc`, `[DoNotDisturb]` `Until`.

- While that time is ahead, notifications are quiet. When it passes or is removed,
  they come back. So Do Not Disturb set in System Settings or by another program
  shows on the bell too.
- Temperance's own switch writes a time a year ahead, so it stays on after you sign
  out, until you turn it off.
- Turning it off anywhere removes the time.

An application can also ask for quiet. Plasma does so while the screen is shared,
if its "Do not disturb while sharing the screen" setting is on. The bell is
slashed and nothing pops up or scrolls. Turning Do Not Disturb off during that
time brings notifications back at once.

Afterwards the history starts with what came in, under "While you were focused" or
"While you were sharing", with how many and from when to when. Each card has a
3 px amber edge and a stronger tint. The rest follow under "Earlier". The marks go
when the history closes.

The code is in `src/timedquiet.h` and `src/sharingquiet.h`.

## Thickness

Temperance normally draws a row 42 px high. On a horizontal panel that leaves it
less than 34 px, such as a 24 px bar along the top of the screen, it draws a slim
row instead. There is no setting for this. A vertical panel always gets the full
row.

| Part | Full row | Slim row |
| --- | --- | --- |
| Space from one icon to the next | 34 px | 28 px |
| Bell, symbolic and weather icons | 21 px | 16 px |
| Status icons, charging bolt | 24 px | 16 px |
| Wired port | 18 px | 14 px |
| Outline line | 1.75 px | 1.5 px |
| Bell's count | 14 px, 5 px under the rim | 10 px bold, on a chip in the bell's place |
| Battery percentage | 15 px | 12 px |
| Weather temperature | 10 px, under the icon | 12 px, beside the icon |
| Tray triangle | 12 px | 9.65 px |
| Ticker line | System font | 13 px |
| Time | 15 px | 13 px |

The slim row is as high as the panel and asks for no more:

- Each control is at least one step wide and as high as the bar, so a touch
  anywhere on the bar reaches one. Every icon stays inside the bar.
- The ticker works as usual, on one line: notifications, today's event, a flick to
  clear a line, and a tap to open the history.
- With the time and date both off, the clock takes no room. With both on, its two
  lines are tight in a 24 px bar.

### The count in the slim row

The slim row has no room under the bell. When something is unread, a chip with the
count takes the bell's place and its touch. It counts the lines still waiting and
those you flicked away but haven't seen in the history.

| Part | Value |
| --- | --- |
| Up to 99 | An 18 px circle |
| Over 99 | "99+", 25 px long |
| Color | Ringed and tinted in the highlight color. Neutral gray with `unreadInHighlight` off |

The bell comes back when nothing is unread, and the two cross-fade. During Do Not
Disturb the slashed bell shows and the chip doesn't.

With `waitingShows` set to `bell`, both rows show the bell alone, with no count, ✓
or chip. A screen reader still reads the count.

### Touch in the slim row

The slim row's icons are too small to pick with a finger. So the controls from the
bell to the end of the row take a finger's touch together:

1. **Tap.** The page of the nearest icon opens. Tap it again to close it.
2. **Pull** away from the bar. A strip of larger icons appears beside the bar, at
   full size at once. The icon you pressed is selected and under your finger,
   unless the edge of the screen is in the way.
3. **Slide** to another icon. A tile marks it and its name shows. The icons don't
   move, and nothing opens yet.
4. **Let go** on an icon to open its page, or leave it open if it was already. Let
   go in the bar or past either end to cancel.

| Part | Value |
| --- | --- |
| Pull that opens the strip | 16 px |
| Space from one icon to the next | 78 px, more for a wide clock |
| Icon | 40 px |
| Gap between the strip and the bar | 4 px |

Near the edge of the screen, a shorter slide moves from one icon to the next, so
your finger can still reach the end of the strip.

A mouse, touchpad or pen uses each icon directly. The bell shows no tooltip over
the slim row, because its page has a title.

`fingerControlsArea` gives the rectangle these controls cover, in the panel's
coordinates. A bar along the top of the screen can use it to keep pulls on the
controls apart from pulls meant for the workspaces.

## Level readings

A desktop that turns off Plasma's own popups can turn on `showLevels`, off by
default. Temperance then shows a change of volume, screen brightness, keyboard
light or microphone mute in the row, before Control Center's icon.

- Volume, brightness and keyboard light show an icon, a short track and the
  percentage. It reads 0% while muted, and goes past 100% if the volume can. The
  microphone shows its icon alone, struck through while muted.
- The reading stays for a second and a half after the last change. It opens and
  closes in 160 ms, or at once with animations off.
- Nothing shows at startup, or while Control Center is open.

## Edges

Pages and important banners open away from the panel: above one along the bottom,
below one along the top. They line up with the windows beside them. The gap is the
one Kadunce, the card workspace, leaves around windows: `ActiveCardGutter` in
`kwinrc`, group `[Effect-kadunce]`, held between 4 and 48 px. Without Kadunce it's
10 px. A page is never nearer the bar than that.
