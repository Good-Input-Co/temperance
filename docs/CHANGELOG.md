# Changelog

What changed in each release, newest first.

## 1.2.0 to 1.2.2, and newer

- **New:** an important notification shows its application's own buttons and stays
  until you answer it. Before, it had only × and –, and left after 20 seconds. At
  most two show at once, and one line counts the rest. A new one doesn't move the
  others or take the keyboard. You can still set a time limit.
- **New:** you can reply from the history if the application allows it. Cards show
  the picture, icon and time, and open web and mail links. Answering or opening a
  card removes it.
- **Changed:** the history shows the newest three from each sender, up to twelve,
  and a line that shows more. One noisy sender no longer fills the top. Important
  notifications don't count toward the twelve.
- **Changed:** weather goes online only if Plasma's Weather widget has had no
  temperature for a minute, and sends the place rounded to about 11 km (7 miles).
  Before, with a temperature unit set, it asked every hour and sent the exact place.
- **Changed:** on a thin bar, the unread count is ringed and tinted in the highlight
  color. You can set it back to gray.
- **Changed:** Show more and Show less are plain words beside the buttons or under
  the text.
- **Fixed:** an important notification, or one with no time limit, always stays in
  the history until you answer it. Those from scripts and system services were left
  out, so the history could say "All caught up" too soon.
- **Fixed:** notifications sent while the desktop starts are kept. A Status Bar on
  a monitor you plug in later lists what already waits.
- **Fixed:** buttons in the history work as long as the application runs, unless it
  set a time limit. They used to stop after about three minutes.
- **Fixed:** Temperance follows Plasma's settings for important notifications during
  Do Not Disturb, and for showing one notification on mirrored displays.
- **Fixed:** a banner's – and × no longer also open the notification, and both can
  be seen in a light style.
- **Fixed:** Esc closes the history after you dismiss or answer a card with a tap.
- **Fixed:** the faint words in the settings' empty fields are readable on every
  color scheme.
- An app whose tray icon says it is larger than the picture it sent no longer
  closes the panels: the icon goes without that picture.
- An important notification shows its application's own buttons and stays
  until it is answered. It had only × and –, and left after 20 seconds. At most
  two show at once, with the rest in one line, and a new one never moves those
  up already or takes the keyboard. A banner lifetime can still be set.
- An important notification, or one its sender gave no time limit, is always in
  the history until it is answered. One sent by a script or a system service was
  left out, so the history said "All caught up" while it still waited.
- A notification sent as the desktop starts is kept. For about a second Status
  took them before it had a history to keep them in. A Status Bar made later, as
  for a monitor plugged in, lists what already waits.
- One sender in a loop no longer fills the top of the history: the newest three
  from each show, up to twelve in all, and a line counts the rest and shows more.
  Important ones are not counted among those twelve.
- The history's cards take a reply where the application allows it, show the
  picture it sent, its icon and when it came, and open web and mail links in the message.
  Answering or opening a card removes it.
- Buttons in the history work for as long as the application runs, unless it
  gave the notification a time. They went about three minutes after it came.
- Plasma's settings for important notifications in do not disturb, and for
  notifications with one picture on two displays, are followed.
- A banner's – and × do only what they say. A tap on either also counted as a
  tap on the banner, which opened its notification or the history. Both marks
  can be seen in the light look.
- Esc closes the history after a card was dismissed or answered with a tap.
- The slim bar's unread count matches the badges in Shuffle's dock: the same
  disc, and the same number, up to 99 and then 99+.
- **Changed:** the bell keeps the color of the icons beside it. Under the pointer
  it grows a little, as they do.
- **Changed:** tooltips are one size. One that would only repeat its button's
  words no longer shows.

## 1.1.26 to 1.1.46

14 to 22 December 2026.

- **New:** on a Shuffle desktop, the tray's Open system settings opens Shuffle
  Settings, and Display Configuration opens it at Screens.
