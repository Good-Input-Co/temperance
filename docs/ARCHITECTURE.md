# Architecture

How Temperance works and why, for anyone about to change its code. `INPUT.md`
lists every tap and key, `LOOK.md` the sizes and colors, and `PANELS.md` how it
fits a panel and how other programs talk to it.

## What Temperance is

Temperance is a Status Bar for Plasma 6: notifications, weather, battery, Control
Center, an organized System Tray, and the time and date. It is a compiled Plasma
widget, a containment of type `CustomEmbedded`, that takes the place of Plasma's
System Tray. The package's metadata and the plugin's must match.

It runs only on the Plasma and Qt versions it was built for. On any other it
shows that it needs an update.

Temperance measures the widgets around it, such as the task manager, spacers and
Tettegouche's search dot, but never configures them.

| Path | What is there |
| --- | --- |
| `qml/main.qml` | The bar, and what each part opens. Start here. |
| `qml/ExpandedRepresentation.qml` | The popup that holds every page |
| `qml/` | The pages, tray icons, ticker and settings |
| `src/systemtray.cpp` | The plugin behind the bar |
| `src/` | The tray, linked calendars, performance and the D-Bus interfaces |
| `src/shared/` | Code copied from Tettegouche |
| `libdbusmenuqt/` | KDE's library for tray menus |

## Width

By default Temperance fills the space from its right edge to the nearest visible
widget on its left, less a configured gap. Spacers don't count. Plasma can move a
widget's container without changing the widget's own geometry, so Temperance
watches each widget, its ancestors and reparenting. It updates on events and
never polls or guesses.

You can set a fixed width instead. Either way, controls keep their minimum width.
The ticker clips, scrolls or drops optional content to fit. Temperance never
writes spacer settings or moves the task manager.

Some panels draw their own dock, as Shuffle's bottom panel does. That dock isn't
a widget, so Temperance can't measure it, and the panel limits the width instead.
A bar that draws its own clock tells Temperance the width (`PANELS.md` § Clock
extent).

## Status icons

The status icons are 34 px apart with no gaps, so they read as one group. They
are narrow for a finger, so each one's touch area runs the panel's full height.

The row stays a 42 px surface, slim on thinner panels (`PANELS.md`), because the
popups are placed from it. A separate handler takes presses above and below the
row, and only there: a pointer's press reaches both.

The bell, the wired port and the tray's triangle are Temperance's own drawings.
Every other status icon comes from Colloid's bold set, never from the theme.
`tools/status-glyphs.py` copies them in, and `qml/StatusGlyphs.js` maps Plasma's
state names to them. `-locked` means a VPN. Apps keep their own icons.

## Notifications

### One store, one presenter

Temperance uses `NotificationManager::Server::self()`, the notification store and
D-Bus name inside `plasmashell`. Only one thing may show notifications at a time.
Never:

- start a second notification daemon
- move the D-Bus name
- clear the history
- let Temperance and Plasma's widget both show notifications

With `showNotifications` off, Plasma's Notifications widget shows them. Temperance
loads it on `plasmaNotificationsWanted`, and keeps showing notifications until
`plasmaNotificationsShown`. Turned back on, Temperance removes that widget first.
If the widget fails or goes away, Temperance shows notifications again.

### Routes follow meaning

Normal notifications, including actionable ones, use the ticker and history; a
transfer's end uses the history alone (`AMBIENT-BOUNDARY.md`).
Critical notifications and a short list of system alerts use banners instead of the
ticker:

- A banner shows the application's buttons. It stays until you answer it, dismiss it
  or keep it for later, unless a time limit is set.
- Keeping one moves it to the history without playing it in the ticker.
- At most two show at once, and one line counts the rest. A new banner never moves
  the others or takes the keyboard.
- Plasma's Do Not Disturb and mirrored-display settings apply.

Each notification keeps its identity, so a model reset or another arrival doesn't
replay it. Banner windows never report zero-height Wayland geometry. They limit
their text and follow reduced motion.

Temperance shows only the urgency, completion and actions applications supply.
It adds no Snooze of its own.

### History keeps the sender's meaning

An app's named actions become buttons, read in pairs from `ActionNamesRole` and
`ActionLabelsRole`. Empty, unpaired and `default` entries get none. The default action falls back
to the application's desktop entry. Group Clear, expansion and collapse keep
group semantics. Action targets are at least 44 px high.
An important notification, or one with no time limit, stays listed until it's
answered, even if Plasma keeps its sender out of the history. Its buttons work while
the application runs: Temperance stops Plasma's timer, unless the application set
one, and times the ticker itself. Pictures only come from this computer.

The history is a column, not a list view: each row starts where the row above
ends, so a re-sort that moves, adds and drops rows at once cannot overlap them.

## Clock and calendar

Temperance draws the time over an optional date at the Status Bar's right end,
in the system UI font or one you pick, in cells sized for the locale's widest
time and date, so the layout never shifts.

