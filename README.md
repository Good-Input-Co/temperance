<p align="center">
  <img src="assets/readme/banner.webp" alt="Temperance. Notifications beside the Control Center." width="100%">
</p>

Temperance is a status bar for KDE Plasma. It puts your notifications, quick
settings, system tray, weather and clock in one panel widget, each a tap away. It
takes the place of Plasma's System Tray and Digital Clock.

<p>
  <a href="#install"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-install-dark.png"><img src="assets/readme/pill-install-light.png" alt="Install" width="88"></picture></a>
  <a href="docs/INPUT.md"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-controls-dark.png"><img src="assets/readme/pill-controls-light.png" alt="Controls" width="106"></picture></a>
  <a href="docs/README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-docs-dark.png"><img src="assets/readme/pill-docs-light.png" alt="Docs" width="80"></picture></a>
  <a href="https://shuffleplasma.com"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-shuffle-dark.png"><img src="assets/readme/pill-shuffle-light.png" alt="Shuffle for Plasma" width="189"></picture></a>
</p>

Free and open source, for KDE Plasma 6.7 or newer. You don't need a touchscreen.

## Notifications

A new notification shows as one line in the bar. The bell keeps the rest, grouped
by app, with today's events above them. You can reply to a message there too.

<img src="assets/readme/features/notifications.webp" alt="The list under the bell: lunch today at the top, then a message from Maple with a Reply button, 3 updates and a download." width="100%">

| To | Touch or mouse |
| --- | --- |
| See everything that's waiting | Tap or click the bell |
| Set the line in the bar aside | Flick it sideways |
| Open a notification in its app | Tap or click it |
| Clear everything | Tap or click **Clear** |
| Clear one app's notifications | Tap or click the trash can beside the app's name. It's there when the app has more than one |
| Turn on Do not disturb | Tap or click it at the top of the list |

Alerts that matter, such as a very low battery, show larger, with their buttons,
and stay until you answer them.

## Control Center

Control Center has volume, brightness, networks, Bluetooth and Keep awake, with the
power buttons along the top. You choose which buttons show.

<img src="assets/readme/features/control-center.webp" alt="Control Center, with volume at 62%, brightness at 80%, and buttons for networks, KDE Connect, Cards and Keep awake." width="100%">

| To | Touch or mouse |
| --- | --- |
| Open Control Center | Tap or click the network icon |
| Change the volume or brightness | Drag its level |
| See networks, Bluetooth devices or sound outputs | Tap or click its button |
| Sleep, restart or shut down | Tap or click its button at the top |

## Calendar

Tap the time for the month, its holidays and the next few days. You can link a
Google, iCloud or Outlook calendar with its private iCal address. Temperance reads
it, and can't change it.

<img src="assets/readme/features/calendar.webp" alt="The month of January, with a dot on each day that has events. January 21 is open and has a book club at 6:30 in the evening." width="100%">

| To | Touch or mouse |
| --- | --- |
| Open the calendar | Tap or click the time |
| Change the month | Swipe sideways across the days, or turn the wheel over them |
| See one day's events | Tap or click the day |
| Link a calendar | Right-click the bar, choose **Configure Temperance**, then **Calendar** |

## System Tray

Your apps' and devices' icons are sorted into groups. You choose which ones stay in
the bar and which stay hidden.

<img src="assets/readme/features/tray.webp" alt="The open System Tray, with its icons in three groups: Apps, Devices and System." width="100%">

| To | Touch or mouse |
| --- | --- |
| Open the tray | Tap or click the small white triangle at the end of the bar |
| Open an icon's own menu | Hold it, or right-click it |

## Weather

The temperature shows in the bar, with the forecast a tap away. Weather is off until
you turn it on in the settings.

## With the keyboard

`Meta+Alt+P` moves the keys to your panels, and again to the next one. Then `Left`
and `Right` move along the icons, `Enter` opens one and `Esc` closes it.

[docs/INPUT.md](docs/INPUT.md) has every gesture and key.

The pictures show Temperance on the full Shuffle desktop, where the time is in the
middle of the bar. On its own, the time is at Temperance's right end.

## Before you install

- **You build it again after each Plasma or Qt update.** Until you do, Temperance
  shows only a message that it needs an update.
- **It goes on a horizontal panel.**
- **We test on Arch Linux and CachyOS.**

<details>
<summary>What it sends online</summary>

The temperature comes from Plasma's Weather widget. If that has none for a minute
and the online fallback is on, Temperance asks Open-Meteo about once an hour,
sending the place rounded to about 11 km (7 miles). If the widget has only a
place's name, it sends that once after sign-in.

A calendar you link is read every ten minutes.

</details>

## Install

These steps are for Arch Linux and CachyOS. Temperance is built on your computer
from the code on this page. Type the commands into Konsole, Plasma's terminal.

1. Check your Plasma version. It must say 6.7 or higher.

   ```bash
   plasmashell --version
   ```