- **Changed:** when there is no forecast, the weather page says that it comes back
  once the computer is online. It showed Plasma's request for a bug report.
- **Changed:** Control Center and the tray use smaller text for names, states and
  readings. The buttons and levels keep their size.
- **Changed:** Temperance has a new icon: the status bar's pills on the Good Input
  tile.
- **Fixed:** the icon of a Bluetooth or Wi-Fi button that is on takes the highlight
  color, like the other buttons.
- **Fixed:** the tray keeps its Apps group after the panel starts.
- **Fixed:** a tray icon with no tooltip text no longer shows an empty box.
- **Fixed:** in a light style, today's number in the calendar and the slim bar's
  unread count can be read.
- **Fixed:** the bell no longer counts notifications that aren't in the history.

## 1.1.2 to 1.1.25

24 November to 13 December 2026.

- **New:** Keep awake, in Control Center. The screen doesn't dim or lock, and the
  computer doesn't sleep by itself, until you turn it off or sign out. Closing the
  lid still sleeps. Search can turn it on for a set time. You can move the button
  or hide it.
- **New:** notifications stay quiet while the screen is shared, if Plasma's "Do not
  disturb while sharing the screen" is on, and while another application asks for
  quiet. What came in then leads the history.
- **New:** Plasma's notification rules for each application are followed.
- **New:** you can allow an application to play its notification sounds. None play
  otherwise. You can also turn sounds off for one Status Bar, so that with several
  displays a sound plays once.
- **Changed:** Do Not Disturb follows Plasma's own setting, including an end time.
  Turned on in Temperance, it stays on after you sign out, until you turn it off.
- **Changed:** after Do Not Disturb, the history opens the groups that hold what
  came in.
- **Changed:** an important banner can stay for 1 second to 2 minutes, or until
  you dismiss it.
- **Changed:** with a Status Bar on each display, all of them count the same
  unread notifications.
- **Fixed:** Control Center's brightness changes the display it was opened on.
- **Fixed:** tapping Split Rock's island opens the notifications only on that
  display.
- **Fixed:** the round buttons beside volume and brightness open the right page.
- **Fixed:** notification cards no longer overlap in the history.
- **Fixed:** turning Temperance's notifications back on removes Plasma's
  Notifications widget from the panel.
- **Fixed:** on a thin bar, the tray's triangle lines up with the icons beside it.
- **Fixed:** the volume icon is sharp at every screen scale.

## 1.1.1

3 November 2026.

- **Changed:** Control Center's buttons say what they are doing: the network in
  use, On or Off, or whether a phone is connected. A button that is on is filled
  with the highlight color.
- **Changed:** volume and brightness are slim pills that you can press anywhere.
  A round button beside each opens its settings.
- **Changed:** Do not disturb is one button with its name on it.
- **Changed:** in the calendar, a pill marks today and the chosen day. An event
  that lasts the whole day says All day.
- **Changed:** pages and banners line up with the windows beside them.
- **Changed:** the weather button in the tray says Weather report, and Not set up
  until you choose a place. Plasma's widget names use sentence case in English.
- **Changed:** the tray's triangle points down.
- **Fixed:** the installer clears the panel's compiled copies of old pages, so an
  update always shows.

## 1.1.0

30 October 2026. The widget is now called Temperance. To upgrade from 1.0.0,
remove the old widget and add this one.

### Notifications

- **New:** Notifications & Events, a history that starts with today's events.
  Notifications keep the application's own buttons, can be dismissed one at a
  time, and open to show long text.
- **New:** important notifications show as banners. A banner leaves after a time
  you choose, or stays until you dismiss it.
- **New:** today's next event with a time shows in the bar. An event that runs past
  midnight stays until it ends.
- **New:** a notification appears beside the bell and leaves when its application
  says, or after five seconds. One that is too long scrolls once.
- **New:** a sideways flick clears the bar's line and shows the next. The bell shows
  ✓ until you open the history.