Each new minute drops onto the old one like a card, or fades with reduced motion.
Shuffle's lock screen shows the same clock as a block, with a bold time over the
long date.

The calendar card, on Plasma's month grid and holiday plugin, shows the month
beside the selected day and the next two, or the month alone (`calendarCompact`).
It hangs from Status's corner, or a clock passed to `openSurface`.

Programs add events as one iCalendar file each in
`temperance/calendar` under the user's data folder, writing a dotfile and
renaming it; the folder is watched. `STATUS:TENTATIVE` shows as maybe.

Linked events come from private iCal addresses you paste. KCalendarCore reads them
every 10 minutes, and a failed read keeps the last good copy. The addresses are in
the widget's settings, and anyone who has one can read that calendar. **We decided
against** KDE's calendar service, which adds a service and a database to every
install. Linked calendars are read-only: writing would need a sign-in per service.

### The ticker

A new notification appears beside the bell and stays there. It goes when its
application's popup time ends:

- five seconds if the application names none
- 30 seconds if it never expires
- never less than 1.5 seconds

A line too long for the ticker is cut off, and scrolls only while the pointer is
on the bell. A notification starts with its application's name in a dimmer white.

Today's next event with a time also shows here, with a dot in its color. It stays
until you move it to the history, a notification takes its place, or it ends. It
starts with "Now" during the event, "In" and the minutes in the hour before, and
the start time otherwise. The dot uses the event's own color first, then the one
you picked, then the calendar's, then white.

Events and notifications share one history, Notifications & Events, with today's
events first. Holidays and all-day events stay in the calendar.

## Control Center and tray

The session buttons are in Control Center's header:

| Button | Where, by default | Asks first |
| --- | --- | --- |
| Sleep, if the computer can sleep | Header | No |
| Restart | Header | Yes |
| Shut Down | Header, always | Yes |
| Lock | More | No |
| Log Out | More | Yes |
| Switch User | Hidden | No |

`sessionRow` sets which stand in the header and their order. Those that don't fit
go under More. Plasma asks the question, through `org.kde.LogoutPrompt`.

In tablet mode, Plasma's own buttons ignore the pointer. The header's buttons
track a mouse, trackpad or pen themselves, but not a finger, whose tap would
leave them looking hovered.

`controlCenterItems` lists the tray entries that become Control Center buttons, in
order. Temperance loads them even if the tray leaves them off, and takes them out
of the tray page. The rest stay there, in the order Apps, Devices, System, and
empty groups take no space.

- Controls the computer can't use are left out. The battery follows the system's
  power state.
- `temperance.performance` places the Performance button. It needs the z13ctl-plus
  helper's daemon. A right-click lists its profiles.
- Each profile's charge limit is in `temperancerc`, group `[PresetChargeLimits]`.
- From 70 °C, a fan curve can't go below a fifth of full speed.
- The refresh-rate switch uses libkscreen. A rate you choose stays until the
  profile changes. If the helper resets it on waking, it comes back after unlock.
- Keep awake stops sleep and screen locking until sign-out or a set time
  (`PANELS.md` § Keep awake).

## Settings

Configure opens Shuffle Settings' `status` page if
`co.goodinput.Shuffle.Settings` is installed, and Temperance's own pages if not.

## Popups

`PanelPopupAnchor.qml` places the popup:

- `panelGap`, from `popupGap()`, holds it off the bar, so its near edge lines up
  with a window's.
- `Dialog.floating`, the same distance, keeps it off the other screen edges.
- Important banners use the same anchor with their own theme, so they keep their
  colors on any bar.

`ExpandedRepresentation.qml` draws the rounded window, its padding and its entrance.
`availablePopupHeight()` limits the height.

If a popup lands in the wrong place, first measure the final window, the panel's
painted edge and the anchor. Don't adjust padding, offsets or height limits to
hide the error.

## Weather

Weather is off at first. It shows what Plasma's Weather widget reads, and nothing
runs without that widget. Open-Meteo is the only other source, described in the
README.

## Licensing, packaging and checks

Code from KDE and libdbusmenu keeps its SPDX headers and license texts. Lucide,
Feather and Colloid icons keep their notices. `src/shared` is Tettegouche's code:
change it there first, then copy it as `tools/shared.sh` says. Keep plugin
metadata, third-party notices, the icon manifest and installed files in step.

Release only with `packaging/build-release.sh`. The archive must match the build,
with the plugin and the artwork it needs. KCalendarCore is needed to build and to
run. The installer checks for it and restarts the panel, so nobody has to sign
out.

If the package identity changes, people must remove and re-add the widget. Change
it only together with every project that names it.

`tests/verify.sh` covers the source, notifications, session buttons, popups, clock
and calendar. `tests/run-ticker-panel-test.sh` tests a real panel. It needs a
separate Tettegouche build, so it isn't part of `verify.sh`.

By hand, check window placement, real applications, touch and icon alignment. Try
each control by click and by touch.