2. Update your computer, install what the build needs, and download Temperance.
   Type your password when asked, and answer `Y`.

   ```bash
   sudo pacman -Syu --needed base-devel git cmake ninja python dbus extra-cmake-modules qt6-base qt6-declarative qt6-tools kcalendarcore kconfig kcoreaddons kiconthemes ki18n kitemmodels kjobwidgets kio kservice kstatusnotifieritem kwindowsystem kxmlgui kpackage libplasma plasma-workspace pulseaudio-qt libkscreen layer-shell-qt powerdevil kdeclarative kcmutils kirigami ksvg breeze-icons kdeplasma-addons ttf-dejavu noto-fonts
   cd ~ && git clone https://github.com/Good-Input-Co/temperance.git
   ```

   If that updated Plasma or the kernel, restart the computer now.

3. Build it and install it. It asks for your password. The panel goes away for a
   moment, and your windows stay open.

   ```bash
   cd ~/temperance && ./packaging/build-release.sh
   cd release/Temperance-*/ && ./install-system.sh
   ```

   It ends with **Installed Temperance and restarted the panel**. If it adds that
   the panel hasn't loaded it yet, sign out and back in.

4. Right-click the panel, choose **Add Widgets…** and drag **Temperance** onto it.
   Then remove Plasma's **System Tray** and **Digital Clock**, so nothing shows
   twice.

<details>
<summary>Update or remove it</summary>

To get a newer Temperance, and after each Plasma or Qt update:

```bash
cd ~/temperance && git pull && ./packaging/build-release.sh
cd release/Temperance-*/ && ./install-system.sh
```

To remove it, run this. It puts Plasma's System Tray back, so notifications still
show. Add the **Digital Clock** back from **Add Widgets…**.

```bash
cd ~/temperance && ./packaging/uninstall-system.sh
```

</details>

## Settings

Right-click Temperance and choose **Configure Temperance**. On a Shuffle desktop it
opens Shuffle's Settings instead.

- **Tray Entries:** where each tray icon shows.
- **Appearance:** the highlight color, width, clock, weather, notifications,
  important alerts and Control Center's buttons.
- **Calendar:** the calendars you've linked, and their colors.

On an ASUS ROG Flow Z13 with the `z13ctl-plus` helper, Control Center also has a
**Performance** page for power profiles, the fan curve and the charge limit.

## For developers

<details>
<summary>Building, checks and attribution</summary>

Start with [AGENTS.md](AGENTS.md), the rules for working here, and
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), how it works.
[docs/README.md](docs/README.md) lists every other page.

The build needs C++20, Qt 6.9 or newer and KDE Frameworks 6.20 or newer. The
quick start lists the packages.

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build
tests/verify.sh                 # every check, before a change
./packaging/build-release.sh    # the release archive
```

The tray code in `src/`, `libdbusmenuqt/` and `qml/` comes from KDE Plasma Workspace 6.7.4. `tools/upstream.sh` lists each file.
</details>

## Part of Shuffle

Temperance works on its own. In [Shuffle for Plasma](https://shuffleplasma.com), a
desktop for any PC, especially tablets, it is called Status and is already set up
with these:

<p align="center">
<a href="https://github.com/Good-Input-Co/kadunce"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-kadunce-dark.png"><img src="assets/readme/dock-kadunce-light.png" alt="Kadunce" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/tettegouche"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-tettegouche-dark.png"><img src="assets/readme/dock-tettegouche-light.png" alt="Tettegouche" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/temperance"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-temperance-dark.png"><img src="assets/readme/dock-temperance-light.png" alt="Temperance" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/gooseberry"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-gooseberry-dark.png"><img src="assets/readme/dock-gooseberry-light.png" alt="Gooseberry" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/split-rock"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-split-rock-dark.png"><img src="assets/readme/dock-split-rock-light.png" alt="Split Rock" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/shuffle-keyboard"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-shuffle-keyboard-dark.png"><img src="assets/readme/dock-shuffle-keyboard-light.png" alt="Shuffle Keyboard" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/output-browser"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-output-dark.png"><img src="assets/readme/dock-output-light.png" alt="Output Browser" width="112"></picture></a>
</p>

## Help and bugs

Report a bug in this repository's [Issues](../../issues). Say what you did, what
happened, and your Plasma version (`plasmashell --version`).

## License

Temperance is licensed under GPL-2.0-or-later. See [LICENSE](LICENSE). Some files
have other licenses, named at the top of each. The texts are in
[LICENSES](LICENSES), and the credits in
[docs/THIRD_PARTY_NOTICES.md](docs/THIRD_PARTY_NOTICES.md).

The project names and marks are not covered by that license. See
[docs/TRADEMARKS.md](docs/TRADEMARKS.md).

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/good-input-white.png"><img src="assets/readme/good-input-ink.png" alt="Good Input" width="140"></picture><br><i>Good software starts with good input.</i></p>