- **New:** you can choose whether the bell shows a count (`waitingShows`).
- **New:** with Temperance's notifications off, Plasma's Notifications widget shows
  them instead.
- **Changed:** Do Not Disturb keeps the bar still. What arrives goes to the history,
  and important notifications still show a banner.
- **Changed:** the end of a transfer, or a drive plugged in, goes straight to the
  history. Tettegouche's search dot has already shown it.
- **Changed:** if another program shows notifications, the history says so and names
  it.
- **Fixed:** cards keep their application name and title when the history is opened
  again, and long ones no longer cover the card below.

### Clock, calendar and weather

- **New:** a clock at the right end of the bar, with the date if you like.
- **New:** a month calendar with holidays, the chosen day and the next two. Smaller
  calendar shows the month alone.
- **New:** link calendars by their private address. They are read-only, and each has
  its own color. A calendar over 16 MB is refused with a message, and an `http`
  address is read over `https`.
- **New:** other programs can add events in `~/.local/share/temperance/calendar`,
  one iCalendar file each. An event you answered maybe shows as one.
- **Changed:** weather starts off, and updates every hour. The temperature unit
  follows your region until you choose one.
- **Fixed:** the temperature keeps showing after a Plasma update changes the Weather
  widget.

### Control Center and tray

- **New:** Sleep, Restart and Shut down at the top, with Lock and Log out under
  More. You can move or hide all but Shut down. Sleep shows only if the computer
  can sleep.
- **New:** a KDE Connect button if KDE Connect is installed, a Cards switch if
  Kadunce is running, and Add new device for Bluetooth.
- **New:** buttons follow the order you set, and an entry that isn't running leaves
  no gap.
- **New:** the battery opens Plasma's Power and Battery page.
- **New:** on ASUS ROG Flow Z13 tablets with the `z13ctl-plus` helper, a Performance
  page:
  - Choose a profile, or add one, and pick one for plugged in and one for on
    battery.
  - Set power limits, a fan curve, the charge limit and the refresh rate.
  - From 70 °C the fans never go below a fifth of full speed.
- **Changed:** you can choose which tray icons show.
- **Changed:** a page opened from Control Center or the tray has Back.
- **Fixed:** a tray icon whose application quits while its menu opens no longer
  closes the panel.
- **Fixed:** a tray tooltip shows only once the pointer moves over the icon.

### The bar and its pages

- **New:** the bar uses the free space beside your other widgets, or a fixed width.
- **New:** a slim row for panels under 34 px. Pull down from its icons with a finger
  to choose from larger ones.
- **New:** a bar that draws its own clock can tell Temperance how much room is left.
- **New:** a light Plasma style is followed throughout.
- **New:** Temperance draws its own network, volume, Bluetooth and battery icons, so
  they look the same with any icon theme.
- **New:** German, French, Spanish and Brazilian Portuguese translations, made by
  machine. Corrections are welcome. A copy installed with the README's steps is
  still in English only.
- **Changed:** icons are larger and set close together, and each takes a touch over
  the panel's full height.
- **Changed:** pages stop above a panel along the bottom of the screen, and scroll.
- **Changed:** with Plasma's animations set to Instant, nothing slides or swings.
- **Changed:** if Plasma or Qt has changed since Temperance was built, it shows only
  that it needs an update.
- **Fixed:** a page opened from a bar along the top no longer lands off the screen.
- **Fixed:** the header's buttons work with a mouse in tablet mode.

### Installing

- **New:** the installer works on distributions that keep Qt's plugins outside
  Arch's folder. It checks that its own files are in place before it reports
  success, and says whether the panel loaded them.
- **New:** removing Temperance puts Plasma's System Tray back.

## 1.0.0

8 September 2026.

- **New:** a Status Bar with notifications and their history, weather, network and
  battery.
- **New:** Control Center, with volume, brightness, connections, updates, battery
  and performance profiles where the computer supports them.
- **New:** a System Tray sorted into groups, Do Not Disturb, a pin to keep pages
  open, and a highlight color.
